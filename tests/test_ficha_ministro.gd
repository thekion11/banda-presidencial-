extends SceneTree
## V1: la ficha del candidato a ministro muestra su frase y su biografía (ministros.json), además del rasgo y del efecto de nombrarlo.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO FICHA MINISTRO: ", msg)


func _textos(n: Node, salida: Array) -> void:
	if n is Label and (n as Label).is_visible_in_tree():
		salida.append((n as Label).text)
	for h in n.get_children():
		_textos(h, salida)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var datos := Datos.cargar_todo()
	for mi in datos["ministros"]:
		var t := TableroGabinete.texto_previa(mi, "Aprob. +1/sem")
		_check(String(mi.get("frase", "")) != "" and String(mi.get("bio", "")) != "", "%s tiene frase y biografía" % mi["id"])
		_check(t.contains(String(mi["frase"])) and t.contains(String(mi["bio"])) and t.contains(String(mi["rasgo"])), "%s: el pie trae rasgo, frase y biografía" % mi["id"])
		_check(t.contains("Aprob. +1/sem") and not t.contains(".."), "%s: el pie dice el efecto y no duplica puntos" % mi["id"])
	_check(TableroGabinete.texto_previa({"rasgo": "x"}, "").contains("el efecto semanal no cambia"), "sin efecto lo dice con palabras")
	# Por la interfaz: abrir un cargo, tocar un candidato y leer el pie de la ficha.
	var m := AyudaV2.gobierno(datos, 41, [])
	m.estado.etapa = "gobierno"  # el tablero se edita en la transición (primera semana de gobierno)
	m.estado.turno_actual = 1
	var panel := PanelGabinete.crear(m, "Confirmar", func() -> void: pass)
	root.add_child(panel)
	await process_frame
	var puesto: Button = null
	for n in panel.find_children("*", "Button", true, false):
		if n is TableroGabinete.Puesto:
			puesto = n
			break
	_check(puesto != null, "hay puestos en el tablero")
	if puesto != null:
		puesto.pressed.emit()
		await process_frame
		await process_frame
		var cand: TableroGabinete.Candidato = null
		for n in root.find_children("*", "Button", true, false):
			if n is TableroGabinete.Candidato and (n as Control).is_visible_in_tree() and not n.is_queued_for_deletion():
				cand = n
				break
		_check(cand != null, "la ficha del cargo lista candidatos")
		if cand != null:
			var id_cand: String = cand.id  # al tocarlo la lista se vuelve a armar y este nodo se libera
			cand.pressed.emit()
			await process_frame
			await process_frame
			var vistos: Array = []
			_textos(root, vistos)
			var mi: Dictionary = m.catalogo_ministros[id_cand]
			var todo := "\n".join(vistos)
			_check(todo.contains(String(mi["frase"])) and todo.contains(String(mi["bio"])), "al tocar un candidato se ven su frase y su biografía")
	panel.queue_free()
	m.cerrar()
	print("FICHA MINISTRO: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
