extends SceneTree
## Ratón en escritorio (E4): cursor de mano sobre los botones y las cartas, pista al pasar el ratón sobre una carta y clic derecho mantenido para ver su ficha completa.
## Solo en Windows: con Disposicion.escritorio apagado (Android) nada de esto existe.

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


func _clic(pos: Vector2, boton: MouseButton, presionado: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = root.get_final_transform() * pos  # como las demás pruebas de toque real: coordenadas de la ventana
	e.global_position = e.position
	e.button_index = boton
	e.pressed = presionado
	Input.parse_input_event(e)


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_tooltips.json"
	for esc in [false, true]:
		Disposicion.escritorio = esc
		var main: Node = load("res://game/main.tscn").instantiate()
		root.add_child(main)
		await _cuadros(2)
		var d: Dictionary = main.datos
		var resp: Array[Dictionary] = []
		for p in d["ideologia"]["preguntas"]:
			resp.append(p["opciones"][1])
		var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
		main.motor = Partida.crear(d, 20260415, partido)
		main.mostrar_dia()
		await _cuadros(4)
		var dia: PantallaDia = main._pantalla
		for h in dia._capa.get_children():  # el tutorial del primer día no cuenta
			if h != dia._toast:
				h.queue_free()
		await _cuadros(2)
		var cartas: Array = dia._mano.get_children().filter(func(n: Node) -> bool: return n is CartaUI)
		_check(not cartas.is_empty(), "la mano tiene cartas (escritorio=%s)" % esc)
		var botones: Array = dia.find_children("*", "Button", true, false)
		var con_mano := botones.filter(func(b: Button) -> bool: return b.mouse_default_cursor_shape == Control.CURSOR_POINTING_HAND)
		if not cartas.is_empty():
			var c: CartaUI = cartas[cartas.size() - 1]
			var centro := c.get_global_rect().get_center()
			if esc:
				_check(c.tooltip_text.contains(String(c.carta["titulo"])) and c.tooltip_text.contains("Clic derecho"), "la carta muestra una pista con su título y cómo ver la ficha")
				_check(c.mouse_default_cursor_shape == Control.CURSOR_POINTING_HAND, "el cursor es una mano sobre la carta")
				_check(not botones.is_empty() and con_mano.size() == botones.size(), "todos los botones de la pantalla tienen el cursor de mano (%d de %d)" % [con_mano.size(), botones.size()])
				dia._mano._abrir_ficha_en(Vector2(-500, -500))  # fuera de toda carta: no abre nada
				_check(dia._mano._ficha == null, "un clic derecho fuera de las cartas no abre ficha")
				_clic(centro, MOUSE_BUTTON_RIGHT, true)
				await _cuadros(2)
				_check(dia._mano._ficha != null, "el clic derecho sobre una carta abre su ficha completa")
				_clic(centro, MOUSE_BUTTON_RIGHT, false)
				await _cuadros(2)
				_check(dia._mano._ficha == null, "al soltar el clic derecho la ficha se cierra")
			else:
				_check(c.tooltip_text == "" and c.mouse_default_cursor_shape == Control.CURSOR_ARROW, "fuera de Windows la carta no cambia (sin pista ni cursor de mano)")
				_check(con_mano.is_empty(), "fuera de Windows ningún botón cambia el cursor")
				_clic(centro, MOUSE_BUTTON_RIGHT, true)
				await _cuadros(2)
				_check(dia._mano._ficha == null, "fuera de Windows el clic derecho no abre la ficha")
				_clic(centro, MOUSE_BUTTON_RIGHT, false)
		main.queue_free()
		await _cuadros(3)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	Disposicion.escritorio = false
	if _fallos == 0:
		print("TOOLTIPS DE ESCRITORIO OK")
	quit(1 if _fallos > 0 else 0)
