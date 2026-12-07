extends SceneTree
## Decisión 3 (#190): el Congreso inicial sale de la 1ª vuelta con D'Hondt por región (docs/DISENO_CONGRESO_ELECCION.md).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO CONGRESO ELECTO: ", msg)


func _filas(voto: float, regiones: Array) -> Array:
	var f := []
	for r in regiones:
		f.append({"id": String(r["id"]), "voto": voto})
	return f


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["congreso_electo"]
	# datos reales: 155 diputados, 50 senadores, 23 renovados en 2025 (impar) y 27 en 2029 (par)
	var dip := 0
	var sen := 0
	for id in cfg["diputados_por_region"]:
		dip += int(cfg["diputados_por_region"][id])
		sen += int(cfg["senadores_por_region"][id])
	_check(dip == int(datos["leyes"]["hemiciclo"]["total_diputados"]), "suma de diputados = 155")
	_check(sen == int(datos["leyes"]["hemiciclo"]["total_senadores"]), "suma de senadores = 50")
	var impar := 0
	for id in cfg["renovacion_senado"]["impar"]:
		impar += int(cfg["senadores_por_region"][id])
	_check(impar == 23, "en 2025 se renuevan 23 senadores")
	var par := 0
	for id in cfg["renovacion_senado"]["par"]:
		par += int(cfg["senadores_por_region"][id])
	_check(par == 27 and cfg["renovacion_senado"]["impar"].size() + cfg["renovacion_senado"]["par"].size() == 16, "en 2029 se renuevan 27 senadores de las otras 9 regiones")
	# Res. O 129/2026 del Servel (Censo 2024): desde 2029 cambia el reparto de los 155 diputados (RM 47 -> 54)
	var dip29 := 0
	for id in cfg["diputados_por_region_2029"]:
		dip29 += int(cfg["diputados_por_region_2029"][id])
	_check(dip29 == 155, "la redistribución 2029 también suma 155")
	_check(int(EleccionParlamentaria.diputados_del_ciclo(cfg, 1)["metropolitana"]) == 47, "en 2025 la RM elige 47")
	_check(int(EleccionParlamentaria.diputados_del_ciclo(cfg, 2)["metropolitana"]) == 54, "desde 2029 la RM elige 54")
	# D'Hondt: ejemplo de manual (100, 80, 30, 20 votos; 8 escaños) = 4, 3, 1, 0
	_check(EleccionParlamentaria.dhondt([100.0, 80.0, 30.0, 20.0], 8) == [4, 3, 1, 0], "D'Hondt de manual")
	_check(EleccionParlamentaria.dhondt([50.0, 50.0], 3) == [2, 1], "empate: gana la lista de índice menor")
	# más voto, más escaños (monótono); con 0 votos, 0 escaños
	var regs: Array = datos["regiones"]
	var bajo := EleccionParlamentaria.calcular(_filas(20.0, regs), cfg, 1, 0, 50)
	var alto := EleccionParlamentaria.calcular(_filas(60.0, regs), cfg, 1, 0, 50)
	var nada := EleccionParlamentaria.calcular(_filas(0.0, regs), cfg, 1, 0, 50)
	_check(int(alto["diputados"]) > int(bajo["diputados"]) and int(alto["senadores"]) >= int(bajo["senadores"]), "más voto da más escaños")
	_check(int(nada["diputados"]) == 0 and int(nada["senadores"]) == 0, "sin votos no hay escaños")
	_check(int(alto["diputados"]) <= 155 and int(alto["senadores"]) <= 50, "nunca más escaños que el total")
	# solo se votan senadores en regiones del grupo que toca
	for id in alto["por_region"]:
		var fila: Dictionary = alto["por_region"][id]
		if not cfg["renovacion_senado"]["impar"].has(id):
			_check(int(fila["senadores"]) == 0 and not bool(fila["renovado"]), "%s no renueva senadores en el ciclo 1" % id)
	# la mitad no renovada se hereda de la afiliación en la primera elección y del resultado anterior después
	var her := EleccionParlamentaria.calcular(_filas(20.0, regs), cfg, 1, 10, 50)
	_check(int(her["heredado"]) == roundi(10.0 * 27.0 / 50.0) and int(her["senadores"]) == int(bajo["senadores"]) + int(her["heredado"]), "herencia de la afiliación (27 de 50)")
	var ciclo2 := EleccionParlamentaria.calcular(_filas(20.0, regs), cfg, 2, 10, 50, alto)
	_check(String(ciclo2["grupo"]) == "par" and int(ciclo2["heredado"]) == 0, "el ciclo 2 renueva el grupo par")
	for id in cfg["renovacion_senado"]["impar"]:
		_check(int(ciclo2["por_region"][id]["senadores"]) == int(alto["por_region"][id]["senadores"]), "%s conserva sus senadores de 2025" % id)
	# integración: la 1ª vuelta deja el Congreso en estado.extra y la bancada del motor legal sale de ahí
	var resp: Array[Dictionary] = []
	for p in datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido_afiliado("propio", {}, "S", "SSS", "metropolitana", resp, datos["ideologia"], datos["leyes"]["afiliacion"])
	var m := Partida.crear(datos, 7, partido)
	var tope := 40
	while tope > 0 and not m.estado.eleccion_pendiente(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
		tope -= 1
		m.terminar_turno()
		m.cerrar_turno()
		if m.estado.etapa == "campana" and tope > 0:
			m.iniciar_turno()
	var r := m.resolver_eleccion_presidencial()
	_check(bool(r["ok"]), "la elección se resolvió")
	var c: Dictionary = m.estado.extra.get("congreso", {})
	_check(not c.is_empty() and c.has("diputados"), "la 1ª vuelta elige el Congreso")
	if not c.is_empty():
		var comp: Dictionary = m.legal.composicion(m.estado, true)
		_check(int(comp["propios"]) == int(c["diputados"]), "la bancada de la Cámara es la elegida")
		_check(int(m.legal.composicion(m.estado, false)["propios"]) == int(c["senadores"]), "la bancada del Senado es la elegida")
	m.cerrar()
	print("test_congreso_electo: ", "OK" if _fallos == 0 else "%d FALLOS" % _fallos)
	quit(1 if _fallos > 0 else 0)
