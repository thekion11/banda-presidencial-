extends SceneTree
## §CU: personalización del partido. Símbolo y lema (apariencia) y base social (suma a los indicadores iniciales, con una ganancia y un costo);
## valores inválidos caen en el defecto, el lema se limpia y se acorta, el guardado los conserva y la pantalla los ofrece al fundar.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO PERSONALIZACION: ", msg)


func _base(datos: Dictionary) -> Dictionary:
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][2])
	return GeneradorPartido.construir_partido("Prueba", "PRU", "metropolitana", resp, datos["ideologia"])


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["personalizacion_partido"]
	var bases: Dictionary = cfg["bases"]["opciones"]
	_check(bases.has(String(cfg["bases"]["defecto"])) and (cfg["simbolos"] as Array).size() >= 4 and (cfg["lemas"] as Array).size() >= 4, "hay base por defecto, símbolos y lemas")
	for l in cfg["lemas"]:
		_check(String(l).length() <= int(cfg["largo_lema"]), "el lema «%s» cabe en el largo máximo" % l)
	for k in bases:
		var mas := 0
		var menos := 0
		for ind in ["aprobacion", "capital", "cohesion", "fiscal"]:
			mas += 1 if float(bases[k].get(ind, 0.0)) > 0.0 else 0
			menos += 1 if float(bases[k].get(ind, 0.0)) < 0.0 else 0
		_check((mas == 0 and menos == 0) or (mas >= 1 and menos >= 1), "la base «%s» gana en algo y cede en otra cosa (o es neutra)" % k)
	# 1) Cada base mueve los indicadores iniciales lo que dicen los datos.
	var neutro := _base(datos)
	for k in bases:
		var p := _base(datos)
		GeneradorPartido.aplicar_personalizacion(p, "people", "Mi lema", String(k), cfg)
		_check(String(p["base_social"]) == String(k) and String(p["simbolo"]) == "people" and String(p["lema"]) == "Mi lema", "%s: guarda base, símbolo y lema" % k)
		for ind in ["aprobacion", "capital", "cohesion", "fiscal"]:
			_check(is_equal_approx(float(p["indicadores_iniciales"][ind]) - float(neutro["indicadores_iniciales"][ind]), float(bases[k].get(ind, 0.0))), "%s mueve %s lo que dicen los datos" % [k, ind])
		_check(ValidarGuardado.partido_valido(p), "%s: el partido personalizado es válido para el guardado" % k)
	# 2) Valores inválidos y lema sucio.
	var raro := _base(datos)
	GeneradorPartido.aplicar_personalizacion(raro, "no_existe", "  hola\n\tmundo  " + "x".repeat(80), "otra_base", cfg)
	_check(String(raro["simbolo"]) == String(cfg["simbolos"][0]["id"]) and String(raro["base_social"]) == String(cfg["bases"]["defecto"]), "símbolo y base desconocidos caen en el defecto")
	_check(String(raro["lema"]).begins_with("hola mundo") and String(raro["lema"]).length() <= int(cfg["largo_lema"]) and not String(raro["lema"]).contains("\n"), "el lema se limpia y se acorta («%s»)" % raro["lema"])
	var vacio := _base(datos)
	GeneradorPartido.aplicar_personalizacion(vacio, "star", "   ", "transversal", cfg)
	_check(String(vacio["lema"]) == String(cfg["lemas"][0]), "un lema vacío cae en el primero de la lista")
	var malo := _base(datos)
	malo["lema"] = 7
	_check(not ValidarGuardado.partido_valido(malo), "un lema que no es texto invalida el guardado")
	# 3) La partida arranca con el partido personalizado y el replay lo conserva.
	var pj := _base(datos)
	GeneradorPartido.aplicar_personalizacion(pj, "train", "Trabajo, casa y futuro", "trabajadores", cfg)
	var m := Partida.crear(datos, 5, pj)
	m.terminar_turno()
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	_check(String(g["partido"]["lema"]) == "Trabajo, casa y futuro" and String(g["partido"]["base_social"]) == "trabajadores", "el guardado conserva lema y base")
	var re := Partida.reproducir(datos, g)
	_check(re != null and re.estado.calcular_huella() == m.estado.calcular_huella(), "el replay da el mismo estado")
	if re != null:
		re.cerrar()
	m.cerrar()
	# 4) Pantalla: al fundar se ofrecen símbolo, lema y base; lo elegido llega al partido.
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.mostrar_partido()
	await process_frame
	var pp: Node = main._pantalla
	for q in pp._preguntas():
		pp._responder(q["opciones"][2])
	for _k in range(4):
		await process_frame
	var simbolos := pp.find_child("Simbolos", true, false)
	_check(simbolos != null and simbolos.get_child_count() == (cfg["simbolos"] as Array).size(), "el formulario ofrece los símbolos")
	if simbolos != null:
		for b in simbolos.get_children():
			_check((b as Button).custom_minimum_size.x >= 44.0 and (b as Button).custom_minimum_size.y >= 44.0, "cada símbolo mide al menos 44 px")
		(simbolos.get_child(2) as Button).pressed.emit()
	_check(pp._lema != null and pp._base_social != null and pp._lema.max_length == int(cfg["largo_lema"]), "y el lema y la base social")
	pp._lema.text = "Lema de prueba"
	pp._base_social.select(1)
	var fundados: Array = []
	pp.fundado.connect(func(p: Dictionary) -> void: fundados.append(p))
	pp._fundar()
	_check(fundados.size() == 1 and String(fundados[0].get("lema", "")) == "Lema de prueba" and String(fundados[0].get("simbolo", "")) == String(cfg["simbolos"][2]["id"]) and String(fundados[0].get("base_social", "")) == String(pp._base_social.get_item_metadata(1)), "lo elegido llega al partido fundado")
	print("PERSONALIZACION PARTIDO: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
