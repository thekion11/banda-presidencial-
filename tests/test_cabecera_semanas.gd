extends SceneTree
## Prueba del dueño del 7-dic-2026: «en el lado izquierdo superior debería decir semanas no días» y «al momento de meterse al mapa debería el
## botón de salida decir salir no 2d». En gobierno la cabecera dice «Semana N» (1 turno = 1 semana) en vertical y en horizontal; nunca «Día»;
## al pasar la semana sube en 1. El mapa urbano se cierra con «Salir» (no hay botón «2D» para salir) y al salir vuelve la pantalla del día.

var _fallos: int = 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		print("FALLO CABECERA: ", msg)


func _init() -> void:
	Movimiento.forzado = 0
	_correr.call_deferred()


func _gobierno(datos: Dictionary) -> MotorTurno:
	for semilla in range(1, 12):
		var rng := RandomNumberGenerator.new()
		rng.seed = semilla * 31 + 7
		var resp: Array[Dictionary] = []
		for p in datos["ideologia"]["preguntas"]:
			resp.append(p["opciones"][rng.randi_range(0, 2)])
		var partido := GeneradorPartido.construir_partido("Partido Prueba", "PRU", "metropolitana", resp, datos["ideologia"])
		partido["dificultad"] = "facil"
		var m := Partida.crear(datos, semilla, partido)
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			m.terminar_turno()  # pasada la transición del gabinete (semana 1), la pantalla del día abre directo
			return m
	return null


func _probar(horizontal: bool) -> void:
	var donde := "horizontal" if horizontal else "vertical"
	Disposicion.escritorio = horizontal
	if horizontal:
		root.size = Vector2i(1280, 720)
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		root.content_scale_size = Vector2i(1280, 720)
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var m := _gobierno(main.datos)
	_check(m != null, "%s: se llegó al gobierno" % donde)
	if m == null:
		main.queue_free()
		return
	main.motor = m
	main.mostrar_dia()
	for _k in range(3):
		await process_frame
	var dia: Node = main._pantalla
	_check(dia is PantallaDia, "%s: se esperaba la pantalla del día" % donde)
	if not (dia is PantallaDia):
		main.queue_free()
		return
	_check(horizontal == Disposicion.activa(), "%s: el formato es el pedido" % donde)
	var tit := String(dia._r["dia"].text)
	_check(tit == "Semana %d" % m.estado.turno_actual, "%s: la cabecera dice «%s» y el motor está en la semana %d" % [donde, tit, m.estado.turno_actual])
	_check(not tit.contains("Día") and not tit.contains("día"), "%s: la cabecera no habla de días (%s)" % [donde, tit])
	var antes := m.estado.turno_actual
	m.terminar_turno()
	dia._refrescar()
	_check(String(dia._r["dia"].text) == "Semana %d" % (antes + 1), "%s: tras terminar la semana dice «Semana %d» (dice «%s»)" % [donde, antes + 1, dia._r["dia"].text])
	# el mapa urbano: botón de salida «Salir», sin «2D»
	dia._abrir_urbano()
	await process_frame
	var botones: Array = dia._capa.find_children("*", "Button", true, false)
	var salir := botones.filter(func(b: Button) -> bool: return b.text == "Salir")
	var dos_d := botones.filter(func(b: Button) -> bool: return b.text == "2D")
	_check(salir.size() == 1, "%s: el mapa urbano tiene un botón «Salir» (hay %d)" % [donde, salir.size()])
	_check(dos_d.is_empty(), "%s: el mapa urbano ya no tiene un botón «2D» para salir" % donde)
	if salir.size() == 1:
		var b: Button = salir[0]
		_check(b.size.x >= 44.0 and b.size.y >= 44.0, "%s: «Salir» es una zona táctil de al menos 44 px (%s)" % [donde, str(b.size)])
		var fnt := b.get_theme_font("font")
		_check(fnt.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x <= b.size.x, "%s: «Salir» entra entero en su botón" % donde)
		b.pressed.emit()
		await process_frame
		await process_frame
		_check(dia._capa.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.text == "Salir").is_empty(), "%s: tras «Salir» el mapa urbano se cerró" % donde)
		_check(String(dia._r["dia"].text) == "Semana %d" % m.estado.turno_actual, "%s: al volver sigue diciendo la semana" % donde)
	main.queue_free()
	await process_frame


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_cabecera.json"
	Tutorial.marcar_visto()
	await _probar(false)
	await _probar(true)
	Disposicion.escritorio = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	print("test_cabecera_semanas: ", "OK" if _fallos == 0 else "FALLO")
	quit(0 if _fallos == 0 else 1)
