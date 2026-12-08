extends SceneTree
## Regresión: temporizadores del árbol (SceneTree.create_timer) cuyo lambda capturaba un nodo que se libera antes de que venzan. Godot imprime
## «Lambda capture at index 0 was freed» al llamarlos aunque el lambda revise is_instance_valid; apareció en tests/e2e_ui.gd -- 7 208.
## Casos: la tarjeta de una ley que cae en el TC (sacudida a los 0,3 s) cerrada al instante, y el botón «Borrar la partida guardada» de Ajustes
## (vuelve a su texto a los 5 s) con los ajustes cerrados antes. Ninguno debe dar errores del motor.
## Uso: godot --headless --path . -s tests/test_temporizadores_liberados.gd

class Registro extends Logger:
	var errores: Array[String] = []

	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _bt: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_WARNING:
			errores.append("%s %s" % [code, rationale])

	func _log_message(_message: String, _error: bool) -> void:
		pass


var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	_correr.call_deferred()


func _esperar(s: float) -> void:
	await create_timer(s).timeout
	await process_frame


func _correr() -> void:
	var reg := Registro.new()
	OS.add_logger(reg)
	# 1) Ley aprobada en ambas cámaras que cae en el TC: la tarjeta programa una sacudida a los 0,3 s
	var col := VBoxContainer.new()
	root.add_child(col)
	var voto := {"camara": 100, "min_camara": 50, "senado": 40, "min_senado": 20}
	var nombres := {"camara": "Cámara", "senado": "Senado"}
	OverlaysDia._consecuencias(col, {"titulo": "Ley de prueba"}, voto, {"cae": true, "recurso": true, "control": false}, nombres, ["camara", "senado"])
	await process_frame
	col.free()  # se cierra antes de los 0,3 s
	await _esperar(0.5)
	_check(reg.errores.is_empty(), "tarjeta del TC cerrada antes de la sacudida: %s" % str(reg.errores))
	reg.errores.clear()
	# 2) Ajustes de escritorio: primer toque en «Borrar», se cierran los ajustes y vencen los 5 s
	var filas := VBoxContainer.new()
	root.add_child(filas)
	FilasEscritorio.agregar(filas)
	var borrar: Button = null
	for b in filas.find_children("*", "Button", true, false):
		if (b as Button).text == "Borrar la partida guardada":
			borrar = b
	_check(borrar != null, "no se encontró el botón de borrar")
	if borrar != null:
		borrar.pressed.emit()
		_check(borrar.text != "Borrar la partida guardada", "el primer toque debía pedir confirmación")
	await process_frame
	filas.free()
	await _esperar(5.3)
	_check(reg.errores.is_empty(), "ajustes cerrados antes de que el botón de borrar volviera a su texto: %s" % str(reg.errores))
	OS.remove_logger(reg)
	print("test_temporizadores_liberados: ", "OK" if _fallos == 0 else "%d FALLOS" % _fallos)
	quit(1 if _fallos > 0 else 0)
