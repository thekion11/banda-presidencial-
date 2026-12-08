extends SceneTree
## §EG (dueño, 8-dic-2026, «1a. 2 a, 3 a»): remoción de cargos con reglas reales y rechazo parcial del Tribunal Constitucional.
## Ministros se cambian cuando quieras (mismo ministerio); un jefe ADP removido cuesta capital; Contralor y Fiscal Nacional solo por vía
## legal, con proceso de N semanas, resultado con azar propio y gancho al prosperar; replay idéntico; la hoja «Remover» se arma.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO REMOCION: ", msg)
		_fallos += 1


func _gobierno(datos: Dictionary) -> MotorTurno:
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var m: MotorTurno = null
	var rng := RandomNumberGenerator.new()
	for sd in range(5150, 5170):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Rem", "REM", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	return m


func _tc() -> void:
	## Rechazo parcial: misma tirada, cae con la misma probabilidad y la franja parcial promulga a escala reducida.
	var datos := Datos.cargar_todo()
	var m := Partida.crear(datos, 7, GeneradorPartido.construir_partido("Tc", "TC", "metropolitana", [], datos["ideologia"]))
	var n := 2000
	var cae := 0
	var parcial := 0
	for i in n:
		m.legal.rng.seed = i
		var r := m.legal.resolver_tc("ley_organica_constitucional")
		_check(bool(r["recurso"]), "una LOC siempre pasa por el TC (control preventivo)")
		cae += int(bool(r["cae"]))
		if bool(r["parcial"]):
			parcial += 1
			_check(not bool(r["cae"]) and float(r["escala"]) < 1.0, "parcial: se promulga con efectos reducidos")
	_check(cae > 0 and parcial > 0, "hay rechazos totales (%d) y parciales (%d)" % [cae, parcial])
	m.legal.rng.seed = 1
	_check(not bool(m.legal.resolver_tc("ley_simple").get("parcial", false)), "una ley simple no tiene control preventivo parcial")


func _init() -> void:
	_tc()
	var datos := Datos.cargar_todo()
	var m := _gobierno(datos)
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var rm: MotorRemocion = m.mod.remocion
	var h0 := m.estado.calcular_huella()
	_check(not bool(rm.iniciar_legal("no_existe")["ok"]) and not bool(rm.remover_jefe("sii")["ok"]) and m.estado.calcular_huella() == h0, "lo inválido no cambia nada")
	# Ministro: cualquier otro candidato del mismo ministerio
	var sale := String(m.estado.gabinete[0])
	var entra := ""
	for id in m.catalogo_ministros.keys():
		if bool(rm.verificar("ministro", sale, String(id))["ok"]):
			entra = String(id)
			break
	if entra != "":
		_check(bool(rm.cambiar_ministro(sale, entra)["ok"]) and m.estado.gabinete.has(entra) and not m.estado.gabinete.has(sale), "cambio de ministro")
	# Jefe ADP: nombrar y luego remover con costo
	m.mod.adp.nombrar("sii", "tecnico")
	var cap := m.estado.ind("capital")
	_check(bool(rm.remover_jefe("sii")["ok"]) and m.estado.ind("capital") < cap, "remover un jefe ADP cuesta capital")
	_check(bool(m.mod.adp.verificar("concurso", "sii", "")["ok"]) or m.estado.pa_actual < 1, "el cargo queda para concurso")
	# Autónomos: proceso legal largo e incierto con gancho
	var removidos: Array = []
	rm.al_remover = func(c: String) -> void: removidos.append(c)
	_check(bool(rm.iniciar_legal("fiscal_nacional")["ok"]), "se inicia la remoción del Fiscal Nacional")
	_check(not bool(rm.iniciar_legal("fiscal_nacional")["ok"]), "no se abre dos veces")
	for _s in range(int(datos["leyes"]["remocion"]["autonomos"][1]["semanas"]) + 1):
		m.terminar_turno()
	_check(not (rm.panel()["autonomos"][1]["semanas_restantes"] as int) > 0, "el proceso termina")
	_check(removidos.size() == int(rm.panel()["autonomos"][1]["vacante"]), "el gancho se llama solo si prospera")
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	_check(ValidarGuardado.guardado_valido(g), "guardado válido")
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "el replay con remociones es idéntico")
	var hoja := PanelRemocion.crear(m, func(_t: String) -> void: pass, func() -> void: pass)
	_check(hoja.find_children("*", "Button", true, false).size() > 0, "la hoja «Remover» se arma con botones")
	get_root().size = Vector2i(390, 844)
	get_root().add_child(hoja)
	hoja.size = Vector2(390, 700)
	await process_frame
	for c in hoja.find_children("*", "Control", true, false):
		if (c as Control).is_visible_in_tree() and (c as Control).get_global_rect().end.x > 391.0:
			_check(false, "desborde a 390 px: %s %s" % [(c as Control).name, str((c as Control).get_global_rect())])
			break
	hoja.queue_free()
	print("test_remocion: ", "OK" if _fallos == 0 else "%d fallos" % _fallos)
	quit(1 if _fallos > 0 else 0)
