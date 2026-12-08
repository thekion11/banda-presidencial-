extends SceneTree
## Decisión 11 del 7-dic-2026 (accesibilidad, «todas»): tres tamaños de letra, letra para dislexia, ahorro de batería y
## ranuras de guardado. Comprueba los ajustes, su guardado, la pantalla de Opciones y que el guardado de siempre sea la ranura 1.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	_correr.call_deferred()


func _borrar(r: String) -> void:
	if FileAccess.file_exists(r):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(r))


func _escribir(r: String, t: String) -> void:
	var f := FileAccess.open(r, FileAccess.WRITE)
	f.store_string(t)
	f.close()


func _correr() -> void:
	# (a) cuatro tamaños de letra (el último, ×1,5)
	for i in 4:
		Ajustes.tamano_letra = i
		_check(is_equal_approx(Ajustes.escala_texto(), [1.0, 1.15, 1.3, 1.5][i]), "tamaño %d: escala %s" % [i, Ajustes.escala_texto()])
	var l := Tema.etiqueta("Hola", 10)
	_check(l.get_theme_font_size("font_size") >= 10, "muy grande nunca baja del mínimo de 10 pt")
	l.free()
	Ajustes.texto_grande = false
	_check(Ajustes.tamano_letra == 0, "«texto grande» apagado = tamaño normal")
	Ajustes.texto_grande = true
	_check(Ajustes.tamano_letra == 1, "«texto grande» de antes = tamaño Grande")
	_escribir(Ajustes.RUTA, JSON.stringify({"texto_grande": true}))  # ajustes viejos
	Ajustes.tamano_letra = 0
	Ajustes.cargar()
	_check(Ajustes.tamano_letra == 1, "un ajustes.json viejo con texto_grande abre en tamaño Grande")
	# guardado y carga de los ajustes nuevos
	Ajustes.tamano_letra = 2
	Ajustes.dislexia = true
	Ajustes.ahorro = true
	Ajustes.ranura = 3
	Ajustes.guardar()
	Ajustes.tamano_letra = 0
	Ajustes.dislexia = false
	Ajustes.ahorro = false
	Ajustes.ranura = 1
	Ajustes.cargar()
	_check(Ajustes.tamano_letra == 2 and Ajustes.dislexia and Ajustes.ahorro and Ajustes.ranura == 3, "los ajustes nuevos se guardan y se cargan")
	_escribir(Ajustes.RUTA, JSON.stringify({"tamano_letra": 9, "ranura": 7}))
	Ajustes.cargar()
	_check(Ajustes.tamano_letra == Ajustes.ESCALAS.size() - 1 and Ajustes.ranura == 3, "valores fuera de rango se acotan")
	# (b) letra para dislexia: cambia en el acto en las fuentes ya entregadas
	Ajustes.poner("dislexia", false)
	var f := Tema.fuente_texto(600) as FontVariation
	_check(f.base_font.resource_path.ends_with("Inter.ttf"), "sin dislexia el texto es Inter")
	Ajustes.poner("dislexia", true)
	_check(f.base_font.resource_path == Tema.FUENTE_DISLEXIA and f.variation_embolden > 0.0, "con dislexia la misma fuente pasa a Atkinson Hyperlegible (semibold engrosado)")
	_check(root.theme != null and root.theme.default_font == Tema.fuente_texto(), "el tema raíz usa la letra para dislexia")
	var ff := load(Tema.FUENTE_DISLEXIA) as FontFile
	for c in "áéíóúñÑ¿¡«»—·":
		_check(ff.has_char(c.unicode_at(0)), "Atkinson tiene el glifo «%s»" % c)
	_check(FileAccess.file_exists("res://game/fuentes/OFL-AtkinsonHyperlegible.txt"), "la licencia OFL va junto a la fuente")
	Ajustes.poner("dislexia", false)
	_check(root.theme == null and f.base_font.resource_path.ends_with("Inter.ttf"), "al apagarla vuelve Inter")
	# (c) ahorro de batería
	Movimiento.forzado = 1
	Ajustes.poner("ahorro", false)
	_check(Movimiento.activo(), "sin ahorro las animaciones forzadas corren")
	Ajustes.poner("ahorro", true)
	_check(not Movimiento.activo() and not Movimiento.intenso(), "con ahorro no hay animaciones decorativas")
	var n := Node.new()
	_check(not Movimiento.toca_redibujar(n, 1.0 / 30.0, 30.0), "con ahorro las capas vivas no se repintan a 30 Hz")
	_check(Movimiento.toca_redibujar(n, 0.08, 30.0), "con ahorro se repintan a 10 Hz")
	n.free()
	Ajustes.poner("ahorro", false)
	Movimiento.forzado = -1
	# (d) ranuras: la 1 es el guardado de siempre
	_check(Ranuras.guardado(1) == "user://guardado.json" and Ranuras.respaldo(1) == "user://guardado.bak" and Ranuras.cache(1) == "user://guardado.cache", "la ranura 1 usa los archivos de siempre (migración sin pérdida)")
	_check(Ranuras.guardado(2) == "user://guardado_2.json" and Ranuras.cache(3) == "user://guardado_3.cache", "ranuras 2 y 3 aparte")
	for r in range(1, 4):
		for e in ["json", "bak", "cache"]:
			_borrar(Ranuras.archivo(r, e))
	_check(Ranuras.resumen(2) == "Vacía", "ranura vacía")
	_escribir(Ranuras.guardado(2), JSON.stringify({"partido": {"sigla": "MCA"}, "entradas": [{"tipo": "cerrar"}, {"tipo": "jugar"}, {"tipo": "cerrar"}]}))
	_check(Ranuras.resumen(2) == "MCA · 2 semanas", "resumen de la ranura 2 (%s)" % Ranuras.resumen(2))
	_borrar(Ranuras.guardado(2))
	# Main guarda en la ranura activa y no toca el guardado de la ranura 1
	Ajustes.ranura = 1
	Ajustes.tamano_letra = 0
	Ajustes.guardar()
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	for i in 2:
		await process_frame
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	main.motor = Partida.crear(d, 20260415, GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"]))
	main.guardar()
	var sha1 := FileAccess.get_sha256(Ranuras.guardado(1))
	_check(sha1 != "", "la ranura 1 tiene la partida")
	Ajustes.ranura = 2
	main.mostrar_menu()
	await process_frame
	_check(main.RUTA_GUARDADO == Ranuras.guardado(2) and not main._pantalla.hay_guardado, "en el menú con la ranura 2 no se ofrece continuar la partida de la ranura 1")
	main.motor = Partida.crear(d, 7, GeneradorPartido.construir_partido("Otro Partido", "OP", "metropolitana", resp, d["ideologia"]))
	main.guardar()
	_check(FileAccess.file_exists(Ranuras.guardado(2)) and FileAccess.get_sha256(Ranuras.guardado(1)) == sha1, "la ranura 2 guarda aparte y la 1 queda intacta")
	Ajustes.ranura = 1
	main.mostrar_menu()
	await process_frame
	_check(main._pantalla.hay_guardado, "de vuelta en la ranura 1 se ofrece continuar")
	# Pantalla de Opciones: las filas nuevas existen y tienen zona táctil
	var aj := PantallaAjustes.new()
	root.add_child(aj)
	for i in 3:
		await process_frame
	var textos: Array = aj.find_children("*", "Button", true, false).map(func(b: Button) -> String: return b.text)
	for t in ["Normal", "Grande", "Muy grande", "Letra para dislexia", "Ahorro de batería", "1", "2", "3"]:
		_check(textos.has(t), "Opciones ofrece «%s»" % t)
	for b in aj.find_children("*", "Button", true, false):
		if (b as Button).is_visible_in_tree():
			_check((b as Button).get_global_rect().size.y >= 44.0, "«%s» mide al menos 44 px" % (b as Button).text)
	aj.queue_free()
	main.queue_free()
	await process_frame
	for r in range(1, 4):
		for e in ["json", "bak", "cache"]:
			_borrar(Ranuras.archivo(r, e))
	_borrar(Ajustes.RUTA)
	if _fallos == 0:
		print("ACCESIBILIDAD OPCIONES OK")
	quit(1 if _fallos > 0 else 0)
