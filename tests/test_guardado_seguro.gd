extends SceneTree
## Escritura segura del guardado (GuardadoPartida): un guardado nuevo queda completo, el anterior pasa a respaldo, y si no se puede escribir
## (ruta inexistente, como un disco lleno o sin permiso) el guardado anterior queda intacto y no queda un .tmp.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO GUARDADO SEGURO: ", msg)


func _leer(ruta: String) -> String:
	return FileAccess.get_file_as_string(ruta) if FileAccess.file_exists(ruta) else ""


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var ruta := "user://seguro_guardado.json"
	var resp := "user://seguro_guardado.bak"
	for r in [ruta, resp, ruta + ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(r))
	_check(GuardadoPartida.escribir("{\"v\":1}", ruta, resp), "el primer guardado se escribe")
	_check(_leer(ruta) == "{\"v\":1}" and not FileAccess.file_exists(resp), "queda completo y todavía no hay respaldo")
	_check(GuardadoPartida.escribir("{\"v\":2, \"ñandú\":\"tildes\"}", ruta, resp), "el segundo guardado se escribe (con tildes y ñ)")
	_check(_leer(ruta) == "{\"v\":2, \"ñandú\":\"tildes\"}" and _leer(resp) == "{\"v\":1}", "el segundo reemplaza al primero y el primero pasa a respaldo")
	_check(not FileAccess.file_exists(ruta + ".tmp"), "no queda archivo temporal")
	# No se puede escribir (carpeta inexistente): devuelve false y no toca nada
	_check(not GuardadoPartida.escribir("{\"v\":3}", "user://no_existe_carpeta/guardado.json", "user://no_existe_carpeta/g.bak"), "una ruta imposible devuelve false")
	_check(_leer(ruta) == "{\"v\":2, \"ñandú\":\"tildes\"}", "el guardado anterior sigue intacto")
	# Comprobación de tamaño: un archivo más corto no es completo
	_check(GuardadoPartida.completo(ruta, _leer(ruta).to_utf8_buffer().size()), "el archivo completo se reconoce")
	_check(not GuardadoPartida.completo(ruta, _leer(ruta).to_utf8_buffer().size() + 5), "uno más corto de lo esperado no es completo")
	_check(not GuardadoPartida.completo("user://no_existe.json", 3), "un archivo inexistente no es completo")
	# Issue #109: corte en Windows entre el borrado del destino y el renombrado: solo queda el .tmp completo
	var tmp := ruta + ".tmp"
	DirAccess.rename_absolute(ProjectSettings.globalize_path(ruta), ProjectSettings.globalize_path(tmp))
	_check(GuardadoPartida.recuperar_tmp(ruta) and _leer(ruta).contains("ñandú") and not FileAccess.file_exists(tmp), "un .tmp válido huérfano se recupera como guardado")
	_check(not GuardadoPartida.recuperar_tmp(ruta), "con el guardado presente no se toca nada")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	f.store_string("{\"v\":")
	f.close()
	_check(not GuardadoPartida.recuperar_tmp(ruta) and not FileAccess.file_exists(ruta), "un .tmp dañado no se recupera")
	for r in [ruta, resp, tmp]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(r))
	print("GUARDADO SEGURO: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
