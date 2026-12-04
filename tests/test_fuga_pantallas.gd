extends SceneTree
## Regresión de las fugas que halló la prueba de aguante (tools/prueba_aguante_fps.gd, 4-dic-2026): cada vuelta por la interfaz dejaba
## ~50 MB, ~67 objetos y 2 nodos huérfanos. Causas: MotorIntermedias guardaba una referencia fuerte al motor (ciclo RefCounted: ningún
## motor se liberaba, con sus catálogos), LeyendaMetro compacta creaba un HFlowContainer que nunca usaba y PantallaIntermedias creaba la
## columna derecha también en el teléfono. Aquí: un motor soltado se libera, y armar y cerrar esas pantallas no deja nodos huérfanos.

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
	print("FUGA PANTALLAS: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
