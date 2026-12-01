extends SceneTree
## Pantalla de fin en el formato horizontal (E2): titular y botón a la izquierda, resumen en su columna a la derecha; en vertical, una columna.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO FIN HORIZONTAL: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_fin_h.json"
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	for _i in range(2):
		await process_frame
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
		main.motor = Partida.crear(d, 20260415, partido)
		main.motor.estado.etapa = "fin_mandato"
		main.motor.estado.resultado_final = {"aprobacion": 51.0, "puntaje": 1234}
		main.mostrar_fin()
		for _i in range(8):
			await process_frame
		var pant: Control = main._pantalla
		var lienzo := Rect2(Vector2.ZERO, root.get_visible_rect().size)
		var puntaje: Array = pant.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text == "Puntaje final")
		var titular: Array = pant.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text == "Fin del mandato")
		_check(not puntaje.is_empty() and not titular.is_empty(), "la pantalla de fin tiene titular y resumen (horizontal=%s)" % horizontal)
		if not puntaje.is_empty() and not titular.is_empty():
			var rp: Rect2 = (puntaje[0] as Label).get_global_rect()
			var rt: Rect2 = (titular[0] as Label).get_global_rect()
			if horizontal:
				_check(rp.position.x >= rt.end.x - 2.0 or rp.position.x >= rt.position.x + 200.0, "el resumen queda a la derecha del titular (%s / %s)" % [rt, rp])
				_check(lienzo.encloses(rt), "el titular cabe en el lienzo (%s)" % rt)
			else:
				_check(rp.position.y >= rt.end.y - 2.0, "en vertical el resumen queda bajo el titular")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	Disposicion.escritorio = false
	print("FIN HORIZONTAL: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
