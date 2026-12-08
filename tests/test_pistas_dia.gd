extends SceneTree
## Mejoras #85 y #86 (03-dic): pistas al cerrar la semana, una vez por racha.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO PISTAS: ", msg)


func _semana(est: EstadoSimulacion, cartas: int, aprob: float) -> void:
	for _i in range(cartas):
		est.registrar_accion("carta", {"id": "x"})
	est.registrar_accion("cierre_turno", {"aprobacion": aprob, "resumen": 0})


func _init() -> void:
	var est := EstadoSimulacion.new()
	est.etapa = "gobierno"
	_semana(est, 2, 50.0)
	_semana(est, 0, 50.0)
	_check(PistasDia.pista(est) == "", "una semana sin cartas no da pista")
	_semana(est, 0, 50.0)
	_check(PistasDia.pista(est).contains("sin jugar cartas"), "dos semanas sin cartas dan la pista")
	_semana(est, 0, 50.0)
	_check(PistasDia.pista(est) == "", "la pista no se repite en la tercera semana")
	var e2 := EstadoSimulacion.new()
	e2.etapa = "gobierno"
	for ap in [50.0, 48.0, 46.0]:
		_semana(e2, 1, ap)
	_check(PistasDia.pista(e2) == "", "dos caídas no dan pista")
	_semana(e2, 1, 44.0)
	_check(PistasDia.pista(e2).contains("cartas regionales"), "tres caídas seguidas dan la pista")
	_semana(e2, 1, 45.0)
	_check(PistasDia.pista(e2) == "", "si sube, no hay pista")
	if _fallos == 0:
		print("PISTAS DIA OK")
	quit(0 if _fallos == 0 else 1)
