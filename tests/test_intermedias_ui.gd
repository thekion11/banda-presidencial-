extends SceneTree
## Noche electoral de mitad de mandato (PR-19) contra el resultado simulado con la forma de la API del motor
## (IntermediasUI.simular): la pantalla dice lo mismo que el resultado (gobernaciones, alcaldías, cada región), cabe en
## 390×844 y en 360×640 con letra ×1,5, funciona con y sin animaciones, y la segunda vuelta solo lista las regiones que
## la tuvieron. Sin motor de intermedias, el juego no muestra nada (proxima, resultado y aviso vacíos).

var _fallos := 0
var _vistas := 0


func _check(c: bool, msg: String) -> void:
	_vistas += 1
	if not c:
		_fallos += 1
		print("FALLO: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _textos(n: Node) -> Array:
	return n.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_intermedias.json"
	Tutorial.marcar_visto()
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var motor := Partida.crear(d, 11, GeneradorPartido.construir_partido("P", "P", "metropolitana", resp, d["ideologia"]))
	motor.estado.etapa = "gobierno"
	if not IntermediasUI.hay_motor(motor):
		_check(IntermediasUI.proxima(motor).is_empty() and IntermediasUI.resultado(motor).is_empty() and IntermediasUI.aviso(motor) == "", "sin motor de intermedias no hay aviso ni resultado")
	for alto: int in [844, 693]:
		for esc: float in [1.0, 1.5]:
			for mov: int in [0, 1]:
				root.content_scale_size = Vector2i(390, alto)
				Ajustes.escala_prueba = esc
				Movimiento.forzado = mov
				for vuelta in [1, 2]:
					var res := IntermediasUI.simular(motor, vuelta)
					var p: Control = PantallaIntermedias.crear(motor, d["regiones"], res, func() -> void: pass, main.geo)
					root.add_child(p)
					await _cuadros(3)
					if mov == 1 and alto == 844 and esc == 1.0:  # durante el recuento ninguna cifra escrita contradice a los contadores
						var tt := _textos(p)
						_check(tt.has("Contando los votos, región por región…") and not tt.any(func(x: String) -> bool: return x.begins_with("Tu coalición gana")), "%d: durante el recuento el porqué espera" % vuelta)
					if vuelta == 2:
						var mapas: Array = p.find_children("*", "MapaChile", true, false)
						_check(not mapas.is_empty() and (mapas[0] as MapaChile).atenuadas.size() == 16 - PantallaIntermedias.filas(res).size(), "segunda vuelta: el mapa atenúa las regiones que ya eligieron gobernador")
					if mov == 1:
						await create_timer(3.2).timeout  # el recuento termina
						_check(_textos(p).any(func(x: String) -> bool: return x.begins_with("Tu coalición gana")), "al terminar el recuento aparece el porqué")
					var donde := "%d×%d ×%s mov %d vuelta %d" % [390, alto, str(esc), mov, vuelta]
					var t := _textos(p)
					var en_seg := int(res["gobernadores_en_segunda"]) if vuelta == 1 else 0
					_check(t.has(PantallaIntermedias.texto_gobernaciones(int(res["gobernadores_oficialismo"]), int(res["gobernadores_total"]), en_seg)), "%s: el contador de gobernaciones dice lo del resultado" % donde)
					if vuelta == 1:
						_check(t.has(PantallaIntermedias.texto_alcaldias(int(res["alcaldias_oficialismo"]), int(res["alcaldias_total"]))), "%s: el contador de alcaldías dice lo del resultado" % donde)
					_check(t.has(String(PantallaIntermedias.veredicto(res)[0])), "%s: el veredicto está" % donde)
					var filas := PantallaIntermedias.filas(res)
					var n_filas := t.filter(func(s: String) -> bool: return s.begins_with("Gobernador ") or s.begins_with("Segunda vuelta")).size()
					_check(n_filas == filas.size(), "%s: una fila por región que vota (%d de %d)" % [donde, n_filas, filas.size()])
					if vuelta == 2:
						_check(filas.size() == int(IntermediasUI.simular(motor, 1)["gobernadores_en_segunda"]), "%s: la segunda vuelta lista solo las regiones que la tuvieron" % donde)
					for l: Label in p.find_children("*", "Label", true, false):
						if l.is_visible_in_tree() and not l.top_level:
							var r := l.get_global_rect()
							_check(r.position.x >= -0.5 and r.end.x <= 390.5, "%s: «%s» se sale por el costado (%s)" % [donde, l.text.left(30), r])
					var b: Array = p.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.text == "Seguir gobernando")
					_check(b.size() == 1 and b[0].get_global_rect().end.y <= float(alto) + 0.5 and b[0].size.y >= Tema.TACTIL - 0.5, "%s: el botón del pie se ve entero y es tocable" % donde)
					p.free()
					await _cuadros(1)
	Ajustes.escala_prueba = 0.0
	Movimiento.forzado = 0
	root.content_scale_size = Vector2i(390, 844)
	var vueltas := {}
	vueltas[await _con_motor_real(main, d, resp, 21, false)] = true  # partida tal cual la juega el bot
	vueltas[await _con_motor_real(main, d, resp, 22, true)] = true  # aprobación regional pareja y baja al votar: nadie llega al 40 %
	_check(vueltas.has(1) or vueltas.has(2), "motor real: alguna partida llegó a la elección de mitad de mandato")
	if not vueltas.has(2):  # con parte_oposicion 0,7 y umbral 40 nadie queda bajo el 40 %: avisado a Leyes+ahorro el 30-nov-2026
		print("AVISO: el motor real no produjo segunda votación de gobernadores (la segunda vuelta se probó con el resultado simulado)")
	for evt: Dictionary in d["eventos"]["eventos"] if d["eventos"] is Dictionary else d["eventos"]:  # qué implica cada opción
		if String(evt["id"]) == "evt_presup_decision_a1":
			var imp := OverlaysDia.impacto_opciones(evt["opciones"])
			var tx := _textos(imp)
			_check(tx.has("Fiscal ↓ · Aprob. ↓↓") == false and tx.has("Aprob. ↑↑ · Fiscal ↓↓") and tx.has("Fiscal ↑↑ · Aprob. ↓"), "presupuesto: cada opción dice hacia dónde mueve cada indicador (%s)" % str(tx))
			imp.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	main.queue_free()
	if _fallos == 0:
		print("INTERMEDIAS UI OK (%d comprobaciones)" % _vistas)
	quit(1 if _fallos > 0 else 0)


func _con_motor_real(main: Node, d: Dictionary, resp: Array[Dictionary], semilla: int, forzar_segunda: bool) -> int:
	## Con el motor de Leyes+ahorro (motor.intermedias): una partida jugada por el bot llega a la semana de la elección;
	## la noche electoral se abre al cerrarla (y la segunda votación 4 semanas después) y dice lo mismo que el motor.
	var motor := Partida.crear(d, semilla, GeneradorPartido.construir_partido("P", "P", "metropolitana", resp, d["ideologia"]))
	if not IntermediasUI.hay_motor(motor):
		print("AVISO: sin motor.intermedias; solo se probó el resultado simulado")
		return 0
	motor.estado.etapa = "gobierno"
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var vistas := 0
	var aviso_visto := false
	for i in range(160):
		if motor.estado.etapa != "gobierno":
			break
		var p := IntermediasUI.proxima(motor)
		if not p.is_empty() and int(p["semanas_restantes"]) <= 8:
			aviso_visto = aviso_visto or IntermediasUI.aviso(motor) != ""
		Bots.jugar_turno(motor, "experto", rng)
		if forzar_segunda and not p.is_empty() and int(p["semanas_restantes"]) == 0 and int(motor.intermedias.resultado().get("vuelta", 0)) == 0:
			for id in motor.estado.aprobacion_regional:
				motor.estado.aprobacion_regional[id] = 32.0  # solo la prueba: voto repartido, ninguna región llega al 40 %
		var t0 := motor.estado.turno_actual
		if not forzar_segunda and not p.is_empty() and int(p["semanas_restantes"]) == 0 and int(motor.intermedias.resultado().get("vuelta", 0)) == 0:
			await _desde_el_dia(main, motor)  # la semana de la elección se cierra desde la pantalla del día, como en una partida
		else:
			motor.terminar_turno()
		var r := IntermediasUI.recien_resuelta(motor, t0)
		_check(IntermediasUI.recien_resuelta(motor, t0 - 1).is_empty() or r.is_empty(), "la noche electoral se abre una sola vez por vuelta")
		if r.is_empty():
			continue
		vistas += 1
		var vuelta := int(r["vuelta"])
		_check(t0 == (motor.intermedias.turno_de("2028-10-29") if vuelta == 1 else motor.intermedias.turno_de("2028-11-26")), "motor real: la vuelta %d se resuelve en su semana (%d)" % [vuelta, t0])
		for mov: int in [0, 1]:
			Movimiento.forzado = mov
			var pant: Control = PantallaIntermedias.crear(motor, d["regiones"], r, func() -> void: pass, main.geo)
			root.add_child(pant)
			await _cuadros(3)
			if mov == 1:
				await create_timer(3.2).timeout
			var t := _textos(pant)
			var en_seg := int(r["gobernadores_en_segunda"]) if vuelta == 1 else 0
			_check(t.has(PantallaIntermedias.texto_gobernaciones(int(r["gobernadores_oficialismo"]), int(r.get("gobernadores_total", (r["regiones"] as Array).size())), en_seg)), "motor real vuelta %d: el contador de gobernaciones dice lo del motor" % vuelta)
			if vuelta == 1:
				_check(t.has(PantallaIntermedias.texto_alcaldias(int(r["alcaldias_oficialismo"]), int(r["alcaldias_total"]))) and int(r["alcaldias_total"]) == 345, "motor real: alcaldías del motor y 345 en total")
			var filas := PantallaIntermedias.filas(r)
			var n_filas := t.filter(func(x: String) -> bool: return x.begins_with("Gobernador ") or x.begins_with("Segunda vuelta")).size()
			_check(n_filas == filas.size(), "motor real vuelta %d: una fila por región que vota (%d de %d)" % [vuelta, n_filas, filas.size()])
			pant.free()
			await _cuadros(1)
	Movimiento.forzado = 0
	var final := int(motor.intermedias.resultado().get("vuelta", 0))
	print("motor real, semilla %d: %d noches electorales (última vuelta: %d)" % [semilla, vistas, final])
	if vistas > 0:
		_check(aviso_visto, "motor real: la píldora avisó la elección en las 8 semanas previas")
	return final


func _desde_el_dia(main: Node, motor: MotorTurno) -> void:
	## Cerrar la semana de la elección en la pantalla del día deja la noche electoral primera en la cola de eventos y,
	## al seguir, se abre sobre el día; la píldora decía «Elecciones regionales esta semana».
	Movimiento.forzado = 0
	main.motor = motor
	main.mostrar_dia()
	await _cuadros(3)
	var dia: Node = main._pantalla
	_check(String(dia._r["luna"].text) == "Elecciones regionales esta semana" and (dia._r["luna"] as Control).visible, "día: la píldora avisa la elección esta semana («%s»)" % dia._r["luna"].text)
	dia._terminar_turno()
	await _cuadros(2)
	var abierta := func() -> bool: return dia._capa.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text.begins_with("ELECCIONES REGIONALES Y MUNICIPALES"))
	_check(abierta.call() and not dia._capa.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == "FIN DE LA SEMANA"), "día: primero la noche electoral y después el resumen de la semana")
	if not abierta.call():  # con animaciones el telón la abre al terminar; aquí se sigue a mano
		_check(not dia._cola_eventos.is_empty() and (dia._cola_eventos[0] as Dictionary).has("intermedias"), "día: al cerrar la semana la noche electoral queda primera en la cola")
		dia._siguiente_evento()
		await _cuadros(3)
	var hay: bool = abierta.call()
	_check(hay, "día: la noche electoral se abre sobre el día")
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	await _cuadros(1)
