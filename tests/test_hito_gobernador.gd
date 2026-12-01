extends SceneTree
## V3: el hito de una obra dice lo que el gobernador de su región le cambia (y nada cuando no hay ajuste).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO HITO GOBERNADOR: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var datos := Datos.cargar_todo()
	var x := float(datos["leyes"]["intermedias"]["riesgo_regional_gobernador"])
	_check(PantallaHito.texto_gobernador(0.0) == "", "sin ajuste no hay texto")
	_check(PantallaHito.texto_gobernador(-x) == "Gobernador regional tuyo: Riesgo de ejecución −%d en esta obra." % int(x), "gobernador propio: %s" % PantallaHito.texto_gobernador(-x))
	_check(PantallaHito.texto_gobernador(x) == "Gobernador regional opositor: Riesgo de ejecución +%d en esta obra." % int(x), "gobernador opositor: %s" % PantallaHito.texto_gobernador(x))
	_check(PantallaHito.texto_gobernador(2.5).contains("+2,5"), "una cifra con decimales no se redondea")
	var m := AyudaV2.gobierno(datos, 41, [])
	m.estado.intermedias = {"regiones": [{"id": "valparaiso", "gobernador": "oposicion"}, {"id": "maule", "gobernador": "segunda_vuelta"}]}
	root.size = Vector2i(390, 844)
	for caso in [["valparaiso", true], ["maule", false], ["metropolitana", false]]:
		var obra := {"id": "obra_1_0", "nombre": "Hospital regional", "carta_id": "", "region": caso[0], "dias_totales": 960, "dias_avanzados": 200, "fase": 2, "retrasos": 0, "efectos_final": []}
		var hito := PantallaHito.crear(obra, datos["leyes"]["fases_obra"], func() -> void: pass, func() -> void: pass, [], m.obras.ajuste_gobernador(m.estado, String(caso[0])))
		root.add_child(hito)
		for _i in range(3):
			await process_frame
		var l: Label = hito.find_child("AjusteGobernador", true, false)
		_check((l != null) == bool(caso[1]), "%s: la línea del gobernador %s" % [caso[0], "aparece" if caso[1] else "no aparece"])
		if l != null:
			_check(l.text == PantallaHito.texto_gobernador(x) and l.get_global_rect().end.x <= 390.0, "la línea dice el ajuste del motor y cabe en el ancho")
		hito.queue_free()
		await process_frame
	m.cerrar()
	print("HITO GOBERNADOR: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
