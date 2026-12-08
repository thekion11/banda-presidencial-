extends SceneTree
## Sistemas v3, pasos V3-26 y V3-27 (docs/DISENO_SISTEMAS_V3.md §G «Meta posterior»; dueño, 4-dic-2026). Reparto de la Ley de Presupuestos por
## partidas con 3 modos (recomendaciones, automático, manual) y debate en el Congreso: demandas semanales con ceder o mantener, apoyo que suma
## votos, votación pedida o automática al final del plazo, efectos del reparto, rechazos sin cambios, guardado válido y replay idéntico, y la
## sección de Gestión › Hacienda. Partidas reales (campaña, elección y gobierno con bots).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO DEBATE PRESUPUESTOS: ", msg)


func _gobierno_real(datos: Dictionary, semilla: int) -> MotorTurno:
	for sd in range(semilla, semilla + 20):
		var rng := RandomNumberGenerator.new()
		rng.seed = sd
		var resp: Array[Dictionary] = []
		for pr in datos["ideologia"]["preguntas"]:
			resp.append(pr["opciones"][1])
		var m := Partida.crear(datos, sd, GeneradorPartido.construir_partido("Deb", "DEB", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			return m
		LiberarMotor.liberar(m)
	return null


func _suma(rep: Dictionary) -> int:
	var t := 0
	for k in rep:
		t += int(rep[k])
	return t


func _guardado(m: MotorTurno, datos: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))


func _init() -> void:
	var datos := Datos.cargar_todo()
	var c: Dictionary = datos["leyes"]["ley_presupuestos"]["debate"]
	var m := _gobierno_real(datos, 41)
	_check(m != null, "se llega al gobierno")
	if m == null:
		quit(1)
		return
	var dlp := m.mod.debate_lp
	var e := m.estado
	var h0 := e.calcular_huella()
	var n0 := e.entradas.size()
	_check(String(dlp.decidir("abrir", "neutro", "manual").get("razon", "")) == "lp_fuera_de_plazo", "en marzo no se ingresa")
	_check(String(dlp.decidir("votar").get("razon", "")) == "lpd_sin_debate", "sin debate no se vota")
	_check(not e.extra.has("lpd") and e.calcular_huella() == h0 and e.entradas.size() == n0, "los rechazos no cambian nada ni crean la clave")
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var tope := 80
	while tope > 0 and e.etapa == "gobierno" and not m.mod.ley_presupuestos.pendiente():
		tope -= 1
		Bots.jugar_turno(m, "codicioso", rng)
		m.terminar_turno()
	_check(m.mod.ley_presupuestos.pendiente(), "se abre el plazo")
	# Modos de reparto: suman 100; automático sigue la orientación; recomendaciones no bajan de la base fuera del resto.
	for o in ["expansivo", "neutro", "austero"]:
		for modo in ["recomendado", "automatico", "manual"]:
			_check(_suma(dlp.reparto_de(modo, o)) == 100, "%s/%s suma 100" % [o, modo])
	_check(dlp.reparto_de("automatico", "expansivo") == c["automatico"]["expansivo"], "automático = tabla de la orientación")
	var rec := dlp.reparto_de("recomendado", "neutro")
	for id in c["orden"]:
		if String(id) != "resto":
			_check(int(rec[id]) >= int(c["partidas"][id]["base"]), "recomendación de %s no baja de la base" % id)
	h0 = e.calcular_huella()
	_check(String(dlp.decidir("abrir", "neutro", "raro").get("razon", "")) == "lpd_modo_invalido", "modo inexistente")
	_check(String(dlp.decidir("abrir", "derroche", "manual").get("razon", "")) == "lp_orientacion_invalida", "orientación inexistente")
	_check(String(dlp.decidir("mover", "salud", "resto").get("razon", "")) == "lpd_sin_debate", "sin debate no se mueve")
	_check(e.calcular_huella() == h0 and not e.extra.has("lpd"), "rechazos sin cambios")
	var g0 := _guardado(m, datos)
	# Debate manual: mover, mínimos, demanda, ceder una vez por semana, bloqueo del atajo y votación.
	var a := Partida.reproducir(datos, g0)
	var da := a.mod.debate_lp
	_check(bool(da.decidir("abrir", "neutro", "manual")["ok"]) and not da.actual().is_empty(), "se ingresa el proyecto")
	_check(String(a.mod.ley_presupuestos.presentar("neutro").get("razon", "")) == "lp_en_debate", "con debate abierto no se presenta sin debate")
	_check(String(da.decidir("abrir", "neutro", "manual").get("razon", "")) == "lp_en_debate", "no se ingresa dos veces")
	for _i in range(4):
		_check(bool(da.decidir("mover", "salud", "resto")["ok"]), "mover del resto a salud")
	_check(int(da.actual()["reparto"]["salud"]) == int(c["partidas"]["salud"]["base"]) + 4 * int(c["paso"]) and _suma(da.actual()["reparto"]) == 100, "salud sube y el total sigue en 100")
	var hh := a.estado.calcular_huella()
	_check(String(da.decidir("mover", "salud", "resto").get("razon", "")) == "lpd_partida_al_minimo", "el resto llegó al mínimo")
	_check(String(da.decidir("mover", "salud", "salud").get("razon", "")) == "lpd_partida_invalida" and String(da.decidir("mover", "x", "obras").get("razon", "")) == "lpd_partida_invalida", "partidas inválidas")
	_check(a.estado.calcular_huella() == hh, "rechazos del debate sin cambios")
	var d := da.demanda_pendiente()
	_check(not d.is_empty() and String(d["texto"]).length() > 10 and not String(d["texto"]).contains("%s") and d == da.demanda(int(a.mod.ley_presupuestos.ventana()["anio"]), a.eventos.semana_abs()), "hay demanda semanal determinista")
	var ap0 := float(da.actual()["apoyo"])
	_check(bool(da.decidir("ceder")["ok"]), "ceder")
	_check(is_equal_approx(float(da.actual()["apoyo"]), clampf(ap0 + float(d["ceder"]["apoyo"]), float(c["apoyo_min"]), float(c["apoyo_max"]))), "ceder mueve el apoyo según la demanda")
	_check(String(da.decidir("mantener").get("razon", "")) == "lpd_sin_demanda", "una respuesta por semana")
	var g1 := _guardado(a, datos)
	var a2 := Partida.reproducir(datos, g1)
	_check(ValidarGuardado.guardado_valido(g1) and a2 != null and a2.estado.calcular_huella() == a.estado.calcular_huella(), "replay idéntico en pleno debate")
	LiberarMotor.liberar(a2)
	var res := da.decidir("votar")
	_check(bool(res["ok"]) and int(res["anio"]) == 2026 and bool(da.registro(2026)["votada"]) and a.mod.ley_presupuestos.registro(2026).get("orientacion", "") == "neutro", "la votación cierra el debate y deja la ley")
	_check(not a.mod.ley_presupuestos.pendiente() and da.actual().is_empty(), "ya no hay plazo pendiente")
	# Efecto del reparto: misma votación, salud reforzada sube la aprobación frente al reparto base.
	var b := Partida.reproducir(datos, g0)
	b.mod.debate_lp.decidir("abrir", "neutro", "manual")
	var x := Partida.reproducir(datos, g0)
	x.mod.debate_lp.decidir("abrir", "neutro", "manual")
	for _i in range(3):
		x.mod.debate_lp.decidir("mover", "salud", "resto")
	b.mod.debate_lp.decidir("votar")
	x.mod.debate_lp.decidir("votar")
	_check(x.estado.ind("aprobacion") > b.estado.ind("aprobacion"), "más salud, más aprobación (%.2f vs %.2f)" % [x.estado.ind("aprobacion"), b.estado.ind("aprobacion")])
	LiberarMotor.liberar(b)
	LiberarMotor.liberar(x)
	# Sin pedir la votación: el Congreso vota solo en la última semana del plazo.
	var s := Partida.reproducir(datos, g0)
	s.mod.debate_lp.decidir("abrir", "austero", "recomendado")
	tope = 15
	while tope > 0 and s.mod.debate_lp.abierto(2026):
		tope -= 1
		s.terminar_turno()
	_check(not s.mod.debate_lp.abierto(2026) and s.mod.ley_presupuestos.registro(2026).get("orientacion", "") == "austero", "votación automática al final del plazo")
	var g2 := _guardado(s, datos)
	var s2 := Partida.reproducir(datos, g2)
	_check(s2.estado.calcular_huella() == s.estado.calcular_huella(), "replay idéntico tras la votación automática")
	LiberarMotor.liberar(s2)
	LiberarMotor.liberar(s)
	# Interfaz: marcar orientación, ingresar con relleno automático, mover con «+», responder y pedir la votación.
	var u := Partida.reproducir(datos, g0)
	var avisos: Array[String] = []
	var sec := SeccionLeyPresupuestos.crear(u, func(t: String) -> void: avisos.append(t), func() -> void: pass)
	(sec.find_child("Orientacion_expansivo", true, false) as Button).pressed.emit()
	sec.free()
	sec = SeccionLeyPresupuestos.crear(u, func(t: String) -> void: avisos.append(t), func() -> void: pass)
	(sec.find_child("Modo_automatico", true, false) as Button).pressed.emit()
	sec.free()
	_check(u.mod.debate_lp.registro(2026).get("orientacion", "") == "expansivo" and u.mod.debate_lp.registro(2026).get("modo", "") == "automatico", "la sección ingresa con la orientación marcada y el modo")
	sec = SeccionLeyPresupuestos.crear(u, func(t: String) -> void: avisos.append(t), func() -> void: pass)
	_check(sec.find_child("Partida_salud", true, false) != null and sec.find_child("PedirVotacion", true, false) != null and sec.find_child("Demanda_ceder", true, false) != null, "debate visible: partidas, demanda y votación")
	var antes := int(u.mod.debate_lp.actual()["reparto"]["obras"])
	(sec.find_child("Partida_obras", true, false).find_child("Mas", true, false) as Button).pressed.emit()
	_check(int(u.mod.debate_lp.actual()["reparto"]["obras"]) == antes + int(c["paso"]), "«+» sube la partida")
	(sec.find_child("Demanda_mantener", true, false) as Button).pressed.emit()
	(sec.find_child("PedirVotacion", true, false) as Button).pressed.emit()
	sec.free()
	_check(not u.mod.ley_presupuestos.registro(2026).is_empty() and avisos.size() == 4, "votación desde la interfaz (%d avisos)" % avisos.size())
	LiberarMotor.liberar(u)
	LiberarMotor.liberar(a)
	LiberarMotor.liberar(m)
	print("test_debate_presupuestos: %s (%d fallos)" % ["OK" if _fallos == 0 else "FALLÓ", _fallos])
	quit(1 if _fallos > 0 else 0)
