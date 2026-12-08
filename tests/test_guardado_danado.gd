extends SceneTree
## Guardado: un archivo dañado se descarta con aviso visible (sin dejar «Continuar» fallando) y guardar() escribe completo y sin sobrantes.

var _fallos: int = 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		print("FALLO GUARDADO DAÑADO: ", msg)


func _textos(nodo: Node) -> String:
	var t := ""
	if nodo is Label:
		t += (nodo as Label).text + " "
	for h in nodo.get_children():
		t += _textos(h)
	return t


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	await _guardado_danado()
	await _huella_de_otro_tipo()
	_cache_huella_danada()
	if _fallos == 0:
		print("GUARDADO DAÑADO OK (descarte con aviso y guardado atómico)")
	quit(0 if _fallos == 0 else 1)


func _guardado_danado() -> void:
	## Un guardado dañado no deja el botón «Continuar» fallando: se descarta con aviso visible y el guardado nuevo se escribe completo.
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var ruta := ProjectSettings.globalize_path("user://guardado.json")
	var respaldo := ProjectSettings.globalize_path("user://guardado_respaldo_prueba.json")
	if FileAccess.file_exists("user://guardado.json"):  # si quien prueba tiene una partida guardada, se respeta
		DirAccess.rename_absolute(ruta, respaldo)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://guardado.bak"))  # sin respaldo (main.RUTA_RESPALDO): se prueba el descarte
	var f := FileAccess.open("user://guardado.json", FileAccess.WRITE)
	f.store_string("{esto no es un guardado")
	f.close()
	main.continuar_guardado()
	for _k in range(2):
		await process_frame
	_check(not FileAccess.file_exists("user://guardado.json"), "el guardado dañado debe quitarse para que «Continuar» no vuelva a fallar")
	_check(FileAccess.file_exists("user://guardado_descartado.json"), "se conserva una copia del guardado descartado")
	var menu: Node = main._pantalla
	_check(menu is PantallaMenu and (menu as PantallaMenu).aviso != "" and _textos(menu).contains("dañado"), "el menú debe avisar que el guardado estaba dañado")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://guardado_descartado.json"))
	# guardado normal: se escribe completo (sin archivo temporal sobrante)
	main.motor = Partida.crear(main.datos, 11, GeneradorPartido.construir_partido("P", "P", "metropolitana", [main.datos["ideologia"]["preguntas"][0]["opciones"][1]], main.datos["ideologia"]))
	main.guardar()
	_check(FileAccess.file_exists("user://guardado.json") and not FileAccess.file_exists("user://guardado.json" + ".tmp"), "guardar() deja el archivo final y ningún .tmp")
	var g: Variant = Datos.leer_json("user://guardado.json")
	_check(g is Dictionary and g.has("entradas") and g.has("semilla"), "el guardado escrito es un JSON completo")
	DirAccess.remove_absolute(ruta)
	if FileAccess.file_exists("user://guardado_respaldo_prueba.json"):
		DirAccess.rename_absolute(respaldo, ruta)
	main.queue_free()


func _huella_de_otro_tipo() -> void:
	## Un guardado (o su respaldo) con «huella_datos» que no es texto (número, nulo, lista) se descarta con aviso; antes String() fallaba con error de script,
	## «Continuar» no hacía nada y el archivo quedaba ahí fallando en cada intento.
	var datos := Datos.cargar_todo()
	var base: Dictionary = Datos.leer_json("res://tests/fixtures/guardado_v4.json")
	base["huella_datos"] = Datos.huella_rapida(datos)
	for malo in [5, null, [base["huella_datos"]], {"h": 1}, true]:
		for en_respaldo in [false, true]:
			for a in ["guardado.json", "guardado.bak", "guardado.cache", "guardado_descartado.json"]:
				DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + a))
			var g: Dictionary = base.duplicate(true)
			g["huella_datos"] = malo
			var f := FileAccess.open("user://guardado.json", FileAccess.WRITE)
			f.store_string(JSON.stringify(g) if not en_respaldo else "{roto")
			f.close()
			if en_respaldo:
				var fb := FileAccess.open("user://guardado.bak", FileAccess.WRITE)
				fb.store_string(JSON.stringify(g))
				fb.close()
			var main: Node = load("res://game/main.tscn").instantiate()
			root.add_child(main)
			await process_frame
			main.continuar_guardado()
			await process_frame
			var ctx := "huella %s%s" % [str(malo), " (en el respaldo)" if en_respaldo else ""]
			_check(main.motor == null and main._pantalla is PantallaMenu, ctx + ": debe volver al menú sin cargar")
			_check(not FileAccess.file_exists("user://guardado.json"), ctx + ": el guardado debe retirarse para que «Continuar» no falle otra vez")
			_check(_textos(main._pantalla).contains("No se pudo continuar"), ctx + ": debe avisar")
			main.queue_free()
			await process_frame
	for a in ["guardado.json", "guardado.bak", "guardado_descartado.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + a))


func _cache_huella_danada() -> void:
	## La caché de la huella de datos (user://huella_datos.json) dañada o con tipos raros se ignora y se recalcula (antes «clave» numérica daba error de script al arrancar).
	var datos := Datos.cargar_todo()
	var ruta := "user://huella_prueba_danada.json"
	var buena := Datos.huella(datos)
	for txt in ['{"clave": 5, "huella": 7}', '{"clave": null, "huella": null}', '{"clave": [], "huella": {}}', '[1]', 'nulo', '{"clave": "x", "huella": "%s"}' % "a".repeat(64)]:
		var f := FileAccess.open(ruta, FileAccess.WRITE)
		f.store_string(txt)
		f.close()
		_check(Datos.huella_rapida(datos, ruta) == buena, "caché de huella dañada (%s): se recalcula la huella correcta" % txt)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
