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
					if mov == 1:
						await create_timer(3.2).timeout  # el recuento termina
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
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	main.queue_free()
	if _fallos == 0:
		print("INTERMEDIAS UI OK (%d comprobaciones)" % _vistas)
	quit(1 if _fallos > 0 else 0)
