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
	_check(x > 0.0 and x * k < tope, "el ajuste regional es positivo y por sí solo no llega al tope de retraso (%.1f)" % x)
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
	e.indicadores["riesgo_ejecucion"] = tope / k - x / 2.0  # el riesgo nacional solo no llega al tope; con el ajuste opositor lo pasaría
	_check(o.prob_retraso(e, "metropolitana") < tope and o.prob_retraso(e, "valparaiso") == tope, "con el ajuste opositor nunca supera el tope")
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
	# 5) La pantalla lo dice con las mismas cifras y sin confundir a quién le toca cada signo (2 propios, 1 opositor, 1 pendiente).
	var res := {"regiones": [{"id": "metropolitana", "gobernador": "oficialismo"}, {"id": "maule", "gobernador": "oficialismo"}, {"id": "valparaiso", "gobernador": "oposicion"}, {"id": "biobio", "gobernador": "segunda_vuelta"}]}
	var t := PantallaIntermedias.texto_obras(res, x)
	_check(t == "Obras por región: Riesgo de ejecución −%d en 2 regiones con gobernador tuyo y +%d en 1 región con gobernador opositor." % [int(x), int(x)], "texto exacto de la pantalla: %s" % t)
	_check(PantallaIntermedias.texto_obras(res, 2.5).contains("−2,5") and PantallaIntermedias.texto_obras(res, 2.5).contains("+2,5"), "una cifra con decimales no se redondea")
	_check(PantallaIntermedias.texto_obras({"regiones": [{"id": "biobio", "gobernador": "segunda_vuelta"}]}, x) == "", "sin gobernadores definidos no se muestra nada")
	_check(o.ajuste_gobernador(e, "x") == 0.0, "región que no está en el resultado: 0")
	e.intermedias = {"regiones": [{"id": "maule"}]}
	_check(o.ajuste_gobernador(e, "maule") == 0.0, "una fila sin gobernador no rompe: 0")
	# 6) Con el motor real: las filas que escribe MotorIntermedias son las que lee MotorObras, y la noche electoral muestra la línea.
	e.intermedias.clear()
	e.turno_actual = m.intermedias.turno_de(String(datos["leyes"]["intermedias"]["elecciones"][0]["fecha"]))
	m.intermedias.avanzar()
	var real: Dictionary = m.intermedias.resultado()
	_check(not real.is_empty() and (real["regiones"] as Array).size() == m.regiones.catalogo.size(), "el motor resolvió la primera vuelta en todas las regiones")
	var definidos := 0
	for fila in real.get("regiones", []):
		var esperado := -x if fila["gobernador"] == "oficialismo" else (x if fila["gobernador"] == "oposicion" else 0.0)
		definidos += 1 if esperado != 0.0 else 0
		_check(o.ajuste_gobernador(e, String(fila["id"])) == esperado, "%s: el ajuste sale del gobernador que escribió el motor (%s)" % [fila["id"], fila["gobernador"]])
	var pantalla := PantallaIntermedias.crear(m, m.regiones.catalogo, real, func() -> void: pass)
	var linea: Label = pantalla.find_child("ObrasPorRegion", true, false)
	_check((linea != null) == (definidos > 0), "la noche electoral muestra la línea de obras solo si hay gobernadores definidos (%d)" % definidos)
	if linea != null:
		_check(linea.text == PantallaIntermedias.texto_obras(real, x), "la línea de la pantalla es la de texto_obras")
	pantalla.free()
	# 7) En un periodo nuevo los gobernadores anteriores ya no pesan.
	e.intermedias = {"regiones": [{"id": "valparaiso", "gobernador": "oposicion"}]}
	m.mandato.finalizar("fin_mandato")
	_check(bool(m.continuar_carrera().get("ok", false)), "la carrera continúa tras el mandato")
	_check(e.intermedias.is_empty() and o.ajuste_gobernador(e, "valparaiso") == 0.0, "al abrir otro periodo se olvida el resultado y el ajuste vuelve a 0")
	m.cerrar()
	print("GOBERNADORES OBRAS: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
