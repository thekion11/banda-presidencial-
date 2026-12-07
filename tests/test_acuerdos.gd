extends SceneTree
## V3-13, V3-14 y P07-08: acuerdos comerciales. Catálogo real con fuente e inventados rotulados; lo inválido se rechaza sin cambiar la
## huella; negociar dura semanas y termina en ratificación del Congreso; modernizar un capítulo; la relación sube la probabilidad; un
## país propone y se acepta o rechaza (rechazar baja la relación); los acuerdos nuevos empujan inversión y crecimiento; replay idéntico.

var _fallos := 0
var _rng := RandomNumberGenerator.new()


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _fondos(m: MotorTurno) -> void:
	## Movimientos y capital con la consola de trucos (queda en el guardado, así el replay es el mismo).
	m.mod.trucos.aplicar("movimientos", 4.0)
	m.mod.trucos.aplicar("capital", 10.0)


func _semana(m: MotorTurno) -> void:
	## Una semana jugada por el bot (para que el gobierno no caiga en crisis) y cerrada.
	Bots.jugar_turno(m, "codicioso", _rng)
	m.terminar_turno()


func _init() -> void:
	var datos := Datos.cargar_todo()
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var m: MotorTurno = null
	var rng := RandomNumberGenerator.new()
	for sd in range(6150, 6170):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Acu", "ACU", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var ac: MotorAcuerdos = m.mod.acuerdos
	var cfg: Dictionary = datos["leyes"]["acuerdos"]
	var reales := 0
	for a in datos["acuerdos"]["lista"]:
		if bool(a["real"]):
			reales += 1
			_check(String(a["fuente"]) != "" and bool(a["vigente"]), "%s es real, vigente y con fuente" % a["id"])
		else:
			_check(String(a["rotulo"]) == "inventado" and not bool(a["vigente"]), "%s va rotulado inventado" % a["id"])
	_check(reales >= 30, "están los acuerdos vigentes reales de SUBREI")
	_check(ac.vigente("china") and not ac.vigente("tlc_filipinas"), "los reales están vigentes y los inventados no")
	_check(ac.efecto_semanal()["inversion"] == 0.0, "los vigentes de partida no empujan la economía (ya están en la inicial)")
	_fondos(m)
	var h0 := m.estado.calcular_huella()
	for r in [ac.negociar("no_existe"), ac.negociar("china"), ac.modernizar("tlc_filipinas", "digital"), ac.modernizar("china", "no_existe"), ac.responder(true) if ac.propuesta().is_empty() else {"ok": false, "razon": "acuerdo_invalido"}]:
		_check(not bool(r["ok"]) and Razones.TEXTOS.has(String(r["razon"])), "rechazo con razón con texto (%s)" % r.get("razon", ""))
	_check(m.estado.calcular_huella() == h0, "lo inválido se rechaza sin cambiar la huella")
	# La relación sube la probabilidad.
	var p0 := ac.prob_exito("tlc_filipinas")
	m.mod.mundo.sumar_relacion("PHL", 20.0)
	_check(ac.prob_exito("tlc_filipinas") > p0, "con mejor relación la probabilidad sube")
	m.mod.mundo.sumar_relacion("PHL", -20.0)
	# Negociar → semanas → ratificación.
	var pa := m.estado.pa_actual
	var r := ac.negociar("tlc_filipinas")
	_check(bool(r["ok"]) and m.estado.pa_actual == pa - int(cfg["costo_movimientos"]), "negociar cuesta movimientos")
	_check(String(ac.negociar("cepa_india").get("razon", "")) == "acuerdo_negociando", "una negociación a la vez")
	var cierre := {}
	for _s in range(int(cfg["semanas_negociacion"]) + 2):
		_semana(m)
		for a in m.estado.registro_acciones:
			if String(a["tipo"]) == "acuerdo_cierre":
				cierre = a["detalle"]
		if not cierre.is_empty():
			break
	_check(not cierre.is_empty() and ac.negociacion().is_empty(), "la negociación termina tras sus semanas")
	_check(ac.vigente("tlc_filipinas") == bool(cierre.get("ratificado", false)), "vigente solo si el Congreso lo ratificó")
	if ac.vigente("tlc_filipinas"):
		_check(ac.efecto_semanal()["inversion"] > 0.0, "un acuerdo nuevo empuja la inversión")
	# Modernizar un capítulo de un vigente.
	_fondos(m)
	_check(bool(ac.modernizar("china", "digital")["ok"]) and String(ac.negociacion()["cap"]) == "digital", "modernizar abre la negociación del capítulo")
	for _s in range(int(cfg["semanas_modernizacion"]) + 1):
		_semana(m)
	_check(ac.negociacion().is_empty(), "la modernización termina")
	# Propuestas de países (P07-08).
	var pr := {}
	for _s in range(int(cfg["propuestas"]["cada_semanas"]) + 1):
		pr = ac.propuesta()
		if not pr.is_empty():
			break
		_semana(m)
	_check(not pr.is_empty(), "llega una propuesta dentro de la ventana")
	if not pr.is_empty():
		var iso := String(pr["iso"])
		var rel := m.mod.mundo.relacion(iso)
		_check(bool(ac.responder(false)["ok"]) and m.mod.mundo.relacion(iso) < rel, "rechazar baja la relación")
		_check(ac.propuesta().is_empty(), "la propuesta rechazada ya no está abierta")
	pr = {}
	for _s in range(int(cfg["propuestas"]["cada_semanas"]) + 1):
		_semana(m)
		pr = ac.propuesta()
		if not pr.is_empty():
			break
	_fondos(m)
	if not pr.is_empty() and ac.negociacion().is_empty():
		_check(bool(ac.responder(true)["ok"]) and String(ac.negociacion()["id"]) == String(pr["id"]), "aceptar empieza la negociación")
	else:
		_check(false, "llega una segunda propuesta para aceptar")
	_semana(m)
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "el replay con acuerdos es idéntico")
	if _fallos == 0:
		print("PRUEBA DE ACUERDOS SUPERADA")
	quit(1 if _fallos > 0 else 0)
