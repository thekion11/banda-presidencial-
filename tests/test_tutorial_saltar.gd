extends SceneTree
## Pendiente rápida #17: el botón «Saltar tutorial» está desde el primer paso, mide >= 44 px, cierra la capa,
## guarda la preferencia de tutorial visto y deja la mano libre para recibir gestos. Sale con 1 si algo falla.

var _fallos := 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		print("FALLO: ", msg)


func _init() -> void:
	Movimiento.forzado = 0  # sin animaciones: estado final estable
	_correr.call_deferred()


func _boton(nodo: Node, texto: String) -> Button:
	for b in nodo.find_children("*", "Button", true, false):
		if (b as Button).text == texto:
			return b
	return null


func _textos(nodo: Node) -> String:
	var t: PackedStringArray = []
	for l in nodo.find_children("*", "Label", true, false):
		t.append((l as Label).text)
	return "\n".join(t)


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_prueba_saltar.json"  # no tocar las preferencias reales
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	_check(Tutorial.debe_mostrar(), "sin preferencias el tutorial debe mostrarse")
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var resp: Array[Dictionary] = []
	for p in main.datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	main.motor = Partida.crear(main.datos, 17, GeneradorPartido.construir_partido("U", "UUU", "metropolitana", resp, main.datos["ideologia"]))
	_check(main.motor.estado.etapa == "campana" and main.motor.estado.turno_actual == 1, "la partida nueva empieza en la semana 1 de campaña")
	main.mostrar_dia()
	for _k in range(4):
		await process_frame
	var dia: Node = main._pantalla
	_check(dia is PantallaDia, "se esperaba la pantalla del día")
	if not (dia is PantallaDia):
		_terminar(main)
		return
	var tuts: Array = dia._capa.find_children("*", "Tutorial", true, false)
	_check(tuts.size() == 1, "la primera partida debe mostrar el tutorial (hay %d)" % tuts.size())
	if tuts.size() != 1:
		_terminar(main)
		return
	var t: Node = tuts[0]
	_check(_textos(t).contains("PASO 1 DE %d" % Tutorial.PASOS.size()), "el tutorial debe estar en el paso 1")
	# 1) el botón existe en el paso 1
	var saltar := _boton(t, "Saltar tutorial")
	_check(saltar != null, "el paso 1 debe ofrecer «Saltar tutorial»")
	if saltar == null:
		_terminar(main)
		return
	_check(saltar.is_visible_in_tree() and not saltar.disabled, "«Saltar tutorial» debe estar visible y activo")
	# 2) zona táctil >= 44 px
	var tam := saltar.get_global_rect().size
	_check(tam.x >= Tema.TACTIL - 0.5 and tam.y >= Tema.TACTIL - 0.5, "«Saltar tutorial» mide %s (mín. %d)" % [tam, int(Tema.TACTIL)])
	# 3) al pulsarlo la capa desaparece
	saltar.pressed.emit()
	await process_frame
	await process_frame
	_check(dia._capa.find_children("*", "Tutorial", true, false).is_empty(), "al saltar, la capa del tutorial debe desaparecer")
	# 4) la preferencia queda guardada
	_check(FileAccess.file_exists(Tutorial.ruta), "saltar debe escribir el archivo de preferencias")
	_check(bool(Tutorial._prefs().get("tutorial_visto", false)), "saltar debe guardar «tutorial_visto»")
	_check(not Tutorial.debe_mostrar(), "tras saltarlo el tutorial no debe repetirse")
	# 5) la mano vuelve a recibir gestos: nada que bloquee el ratón cubre su centro
	var mano: Control = dia._mano
	_check(mano != null and mano.is_visible_in_tree(), "la mano debe seguir visible")
	if mano != null:
		var centro := mano.get_global_rect().get_center()
		for n in dia._capa.find_children("*", "Control", true, false):
			var c := n as Control
			if c.is_queued_for_deletion() or not c.is_visible_in_tree() or c.mouse_filter != Control.MOUSE_FILTER_STOP:
				continue
			if c is Toast or (dia._toast != null and dia._toast.is_ancestor_of(c)):
				continue
			if c.get_global_rect().has_point(centro):
				_check(false, "tras saltar, %s (%s) sigue tapando la mano" % [c.name, c.get_class()])
	_terminar(main)


func _terminar(main: Node) -> void:
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	if _fallos == 0:
		print("TUTORIAL SALTAR OK")
	quit(1 if _fallos > 0 else 0)
