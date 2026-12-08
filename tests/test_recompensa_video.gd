extends SceneTree
## D30 (docs/DECISIONES.md §CK): recompensa voluntaria por video. Apagada por defecto; encendida, suma aprobación con tope por semana y por
## periodo, no cambia nada al rechazarse, queda en el guardado y se reproduce idéntica.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO RECOMPENSA: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["recompensa_video"]
	_check(not bool(cfg["activo"]), "en los datos publicados la recompensa está apagada (se enciende con un proveedor real de anuncios)")
	_check(float(cfg["delta_aprobacion"]) > 0.0 and float(cfg["delta_aprobacion"]) <= 1.0 and int(cfg["max_por_semana"]) >= 1, "cifras razonables: empujón pequeño y al menos una por semana")
	var maximo := float(cfg["delta_aprobacion"]) * float(cfg["max_por_periodo"]["gobierno"])
	_check(maximo <= 10.0, "todo un mandato de videos suma a lo más 10 puntos de aprobación (%.1f)" % maximo)
	# 1) Apagada: se rechaza y no cambia nada.
	var m := AyudaV2.gobierno(datos, 41, [])
	var huella := m.estado.calcular_huella()
	var n_ent := m.estado.entradas.size()
	var r: Dictionary = m.recompensa.cobrar()
	_check(not bool(r["ok"]) and String(r["razon"]) == "recompensa_apagada" and m.estado.calcular_huella() == huella and m.estado.entradas.size() == n_ent, "apagada: rechazo sin tocar el estado")
	_check(not bool(m.recompensa.estado()["activa"]) and not bool(m.recompensa.estado()["ok"]), "apagada: la interfaz la ve inactiva")
	m.cerrar()
	# 2) Encendida (copia de los datos): suma, respeta topes y no cambia nada al rechazar.
	var d2: Dictionary = datos.duplicate(true)
	d2["leyes"]["recompensa_video"]["activo"] = true
	var delta := float(cfg["delta_aprobacion"])
	var por_sem := int(cfg["max_por_semana"])
	m = AyudaV2.gobierno(d2, 41, [])
	for id_r in m.estado.aprobacion_regional.keys():  # todas las regiones lejos de 100 y de su piso: así el cambio es exactamente el anunciado
		m.estado.aprobacion_regional[id_r] = 50.0
	m.estado.indicadores["aprobacion"] = 50.0
	var antes := m.estado.ind("aprobacion")
	for i in range(por_sem):
		r = m.recompensa.cobrar()
		_check(bool(r["ok"]), "encendida: la recompensa %d de la semana se cobra" % (i + 1))
	var sube := m.estado.ind("aprobacion") - antes
	_check(absf(sube - delta * por_sem) < 0.001, "la aprobación sube exactamente lo anunciado (%.3f de %.3f)" % [sube, delta * por_sem])
	_check(is_equal_approx(float(m.recompensa.estado()["delta"]), delta), "la interfaz anuncia la misma cifra")
	_check(m.estado.entradas.back()["tipo"] == "recompensa", "queda como entrada del guardado")
	huella = m.estado.calcular_huella()
	r = m.recompensa.cobrar()
	_check(not bool(r["ok"]) and String(r["razon"]) == "recompensa_tope_semana" and m.estado.calcular_huella() == huella, "tope semanal: rechazo sin tocar el estado")
	_check(int(m.recompensa.estado()["restantes_semana"]) == 0 and int(m.recompensa.estado()["restantes_periodo"]) == int(cfg["max_por_periodo"]["gobierno"]) - por_sem, "la interfaz ve lo que queda")
	m.terminar_turno()
	_check(bool(m.recompensa.verificar()["ok"]), "a la semana siguiente vuelve a estar disponible")
	var tope := int(cfg["max_por_periodo"]["gobierno"])
	var cobradas := por_sem
	var semanas := 0
	while cobradas < tope and m.estado.etapa == "gobierno" and semanas < 200:
		if bool(m.recompensa.cobrar()["ok"]):
			cobradas += 1
		else:
			m.terminar_turno()
			semanas += 1
	_check(cobradas == tope, "se llega al tope del periodo (%d de %d)" % [cobradas, tope])
	if m.estado.etapa == "gobierno":
		m.terminar_turno()
		r = m.recompensa.cobrar()
		_check(not bool(r["ok"]) and String(r["razon"]) == "recompensa_tope_periodo", "tope del periodo: ni en una semana nueva (%s)" % str(r.get("razon", "")))
	# 2b) Aprobación en el máximo: no se gasta un video por nada. Instantánea: conserva las recompensas.
	var m3 := AyudaV2.gobierno(d2, 43, [])
	_check(bool(m3.recompensa.cobrar()["ok"]), "partida auxiliar: primer cobro")
	for id in m3.estado.aprobacion_regional.keys():
		m3.estado.aprobacion_regional[id] = 100.0
	m3.estado.indicadores["aprobacion"] = 100.0
	m3.terminar_turno()
	if m3.estado.ind("aprobacion") >= 100.0:
		_check(String(m3.recompensa.verificar().get("razon", "")) == "recompensa_sin_efecto", "con la aprobación en 100 se rechaza sin gastar el uso")
	m3.cerrar()
	# 3) Etapa sin recompensa.
	m.estado.etapa = "oposicion"
	_check(String(m.recompensa.verificar().get("razon", "")) == "recompensa_fuera_de_etapa", "en oposición no se ofrece")
	m.cerrar()
	# 4) Guardado: una partida con recompensas se reproduce idéntica y el guardado pasa la validación.
	var resp: Array[Dictionary] = []
	for p in d2["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Partido Prueba", "PRU", "metropolitana", resp, d2["ideologia"])
	var a := Partida.crear(d2, 77, partido)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for s in range(6):
		_check(bool(a.recompensa.cobrar()["ok"]) == (s < int(cfg["max_por_periodo"]["campana"])), "campaña, semana %d: se cobra solo hasta el tope de campaña" % (s + 1))
		Bots.jugar_turno(a, "codicioso", rng)
		a.terminar_turno()
	for s in range(2):  # hasta el final de la campaña
		Bots.jugar_turno(a, "codicioso", rng)
		a.terminar_turno()
	_check(a.estado.eleccion_pendiente(int(d2["leyes"]["hemiciclo"]["semanas_campana"])), "la campaña terminó y la elección está pendiente")
	var r_pend: Dictionary = a.recompensa.cobrar()
	_check(not bool(r_pend["ok"]), "con la elección pendiente no se puede cobrar (%s)" % str(r_pend.get("razon", "")))
	var guardado: Dictionary = JSON.parse_string(a.estado.exportar_json(""))
	_check(ValidarGuardado.guardado_valido(guardado), "el guardado con recompensas pasa ValidarGuardado")
	_check(int(guardado["version"]) == ValidarGuardado.VERSION and ValidarGuardado.VERSION >= 5, "el guardado lleva la versión nueva (%d)" % int(guardado["version"]))
	var b := Partida.reproducir(d2, guardado)
	_check(b != null and b.estado.calcular_huella() == a.estado.calcular_huella(), "reproducir el guardado da la misma huella")
	if b != null:
		b.cerrar()
	# 3) §DT (8-dic-2026): solo aprobación y cosméticos. Los cosméticos se desbloquean por videos de toda la carrera y no tocan
	# ningún otro indicador; en Windows no se ofrece aunque esté encendida.
	_check(not a.recompensa.activa_en("Windows") and a.recompensa.activa_en("Android"), "encendida: se ofrece en Android y no en Windows")
	var mc := AyudaV2.gobierno(d2, 47, [])
	var primero: Dictionary = (cfg["cosmeticos"] as Array)[0]
	var nuevos: Array = []
	var vistos := 0
	while vistos < int(primero["videos"]) and mc.estado.etapa == "gobierno":
		var ind0: Dictionary = mc.estado.indicadores.duplicate()
		var rc: Dictionary = mc.recompensa.cobrar()
		if bool(rc["ok"]):
			vistos += 1
			nuevos.append_array(rc["cosmeticos_nuevos"])
			for ind in ["capital", "cohesion", "fiscal"]:
				_check(mc.estado.ind(ind) == float(ind0[ind]), "el video no toca %s" % ind)
		else:
			mc.terminar_turno()
	_check(mc.recompensa.historico() == vistos and nuevos == [String(primero["id"])], "al llegar a %d videos se desbloquea «%s» (%s)" % [int(primero["videos"]), String(primero["id"]), str(nuevos)])
	_check(bool(mc.recompensa.cosmeticos()[0]["desbloqueado"]) and not bool(mc.recompensa.cosmeticos().back()["desbloqueado"]), "solo el primer cosmético queda desbloqueado")
	mc.cerrar()
	a.cerrar()
	print("RECOMPENSA: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
