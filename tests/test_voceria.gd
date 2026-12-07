extends SceneTree
## P07-03: vocería. Sube la aprobación en estado normal, rinde menos al repetir, una vez por semana, «defender» pide un logro,
## con baja credibilidad el riesgo sube, el rechazo no cambia nada y el replay es idéntico.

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
	for sd in range(5150, 5170):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Voc", "VOC", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var vc: MotorVoceria = m.mod.voceria
	var cfg: Dictionary = datos["leyes"]["voceria"]
	var h0 := m.estado.calcular_huella()
	_check(not bool(vc.usar("no_existe")["ok"]) and m.estado.calcular_huella() == h0, "un tipo inválido se rechaza sin cambiar nada")
	_check(is_equal_approx(vc.rendimiento("instalar"), 1.0), "la primera vez rinde completo")
	var pa := m.estado.pa_actual
	var r := vc.usar("instalar")
	_check(bool(r["ok"]) and m.estado.pa_actual == pa - int(cfg["costo_movimientos"]), "usar cuesta movimientos")
	_check(bool(r["salio_mal"]) or float(r["delta"]) > 0.0, "si sale bien suma aprobación")
	_check(not bool(vc.usar("desmentir")["ok"]), "solo una vez por semana")
	m.terminar_turno()
	_check(vc.rendimiento("instalar") < 1.0, "repetir el mismo tipo la semana siguiente rinde menos")
	_check(is_equal_approx(vc.rendimiento("desmentir"), 1.0), "otro tipo rinde completo")
	var aprob := m.estado.ind("aprobacion")
	m.estado.indicadores["aprobacion"] = float(cfg["umbral_credibilidad"]) - 5.0
	var t_des: Dictionary = vc.tipo("desmentir")
	_check(vc.riesgo("desmentir") > float(t_des["riesgo"]), "con baja credibilidad el riesgo sube")
	m.estado.indicadores["aprobacion"] = aprob
	if not vc.hay_logro():
		_check(not bool(vc.verificar("defender")["ok"]), "sin logro no se puede defender")
	vc.usar("desmentir")
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "el replay con vocería es idéntico")
	if _fallos == 0:
		print("PRUEBA DE VOCERÍA SUPERADA")
	quit(1 if _fallos > 0 else 0)
