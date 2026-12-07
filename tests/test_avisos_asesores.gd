extends SceneTree
## P07-04: avisos de asesores. Sin asesores no hay avisos; con asesores, una obra atrasada y una ley lenta dan aviso, con tope
## semanal, la obra más atrasada primero, y consultarlos no cambia el estado.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	var datos := Datos.cargar_todo()
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var m: MotorTurno = null
	var rng := RandomNumberGenerator.new()
	for sd in range(5350, 5370):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Ase", "ASE", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var av: AvisosAsesores = m.mod.avisos
	var cfg: Dictionary = datos["leyes"]["asesores_aviso"]
	var e := m.estado
	var ase := e.asesores.duplicate()
	e.asesores.clear()
	_check(av.de_la_semana().is_empty(), "sin asesores no hay avisos")
	var id_ase := String(m.equipo.asesores.keys()[0])
	e.asesores.assign(ase if not ase.is_empty() else [id_ase])
	for k in range(3):
		e.obras_en_curso.append({"id": "obra_t%d" % k, "nombre": "Obra de prueba %d" % k, "carta_id": "", "region": "metropolitana", "dias_totales": 280, "dias_avanzados": 70, "fase": 2, "retrasos": k + int(cfg["retrasos_aviso"]), "efectos_final": []})
	var h0 := e.calcular_huella()
	var todos := av.pendientes()
	var sem := av.de_la_semana()
	_check(e.calcular_huella() == h0, "consultar los avisos no cambia el estado")
	_check(todos.size() >= 3, "cada obra atrasada da aviso")
	_check(sem.size() == int(cfg["tope_semana"]), "los avisos de la semana respetan el tope")
	_check(String(sem[0]["texto"]).begins_with("Obra de prueba 2"), "la obra más atrasada va primero")
	_check(String(sem[0]["asesor"]) != "", "cada aviso lleva el nombre del asesor")
	_check(String(sem[0]["texto"]).contains("Acel"), "el aviso dice qué hacer")
	if _fallos == 0:
		print("PRUEBA DE AVISOS DE ASESORES SUPERADA")
	quit(1 if _fallos > 0 else 0)
