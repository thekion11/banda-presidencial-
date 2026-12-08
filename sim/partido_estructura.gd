class_name PartidoEstructura
extends RefCounted
## Partido estructurado (etapa 5 de docs/DISENO_CONGRESO_ELECCION.md, docs/DECISIONES.md §DY): en la etapa previa el jugador elige el
## estilo de la directiva central (una vez), pone un cabeza de lista por región (figura local, rostro nacional o dirigente) y ve crecer
## la militancia; tras la elección parlamentaria cobra un aporte estatal por voto (en capital). Real: directiva y afiliados (Ley 18.603),
## aporte por voto (Ley 19.884); cifras ilustrativas en data/leyes.json › partido_estructura.
## Estado: estado.extra["partido_org"] = {ciclo, directiva, figuras: {region: tipo}, militantes, fondos}. Solo existe con etapa previa.

var _ref: WeakRef  # referencia débil: evita el ciclo RefCounted motor <-> módulo
var m: MotorTurno:
	get:
		return _ref.get_ref() as MotorTurno


func _init(p_motor: MotorTurno) -> void:
	_ref = weakref(p_motor)


func cfg() -> Dictionary:
	## Fila data/leyes.json › partido_estructura ({} si no existe).
	return m.catalogo_leyes.get("partido_estructura", {})


func iniciar() -> void:
	## Al empezar la etapa previa: crea la estructura del partido con la militancia inicial.
	if not bool(cfg().get("activo", false)) or m.estado.etapa != "previa":
		return
	m.estado.extra["partido_org"] = {"ciclo": m.estado.ciclo, "directiva": "", "figuras": {}, "militantes": float(cfg()["militancia_inicial"]), "fondos": -1.0}


func _st() -> Dictionary:
	var st: Dictionary = m.estado.extra.get("partido_org", {})
	return st if int(st.get("ciclo", -1)) == m.estado.ciclo else {}


func activa() -> bool:
	## true si este periodo tiene partido estructurado (partida nueva con etapa previa).
	return not _st().is_empty()


func directiva() -> String:
	## Estilo de directiva elegido («tecnica», «territorial», «mediatica») o vacío.
	return String(_st().get("directiva", ""))


func figura(region: String) -> String:
	## Tipo de cabeza de lista de la región o vacío.
	return String(_st().get("figuras", {}).get(region, ""))


func militantes() -> int:
	## Afiliados al partido (ilustrativo).
	return int(_st().get("militantes", 0.0))


func _rostros() -> int:
	var n := 0
	for r in _st().get("figuras", {}):
		n += 1 if String(_st()["figuras"][r]) == "nacional" else 0
	return n


func verificar(accion: String, region: String, valor: String) -> Dictionary:
	## {ok} o {ok: false, razon}: directiva una vez; figura solo en regiones con lista inscrita y con tope de rostros nacionales.
	if not activa() or m.estado.etapa != "previa" or not m.mod.previa.inscripcion_abierta():
		return {"ok": false, "razon": "fuera_de_previa"}
	if accion == "directiva":
		if directiva() != "":
			return {"ok": false, "razon": "directiva_elegida"}
		return {"ok": true} if cfg()["directivas"].has(valor) else {"ok": false, "razon": "opcion_invalida"}
	if accion != "figura" or not cfg()["figuras"].has(valor):
		return {"ok": false, "razon": "opcion_invalida"}
	if m.mod.previa.lista(region).is_empty():
		return {"ok": false, "razon": "sin_lista"}
	if figura(region) == valor:
		return {"ok": false, "razon": "opcion_invalida"}
	if valor == "nacional" and _rostros() >= int(cfg()["max_rostros_nacionales"]):
		return {"ok": false, "razon": "rostros_agotados", "maximo": int(cfg()["max_rostros_nacionales"])}
	var costo := float(cfg()["figuras"][valor].get("costo_capital", 0.0))
	if costo > m.estado.ind("capital"):
		return {"ok": false, "razon": "capital_rostro"}
	return {"ok": true}


func actuar(accion: String, region: String, valor: String) -> Dictionary:
	## Elige la directiva o un cabeza de lista. Sin costo en movimientos; se registra la entrada «partido_org».
	var v := verificar(accion, region, valor)
	if not bool(v["ok"]):
		return v
	m.estado.registrar_entrada("partido_org", {"accion": accion, "region": region, "valor": valor})
	var st := _st()
	var motivo := "Estructura del partido"
	if accion == "directiva":
		st["directiva"] = valor
		m.fx.sumar_ind("cohesion", float(cfg()["directivas"][valor].get("cohesion", 0.0)), motivo)
	else:
		var f: Dictionary = cfg()["figuras"][valor]
		(st["figuras"] as Dictionary)[region] = valor
		m.fx.sumar_ind("capital", -float(f.get("costo_capital", 0.0)), motivo)
		m.fx.sumar_ind("cohesion", float(f.get("cohesion", 0.0)), motivo)
	m.estado.registrar_accion("partido_org", {"accion": accion, "region": region, "valor": valor})
	return {"ok": true}


func calidad_extra() -> float:
	## Preparación extra por carta jugada en la etapa previa (directiva técnica).
	return float(cfg()["directivas"].get(directiva(), {}).get("calidad_extra", 0.0)) if activa() else 0.0


func bono(region: String) -> float:
	## Puntos de voto que la estructura suma a la lista de la región: directiva, cabeza de lista y militancia (con tope).
	if not activa():
		return 0.0
	var c := cfg()
	var b := float(c["directivas"].get(directiva(), {}).get("bono_voto", 0.0))
	b += float(c["figuras"].get(figura(region), {}).get("bono_voto", 0.0))
	return b + minf(float(c["tope_bono_militancia"]), float(militantes()) / float(c["militantes_por_punto_voto"]))


func semana() -> void:
	## Cierre de semana de la etapa previa o de la campaña: la militancia crece con la aprobación (y la directiva mediática).
	var st := _st()
	if st.is_empty() or int(st.get("fondos", -1.0)) >= 0:
		return
	var tasa := float(cfg()["militancia_semanal_por_aprobacion"]) * (1.0 + float(cfg()["directivas"].get(directiva(), {}).get("militancia_extra", 0.0)))
	st["militantes"] = float(st["militantes"]) + tasa * m.estado.ind("aprobacion")


func cobrar_fondos(resultado: Dictionary) -> float:
	## Tras la elección parlamentaria: aporte estatal por voto de tus listas (votos ilustrativos por región), en capital y con tope.
	var st := _st()
	if st.is_empty() or float(st["fondos"]) >= 0.0:
		return 0.0
	var votos := 0.0
	for r in m.regiones.catalogo:
		var pr: Dictionary = resultado.get("por_region", {}).get(String(r["id"]), {})
		votos += float(pr.get("voto_lista", 0.0)) / 100.0 * float(r["poblacion_miles"]) * float(cfg()["electores_por_mil_habitantes"])
	var fondos := minf(float(cfg()["tope_fondos_capital"]), votos * float(cfg()["aporte_por_voto_capital"]))
	st["fondos"] = fondos
	st["votos"] = votos
	m.fx.sumar_ind("capital", fondos, "Aporte estatal por voto")
	return fondos


func vista() -> Dictionary:
	## Resumen para la interfaz.
	return {"directiva": directiva(), "militantes": militantes(), "rostros": _rostros(), "fondos": float(_st().get("fondos", -1.0)), "votos": float(_st().get("votos", 0.0))}
