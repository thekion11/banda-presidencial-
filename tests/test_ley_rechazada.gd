extends SceneTree
## Una ley que el Congreso rechaza o el Tribunal Constitucional derriba no queda «quemada»: deja de contar como ejecutada, entra en espera
## y puede volver a presentarse, así que su promesa de campaña todavía se puede cumplir. Antes quedaba para siempre en cartas_ejecutadas.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO LEY RECHAZADA: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var rechazadas := 0
	var aprobadas := 0
	for semilla in range(40, 52):
		var m := AyudaV2.gobierno(datos, semilla, [])
		var e := m.estado
		var carta := {}
		for c in datos["cartas"]:
			if c["requisitos"]["ley"] == "reforma_constitucional" and m._cartas_por_id.has(String(c["id"])):
				carta = c
				break
		_check(not carta.is_empty(), "hay una carta de reforma constitucional en el catálogo")
		var id := String(carta["id"])
		e.cartas_ejecutadas[id] = true  # como queda al jugarla desde la mano
		e.proyectos_ley.append({"carta_id": id, "tipo_ley": "reforma_constitucional", "dia_votacion": e.dia_actual, "escala": 1.0, "region": "", "origen": "camara"})
		var capital := e.ind("capital")
		var vistos := m.cartas.resolver_proyectos()
		_check(vistos.size() == 1 and e.proyectos_ley.is_empty(), "el proyecto se vota en su semana")
		if bool(vistos[0]["aprobada"]):
			aprobadas += 1
			_check(e.cartas_ejecutadas.has(id), "aprobada: la ley queda ejecutada")
		else:
			rechazadas += 1
			_check(not e.cartas_ejecutadas.has(id), "rechazada: la ley deja de contar como ejecutada (semilla %d)" % semilla)
			_check(int(e.agenda_rechazos.get(id, 0)) == m.eventos.semana_abs() + int(datos["leyes"]["agenda"]["cooldown_rechazo_semanas"]), "y queda en espera las semanas de los datos")
			_check(e.ind("capital") < capital, "el rechazo sigue costando capital")
		m.cerrar()
	_check(rechazadas > 0, "en 12 semillas alguna reforma constitucional se rechaza (%d rechazadas, %d aprobadas)" % [rechazadas, aprobadas])
	print("LEY RECHAZADA: %s (%d rechazadas, %d aprobadas)" % ["OK" if _fallos == 0 else "%d fallos" % _fallos, rechazadas, aprobadas])
	quit(1 if _fallos > 0 else 0)
