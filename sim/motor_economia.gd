class_name MotorEconomia
extends RefCounted
## Indicadores económicos ilustrativos (docs/DECISIONES.md §CL; pedidos del usuario del 1-dic-2026: «falta indicadores economicos» y «el detalle
## debe ser como lo hace el banco central»): los de data/leyes.json › economia › indicadores, por secciones. Cada semana vuelven
## hacia su media con un ruido propio (derivado de la semilla y la semana: no consume el azar de la partida), se influyen entre sí por los
## enlaces de los datos, reciben el choque de los eventos económicos y el empuje de las cartas, y en gobierno mueven un poco la aprobación y la
## caja fiscal. No se muestran siempre: cada trimestre sale un informe con cifras, metas y proyección. Cifras en data/leyes.json › economia.
## Estado: estado.economia = {semana: n, valores: {id: x}, serie: [{semana, valores}]}. `semana` es un contador propio (no se reinicia entre periodos).

var _ref: WeakRef  # referencia débil: evita el ciclo RefCounted motor <-> módulo
var m: MotorTurno:
	get:
		return _ref.get_ref() as MotorTurno


func _init(p_motor: MotorTurno) -> void:
	_ref = weakref(p_motor)


func _cfg() -> Dictionary:
	return m.catalogo_leyes["economia"]


func _asegurar() -> Dictionary:
	var e := m.estado
	if not e.economia.has("valores"):
		var v := {}
		for ind in _cfg()["indicadores"]:
			v[String(ind["id"])] = float(ind["inicial"])
		e.economia = {"semana": 0, "valores": v, "serie": [{"semana": 0, "valores": v.duplicate()}]}
	return e.economia["valores"]


func _def(id: String) -> Dictionary:
	for ind in _cfg()["indicadores"]:
		if String(ind["id"]) == id:
			return ind
	return {}


func _visible(x: float, decimales: int) -> float:
	return ("%.*f" % [decimales, x]).to_float()


func valor(id: String) -> float:
	## Valor actual de un indicador económico (ids en leyes.json › economia › indicadores).
	return float(_asegurar().get(id, 0.0))


func _empujar(deltas: Dictionary, escala: float = 1.0) -> void:
	var v := _asegurar()
	for ind in _cfg()["indicadores"]:
		var id := String(ind["id"])
		if deltas.has(id):
			v[id] = clampf(float(v[id]) + float(deltas[id]) * escala, float(ind["min"]), float(ind["max"]))


func choque_evento(evento_id: String) -> void:
	## Un evento con efecto económico (leyes.json › economia › eventos) mueve los indicadores una vez, al ocurrir.
	var c: Dictionary = _cfg()["eventos"]
	if c.has(evento_id):
		_empujar(c[evento_id])


func carta_jugada(categoria: String, escala: float = 1.0) -> void:
	## Una carta ejecutada empuja la economía según su categoría (leyes.json › economia › cartas), en proporción a lo que se ejecutó.
	var c: Dictionary = _cfg()["cartas"]
	if c.has(categoria):
		_empujar(c[categoria], escala)


func amanecer() -> void:
	## Paso semanal: vuelta a la media, ruido de la semana y enlaces entre indicadores (todo calculado sobre los valores de la semana anterior);
	## cada `semanas_informe` guarda un punto de la serie; en gobierno, la economía mueve la aprobación y la caja fiscal dentro de sus topes.
	var cfg := _cfg()
	var e := m.estado
	var v := _asegurar()
	var antes: Dictionary = v.duplicate()
	var semana := int(e.economia["semana"]) + 1  # contador propio: el calendario de la partida reinicia la semana al pasar de campaña a gobierno
	e.economia["semana"] = semana
	var medias := {}
	for ind in cfg["indicadores"]:
		var id := String(ind["id"])
		medias[id] = float(ind["media"])
		var eps := VotoRegional.ruido(e.semilla, semana, 0, "economia:" + id, float(ind["ruido"]))  # mismo generador sin estado que el voto regional
		v[id] = float(antes[id]) + (float(ind["media"]) - float(antes[id])) * float(ind["reversion"]) + eps
	for en in cfg["enlaces"]:  # p. ej. más inflación empuja la tasa; menos crecimiento, más desempleo
		v[String(en["a"])] = float(v[String(en["a"])]) + float(en["peso"]) * (float(antes[String(en["de"])]) - float(medias[String(en["de"])]))
	for ind in cfg["indicadores"]:
		v[String(ind["id"])] = clampf(float(v[String(ind["id"])]), float(ind["min"]), float(ind["max"]))
	var serie: Array = e.economia["serie"]
	if semana - int(serie.back()["semana"]) >= int(cfg["semanas_informe"]):
		serie.append({"semana": semana, "valores": v.duplicate()})
		while serie.size() > int(cfg["puntos_serie"]):
			serie.pop_front()
	if e.etapa != "gobierno":
		return
	var ef: Dictionary = cfg["efectos"]
	var apr := 0.0
	var fis := 0.0
	for id in v.keys():
		var brecha := float(v[id]) - float(medias[id])
		apr += brecha * float(ef["aprobacion"].get(id, 0.0))
		fis += brecha * float(ef["fiscal"].get(id, 0.0))
	apr = clampf(apr, -float(ef["tope_aprobacion"]), float(ef["tope_aprobacion"]))
	fis = clampf(fis, -float(ef["tope_fiscal"]), float(ef["tope_fiscal"]))
	if not is_zero_approx(apr):
		var a0 := e.ind("aprobacion")
		m.fx.delta_aprobacion(apr, "")
		m.fx.anotar("aprobacion", String(cfg["texto_motivo"]), e.ind("aprobacion") - a0)
	if not is_zero_approx(fis):
		m.fx.sumar_ind("fiscal", fis, String(cfg["texto_motivo_fiscal"]))


func toca_informe() -> bool:
	## ¿Esta semana se publicó un punto nuevo de la serie (informe trimestral)?
	_asegurar()
	var serie: Array = m.estado.economia["serie"]
	return serie.size() > 1 and int(serie.back()["semana"]) == int(m.estado.economia["semana"])


func proyeccion(id: String) -> Dictionary:
	## Rango proyectado a un año para un indicador: el valor esperado por la vuelta a la media, más y menos su banda. {min, max}.
	var ind := _def(id)
	var x := valor(id)
	var esperado := float(ind["media"]) + (x - float(ind["media"])) * pow(1.0 - float(ind["reversion"]), float(_cfg()["semanas_proyeccion"]))
	return {"min": maxf(float(ind["min"]), esperado - float(ind["banda"])), "max": minf(float(ind["max"]), esperado + float(ind["banda"]))}


func informe() -> Dictionary:
	## Informe al estilo de un banco central (solo lectura): {semana, filas: [{id, nombre, unidad, decimales, valor, anterior, cambio, meta, proy_min,
	## proy_max, bueno_si_sube}], tasa: {valor, anterior, decision}, comunicado, serie}. `anterior` es el informe previo (o el inicio).
	var cfg := _cfg()
	var v := _asegurar()
	var serie: Array = m.estado.economia["serie"]
	var previo: Dictionary = serie[serie.size() - 2]["valores"] if toca_informe() else serie.back()["valores"]
	var paso := float(cfg["paso_tasa"])
	var filas: Array[Dictionary] = []
	for ind in cfg["indicadores"]:
		var id := String(ind["id"])
		var p := proyeccion(id)
		var grano := paso if id == "tasa" else 0.0  # la tasa se informa en múltiplos de su paso, como la fija un banco central
		var ahora := _visible(snappedf(float(v[id]), grano), int(ind["decimales"]))  # lo que se informa es lo que se ve: el cambio y la meta se miden con las cifras mostradas
		var antes := _visible(snappedf(float(previo[id]), grano), int(ind["decimales"]))
		filas.append({"id": id, "grupo": String(ind["grupo"]), "nombre": String(ind["nombre"]), "unidad": String(ind["unidad"]), "decimales": int(ind["decimales"]), "valor": ahora,
				"anterior": antes, "cambio": ahora - antes, "meta": ind.get("meta", null), "proy_min": snappedf(float(p["min"]), grano), "proy_max": snappedf(float(p["max"]), grano),
				"bueno_si_sube": ind.get("bueno_si_sube", null)})
	var d_tasa := snappedf(float(v["tasa"]), paso) - snappedf(float(previo["tasa"]), paso)
	var decision := "mantiene" if is_zero_approx(d_tasa) else ("sube" if d_tasa > 0.0 else "baja")
	var meta_inf: Dictionary = _def("inflacion")["meta"]
	var inf := _visible(float(v["inflacion"]), int(_def("inflacion")["decimales"]))
	var clave := "en_meta" if inf >= float(meta_inf["min"]) and inf <= float(meta_inf["max"]) else ("sobre_meta" if inf > float(meta_inf["max"]) else "bajo_meta")
	var te: Dictionary = cfg["textos_estado"]
	return {"semana": int(m.estado.economia["semana"]), "filas": filas, "grupos": cfg["grupos"], "inflacion": {"estado": clave, "texto": String(te[clave])}, "texto_tasa": String(te[decision]), "tasa": {"valor": snappedf(float(v["tasa"]), paso), "anterior": snappedf(float(previo["tasa"]), paso), "cambio": d_tasa, "decision": decision},
			"comunicado": "%s %s" % [String(cfg["comunicados"]["tasa"][decision]), String(cfg["comunicados"]["inflacion"][clave])], "serie": serie.duplicate(true)}


func evento_informe() -> Dictionary:
	## Si esta semana toca informe, el aviso que acompaña a los eventos de la semana (no entra al catálogo ni al reloj del director); si no, {}.
	if not toca_informe():
		return {}
	var cfg := _cfg()
	var inf := informe()
	return {"id": "eco_informe", "titulo": String(cfg["titulo_informe"]), "descripcion": "%s %s" % [String(inf["comunicado"]), String(cfg["texto_ilustrativo"])], "hora": String(cfg["hora_informe"]),
			"votacion": null, "efectos": [], "menor": false, "informe": inf}
