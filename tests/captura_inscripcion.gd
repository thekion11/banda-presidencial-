extends SceneTree
## Captura del panel de inscripción de candidaturas de la etapa previa (§DZ) en vertical (390×844) y horizontal (1280×720).
## No es una prueba: genera PNG. Espera ~3 s para que terminen las animaciones.
## Uso: xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-method gl_compatibility --resolution 390x844 -s tests/captura_inscripcion.gd -- /tmp/capturas [1280x720]

var _dir: String = "/tmp"


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		_dir = a[0]
	if a.size() > 1:
		var wh := a[1].split("x")
		DisplayServer.window_set_size(Vector2i(int(wh[0]), int(wh[1])))
		Disposicion.escritorio = int(wh[0]) > int(wh[1])  # formato horizontal de escritorio (§CF)
	DirAccess.make_dir_recursive_absolute(_dir)
	_correr.call_deferred()


func _guardar(nombre: String) -> void:
	for i in range(4):
		await process_frame
	await create_timer(3.0).timeout
	for t in root.find_children("*", "Toast", true, false):
		(t as Control).visible = false
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [_dir, nombre])


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_captura_insc.json"
	Tutorial.marcar_visto()
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	partido["previa"] = true
	var m := Partida.crear(d, 20260415, partido)
	m.mod.previa.inscribir("metropolitana", 27, 27)
	m.mod.previa.inscribir("valparaiso", 3, 15)
	for id in m.coalicion.partidos:  # un aliado afín en el pacto (§EA)
		if m.mod.previa.pacto().is_empty() and bool(m.mod.previa.pactar(String(id), true).get("ok", false)):
			break
	m.mod.partido.actuar("figura", "metropolitana", "nacional")  # partido estructurado (§EB)
	m.mod.partido.actuar("figura", "valparaiso", "local")
	m.ultimos_eventos = []
	main.motor = m
	main.mostrar_dia()
	await process_frame
	var dia: PantallaDia = main._pantalla
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	dia._refrescar()
	await _guardar("inscripcion_dia_%dx%d" % [root.size.x, root.size.y])
	dia._abrir_panel("congreso")
	await _guardar("inscripcion_panel_%dx%d" % [root.size.x, root.size.y])
	var pp := root.find_child("PanelPactos", true, false) as Control
	if pp != null:
		for sc in root.find_children("*", "ScrollContainer", true, false):
			if (sc as ScrollContainer).is_ancestor_of(pp):
				(sc as ScrollContainer).ensure_control_visible(pp)
		await _guardar("pactos_panel_%dx%d" % [root.size.x, root.size.y])
	var pa := root.find_child("PanelPartido", true, false) as Control
	if pa != null:
		for sc in root.find_children("*", "ScrollContainer", true, false):
			if (sc as ScrollContainer).is_ancestor_of(pa):
				(sc as ScrollContainer).ensure_control_visible(pa)
		await _guardar("partido_panel_%dx%d" % [root.size.x, root.size.y])
	print("captura_inscripcion: listo en ", _dir)
	quit()
