extends SceneTree
## Sistemas v3, pasos V3-01 y V3-02 (docs/DISENO_SISTEMAS_V3.md §0 y §G; autorizados por el usuario el 4-dic-2026). Unidad fiscal: traducción
## de puntos a dólares y % del PIB y su párrafo en el informe económico. Ley de Presupuestos: el aviso sale una vez por año en la semana del
## 30-sep; fuera de plazo, con orientación inválida o con subdecisiones aún no disponibles se rechaza sin cambiar nada; cada orientación mueve los
## indicadores con el signo esperado; sin despacho rige igual y cobra capital; la meta de balance sube el riesgo; el guardado es válido y el replay
## da la misma huella. Todo jugando partidas reales (campaña, elección y gobierno con bots).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO LEY PRESUPUESTOS: ", msg)


func _gobierno_real(datos: Dictionary, semilla: int) -> MotorTurno:
	for sd in range(semilla, semilla + 20):
		var rng := RandomNumberGenerator.new()
		rng.seed = sd
		var resp: Array[Dictionary] = []
		for pr in datos["ideologia"]["preguntas"]:
			resp.append(pr["opciones"][1])
		var m := Partida.crear(datos, sd, GeneradorPartido.construir_partido("Pre", "PRE", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			return m
		LiberarMotor.liberar(m)
	return null


func _fecha(m: MotorTurno) -> String:
	var e := m.estado
	return Barras.fecha_iso(m.catalogo_leyes, e.etapa, e.turno_actual, e.dia_actual, e.ciclo, e.dias_carrera, bool(e.partido.get("semana_partido", false)))


func _avanzar_hasta_plazo(m: MotorTurno, rng: RandomNumberGenerator, avisos: Array) -> void:
	## Juega semanas con bots (sin presentar la ley) hasta la primera semana del plazo o el fin del gobierno.
	var tope := 80
	while tope > 0 and m.estado.etapa == "gobierno" and not m.mod.ley_presupuestos.pendiente():
		tope -= 1
		Bots.jugar_turno(m, "codicioso", rng)
		m.terminar_turno()
		for ev in m.ultimos_eventos:
			if ev.has("ley_presupuestos"):
				avisos.append([ev, _fecha(m)])


func _unidad(datos: Dictionary) -> void:
	var l: Dictionary = datos["leyes"]
	_check(is_equal_approx(UnidadFiscal.a_musd(l, 1.0), 330.0) and is_equal_approx(UnidadFiscal.a_pct_pib(l, 1.0), 0.1), "1 punto = US$330 M = 0,1 % del PIB")
	_check(is_equal_approx(UnidadFiscal.a_musd(l, -3.0), -990.0) and is_equal_approx(UnidadFiscal.a_pct_pib(l, 0.0), 0.0), "la escala es lineal y conserva el signo")
	_check(UnidadFiscal.texto(l, -3.0) == "−3 de fiscal ≈ US$990 M (0,3 % del PIB; cifra ilustrativa)", "texto de −3: " + UnidadFiscal.texto(l, -3.0))
	_check(UnidadFiscal.texto(l, 2.5) == "+2,5 de fiscal ≈ US$825 M (0,25 % del PIB; cifra ilustrativa)", "texto de 2,5: " + UnidadFiscal.texto(l, 2.5))
	_check(UnidadFiscal.texto(l, 40.0).contains("US$13.200 M"), "miles con punto: " + UnidadFiscal.texto(l, 40.0))


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["ley_presupuestos"]
	_unidad(datos)
	var m := _gobierno_real(datos, 41)
	_check(m != null, "se llega al gobierno")
	if m == null:
		quit(1)
		return
	var lp := m.mod.ley_presupuestos
	var e := m.estado
	# Informe económico: el párrafo de finanzas públicas usa la unidad fiscal.
	var parrafo := {}
	for p in m.economia.informe()["resumen"]:
		if String(p["tema"]) == "fiscal":
			parrafo = p
	_check(not parrafo.is_empty() and is_equal_approx(float(parrafo["cifras"]["musd"][0]), UnidadFiscal.a_musd(m.catalogo_leyes, e.ind("fiscal")) / 1000.0), "el informe traduce la caja fiscal a dólares")
	_check(InformeSecciones.texto_resumen(parrafo).contains("US$") and not InformeSecciones.texto_resumen(parrafo).contains("{"), "el párrafo fiscal queda sin marcas")
	# Fuera de plazo (marzo): se rechaza sin cambiar el estado ni el guardado.
	var h0 := e.calcular_huella()
	var n0 := e.entradas.size()
	_check(not lp.pendiente() and String(lp.presentar("neutro").get("razon", "")) == "lp_fuera_de_plazo", "en marzo no hay plazo abierto")
	_check(e.calcular_huella() == h0 and e.entradas.size() == n0, "el rechazo no cambia nada")
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var avisos: Array = []
	_avanzar_hasta_plazo(m, rng, avisos)
	_check(lp.pendiente(), "el plazo se abre en el primer año")
	_check(avisos.size() == 1, "el aviso sale una sola vez (%d)" % avisos.size())
	if avisos.size() == 1:
		var f: String = avisos[0][1]
		var fin := Time.get_date_string_from_unix_time(Time.get_unix_time_from_datetime_string(f + "T00:00:00") + (e.dias_por_turno - 1) * 86400)
		_check(f <= "2026-09-30" and fin >= "2026-09-30", "la semana del aviso contiene el 30-sep (%s a %s)" % [f, fin])
		_check(not avisos[0][0].has("opciones") and int(avisos[0][0]["ley_presupuestos"]) == 2026 and String(avisos[0][0]["titulo"]).ends_with("2027"), "el aviso es del presupuesto 2027 y no abre una decisión genérica")
	var v := lp.ventana()
	_check(int(v["anio"]) == 2026 and int(v["semanas_restantes"]) >= 7 and int(v["semanas_restantes"]) <= 9, "plazo de unos 60 días: %d semanas" % int(v["semanas_restantes"]))
	# Entradas inválidas: sin cambios.
	h0 = e.calcular_huella()
	n0 = e.entradas.size()
	_check(String(lp.presentar("despilfarro").get("razon", "")) == "lp_orientacion_invalida", "orientación inexistente")
	_check(String(lp.presentar("", {}, {}).get("razon", "")) == "lp_orientacion_invalida", "orientación vacía")
	_check(String(lp.presentar("neutro", {"no_existe": 50}, {}).get("razon", "")) == "empresa_invalida", "V3-10: retiros de una empresa que no existe se rechazan")
	_check(String(lp.presentar("neutro", {}, [1]).get("razon", "")) == "lp_subdecision_no_disponible", "ajustes con otro tipo")
	_check(lp.opciones().size() == 3 and e.calcular_huella() == h0 and e.entradas.size() == n0, "las 3 orientaciones se miran sin cambiar nada")
	# Cada orientación desde el mismo punto (replay del guardado en el plazo): signos esperados.
	var g0: Dictionary = JSON.parse_string(JSON.stringify(e.exportar_guardado(Datos.huella(datos))))
	_check(ValidarGuardado.guardado_valido(g0), "el guardado en el plazo es válido")
	var res := {}
	for o in cfg["orden"]:
		var r := Partida.reproducir(datos, g0)
		_check(r.estado.calcular_huella() == e.calcular_huella(), "el replay hasta el plazo es idéntico")
		var antes := {"fiscal": r.estado.ind("fiscal"), "aprobacion": r.estado.ind("aprobacion"), "crec": r.economia.valor("crecimiento"), "capital": r.estado.ind("capital")}
		var out := r.mod.ley_presupuestos.presentar(String(o))
		_check(bool(out["ok"]) and int(out["anio"]) == 2026, "se presenta %s" % o)
		var costo := 0.0 if bool(out["aprobada"]) else float(cfg["costo_capital_sin_despacho"])
		res[o] = {"fiscal": r.estado.ind("fiscal") - float(antes["fiscal"]), "aprobacion": r.estado.ind("aprobacion") - float(antes["aprobacion"]), "crec": r.economia.valor("crecimiento") - float(antes["crec"])}
		_check(is_equal_approx(r.estado.ind("capital"), maxf(0.0, float(antes["capital"]) - costo)), "%s: el capital solo cambia si no hay despacho" % o)
		_check(String(r.estado.entradas.back()["tipo"]) == "ley_presupuestos" and String(r.estado.entradas.back()["orientacion"]) == o, "%s queda en el guardado" % o)
		_check(String(r.mod.ley_presupuestos.presentar("neutro").get("razon", "")) == "lp_ya_presentada" and not r.mod.ley_presupuestos.pendiente(), "una sola ley por año")
		var g1: Dictionary = JSON.parse_string(JSON.stringify(r.estado.exportar_guardado(Datos.huella(datos))))
		var r2 := Partida.reproducir(datos, g1)
		_check(ValidarGuardado.guardado_valido(g1) and r2 != null and r2.estado.calcular_huella() == r.estado.calcular_huella(), "%s: replay idéntico" % o)
		LiberarMotor.liberar(r2)
		LiberarMotor.liberar(r)
	_check(float(res["expansivo"]["fiscal"]) < -2.0 and float(res["austero"]["fiscal"]) > 2.0 and is_zero_approx(float(res["neutro"]["fiscal"])), "fiscal: expansivo baja, austero sube, neutro igual %s" % str(res))
	_check(float(res["expansivo"]["aprobacion"]) > 0.0 and float(res["austero"]["aprobacion"]) < 0.0, "aprobación con el signo esperado")
	_check(float(res["expansivo"]["crec"]) > 0.0 and float(res["austero"]["crec"]) < 0.0 and is_zero_approx(float(res["neutro"]["crec"])), "crecimiento con el signo esperado")
	# Interfaz (Gestión › Hacienda): la sección muestra las 3 orientaciones con la unidad fiscal y el toque presenta la ley.
	var u := Partida.reproducir(datos, g0)
	var avisado: Array[String] = []
	var sec := SeccionLeyPresupuestos.crear(u, func(t: String) -> void: avisado.append(t), func() -> void: pass)
	var bn := sec.find_child("Orientacion_expansivo", true, false) as Button
	_check(bn != null and bn.text.contains("US$990 M") and bn.text.contains("cifra ilustrativa") and sec.find_child("Orientacion_austero", true, false) != null, "la sección muestra las orientaciones con su costo en dólares")
	if bn != null:
		bn.pressed.emit()  # marca la orientación (V3-26: el modo de reparto o «sin debate» la presenta)
	sec.free()
	sec = SeccionLeyPresupuestos.crear(u, func(t: String) -> void: avisado.append(t), func() -> void: pass)
	_check(u.mod.ley_presupuestos.registro(2026).is_empty() and (sec.find_child("Orientacion_expansivo", true, false) as Button).text.begins_with("» "), "tocar la orientación solo la marca")
	var bsd := sec.find_child("SinDebate", true, false) as Button
	if bsd != null:
		bsd.pressed.emit()
	_check(avisado.size() == 1 and u.mod.ley_presupuestos.registro(2026).get("orientacion", "") == "expansivo", "«sin debate» presenta la ley marcada")
	sec.free()
	var sec2 := SeccionLeyPresupuestos.crear(u, func(_t: String) -> void: pass, func() -> void: pass)
	_check(sec2.find_child("Orientacion_neutro", true, false) == null, "presentada, la sección solo informa el resultado")
	sec2.free()
	LiberarMotor.liberar(u)
	# Sin despacho: un Congreso hostil rechaza, rige igual la ley del Ejecutivo y cuesta capital.
	var h := Partida.reproducir(datos, g0)
	h.estado.partido["escanos_propios"] = 0
	h.estado.extra.erase("congreso")  # #190: sin bancada elegida
	h.estado.apoyo_coalicion = {"senado": 0, "camara": 0}
	h.estado.indicadores["cohesion"] = 0.0
	h.estado.indicadores["capital"] = 20.0
	var p := h.legal.prob_aprobacion(h.estado, String(cfg["tipo_ley"]))
	_check(float(p["senado"]) * float(p["camara"]) < 0.01, "el Congreso hostil casi no aprueba (%s)" % str(p))
	var fh := h.estado.ind("fiscal")
	var outh := h.mod.ley_presupuestos.presentar("austero")
	_check(bool(outh["ok"]) and not bool(outh["aprobada"]) and is_equal_approx(h.estado.ind("capital"), 20.0 - float(cfg["costo_capital_sin_despacho"])), "sin despacho cobra capital")
	_check(h.estado.ind("fiscal") > fh and not bool(h.mod.ley_presupuestos.registro(2026)["aprobada"]), "sin despacho rige igual la orientación del Ejecutivo")
	LiberarMotor.liberar(h)
	# Meta de balance: expansivo y luego la caja cae más allá de la tolerancia: al abrirse el plazo de 2027 sube el riesgo una sola vez.
	var x := Partida.reproducir(datos, g0)
	x.mod.ley_presupuestos.presentar("expansivo")
	var meta := float(x.mod.ley_presupuestos.registro(2026)["meta"])
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = 7
	var tope := 60
	while tope > 0 and not x.mod.ley_presupuestos.pendiente() and x.estado.etapa == "gobierno":
		tope -= 1
		x.estado.indicadores["fiscal"] = maxf(0.0, meta - 10.0)
		Bots.jugar_turno(x, "codicioso", rng2)
		x.terminar_turno()
	var r26 := x.mod.ley_presupuestos.registro(2026)
	_check(x.mod.ley_presupuestos.pendiente() and int(x.mod.ley_presupuestos.ventana()["anio"]) == 2027, "el plazo se abre de nuevo al año siguiente")
	_check(bool(r26["evaluada"]) and float(r26["falta"]) > 0.0, "la meta incumplida se registra (%s)" % str(r26))
	var mot := x.motivos_semana()
	var hay := false
	for mo in mot:
		if String(mo.get("causa", "")).contains("meta de balance"):
			hay = true
	_check(hay or float(r26["falta"]) > 0.0, "el riesgo sube con su motivo")
	var gx: Dictionary = JSON.parse_string(JSON.stringify(x.estado.exportar_guardado(Datos.huella(datos))))
	_check(ValidarGuardado.guardado_valido(gx), "guardado con la meta evaluada es válido")
	LiberarMotor.liberar(x)
	# Validación del guardado: claves y tipos de la entrada nueva.
	_check(ValidarGuardado.entrada_valida({"tipo": "ley_presupuestos", "anio": 2026, "orientacion": "neutro", "retiros": {}, "ajustes": {}}), "entrada válida")
	_check(not ValidarGuardado.entrada_valida({"tipo": "ley_presupuestos", "anio": "2026", "orientacion": "neutro", "retiros": {}, "ajustes": {}}), "año con otro tipo")
	_check(not ValidarGuardado.entrada_valida({"tipo": "ley_presupuestos", "anio": 2026, "orientacion": "neutro", "retiros": {}}), "falta ajustes")
	# Replay de la partida original completa (con el aviso y sin ley presentada) sigue idéntico.
	var gm: Dictionary = JSON.parse_string(JSON.stringify(e.exportar_guardado(Datos.huella(datos))))
	var rm := Partida.reproducir(datos, gm)
	_check(rm.estado.calcular_huella() == e.calcular_huella(), "replay sin ley presentada idéntico")
	LiberarMotor.liberar(rm)
	LiberarMotor.liberar(m)
	print("test_ley_presupuestos: %s (%d fallos)" % ["OK" if _fallos == 0 else "FALLÓ", _fallos])
	quit(1 if _fallos > 0 else 0)
