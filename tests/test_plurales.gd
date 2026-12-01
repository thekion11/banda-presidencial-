extends SceneTree
## Ningún texto de la interfaz usa plurales entre paréntesis («carta(s)», «asesor(es)»): el número concuerda con el sustantivo (Tema.cuantos).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO PLURALES: ", msg)


func _archivos(dir: String, salida: Array) -> void:
	var d := DirAccess.open(dir)
	for sub in d.get_directories():
		_archivos(dir + "/" + sub, salida)
	for f in d.get_files():
		if f.ends_with(".gd"):
			salida.append(dir + "/" + f)


func _init() -> void:
	_check(Tema.cuantos(1, "carta", "cartas") == "1 carta" and Tema.cuantos(0, "carta", "cartas") == "0 cartas" and Tema.cuantos(3, "asesor", "asesores") == "3 asesores", "Tema.cuantos concuerda 0, 1 y varios")
	var rx := RegEx.new()
	rx.compile("\"[^\"\\n]*[a-záéíóúñ]\\((s|es|as|os)\\)[^\"\\n]*\"")
	var archivos: Array = []
	_archivos("res://game", archivos)
	_check(archivos.size() > 40, "se recorren los archivos de game/ (%d)" % archivos.size())
	for ruta in archivos:
		var n := 0
		for linea in FileAccess.get_file_as_string(ruta).split("\n"):
			n += 1
			var m := rx.search(linea)
			if m != null and not linea.strip_edges().begins_with("#"):
				_check(false, "%s:%d usa un plural entre paréntesis: %s" % [ruta, n, m.get_string().left(80)])
	print("PLURALES: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
