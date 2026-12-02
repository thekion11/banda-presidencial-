extends SceneTree
## §CY: diplomacia multilateral. Organismos con la situación real de Chile y gestiones de ingreso; Consejo de Seguridad: candidatura,
## gestiones por grupo, votación por dos tercios, asiento con resoluciones y espera sin reelección. Solo lectura al mirar y replay idéntico.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO DIPLOMACIA: ", msg)


func _pasar(m: MotorTurno, semanas: int, bot: RandomNumberGenerator = null) -> void:
	## Deja pasar semanas sin que el gobierno caiga: con `bot` juega el bot codicioso (partida real); sin él, la prueba sostiene los indicadores.
	for _i in range(semanas):
		if bot != null:
			Bots.jugar_turno(m, "codicioso", bot)
		else:
			for ind in ["aprobacion", "capital", "cohesion", "fiscal"]:
				m.estado.indicadores[ind] = 60.0
		m.terminar_turno()


func _gobierno_real(datos: Dictionary, semilla: int) -> MotorTurno:
	for sd in range(semilla, semilla + 20):
		var rng := RandomNumberGenerator.new()
		rng.seed = sd
		var resp: Array[Dictionary] = []
		for pr in datos["ideologia"]["preguntas"]:
			resp.append(pr["opciones"][1])
		var m := Partida.crear(datos, sd, GeneradorPartido.construir_partido("Dip", "DIP", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			return m
		LiberarMotor.liberar(m)
	return null


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["diplomacia"]
	var ing: Dictionary = cfg["ingresos"]
	var c: Dictionary = cfg["consejo"]
	var real: Dictionary = datos["mundo"]["consejo"]
	# 0) Datos reales: la regla de dos tercios da 129 de 193; cinco permanentes; Chile estuvo cinco veces.
	var m := AyudaV2.gobierno(datos, 21, [])
	var e := m.estado
	var dip := m.mod.diplomacia
	_check(dip.votos_necesarios() == 129 and (real["permanentes"] as Array).size() == 5 and int(real["no_permanentes"]) == 10 and (real["periodos_chile"] as Array).size() == 5, "reglas del Consejo: 129 de 193, 5 permanentes, 10 no permanentes, 5 periodos de Chile")
	# 1) Solo lectura; situación real de Chile.
	var h0 := e.calcular_huella()
	var v0 := dip.vista()
	_check(e.calcular_huella() == h0 and String(v0["fase"]) == "" and (v0["gestion"] as Dictionary).is_empty(), "mirar no cambia el estado")
	_check(dip.estado_organismo("ocde") == "miembro" and dip.estado_organismo("mercosur") == "asociado" and dip.estado_organismo("brics") == "no_miembro" and dip.estado_organismo("nada") == "", "la situación de Chile sale del catálogo")
	# 2) Ingreso: rechazos, costo, una gestión a la vez, espera y cierre.
	_check(String(dip.actuar("ingreso", "ocde").get("razon", "")) == "dip_opcion_invalida" and String(dip.actuar("ingreso", "otan").get("razon", "")) == "dip_opcion_invalida", "no se gestiona el ingreso a un organismo donde ya es miembro ni a uno que no es candidato")
	_check(String(dip.actuar("cerrar_ingreso").get("razon", "")) == "dip_gestion_no_lista", "sin gestión no hay nada que cerrar")
	e.indicadores["capital"] = 40.0
	_check(dip.prob_ingreso("comunidad_andina") >= float(ing["exito_min"]) and dip.prob_ingreso("comunidad_andina") <= float(ing["exito_max"]), "la probabilidad de ingreso respeta sus topes")
	_check(bool(dip.actuar("ingreso", "mercosur")["ok"]) and is_equal_approx(e.ind("capital"), 40.0 - float(ing["costo_capital"])), "abrir la gestión cuesta capital")
	_check(String(dip.actuar("ingreso", "aie").get("razon", "")) == "dip_gestion_en_curso" and String(dip.actuar("cerrar_ingreso").get("razon", "")) == "dip_gestion_no_lista", "una gestión a la vez y hay que esperar")
	_pasar(m, int(ing["semanas_gestion"]))
	_check(dip.semanas_gestion() == 0, "pasadas las semanas la gestión está lista")
	var rel_arg := m.mod.mundo.relacion("ARG")
	var r := dip.actuar("cerrar_ingreso")
	_check(bool(r["ok"]) and dip.semanas_gestion() == -1, "se cierra la gestión")
	_check((bool(r["exito"]) and dip.estado_organismo("mercosur") == "miembro" and m.mod.mundo.relacion("ARG") > rel_arg) or (not bool(r["exito"]) and dip.estado_organismo("mercosur") == "asociado"), "si resulta, Chile pasa a miembro y mejora la relación con los socios")
	# 3) Consejo: candidatura, gestiones (una por semana, tope por grupo) y estimación que sube.
	e.indicadores["capital"] = 60.0
	_check(String(dip.actuar("gestion", "África").get("razon", "")) == "dip_fuera_de_etapa" and String(dip.actuar("votacion").get("razon", "")) == "dip_votacion_no_lista", "sin candidatura no hay gestiones ni votación")
	_check(bool(dip.actuar("candidatura")["ok"]) and dip.fase_consejo() == "campana" and String(dip.actuar("candidatura").get("razon", "")) == "dip_consejo_ocupado", "se lanza la candidatura una sola vez")
	var est0 := dip.votos_estimados()
	_check(bool(dip.actuar("gestion", "África")["ok"]) and dip.votos_estimados() > est0, "una gestión con un grupo sube los votos estimados (%d -> %d)" % [est0, dip.votos_estimados()])
	_check(String(dip.actuar("gestion", "Asia-Pacífico").get("razon", "")) == "dip_ya_esta_semana" and String(dip.actuar("gestion", "Atlántida").get("razon", "")) == "dip_opcion_invalida", "una gestión por semana y solo con grupos reales")
	for grupo in ["África", "Asia-Pacífico", "Asia-Pacífico", "Europa Oriental", "Europa Oriental"]:
		_pasar(m, 1)
		e.indicadores["capital"] = 60.0
		_check(bool(dip.actuar("gestion", grupo)["ok"]), "gestión con %s" % grupo)
	_pasar(m, 1)
	_check(String(dip.actuar("gestion", "África").get("razon", "")) == "dip_opcion_invalida", "tope de gestiones por grupo")
	_check(String(dip.actuar("votacion").get("razon", "")) == "dip_votacion_no_lista", "la votación espera el fin de la campaña")
	_pasar(m, int(c["semanas_campana"]))
	_check(dip.semanas_para_votacion() == 0, "terminada la campaña se puede votar")
	var est := dip.votos_estimados()
	var rv := dip.actuar("votacion")
	_check(e.etapa == "gobierno" and bool(rv.get("ok", false)), "la votación se hace en gobierno (%s, %s)" % [e.etapa, str(rv.get("razon", ""))])
	if not bool(rv.get("ok", false)):
		rv = {"ok": false, "votos": 0, "gano": false}
	_check(bool(rv["ok"]) and absi(int(rv["votos"]) - est) <= 25 and bool(rv["gano"]) == (int(rv["votos"]) >= 129), "la votación cuenta votos cerca de lo estimado y exige 129 (%d votos, %d estimados)" % [int(rv["votos"]), est])
	_check(bool(rv["gano"]), "con todas las gestiones posibles en África, Asia y Europa Oriental la candidatura gana (%d votos)" % int(rv["votos"]))
	# 4) Asiento: resoluciones cada cierto tiempo, cada voto mueve la relación con los permanentes; después, espera sin reelección.
	e.indicadores["capital"] = 60.0
	if bool(rv["gano"]):
		_check(dip.fase_consejo() == "asiento" and dip.resolucion_pendiente().is_empty() and String(dip.actuar("voto", "favor").get("razon", "")) == "dip_sin_resolucion", "recién elegido no hay resolución todavía")
		_pasar(m, int(c["semanas_entre_votos"]))
		var res1 := dip.resolucion_pendiente()
		_check(not res1.is_empty() and String(dip.actuar("voto", "quizas").get("razon", "")) == "dip_sin_resolucion", "llega una resolución y solo admite favor, abstención o contra")
		var usa := m.mod.mundo.relacion("USA")
		var chn := m.mod.mundo.relacion("CHN")
		var rr := dip.actuar("voto", "favor")
		var bl: Dictionary = res1["opciones"]["favor"]["bloques"]
		_check(bool(rr["ok"]) and is_equal_approx(m.mod.mundo.relacion("USA") - usa, float(bl.get("occidente", 0))) and is_equal_approx(m.mod.mundo.relacion("CHN") - chn, float(bl.get("oriente", 0))), "el voto mueve la relación con cada bloque de permanentes")
		_check(dip.resolucion_pendiente().is_empty(), "tras votar no hay otra resolución enseguida")
		_pasar(m, int(c["semanas_entre_votos"]))
		_check(String(dip.resolucion_pendiente().get("id", "")) != String(res1["id"]), "la resolución siguiente es otra")
		_check(String(dip.actuar("candidatura").get("razon", "")) == "dip_consejo_ocupado", "con asiento no se postula")
	# 5) Replay idéntico con una partida real.
	var limpio := _gobierno_real(datos, 44)
	_check(limpio != null, "la partida de prueba llega al gobierno")
	if limpio != null:
		var d2 := limpio.mod.diplomacia
		var rng2 := RandomNumberGenerator.new()
		rng2.seed = 4
		d2.actuar("ingreso", "aie")
		d2.actuar("candidatura")
		d2.actuar("gestion", "África")
		_pasar(limpio, 1, rng2)
		d2.actuar("gestion", "Asia-Pacífico")
		_pasar(limpio, int(c["semanas_campana"]), rng2)
		d2.actuar("cerrar_ingreso")
		var rv2 := d2.actuar("votacion")
		_check(bool(rv2.get("ok", false)), "votación en una partida real (%s)" % str(rv2.get("razon", "")))
		var g: Dictionary = JSON.parse_string(JSON.stringify(limpio.estado.exportar_guardado(Datos.huella(datos))))
		var re := Partida.reproducir(datos, g)
		_check(re != null and re.estado.calcular_huella() == limpio.estado.calcular_huella(), "el replay de una partida con diplomacia da el mismo estado")
	# 6) El panel arma las dos secciones.
	var ui := PanelMundo.crear(m, Callable())
	for modo in ["organismos", "consejo"]:
		for b in ui.find_children("", "Button", true, false):
			if b.has_meta("modo") and String(b.get_meta("modo")) == modo:
				b.pressed.emit()
				break
		if modo == "organismos":
			_check(ui.find_children("", "PanelContainer", true, false).filter(func(x: Node) -> bool: return x.has_meta("organismo")).size() == (datos["mundo"]["organismos"] as Array).size(), "el panel lista todos los organismos")
		else:
			_check(ui.find_child("EstadoConsejo", true, false) != null, "el panel muestra el Consejo de Seguridad")
	ui.free()
	print("OK: diplomacia" if _fallos == 0 else "FALLOS: %d" % _fallos)
	quit(1 if _fallos > 0 else 0)
