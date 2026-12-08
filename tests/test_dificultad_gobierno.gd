extends SceneTree
## §DS-4 (8-dic-2026, dueño: «4 si»): la dificultad también pesa en la etapa de gobierno. Con la misma semilla y las mismas semanas
## sin jugar, fácil termina con más capital, caja y cohesión que normal, y normal más que difícil. Normal no cambia (multiplicadores 1).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO DIFICULTAD GOBIERNO: ", msg)


func _correr(datos: Dictionary, nivel: String) -> Dictionary:
	var m := AyudaV2.gobierno(datos, 77)
	m.estado.partido["dificultad"] = nivel
	for i in 10:
		m.terminar_turno()
	var r := {"capital": m.estado.ind("capital"), "fiscal": m.estado.ind("fiscal"), "cohesion": m.estado.ind("cohesion")}
	m.cerrar()
	return r


func _init() -> void:
	var datos := Datos.cargar_todo()
	var niveles: Dictionary = datos["leyes"]["dificultad"]["niveles"]
	for k in ["regen_capital", "regen_fiscal", "desgaste_cohesion"]:
		_check(float(niveles["normal"]["gobierno"][k]) == 1.0, "normal no cambia %s" % k)
		_check(float(niveles["facil"]["gobierno"][k]) != float(niveles["dificil"]["gobierno"][k]), "fácil y difícil difieren en %s" % k)
	var f := _correr(datos, "facil")
	var n := _correr(datos, "normal")
	var d := _correr(datos, "dificil")
	print("fácil ", f, " normal ", n, " difícil ", d)
	for k in ["capital", "fiscal", "cohesion"]:
		_check(float(f[k]) >= float(n[k]) and float(n[k]) >= float(d[k]), "orden fácil >= normal >= difícil en %s" % k)
		_check(float(f[k]) > float(d[k]), "la dificultad cambia %s en el gobierno" % k)
	print("DIFICULTAD GOBIERNO: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
