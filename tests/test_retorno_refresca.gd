extends SceneTree
## Pendiente rápida #9: al volver del mapa urbano (Transporte) la pantalla del día refresca cabecera y mano.

var _fallos: int = 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		print("FALLO RETORNO: ", msg)


func _init() -> void:
	Movimiento.forzado = 0
	_correr.call_deferred()


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_prueba.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	# 1) El código fuente no debe dejar callbacks de retorno vacíos en _abrir_hito ni _abrir_urbano.
	var f := FileAccess.open("res://game/pantallas/pantalla_dia.gd", FileAccess.READ)
	var fuente := f.get_as_text() if f != null else ""
	_check(fuente != "", "no se pudo leer pantalla_dia.gd")
	for linea in fuente.split("\n"):
		if (linea.contains("PantallaHito.crear") or linea.contains("PantallaUrbano.crear")) and linea.contains("func() -> void: pass"):
			_check(false, "callback de retorno vacío: " + linea.strip_edges())
	# 2) Comportamiento: gastar movimientos con el mapa urbano abierto y volver actualiza la pastilla.
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var resp: Array[Dictionary] = []
	for p in main.datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	main.motor = Partida.crear(main.datos, 7, GeneradorPartido.construir_partido("U", "UUU", "metropolitana", resp, main.datos["ideologia"]))
	main.mostrar_dia()
	for _k in range(3):
		await process_frame
	var dia: Node = main._pantalla
	_check(dia is PantallaDia, "se esperaba la pantalla del día")
	if dia is PantallaDia:
		dia._abrir_urbano()
		await process_frame
		var est: EstadoSimulacion = dia.motor.estado
		est.pa_actual += 1  # cambio hecho mientras el mapa urbano está abierto
		var esperado := ManoUI.texto_pastilla(est, int(dia.motor.movimientos.ahorro_movimientos()["tope_efectivo"]))
		_check(String(dia._r["pa"].text) != esperado, "precondición: la pastilla aún no refleja el cambio")
		var bs: Array = dia._capa.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Salir")
		_check(bs.size() == 1, "el mapa urbano ofrece el botón de volver (2D)")
		if bs.size() == 1:
			bs[0].pressed.emit()
			await process_frame
			_check(String(dia._r["pa"].text) == esperado, "al volver, la cabecera se refresca (%s vs %s)" % [dia._r["pa"].text, esperado])
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	if _fallos == 0:
		print("RETORNO REFRESCA OK")
	quit(0 if _fallos == 0 else 1)
