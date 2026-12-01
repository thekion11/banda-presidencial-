extends SceneTree
## Juego sin fin (§CN): cada gobierno de la carrera tiene su elección de mitad de mandato, en la misma semana del mandato y con la fecha del
## calendario de ese periodo. El primer gobierno no cambia (fechas de Servel de los datos).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO INTERMEDIAS CARRERA: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var c: Dictionary = datos["leyes"]["intermedias"]
	_check(bool(c["repetir_cada_gobierno"]), "los datos piden repetir la elección en cada gobierno")
	var fila: Dictionary = c["elecciones"][0]
	# 1) Primer gobierno: igual que siempre.
	var m := AyudaV2.gobierno(datos, 21, [])
	var e := m.estado
	var t1: int = m.intermedias.turno_de(String(fila["fecha"]))
	var t2: int = m.intermedias.turno_de(String(fila["fecha_segunda"]))
	var p := m.intermedias.proxima()
	_check(String(p["fecha_iso"]) == String(fila["fecha"]) and int(p["turno"]) == t1, "primer gobierno: la fecha y la semana de los datos")
	# 2) Un gobierno posterior de la carrera (ciclo 5, tras 3 periodos cerrados): misma semana del mandato, fecha del calendario del periodo.
	e.ciclo = 5
	e.dias_carrera = (208 + 26 + 9 + 208 + 26 + 9) * e.dias_por_turno
	e.intermedias = {}
	p = m.intermedias.proxima()
	_check(not p.is_empty() and int(p["turno"]) == t1 and int(p["turno_segunda"]) == t2, "gobierno posterior: hay elección, en las mismas semanas del mandato")
	var lunes := Time.get_unix_time_from_datetime_string(Barras.fecha_iso(datos["leyes"], "gobierno", t1, (t1 - 1) * e.dias_por_turno + 1, e.ciclo, e.dias_carrera) + "T00:00:00")
	var dia_voto := Time.get_unix_time_from_datetime_string(String(p["fecha_iso"]) + "T00:00:00")
	_check(dia_voto >= lunes and dia_voto < lunes + e.dias_por_turno * 86400, "su fecha cae dentro de la semana %d del calendario de ese periodo (%s)" % [t1, p["fecha_iso"]])
	_check(String(p["fecha_iso"]) != String(fila["fecha"]) and int(String(p["fecha_iso"]).left(4)) > int(String(fila["fecha"]).left(4)), "y no repite la fecha de 2028")
	_check(Time.get_datetime_dict_from_datetime_string(String(p["fecha_iso"]), true)["weekday"] == 0, "sigue cayendo en domingo")
	# 3) Se resuelve al cerrar esa semana y deja el resultado con su fecha.
	e.turno_actual = t1
	m.intermedias.avanzar()
	var r := m.intermedias.resultado()
	_check(not r.is_empty() and int(r["vuelta"]) == 1 and String(r["fecha_iso"]) == String(p["fecha_iso"]) and (r["regiones"] as Array).size() == 16, "la primera vuelta se resuelve en su semana, con las 16 regiones")
	if bool(e.intermedias.get("segunda_pendiente", false)):
		e.turno_actual = t2
		m.intermedias.avanzar()
		_check(int(m.intermedias.resultado()["vuelta"]) == 2 and String(m.intermedias.resultado()["fecha_iso"]) == String(p["segunda_iso"]), "y la segunda votación, cuatro semanas después")
	_check(m.intermedias.proxima().is_empty() or int(m.intermedias.proxima()["turno"]) == t2, "después no queda otra votación en el mandato")
	# 4) Fuera del gobierno no hay elección intermedia.
	e.etapa = "oposicion"
	_check(m.intermedias.proxima().is_empty(), "en oposición no hay elección de mitad de mandato")
	m.cerrar()
	print("INTERMEDIAS CARRERA: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
