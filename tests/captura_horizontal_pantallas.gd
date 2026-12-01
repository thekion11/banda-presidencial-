extends SceneTree
## Capturas de las pantallas secundarias y capas en formato horizontal (menú, ajustes, informe, créditos, cartera, evento, votación, elección, telón).
## Uso: xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-method gl_compatibility --resolution 1280x720 -s tests/captura_horizontal_pantallas.gd -- /tmp/capturas
## Herramienta de revisión visual, no una prueba.

var _dir := "/tmp"
var _main: Node


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		_dir = a[0]
	_correr.call_deferred()


func _guardar(nombre: String, espera := 0.3) -> void:
	for i in range(4):
		await process_frame
	await create_timer(espera + Movimiento.ENFASIS + 0.5).timeout
	root.get_texture().get_image().save_png("%s/%s.png" % [_dir, nombre])
	print("captura ", nombre)


func _boton(n: Node, prefijo: String) -> Button:
	if n is Button and n.text.begins_with(prefijo):
		return n
	for h in n.get_children():
		var r := _boton(h, prefijo)
		if r != null:
			return r
	return null


func _partida(etapa: String) -> MotorTurno:
	var d: Dictionary = _main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20260415, partido)
	m.estado.etapa = etapa
	if etapa == "gobierno":
		m.estado.turno_actual = 6
		m.estado.dia_actual = 36
	m.ultimos_eventos = []
	return m


func _correr() -> void:
	Disposicion.escritorio = true
	_main = load("res://game/main.tscn").instantiate()
	root.add_child(_main)
	await process_frame
	_main.mostrar_menu()
	await _guardar("p_menu")
	for nombre in ["Ajustes", "Informe", "Créditos"]:
		var b := _boton(_main._pantalla, nombre)
		if b != null:
			b.pressed.emit()
			await _guardar("p_" + nombre.to_lower().replace("é", "e"), 0.6)
			_main.mostrar_menu()
			await process_frame
	_main.motor = _partida("gobierno")
	_main.mostrar_dia()
	await process_frame
	var dia: PantallaDia = _main._pantalla
	dia._abrir_cartera()
	await _guardar("p_cartera", 0.6)
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	await process_frame
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	await process_frame
	_main.atras()
	await _guardar("p_pausa", 1.0)
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	await process_frame
	_main.motor.estado.propuestas_abiertas.append("prop_metro_suroriente")
	dia._refrescar()
	dia._abrir_panel("comite")
	await _guardar("p_comite", 1.5)
	var vars_btn: Array = dia._zona_panel.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.visible and (b.text.begins_with("Aprobar") or b.text.begins_with("Ver") or b.text.begins_with("Elegir") or b.text.begins_with("Variante")))
	print("botones comité: ", vars_btn.map(func(b: Button) -> String: return b.text))
	var r: Dictionary = _main.motor.aprobar_propuesta("prop_metro_suroriente", "A", "metropolitana")
	print("aprobar: ", r.get("ok"), " obras: ", _main.motor.estado.obras_en_curso.size())
	dia._abrir_panel("mapa")
	if not _main.motor.estado.obras_en_curso.is_empty():
		dia._abrir_hito(_main.motor.estado.obras_en_curso[0])
		await _guardar("p_hito", 2.0)
		for h in dia._capa.get_children():
			if h is Control and h != dia._toast:
				h.queue_free()
		await process_frame
	dia._delegar()
	await _guardar("p_delegar", 1.0)
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	await process_frame
	dia._abrir_baul()
	await _guardar("p_baul", 1.0)
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	await process_frame
	dia._abrir_urbano()
	await _guardar("p_urbano", 2.0)
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	await process_frame
	var ev := {"titulo": "Ley de quórum calificado de energía", "hora": "16:00", "descripcion": "Requiere 26 votos de 50 senadores", "efectos": [{"ind": "capital", "delta": 4}, {"ind": "cohesion", "delta": 2}, {"ind": "fiscal", "delta": -2}],
		"votacion": {"origen": "senado", "voto": {"aprobada": true, "senado": 29, "camara": 96, "min_senado": 26, "min_camara": 78, "total_senado": 50, "total_camara": 155, "abst_senado": 7, "abst_camara": 21, "contra_senado": 14, "contra_camara": 38}, "tc": {"recurso": true, "cae": false}, "aprobada": true}}
	dia._capa.add_child(OverlaysDia.evento(ev, func() -> void: pass, _main.motor.catalogo_leyes["congreso"]["nombres"], 36))
	await _guardar("p_votacion", 3.0)
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	await process_frame
	var ev2 := {"titulo": "Paro de camioneros en la Ruta 5", "hora": "09:00", "descripcion": "El gremio bloquea el tránsito en tres regiones y exige una mesa de trabajo.", "efectos": [{"ind": "aprobacion", "delta": -2}]}
	dia._capa.add_child(OverlaysDia.evento(ev2, func() -> void: pass, _main.motor.catalogo_leyes["congreso"]["nombres"], 36))
	await _guardar("p_evento", 1.5)
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	await process_frame
	dia._avanzar()
	await _guardar("p_telon", 2.5)
	_main.motor = _partida("campana")
	_main.mostrar_dia()
	await process_frame
	dia = _main._pantalla
	dia._resolver_eleccion()
	await _guardar("p_eleccion", 3.0)
	quit(0)
