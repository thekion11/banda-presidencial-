extends SceneTree
## MotorTurno.cerrar(): libera los ciclos de referencias (sub-motores ↔ motor). Tras N partidas jugadas y cerradas la memoria y los objetos no crecen.
## Desde el 4-dic-2026 (prueba de aguante) todos los sub-motores guardan el motor con referencia débil: sin cerrar tampoco crecen. El último ciclo
## fuerte era MotorIntermedias; si vuelve uno, la primera comprobación falla.

var _fallos := 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		print("FALLO: ", msg)


func _jugar(datos: Dictionary, semilla: int, cerrar: bool) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var resp: Array[Dictionary] = []
	for p in datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][rng.randi_range(0, 2)])
	var m := Partida.crear(datos, semilla, GeneradorPartido.construir_partido("Partido Prueba", "PRU", "metropolitana", resp, datos["ideologia"]))
	for _i in range(4):
		Bots.jugar_turno(m, "codicioso", rng)
		m.terminar_turno()
	var h := m.estado.calcular_huella()
	if cerrar:
		m.cerrar()
	return h


func _crecimiento(datos: Dictionary, cerrar: bool, n: int) -> Dictionary:
	_jugar(datos, 1, cerrar)  # calienta cachés y recursos que se crean la primera vez
	var objetos := Performance.get_monitor(Performance.OBJECT_COUNT)
	var mem := OS.get_static_memory_usage()
	for i in range(n):
		_jugar(datos, 10 + i, cerrar)
	return {"objetos": Performance.get_monitor(Performance.OBJECT_COUNT) - objetos, "mem_mb": float(OS.get_static_memory_usage() - mem) / 1048576.0}


func _init() -> void:
	var datos := Datos.cargar_todo()
	var n := 25
	var sin := _crecimiento(datos, false, n)
	var con := _crecimiento(datos, true, n)
	print("sin cerrar: %s · cerrando: %s" % [sin, con])
	_check(int(sin["objetos"]) < 5 * n, "sin cerrar, las partidas se acumulan: hay un ciclo de referencias fuerte motor <-> sub-motor (%d objetos tras %d partidas)" % [int(sin["objetos"]), n])
	_check(float(sin["mem_mb"]) < 0.1 * n, "sin cerrar, la memoria estática crece (%.1f MB tras %d partidas)" % [float(sin["mem_mb"]), n])
	_check(int(con["objetos"]) < 5 * n, "cerrando, los objetos no crecen con las partidas (%d objetos tras %d partidas)" % [int(con["objetos"]), n])
	_check(float(con["mem_mb"]) < 0.1 * n, "cerrando, la memoria estática no crece (%.1f MB tras %d partidas)" % [float(con["mem_mb"]), n])
	# cerrar no cambia el resultado: la misma semilla da la misma huella con y sin cerrar
	_check(_jugar(datos, 77, true) == _jugar(datos, 77, false), "cerrar no cambia el estado ni la huella")
	if _fallos == 0:
		print("CERRAR MOTOR OK")
	quit(0 if _fallos == 0 else 1)
