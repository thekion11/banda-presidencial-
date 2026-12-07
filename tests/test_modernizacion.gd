extends SceneTree
## P07-10: modernización del Estado. Cuatro etapas en orden (no se salta ninguna), aprobar una aplica sus efectos una sola vez,
## el avance se guarda y vuelve igual al reproducir la partida.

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
	for sd in range(5450, 5470):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Mod", "MOD", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var inst: MotorInstituciones = m.mod.instituciones
	var mo := inst.modernizacion()
	_check(int(mo["total"]) == 4 and int(mo["hechas"]) == 0 and String(mo["siguiente"]) == "mod_gobierno_digital", "parte en la etapa 1 de 4")
	var h0 := m.estado.calcular_huella()
	var r2 := inst.verificar("mod_compras_publicas")
	_check(not bool(r2["ok"]) and String(r2["razon"]) == "inst_requiere_etapa" and m.estado.calcular_huella() == h0, "no se salta la etapa 1")
	var hechas := 0
	for _intento in range(40):
		var sig := String(inst.modernizacion()["siguiente"])
		if sig == "" or hechas >= 2:
			break
		m.estado.pa_actual = maxi(m.estado.pa_actual, 5)
		m.estado.indicadores["capital"] = maxf(m.estado.ind("capital"), 30.0)
		if bool(inst.verificar(sig)["ok"]):
			var riesgo0 := m.estado.ind("riesgo_ejecucion")
			var res := inst.proponer(sig)
			if bool(res.get("aprobada", false)):
				hechas += 1
				_check(m.estado.ind("riesgo_ejecucion") <= riesgo0, "aprobar una etapa baja el riesgo de ejecución")
				_check(not bool(inst.verificar(sig)["ok"]), "una etapa aprobada no se repite")
		m.terminar_turno()
	_check(int(inst.modernizacion()["hechas"]) == hechas, "el avance cuenta las etapas aprobadas")
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "el replay es idéntico")
	_check(rep != null and int(rep.mod.instituciones.modernizacion()["hechas"]) == hechas, "el avance se guarda y se carga")
	print("etapas aprobadas en la prueba: %d" % hechas)
	if _fallos == 0:
		print("PRUEBA DE MODERNIZACIÓN SUPERADA")
	quit(1 if _fallos > 0 else 0)
