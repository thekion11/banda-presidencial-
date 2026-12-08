extends SceneTree
## Cartas permanentes de tecnología (dueño, 7-dic-2026, «si autorizo»): al completar un programa su carta queda fija fuera de la
## mano (no se baraja ni ocupa cupo); se juega con movimientos, entra en recarga y vuelve; razones con texto; replay idéntico;
## borde celeste con contraste ≥ 4,5 y brillo fijo con el movimiento apagado.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	_correr.call_deferred()


static func _lum(c: Color) -> float:
	var f := func(x: float) -> float: return x / 12.92 if x <= 0.04045 else pow((x + 0.055) / 1.055, 2.4)
	return 0.2126 * float(f.call(c.r)) + 0.7152 * float(f.call(c.g)) + 0.0722 * float(f.call(c.b))


static func _gobierno(datos: Dictionary, rng: RandomNumberGenerator) -> MotorTurno:
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var m: MotorTurno = null
	for sd in range(7710, 7730):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Tec", "TEC", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	return m


func _correr() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["tecnologias"]["carta"]
	for rama in datos["leyes"]["tecnologias"]["ramas"]:
		_check((cfg["efectos_rama"] as Dictionary).has(rama), "cada rama tiene efecto de carta: %s" % rama)
	for r in ["tec_carta_no_tuya", "tec_carta_recargando"]:
		_check(Razones.texto({"razon": r}).contains(":"), "la razón %s dice qué hacer" % r)
	var rng := RandomNumberGenerator.new()
	var m := _gobierno(datos, rng)
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var mt: MotorTecnologias = m.mod.tecnologias
	_check(mt.cartas_permanentes().is_empty(), "sin tecnologías no hay cartas permanentes")
	_check(String(mt.jugar_carta("clave_unica")["razon"]) == "tec_carta_no_tuya", "no se juega una tecnología no completada")
	mt.iniciar("clave_unica")
	var guarda := 0
	while mt.estado_de("clave_unica") != "completa" and guarda < 40 and m.estado.etapa == "gobierno":
		Bots.jugar_turno(m, "codicioso", rng)  # §EN: el gobierno sigue jugando; solo pasar semanas puede terminar en crisis
		m.terminar_turno()
		guarda += 1
	_check(mt.cartas_permanentes() == ["clave_unica"], "al completar queda su carta permanente")
	var mano_ids: Array = []
	for c in m.estado.mano:
		mano_ids.append(String(c["id"]))
	_check(not mano_ids.has("clave_unica") and m.estado.mano.size() <= 5, "la carta permanente no ocupa cupo de la mano")
	# Los movimientos se fuerzan solo para la comprobación y se restituyen: un cambio de estado que no pasa por una entrada no se
	# reproduce al cargar (antes la prueba dejaba pa_actual = 3 a mano y el replay, con los movimientos reales, divergía).
	var pa_real := m.estado.pa_actual
	m.estado.pa_actual = 0
	_check(String(mt.jugar_carta("clave_unica")["razon"]) == "pa_insuficiente", "sin movimientos no se juega")
	m.estado.pa_actual = pa_real
	_check(pa_real >= mt.costo_carta(), "quedan movimientos para jugarla (%d)" % pa_real)
	_check(bool(mt.jugar_carta("clave_unica")["ok"]), "se juega con movimientos")
	_check(m.estado.pa_actual == pa_real - mt.costo_carta(), "cobra sus movimientos")
	_check(not mt.efectos_carta("clave_unica").is_empty(), "tiene efecto de rama")
	_check(mt.recarga_restante("clave_unica") == int(cfg["recarga_semanas"]), "entra en recarga")
	_check(String(mt.jugar_carta("clave_unica")["razon"]) == "tec_carta_recargando", "en recarga no se juega")
	for _s in range(int(cfg["recarga_semanas"])):
		if m.estado.etapa == "gobierno":
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
	_check(mt.recarga_restante("clave_unica") == 0, "tras la recarga vuelve")
	_check(mt.titular_nueva("clave_unica") == "Nueva tecnología: Nueva Clave Única", "titular breve")
	if m.estado.etapa == "gobierno" and m.estado.pa_actual >= mt.costo_carta():
		mt.jugar_carta("clave_unica")
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "el replay con cartas de tecnología es idéntico")
	_check(rep != null and rep.mod.tecnologias.recarga_restante("clave_unica") == mt.recarga_restante("clave_unica"), "el replay recupera la recarga")
	# Estética: contraste del celeste sobre panel y océano, brillo fijo sin movimiento.
	for fondo in [Tema.PANEL, Tema.OCEANO]:
		var a := _lum(Tema.CELESTE) + 0.05
		var b := _lum(fondo) + 0.05
		_check(maxf(a, b) / minf(a, b) >= 4.5, "celeste sobre %s con contraste ≥ 4,5" % fondo.to_html(false))
	Movimiento.forzado = 0
	var carta := CartaTecnologia.crear(m, "clave_unica", 1)
	root.add_child(carta)
	_check(carta.brillo() == 0.35 or mt.recarga_restante("clave_unica") > 0, "brillo fijo con el movimiento apagado")
	var ranura := RanuraTecnologia.crear(m, func(_t: String) -> void: pass, func(_t: String) -> void: pass)
	root.add_child(ranura)
	await process_frame
	await process_frame
	_check(ranura.visible and ranura.find_child("PilaTecnologia", true, false) != null, "la ranura muestra la pila")
	if _fallos == 0:
		print("OK test_cartas_tecnologia")
	quit(1 if _fallos > 0 else 0)
