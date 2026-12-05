extends SceneTree
## Capturas de lo nuevo de los pendientes no cubiertos (issues #99–#115) y de las tres capturas clave del Fondo
## Audiovisual (ítem 290: mapa de Chile, hemiciclo votando, mapa de transporte público). No es una prueba: genera PNG.
## Uso: xvfb-run -a -s "-screen 0 1000x1800x24" godot --path . --rendering-method gl_compatibility -s tests/captura_pendientes.gd -- /tmp/capturas

var _dir: String = "/tmp"


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		_dir = a[0]
	DirAccess.make_dir_recursive_absolute(_dir)
	_correr.call_deferred()


func _guardar(nombre: String, espera: float = 0.3) -> void:
	for i in range(4):
		await process_frame
	await create_timer(espera + Movimiento.ENFASIS + 0.5).timeout
	root.get_texture().get_image().save_png("%s/%s.png" % [_dir, nombre])


func _limpiar(dia: PantallaDia) -> void:
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	await process_frame


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_captura_pend.json"
	Tutorial.marcar_visto()
	Tutorial.marcar_visto("ayuda_gobierno")
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20260415, partido)
	m.estado.etapa = "gobierno"
	m.estado.turno_actual = 28  # semana del 18 de septiembre de 2026
	m.estado.dia_actual = 190
	m.ultimos_eventos = []
	main.motor = m
	main.mostrar_dia()
	await process_frame
	var dia: PantallaDia = main._pantalla
	await _limpiar(dia)
	dia._on_region("maule")
	dia._refrescar()
	await _guardar("01_mapa_fiestas_patrias", 1.0)
	dia._abrir_urbano()
	await _guardar("02_transporte_metro", 0.6)
	var bt := dia.find_child("BotonTrenesEFE", true, false) as Button
	if bt != null:
		bt.pressed.emit()
		await _guardar("03_trenes_santiago")
		(dia.find_child("Ciudad_valparaiso", true, false) as Button).pressed.emit()
		await _guardar("04_trenes_valparaiso")
		(dia.find_child("Ciudad_concepcion", true, false) as Button).pressed.emit()
		await _guardar("05_trenes_concepcion")
	await _limpiar(dia)
	dia._refrescar()
	var ev := {"titulo": "Ley orgánica de descentralización fiscal", "hora": "16:00", "descripcion": "Mayoría absoluta de los en ejercicio", "efectos": [{"ind": "capital", "delta": 4}, {"ind": "cohesion", "delta": 2}, {"ind": "fiscal", "delta": -2}],
		"votacion": {"origen": "senado", "voto": {"aprobada": true, "senado": 29, "camara": 96, "min_senado": 26, "min_camara": 78, "total_senado": 50, "total_camara": 155, "abst_senado": 7, "abst_camara": 21, "contra_senado": 14, "contra_camara": 38}, "tc": {"recurso": true, "requerimiento": false, "control": true, "cae": false}, "aprobada": true}}
	dia._capa.add_child(OverlaysDia.evento(ev, func() -> void: pass, m.catalogo_leyes["congreso"]["nombres"], 190))
	await _guardar("06_hemiciclo_votando", 3.0)
	var botones: Array = dia._capa.find_children("*", "Button", true, false)
	botones[botones.size() - 1].pressed.emit()
	await create_timer(0.3).timeout
	for sc in dia._capa.find_children("*", "ScrollContainer", true, false):
		(sc as ScrollContainer).scroll_vertical = 100000  # la firma queda al pie de las consecuencias
	await _guardar("07_firma_promulgada", 3.0)
	await _limpiar(dia)
	m.estado.turno_actual = 42
	m.estado.dia_actual = 288
	dia._refrescar()
	await _guardar("08_mapa_navidad", 1.0)
	m.estado.turno_actual = 43
	m.estado.dia_actual = 295
	dia._refrescar()
	await _guardar("09_mapa_anio_nuevo", 1.6)
	m.estado.etapa = "campana"
	m.estado.turno_actual = 3
	dia._abrir_panel("nacion")
	await _guardar("10_nacion_campana_mundo", 0.6)
	var mu := dia.find_child("BotonMundo", true, false) as Button
	if mu != null:
		mu.pressed.emit()
		await _guardar("11_mundo_en_campana", 0.6)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	print("CAPTURAS EN ", _dir)
	quit(0)
