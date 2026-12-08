extends SceneTree
## Etapa previa (etapa 3 de docs/DISENO_CONGRESO_ELECCION.md, §DZ): fechas, cupos por región, cuota de género 40/60, efecto de las
## candidaturas en el D'Hondt de la 1ª vuelta, migración de guardados de versión ≤ 12 y replay idéntico.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO ETAPA PREVIA: ", msg)


func _partido(datos: Dictionary, previa: bool) -> Dictionary:
	var resp: Array[Dictionary] = []
	for p in datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var p := GeneradorPartido.construir_partido_afiliado("propio", {}, "S", "SSS", "metropolitana", resp, datos["ideologia"], datos["leyes"]["afiliacion"])
	if previa:
		p["previa"] = true
	return p


func _hasta_eleccion(m: MotorTurno, sem: int) -> void:
	var tope := 40
	while tope > 0 and not m.estado.eleccion_pendiente(sem):
		tope -= 1
		m.terminar_turno()


func _filas(voto: float, regiones: Array) -> Array:
	var f := []
	for r in regiones:
		f.append({"id": String(r["id"]), "voto": voto})
	return f


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["etapa_previa"]
	var sem := int(datos["leyes"]["hemiciclo"]["semanas_campana"])
	_check(bool(cfg["cifras_ilustrativas"]) and float(cfg["cuota_max_sexo"]) == 0.6, "cuota real 60 % y cifras rotuladas")
	var dist := 0
	for id in cfg["distritos_por_region"]:
		dist += int(cfg["distritos_por_region"][id])
	_check(dist == 28, "28 distritos")
	# sin la marca del partido (bots, pruebas y guardados viejos) se empieza en campaña, como antes
	var sin := Partida.crear(datos, 11, _partido(datos, false))
	_check(sin.estado.etapa == "campana" and not sin.mod.previa.hay_previa() and sin.mod.previa.listas_para_eleccion().is_empty(), "sin etapa previa: campaña y candidaturas automáticas")
	sin.cerrar()
	# fechas: 27-jul-2025, cierre de inscripción en la semana 4 (18-ago-2025), campaña el 21-sep-2025
	var m := Partida.crear(datos, 11, _partido(datos, true))
	var pv := m.mod.previa
	_check(m.estado.etapa == "previa" and m.estado.turno_actual == 1, "la partida nueva empieza en la etapa previa")
	_check(Barras.fecha_iso(datos["leyes"], m.estado.etapa, 1, 1) == "2025-07-27", "la etapa previa empieza el 27-jul-2025")
	_check(pv.ultima_semana_inscripcion() == 4 and Barras.fecha_iso(datos["leyes"], "previa", 4, 1) == "2025-08-17", "el 18-ago-2025 cae en la semana 4")
	_check(not m.estado.mano.is_empty(), "hay mano en la etapa previa")
	# cupos: escaños + 1 por distrito (RM 47 + 7 = 54; Arica 3 + 1 = 4)
	_check(pv.cupo_max("metropolitana") == 54 and pv.cupo_max("arica") == 4 and pv.cupo_max("nada") == 0, "tope por región")
	_check(String(pv.inscribir("arica", 3, 2)["razon"]) == "cupos_excedidos", "no se supera el tope")
	_check(String(pv.inscribir("nada", 1, 0)["razon"]) == "region_invalida", "región inválida")
	_check(bool(pv.inscribir("arica", 4, 0)["ok"]) and not bool(pv.cuota()["ok"]), "4 mujeres y 0 hombres no cumplen la cuota")
	_check(bool(pv.inscribir("tarapaca", 0, 4)["ok"]) and bool(pv.cuota()["ok"]), "4 y 4 cumplen")
	_check(bool(pv.inscribir("antofagasta", 0, 2)["ok"]) and bool(pv.cuota()["ok"]), "6 de 10 hombres: justo en el tope del 60 %")
	_check(bool(pv.inscribir("atacama", 0, 1)["ok"]) and not bool(pv.cuota()["ok"]), "7 de 11 hombres supera el 60 %")
	_check(bool(pv.inscribir("atacama", 0, 0)["ok"]) and pv.lista("atacama").is_empty(), "retirar una lista")
	_check(pv.inscribir_todas() == 13 and pv.regiones_sin_inscribir().is_empty() and bool(pv.cuota()["ok"]), "inscribir todas con la cuota cumplida")
	var jugada := m.jugar_carta(0, "", "maule")
	_check(bool(jugada["ok"]) and m.estado.promesas_campana.is_empty() and float(pv.listas_para_eleccion()["maule"]["bono"]) > float(pv.listas_para_eleccion()["nuble"]["bono"]), "una carta prepara la lista sin promesa")
	for _i in 4:
		m.terminar_turno()
	_check(m.estado.etapa == "previa" and m.estado.turno_actual == 5 and String(pv.inscribir("biobio", 0, 0)["razon"]) == "inscripcion_cerrada", "tras el 18-ago ya no se inscribe")
	_check(not bool(pv.vista()["rechazada"]), "con la cuota cumplida no hay rechazo")
	for _i in 4:
		m.terminar_turno()
	_check(m.estado.etapa == "campana" and m.estado.turno_actual == 1 and m.estado.dia_actual == 1, "tras 8 semanas empieza la campaña")
	_check(Barras.fecha_iso(datos["leyes"], m.estado.etapa, 1, 1) == "2025-09-21", "la campaña sigue en el 21-sep-2025")
	# replay idéntico: el guardado (versión 13) reproduce la etapa previa
	_hasta_eleccion(m, sem)
	var r := m.resolver_eleccion_presidencial()
	var g := m.estado.exportar_guardado()
	_check(int(g["version"]) == ValidarGuardado.VERSION and ValidarGuardado.guardado_valido(JSON.parse_string(JSON.stringify(g))), "guardado válido con entradas «inscribir»")
	var rep := Partida.reproducir(datos, JSON.parse_string(JSON.stringify(g)))
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "replay idéntico")
	_check(bool(r["ok"]) and m.estado.extra["congreso"]["por_region"]["maule"].has("candidatos"), "la elección usó las candidaturas inscritas")
	if rep != null:
		rep.cerrar()
	m.cerrar()
	# efecto en escaños (D'Hondt): sin candidatos no hay escaños; con k candidatos, a lo más k; una buena lista suma voto
	var ce: Dictionary = datos["leyes"]["congreso_electo"]
	var filas := _filas(45.0, datos["regiones"])
	var auto := EleccionParlamentaria.calcular(filas, ce, 1, 0, 50)
	var listas := {}
	for id in ce["diputados_por_region"]:
		listas[id] = {"cupos": 100, "bono": 0.0}
	_check(EleccionParlamentaria.calcular(filas, ce, 1, 0, 50, {}, listas)["diputados"] == auto["diputados"], "listas completas sin bono = elección de la etapa 1")
	listas["metropolitana"] = {"cupos": 0, "bono": 0.0}
	listas["valparaiso"] = {"cupos": 2, "bono": 0.0}
	listas["maule"] = {"cupos": 100, "bono": 10.0}
	var con := EleccionParlamentaria.calcular(filas, ce, 1, 0, 50, {}, listas)
	_check(int(con["por_region"]["metropolitana"]["diputados"]) == 0 and int(auto["por_region"]["metropolitana"]["diputados"]) > 0, "región sin candidatos = sin escaños propios")
	_check(int(con["por_region"]["valparaiso"]["diputados"]) == 2 and int(con["por_region"]["valparaiso"]["senadores"]) <= 2, "la lista no gana más escaños que candidatos")
	_check(int(con["por_region"]["maule"]["diputados"]) >= int(auto["por_region"]["maule"]["diputados"]) and float(con["por_region"]["maule"]["voto_lista"]) > float(auto["por_region"]["maule"]["voto_lista"]), "una buena lista suma voto")
	# rechazo por cuota: el Servel rechaza todas las candidaturas del partido
	var m2 := Partida.crear(datos, 12, _partido(datos, true))
	m2.mod.previa.inscribir("metropolitana", 0, 54)
	for _i in 8:
		m2.terminar_turno()
	_check(bool(m2.mod.previa.vista()["rechazada"]) and int(m2.mod.previa.listas_para_eleccion()["metropolitana"]["cupos"]) == 0, "sin cuota se rechazan todas las candidaturas")
	m2.cerrar()
	# migración: un guardado de versión 12 (sin etapa previa) empieza en la campaña con candidaturas automáticas
	var viejo := {"version": 12, "huella_datos": "", "semilla": 5, "partido": _partido(datos, true), "entradas": [{"tipo": "cerrar"}]}
	_check(ValidarGuardado.guardado_valido(viejo), "un guardado de versión 12 sigue siendo válido")
	var mv := Partida.reproducir(datos, viejo)
	_check(mv != null and mv.estado.etapa == "campana" and mv.estado.turno_actual == 2 and mv.mod.previa.listas_para_eleccion().is_empty(), "migración: campaña con candidaturas automáticas")
	if mv != null:
		mv.cerrar()
	_check(not ValidarGuardado.entrada_valida({"tipo": "inscribir", "region": "arica", "mujeres": 1}), "entrada «inscribir» sin hombres no es válida")
	_check(not ValidarGuardado.partido_valido(_partido(datos, false).merged({"previa": "si"})), "la marca previa debe ser booleana")
	print("test_etapa_previa: ", "OK" if _fallos == 0 else "%d FALLOS" % _fallos)
	quit(1 if _fallos > 0 else 0)
