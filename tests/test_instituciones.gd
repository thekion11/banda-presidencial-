extends SceneTree
## §CZ: instituciones del Estado. Fichas reales con fuente; reformas ilustrativas que se votan en el Congreso con el quórum de su tipo de
## norma: costo, espera, aprobación o rechazo, vigencia, solo lectura al mirar y replay idéntico.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO INSTITUCIONES: ", msg)


func _gobierno_real(datos: Dictionary, semilla: int) -> MotorTurno:
	for sd in range(semilla, semilla + 20):
		var rng := RandomNumberGenerator.new()
		rng.seed = sd
		var resp: Array[Dictionary] = []
		for pr in datos["ideologia"]["preguntas"]:
			resp.append(pr["opciones"][1])
		var m := Partida.crear(datos, sd, GeneradorPartido.construir_partido("Ins", "INS", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			return m
		LiberarMotor.liberar(m)
	return null


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["instituciones"]
	# 0) Catálogo: las principales están, cada una con funciones y fuente; cada reforma apunta a una institución.
	var ids := {}
	for i in datos["instituciones"]:
		ids[String(i["id"])] = true
		_check((i["funciones"] as Array).size() >= 3 and String(i["como_se_nombra"]) != "" and String(i["fuente"]) != "", "%s tiene funciones, nombramiento y fuente" % i["id"])
	for id in ["presidencia", "senado", "camara", "cortesuprema", "tribunalconstitucional", "contraloria", "ministeriopublico", "bancocentral", "servel", "fuerzasarmadas", "carabineros", "gobiernosregionales", "municipalidades"]:
		_check(ids.has(id), "está la institución %s" % id)
	for r in cfg["reformas"]:
		_check(ids.has(String(r["institucion"])), "la reforma %s es de una institución que existe" % r["id"])
	var m := AyudaV2.gobierno(datos, 21, [])
	var e := m.estado
	var ins := m.mod.instituciones
	# 1) Mirar no cambia nada; las probabilidades están entre 0 y 1.
	var h0 := e.calcular_huella()
	var lista := ins.reformas_de("contraloria")
	_check(e.calcular_huella() == h0 and lista.size() >= 1 and ins.vigentes().is_empty() and ins.reformas_de("no_existe").is_empty(), "mirar no cambia el estado")
	for r in lista:
		_check(float(r["prob_senado"]) >= 0.0 and float(r["prob_senado"]) <= 1.0 and float(r["prob_camara"]) >= 0.0 and float(r["prob_camara"]) <= 1.0 and not bool(r["vigente"]), "probabilidades en rango")
	# 2) Rechazos sin cambiar nada.
	_check(String(ins.proponer("no_existe").get("razon", "")) == "inst_opcion_invalida", "una reforma inexistente se rechaza")
	e.pa_actual = 0
	_check(String(ins.proponer("contraloria_auditoria").get("razon", "")) == "pa_insuficiente", "sin movimientos no hay reforma")
	e.pa_actual = 6
	var cap := e.ind("capital")
	e.indicadores["capital"] = 0.0
	_check(String(ins.proponer("contraloria_auditoria").get("razon", "")) == "inst_sin_capital", "sin capital no hay reforma")
	e.indicadores["capital"] = 50.0
	_check((e.extra.get("inst", {}) as Dictionary).is_empty(), "los rechazos no escriben estado")
	# 3) Proponer: gasta, vota con el quórum del tipo de norma y deja la espera.
	var r1 := ins.proponer("contraloria_auditoria")
	var tipo := m.legal.tipo("ley_organica_constitucional")
	_check(bool(r1["ok"]) and e.pa_actual == 6 - int(cfg["costo_movimientos"]), "proponer gasta movimientos")
	_check(int(r1["voto"]["min_senado"]) == int(tipo["votos_minimos"]) and int(r1["voto"]["min_camara"]) == int(tipo["votos_minimos_camara"]), "se vota con el quórum de una ley orgánica constitucional (%d y %d)" % [int(r1["voto"]["min_senado"]), int(r1["voto"]["min_camara"])])
	_check(bool(r1["aprobada"]) == ins.vigentes().has("contraloria_auditoria"), "queda vigente solo si se aprueba")
	_check(ins.semanas_para_reforma() == int(cfg["semanas_entre_reformas"]) and String(ins.proponer("voto_anticipado").get("razon", "")) == "inst_muy_pronto", "hay que esperar antes de la próxima reforma")
	# 4) Con apoyo alto se aprueba y aplica efectos; una reforma vigente no se repite; con apoyo bajo se rechaza y cuesta capital.
	for _i in range(int(cfg["semanas_entre_reformas"])):
		for ind in ["aprobacion", "capital", "cohesion", "fiscal"]:
			e.indicadores[ind] = 95.0
		m.terminar_turno()
	e.pa_actual = 6
	var riesgo := e.ind("riesgo_ejecucion")
	var objetivo := "contraloria_auditoria" if not ins.vigentes().has("contraloria_auditoria") else "fiscalia_crimen_organizado"
	var r2 := ins.proponer(objetivo)
	_check(bool(r2["ok"]) and bool(r2["aprobada"]) and ins.vigentes().has(objetivo), "con apoyo muy alto la reforma se aprueba (%s)" % str(r2.get("voto", {})))
	_check(not (r2["efectos"] as Array).is_empty(), "la reforma aprobada aplica sus efectos")
	for _i in range(int(cfg["semanas_entre_reformas"])):
		for ind in ["aprobacion", "capital", "cohesion", "fiscal"]:
			e.indicadores[ind] = 95.0
		m.terminar_turno()
	e.pa_actual = 6
	_check(String(ins.proponer(objetivo).get("razon", "")) == "inst_ya_vigente", "una reforma vigente no se vuelve a proponer")
	for ind in ["aprobacion", "cohesion"]:
		e.indicadores[ind] = 5.0
	e.indicadores["capital"] = 20.0
	var r3 := ins.proponer("iniciativa_gasto")
	_check(bool(r3["ok"]) and not bool(r3["aprobada"]) and not ins.vigentes().has("iniciativa_gasto") and e.ind("capital") < 20.0 - float(cfg["costo_capital"]), "sin apoyo, la reforma constitucional se rechaza y cuesta capital extra")
	# 5) Replay idéntico con una partida real.
	var limpio := _gobierno_real(datos, 52)
	_check(limpio != null, "la partida de prueba llega al gobierno")
	if limpio != null:
		var ra: Dictionary = limpio.mod.instituciones.proponer("voto_anticipado")
		_check(bool(ra.get("ok", false)), "reforma en una partida real (%s)" % str(ra.get("razon", "")))
		limpio.terminar_turno()
		var g: Dictionary = JSON.parse_string(JSON.stringify(limpio.estado.exportar_guardado(Datos.huella(datos))))
		var re := Partida.reproducir(datos, g)
		_check(re != null and re.estado.calcular_huella() == limpio.estado.calcular_huella(), "el replay de una partida con una reforma institucional da el mismo estado")
	# 6) El panel lista las instituciones y abre la ficha con sus reformas.
	var ui := PanelInstituciones.crear(m, Callable())
	var filas := ui.find_children("", "Button", true, false).filter(func(b: Button) -> bool: return b.has_meta("institucion"))
	_check(filas.size() == (datos["instituciones"] as Array).size(), "el panel lista todas las instituciones (%d)" % filas.size())
	for b in filas:
		if String(b.get_meta("institucion")) == "bancocentral":
			b.pressed.emit()
	_check(ui.find_children("", "Button", true, false).filter(func(b: Button) -> bool: return b.has_meta("reforma")).size() == ins.reformas_de("bancocentral").size(), "la ficha abierta muestra sus reformas")
	ui.free()
	print("OK: instituciones" if _fallos == 0 else "FALLOS: %d" % _fallos)
	quit(1 if _fallos > 0 else 0)
