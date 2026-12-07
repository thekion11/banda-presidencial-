extends SceneTree
## Lista de bots #15: al cerrar la obra (Hito) o volver del mapa urbano, la pantalla del día refresca cabecera y mano.

var _fallos: int = 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		print("FALLO CIERRE: ", msg)


func _init() -> void:
	Movimiento.forzado = 0
	_correr.call_deferred()


func _boton_por_nombre(capa: Node, nombre: String) -> Button:
	for b in capa.find_children(nombre, "Button", true, false):
		return b as Button
	return null


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_prueba.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var resp: Array[Dictionary] = []
	for p in main.datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	main.motor = Partida.crear(main.datos, 11, GeneradorPartido.construir_partido("U", "UUU", "metropolitana", resp, main.datos["ideologia"]))
	main.mostrar_dia()
	for _k in range(3):
		await process_frame
	var dia: Node = main._pantalla
	_check(dia is PantallaDia, "se esperaba la pantalla del día")
	if dia is PantallaDia:
		var est: EstadoSimulacion = dia.motor.estado
		var tope := int(dia.motor.movimientos.ahorro_movimientos()["tope_efectivo"])
		var obra := {"nombre": "Obra de prueba", "carta_id": "", "propuesta": "", "region": "metropolitana", "variante": "",
				"dias_avanzados": 10, "dias_totales": 40, "efectos_final": [], "retrasos": 0}
		# Caso límite: abrir y cerrar la obra sin cambios no altera cabecera ni movimientos.
		var pa_ini := String(dia._r["pa"].text)
		var pa_motor := est.pa_actual
		dia._abrir_hito(obra)
		await process_frame
		var cerrar := _boton_por_nombre(dia._capa, "CerrarHito")
		_check(cerrar != null, "la obra ofrece el botón de cerrar")
		if cerrar != null:
			cerrar.pressed.emit()
			await process_frame
			_check(String(dia._r["pa"].text) == pa_ini, "cerrar sin cambios no altera la pastilla")
			_check(est.pa_actual == pa_motor, "cerrar sin cambios no toca el motor")
			_check(_boton_por_nombre(dia._capa, "CerrarHito") == null, "la obra se cerró")
		# Con cambio: el motor cambia con la obra abierta; al cerrar, la cabecera lo refleja.
		dia._abrir_hito(obra)
		await process_frame
		est.pa_actual += 1
		var esperado := ManoUI.texto_pastilla(est, tope)
		_check(String(dia._r["pa"].text) != esperado, "precondición: la pastilla aún no refleja el cambio")
		cerrar = _boton_por_nombre(dia._capa, "CerrarHito")
		_check(cerrar != null, "la obra reabierta ofrece cerrar")
		if cerrar != null:
			cerrar.pressed.emit()
			await process_frame
			_check(String(dia._r["pa"].text) == esperado, "al cerrar la obra la cabecera se refresca (%s vs %s)" % [dia._r["pa"].text, esperado])
			_check(String(dia._lbl_mov.text) == ManoUI.texto_movimientos(est), "al cerrar la obra el texto de movimientos se refresca")
		# Mano: se quita una carta con el mapa urbano abierto; al volver la mano se repinta.
		dia._abrir_urbano()
		await process_frame
		var n_antes := est.mano.size()
		if n_antes > 0:
			est.mano.remove_at(n_antes - 1)
			est.pa_actual += 1
			esperado = ManoUI.texto_pastilla(est, tope)
			var atras: Array = dia._capa.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Salir")
			_check(atras.size() == 1, "el mapa urbano ofrece volver (2D)")
			if atras.size() == 1:
				atras[0].pressed.emit()
				await process_frame
				_check(String(dia._r["pa"].text) == esperado, "al volver del mapa urbano la cabecera se refresca")
				_check(dia._sel <= maxi(0, est.mano.size() - 1), "la selección de la mano queda dentro de la mano nueva")
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	if _fallos == 0:
		print("CIERRE REFRESCA DIA OK")
	quit(0 if _fallos == 0 else 1)
