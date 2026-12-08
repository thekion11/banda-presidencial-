extends SceneTree
## Partido estructurado (etapa 5 de docs/DISENO_CONGRESO_ELECCION.md, §EB): directiva una vez, cabezas de lista con tope de rostros,
## militancia que crece, bono de voto en las listas, aporte por voto tras la elección, entrada «partido_org» y replay idéntico.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO PARTIDO: ", msg)


func _partido(datos: Dictionary, previa: bool) -> Dictionary:
	var resp: Array[Dictionary] = []
	for p in datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var p := GeneradorPartido.construir_partido_afiliado("propio", {}, "S", "SSS", "metropolitana", resp, datos["ideologia"], datos["leyes"]["afiliacion"])
	if previa:
		p["previa"] = true
	return p


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["partido_estructura"]
	_check(bool(cfg["cifras_ilustrativas"]), "cifras rotuladas")
	var sin := Partida.crear(datos, 31, _partido(datos, false))
	_check(not sin.mod.partido.activa() and sin.mod.partido.bono("maule") == 0.0, "sin etapa previa no hay estructura")
	sin.cerrar()
	var m := Partida.crear(datos, 31, _partido(datos, true))
	var po := m.mod.partido
	var pv := m.mod.previa
	_check(po.activa() and po.militantes() == int(cfg["militancia_inicial"]), "militancia inicial")
	_check(String(po.actuar("figura", "maule", "local").get("razon", "")) == "sin_lista", "sin lista no hay cabeza de lista")
	_check(String(po.actuar("directiva", "", "nada").get("razon", "")) == "opcion_invalida", "directiva inválida")
	var coh := m.estado.ind("cohesion")
	_check(bool(po.actuar("directiva", "", "territorial")["ok"]) and String(po.actuar("directiva", "", "tecnica").get("razon", "")) == "directiva_elegida", "directiva una sola vez")
	_check(is_equal_approx(m.estado.ind("cohesion"), coh + float(cfg["directivas"]["territorial"]["cohesion"])), "efecto de la directiva en cohesión")
	pv.inscribir_todas()
	var b0 := pv.bono("maule")
	_check(bool(po.actuar("figura", "maule", "local")["ok"]) and is_equal_approx(pv.bono("maule"), b0 + float(cfg["figuras"]["local"]["bono_voto"])), "la figura suma voto a la lista")
	var regs := pv.regiones()
	var n := 0
	for r in regs:
		if n < int(cfg["max_rostros_nacionales"]) and bool(po.actuar("figura", String(r), "nacional").get("ok", false)):
			n += 1
	_check(n == int(cfg["max_rostros_nacionales"]) and String(po.actuar("figura", String(regs[regs.size() - 1]), "nacional").get("razon", "")) == "rostros_agotados", "tope de rostros nacionales")
	var mil := po.militantes()
	m.terminar_turno()
	_check(po.militantes() > mil, "la militancia crece cada semana")
	var tope := 40
	while tope > 0 and m.estado.etapa == "previa":
		tope -= 1
		m.terminar_turno()
	_check(String(po.actuar("figura", "maule", "dirigente").get("razon", "")) == "fuera_de_previa", "en campaña ya no se cambia")
	tope = 40
	while tope > 0 and not m.estado.eleccion_pendiente(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
		tope -= 1
		m.terminar_turno()
	var cap := m.estado.ind("capital")
	var res := m.resolver_eleccion_presidencial()
	if bool(res["electo"]) or bool(res["balotaje"]):
		m.iniciar_turno()  # como Partida.reproducir y la interfaz
	var f := float(po.vista()["fondos"])
	_check(f > 0.0 and f <= float(cfg["tope_fondos_capital"]), "aporte por voto cobrado una vez (%s)" % f)
	_check(is_equal_approx(po.cobrar_fondos(m.estado.extra.get("congreso", {})), 0.0), "no se cobra dos veces")
	var g := m.estado.exportar_guardado()
	var rep := Partida.reproducir(datos, JSON.parse_string(JSON.stringify(g)))
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "replay idéntico")
	if rep != null:
		rep.cerrar()
	m.cerrar()
	_check(cap >= 0.0 and not ValidarGuardado.entrada_valida({"tipo": "partido_org", "accion": "figura", "region": "maule"}), "entrada «partido_org» sin valor no es válida")
	print("test_partido_estructura: ", "OK" if _fallos == 0 else "%d FALLOS" % _fallos)
	quit(1 if _fallos > 0 else 0)
