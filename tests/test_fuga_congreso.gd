extends SceneTree
## La pestaña Congreso (agenda legislativa) no deja memoria viva al cerrarse: «pintar» guardaba su propio diccionario en un ciclo de referencias y,
## con él, el catálogo de proyectos (medido en la revisión del 1-dic-2026: ~1,5 MB por apertura, lineal). Tope: 8 MB tras 20 aperturas.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO FUGA CONGRESO: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_fuga.json"
	Tutorial.marcar_visto()
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var resp: Array[Dictionary] = []
	for p in main.datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, main.datos["ideologia"])
	var m := Partida.crear(main.datos, 5, partido)
	m.estado.etapa = "gobierno"
	main.motor = m
	var nada := func(_a = null, _b = null, _c = null) -> void: pass
	for i in range(3):  # calentamiento: cachés y recursos de la primera vez
		var w := PanelAgenda.presentar(m, nada, "")
		root.add_child(w)
		await process_frame
		w.queue_free()
		await process_frame
	var antes := OS.get_static_memory_usage()
	for i in range(20):
		var p := PanelAgenda.presentar(m, nada, "")
		root.add_child(p)
		await process_frame
		p.queue_free()
		await process_frame
	var delta := float(OS.get_static_memory_usage() - antes) / 1048576.0
	_check(delta < 8.0, "20 aperturas del panel de agenda dejan %.1f MB vivos (tope 8)" % delta)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	print("FUGA CONGRESO: %s (+%.1f MB)" % ["OK" if _fallos == 0 else "%d fallos" % _fallos, delta])
	quit(1 if _fallos > 0 else 0)
