extends SceneTree
## Vista urbana (Gran Santiago) en el formato horizontal de escritorio (E2): el mapa grande a la izquierda y el panel «Obras en curso» a la derecha; en vertical,
## una sola columna con las obras bajo el mapa.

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
	Tutorial.ruta = "user://preferencias_urbano_h.json"
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20260415, partido)
	m.estado.etapa = "gobierno"
	m.estado.turno_actual = 6
	m.estado.dia_actual = 36
	main.motor = m
	for horizontal in [true, false]:
		Disposicion.escritorio = horizontal
		root.size = Vector2i(1280, 720) if horizontal else Vector2i(390, 844)
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND if horizontal else Window.CONTENT_SCALE_ASPECT_KEEP_WIDTH
		root.content_scale_size = Disposicion.base(Vector2i(1280, 720)) if horizontal else Vector2i(390, 844)
		main.mostrar_dia()
		await _cuadros(4)
		var dia: PantallaDia = main._pantalla
		for h in dia._capa.get_children():
			if h != dia._toast:
				h.queue_free()
		dia._abrir_urbano()
		await _cuadros(6)
		var lienzo := Rect2(Vector2.ZERO, root.get_visible_rect().size)
		var mapas: Array = dia._capa.find_children("*", "UrbanoMapa", true, false)
		var obras: Array = dia._capa.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text == "Obras en curso")
		_check(not mapas.is_empty() and not obras.is_empty(), "la vista urbana muestra el mapa y «Obras en curso» (horizontal=%s)" % horizontal)
		if mapas.is_empty() or obras.is_empty():
			continue
		var rm: Rect2 = (mapas[0] as Control).get_global_rect()
		var ro: Rect2 = (obras[0] as Label).get_global_rect()
		if horizontal:
			_check(ro.position.x >= rm.end.x - 2.0, "las obras quedan a la derecha del mapa (mapa termina en %s, obras en %s)" % [rm.end.x, ro.position.x])
			_check(rm.size.x >= 600.0 and rm.size.y >= 350.0, "el mapa urbano es grande (%s)" % rm.size)
			_check(lienzo.encloses(rm), "el mapa cabe en el lienzo (%s)" % rm)
		else:
			_check(ro.position.y >= rm.end.y - 2.0, "en vertical las obras quedan bajo el mapa")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	Disposicion.escritorio = false
	if _fallos == 0:
		print("URBANO HORIZONTAL OK")
	quit(1 if _fallos > 0 else 0)
