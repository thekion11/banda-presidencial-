extends SceneTree
## V3-20: paso «Tu personaje» en la afiliación (biografía, rasgos, estilo; la trayectoria propone la habilidad y se puede cambiar),
## Atrás vuelve a las tarjetas, la fundación guarda partido.personaje con la habilidad elegida, y la ficha (pausa y Gabinete) muestra el
## personaje y cambia el estilo una vez por gobierno con la entrada «ext».

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	_correr.call_deferred()


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _correr() -> void:
	Movimiento.forzado = 0
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["personaje"]
	var af := PantallaAfiliacion.new()
	af.datos = datos
	af.size = Vector2(390, 844)
	root.add_child(af)
	await _cuadros(2)
	af._elegir("propio")
	await _cuadros(3)
	var pasos := af.find_children("*", "PasoPersonaje", true, false)
	_check(pasos.size() == 1, "elegir una afiliación abre el paso «Tu personaje»")
	var paso: PasoPersonaje = pasos[0]
	_check(paso.has_meta("atras"), "el paso responde a Atrás")
	for b in paso.find_children("*", "Button", true, false):
		var t: Vector2 = (b as Button).get_global_rect().size
		_check(t.x >= Tema.TACTIL - 0.5 and t.y >= Tema.TACTIL - 0.5, "«%s» mide al menos 44 px (%s)" % [(b as Button).text.left(20), t])
	_check(not paso.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.has_meta("nota_legal")).is_empty(), "rótulo con FilasUI.nota")
	for et in cfg["trayectorias"]["economista"]:
		paso.elegir(et, String(cfg["trayectorias"]["economista"][et]))
	_check(String(paso.pj["habilidad"]) == "economista", "la trayectoria propone la habilidad")
	paso.elegir("habilidad", "comunicador")
	_check(String(paso.pj["habilidad"]) == "comunicador" and paso.propuesta() == "economista", "la habilidad se puede cambiar")
	paso.pj["rasgos"] = []
	paso.elegir("rasgos", "tecnico")
	paso._refrescar()
	_check(paso._continuar.disabled, "con un solo rasgo no se puede continuar")
	paso.elegir("rasgos", "caudillo")
	paso.elegir("rasgos", "austero")
	paso.elegir("rasgos", "pragmatico")
	_check((paso.pj["rasgos"] as Array).size() == int(cfg["rasgos_max"]), "no se pasa del máximo de rasgos")
	paso.elegir("estilo", "ejecutivo")
	_check(not paso._continuar.disabled, "personaje válido: se puede continuar")
	(paso.get_meta("atras") as Callable).call()
	await _cuadros(2)
	_check(af.find_children("*", "PasoPersonaje", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion()).is_empty(), "Atrás vuelve a las tarjetas")
	af._elegir("independiente")
	await _cuadros(2)
	paso = af.find_children("*", "PasoPersonaje", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())[0]
	paso.elegir("habilidad", "gestor")
	paso._nombre.text = "Ana Pérez"
	var recibido := []
	af.elegida.connect(func(k: String, _b: Dictionary) -> void: recibido.append(k))
	paso._continuar.pressed.emit()
	_check(recibido == ["independiente"] and String(af.personaje.get("habilidad", "")) == "gestor" and String(af.personaje["nombre"]) == "Ana Pérez", "Continuar entrega el personaje")
	af.queue_free()
	var pp := PantallaPartido.new()
	pp.datos = datos
	pp.afiliacion = "independiente"
	pp.personaje = af.personaje
	var fundado := []
	pp.fundado.connect(func(p: Dictionary) -> void: fundado.append(p))
	root.add_child(pp)
	await _cuadros(1)
	for q in pp._preguntas():
		pp._responder(q["opciones"][1])
	await _cuadros(1)
	_check(String(pp._habilidad.get_item_metadata(pp._habilidad.selected)) == "gestor" and not pp._habilidad.visible, "la fundación usa la habilidad del personaje")
	pp._fundar()
	_check(fundado.size() == 1 and String(fundado[0]["habilidad"]) == "gestor" and fundado[0].has("personaje"), "el partido guarda personaje y habilidad")
	pp.queue_free()
	# ficha: derivada sin personaje; con personaje en gobierno ofrece cambiar de estilo y registra «ext»
	var m: MotorTurno = Partida.crear(datos, 31, fundado[0])
	m.estado.etapa = "gobierno"
	m.estado.indicadores["capital"] = 80.0
	var avisos := []
	var f := FichaPersonaje.crear(m, func(t: String) -> void: avisos.append(t), func() -> void: pass)
	root.add_child(f)
	await _cuadros(2)
	_check(f.has_meta("atras"), "la ficha se cierra con Atrás")
	var textos := f.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	_check(textos.has("Ana Pérez"), "la ficha muestra el nombre")
	var botones := f.find_children("EstiloPersonaje_*", "Button", true, false)
	_check(botones.size() == (cfg["estilos"] as Dictionary).size() - 1, "ofrece los otros estilos")
	var b: Button = botones[0]
	_check(not b.disabled, "con capital y gobernando el cambio está disponible")
	b.pressed.emit()
	_check(m.mod.personaje.estilo() != String(cfg["estilo_defecto"]) and m.estado.entradas.any(func(e: Dictionary) -> bool: return String(e.get("tipo", "")) == "ext"), "cambiar el estilo registra la entrada")
	_check(textos.any(func(t: String) -> bool: return t.begins_with("Reputación:")), "la ficha muestra la reputación (V3-17)")
	var gestos := f.find_children("Gesto_*", "Button", true, false)
	_check(gestos.size() == 2 * int(cfg["relaciones"]["cantidad"]), "la ficha ofrece gestos con cada figura (V3-18)")
	var ge: Button = gestos[1]
	ge.pressed.emit()
	_check(m.estado.extra["personaje"].has("gesto"), "un gesto desde la ficha queda en el estado")
	for bb in f.find_children("*", "Button", true, false):
		_check((bb as Button).get_global_rect().size.y >= Tema.TACTIL - 0.5, "botón de la ficha ≥ 44 px")
	f.queue_free()
	print("test_personaje_ui: ", "OK" if _fallos == 0 else "%d fallos" % _fallos)
	quit(1 if _fallos > 0 else 0)
