extends SceneTree
## Atajos de teclado de escritorio (AtajosEscritorio): Esc es Atrás, F11 y Alt+Enter son pantalla completa, y nada más dispara un atajo
## (ni soltar la tecla, ni la repetición, ni una letra, ni un evento que no es de teclado).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _tecla(codigo: Key, presionada := true, eco := false, alt := false) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.pressed = presionada
	e.echo = eco
	e.alt_pressed = alt
	return e


func _init() -> void:
	_check(AtajosEscritorio.accion(_tecla(KEY_ESCAPE)) == AtajosEscritorio.ATRAS, "Esc es Atrás")
	_check(AtajosEscritorio.accion(_tecla(KEY_F11)) == AtajosEscritorio.PANTALLA_COMPLETA, "F11 alterna la pantalla completa")
	_check(AtajosEscritorio.accion(_tecla(KEY_ENTER, true, false, true)) == AtajosEscritorio.PANTALLA_COMPLETA, "Alt+Enter alterna la pantalla completa")
	_check(AtajosEscritorio.accion(_tecla(KEY_ENTER)) == "", "Enter solo no es un atajo")
	_check(AtajosEscritorio.accion(_tecla(KEY_ESCAPE, false)) == "", "soltar Esc no hace nada")
	_check(AtajosEscritorio.accion(_tecla(KEY_ESCAPE, true, true)) == "", "la repetición de Esc no hace nada")
	_check(AtajosEscritorio.accion(_tecla(KEY_F11, true, true)) == "", "la repetición de F11 no hace nada")
	_check(AtajosEscritorio.accion(_tecla(KEY_A)) == "", "una letra no es un atajo")
	_check(AtajosEscritorio.accion(InputEventMouseButton.new()) == "", "un clic no es un atajo")
	_check(AtajosEscritorio.accion(null) == "", "un evento nulo no rompe")
	if _fallos == 0:
		print("ATAJOS DE ESCRITORIO OK")
	quit(1 if _fallos > 0 else 0)
