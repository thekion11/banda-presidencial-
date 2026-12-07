extends SceneTree
## P07-06 (docs/PEDIDOS_07DIC.md): «Empujar una promesa» en los movimientos internos. El canje pone la carta de la promesa en la mano y
## quita la elegida, cobra el costo, respeta el tope por mandato, rechaza lo inválido sin cambiar nada, no ofrece promesas cumplidas ni
## leyes, se reproduce idéntico desde el guardado y el botón del panel funciona.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO CANJE: ", msg)
		_fallos += 1


func _partido(datos: Dictionary) -> Dictionary:
	var r: Array[Dictionary] = []
	for p in datos["ideologia"]["preguntas"]:
		r.append(p["opciones"][1])
	var pa := GeneradorPartido.construir_partido("Canje", "CAN", "metropolitana", r, datos["ideologia"])
	pa["dificultad"] = "facil"
	return pa


func _hasta_gobierno(datos: Dictionary, semilla: int) -> MotorTurno:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var m := Partida.crear(datos, semilla, _partido(datos))
	for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
		Bots.jugar_turno(m, "completo", rng)
		m.terminar_turno()
	return m if Bots.elegir(m, datos, "completo", rng) else null


func _canjeables(m: MotorTurno) -> Array[String]:
	var res: Array[String] = []
	for p in m.mod.canje.promesas():
		if String(p["motivo"]) == "":
			res.append(String(p["carta_id"]))
	return res


func _foto(m: MotorTurno) -> String:
	var e := m.estado
	var mano := e.mano.map(func(c: Dictionary) -> String: return String(c["id"]))
	return JSON.stringify([mano, e.descarte.size(), e.mazo.size(), e.internos_actual, e.ind("capital"), e.coalicion, e.extra.get("canje_promesa", {}), e.entradas.size()])


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["internos_promesas"]
	var m: MotorTurno = null
	for s in range(1, 60):
		var c := _hasta_gobierno(datos, 7000 + s)
		if c != null and _canjeables(c).size() >= 2:
			m = c
			break
	_check(m != null, "hay una partida de gobierno con promesas canjeables")
	if m == null:
		quit(1)
		return
	var canje: MotorCanjePromesa = m.mod.canje
	var est := m.estado
	var cap0 := est.ind("capital")
	var cid := _canjeables(m)[0]
	# rechazos sin cambio de estado
	var antes := _foto(m)
	for caso in [[-1, cid, "capital", "canje_invalido"], [99, cid, "capital", "canje_invalido"], [0, "no_existe", "capital", "canje_promesa_no_pendiente"],
			[0, cid, "nadie", "canje_pago_invalido"]]:
		var r := canje.canjear(int(caso[0]), String(caso[1]), String(caso[2]))
		_check(not bool(r["ok"]) and String(r["razon"]) == String(caso[3]), "rechazo %s (dio %s)" % [caso[3], r.get("razon", "ok")])
		_check(not Razones.texto(r).begins_with("No se pudo"), "la razón %s tiene texto propio" % caso[3])
	var interno := est.internos_actual
	est.internos_actual = 0
	_check(String(canje.canjear(0, cid, "capital")["razon"]) == "movimientos_insuficientes", "sin internos no hay canje")
	est.internos_actual = interno
	est.indicadores["capital"] = 0.0
	_check(String(canje.canjear(0, cid, "capital")["razon"]) == "canje_sin_capital", "sin capital no se paga con capital")
	est.indicadores["capital"] = cap0
	_check(_foto(m) == antes, "los rechazos no cambian nada")
	# canje correcto
	var sale := String(est.mano[0]["id"])
	var pago := PanelCanjePromesa.pago_sugerido(m)
	var sat0: Dictionary = est.coalicion.duplicate(true)
	var r := canje.canjear(0, cid, pago)
	_check(bool(r["ok"]), "el canje funciona (pago %s)" % pago)
	_check(String(est.mano[0]["id"]) == cid, "la carta de la promesa entra a la mano")
	_check(est.descarte.has(sale) and not est.mano.any(func(c: Dictionary) -> bool: return String(c["id"]) == sale and sale != cid), "la carta entregada sale de la mano al descarte")
	_check(est.internos_actual == interno - int(cfg["costo_internos"]), "cobra los movimientos internos")
	if pago == "capital":
		_check(is_equal_approx(est.ind("capital"), cap0 - float(cfg["costo_capital"])), "cobra el capital")
	else:
		_check(is_equal_approx(float(est.coalicion[pago]["satisfaccion"]), float(sat0[pago]["satisfaccion"]) - float(cfg["costo_satisfaccion"])), "cobra la satisfacción del aliado")
	_check(canje.usados() == 1, "cuenta el canje")
	# guardado y replay idéntico
	var g: Dictionary = JSON.parse_string(JSON.stringify(est.exportar_guardado()))
	_check(ValidarGuardado.guardado_valido(g), "el guardado con canje es válido")
	_check(g["entradas"].any(func(e: Dictionary) -> bool: return String(e["tipo"]) == "canje_promesa"), "el canje queda en el guardado")
	var m2 := Partida.reproducir(datos, g)
	_check(m2 != null and JSON.stringify(m2.estado.entradas) == JSON.stringify(est.entradas) and _foto(m2) == _foto(m), "replay: mismas entradas")
	if m2 != null:
		var a := m2.estado.mano.map(func(c: Dictionary) -> String: return String(c["id"]))
		var b := est.mano.map(func(c: Dictionary) -> String: return String(c["id"]))
		_check(a == b and m2.mod.canje.usados() == canje.usados(), "replay: misma mano y mismo contador")
	_check(String(canje.motivo_promesa(cid)) == "canje_ya_en_mano", "ya en la mano: no se vuelve a ofrecer")
	# pago con un aliado
	if not est.coalicion.is_empty():
		var aliado := String(est.coalicion.keys()[0])
		est.coalicion[aliado]["satisfaccion"] = 60.0
		var otra := _canjeables(m)
		if not otra.is_empty():
			est.internos_actual = 3
			var ra := canje.canjear(1, otra[0], aliado)
			_check(bool(ra["ok"]) and is_equal_approx(float(est.coalicion[aliado]["satisfaccion"]), 60.0 - float(cfg["costo_satisfaccion"])), "pagar con un aliado baja su satisfacción")
	# promesa cumplida no se ofrece
	m.fx.marcar_cumplida(cid)
	_check(not canje.promesas().any(func(p: Dictionary) -> bool: return String(p["carta_id"]) == cid), "promesa cumplida no se ofrece")
	# leyes: van por la agenda
	for p in est.promesas_pendientes():
		var carta: Dictionary = m._cartas_por_id.get(String(p["carta_id"]), {})
		if not carta.is_empty() and carta["requisitos"]["ley"] != null and not est.cartas_ejecutadas.has(String(p["carta_id"])):
			_check(canje.motivo_promesa(String(p["carta_id"])) == "canje_es_ley", "las leyes no se canjean")
	# tope por mandato
	est.extra["canje_promesa"] = {"ciclo": est.ciclo, "usados": int(cfg["tope_por_mandato"])}
	est.internos_actual = 3
	var quedan := _canjeables(m)
	if not quedan.is_empty():
		var f := _foto(m)
		_check(String(canje.canjear(0, quedan[0], "capital")["razon"]) == "canje_sin_cupo", "respeta el tope por mandato")
		_check(_foto(m) == f, "el tope no cambia nada")
	est.extra["canje_promesa"] = {"ciclo": est.ciclo - 1, "usados": int(cfg["tope_por_mandato"])}
	_check(canje.restantes() == int(cfg["tope_por_mandato"]), "el tope se renueva con el mandato")
	# botón del panel
	quedan = _canjeables(m)
	if not quedan.is_empty():
		est.internos_actual = 3
		var mensajes: Array[String] = []
		var panel := PanelCanjePromesa.crear(m, func(res: Dictionary, ok: String) -> void: mensajes.append(ok if bool(res["ok"]) else Razones.texto(res)))
		var boton := panel.find_child("Canje_%s_0" % quedan[0], true, false) as Button
		_check(boton != null, "el panel ofrece el canje")
		if boton != null:
			boton.pressed.emit()
			_check(String(est.mano[0]["id"]) == quedan[0] and mensajes.size() == 1 and mensajes[0].begins_with("Canje hecho"), "el botón hace el canje")
		panel.free()
	if _fallos == 0:
		print("PRUEBA DE CANJE DE PROMESA SUPERADA")
	quit(1 if _fallos > 0 else 0)
