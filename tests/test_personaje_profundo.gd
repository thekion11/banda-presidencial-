extends SceneTree
## Personaje profundo (V3-17, V3-18 y reacciones de V3-19): el pasado sorteado es determinista; un esqueleto sale a la luz con la
## frecuencia esperada (semillas fijas) y como evento; la reputación amortigua; las relaciones cambian con el estilo y los gestos, cruzan
## el umbral y gatillan su evento una vez; el estilo mueve la mesa de la oposición, el Congreso y la lealtad con el signo esperado; el
## replay con gestos es idéntico; sin personaje nada cambia.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _gobierno(datos: Dictionary, pj: Dictionary) -> MotorTurno:
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var rng := RandomNumberGenerator.new()
	for sd in range(7710, 7740):
		rng.seed = sd
		var p := GeneradorPartido.construir_partido("Per", "PER", "metropolitana", resp, datos["ideologia"])
		if not pj.is_empty():
			MotorPersonaje.crear(p, pj, datos["leyes"])
		var m: MotorTurno = Partida.crear(datos, sd, p)
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			return m
	return null


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["personaje"]
	var pj := {"nombre": "Ana", "etapas": cfg["trayectorias"]["gestor"], "rasgos": ["caudillo", "tecnico"], "estilo": "conciliador"}
	var m := _gobierno(datos, pj)
	_check(m != null, "con personaje se llega al gobierno")
	var mp: MotorPersonaje = m.mod.personaje
	# Pasado: determinista y dentro del máximo.
	var pas := mp.pasado()
	_check(pas.size() <= int(cfg["pasado"]["max_esqueletos"]) and pas == mp.pasado(), "el pasado sorteado es determinista y acotado")
	_check(mp.figuras().size() == int(cfg["relaciones"]["cantidad"]), "hay tantas figuras como dice el catálogo")
	for f in mp.figuras():
		_check(absf(mp.relacion(String(f)) - float(cfg["relaciones"]["figuras"][f]["ini"])) <= 3.0, "la relación parte cerca de su valor inicial")
	# Frecuencia de un esqueleto (semillas fijas): con prob_semana p, en 208 semanas sale en ~1-(1-p)^208 de las partidas.
	var esq: Dictionary = cfg["pasado"]["esqueletos"]["frase_viral"]
	var az := RandomNumberGenerator.new()
	var salen := 0
	for sd in range(1, 401):
		for sem in range(1, 209):
			az.seed = Huella.fnv32("%d:%d:pj:esq:%s" % [sd, sem, "frase_viral"])
			if az.randf() < float(esq["prob_semana"]):
				salen += 1
				break
	var esperado := 1.0 - pow(1.0 - float(esq["prob_semana"]), 208.0)
	_check(absf(float(salen) / 400.0 - esperado) < 0.1, "el esqueleto sale con la frecuencia esperada (%d/400, esperado %.2f)" % [salen, esperado])
	# Reacciones al estilo.
	_check(mp.reaccion("oposicion_mesa") > 0.0, "conciliador: la oposición está más dispuesta a la mesa")
	_check(MotorPersonaje.apoyo_congreso(m.estado, datos["leyes"]) > 0.0, "conciliador: el Congreso apoya algo más")
	m.estado.indicadores["capital"] = 60.0
	_check(bool(mp.cambiar_estilo("confrontacional")["ok"]), "se cambia a confrontacional")
	_check(mp.reaccion("oposicion_mesa") < 0.0 and mp.reaccion("ministros_lealtad") < 0.0, "confrontacional: menos mesa y menos lealtad")
	_check(MotorPersonaje.apoyo_congreso(m.estado, datos["leyes"]) < 0.0, "confrontacional: el Congreso apoya menos")
	# Relaciones: gesto, una vez por semana, umbral con evento.
	var f0 := String(mp.figuras()[0])
	_check(not bool(mp.verificar_gesto("nadie", "acercar")["ok"]), "no hay gesto con una figura ajena")
	var r0 := mp.relacion(f0)
	_check(bool(mp.gesto(f0, "acercar")["ok"]) and mp.relacion(f0) > r0, "acercarte sube el vínculo")
	_check(String(mp.verificar_gesto(f0, "acercar").get("razon", "")) == "personaje_gesto_usado", "un gesto por semana")
	var gat := 0
	for _i in range(12):
		m.estado.indicadores["capital"] = 60.0
		m.estado.indicadores["aprobacion"] = maxf(m.estado.ind("aprobacion"), 50.0)  # §EN: 12 semanas sin gobernar ya pueden terminar en crisis; aquí se prueba el vínculo
		mp.gesto(f0, "acercar")
		for e in m.terminar_turno():
			if String(e.get("id", "")).begins_with("pj_rel_%s_aliado" % f0):
				gat += 1
	_check(mp.relacion(f0) <= float(cfg["relaciones"]["rango_max"]), "el vínculo respeta el rango")
	_check(gat == 1, "cruzar el umbral gatilla su evento una sola vez por gobierno (%d)" % gat)
	# Un esqueleto que sale seguro: evento, reputación y daño.
	m.estado.partido["personaje"]["pasado"] = ["boleta"]  # tras el replay: el guardado ya no se compara
	cfg = m.catalogo_leyes["personaje"]
	var prob_vieja := float(cfg["pasado"]["esqueletos"]["boleta"]["prob_semana"])
	cfg["pasado"]["esqueletos"]["boleta"]["prob_semana"] = 1.0
	var rep0 := mp.reputacion()
	var evs := m.terminar_turno()
	cfg["pasado"]["esqueletos"]["boleta"]["prob_semana"] = prob_vieja
	_check(mp.revelados().has("boleta"), "el esqueleto salió a la luz")
	_check(mp.reputacion() < rep0, "revelar un esqueleto baja la reputación")
	var hay := false
	for e in evs:
		hay = hay or String(e.get("id", "")) == "pj_esq_boleta"
	_check(hay, "el esqueleto llega como evento de la semana")
	# Replay (partida sin tocar indicadores a mano): gestos y semanas.
	var m2 := _gobierno(datos, pj)
	var mp2: MotorPersonaje = m2.mod.personaje
	for i in range(6):
		mp2.gesto(String(mp2.figuras()[i % mp2.figuras().size()]), "enfrentar" if i % 2 == 0 else "acercar")
		m2.terminar_turno()
	var g: Dictionary = JSON.parse_string(JSON.stringify(m2.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m2.estado.calcular_huella(), "el replay con gestos y pasado es idéntico")
	_check(m2.estado.extra["personaje"].has("rel"), "los gestos quedan en el estado")
	# Sin personaje: nada.
	var m0 := _gobierno(datos, {})
	_check(m0.mod.personaje.pasado().is_empty() and m0.mod.personaje.reaccion("congreso") == 0.0, "sin personaje no hay pasado ni reacciones")
	_check(not m0.estado.extra.has("personaje"), "sin personaje no se guarda estado")
	if _fallos == 0:
		print("PRUEBA DE PERSONAJE PROFUNDO SUPERADA")
	quit(1 if _fallos > 0 else 0)
