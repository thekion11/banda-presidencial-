extends SceneTree
## Mejora #34 (03-dic): un aviso con destino se toca para abrir el panel relacionado; uno sin destino no captura toques.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO TOAST: ", msg)


func _init() -> void:
	var t := Toast.new()
	root.add_child(t)
	t.mostrar("Aviso simple")
	_check(t.mouse_filter == Control.MOUSE_FILTER_IGNORE, "sin destino el aviso no captura toques")
	var abierto := [0]
	t.mostrar("Toca para ver", func() -> void: abierto[0] += 1)
	_check(t.mouse_filter == Control.MOUSE_FILTER_STOP and t.custom_minimum_size.y >= 44.0, "con destino el aviso es tocable y mide 44 px")
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = false
	t._gui_input(ev)
	_check(abierto[0] == 1 and not t.visible, "tocarlo abre el destino y lo oculta")
	t._gui_input(ev)
	_check(abierto[0] == 1, "un segundo toque no repite")
	if _fallos == 0:
		print("TOAST DESTINO OK")
	quit(0 if _fallos == 0 else 1)
