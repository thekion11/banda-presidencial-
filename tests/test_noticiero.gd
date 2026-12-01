extends SceneTree
## §CM: noticiero de la semana. Titulares = eventos de pantalla completa (hasta 3); la cinta lleva los avisos menores. Sin animaciones o
## sin titulares no aparece y la partida sigue al instante; con animaciones entra, se salta al tocarlo y llama una sola vez a lo que sigue.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO NOTICIERO: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var evs := [{"titulo": "Uno", "menor": false}, {"titulo": "Aviso", "menor": true}, {"titulo": "Dos"}, {"titulo": "Tres", "menor": false}, {"titulo": "Cuatro", "menor": false}, {"titulo": ""}]
	_check(Noticiero.titulares_de(evs) == ["Uno", "Dos", "Tres"], "los titulares son los eventos de pantalla completa, en orden y hasta %d" % Noticiero.MAX_TITULARES)
	_check(Noticiero.cinta_de(evs) == ["Aviso", "Cuatro"], "la cinta lleva los avisos menores y el titular que no cupo")
	_check(Noticiero.titulares_de([{"titulo": "Aviso", "menor": true}]).is_empty(), "una semana solo con avisos menores no tiene titulares")
	var capa := Control.new()
	capa.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(capa)
	var cuenta := [0]
	var fin := func() -> void: cuenta[0] += 1
	Movimiento.forzado = 0
	Noticiero.mostrar(capa, evs, fin)
	_check(cuenta[0] == 1 and capa.get_child_count() == 0, "sin animaciones no aparece y la semana sigue al instante")
	Movimiento.forzado = 1
	Noticiero.mostrar(capa, [{"titulo": "Aviso", "menor": true}], fin)
	_check(cuenta[0] == 2 and capa.get_child_count() == 0, "sin titulares no aparece")
	Noticiero.mostrar(capa, evs, fin)
	await process_frame
	await process_frame
	_check(cuenta[0] == 2 and capa.get_child_count() == 1, "con animaciones y titulares entra el noticiero y espera")
	var n: Noticiero = capa.get_child(0)
	_check(n.has_meta("atras") and n.mouse_filter == Control.MOUSE_FILTER_STOP, "tapa los toques de lo de atrás y responde al botón Atrás")
	var textos: Array[String] = []
	for l in n.find_children("", "Label", true, false):
		textos.append((l as Label).text)
		_check((l as Label).get_theme_font_size("font_size") >= 10, "letra de al menos 10 pt («%s»)" % (l as Label).text)
	_check(textos.has("ÚLTIMA HORA") and textos.has(Noticiero.CANAL) and textos.has("Aviso   ·   Cuatro"), "trae el sello, el canal ficticio y la cinta")
	var toque := InputEventMouseButton.new()
	toque.button_index = MOUSE_BUTTON_LEFT
	toque.pressed = true
	n.gui_input.emit(toque)
	n.gui_input.emit(toque)  # dos toques seguidos no llaman dos veces
	for _i in range(40):
		await process_frame
		if cuenta[0] == 3:
			break
	await process_frame
	_check(cuenta[0] == 3 and capa.get_child_count() == 0, "al tocarlo se va y llama una sola vez a lo que sigue (%d)" % cuenta[0])
	# Sin tocarlo también termina solo.
	Noticiero.mostrar(capa, [{"titulo": "Uno", "menor": false}], fin)
	var t0 := Time.get_ticks_msec()
	while cuenta[0] == 3 and Time.get_ticks_msec() - t0 < 6000:
		await process_frame
	_check(cuenta[0] == 4, "termina solo en un par de segundos")
	Movimiento.forzado = -1
	print("NOTICIERO: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
