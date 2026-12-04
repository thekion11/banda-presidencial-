extends SceneTree
## Pendiente #4: con «Reducir movimiento» el decorado del mapa no se anima ni redibuja en _process.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	Movimiento.forzado = 1
	Ajustes.reducir = true
	var d := MapaDecor.new()
	root.add_child(d)
	await process_frame
	_check(not d.is_processing(), "con Reducir movimiento no corre _process")
	d._process(1.0)
	_check(is_equal_approx(d._t, 0.0), "con Reducir movimiento la fase no avanza")
	_check(d._acum == 0.0, "con Reducir movimiento no se acumula tiempo de redibujado")
	Ajustes.reducir = false
	var e := MapaDecor.new()
	root.add_child(e)
	await process_frame
	_check(e.is_processing(), "sin Reducir movimiento sigue animado")
	e._process(0.1)
	_check(e._t > 0.0, "sin Reducir movimiento la fase avanza")
	Ajustes.reducir = true
	e._process(0.1)
	_check(not e.is_processing(), "al activar el ajuste en caliente se detiene")
	Ajustes.reducir = false
	Movimiento.forzado = -1
	d.queue_free()
	e.queue_free()
	print("test_mapa_decor_movimiento: ", "OK" if _fallos == 0 else "FALLO")
	quit(1 if _fallos > 0 else 0)
