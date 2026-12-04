extends SceneTree
## Códigos de retorno del respaldo (pendiente rápida 5, issue 109): escribir_codigo devuelve OK o la causa; un destino no escribible no toca el guardado
## ni el respaldo previos; si el respaldo no se puede copiar el guardado principal igual queda bueno y el error se informa; nunca queda un .tmp.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO RESPALDO CODIGOS: ", msg)


func _leer(ruta: String) -> String:
	return FileAccess.get_file_as_string(ruta) if FileAccess.file_exists(ruta) else ""


func _borrar(ruta: String) -> void:
	if FileAccess.file_exists(ruta):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var ruta := "user://codigos_guardado.json"
	var resp := "user://codigos_guardado.bak"
	var malo := "user://no_existe_carpeta_codigos/respaldo.bak"
	for r in [ruta, resp, ruta + ".tmp", resp + ".tmp"]:
		_borrar(r)
	# Guardado normal: OK y respaldo sin error
	_check(GuardadoPartida.escribir_codigo("{\"v\":1}", ruta, resp) == OK, "el primer guardado devuelve OK")
	_check(GuardadoPartida.escribir_codigo("{\"v\":2}", ruta, resp) == OK, "el segundo guardado devuelve OK")
	_check(GuardadoPartida.ultimo_error_respaldo == OK and _leer(resp) == "{\"v\":1}", "el respaldo normal se hace y no informa error")
	# Respaldo imposible (carpeta inexistente): el principal queda bueno y el error se informa
	var cod := GuardadoPartida.escribir_codigo("{\"v\":3}", ruta, malo)
	_check(cod == OK and _leer(ruta) == "{\"v\":3}", "con el respaldo imposible el guardado principal igual queda completo")
	_check(GuardadoPartida.ultimo_error_respaldo != OK, "el fallo del respaldo queda registrado en ultimo_error_respaldo")
	_check(not FileAccess.file_exists(malo + ".tmp"), "no queda un .tmp del respaldo")
	_check(_leer(resp) == "{\"v\":1}", "el respaldo anterior no se toca")
	# Destino principal no escribible: código de error, nada cambia
	var antes := _leer(ruta)
	var resp_antes := _leer(resp)
	var malo2 := "user://no_existe_carpeta_codigos/guardado.json"
	_check(GuardadoPartida.escribir_codigo("{\"v\":4}", malo2, resp) != OK, "un destino no escribible devuelve un código distinto de OK")
	_check(not GuardadoPartida.escribir("{\"v\":4}", malo2, resp), "escribir devuelve false con el destino no escribible")
	_check(_leer(ruta) == antes and _leer(resp) == resp_antes, "el guardado y el respaldo previos siguen intactos")
	_check(not FileAccess.file_exists(ruta + ".tmp") and not FileAccess.file_exists(malo2 + ".tmp"), "no queda ningún .tmp")
	for r in [ruta, resp, ruta + ".tmp", resp + ".tmp"]:
		_borrar(r)
	print("RESPALDO CODIGOS: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
