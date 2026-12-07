extends SceneTree
## Puntos de habilidad (sistemas v3, C): puntos = tramos del legado + hitos con tope; no se compra sin requisito ni sin puntos; los mods
## se aplican y desaparecen al «olvidar» (solo entre gobiernos); el nodo Ciencia da el cupo extra; el replay de las entradas es idéntico.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _gobierno(datos: Dictionary) -> MotorTurno:
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var m: MotorTurno = null
	var rng := RandomNumberGenerator.new()
	for sd in range(7710, 7740):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Hab", "HAB", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			return m
	return m


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["puntos_habilidad"]
	var m := _gobierno(datos)
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var h: MotorHabilidades = m.mod.habilidad
	_check(not m.estado.extra.has("habilidad"), "sin comprar nada no se crea la clave en estado.extra")
	_check(h.puntos_legado() == 0, "sin gobiernos cerrados no hay puntos de legado")
	var h0 := m.estado.calcular_huella()
	_check(String(h.comprar("neg_1").get("razon", "")) == "hab_sin_puntos" and m.estado.calcular_huella() == h0, "sin puntos no se compra y nada cambia")
	_check(String(h.comprar("no_existe").get("razon", "")) == "hab_invalida", "un nodo inválido se rechaza")
	# Dos gobiernos cerrados: recordado (3) + caído (0) en dificultad normal.
	m.estado.partido["dificultad"] = "normal"
	m.estado.carrera.append({"ciclo": 1, "resultado": "fin_mandato", "puntaje": 3500, "aprobacion": 50.0, "turnos": 208})
	m.estado.carrera.append({"ciclo": 2, "resultado": "crisis", "puntaje": 100, "aprobacion": 20.0, "turnos": 40})
	var esperado := int(cfg["por_tramo"]["recordado"]) + int(cfg["por_tramo"]["caido"])
	_check(h.puntos_legado() == esperado, "puntos = suma de tramos (%d, esperado %d)" % [h.puntos_legado(), esperado])
	# Hitos: con todas las promesas cumplidas se llega al tope del mandato.
	for p in m.estado.promesas_campana:
		p["cumplida"] = true
	if m.estado.promesas_campana.is_empty():
		m.estado.promesas_campana.append({"carta_id": "x", "titulo": "x", "cumplida": true})
	_check(h.hitos_actuales() == int(cfg["tope_hitos_mandato"]), "todas las promesas cumplidas dan el tope de hitos")
	h.amanecer()
	_check(h.puntos_hitos() == int(cfg["tope_hitos_mandato"]), "el hito queda anotado")
	h.amanecer()
	_check(h.puntos_hitos() == int(cfg["tope_hitos_mandato"]), "el hito no se cuenta dos veces")
	var total := h.puntos_ganados()
	_check(String(h.comprar("neg_2").get("razon", "")) == "hab_sin_requisito", "no se compra sin el nivel anterior")
	_check(bool(h.comprar("neg_1")["ok"]), "se compra el primer nivel")
	_check(String(h.comprar("neg_1").get("razon", "")) == "hab_ya_comprada", "no se compra dos veces")
	_check(h.disponibles() == total - int(cfg["nodos"]["neg_1"]["costo"]), "comprar descuenta el costo")
	_check(h.mod("cohesion_desgaste") < 0.0, "el nodo da su modificador")
	_check(bool(h.comprar("ges_1")["ok"]) and bool(h.comprar("ges_ciencia")["ok"]), "se compra el nodo Ciencia tras Gestión 1")
	_check(h.mod("cupos_tecnologia") == 1.0, "Ciencia abre un cupo de tecnología")
	var coh := m.estado.ind("cohesion")
	var cap := m.estado.ind("capital")
	h.amanecer()
	_check(m.estado.ind("cohesion") > coh and m.estado.ind("capital") > cap, "los mods se aplican en la semana")
	_check(String(h.olvidar().get("razon", "")) == "hab_olvidar_en_gobierno", "no se olvida durante el gobierno")
	# Tope por indicador.
	m.estado.extra["habilidad"]["nodos"] = ["com_1", "com_2", "com_3", "com_4", "com_1", "com_2"]
	_check(h.mod("aprobacion_desgaste") >= -float(cfg["tope_mod_indicador"]), "el modificador respeta el tope")
	m.estado.extra["habilidad"]["nodos"] = ["neg_1", "ges_1", "ges_ciencia"]
	# Replay de entradas: un segundo motor con el mismo estado reproduce la compra y el olvido.
	m.estado.etapa = "fin_mandato"
	_check(bool(h.olvidar()["ok"]) and h.comprados().is_empty() and h.mod("cohesion_desgaste") == 0.0, "olvidar entre gobiernos devuelve todo")
	_check(h.disponibles() == total, "olvidar devuelve todos los puntos")
	_check(String(h.olvidar().get("razon", "")) == "hab_nada_que_olvidar", "no se olvida dos veces")
	var ok_rep := true
	m.mod.reproducir({"modulo": "habilidad", "accion": "comprar", "a": "hac_1", "b": ""})
	ok_rep = ok_rep and h.comprados() == ["hac_1"]
	m.mod.reproducir({"modulo": "habilidad", "accion": "comprar", "a": "hac_3", "b": ""})
	ok_rep = ok_rep and h.comprados() == ["hac_1"]
	_check(ok_rep, "el replay aplica solo las compras válidas")
	# Guardado completo: tras cargar, los puntos se recalculan igual (no se guardan).
	var m2 := _gobierno(datos)
	m2.terminar_turno()
	var g: Dictionary = JSON.parse_string(JSON.stringify(m2.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.mod.habilidad.puntos_legado() == m2.mod.habilidad.puntos_legado(), "recalcular el legado tras cargar da lo mismo")
	if _fallos == 0:
		print("PRUEBA DE PUNTOS DE HABILIDAD SUPERADA")
	quit(1 if _fallos > 0 else 0)
