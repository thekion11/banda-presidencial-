extends SceneTree
## #41: los botones de la fila Chile/Continente/Redes/Campaña/Mundo de Nación miden >= 48 px de alto, siguen pulsables
## (tocarlos cambia la vista) y, con campaña activa o sin ella, ningún botón visible baja de 48 px.

const MINIMO := 48.0

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO BOTONES NACION 48: ", msg)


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


func _boton(fila: Node, texto: String) -> Button:
	for b in fila.get_children():
		if b is Button and (b as Button).text == texto:
			return b
	return null


func _abrir(main: Node, etapa: String) -> Node:
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20260415, partido)
	if etapa == "gobierno":
		m.estado.etapa = "gobierno"
		m.estado.turno_actual = 6
		m.estado.dia_actual = 36
	main.motor = m
	main.mostrar_dia()
	await _cuadros(4)
	var dia: PantallaDia = main._pantalla
	for h in dia._capa.get_children():
		if h != dia._toast:
			h.queue_free()
	await _cuadros(2)
	dia._abrir_panel("nacion")
	await _cuadros(4)
	return dia


func _probar(main: Node, etapa: String) -> void:
	var dia := await _abrir(main, etapa)
	var cont := _mapa(dia)
	_check(cont != null, "%s: el panel Nación trae el mapa del continente" % etapa)
	if cont == null:
		return
	var caja: Node = cont.get_parent()
	var fila: Node = caja.get_child(0)
	var pn: Control = caja.get_child(1)
	var visibles := 0
	for b in fila.get_children():
		if b is Button and (b as Button).visible:
			visibles += 1
			var alto := (b as Button).get_global_rect().size.y
			_check(alto >= MINIMO - 0.5, "%s: «%s» mide %s de alto (mín. %d)" % [etapa, (b as Button).text, alto, int(MINIMO)])
			_check((b as Button).custom_minimum_size.y >= MINIMO, "%s: el mínimo de «%s» es %s" % [etapa, (b as Button).text, (b as Button).custom_minimum_size.y])
	_check(visibles >= 3, "%s: la fila muestra al menos Chile, Continente y Campaña/Mundo (%d)" % [etapa, visibles])
	var b_camp := _boton(fila, "Campaña")
	var b_mundo := _boton(fila, "Mundo")
	# caso límite: en campaña solo Campaña; sin campaña solo Mundo
	if etapa == "campana":
		_check(b_camp.visible and not b_mundo.visible, "campaña activa: Campaña visible y Mundo oculto")
	else:
		_check(b_mundo.visible and not b_camp.visible, "sin campaña: Mundo visible y Campaña oculto")
	# comportamiento: tocar cada botón cambia la vista y marca el botón activo en oro
	var b_cont := _boton(fila, "Continente")
	var b_chile := _boton(fila, "Chile")
	_check(pn.visible and not cont.visible, "%s: al abrir se ve Chile" % etapa)
	b_cont.pressed.emit()
	await _cuadros(2)
	_check(cont.visible and not pn.visible, "%s: tocar Continente muestra el continente" % etapa)
	var sb := b_cont.get_theme_stylebox("normal") as StyleBoxFlat
	_check(sb != null and sb.bg_color == Tema.ORO, "%s: Continente queda marcado en oro" % etapa)
	b_chile.pressed.emit()
	await _cuadros(2)
	_check(pn.visible and not cont.visible, "%s: tocar Chile vuelve a las regiones" % etapa)
	var extra: Button = b_camp if etapa == "campana" else b_mundo
	extra.pressed.emit()
	await _cuadros(2)
	_check(not pn.visible and not cont.visible, "%s: tocar %s oculta Chile y Continente" % [etapa, extra.text])
	var sb2 := extra.get_theme_stylebox("normal") as StyleBoxFlat
	_check(sb2 != null and sb2.bg_color == Tema.ORO, "%s: %s queda marcado en oro" % [etapa, extra.text])
	var alto_extra := extra.get_global_rect().size.y
	_check(alto_extra >= MINIMO - 0.5, "%s: tras tocarlo, %s sigue midiendo >= 48 (%s)" % [etapa, extra.text, alto_extra])


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_botones_nacion.json"
	Tutorial.marcar_visto()
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	await _probar(main, "campana")
	await _probar(main, "gobierno")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	print("BOTONES NACION 48: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
