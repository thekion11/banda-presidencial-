extends SceneTree
## Video de la noche electoral de mitad de mandato (30-nov-2026, el usuario: «muestrame un video con la noche
## electroral»). Una partida jugada por el bot llega a la semana de las elecciones regionales y municipales (29-oct-2028):
## la píldora avisa, se cierra la semana desde el día, pasa el telón y se abre la noche electoral con el motor real.
## La segunda votación de gobernadores se muestra con el resultado simulado (el motor aún no la produce). Movie Maker:
##   xvfb-run -a -s "-screen 0 1000x1800x24" godot --path . --rendering-method gl_compatibility \
##     --write-movie /tmp/intermedias/cuadro.png --fixed-fps 30 -s tests/grabar_intermedias.gd

var main: Node


func _init() -> void:
	_correr.call_deferred()


func _esperar(seg: float) -> void:
	await create_timer(seg).timeout


func _rotulo(texto: String) -> void:
	var capa := CanvasLayer.new()
	capa.layer = 110
	root.add_child(capa)
	var fondo := ColorRect.new()
	fondo.color = Color(Tema.OCEANO, 0.92)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	capa.add_child(fondo)
	var l := Tema.etiqueta(texto, 22, Tema.ORO, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	capa.add_child(l)
	await _esperar(1.6)
	capa.queue_free()


func _correr() -> void:
	Movimiento.forzado = 1
	Tutorial.ruta = "user://preferencias_video_intermedias.json"
	Tutorial.marcar_visto()
	main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _esperar(0.3)
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var motor := Partida.crear(d, 21, GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"]))
	motor.estado.etapa = "gobierno"
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var fecha := motor.intermedias.turno_de("2028-10-29")
	while motor.estado.turno_actual < fecha - 3 and motor.estado.etapa == "gobierno":
		Bots.jugar_turno(motor, "experto", rng)
		motor.terminar_turno()
	main.motor = motor
	main.mostrar_dia()
	await _esperar(0.4)
	var dia: Node = main._pantalla
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	dia._cola_eventos.clear()
	await _rotulo("Octubre de 2028:\nse acercan las elecciones\nregionales y municipales")
	await _esperar(1.8)  # la píldora junto a la fecha: «Elecciones regionales en 3 sem»
	(dia._r["luna"] as Control).gui_input.emit(_toque())
	await _esperar(2.4)
	for i in range(fecha - motor.estado.turno_actual + 1):  # las semanas que faltan, con el telón de cada cierre
		Bots.jugar_turno(motor, "experto", rng)
		dia._refrescar()
		var es_la_eleccion := motor.estado.turno_actual == fecha
		if es_la_eleccion:
			await _rotulo("Domingo 29 de octubre de 2028:\nnoche electoral")
		dia._terminar_turno()
		await _esperar(12.0 if es_la_eleccion else 2.6)
		for h in dia._capa.get_children():
			if h is Control and h != dia._toast:
				h.queue_free()
		dia._cola_eventos.clear()
	await _rotulo("26 de noviembre:\nsegunda votación de gobernadores\n(resultado de ejemplo)")
	var p2: Control = PantallaIntermedias.crear(motor, d["regiones"], _segunda_de_ejemplo(motor), func() -> void: pass, main.geo)
	dia._capa.add_child(p2)
	await _esperar(6.0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(main.RUTA_GUARDADO))
	quit()


func _toque() -> InputEventMouseButton:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	return ev


func _segunda_de_ejemplo(motor: MotorTurno) -> Dictionary:
	## Con la aprobación de la partida el motor no deja regiones bajo el 40 %: para mostrar la pantalla se simula
	## una segunda votación con la aprobación regional más pareja.
	var guardada: Dictionary = motor.estado.aprobacion_regional.duplicate()
	for id in motor.estado.aprobacion_regional:
		motor.estado.aprobacion_regional[id] = 40.0 + float(absi(hash(String(id))) % 18)
	var r := IntermediasUI.simular(motor, 2)
	motor.estado.aprobacion_regional = guardada
	return r
