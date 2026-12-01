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
	_check(M.base_para(Vector2i(450, 974)) == Vector2i(390, 844) or M.base_para(Vector2i(450, 974)).x == 390, "la ventana vertical de escritorio usa el lienzo de teléfono")
	# Pantalla del día en horizontal.
	root.size = Vector2i(1280, 720)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND  # en headless Main no fija el lienzo (las pruebas lo simulan): se hace aquí
	root.content_scale_size = Disposicion.BASE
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
	var lienzo := Rect2(Vector2.ZERO, Vector2(root.size))
	var mapa := dia._mapa.get_global_rect()
	var mano := dia._mano.get_global_rect()
	var boton := dia._btn_jugar.get_global_rect()
	_check(mapa.size.x >= 400 and mapa.size.y >= 400, "el mapa es grande en horizontal (%s)" % mapa.size)
	_check(mapa.end.x <= mano.position.x + 1.0, "el mapa queda a la izquierda de la mano")
	_check(boton.position.x >= mapa.end.x - 1.0, "el botón principal está en la columna derecha")
	_check(lienzo.encloses(boton) and lienzo.encloses(mano), "mano y botón principal quedan dentro de la ventana")
	_check(boton.size.y >= 44.0, "el botón principal mantiene la zona táctil de 44 px")
	_check(not mano.intersects(boton.grow(-2.0)), "la mano no tapa el botón principal")
	# Vertical: el mismo día vuelve al formato de teléfono.
	Disposicion.escritorio = false
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP_WIDTH
	root.content_scale_size = Vector2i(390, 844)
	root.size = Vector2i(390, 844)
	main.mostrar_dia()
	await _cuadros(4)
	dia = main._pantalla
	_check(dia._mano.get_global_rect().position.x < 60.0 and dia._mapa.get_global_rect().size.x >= 300.0, "sin formato horizontal el día conserva la columna de teléfono")
	if _fallos == 0:
		print("HORIZONTAL OK")
	quit(1 if _fallos > 0 else 0)
