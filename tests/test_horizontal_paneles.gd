extends SceneTree
## Paneles nuevos de «Nación» (Mundo: países y organismos) en el formato horizontal de escritorio: las listas van en dos columnas y caben en el lienzo; en vertical, una sola.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO HORIZONTAL PANELES: ", msg)


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _init() -> void:
	_correr.call_deferred()


func _boton(n: Node, nombre: String) -> Button:
	var b := n.find_child(nombre, true, false)
	return b as Button


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_paneles_h.json"
	Tutorial.marcar_visto()
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	for horizontal in [true, false]:
		Disposicion.escritorio = horizontal
		root.size = Vector2i(1280, 720) if horizontal else Vector2i(390, 844)
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND if horizontal else Window.CONTENT_SCALE_ASPECT_KEEP_WIDTH
		root.content_scale_size = Disposicion.base(Vector2i(1280, 720)) if horizontal else Vector2i(390, 844)
		var m := Partida.crear(d, 20260415, partido)
		m.estado.etapa = "gobierno"
		m.estado.turno_actual = 6
		m.estado.dia_actual = 36
		main.motor = m
		main.mostrar_dia()
		await _cuadros(4)
		var dia: PantallaDia = main._pantalla
		for h in dia._capa.get_children():
			if h != dia._toast:
				h.queue_free()
		await _cuadros(2)
		dia._abrir_panel("nacion")
		await _cuadros(4)
		var bm := _boton(dia, "BotonMundo")
		_check(bm != null and bm.visible, "el selector de Nación ofrece Mundo (horizontal=%s)" % horizontal)
		if bm == null:
			continue
		bm.pressed.emit()
		await _cuadros(6)
		var lienzo := Rect2(Vector2.ZERO, root.get_visible_rect().size)
		var filas: Array = dia.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.has_meta("pais") and b.is_visible_in_tree())
		_check(filas.size() >= 4, "la lista de países tiene filas (%d)" % filas.size())
		if filas.size() >= 2:
			var r0: Rect2 = (filas[0] as Button).get_global_rect()
			var r1: Rect2 = (filas[1] as Button).get_global_rect()
			if horizontal:
				_check(absf(r0.position.y - r1.position.y) < 2.0 and r1.position.x > r0.end.x - 1.0, "en escritorio los países van en dos columnas (%s / %s)" % [r0, r1])
				_check(r0.size.x < 700.0 and lienzo.encloses(r0) and lienzo.encloses(r1), "las filas son de ancho de lectura y caben en el lienzo (%s)" % r0.size)
			else:
				_check(r1.position.y > r0.position.y + 10.0, "en vertical los países van en una columna")
		# organismos
		var bo: Button = null
		for b in dia.find_children("*", "Button", true, false):
			if (b as Button).text == "Organismos":
				bo = b
		_check(bo != null, "el modo Organismos existe")
		if bo != null:
			bo.pressed.emit()
			await _cuadros(6)
			var orgs: Array = dia.find_children("*", "PanelContainer", true, false).filter(func(p: Control) -> bool: return p.has_meta("organismo") and p.is_visible_in_tree())
			_check(orgs.size() >= 4, "la lista de organismos tiene tarjetas (%d)" % orgs.size())
			if orgs.size() >= 2 and horizontal:
				var o0: Rect2 = (orgs[0] as Control).get_global_rect()
				var o1: Rect2 = (orgs[1] as Control).get_global_rect()
				_check(absf(o0.position.y - o1.position.y) < 2.0 and o1.position.x > o0.end.x - 1.0, "en escritorio los organismos van en dos columnas (%s / %s)" % [o0, o1])
	Disposicion.escritorio = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	print("HORIZONTAL PANELES: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
