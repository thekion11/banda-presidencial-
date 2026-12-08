extends SceneTree
## Segundo video de animaciones (30-nov-2026, el usuario: «vez que falta en el video»): lo que no salió en el primero.
## Una ley de la agenda llega a votación, una bala de plata usada, fondos a un ministerio, delegar, coalición, Comité 3D,
## fuegos de obra terminada, el piso que sostiene la aprobación, el fin de la luna de miel, el escándalo, el debate con
## caras y el gráfico del mandato con años. Recorrido para el modo Movie Maker; no cambia nada del juego.
##   xvfb-run -a -s "-screen 0 1000x1800x24" godot --path . --rendering-method gl_compatibility \
##     --write-movie /tmp/anim2/cuadro.png --fixed-fps 30 -s tests/grabar_animaciones_2.gd
##   ffmpeg -framerate 30 -i /tmp/anim2/cuadro%08d.png -c:v libx264 -pix_fmt yuv420p animaciones_2.mp4

var main: Node
var motor: MotorTurno
var dia: Node
var rng := RandomNumberGenerator.new()


func _init() -> void:
	_correr.call_deferred()


func _esperar(seg: float) -> void:
	await create_timer(seg).timeout


func _limpiar() -> void:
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


func _boton(raiz: Node, inicio: String) -> Button:
	for b in raiz.find_children("*", "Button", true, false):
		var bb := b as Button
		if bb.text.begins_with(inicio) and bb.is_visible_in_tree() and not bb.disabled and not bb.is_queued_for_deletion():
			return bb
	return null


func _semana_rapida(n: int) -> void:
	## Semanas jugadas por el bot sin pantalla (para llegar a una semana dada).
	for i in range(n):
		if motor.estado.etapa != "gobierno":
			return
		Bots.jugar_turno(motor, "experto", rng)
		motor.terminar_turno()


func _correr() -> void:
	Movimiento.forzado = 1
	Tutorial.ruta = "user://preferencias_video_anim2.json"
	Tutorial.marcar_visto()
	main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _esperar(0.3)
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	partido["indicadores_iniciales"]["aprobacion"] = 90.0
	motor = Partida.crear(d, 7, partido)
	rng.seed = 7
	for s in range(8):
		Bots.jugar_turno(motor, "experto", rng)
		motor.terminar_turno()
	if not bool(motor.resolver_eleccion_presidencial()["electo"]):
		quit()
		return
	motor.iniciar_turno()
	main.motor = motor
	main.mostrar_gabinete()
	await _esperar(0.4)
	var conf := _boton(main._pantalla, "Confirmar gabinete")
	if conf != null:
		conf.pressed.emit()
	await _esperar(0.3)
	main.mostrar_dia()
	await _esperar(0.4)
	dia = main._pantalla
	_limpiar()
	# 1) Agenda: el proyecto entra con discusión inmediata y el baúl ya permite usar una bala
	await _rotulo("Agenda: presentas un proyecto\ncon urgencia simple")
	var cat := motor.agenda.agenda_catalogo()
	if not cat.is_empty():
		motor.agenda.presentar(String(cat[0]["carta_id"]), "simple")
		PanelAgenda._recien = String(cat[0]["carta_id"])
	dia._refrescar()
	dia._abrir_panel("congreso")
	await _esperar(0.3)
	var sc: Array = dia._zona_panel.find_children("*", "ScrollContainer", true, false)
	var ag: Array = dia._zona_panel.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text.begins_with("Agenda del gobierno"))
	if not sc.is_empty() and not ag.is_empty():
		(sc[0] as ScrollContainer).scroll_vertical = int(ag[0].get_global_rect().position.y - sc[0].get_global_rect().position.y) - 8
	await _esperar(2.4)
	dia._abrir_panel("mapa")
	await _rotulo("Bala de plata: urgencia\nsobre tu proyecto")
	dia._abrir_baul()
	await _esperar(1.4)
	var usar := _boton(dia._capa, "Usar")
	if usar != null:
		usar.pressed.emit()
		await _esperar(1.0)
		usar.pressed.emit()
	await _esperar(2.0)
	_limpiar()
	# 2) La semana cierra: telón y votación del proyecto en el Congreso (hemiciclo)
	await _rotulo("La semana cierra:\ntu proyecto se vota")
	dia._terminar_turno()
	await _esperar(9.0)
	_limpiar()
	# 3) Fondos a un ministerio
	await _rotulo("Presupuesto extra\na un ministerio")
	dia._abrir_panel("gabinete")
	var hoja := HojasGestion.abrir(dia._zona_panel, "hacienda", dia.motor, func(_t: String) -> void: pass, func() -> void: pass)
	await _esperar(1.0)
	var dar := _boton(hoja, "")
	for b in hoja.find_children("*", "Button", true, false):
		if not (b as Button).find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text == "Dar extra").is_empty():
			dar = b
			break
	if dar != null:
		dar.pressed.emit()
		await _esperar(1.4)
		var nivel := _boton(hoja, "Pequeño")
		if nivel != null:
			nivel.pressed.emit()
	await _esperar(2.2)
	hoja.queue_free()
	# 4) Coalición
	await _rotulo("Tu coalición")
	PanelGestion.pestana = "coalicion"
	dia._abrir_panel("gabinete")
	await _esperar(2.6)
	PanelGestion.pestana = "gabinete"
	dia._abrir_panel("mapa")
	# 5) Delegar una carta en un ministro
	await _rotulo("Delegar una carta\nen un ministro")
	if not motor.estado.mano.is_empty():
		dia._capa.add_child(PanelDelegar.crear(motor, 0, "biobio", func(_r: Variant) -> void: pass))
	await _esperar(3.0)
	_limpiar()
	# 6) Comité 3D y fuegos de obra terminada
	await _rotulo("Comité de Planificación\nen 3D")
	motor.estado.propuestas_abiertas.append("prop_metro_suroriente")  # solo para el video: una propuesta abierta trae el botón 3D
	dia._abrir_panel("comite")
	await _esperar(0.6)
	var b3d := _boton(dia._zona_panel, "3D")
	if b3d != null:
		b3d.pressed.emit()
	await _esperar(3.2)
	dia._abrir_panel("mapa")
	await _rotulo("Obra terminada:\nfuegos sobre la región")
	dia._mapa.lanzar_fuegos("biobio")
	dia._mapa.lanzar_fuegos("metropolitana", 0.5)
	await _esperar(4.0)
	# 7) El piso ideológico sostiene la aprobación (vitrina del rebote del chip)
	await _rotulo("Piso ideológico:\ntu base te sostiene")
	var chip_ap: Control = dia._r["chips"]["aprobacion"].get_parent().get_parent()
	Movimiento.latido(chip_ap, 1.1)
	Movimiento.destello(chip_ap, Tema.CREMA)
	await _esperar(2.0)
	# 8) Fin de la luna de miel (semana 13)
	await _rotulo("Termina la luna de miel")
	var hasta := int(motor.catalogo_leyes["luna_de_miel"]["semanas"]) - motor.estado.turno_actual
	_semana_rapida(maxi(0, hasta))
	dia._refrescar()
	await _esperar(1.0)
	dia._terminar_turno()
	await _esperar(6.5)
	_limpiar()
	# 9) Escándalo en un ministerio
	await _rotulo("Estalla una polémica")
	var mins: Array = motor.estado.gabinete
	if not mins.is_empty():
		GolpePrensa.mostrar(dia._capa, motor.catalogo_ministros[mins[0]], [chip_ap, dia._r["chips"]["capital"].get_parent().get_parent()])
	await _esperar(3.4)
	_limpiar()
	# 10) Debate con caras
	await _rotulo("Debate: ahora con caras")
	var deb := {"id": "evt_camp_debate_final", "titulo": "Debate presidencial final", "hora": "22:00", "descripcion": "Tus rivales te acusan de prometer sin financiamiento.", "efectos": [], "escena": {"nombre": "Debate presidencial final", "ronda": 2, "rondas": 3}, "opciones": [{"texto": "Mostrar las cifras del programa"}, {"texto": "Contraatacar al rival"}]}
	dia._capa.add_child(OverlaysDia.evento(deb, func() -> void: pass, motor.catalogo_leyes["congreso"]["nombres"], 50, func(_i: int) -> void: pass))
	await _esperar(3.0)
	_limpiar()
	# 11) Gráfico del mandato con años
	await _rotulo("Tu mandato, con los años\ny la elección marcada")
	_semana_rapida(260)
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
