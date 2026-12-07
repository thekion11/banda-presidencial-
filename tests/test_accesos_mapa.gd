extends SceneTree
## Accesos directos del mapa (issues #99 y #100; docs/MEJORAS_PRUEBA_03DIC.md críticas 1 y 6, ítems 13, 121 y 270):
## «Transporte público» abre el mapa del Metro, «Mundo» abre Nación › Mundo, y en campaña el selector de Nación
## muestra Campaña y también Mundo (antes Mundo desaparecía las 8 semanas de campaña).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO ACCESOS MAPA: ", msg)


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _init() -> void:
	_correr.call_deferred()


func _limpiar(dia: PantallaDia) -> void:
	for h in dia._capa.get_children():
		if h != dia._toast:
			h.queue_free()
	await _cuadros(2)


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_accesos.json"
	Tutorial.marcar_visto()
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	for etapa in ["campana", "gobierno"]:
		var m := Partida.crear(d, 20261205, partido)
		m.estado.etapa = etapa
		main.motor = m
		main.mostrar_dia()
		await _cuadros(4)
		var dia: PantallaDia = main._pantalla
		await _limpiar(dia)
		var tr := dia.find_child("BotonTransporte", true, false) as Button
		var mu := dia.find_child("AccesoMundo", true, false) as Button
		_check(tr != null and tr.is_visible_in_tree(), "el mapa muestra el acceso «Transporte» (%s)" % etapa)
		_check(mu != null and mu.is_visible_in_tree(), "el mapa muestra el acceso «Mundo» (%s)" % etapa)
		if tr == null or mu == null:
			continue
		_check(tr.size.x >= 48.0 and tr.size.y >= 48.0, "zona táctil de 48 px (%s)" % tr.size)
		var antes := dia._capa.get_child_count()
		tr.pressed.emit()
		await _cuadros(3)
		_check(dia._capa.get_child_count() == antes + 1 and not dia._raiz.visible, "«Transporte» abre el mapa del Metro (%s)" % etapa)
		await _limpiar(dia)
		mu.pressed.emit()
		await _cuadros(6)
		_check(dia._panel_actual == "nacion" and dia._zona_panel.visible, "«Mundo» abre el panel Nación (%s)" % etapa)
		var bm := dia.find_child("BotonMundo", true, false) as Button
		_check(bm != null and bm.is_visible_in_tree(), "el selector muestra Mundo también en %s" % etapa)
		var filas: Array = dia.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.has_meta("pais") and b.is_visible_in_tree())
		_check(filas.size() >= 4, "«Mundo» llega directo a la lista de países (%d filas, %s)" % [filas.size(), etapa])
		_check(not dia.has_meta("vista_nacion"), "la vista inicial no queda pegada para la próxima apertura")
		if etapa == "campana":
			var bc := dia.find_child("BotonCampana", true, false) as Button
			_check(bc != null and bc.is_visible_in_tree(), "en campaña sigue el botón Campaña")
		dia._abrir_panel("mapa")
		await _cuadros(2)
		var co := dia.find_child("AccesoContinente", true, false) as Button
		_check(co != null and co.is_visible_in_tree() and co.size.y >= 48.0, "el mapa muestra el acceso «Continente» de 48 px (%s)" % etapa)
		if co != null:
			co.pressed.emit()
			await _cuadros(6)
			_check(dia._panel_actual == "nacion" and not dia.has_meta("vista_nacion"), "«Continente» abre Nación › Continente (%s)" % etapa)
			dia._abrir_panel("mapa")
			await _cuadros(2)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	if _fallos == 0:
		print("ACCESOS MAPA OK")
	quit(1 if _fallos > 0 else 0)
