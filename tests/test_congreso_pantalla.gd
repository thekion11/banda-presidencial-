extends SceneTree
## Etapa 2 de docs/DISENO_CONGRESO_ELECCION.md (§DR): la pantalla de la elección parlamentaria muestra la bancada que
## calculó el motor, cámaras completas (155 y 50), mayoría, regiones tocables con detalle, y la misma vista en la pestaña
## «Congreso». También en formato horizontal de escritorio. Solo lectura: abrirla no cambia el estado.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var resp: Array[Dictionary] = []
	for p in main.datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	main.motor = Partida.crear(main.datos, 9, GeneradorPartido.construir_partido("U", "UUU", "metropolitana", resp, main.datos["ideologia"]))
	var motor: MotorTurno = main.motor
	_check(PantallaCongresoElecto.resumen(motor).is_empty(), "sin elección no hay resumen")
	_check(PantallaCongresoElecto.vista(motor) == null, "sin elección no hay vista")
	for _i in range(int(main.datos["leyes"]["hemiciclo"]["semanas_campana"])):
		motor.terminar_turno()
	motor.resolver_eleccion_presidencial()
	var cong: Dictionary = motor.estado.extra.get("congreso", {})
	_check(not cong.is_empty(), "la 1ª vuelta deja el Congreso electo")
	var antes := JSON.stringify(cong)
	var r := PantallaCongresoElecto.resumen(motor)
	_check(int(r["total_camara"]) == 155, "la Cámara suma 155 (suma %d)" % int(r["total_camara"]))
	_check(int(r["total_senado"]) == 50, "el Senado suma 50 (suma %d)" % int(r["total_senado"]))
	_check(int(r["camara"][0]) == int(cong["diputados"]), "tu bancada en la Cámara es la del motor")
	_check(int(r["senado"][0]) == int(cong["senadores"]), "tu bancada en el Senado es la del motor")
	_check(r["regiones"].size() == 16, "16 regiones")
	_check(PantallaCongresoElecto.mayoria(155) == 78 and PantallaCongresoElecto.mayoria(50) == 26, "mayoría absoluta 78 y 26")
	_check(PantallaCongresoElecto.texto_mayoria(80, 155).begins_with("Tu bancada tiene mayoría"), "texto con mayoría")
	_check(PantallaCongresoElecto.texto_mayoria(30, 155).begins_with("Sin mayoría"), "texto sin mayoría")
	for horizontal in [false, true]:
		Disposicion.escritorio = horizontal
		if horizontal:
			root.size = Vector2i(1280, 720)
		var capa := Control.new()
		capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		root.add_child(capa)
		var seguido := {"ok": false}
		PantallaCongresoElecto.tras_vuelta(capa, motor, 1, func() -> void: seguido["ok"] = true)
		for _k in 3:
			await process_frame
		var pant := capa.find_child("PantallaCongresoElecto", true, false)
		_check(pant != null, "tras la 1ª vuelta se abre la pantalla (horizontal=%s)" % horizontal)
		_check(capa.find_children("*", "Hemiciclo", true, false).size() == 2, "dos hemiciclos")
		var b := capa.find_child("Region_metropolitana", true, false) as Button
		_check(b != null and b.size.y >= Tema.TACTIL - 0.5, "región tocable de ≥ 44 px")
		if b != null:
			var det := b.get_parent().get_node("Detalle") as Label
			_check(not det.visible, "el detalle parte cerrado")
			b.pressed.emit()
			_check(det.visible and det.text.contains("Diputados (47)"), "tocar abre el detalle: %s" % det.text)
		for l in capa.find_children("*", "Label", true, false):
			var lb := l as Label
			var t := lb.get_theme_font_size("font_size")
			_check(t >= 10, "letra mínima 10 en «%s» (%d)" % [lb.text.left(30), t])
		var pie: Array = capa.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.text == "Seguir")
		_check(pie.size() == 1, "botón Seguir")
		if pie.size() == 1:
			pie[0].pressed.emit()
		_check(bool(seguido["ok"]), "Seguir continúa el flujo")
		capa.queue_free()
		await process_frame
	Disposicion.escritorio = false
	var llamado := {"n": 0}
	var vacia := Control.new()
	PantallaCongresoElecto.tras_vuelta(vacia, motor, 2, func() -> void: llamado["n"] += 1)
	vacia.free()
	_check(int(llamado["n"]) == 1, "en la 2ª vuelta no se repite")
	var panel := PanelesDia.congreso(motor)
	_check(panel.find_child("CongresoElecto", true, false) != null, "la pestaña Congreso muestra la elección parlamentaria")
	_check(panel.find_child("Region_valparaiso", true, false) != null, "con regiones tocables")
	panel.free()
	_check(JSON.stringify(motor.estado.extra["congreso"]) == antes, "mirar no cambia el resultado")
	if _fallos == 0:
		print("CONGRESO PANTALLA OK")
	quit(1 if _fallos > 0 else 0)
