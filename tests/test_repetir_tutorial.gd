extends SceneTree
## Pendiente rápida #18: Ajustes › «Repetir tutorial» borra las claves de ayudas vistas y el tutorial vuelve a quedar pendiente.
## Usa un archivo de preferencias temporal para no tocar las del jugador.

const RUTA_PRUEBA := "user://preferencias_test_repetir.json"

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	_correr.call_deferred()


func _buscar_boton(raiz: Node, texto: String) -> Button:
	for n in raiz.find_children("*", "Button", true, false):
		if (n as Button).text == texto:
			return n as Button
	return null


func _buscar_aviso(raiz: Node) -> Toast:
	for n in raiz.get_children():
		if n is Toast:
			return n as Toast
	return null


func _correr() -> void:
	var ruta_original := Tutorial.ruta
	Tutorial.ruta = RUTA_PRUEBA
	if FileAccess.file_exists(RUTA_PRUEBA):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_PRUEBA))
	# (1) tutorial y ayuda de gobierno vistos, más otra preferencia que debe sobrevivir
	Tutorial.marcar_visto()
	Tutorial.marcar_visto("otra_preferencia")
	_check(not Tutorial.debe_mostrar("tutorial_visto"), "tras marcarlo, el tutorial no debe mostrarse")
	_check(not Tutorial.debe_mostrar("ayuda_gobierno"), "tras marcarla, la ayuda de gobierno no debe mostrarse")
	# (2) pantalla de Ajustes y botón por su texto
	var p := PantallaAjustes.new()
	root.add_child(p)
	for i in 3:
		await process_frame
	var b := _buscar_boton(p, PantallaAjustes.TXT_REPETIR)
	_check(b != null, "Ajustes debe tener el botón «Repetir tutorial»")
	if b != null:
		_check(b.get_combined_minimum_size().y >= Tema.TACTIL, "el botón debe pedir >= 44 px de alto (pide %s)" % b.get_combined_minimum_size().y)
		_check(b.size.y >= Tema.TACTIL, "el botón debe medir >= 44 px de alto (mide %s)" % b.size.y)
		# (3) pulsarlo
		b.pressed.emit()
		await process_frame
		# (4) claves borradas y tutorial pendiente otra vez
		var prefs := Tutorial._prefs()
		_check(not prefs.has("tutorial_visto"), "la clave tutorial_visto debe quedar borrada")
		_check(not prefs.has("ayuda_gobierno"), "la clave ayuda_gobierno debe quedar borrada")
		_check(bool(prefs.get("otra_preferencia", false)), "las demás preferencias no se tocan")
		_check(Tutorial.debe_mostrar("tutorial_visto"), "el tutorial debe volver a considerarse pendiente")
		_check(Tutorial.debe_mostrar("ayuda_gobierno"), "la ayuda de gobierno debe volver a considerarse pendiente")
		var aviso := _buscar_aviso(p)
		_check(aviso != null and aviso.visible, "debe verse un aviso breve tras pulsar")
		if aviso != null:
			_check(aviso.text == PantallaAjustes.AVISO_REPETIR, "el aviso debe decir cuándo vuelve el tutorial (dice «%s»)" % aviso.text)
	p.queue_free()
	await process_frame
	if FileAccess.file_exists(RUTA_PRUEBA):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_PRUEBA))
	Tutorial.ruta = ruta_original
	# (5) salida
	if _fallos == 0:
		print("PRUEBA REPETIR TUTORIAL SUPERADA")
	quit(1 if _fallos > 0 else 0)
