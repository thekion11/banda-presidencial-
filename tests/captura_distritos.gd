extends SceneTree
## Captura de la pantalla del Congreso electo con el detalle por distrito de la Región Metropolitana (etapa 6, §EC).
## No es una prueba: genera PNG. Uso: xvfb-run -a godot --path . --rendering-method gl_compatibility --resolution 390x844 -s tests/captura_distritos.gd -- /tmp/capturas

var _dir: String = "/tmp"


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		_dir = a[0]
	DirAccess.make_dir_recursive_absolute(_dir)
	_correr.call_deferred()


func _guardar(nombre: String) -> void:
	for i in range(4):
		await process_frame
	await create_timer(2.0).timeout
	root.get_texture().get_image().save_png("%s/%s.png" % [_dir, nombre])


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_captura_dist.json"
	Tutorial.marcar_visto()
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20260415, partido)
	m.estado.extra["congreso"] = PruebaCongreso.simulado(m)
	var ce: Control = PantallaCongresoElecto.crear(m, func() -> void: pass)
	root.add_child(ce)
	await _guardar("congreso_distritos_%dx%d" % [root.size.x, root.size.y])
	var b: Node = ce.find_child("Region_metropolitana", true, false)
	if b != null:
		(b as BaseButton).pressed.emit()
		var sc: ScrollContainer = ce.find_children("*", "ScrollContainer", true, false)[0]
		for i in range(3):
			await process_frame
		sc.scroll_vertical = int((b as Control).global_position.y - sc.global_position.y) + sc.scroll_vertical - 8
	await _guardar("congreso_distritos_rm_%dx%d" % [root.size.x, root.size.y])
	print("captura_distritos: listo en ", _dir)
	quit()
