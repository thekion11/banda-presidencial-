extends SceneTree
## Finales y logros coleccionables (mejora 3 del estudio de mercado): se guardan entre partidas, sin repetir, y la galería
## muestra solo lo alcanzado.

var _fallos := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		_fallos += 1
		print("FALLO: ", msg)


func _init() -> void:
	Coleccion.prefijo = "user://prueba_coleccion_"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Coleccion.ruta()))
	var datos := Datos.cargar_todo()
	var leyes: Dictionary = datos["leyes"]
	_check(Coleccion.cargar()["finales"].is_empty(), "colección vacía al empezar")
	var oidos: Array = []
	Coleccion.al_desbloquear = func(tipo: String, id: String) -> void: oidos.append(tipo + ":" + id)
	var n := Coleccion.registrar("estadista", ["primera_obra"], "2026-12-08")
	_check(n["finales"] == ["estadista"] and n["logros"] == ["primera_obra"], "primer registro: todo nuevo")
	_check(oidos == ["final:estadista", "logro:primera_obra"], "gancho para logros de tienda")
	var n2 := Coleccion.registrar("estadista", ["primera_obra", "constructor"], "2026-12-09")
	_check(n2["finales"].is_empty() and n2["logros"] == ["constructor"], "segundo registro: solo lo nuevo")
	_check(String(Coleccion.cargar()["finales"]["estadista"]) == "2026-12-08", "guarda la primera fecha")
	_check(Coleccion.texto_nuevos(n, "El mandato del estadista").contains("estadista") and Coleccion.texto_nuevos(n2, "x").contains("1 logro"), "texto de lo nuevo")
	_check(Coleccion.texto_nuevos({"finales": [], "logros": []}, "x") == "", "sin novedades no hay texto")
	var f := GaleriaFinales.filas(leyes, Coleccion.cargar())
	_check(int(f["n_finales"]) == 1 and int(f["n_logros"]) == 2, "conteo de la galería")
	var ocultos := 0
	for r in f["finales"]:
		ocultos += 1 if r["titulo"] == "???" else 0
	_check(ocultos == f["finales"].size() - 1, "los finales no alcanzados van ocultos")
	var g := GaleriaFinales.crear(leyes)
	g._ready()
	_check(g.find_child("Ficha_estadista", true, false) != null and (g.find_child("Cerrar", true, false) as Control).custom_minimum_size.y >= 44.0, "galería con fichas y botón táctil")
	g.free()
	Coleccion.al_desbloquear = Callable()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Coleccion.ruta()))
	print("test_coleccion: ", "OK" if _fallos == 0 else "FALLOS %d" % _fallos)
	quit(1 if _fallos > 0 else 0)
