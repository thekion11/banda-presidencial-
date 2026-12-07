extends SceneTree
## Prueba del dueño del 7-dic-2026: «cuando el fiscal llega a 0 nos sigue permitiendo usar cartas con fisco y eso está mal».
## Legal -> Presupuesto: una carta (o ley de la agenda, o variante del Comité) que pide más fiscal del que hay se rechaza en el motor con
## razón `fiscal_insuficiente` y el Corrector (cuánto hay, cuánto pide, qué hacer); no gasta movimientos, no sale de la mano, no registra
## entrada (el replay no cambia). Con caja suficiente se juega igual que antes; las cartas sin costo fiscal o que recaudan se juegan con 0.

var _fallos: int = 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		print("FALLO FISCAL: ", msg)


func _gobierno(datos: Dictionary) -> MotorTurno:
	for semilla in range(1, 12):
		var rng := RandomNumberGenerator.new()
		rng.seed = semilla * 31 + 7
		var resp: Array[Dictionary] = []
		for p in datos["ideologia"]["preguntas"]:
			resp.append(p["opciones"][rng.randi_range(0, 2)])
		var partido := GeneradorPartido.construir_partido("Partido Prueba", "PRU", "metropolitana", resp, datos["ideologia"])
		partido["dificultad"] = "facil"
		var m := Partida.crear(datos, semilla, partido)
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			return m
	return null


func _carta(m: MotorTurno, con_costo: bool) -> Dictionary:
	## Una carta sin ley, obra, requisitos de fiscal ni propuesta: con costo fiscal (con_costo) o sin ningún efecto fiscal negativo.
	for c in m._cartas_por_id.values():
		if c["requisitos"]["ley"] != null or c.has("obra") or c.get("abre_propuesta_comite", null) != null or c.has("riesgo"):
			continue
		var cf := MotorLegal.costo_fiscal(c["efectos"])
		if (cf > 0.0) == con_costo and m.estado.cartas_ejecutadas.get(String(c["id"]), false) == false:
			return c
	return {}


func _init() -> void:
	var datos := Datos.cargar_todo()
	# costo_fiscal: suma de deltas negativos de fiscal; positivos y otros indicadores no cuentan
	_check(is_equal_approx(MotorLegal.costo_fiscal([{"ind": "fiscal", "delta": -2.0}, {"ind": "fiscal", "delta": 0.5}, {"ind": "aprobacion", "delta": -3.0}]), 2.0), "costo_fiscal suma solo lo que gasta")
	_check(MotorLegal.costo_fiscal([]) == 0.0 and MotorLegal.costo_fiscal([{"ind": "fiscal", "delta": 1.0}]) == 0.0, "sin gasto fiscal el costo es 0")
	var m := _gobierno(datos)
	_check(m != null, "se llegó al gobierno")
	if m == null:
		quit(1)
		return
	var est := m.estado
	var cara := _carta(m, true)
	var gratis := _carta(m, false)
	_check(not cara.is_empty() and not gratis.is_empty(), "hay cartas con y sin costo fiscal")
	var costo := MotorLegal.costo_fiscal(cara["efectos"])
	est.pa_actual = 10
	# 1) caja en 0: rechazo con el Corrector, sin efectos
	est.indicadores["fiscal"] = 0.0
	est.mano.push_front(cara.duplicate(true))
	var n_ent := est.entradas.size()
	var huella := est.calcular_huella()
	var v := m.cartas.vista_carta(0)
	_check(not bool(v["fiscal_ok"]), "la vista de la carta avisa que no alcanza la caja")
	var r := m.jugar_carta(0)
	_check(not bool(r["ok"]) and String(r["razon"]) == "fiscal_insuficiente", "con fiscal 0 la carta con costo fiscal se rechaza (%s)" % str(r))
	_check(r.has("corrector") and String(r["corrector"].get("mensaje", "")) != "" and String(r.get("alternativa", "")) != "", "el rechazo trae el Corrector con mensaje y alternativa")
	_check(is_equal_approx(float(r.get("costo_fiscal", -1.0)), costo) and float(r.get("fiscal", -1.0)) == 0.0, "el rechazo dice cuánto pide y cuánto hay")
	_check(est.pa_actual == 10 and String(est.mano[0]["id"]) == String(cara["id"]) and est.entradas.size() == n_ent and est.calcular_huella() == huella, "el rechazo no gasta movimientos, no saca la carta ni registra entrada")
	var txt := Razones.texto(r)
	_check(txt.contains("caja fiscal") and txt.contains("0 puntos") and not txt.begins_with("No se pudo"), "la interfaz explica el rechazo (%s)" % txt)
	_check(Razones.TEXTOS.has("fiscal_insuficiente"), "razones.gd tiene texto para fiscal_insuficiente")
	# 2) delegar tampoco la salta
	var mid := ""
	for k in est.gabinete:
		mid = String(k)
		break
	if mid != "":
		var rd := m.cartas.jugar_carta(0, mid, "", true)
		_check(not bool(rd["ok"]) and String(rd.get("razon", "")) in ["fiscal_insuficiente", "limite_delegaciones"], "delegar no se salta la caja (%s)" % str(rd.get("razon", "")))
	# 3) bordes: con justo lo que pide se juega entera; con menos, el Corrector juega la versión viable (lo que la caja paga);
	#    bajo el mínimo viable (ratio_obra_min) se rechaza; una ley no se juega a escala
	var minimo := float(datos["leyes"]["dinamica"]["ratio_obra_min"])
	est.indicadores["fiscal"] = costo * minimo * 0.5
	_check(String(m.jugar_carta(0).get("razon", "")) == "fiscal_insuficiente", "bajo el mínimo viable se rechaza")
	est.indicadores["fiscal"] = costo * 0.5
	var vv := m.jugar_carta(0)
	_check(bool(vv["ok"]) and is_equal_approx(float(vv.get("version_viable", 0.0)), 0.5), "con la mitad de la caja se juega la versión viable al 50 %% (%s)" % str(vv.get("razon", "")))
	_check(est.ind("fiscal") < costo * 0.5, "la versión viable gastó la caja")
	est.pa_actual = 10
	est.indicadores["fiscal"] = costo
	var c2 := _carta(m, true)
	est.mano.push_front(c2.duplicate(true))
	est.indicadores["fiscal"] = MotorLegal.costo_fiscal(c2["efectos"])
	var ok := m.jugar_carta(0)
	_check(bool(ok["ok"]) and not ok.has("version_viable"), "con exactamente lo que pide se juega entera (%s)" % str(ok.get("razon", "")))
	# 4) carta sin costo fiscal: se juega con la caja en 0
	est.indicadores["fiscal"] = 0.0
	est.pa_actual = 10
	est.mano.push_front(gratis.duplicate(true))
	var rg := m.jugar_carta(0)
	_check(bool(rg["ok"]), "una carta sin costo fiscal se juega con la caja en 0 (%s)" % str(rg.get("razon", "")))
	# 5) agenda legislativa: una ley con costo fiscal tampoco se presenta sin caja
	est.indicadores["fiscal"] = 0.0
	est.indicadores["capital"] = 100.0
	var presentada := false
	for e in m.agenda.agenda_catalogo():
		var c: Dictionary = m._cartas_por_id[String(e["carta_id"])]
		if MotorLegal.costo_fiscal(c["efectos"]) > 0.0:
			var n0 := est.entradas.size()
			var ra := m.agenda.presentar(String(e["carta_id"]), "simple")
			if String(ra.get("razon", "")) == "fiscal_insuficiente":
				_check(est.entradas.size() == n0 and String(ra.get("mensaje", "")) != "", "la ley rechazada por caja no registra entrada y trae el Corrector")
				presentada = true
				break
			_check(not bool(ra["ok"]), "una ley con costo fiscal no se presenta con la caja en 0 (%s)" % str(ra))
	_check(presentada, "una ley con costo fiscal de la agenda se rechazó por la caja")
	# 6) Comité: la variante A del metro (fiscal −5) no se aprueba con 2 de caja; la B (−2) sí
	est.propuestas_abiertas.append("prop_metro_suroriente")
	est.indicadores["fiscal"] = 2.0
	est.pa_actual = 10
	var rp := m.cartas.aprobar_propuesta("prop_metro_suroriente", "A")
	_check(String(rp.get("razon", "")) == "fiscal_insuficiente" and est.propuestas_abiertas.has("prop_metro_suroriente"), "la variante cara del Comité se rechaza sin caja (%s)" % str(rp.get("razon", "")))
	var rb := m.cartas.aprobar_propuesta("prop_metro_suroriente", "B")
	_check(bool(rb.get("ok", false)), "la variante que la caja cubre se aprueba (%s)" % str(rb.get("razon", "")))
	# 7) campaña: el fiscal no limita las promesas (no hay caja de gobierno)
	print("test_fiscal_insuficiente: ", "OK" if _fallos == 0 else "FALLO")
	quit(0 if _fallos == 0 else 1)
