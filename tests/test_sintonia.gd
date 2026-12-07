extends SceneTree
## P07-07: la aprobación se liga al ánimo de tu partido y de tu sector. Descontento resta, contento suma, el efecto está acotado
## y con pesos en 0 no cambia nada.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _motor(datos: Dictionary) -> MotorTurno:
	var estado := EstadoSimulacion.new()
	estado.configurar(20261207, int(datos["leyes"]["hemiciclo"]["dias_por_turno"]), datos["leyes"])
	estado.etapa = "gobierno"
	var motor := MotorTurno.new()
	motor.inicializar(estado, datos["cartas"], datos["eventos"], datos["leyes"], datos["ministros"], {"regiones": datos["regiones"], "propuestas": datos["propuestas"], "coalicion": datos["coalicion"]})
	motor.regiones.inicializar(estado, estado.ind("aprobacion"), "", 0.0)
	return motor


func _init() -> void:
	var datos := Datos.cargar_todo()
	var m := _motor(datos)
	var s: Sintonia = m.mod.sintonia
	var ids: Array = m.coalicion.partidos.keys()
	m.estado.coalicion["propio"] = {"satisfaccion": 10.0, "ministros": [], "asesores": [], "propio": true}
	m.estado.coalicion[ids[0]] = {"satisfaccion": 10.0, "ministros": [], "asesores": []}
	_check(s.efecto() < 0.0, "un partido y un sector descontentos restan aprobación")
	m.estado.coalicion["propio"]["satisfaccion"] = 95.0
	m.estado.coalicion[ids[0]]["satisfaccion"] = 95.0
	_check(s.efecto() > 0.0, "contentos suman aprobación")
	_check(absf(s.efecto()) <= float(datos["leyes"]["aprobacion_sintonia"]["efecto_max"]), "el efecto está acotado")
	m.estado.indicadores["aprobacion"] = 40.0
	var a := m.estado.ind("aprobacion")
	s.amanecer()
	_check(m.estado.ind("aprobacion") > a, "el amanecer aplica la sintonía")
	m.catalogo_leyes["aprobacion_sintonia"]["peso_partido"] = 0.0
	m.catalogo_leyes["aprobacion_sintonia"]["peso_sector"] = 0.0
	_check(s.efecto() == 0.0, "con pesos en 0 no cambia nada")
	if _fallos == 0:
		print("PRUEBA DE SINTONÍA SUPERADA")
	quit(1 if _fallos > 0 else 0)
