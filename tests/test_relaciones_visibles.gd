extends SceneTree
## PR-24: la relación con los actores se ve durante la partida (pestaña Gabinete), con aviso del ministro a punto de renunciar y del que rinde más.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO RELACIONES VISIBLES: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var datos := Datos.cargar_todo()
	var m := AyudaV2.gobierno(datos, 41, [])
	var ident: Dictionary = datos["leyes"]["gabinete"]["identidad"]
	var base := float(datos["leyes"]["actores"]["base"])
	var paso := float(datos["leyes"]["actores"]["paso"])
	_check(PanelGestion.texto_relaciones(m) == "", "sin decisiones con actores no se muestra nada")
	# Dos desaires a Hacienda, un apoyo a la Contraloría.
	m.estado.decisiones = {"evt_min_hacienda": 2, "evt_cad_ajuste_regiones": 2, "evt_contraloria_objeta": 0}
	var t := PanelGestion.texto_relaciones(m)
	var hacienda := roundi(base - 2.0 * paso)
	_check(is_equal_approx(m.eventos.relacion_actor("min_hacienda"), base - 2.0 * paso), "la relación con Hacienda es la del motor")
	_check(t.contains("Hacienda %d" % hacienda) and t.contains("Contraloría %d" % roundi(base + paso)), "muestra las cifras del motor: %s" % t)
	_check(not t.contains("Ministerio"), "nombres cortos: %s" % t)
	var avisa := (base - 2.0 * paso) - paso <= float(ident["renuncia_bajo"])
	_check(t.contains("Hacienda %d (otro desaire y renuncia)" % hacienda) == avisa, "avisa de la renuncia solo si un desaire más cruza el umbral: %s" % t)
	_check(not t.contains("Contraloría %d (" % roundi(base + paso)), "la Contraloría no es un ministro: sin aviso de renuncia ni de rendimiento")
	_check(t.find("Hacienda") < t.find("Contraloría"), "primero la relación más tensa")
	# Tres apoyos a Hacienda: rinde más si llega al umbral.
	m.estado.decisiones = {"evt_min_hacienda": 0, "evt_cad_ajuste_regiones": 0, "evt_mem_hacienda_tensiona": 0}
	t = PanelGestion.texto_relaciones(m)
	_check(t.contains("(rinde más)") == (base + 3.0 * paso >= float(ident["estrella_sobre"])), "avisa del ministro que rinde más según el umbral: %s" % t)
	# Muchos actores: caben los primeros y el resto se cuenta.
	m.estado.decisiones = {}
	var n := 0
	for ev in datos["eventos"]:
		if ev.has("actor") and ev.has("opciones") and n < 12:
			m.estado.decisiones[String(ev["id"])] = 1
			n += 1
	var total := m.eventos.relaciones_actores().size()
	t = PanelGestion.texto_relaciones(m)
	_check(total <= PanelGestion.MAX_RELACIONES or t.contains("y %d más" % (total - PanelGestion.MAX_RELACIONES)), "con %d actores dice cuántos no caben: %s" % [total, t])
	# En la pestaña: la etiqueta aparece dentro del panel y no desborda el ancho del teléfono.
	root.size = Vector2i(390, 844)
	m.estado.turno_actual = 5
	PanelGestion.pestana = "gabinete"
	var panel := PanelGestion.crear(m, func(_x: String) -> void: pass, func() -> void: pass)
	panel.size = Vector2(358, 600)
	root.add_child(panel)
	for _i in range(3):
		await process_frame
	var l: Label = panel.find_child("RelacionesActores", true, false)
	_check(l != null and l.text == t, "la pestaña Gabinete muestra las relaciones")
	if l != null:
		_check(l.get_global_rect().end.x <= 390.0 and l.size.x > 100.0, "la etiqueta cabe en el ancho del teléfono (%s)" % l.get_global_rect())
	panel.queue_free()
	m.cerrar()
	print("RELACIONES VISIBLES: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
