extends SceneTree
## Tres errores de interfaz hallados en la revisión del 1-dic-2026: (1) borrar la partida y volver al menú no debe dejar que cerrar o pausar la app reescriba el guardado;
## (2) rearmar el día por un cambio de formato no repite los eventos de la semana ya vistos; (3) el bloqueo de ventana única se libera al salir y solo si es el propio.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO ERRORES UI: ", msg)


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_errores_ui.json"
	Tutorial.marcar_visto()
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	# (2) el día rearmado no repite eventos
	main.motor = Partida.crear(d, 20260415, partido)
	main.mostrar_dia()
	await _cuadros(3)
	_check(not (main._pantalla as PantallaDia).reabrir, "un día armado normalmente sí pasa los eventos de la semana")
	main.mostrar_dia(false)
	await _cuadros(3)
	var dia2 := main._pantalla as PantallaDia
	_check(dia2.reabrir and dia2._cola_eventos.is_empty(), "un día rearmado por cambio de formato no vuelve a poner en cola los eventos")
	# (1) borrar la partida y volver al menú: cerrar la app no la resucita
	main.guardar()
	_check(FileAccess.file_exists(main.RUTA_GUARDADO), "hay guardado antes de borrarlo")
	AjustesEscritorio.prefijo = "user://"
	AjustesEscritorio.borrar_partida()
	main.mostrar_menu()
	await _cuadros(3)
	_check(main.motor == null, "al volver al menú no queda partida activa en memoria")
	main._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	_check(not FileAccess.file_exists(main.RUTA_GUARDADO), "cerrar la ventana desde el menú no reescribe la partida borrada")
	# (3) bloqueo de ventana única
	var lock := "user://prueba_errores_instancia.lock"
	AjustesEscritorio.prefijo = "user://prueba_errores_"
	var f := FileAccess.open(lock, FileAccess.WRITE)
	f.store_string("999999")
	f.close()
	AjustesEscritorio.liberar_instancia()
	_check(FileAccess.file_exists(lock), "el bloqueo de otro proceso no se borra")
	f = FileAccess.open(lock, FileAccess.WRITE)
	f.store_string(str(OS.get_process_id()))
	f.close()
	AjustesEscritorio.liberar_instancia()
	_check(not FileAccess.file_exists(lock), "el bloqueo propio se borra al salir")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(lock))
	AjustesEscritorio.prefijo = "user://"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	print("ERRORES UI: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
