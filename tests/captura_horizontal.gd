extends SceneTree
## Capturas del formato horizontal de escritorio (Disposicion). Uso:
##   xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-method gl_compatibility --resolution 1280x720 -s tests/captura_horizontal.gd -- /tmp/capturas [ancho alto]
## Deja un PNG por pantalla en la carpeta indicada. Es una herramienta de revisión visual, no una prueba.

var _dir := "/tmp"


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		_dir = a[0]
	if a.size() > 2:
		root.size = Vector2i(int(a[1]), int(a[2]))
	_correr.call_deferred()


func _guardar(nombre: String, espera := 0.3) -> void:
	for i in range(4):
		await process_frame
	await create_timer(espera + Movimiento.ENFASIS + 0.5).timeout
	root.get_texture().get_image().save_png("%s/%s.png" % [_dir, nombre])
	print("captura ", nombre, " ", root.get_texture().get_image().get_size())


func _correr() -> void:
	Disposicion.escritorio = true
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	print("ventana ", root.size, " horizontal=", Disposicion.activa(), " lienzo=", root.get_visible_rect().size)
	await _guardar("h_menu")
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20260415, partido)
	m.estado.etapa = "gobierno"
	m.estado.turno_actual = 6
	m.estado.dia_actual = 36
	m.estado.mano.clear()
	for id in ["pol_gabinete", "edu_alimentacion", "viv_acelerar", "ene_solar_norte", "com_metro_suroriente"]:
		for c in m.catalogo_cartas:
			if c["id"] == id:
				m.estado.mano.append(c)
	m.ultimos_eventos = []
	main.motor = m
	main.mostrar_dia()
	await process_frame
	var dia: Node = main._pantalla
	dia._sel = 2
	dia._on_region("metropolitana")
	dia._refrescar()
	await _guardar("h_dia")
	for panel in ["comite", "congreso", "nacion", "gabinete"]:
		dia._abrir_panel(panel)
		await _guardar("h_panel_" + panel, 1.0)
	dia._abrir_panel("mapa")
	main.mostrar_afiliacion()
	await _guardar("h_afiliacion")
	main.mostrar_partido("propio", {})
	await _guardar("h_partido")
	main.mostrar_gabinete()
	await _guardar("h_gabinete")
	m.estado.etapa = "gobierno"
	main.mostrar_fin()
	await _guardar("h_fin", 1.0)
	quit(0)
