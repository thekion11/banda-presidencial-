extends SceneTree
## §DT-3 (8-dic-2026, dueño: «sip y nuevos pudiendo solucionarlos con ingenio y rapidez»): vuelven las crisis con cuenta regresiva,
## hay crisis nuevas y resolverlas la misma semana (y con la respuesta ingeniosa) rinde más. Sin responder, escalan.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO CRISIS: ", msg)


func _motor(datos: Dictionary) -> MotorTurno:
	var m := AyudaV2.gobierno(datos, 91)
	m.estado.indicadores["aprobacion"] = 50.0
	m.estado.indicadores["capital"] = 50.0
	for r in m.estado.aprobacion_regional.keys():
		m.estado.aprobacion_regional[r] = 50.0
	return m


func _evt(datos: Dictionary, id: String) -> Dictionary:
	for e in datos["eventos"]:
		if String(e["id"]) == id:
			return e
	return {}


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["crisis_rapidas"]
	var nuevas := ["evt_cri_apagon", "evt_cri_ciberataque", "evt_cri_incendio"]
	for id in nuevas + ["evt_ext_derrame", "evt_ext_puente_caido"]:
		var e := _evt(datos, id)
		_check(not e.is_empty() and e.has("plazo") and float(e["peso_sorteo"]) > 0.03, "%s: crisis con cuenta regresiva y más presencia que antes" % id)
	for id in nuevas:
		var ops: Array = _evt(datos, id)["opciones"]
		_check(ops.any(func(o: Dictionary) -> bool: return bool(o.get("ingenio", false))), "%s tiene una respuesta ingeniosa" % id)
	var crisis := _evt(datos, "evt_cri_apagon")
	var ingenio := 0
	var normal := 1
	# 1) Rápida e ingeniosa: la misma semana suma bono_rapidez y bono_ingenio.
	var a := _motor(datos)
	a.eventos.aplicar_evento(crisis)
	var r: Dictionary = a.eventos.decidir("evt_cri_apagon", ingenio)
	_check(bool(r["ok"]) and (r["rapida"] as Array).size() == (cfg["bono_rapidez"] as Array).size() + (cfg["bono_ingenio"] as Array).size(), "rápida e ingeniosa: bono completo (%s)" % str(r.get("rapida")))
	var cap_a := a.estado.ind("capital")
	# 2) Rápida pero no ingeniosa: solo bono_rapidez.
	var b := _motor(datos)
	b.eventos.aplicar_evento(crisis)
	r = b.eventos.decidir("evt_cri_apagon", normal)
	_check(bool(r["ok"]) and (r["rapida"] as Array).size() == (cfg["bono_rapidez"] as Array).size(), "rápida sin ingenio: solo bono de rapidez")
	# 3) Lenta: una semana después no hay bono (pero aún la resuelve a tiempo y no escala).
	var c := _motor(datos)
	c.eventos.aplicar_evento(crisis)
	c.estado.turno_actual += 1
	r = c.eventos.decidir("evt_cri_apagon", ingenio)
	_check(bool(r["ok"]) and (r["rapida"] as Array).is_empty(), "una semana tarde: sin bono")
	var cap_c := c.estado.ind("capital")
	_check(cap_a > cap_c, "responder rápido deja más capital (%.2f frente a %.2f)" % [cap_a, cap_c])
	# 4) La opción que no resuelve no tiene bono y la crisis escala al cumplirse el plazo.
	var d := _motor(datos)
	d.eventos.aplicar_evento(crisis)
	r = d.eventos.decidir("evt_cri_apagon", 2)
	_check((r["rapida"] as Array).is_empty(), "la opción que no resuelve no tiene bono")
	var escalo := false
	for i in int(crisis["plazo"]["semanas"]) + 1:
		for ev in d.terminar_turno():
			escalo = escalo or String(ev["id"]) == String(crisis["plazo"]["evento"])
	_check(escalo, "sin resolverla, la crisis escala")
	for m in [a, b, c, d]:
		m.cerrar()
	print("CRISIS RAPIDAS: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
