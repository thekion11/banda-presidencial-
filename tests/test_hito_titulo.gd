extends SceneTree
## El título del hito de obra no queda debajo del botón de cerrar (×), tampoco con nombres largos ni con letra grande.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO HITO TITULO: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var datos := Datos.cargar_todo()
	root.size = Vector2i(390, 844)
	for nombre in ["Estación terminal, nueva línea de Metro", "Hospital", "Línea de Metro Centro–Norte · Subterránea directa por el eje de la Alameda"]:
		var obra := {"id": "obra_1_0", "nombre": nombre, "carta_id": "", "region": "metropolitana", "dias_totales": 960, "dias_avanzados": 760, "fase": 4, "retrasos": 0, "efectos_final": []}
		var hito := PantallaHito.crear(obra, datos["leyes"]["fases_obra"], func() -> void: pass, func() -> void: pass)
		root.add_child(hito)
		for _i in range(3):
			await process_frame
		var titulo: Label = hito.find_child("TituloHito", true, false)
		var cerrar: Button = hito.find_child("CerrarHito", true, false)
		_check(titulo != null and cerrar != null, "el hito tiene título y botón de cerrar")
		if titulo != null and cerrar != null:
			var t := titulo.get_global_rect()
			var c := cerrar.get_global_rect()
			_check(not t.intersects(c), "«%s»: el título (%s) no se cruza con el botón de cerrar (%s)" % [nombre, t, c])
			_check(t.size.x >= 200.0, "«%s»: el título conserva un ancho de lectura razonable (%.0f px)" % [nombre, t.size.x])
			_check(c.size.x >= 44.0 and c.size.y >= 44.0, "el botón de cerrar mide al menos 44 px")
		hito.queue_free()
		await process_frame
	print("HITO TITULO: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
