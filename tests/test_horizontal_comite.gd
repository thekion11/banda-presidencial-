extends SceneTree
## Comité de Planificación en el formato horizontal de escritorio (E2): el mapa del trazado va a la izquierda y las variantes, las cifras y «Aprobar» a la derecha,
## todo dentro del lienzo. En vertical (teléfono) sigue siendo una sola columna.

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
	Tutorial.ruta = "user://preferencias_comite_h.json"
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
	m.estado.propuestas_abiertas.append("prop_metro_suroriente")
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
		dia._abrir_panel("comite")
		await _cuadros(6)
		var lienzo := Rect2(Vector2.ZERO, root.get_visible_rect().size)
		var mapas: Array = dia._zona_panel.find_children("*", "ComiteMapa", true, false)
		var var_a: Array = dia._zona_panel.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Variante A")
		var aprobar: Array = dia._zona_panel.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.begins_with("Aprobar"))
		_check(not mapas.is_empty() and not var_a.is_empty(), "el Comité muestra el mapa y las variantes (horizontal=%s)" % horizontal)
		if mapas.is_empty() or var_a.is_empty():
			continue
		var rm: Rect2 = (mapas[0] as Control).get_global_rect()
		var rv: Rect2 = (var_a[0] as Button).get_global_rect()
		if horizontal:
			_check(rv.position.x >= rm.end.x - 2.0, "las variantes quedan a la derecha del mapa (mapa termina en %s, variantes empiezan en %s)" % [rm.end.x, rv.position.x])
			_check(rm.size.y >= 400.0 and rm.size.x >= 350.0, "el mapa del Comité es grande (%s)" % rm.size)
			_check(rm.position.x >= lienzo.position.x and rm.end.x <= lienzo.end.x and rv.end.x <= lienzo.end.x, "mapa y variantes caben a lo ancho del lienzo (%s, %s)" % [rm, rv])
		else:
			_check(rv.position.y >= rm.end.y - 2.0, "en vertical las variantes quedan bajo el mapa (una columna)")
			_check(rm.size.y < 300.0, "en vertical el mapa conserva su alto de teléfono (%s)" % rm.size.y)
		_check(aprobar.is_empty() or (aprobar[0] as Button).get_global_rect().size.y >= 44.0, "el botón de aprobar mantiene la zona táctil de 44 px")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	Disposicion.escritorio = false
	if _fallos == 0:
		print("COMITE HORIZONTAL OK")
	quit(1 if _fallos > 0 else 0)
