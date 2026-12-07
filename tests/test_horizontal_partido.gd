extends SceneTree
## Test ideológico en el formato horizontal (E2): dilema y brújula a la izquierda, opciones a la derecha; en vertical, una columna.
## Además, la leyenda de colores del mapa del día (rápida #25): visible en horizontal, apagada en vertical.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO PARTIDO HORIZONTAL: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_partido_h.json"
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	for _i in range(2):
		await process_frame
	for horizontal in [true, false]:
		Disposicion.escritorio = horizontal
		root.size = Vector2i(1280, 720) if horizontal else Vector2i(390, 844)
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND if horizontal else Window.CONTENT_SCALE_ASPECT_KEEP_WIDTH
		root.content_scale_size = Disposicion.base(Vector2i(1280, 720)) if horizontal else Vector2i(390, 844)
		main.mostrar_partido()
		for _i in range(8):
			await process_frame
		var pant: Control = main._pantalla
		var lienzo := Rect2(Vector2.ZERO, root.get_visible_rect().size)
		var botones: Array = pant.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.custom_minimum_size.y >= 52.0)
		var brujula: Array = pant.find_children("*", "BrujulaPerfil", true, false)
		_check(botones.size() >= 2, "hay opciones de respuesta (horizontal=%s)" % horizontal)
		for b: Button in botones:
			_check(b.size.y >= 44.0, "opción táctil de al menos 44 px (%s)" % b.size)
			if horizontal:
				_check(lienzo.encloses(b.get_global_rect()), "la opción cabe en el lienzo (%s)" % b.get_global_rect())
		var tarjetas: Array = pant.find_children("*", "PanelContainer", true, false).filter(func(p: PanelContainer) -> bool: return p.get_parent() is VBoxContainer and p.get_index() == 1)
		if not botones.is_empty() and not tarjetas.is_empty():
			var rb: Rect2 = (botones[0] as Button).get_global_rect()
			var rt: Rect2 = (tarjetas[0] as Control).get_global_rect()
			if horizontal:
				_check(rb.position.x >= rt.end.x - 2.0, "las opciones van a la derecha del dilema (%s / %s)" % [rt, rb])
			else:
				_check(rb.position.y >= rt.end.y - 2.0, "en vertical las opciones van bajo el dilema")
		_check(brujula.size() <= 1, "una sola brújula")
	Disposicion.escritorio = false
	var mapa := MapaChile.new()
	_check(mapa.leyenda and mapa.margen_leyenda == 0.0, "la leyenda del mapa existe por omisión sin margen")
	mapa.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	print("PARTIDO HORIZONTAL: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
