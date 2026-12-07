extends SceneTree
## Prueba del dueño del 7-dic-2026: «el impacto de las cartas parece no seguir durante la historia». Los efectos a futuro (`diferido`) de las
## cartas siguen vivos semana a semana y tras guardar y cargar (replay), llegan en la semana prometida y una sola vez. Bug corregido: una LEY
## programaba su efecto a futuro al presentarse; con la tramitación por etapas de la agenda llegaba antes de que la ley rigiera o aunque el
## Congreso la rechazara. Ahora se programa al aprobarse, contado desde ese día.

var _fallos: int = 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		print("FALLO DIFERIDO: ", msg)


func _gobierno(datos: Dictionary, desde: int) -> MotorTurno:
	for semilla in range(desde, desde + 12):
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


func _pend(m: MotorTurno, id: String) -> Array:
	return m.estado.pendientes.filter(func(p: Dictionary) -> bool: return bool(p.get("carta", false)) and String(p["origen"]) == id)


func _consecuencias(m: MotorTurno, id: String) -> int:
	return m.estado.registro_acciones.filter(func(a: Dictionary) -> bool: return String(a["tipo"]) == "consecuencia" and String(a["detalle"]["origen"]) == id).size()


func _no_ley(m: MotorTurno) -> void:
	## Carta sin ley con efecto a futuro: se programa al jugarla, sobrevive las semanas y llega una vez en la semana prometida.
	var carta: Dictionary = {}
	for c in m._cartas_por_id.values():
		if c.has("diferido") and c["requisitos"]["ley"] == null and not c.has("obra") and MotorLegal.costo_fiscal(c["efectos"]) <= m.estado.ind("fiscal"):
			carta = c
			break
	_check(not carta.is_empty(), "hay una carta sin ley con efecto a futuro")
	if carta.is_empty():
		return
	var id := String(carta["id"])
	var sem := int(carta["diferido"]["semanas"])
	m.estado.pa_actual = 10
	m.estado.mano.push_front(carta.duplicate(true))
	var r := m.jugar_carta(0)
	_check(bool(r["ok"]) and int(r.get("futuro", 0)) == sem, "la carta se juega y anuncia su efecto en %d semanas (%s)" % [sem, str(r.get("razon", ""))])
	var p := _pend(m, id)
	_check(p.size() == 1 and int(p[0]["semana"]) == m.eventos.semana_abs() + sem, "queda programada para dentro de %d semanas" % sem)
	for k in range(sem - 1):
		m.terminar_turno()
		_check(_pend(m, id).size() == 1 and _consecuencias(m, id) == 0, "semana %d: el efecto sigue pendiente y no llegó antes" % (k + 1))
	m.terminar_turno()
	_check(_pend(m, id).is_empty() and _consecuencias(m, id) == 1, "en la semana %d el efecto llegó una vez" % sem)
	for _k in range(3):
		m.terminar_turno()
	_check(_consecuencias(m, id) == 1, "no se repite")


func _ley(datos: Dictionary, m: MotorTurno) -> void:
	## Ley de la agenda con efecto a futuro: nada programado mientras se tramita; si se aprueba, se programa desde la aprobación; si cae, nunca llega.
	var id := ""  # sin tocar el estado a mano: el guardado se reproduce igual
	for e in m.agenda.agenda_catalogo():
		var c: Dictionary = m._cartas_por_id[String(e["carta_id"])]
		if c.has("diferido") and int(c["diferido"]["semanas"]) <= 20 and not m.estado.cartas_ejecutadas.has(String(c["id"])):
			var r := m.agenda.presentar(String(c["id"]), "simple")
			if bool(r.get("ok", false)):
				id = String(c["id"])
				break
	_check(id != "", "se presentó una ley con efecto a futuro corto")
	if id == "":
		return
	var sem := int(m._cartas_por_id[id]["diferido"]["semanas"])
	_check(_pend(m, id).is_empty(), "al presentarla no se programa el efecto a futuro")
	var semana_aprob := -1
	var cayo := false
	var replay_ok := false
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	for k in range(60):
		Bots.jugar_turno(m, "codicioso", rng)  # se gobierna de verdad: sin jugar, la partida cae en crisis antes de que llegue el efecto
		m.terminar_turno()
		if m.estado.etapa != "gobierno":
			print("test_diferido_persiste: la partida dejó el gobierno en la semana %d" % m.eventos.semana_abs())
			break
		var en_tramite := m.estado.agenda.any(func(p: Dictionary) -> bool: return String(p["carta_id"]) == id)
		if en_tramite:
			_check(_pend(m, id).is_empty() and _consecuencias(m, id) == 0, "semana %d en trámite: ningún efecto a futuro todavía" % (k + 1))
		elif semana_aprob < 0 and not cayo:
			if m.estado.cartas_ejecutadas.has(id):
				semana_aprob = m.eventos.semana_abs() - 1  # se votó al cerrar la semana anterior
				var p := _pend(m, id)
				_check(p.size() == 1 and int(p[0]["semana"]) == semana_aprob + sem, "aprobada: se programa en %d semanas desde la aprobación (%s)" % [sem, str(p)])
				# guardar y cargar a mitad de camino: el efecto pendiente sobrevive igual
				var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado("")))
				var re := Partida.reproducir(datos, g)
				replay_ok = _pend(re, id).size() == 1 and int(_pend(re, id)[0]["semana"]) == semana_aprob + sem and re.estado.calcular_huella() == m.estado.calcular_huella()
				_check(replay_ok, "tras guardar y cargar el efecto a futuro sigue programado igual")
			else:
				cayo = true  # cayó: su efecto a futuro no quedó programado (antes ya estaba en la cola desde la presentación)
				_check(_pend(m, id).is_empty() and _consecuencias(m, id) == 0, "la ley rechazada no deja efecto a futuro programado")
				break
		if semana_aprob >= 0 and m.eventos.semana_abs() >= semana_aprob + sem + 2:
			break
	if semana_aprob >= 0:
		_check(_consecuencias(m, id) == 1 and _pend(m, id).is_empty(), "la ley aprobada entrega su efecto a futuro una vez (%d, %s, semana %d, aprob %d)" % [_consecuencias(m, id), str(_pend(m, id)), m.eventos.semana_abs(), semana_aprob])
	print("test_diferido_persiste: ley %s %s" % [id, "aprobada" if semana_aprob >= 0 else ("rechazada" if cayo else "sin resolver")])
	_check(semana_aprob >= 0 or cayo, "la ley se resolvió")


func _init() -> void:
	var datos := Datos.cargar_todo()
	var m := _gobierno(datos, 1)
	_check(m != null, "se llegó al gobierno")
	if m == null:
		quit(1)
		return
	_no_ley(m)
	for desde in [1, 13, 25]:  # varias partidas: con suerte una ley se aprueba y otra cae
		var g := _gobierno(datos, desde)
		if g != null:
			_ley(datos, g)
	print("test_diferido_persiste: ", "OK" if _fallos == 0 else "FALLO")
	quit(0 if _fallos == 0 else 1)
