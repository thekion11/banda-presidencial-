extends SceneTree
## Regresión de las fugas que halló la prueba de aguante (tools/prueba_aguante_fps.gd, 4-dic-2026): cada vuelta por la interfaz dejaba
## ~50 MB, ~67 objetos y 2 nodos huérfanos. Causas: MotorIntermedias guardaba una referencia fuerte al motor (ciclo RefCounted: ningún
## motor se liberaba, con sus catálogos), LeyendaMetro compacta creaba un HFlowContainer que nunca usaba y PantallaIntermedias creaba la
## columna derecha también en el teléfono. PanelCoalicion creaba una fila por cada partido no aliado que nunca añadía (6-dic-2026). Además: todas las pantallas de RecorridoUI y partidas largas mantienen planos objetos y huérfanos. Aquí: un motor soltado se libera, y armar y cerrar esas pantallas no deja nodos huérfanos.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO FUGA PANTALLAS: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _huerfanos() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))


func _correr() -> void:
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var datos: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, datos["ideologia"])
	# 1) Un motor que nadie usa se libera (antes el ciclo con MotorIntermedias lo dejaba vivo para siempre).
	var suelto := Partida.crear(datos, 5, partido)
	var ref: WeakRef = weakref(suelto)
	suelto = null
	_check(ref.get_ref() == null, "un MotorTurno soltado sigue vivo (ciclo de referencias con un sub-motor)")
	# 2) Armar y cerrar el mapa urbano y las elecciones de mitad de mandato no deja nodos huérfanos.
	var m := Partida.crear(datos, 5, partido)
	m.estado.etapa = "gobierno"
	var nada := func() -> void: pass
	var constructores: Dictionary = {
		"mapa urbano": func() -> Control: return PantallaUrbano.crear(m, UrbanoBase.datos(), nada, func(_o: Dictionary) -> void: pass),
		"intermedias": func() -> Control: return PantallaIntermedias.crear(m, datos["regiones"], IntermediasUI.simular(m, 1), nada),
		# PanelCoalicion creaba la fila de botones «Cuotas/Salir» para cada partido y solo la usaba con los aliados: 15 HBoxContainer huérfanos
		# por apertura sin aliados (fuzz_ui_total en CI, 6-dic-2026: «nodos huérfanos acumulados: 45»).
		"coalición sin aliados": func() -> Control: return PanelCoalicion.crear(m, func(_t: String) -> void: pass, nada),
	}
	for nombre in constructores:
		for i in range(2):  # calentamiento
			var w: Control = constructores[nombre].call()
			root.add_child(w)
			await process_frame
			w.queue_free()
			await process_frame
		var antes := _huerfanos()
		for i in range(5):
			var w: Control = constructores[nombre].call()
			root.add_child(w)
			await process_frame
			w.queue_free()
			await process_frame
		var delta := _huerfanos() - antes
		_check(delta == 0, "%s: 5 aperturas dejan %d nodos huérfanos" % [nombre, delta])
		if delta != 0:
			Node.print_orphan_nodes()
	main.queue_free()
	await process_frame
	await _recorrido_completo()
	_partidas_largas(datos, partido)
	print("FUGA PANTALLAS: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)


func _objetos() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_COUNT))


func _recorrido_completo() -> void:
	## 3) Todas las pantallas de RecorridoUI: tras el calentamiento, otra vuelta no deja huérfanos ni objetos de más.
	var nada := func(_main: Node, _paso: String) -> void: pass
	for v in range(2):  # dos vueltas de calentamiento: cachés estáticos (mapa urbano, preparar) se llenan una vez
		await RecorridoUI.recorrer(self, nada)
	for i in range(3):
		await process_frame
	var obj := _objetos()
	var orf := _huerfanos()
	await RecorridoUI.recorrer(self, nada)
	for i in range(3):
		await process_frame
	_check(_huerfanos() - orf == 0, "recorrido completo: la 2ª vuelta deja %d nodos huérfanos" % (_huerfanos() - orf))
	_check(_objetos() - obj <= 5, "recorrido completo: la 2ª vuelta deja %d objetos vivos de más" % (_objetos() - obj))


func _partidas_largas(datos: Dictionary, partido: Dictionary) -> void:
	## 4) Partidas enteras jugadas por un bot: al soltar cada motor, los objetos vivos vuelven al mismo nivel (sin ciclos ni cachés que crezcan).
	var rng := RandomNumberGenerator.new()
	var conteos: Array[int] = []
	for g in range(3):
		rng.seed = 100 + g
		var m := Partida.crear(datos, 100 + g, partido)
		var semanas := int(datos["leyes"]["hemiciclo"]["semanas_campana"])
		for t in range(400):
			if not MotorTurno.ETAPAS_JUEGO.has(m.estado.etapa):
				break
			if m.estado.etapa == "campana" and m.estado.eleccion_pendiente(semanas):
				m.resolver_eleccion_presidencial()
				if MotorTurno.ETAPAS_JUEGO.has(m.estado.etapa):
					m.iniciar_turno()
				continue
			Bots.jugar_turno(m, "estratega", rng)
			m.terminar_turno()
		m = null
		conteos.append(_objetos())
	_check(conteos[2] - conteos[1] <= 2, "partidas largas: los objetos vivos crecen entre partidas %s" % str(conteos))
