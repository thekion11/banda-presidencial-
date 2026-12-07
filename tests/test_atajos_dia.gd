extends SceneTree
## Teclado en la pantalla del día de Windows y aviso de caja fiscal crítica: 1 a 5 eligen carta, flechas cambian, Enter juega, D delega, Espacio termina la semana;
## nada de eso pasa con algo abierto encima ni fuera del escritorio. El chip de Fiscal se pone en alerta bajo el umbral y avisa una sola vez al cruzarlo.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO ATAJOS DIA: ", msg)


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _tecla(codigo: Key, extra := {}) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.pressed = true
	e.alt_pressed = bool(extra.get("alt", false))
	return e


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	# Función pura
	_check(AtajosDia.accion(_tecla(KEY_3), 5) == {"tipo": "elegir", "valor": 2}, "la tecla 3 elige la tercera carta")
	_check(AtajosDia.accion(_tecla(KEY_5), 3).is_empty(), "una tecla de carta que no existe no hace nada")
	_check(AtajosDia.accion(_tecla(KEY_ENTER), 5)["tipo"] == "jugar" and AtajosDia.accion(_tecla(KEY_D), 5)["tipo"] == "delegar" and AtajosDia.accion(_tecla(KEY_SPACE), 5)["tipo"] == "avanzar", "Enter juega, D delega, Espacio avanza")
	_check(AtajosDia.accion(_tecla(KEY_ENTER, {"alt": true}), 5).is_empty(), "Alt+Enter sigue siendo pantalla completa, no jugar")
	var suelta := _tecla(KEY_1)
	suelta.pressed = false
	_check(AtajosDia.accion(suelta, 5).is_empty(), "soltar la tecla no cuenta")
	# En la pantalla
	Tutorial.ruta = "user://preferencias_atajos_dia.json"
	Tutorial.marcar_visto()
	Disposicion.escritorio = true
	root.size = Vector2i(1280, 720)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_size = Vector2i(1280, 720)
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
	main.mostrar_dia()
	await _cuadros(6)
	var dia: PantallaDia = main._pantalla
	for h in dia._capa.get_children():
		if h != dia._toast:
			h.queue_free()
	await _cuadros(2)
	AtajosDia.ejecutar(dia, _tecla(KEY_3))
	_check(dia._sel == 2 and dia._mano_tocada, "la tecla 3 elige la carta 3 en la pantalla")
	AtajosDia.ejecutar(dia, _tecla(KEY_LEFT))
	_check(dia._sel == 1, "la flecha izquierda retrocede")
	var cartas_antes := m.estado.registro_acciones.size()
	var pa_antes := m.estado.pa_actual
	AtajosDia.ejecutar(dia, _tecla(KEY_ENTER))
	await _cuadros(4)
	_check(m.estado.registro_acciones.size() > cartas_antes or m.estado.pa_actual != pa_antes, "Enter juega la carta elegida")
	# Con algo abierto encima no hace nada
	var tapa := Control.new()
	dia._capa.add_child(tapa)
	var sel := dia._sel
	AtajosDia.ejecutar(dia, _tecla(KEY_1))
	_check(dia._sel == sel, "con una capa abierta las teclas no actúan")
	tapa.queue_free()
	await _cuadros(2)
	# Fuera del escritorio
	Disposicion.escritorio = false
	AtajosDia.ejecutar(dia, _tecla(KEY_2))
	_check(dia._sel == sel, "fuera del escritorio las teclas no hacen nada")
	Disposicion.escritorio = true
	# Caja fiscal crítica
	var critico := float(d["leyes"]["dinamica"]["fiscal_critico"])
	m.estado.indicadores["fiscal"] = critico - 5.0
	dia._refrescar()
	await _cuadros(3)
	var chips: Array = dia._r["chips"].keys()
	var chip: Control = dia._r["chips"]["fiscal"].get_parent().get_parent()
	_check(chip.tooltip_text.contains("Caja fiscal bajo") and chip.get_meta("tinta") == Tema.mal(), "bajo el umbral el chip de Fiscal avisa y se pone en alerta")
	m.estado.indicadores["fiscal"] = critico + 10.0
	dia._refrescar()
	await _cuadros(3)
	_check(not chip.tooltip_text.contains("Caja fiscal bajo") and chip.get_meta("tinta") == Tema.ORO, "al recuperarse el chip vuelve a la normalidad (solo queda la explicación del ítem 172)")
	Disposicion.escritorio = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	print("ATAJOS DIA: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
