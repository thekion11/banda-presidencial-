extends SceneTree
## §DS: nombramientos de la Alta Dirección Pública (Ley 19.882, art. trigésimo sexto bis). Hasta 12 nombramientos directos en las primeras
## 13 semanas del gobierno, una vez por cargo; después solo concurso (cuesta movimientos y capital y tarda semanas); el rechazo no cambia
## nada; mantener al actual no gasta cupo y cierra el directo del cargo; el escándalo usa azar propio; el replay es idéntico; la hoja de la pestaña Gabinete se arma y el asesor avisa de los cupos.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO ADP: ", msg)
		_fallos += 1


func _gobierno(datos: Dictionary) -> MotorTurno:
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var m: MotorTurno = null
	var rng := RandomNumberGenerator.new()
	for sd in range(5150, 5170):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Adp", "ADP", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	return m


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["adp"]
	_check(int(cfg["cupos_directos"]) == 12 and int(cfg["semanas_plazo"]) == 13, "la ley: 12 cargos dentro de los tres meses (13 semanas)")
	_check((cfg["servicios"] as Array).size() >= 15, "hay al menos 15 servicios de primer nivel")
	var m := _gobierno(datos)
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var adp: MotorAdp = m.mod.adp
	_check(adp.en_plazo() and adp.cupos_restantes() == 12, "al empezar el gobierno hay 12 cupos")
	var h0 := m.estado.calcular_huella()
	_check(not bool(adp.nombrar("no_existe", "tecnico")["ok"]) and not bool(adp.nombrar("sii", "otro")["ok"]) and m.estado.calcular_huella() == h0, "lo inválido se rechaza sin cambiar nada")
	# Mantener al actual: no gasta cupo, da continuidad, queda ratificado y cierra el directo de ese cargo.
	var ult := String((cfg["servicios"] as Array)[-1]["id"])
	var coh := m.estado.ind("cohesion")
	_check(bool(adp.mantener(ult)["ok"]) and adp.cupos_restantes() == 12, "mantener al actual no gasta cupo")
	_check(m.estado.ind("cohesion") >= coh, "mantener al actual no resta cohesión")
	_check(String(adp.mantener(ult).get("razon", "")) == "adp_ya_ratificado", "no se ratifica dos veces")
	_check(String(adp.nombrar(ult, "tecnico").get("razon", "")) == "adp_ya_ratificado", "un cargo ratificado no se nombra directo")
	var fila_ult: Dictionary = adp.panel()["filas"].filter(func(f: Dictionary) -> bool: return String(f["id"]) == ult)[0]
	_check(bool(fila_ult["ratificado"]) and not bool(fila_ult["puede_mantener"]) and not bool(fila_ult["puede_directo"]), "la hoja marca el cargo ratificado")
	var hoja0 := PanelNombramientos.crear(m, func(_t: String) -> void: pass, func() -> void: pass)
	root.add_child(hoja0)
	_check(hoja0.find_children("", "Label", true, false).any(func(l: Label) -> bool: return l.text == "Jefe: actual (ratificado)"), "la hoja dice «Jefe: actual (ratificado)»")
	_check(hoja0.find_children("", "Button", true, false).any(func(b: Button) -> bool: return b.text == "Mantener al actual"), "la hoja ofrece «Mantener al actual»")
	hoja0.queue_free()
	var cap := m.estado.ind("capital")
	_check(bool(adp.nombrar("sii", "politico")["ok"]) and m.estado.ind("capital") > cap, "nombrar a un político suma capital")
	_check(String(adp.nombrar("sii", "tecnico").get("razon", "")) == "adp_ya_nombrado", "una sola vez por cargo")
	var servicios: Array = cfg["servicios"]
	for i in range(1, servicios.size() - 1):
		adp.nombrar(String(servicios[i]["id"]), "tecnico")
	_check(adp.cupos_restantes() == 0 and int(m.estado.extra["adp"]["directos"]) == 12, "no se pasa de 12 nombramientos directos")
	var libre := ""
	for f in adp.panel()["filas"]:
		if String(f["perfil"]) == "" and not bool(f["ratificado"]):
			libre = String(f["id"])
	_check(libre != "" and String(adp.nombrar(libre, "tecnico").get("razon", "")) == "adp_sin_cupos", "sin cupos se rechaza")
	_check(bool(adp.verificar("mantener", libre, "")["ok"]), "sin cupos aún se puede mantener al actual")
	m.terminar_turno()
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	_check((g["entradas"] as Array).filter(func(x: Dictionary) -> bool: return String(x["tipo"]) == "adp").size() == 13, "los 12 nombramientos y la ratificación están en el guardado")
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "el replay con nombramientos es idéntico")
	# La hoja de la interfaz y el aviso del asesor.
	var hoja := PanelNombramientos.crear(m, func(_t: String) -> void: pass, func() -> void: pass)
	root.add_child(hoja)
	_check(hoja.find_children("", "Button", true, false).size() > 0, "la hoja ofrece botones (concurso para los cargos libres)")
	hoja.queue_free()
	# Pasa el plazo.
	for _s in range(int(cfg["semanas_plazo"])):
		for k in ["aprobacion", "capital", "cohesion", "fiscal"]:
			m.estado.indicadores[k] = maxf(m.estado.ind(k), 55.0)
		m.terminar_turno()
		if m.estado.etapa != "gobierno":
			break
	_check(not adp.en_plazo() and adp.cupos_restantes() == 0, "a las 13 semanas se cierra el nombramiento directo")
	_check(String(adp.nombrar(libre, "tecnico").get("razon", "")) == "adp_fuera_de_plazo", "fuera de plazo se rechaza el directo")
	_check(String(adp.mantener(libre).get("razon", "")) == "adp_fuera_de_plazo", "fuera de plazo no se ratifica")
	m.estado.pa_actual = maxi(m.estado.pa_actual, int(cfg["concurso"]["costo_movimientos"]))
	m.estado.indicadores["capital"] = maxf(m.estado.ind("capital"), float(cfg["concurso"]["costo_capital"]) + 1.0)
	var pa := m.estado.pa_actual
	_check(bool(adp.concursar(libre)["ok"]) and m.estado.pa_actual == pa - int(cfg["concurso"]["costo_movimientos"]), "el concurso cuesta movimientos")
	_check(String(adp.concursar(libre).get("razon", "")) == "adp_en_concurso", "no se llama dos veces a concurso")
	for _s in range(int(cfg["concurso"]["semanas"]) + 1):
		for k in ["aprobacion", "capital", "cohesion", "fiscal"]:  # la partida del bot no debe caer en crisis mientras se espera el concurso
			m.estado.indicadores[k] = maxf(m.estado.ind(k), 55.0)
		m.terminar_turno()
	_check(String(m.estado.extra["adp"]["jefes"].get(libre, {}).get("perfil", "")) == String(cfg["concurso"]["perfil"]), "al terminar el concurso asume un jefe técnico")
	# Aviso del asesor al empezar un gobierno con cupos.
	var m2 := _gobierno(datos)
	_check(m2.mod.avisos.pendientes().any(func(a: Dictionary) -> bool: return String(a["tipo"]) == "adp"), "el asesor avisa de los cupos pendientes")
	if _fallos == 0:
		print("PRUEBA DE ALTA DIRECCIÓN PÚBLICA SUPERADA")
	quit(1 if _fallos > 0 else 0)
