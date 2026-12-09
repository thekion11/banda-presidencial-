extends SceneTree
## D14 b (dueño, 9-dic-2026): tras una ley rechazada se puede «reingresar una versión reducida» sin esperar: menos efecto, menos costo,
## algo más de apoyo y una sola vez por carta. Sin rechazo reciente no se puede; la entrada del guardado es válida y se reproduce igual.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO REINGRESO REDUCIDO: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["agenda"]["reingreso_reducido"]
	_check(float(cfg["escala_efecto"]) < 1.0 and float(cfg["factor_costo"]) < 1.0 and float(cfg["bono_votos"]) > 0.0, "la versión reducida tiene menos efecto, menos costo y algo más de apoyo")
	var probados := 0
	for semilla in range(300, 312):
		var m := AyudaV2.gobierno(datos, semilla, [])
		var e := m.estado
		var cat := m.agenda.agenda_catalogo()
		var id := ""
		for c in cat:
			if m.costo_carta(m._cartas_por_id[c["carta_id"]]) >= 2:
				id = String(c["carta_id"])
				break
		if id == "":
			m.cerrar()
			continue
		probados += 1
		_check(String(m.agenda.puede_reingresar(id)["razon"]) == "sin_rechazo_reciente", "sin rechazo no hay reingreso")
		m.agenda.liberar_rechazada(id)  # como queda tras la derrota en el Congreso
		_check(m.agenda.en_espera(id), "la ley rechazada queda en espera")
		_check(m.agenda.reingresables().any(func(r: Dictionary) -> bool: return String(r["carta_id"]) == id), "aparece en la lista de reingresables")
		var completa := m.costo_carta(m._cartas_por_id[id])
		e.pa_actual = 10
		var cap := e.ind("capital")
		var r := m.agenda.reingresar_reducida(id)
		_check(bool(r["ok"]), "el reingreso reducido se acepta (semilla %d: %s)" % [semilla, str(r.get("razon", ""))])
		_check(int(r["costo"]) < completa and e.pa_actual == 10 - int(r["costo"]), "cuesta menos movimientos que la versión completa (%d de %d)" % [int(r.get("costo", -1)), completa])
		_check(e.ind("capital") <= cap, "no regala capital")
		var p: Dictionary = {}
		for x in e.agenda:
			if String(x["carta_id"]) == id:
				p = x
		_check(not p.is_empty() and bool(p.get("reducida", false)) and float(p["recargo_extra"]) < 0.0, "entra a la agenda marcada como reducida y con bono de votos")
		_check(not m.agenda.en_espera(id), "ya no está en espera: está en trámite")
		# si vuelve a caer, no hay segundo reingreso
		e.agenda = e.agenda.filter(func(x: Dictionary) -> bool: return String(x["carta_id"]) != id)
		m.agenda.liberar_rechazada(id)
		_check(String(m.agenda.puede_reingresar(id)["razon"]) == "ya_reingresada", "solo un reingreso por carta")
		_check(ValidarGuardado.entrada_valida(e.entradas.filter(func(x: Dictionary) -> bool: return x["tipo"] == "reingresar")[0]), "la entrada «reingresar» es válida para el guardado")
		m.cerrar()
	_check(probados >= 5, "se probó en varias semillas (%d)" % probados)
	print("REINGRESO REDUCIDO: %s (%d semillas)" % ["OK" if _fallos == 0 else "%d fallos" % _fallos, probados])
	quit(1 if _fallos > 0 else 0)
