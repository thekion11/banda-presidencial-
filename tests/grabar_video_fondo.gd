extends SceneTree
## Video de 60 s para el Fondo Audiovisual (ítem 289, issue #115; guion en docs/fondo/GUION_VIDEO_60S.md):
## campaña → elección → votación y firma de una ley → mapa vivo con Fiestas Patrias. Mismos ayudantes que
## tests/grabar_video.gd (anillo del dedo). Grabar con Movie Maker:
##   xvfb-run -a -s "-screen 0 1000x1800x24" godot --path . --rendering-method gl_compatibility \
##     --write-movie /tmp/video/cuadro.png --fixed-fps 30 -s tests/grabar_video_fondo.gd

var _dedo: Control
var _toques: Array[Dictionary] = []  # {pos, t, trazo}


func _init() -> void:
	_correr.call_deferred()


func _esperar(seg: float) -> void:
	await create_timer(seg).timeout


func _poner_dedo() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 120
	root.add_child(capa)
	_dedo = Control.new()
	_dedo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dedo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(_dedo)
	_dedo.draw.connect(func() -> void:
		for t in _toques:
			var k := clampf(float(t["t"]) / 0.55, 0.0, 1.0)
			var a := 1.0 - k
			var p: Vector2 = t["pos"]
			if t.has("hasta"):  # deslizar: estela del dedo
				p = (t["pos"] as Vector2).lerp(t["hasta"], clampf(float(t["t"]) / 0.4, 0.0, 1.0))
				_dedo.draw_line(t["pos"], p, Color(Tema.CREMA, 0.35 * a), 6.0, true)
			_dedo.draw_circle(p, 16.0, Color(Tema.CREMA, 0.35 * a))
			_dedo.draw_arc(p, 16.0 + 18.0 * k, 0.0, TAU, 40, Color(Tema.ORO, 0.9 * a), 2.5, true))


func _process_dedo(delta: float) -> void:
	for t in _toques:
		t["t"] = float(t["t"]) + delta
	_toques = _toques.filter(func(t: Dictionary) -> bool: return float(t["t"]) < 0.7)
	_dedo.queue_redraw()


func _centro(c: Control) -> Vector2:
	return c.get_global_rect().get_center()


func _tocar_en(pos: Vector2) -> void:
	_toques.append({"pos": pos, "t": 0.0})
	await _esperar(0.12)


func _tocar(b: BaseButton) -> void:
	## Toque visible + la presión del botón (se hunde y rebota) + su acción.
	if b == null:
		push_warning("grabar_video: botón no encontrado")
		return
	_toques.append({"pos": _centro(b), "t": 0.0})
	b.button_down.emit()
	await _esperar(0.14)
	b.button_up.emit()
	b.pressed.emit()


func _deslizar(desde: Vector2, hasta: Vector2) -> void:
	_toques.append({"pos": desde, "hasta": hasta, "t": 0.0})
	await _esperar(0.4)


func _boton(n: Node, filtro: Callable) -> Button:
	for b in n.find_children("*", "Button", true, false):
		if (b as Button).is_visible_in_tree() and filtro.call(b):
			return b
	return null


func _limpiar(dia: Node) -> void:
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()


func _correr() -> void:
	Ajustes.animaciones = true
	Ajustes.sonido = true
	Ajustes.vibracion = false
	Tutorial.ruta = "user://preferencias_video_fondo.json"
	Tutorial.marcar_visto()
	Tutorial.marcar_visto("ayuda_gobierno")
	_poner_dedo()
	create_timer(70.0).timeout.connect(quit)  # tope: el video nunca pasa de 70 s
	process_frame.connect(func() -> void: _process_dedo(1.0 / 30.0))
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	main.motor = Partida.crear(d, 20260415, partido)
	main.motor.ultimos_eventos.clear()
	main.mostrar_dia()
	await _esperar(1.2)
	var dia: Node = main._pantalla
	_limpiar(dia)
	# 1) Campaña: cartas sobre regiones (0–20 s)
	for reg in ["metropolitana", "biobio", "antofagasta"]:
		await _tocar_en(dia._mapa.posicion_global(reg))
		dia._on_region(reg)
		await _esperar(0.9)
		var est: EstadoSimulacion = dia.motor.estado
		var elegible := -1
		for j in range(est.mano.size()):
			if dia.motor.costo_carta(est.mano[j], "") <= est.pa_actual:
				elegible = j
				break
		if elegible < 0:
			break
		dia._on_carta(elegible)
		await _esperar(0.7)
		var r: Rect2 = dia._mano.get_global_rect()
		await _deslizar(Vector2(r.get_center().x, r.position.y + 110.0), Vector2(r.get_center().x, r.position.y - 120.0))
		dia._jugar()
		await _esperar(3.6)
	_limpiar(dia)
	# 2) Elección (20–31 s)
	var regional: Dictionary = main.motor.estado.aprobacion_regional.duplicate()
	var el: Control = PantallaEleccion.crear(main.motor, d["regiones"], regional, {"electo": true, "balotaje": false, "ronda": 1, "voto_final": 54.6, "umbral": 52.0}, func() -> void: pass)
	el.modulate.a = 0.0
	dia._capa.add_child(el)
	el.create_tween().tween_property(el, "modulate:a", 1.0, 0.3)
	await _esperar(8.0)
	if is_instance_valid(el):
		el.queue_free()
	CambioMando.mostrar(dia._capa, "11 mar 2026", "Movimiento Cívico Austral", func() -> void: pass)
	await _esperar(5.0)
	_limpiar(dia)
	# 3) Votación y firma de una ley (31–47 s)
	main.motor.estado.etapa = "gobierno"
	dia._refrescar()
	var ev := {"titulo": "Ley orgánica de descentralización fiscal", "hora": "16:00", "descripcion": "Mayoría absoluta de los en ejercicio", "efectos": [{"ind": "capital", "delta": 4}, {"ind": "cohesion", "delta": 2}, {"ind": "fiscal", "delta": -2}],
		"votacion": {"origen": "camara", "voto": {"aprobada": true, "senado": 29, "camara": 96, "min_senado": 26, "min_camara": 78, "total_senado": 50, "total_camara": 155, "abst_senado": 7, "abst_camara": 21, "contra_senado": 14, "contra_camara": 38}, "tc": {"recurso": true, "requerimiento": false, "control": true, "cae": false}, "aprobada": true}}
	dia._capa.add_child(OverlaysDia.evento(ev, func() -> void: pass, main.motor.catalogo_leyes["congreso"]["nombres"], 190))
	await _esperar(6.5)
	var bs: Array = dia._capa.find_children("*", "Button", true, false)
	await _tocar(bs[bs.size() - 1])
	await _esperar(0.4)
	for sc in dia._capa.find_children("*", "ScrollContainer", true, false):
		var s := sc as ScrollContainer
		s.create_tween().tween_property(s, "scroll_vertical", 2000, 1.2)
	await _esperar(7.0)
	_limpiar(dia)
	# 4) Mapa vivo con Fiestas Patrias (47–60 s)
	main.motor.estado.turno_actual = 28
	main.motor.estado.dia_actual = 190
	dia._refrescar()
	await _esperar(5.5)
	for reg in ["valparaiso", "maule"]:
		await _tocar_en(dia._mapa.posicion_global(reg))
		dia._on_region(reg)
		await _esperar(2.0)
	dia._mapa.lanzar_fuegos("metropolitana", 0.0, false)
	await _esperar(5.0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(main.RUTA_GUARDADO))
	quit()
