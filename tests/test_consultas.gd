extends SceneTree
## P07-05: consultas de ministros. Llega una consulta por periodo, responder cambia la lealtad (y la fracción alineada del
## presupuesto), no se responde dos veces, si vence sin respuesta cuenta como posponer y el replay es idéntico.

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
	for sd in range(5250, 5270):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Con", "CON", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var mc: MotorConsultas = m.mod.consultas
	var cfg: Dictionary = datos["leyes"]["consultas_ministros"]
	var h0 := m.estado.calcular_huella()
	_check(not bool(mc.responder("no_existe")["ok"]) and m.estado.calcular_huella() == h0, "una opción inválida se rechaza sin cambiar nada")
	var guarda := 0
	while mc.pendiente().is_empty() and guarda < int(cfg["cada_semanas"]) + 1:
		m.terminar_turno()
		guarda += 1
	var p := mc.pendiente()
	_check(not p.is_empty(), "llega una consulta en un periodo")
	var cartera := String(p.get("cartera", ""))
	var f0: float = m.presupuesto.fraccion_alineada(cartera)
	var r := mc.responder("presupuesto")
	_check(bool(r["ok"]) and mc.lealtad(cartera) > 0.0, "darle presupuesto sube su lealtad")
	_check(m.presupuesto.fraccion_alineada(cartera) >= f0, "la lealtad pesa en la fracción alineada")
	_check(mc.pendiente().is_empty() and not bool(mc.responder("aprobar")["ok"]), "no se responde dos veces")
	# siguiente periodo: dejar vencer
	guarda = 0
	while mc.pendiente().is_empty() and guarda < int(cfg["cada_semanas"]) + 1:
		m.terminar_turno()
		guarda += 1
	var p2 := mc.pendiente()
	_check(not p2.is_empty(), "llega la consulta del periodo siguiente")
	var c2 := String(p2.get("cartera", ""))
	var l0 := mc.lealtad(c2)
	for _i in range(int(cfg["plazo_semanas"])):
		m.terminar_turno()
	_check(mc.lealtad(c2) < l0 or c2 == cartera and mc.lealtad(c2) < l0 + 0.001, "vencida sin respuesta cuenta como posponer")
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "el replay con consultas es idéntico")
	if _fallos == 0:
		print("PRUEBA DE CONSULTAS SUPERADA")
	quit(1 if _fallos > 0 else 0)
