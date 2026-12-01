extends SceneTree
## Escritorio: F11 recuerda el modo de ventana para la próxima vez, y se detecta otra ventana abierta sobre el mismo guardado (archivo de bloqueo con el número de proceso).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO VENTANA INSTANCIA: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	AjustesEscritorio.prefijo = "user://prueba_instancia_"
	# F11 guarda el modo
	AjustesEscritorio.modo = AjustesEscritorio.MODO_VENTANA
	AtajosEscritorio.alternar_pantalla_completa()
	_check(AjustesEscritorio.modo == AjustesEscritorio.MODO_COMPLETA, "F11 pasa a pantalla completa")
	AjustesEscritorio.modo = AjustesEscritorio.MODO_VENTANA
	AjustesEscritorio.cargar()
	_check(AjustesEscritorio.modo == AjustesEscritorio.MODO_COMPLETA, "el modo elegido con F11 queda guardado")
	AtajosEscritorio.alternar_pantalla_completa()
	_check(AjustesEscritorio.modo == AjustesEscritorio.MODO_VENTANA, "F11 otra vez vuelve a la ventana")
	# Bloqueo de otra ventana
	var vivo := func(_p: int) -> bool: return true
	var muerto := func(_p: int) -> bool: return false
	_check(AjustesEscritorio.bloqueo_ajeno("4242", 1, vivo), "otro proceso vivo cuenta como otra ventana")
	_check(not AjustesEscritorio.bloqueo_ajeno("4242", 4242, vivo), "el propio número no cuenta")
	_check(not AjustesEscritorio.bloqueo_ajeno("4242", 1, muerto), "un proceso que ya no existe no cuenta")
	_check(not AjustesEscritorio.bloqueo_ajeno("", 1, vivo) and not AjustesEscritorio.bloqueo_ajeno("basura", 1, vivo), "un bloqueo vacío o dañado no cuenta")
	# En modo sin ventana (pruebas) y fuera de escritorio no hay aviso ni archivo
	Disposicion.escritorio = false
	_check(not AjustesEscritorio.otra_instancia(), "fuera de escritorio nunca avisa")
	Disposicion.escritorio = true
	_check(not AjustesEscritorio.otra_instancia() and not FileAccess.file_exists("user://prueba_instancia_instancia.lock"), "sin ventana (headless) no avisa ni escribe el bloqueo")
	Disposicion.escritorio = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://ajustes_escritorio.json"))
	print("VENTANA INSTANCIA: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
