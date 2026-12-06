extends SceneTree
## Lista de bots #41: los botones de la fila Chile/Continente/Redes/Campaña/Mundo del panel Nación miden al menos 48 px de alto,
## pulsarlos cambia la vista mostrada y, con letra grande, ninguno baja de 44 px. Sale con código != 0 si algo falla.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO FILA NACION: ", msg)


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _init() -> void:
	_correr.call_deferred()


func _mapa(n: Node) -> MapaContinente:
	for c in n.find_children("*", "Control", true, false):
		if c is MapaContinente:
			return c
	return null


func _firma(caja: Node) -> String:
	## Qué se muestra: visibilidad de cada vista y texto de la línea de información.
	var s := PackedStringArray()
	for k in range(1, caja.get_child_count()):
		s.append(str((caja.get_child(k) as CanvasItem).visible))
	return ",".join(s) + "|" + str(caja.get_child(3).get("text"))


func _abrir(main: Node) -> Node:
	main.mostrar_dia()
	await _cuadros(4)
	var dia: PantallaDia = main._pantalla
	for h in dia._capa.get_children():
		if h != dia._toast:
			h.queue_free()
	await _cuadros(2)
	dia._abrir_panel("nacion")
	await _cuadros(4)
	var cont := _mapa(dia)
	_check(cont != null, "el panel Nación trae el mapa del continente")
	if cont == null:
		return null
	return cont.get_parent()


func _botones(caja: Node) -> Array[Button]:
	var r: Array[Button] = []
	for b in caja.get_child(0).get_children():
		if b is Button:
			r.append(b)
	return r


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_fila_nacion.json"
	Tutorial.marcar_visto()
	Ajustes.escala_prueba = 0.0
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20260415, partido)
	m.estado.etapa = "gobierno"
	m.estado.turno_actual = 6
	m.estado.dia_actual = 36
	main.motor = m
	# Caso normal: cada botón visible mide >= 48 px y su pulsación cambia lo mostrado.
	var caja := await _abrir(main)
	if caja != null:
		var bs := _botones(caja)
		_check(bs.size() == 5, "la fila trae 5 botones (%d)" % bs.size())
		var firmas: Dictionary = {}
		var visibles := 0
		for b in bs:
			if not b.visible:
				continue
			visibles += 1
			_check(b.get_global_rect().size.y >= PanelNacionCompleto.ALTO_FILA - 0.5, "«%s» mide %s de alto (mín. 48)" % [b.text, b.get_global_rect().size.y])
			b.pressed.emit()
			await _cuadros(3)
			var f := _firma(caja)
			_check(not firmas.has(f), "pulsar «%s» muestra algo distinto de los anteriores (%s)" % [b.text, f])
			firmas[f] = b.text
		_check(visibles >= 3, "al menos Chile, Continente y Mundo son visibles en gobierno (%d)" % visibles)
		# Caso inválido: Campaña no existe fuera de campaña.
		_check(not bs[3].visible, "Campaña oculta fuera de la campaña")
		_check(bs[4].visible, "Mundo visible fuera de la campaña")
		# Chile vuelve a mostrar el mapa regional.
		bs[0].pressed.emit()
		await _cuadros(2)
		_check(bool((caja.get_child(1) as CanvasItem).visible) and not bool((caja.get_child(2) as CanvasItem).visible), "Chile muestra el mapa regional y oculta el continente")
	# Caso límite: letra grande, ningún botón visible por debajo de 44 px.
	for escala in [1.3, 1.5]:
		Ajustes.escala_prueba = escala
		var caja2 := await _abrir(main)
		if caja2 == null:
			continue
		for b in _botones(caja2):
			if b.visible:
				_check(b.get_global_rect().size.y >= Tema.TACTIL - 0.5, "letra x%s: «%s» mide %s (mín. 44)" % [str(escala), b.text, b.get_global_rect().size.y])
		var bc: Button = _botones(caja2)[1]
		var antes := _firma(caja2)
		bc.pressed.emit()
		await _cuadros(3)
		_check(_firma(caja2) != antes, "con letra x%s pulsar Continente sigue cambiando la vista" % str(escala))
	Ajustes.escala_prueba = 0.0
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	print("FILA NACION 48PX: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
