extends SceneTree
## Formato horizontal de escritorio (Disposicion): solo existe en Windows y con la ventana al menos un 20 % más ancha que alta; el vertical
## (teléfono) no cambia. La pantalla del día en horizontal pone el mapa a la izquierda y la mano, el Corrector y el botón a la derecha,
## todo dentro del lienzo y sin que el botón principal se tape.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var M: GDScript = load("res://game/main.gd")
	# La decisión del formato es pura: se prueba sin ventana.
	Disposicion.escritorio = false
	_check(not Disposicion.horizontal(Vector2i(1280, 720)), "fuera de Windows (Android, Linux) nunca hay formato horizontal")
	_check(M.base_para(Vector2i(1280, 720)) == Vector2i(390, 844), "en Android una pantalla ancha (plegable, tablet) sigue en 390×844 con bandas")
	Disposicion.escritorio = true
	_check(Disposicion.horizontal(Vector2i(1280, 720)) and Disposicion.horizontal(Vector2i(2560, 1080)) and Disposicion.horizontal(Vector2i(1200, 1000)), "en Windows una ventana ancha es horizontal")
	_check(not Disposicion.horizontal(Vector2i(450, 974)) and not Disposicion.horizontal(Vector2i(1000, 900)) and not Disposicion.horizontal(Vector2i(0, 0)), "una ventana vertical o casi cuadrada vuelve al formato de teléfono")
	_check(M.aspecto_para(Vector2i(1920, 1080)) == Window.CONTENT_SCALE_ASPECT_EXPAND and M.base_para(Vector2i(1920, 1080)) == Disposicion.BASE, "el lienzo horizontal es 1280×720 y se expande")
	_check(not Disposicion.horizontal(Vector2i(900, 600)) and not Disposicion.horizontal(Vector2i(1400, 500)), "una ventana bajo 960×540 no usa el formato horizontal (la interfaz saldría muy chica)")
	var b1000 := Disposicion.base(Vector2i(1000, 800))
	_check(1000.0 / float(b1000.x) >= 0.99 and 800.0 / float(b1000.y) >= 0.99, "una ventana ancha pero baja (1000×800) no se dibuja bajo escala 1 (lienzo %s)" % b1000)
	var b720 := Disposicion.base(Vector2i(1280, 720))
	var b768 := Disposicion.base(Vector2i(1366, 768))
	_check(b720.y == 640 and b768.y == 668, "en una ventana chica el lienzo se reduce para ampliar la interfaz (720 -> %s, 768 -> %s)" % [b720, b768])
	_check(1280.0 / float(b720.x) >= 1.1 and 720.0 / float(b720.y) >= 1.1, "a 1280×720 la interfaz se dibuja al menos un 10 %% más grande (escala %s)" % (720.0 / float(b720.y)))
	_check(Disposicion.base(Vector2i(1920, 1080)) == Disposicion.BASE and Disposicion.base(Vector2i(3840, 2160)) == Disposicion.BASE and Disposicion.base(Vector2i(960, 540)).y >= 640, "en pantallas grandes el lienzo es 1280×720 y nunca baja de 640 de alto")
	_check(M.base_para(Vector2i(450, 974)) == Vector2i(390, 844) or M.base_para(Vector2i(450, 974)).x == 390, "la ventana vertical de escritorio usa el lienzo de teléfono")
	# Pantalla del día en horizontal.
	root.size = Vector2i(1280, 720)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND  # en headless Main no fija el lienzo (las pruebas lo simulan): se hace aquí
	root.content_scale_size = Disposicion.base(Vector2i(1280, 720))
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20260415, partido)
	main.motor = m
	main.mostrar_dia()
	await _cuadros(4)
	var dia: PantallaDia = main._pantalla
	var lienzo := Rect2(Vector2.ZERO, root.get_visible_rect().size)  # coordenadas lógicas (el lienzo ya no es la ventana en píxeles)
	var mapa := dia._mapa.get_global_rect()
	var mano := dia._mano.get_global_rect()
	var boton := dia._btn_jugar.get_global_rect()
	_check(mapa.size.x >= 400 and mapa.size.y >= 400, "el mapa es grande en horizontal (%s)" % mapa.size)
	_check(mapa.end.x <= mano.position.x + 1.0, "el mapa queda a la izquierda de la mano")
	_check(boton.position.x >= mapa.end.x - 1.0, "el botón principal está en la columna derecha")
	_check(lienzo.encloses(boton) and lienzo.encloses(mano), "mano y botón principal quedan dentro de la ventana")
	_check(boton.size.y >= 44.0, "el botón principal mantiene la zona táctil de 44 px")
	_check(not mano.intersects(boton.grow(-2.0)), "la mano no tapa el botón principal")
	_check(boton.end.y <= dia._nav.get_global_rect().position.y + 1.0, "el botón principal no queda bajo la barra de navegación (%s / %s)" % [boton.end.y, dia._nav.get_global_rect().position.y])
	for ventana in [Vector2i(1366, 768), Vector2i(960, 540), Vector2i(1920, 1080)]:  # alturas con y sin la disposición compacta
		root.size = ventana
		root.content_scale_size = Disposicion.base(ventana)
		main.mostrar_dia()
		await _cuadros(4)
		var d2: PantallaDia = main._pantalla
		var l2 := Rect2(Vector2.ZERO, root.get_visible_rect().size)
		var b2 := d2._btn_jugar.get_global_rect()
		_check(l2.encloses(b2) and b2.end.y <= d2._nav.get_global_rect().position.y + 1.0 and b2.size.y >= 44.0, "con la ventana %s el botón principal cabe y no queda bajo la barra (%s)" % [ventana, b2])
		_check(l2.encloses(d2._mano.get_global_rect()), "con la ventana %s la mano cabe en el lienzo" % ventana)
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Disposicion.base(Vector2i(1280, 720))
	main.mostrar_dia()
	await _cuadros(4)
	dia = main._pantalla
	# Congreso: en horizontal las cámaras van a la izquierda y la tramitación a la derecha, sin pasar del ancho de lectura.
	dia._abrir_panel("congreso")
	await _cuadros(4)
	var etiquetas: Array = dia._zona_panel.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree())
	var camara := etiquetas.filter(func(l: Label) -> bool: return l.text.begins_with("Cámara"))
	var tramita := etiquetas.filter(func(l: Label) -> bool: return l.text.begins_with("Proyectos en tramitación"))
	_check(not camara.is_empty() and not tramita.is_empty(), "el panel de Congreso muestra las cámaras y los proyectos en tramitación")
	if not camara.is_empty() and not tramita.is_empty():
		_check((tramita[0] as Label).get_global_rect().position.x > (camara[0] as Label).get_global_rect().end.x - 60.0, "los proyectos en tramitación quedan a la derecha de las cámaras")
	dia._abrir_panel("gabinete")
	await _cuadros(4)
	_check(not dia._mapa.get_parent().visible, "en horizontal el panel de Gabinete cubre toda la vista (no deja ver el mapa debajo)")
	_check(Disposicion.margen_lateral(dia, 1280.0) == 0.0, "la pantalla del día ocupa todo el ancho")
	dia._abrir_panel("mapa")
	# Hojas de delegar y de balas de plata: cuadros centrados, dentro del lienzo y legibles (no palabras apiladas letra por letra).
	var lienzo_h := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	var hoja_d: Control = PanelDelegar.crear(main.motor, 0, "", func(_r = null) -> void: pass)
	dia._capa.add_child(hoja_d)
	await _cuadros(4)
	var caja_d: Control = hoja_d.get_child(1)
	_check(lienzo_h.encloses(caja_d.get_global_rect()) and absf(caja_d.get_global_rect().get_center().x - lienzo_h.get_center().x) < 2.0, "la hoja de delegar es un cuadro centrado dentro del lienzo (%s)" % caja_d.get_global_rect())
	var cancelar_d: Array = hoja_d.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Cancelar")
	var delegar_d: Array = hoja_d.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.begins_with("Delegar"))
	_check(not cancelar_d.is_empty() and not delegar_d.is_empty() and absf((cancelar_d[0] as Button).get_global_rect().position.y - (delegar_d[0] as Button).get_global_rect().position.y) < 2.0, "en la hoja de delegar los dos botones van en una fila")
	hoja_d.queue_free()
	var hoja_b: Control = PanelBalas.crear(main.motor, func(_m = null) -> void: pass)
	dia._capa.add_child(hoja_b)
	await _cuadros(4)
	var caja_b: Control = hoja_b.get_child(1)
	_check(lienzo_h.encloses(caja_b.get_global_rect()), "la hoja de balas de plata queda dentro del lienzo (%s)" % caja_b.get_global_rect())
	var grillas: Array = hoja_b.find_children("*", "GridContainer", true, false)
	_check(not grillas.is_empty(), "las balas de plata van en una grilla de dos columnas")
	if not grillas.is_empty():
		var angostas := (grillas[0] as Control).get_children().filter(func(t: Control) -> bool: return t.size.x < 250.0)
		_check(angostas.is_empty(), "cada tarjeta de bala es ancha y legible (%d angostas)" % angostas.size())
	hoja_b.queue_free()
	# Afiliación: tres opciones lado a lado y en una columna de lectura.
	main.mostrar_afiliacion()
	await _cuadros(4)
	var af: Control = main._pantalla
	var ops: Array = af.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.begins_with("Fundar") or b.text.begins_with("Candidatura") or b.text.begins_with("Entrar") or String(b.name).begins_with("OpcionAfiliacion_"))
	_check(ops.size() == 3, "la afiliación ofrece tres opciones (%d)" % ops.size())
	if ops.size() == 3:
		var r0: Rect2 = (ops[0] as Button).get_global_rect()
		var r1: Rect2 = (ops[1] as Button).get_global_rect()
		_check(absf(r0.position.y - r1.position.y) < 2.0 and r1.position.x > r0.end.x - 1.0, "las tres opciones de afiliación van en una fila")
	_check(is_equal_approx(Disposicion.margen_lateral(af, 1280.0), 140.0), "la afiliación se lee en 1000 px centrados (margen %s)" % Disposicion.margen_lateral(af, 1280.0))
	# Capas y menú: el contenido se centra en un ancho de lectura y el botón de pie queda bajo esa columna.
	var ancho_logico := root.get_visible_rect().size.x
	_check(is_equal_approx(Disposicion.lado(16.0, 760.0), (ancho_logico - 760.0) * 0.5), "en horizontal el margen deja el contenido en 760 px (%s)" % Disposicion.lado(16.0, 760.0))
	_check(Disposicion.lado(16.0, 5000.0) == 16.0, "si la ventana es más angosta que el ancho de lectura el margen no baja de su base")
	var pie := FilasUI.boton_pie("Volver", 760.0)
	_check(is_equal_approx(pie.offset_left, Disposicion.lado(16.0, 760.0)) and is_equal_approx(pie.offset_right, -pie.offset_left), "el botón de pie queda bajo la columna de lectura")
	pie.free()
	main.mostrar_menu()
	await _cuadros(4)
	var nueva: Array = main._pantalla.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Nueva partida")
	_check(not nueva.is_empty() and (nueva[0] as Button).get_global_rect().size.x <= 540.0 and (nueva[0] as Button).get_global_rect().end.x < ancho_logico * 0.6, "en horizontal el menú va en una columna a la izquierda (no a todo el ancho)")
	# Cruce de formato con la afiliación abierta: se rearma en el formato nuevo (antes quedaba con el margen y el diseño viejos).
	main.mostrar_afiliacion()
	await _cuadros(4)
	Disposicion.escritorio = false
	main._rehacer_otra_pantalla()
	await _cuadros(4)
	var ops2: Array = main._pantalla.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.begins_with("Fundar") or b.text.begins_with("Candidatura") or b.text.begins_with("Entrar") or String(b.name).begins_with("OpcionAfiliacion_"))
	if ops2.size() == 3:
		_check((ops2[1] as Button).get_global_rect().position.y > (ops2[0] as Button).get_global_rect().position.y + 20.0, "al volver a vertical la afiliación se rearma con las opciones en columna")
	else:
		_check(false, "la afiliación rearmada ofrece tres opciones (%d)" % ops2.size())
	# El día se rearma al cruzar de formato aunque haya una capa abierta: reintenta hasta poder.
	Disposicion.escritorio = false
	root.size = Vector2i(390, 844)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP_WIDTH
	root.content_scale_size = Vector2i(390, 844)
	main.motor = Partida.crear(d, 20260415, partido)  # el menú soltó la partida anterior: se arma otra, como al continuar
	main.mostrar_dia()
	await _cuadros(4)
	var dia_v: PantallaDia = main._pantalla
	for h in dia_v._capa.get_children():  # el tutorial del primer día no cuenta como capa del caso
		if h != dia_v._toast:
			h.queue_free()
	await _cuadros(2)
	var capa_extra := Control.new()
	dia_v._capa.add_child(capa_extra)
	Disposicion.escritorio = true
	root.size = Vector2i(1280, 720)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_size = Disposicion.base(Vector2i(1280, 720))
	var id_viejo := dia_v.get_instance_id()
	main._rehacer_dia()
	await _cuadros(2)
	_check(main._pantalla.get_instance_id() == id_viejo, "con una capa abierta el día no se rearma todavía")
	capa_extra.queue_free()
	await create_timer(1.0).timeout
	_check(main._pantalla.get_instance_id() != id_viejo and (main._pantalla as PantallaDia)._horizontal, "al cerrarse la capa el día se rearma en el formato horizontal (reintento)")
	# Vertical: el mismo día vuelve al formato de teléfono.
	var fuera := InputEventMouseMotion.new()  # el ratón sale de la barra antes de girar : en headless queda quieto sobre «Gabinete», que ahora tiene pista (#29), y girar con la pista pendiente sobre un botón que se libera cierra Godot 4.7 (señal 11); en Windows real el ratón se mueve al cambiar el tamaño de la ventana
	fuera.position = Vector2(-50.0, -50.0)
	Input.parse_input_event(fuera)
	await _cuadros(1)
	Disposicion.escritorio = false
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP_WIDTH
	root.content_scale_size = Vector2i(390, 844)
	root.size = Vector2i(390, 844)
	main.mostrar_dia()
	await _cuadros(4)
	dia = main._pantalla
	_check(Disposicion.lado(16.0, 760.0) == 16.0 and FilasUI.boton_pie("x", 760.0).offset_left == 16.0, "en vertical los márgenes de las capas no cambian")
	_check(dia._mano.get_global_rect().position.x < 60.0 and dia._mapa.get_global_rect().size.x >= 300.0, "sin formato horizontal el día conserva la columna de teléfono")
	if _fallos == 0:
		print("HORIZONTAL OK")
	quit(1 if _fallos > 0 else 0)
