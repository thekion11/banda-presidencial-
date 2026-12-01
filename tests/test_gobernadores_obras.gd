extends SceneTree
## V3: tras las elecciones de mitad de mandato, el gobernador de cada región mueve el riesgo de ejecución de las obras de ESA región
## (`leyes.json › intermedias › riesgo_regional_gobernador`): menos con uno del oficialismo, más con uno de la oposición.

var _fallos := 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		print("FALLO GOBERNADORES OBRAS: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var x := float(datos["leyes"]["intermedias"]["riesgo_regional_gobernador"])
	var k := float(datos["leyes"]["obras"]["prob_retraso_por_riesgo"])
	var tope := float(datos["leyes"]["obras"]["tope_prob_retraso"])
	_check(x > 0.0 and x <= float(datos["leyes"]["intermedias"]["aprobacion_region_max"]), "el ajuste regional es positivo y no supera el tope regional acordado (%.1f)" % x)
	var m := AyudaV2.gobierno(datos, 41, [])
	var e := m.estado
	var o := m.obras
	e.indicadores["riesgo_ejecucion"] = 10.0
	# 1) Antes de la elección no hay ajuste en ninguna región.
	for r in m.regiones.catalogo:
		_check(o.ajuste_gobernador(e, String(r["id"])) == 0.0, "sin elección no hay ajuste (%s)" % r["id"])
	_check(is_equal_approx(o.prob_retraso(e, "metropolitana"), 10.0 * k), "sin elección la probabilidad sale solo del riesgo nacional")
	# 2) Con resultados: oficialismo baja, oposición sube, segunda votación pendiente no mueve, región desconocida o vacía tampoco.
	e.intermedias = {"regiones": [{"id": "metropolitana", "gobernador": "oficialismo"}, {"id": "valparaiso", "gobernador": "oposicion"}, {"id": "biobio", "gobernador": "segunda_vuelta"}]}
	_check(o.ajuste_gobernador(e, "metropolitana") == -x and o.ajuste_gobernador(e, "valparaiso") == x, "oficialismo −%.0f, oposición +%.0f" % [x, x])
	_check(o.ajuste_gobernador(e, "biobio") == 0.0 and o.ajuste_gobernador(e, "") == 0.0 and o.ajuste_gobernador(e, "nacional") == 0.0, "segunda votación pendiente, sin región y nacional: 0")
	_check(is_equal_approx(o.prob_retraso(e, "metropolitana"), (10.0 - x) * k) and is_equal_approx(o.prob_retraso(e, "valparaiso"), (10.0 + x) * k), "la probabilidad de retraso usa riesgo nacional ± ajuste")
	# 3) Límites: nunca negativa ni sobre el tope.
	e.indicadores["riesgo_ejecucion"] = 0.0
	_check(o.prob_retraso(e, "metropolitana") == 0.0, "con riesgo 0 y gobernador propio la probabilidad es 0, no negativa")
	e.indicadores["riesgo_ejecucion"] = 100.0
	_check(o.prob_retraso(e, "valparaiso") == tope, "nunca supera el tope")
	# 4) Efecto real al avanzar: con el mismo azar, la región con gobernador opositor se retrasa más que la del oficialismo.
	e.indicadores["riesgo_ejecucion"] = 2.0 * x
	var retrasos := {"metropolitana": 0, "valparaiso": 0}
	for region in retrasos.keys():
		e.obras_en_curso.clear()
		o.iniciar(e, "Obra de prueba", 100000, String(region), "", [])
		o.rng.seed = 12345
		for _i in range(400):
			o.avanzar(e, 7, func(_a, _b, _c) -> void: pass, func(_a) -> void: pass)
		retrasos[region] = int(e.obras_en_curso[0]["retrasos"])
	_check(int(retrasos["valparaiso"]) > int(retrasos["metropolitana"]), "400 semanas con el mismo azar: más retrasos con gobernador opositor (%d) que propio (%d)" % [retrasos["valparaiso"], retrasos["metropolitana"]])
	# 5) La pantalla lo dice con las mismas cifras.
	var t := PantallaIntermedias.texto_obras(e.intermedias, x)
	_check(t.contains("−%d" % int(x)) and t.contains("+%d" % int(x)) and t.contains("(1)"), "la pantalla explica el ajuste y cuenta las regiones: %s" % t)
	_check(PantallaIntermedias.texto_obras({"regiones": [{"id": "biobio", "gobernador": "segunda_vuelta"}]}, x) == "", "sin gobernadores definidos no se muestra nada")
	m.cerrar()
	print("GOBERNADORES OBRAS: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
