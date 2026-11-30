extends SceneTree
## Video de las animaciones del 27 al 30-nov-2026 (pedido del usuario: «muestrame un video con las animaciones nuevas»).
## Recorrido para el modo Movie Maker de Godot: recuento de la elección, transición del gabinete (ficha que vuela y foto
## de gabinete), día de gobierno con luna de miel y piso, baúl de balas, agenda por etapas, telón con rayos del ahorro,
## escenas de debate, entrevista y franja en TV, y el gráfico del mandato. No cambia nada del juego.
##   xvfb-run -a -s "-screen 0 1000x1800x24" godot --path . --rendering-method gl_compatibility \
##     --write-movie /tmp/anim/cuadro.png --fixed-fps 30 -s tests/grabar_animaciones.gd
##   ffmpeg -framerate 30 -i /tmp/anim/cuadro%08d.png -c:v libx264 -pix_fmt yuv420p animaciones.mp4

var main: Node
var d: Dictionary


func _init() -> void:
	_correr.call_deferred()


func _esperar(seg: float) -> void:
	await create_timer(seg).timeout


func _limpiar(dia: Node) -> void:
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	dia._cola_eventos.clear()


func _rotulo(texto: String) -> void:
	## Cartel breve entre escenas: dice qué se va a ver.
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
	await _esperar(1.3)
	capa.queue_free()


func _boton(raiz: Node, texto: String) -> Button:
	for b in raiz.find_children("*", "Button", true, false):
		if (b as Button).text.begins_with(texto) and (b as Button).is_visible_in_tree() and not (b as Button).disabled:
			return b
	return null


func _correr() -> void:
	Movimiento.forzado = 1
	Tutorial.ruta = "user://preferencias_video_anim.json"
	Tutorial.marcar_visto()
	main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _esperar(0.3)
	d = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	partido["indicadores_iniciales"]["aprobacion"] = 90.0
	var motor := Partida.crear(d, 7, partido)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for s in range(8):
		Bots.jugar_turno(motor, "experto", rng)
		motor.terminar_turno()
	main.motor = motor
	main.mostrar_dia()
	await _esperar(0.3)
	var dia: Node = main._pantalla
	_limpiar(dia)
	# 1) recuento de la elección
	await _rotulo("Recuento de la elección\nregión por región")
	var regional: Dictionary = motor.estado.aprobacion_regional.duplicate()
	var res := motor.resolver_eleccion_presidencial()
	var el: Control = PantallaEleccion.crear(motor, d["regiones"], regional, res, func() -> void: pass, main.geo)
	dia._capa.add_child(el)
	await _esperar(4.5)
	el.queue_free()
	if not bool(res["electo"]):
		quit()
		return
	motor.iniciar_turno()
	# 2) transición del gabinete
	await _rotulo("Transición: eliges\na tu equipo")
	main.mostrar_gabinete()
	await _esperar(0.8)
	var puestos: Array = main._pantalla.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b is TableroGabinete.Puesto)
	(puestos[7] as Button).pressed.emit()
	await _esperar(1.0)
	var cands: Array = main._pantalla.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b is TableroGabinete.Candidato and not b.is_queued_for_deletion() and not motor.estado.gabinete.has(b.id))
	if not cands.is_empty():
		var oid: String = cands[0].id
		(cands[0] as Button).pressed.emit()
		await _esperar(1.2)
		var c2: Array = main._pantalla.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b is TableroGabinete.Candidato and not b.is_queued_for_deletion() and b.id == oid)
		if not c2.is_empty():
			(c2[0] as Button).pressed.emit()
	await _esperar(1.4)
	var conf := _boton(main._pantalla, "Confirmar gabinete")
	if conf != null:
		conf.pressed.emit()
	await _esperar(3.0)
	# 3) día de gobierno: luna de miel, piso y baúl
	await _rotulo("Gobierno: luna de miel,\npiso y balas de plata")
	main.mostrar_dia()
	await _esperar(0.4)
	dia = main._pantalla
	_limpiar(dia)
	await _esperar(1.6)
	dia._abrir_baul()
	await _esperar(1.6)
	var usar := _boton(dia._capa, "Usar")
	if usar != null:
		usar.pressed.emit()
		await _esperar(0.9)
		usar.pressed.emit()
	await _esperar(1.5)
	_limpiar(dia)
	# 4) agenda legislativa por etapas
	await _rotulo("Agenda legislativa\npor etapas")
	var cat := motor.agenda.agenda_catalogo()
	if not cat.is_empty():
		motor.agenda.presentar(String(cat[0]["carta_id"]), "simple")
		PanelAgenda._recien = String(cat[0]["carta_id"])
	dia._abrir_panel("congreso")
	await _esperar(0.3)
	var sc: Array = dia._zona_panel.find_children("*", "ScrollContainer", true, false)
	var ag: Array = dia._zona_panel.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text.begins_with("Agenda del gobierno"))
	if not sc.is_empty() and not ag.is_empty():
		(sc[0] as ScrollContainer).scroll_vertical = int(ag[0].get_global_rect().position.y - sc[0].get_global_rect().position.y) - 8
	await _esperar(3.0)
	dia._abrir_panel("mapa")
	# 5) telón con los rayos del ahorro
	await _rotulo("Cierre de semana:\nlos movimientos se guardan")
	motor.estado.bono_mov = {"aprobacion": 0, "asesores": 0}  # solo para el video: semana con 4 sobrantes e ingreso 5, así se ve guardarlos
	motor.estado.pa_actual = 4
	dia._terminar_turno()
	await _esperar(3.6)
	_limpiar(dia)
	# 6) escenas de campaña en TV
	await _rotulo("Debate, entrevista\ny franja en TV")
	var nombres: Dictionary = motor.catalogo_leyes["congreso"]["nombres"]
	var escenas := [
		{"id": "evt_camp_debate_final", "titulo": "Debate presidencial final", "hora": "22:00", "descripcion": "Los candidatos se enfrentan en cadena nacional. El moderador pregunta por seguridad.", "efectos": [], "escena": {"nombre": "Debate presidencial final", "ronda": 2, "rondas": 3}, "opciones": [{"texto": "Propones un plan concreto"}, {"texto": "Atacas al rival"}]},
		{"id": "evt_camp_entrevista_tv", "titulo": "Entrevista en televisión abierta", "hora": "21:00", "descripcion": "La conductora te pregunta por tu programa económico.", "efectos": [], "escena": {"nombre": "Entrevista en televisión abierta", "ronda": 1, "rondas": 2}, "opciones": [{"texto": "Explicas con cifras"}, {"texto": "Respondes con una anécdota"}]},
		{"id": "evt_camp_franja1", "titulo": "Franja televisiva: tu primer spot", "hora": "20:30", "descripcion": "Tu equipo prepara el primer spot de la franja electoral.", "efectos": [], "opciones": [{"texto": "Spot emotivo"}, {"texto": "Spot de propuestas"}]},
	]
	for ev in escenas:
		var ov: Control = OverlaysDia.evento(ev, func() -> void: pass, nombres, 3, func(_i: int) -> void: pass)
		dia._capa.add_child(ov)
		await _esperar(3.0)
		ov.queue_free()
	# 7) gráfico del mandato en la pantalla de fin
	await _rotulo("Tu mandato,\nsemana a semana")
	for s in range(40):
		if motor.estado.etapa != "gobierno":
			break
		Bots.jugar_turno(motor, "experto", rng)
		motor.terminar_turno()
	if motor.estado.etapa == "gobierno":
		motor.mandato.finalizar("fin_mandato")
	main.mostrar_fin()
	await _esperar(0.4)
	var sc2: Array = main._pantalla.find_children("*", "ScrollContainer", true, false)
	var g: Array = main._pantalla.find_children("*", "GraficoMandato", true, false)
	if not sc2.is_empty() and not g.is_empty():
		(sc2[0] as ScrollContainer).ensure_control_visible(g[0])
	await _esperar(3.5)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(main.RUTA_GUARDADO))
	quit()
