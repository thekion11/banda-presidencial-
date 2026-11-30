extends SceneTree
## Alcance de la aprobación de las cartas (docs/DISENO_APROBACION_ALCANCE.md): cada efecto {ind:"aprobacion", delta, alcance} es «nacional» (el mismo delta a todas las regiones, ignora la región elegida)
## o «regional» (región elegida con el derrame de leyes.json; sin elección, la región ligada a la carta y si no hay, la de menor aprobación). SIN alcance = comportamiento anterior (decide la región elegida).
## A) Datos: `alcance` solo en efectos de aprobación y con valor válido; las cartas de las categorías tocadas (todas las de cartas.json y cartas_curadas.json salvo las que no mueven aprobación a propósito) lo
##    declaran; política, hacienda, descentralización y oposición ya tienen efecto de aprobación; nacionales dentro de ±1,5 y regionales dentro de ±3 con |delta| ≥ 0,3 y ≥ 0,8; hay de los dos tipos.
## B) Motor: nacional con región elegida = igual que sin región; regional con región = delta completo en ella y derrame en las demás; sin alcance y con región = comportamiento de siempre;
##    regional sin región = una sola región recibe el delta completo (la ligada o la de menor aprobación); el voto nacional se mueve menos con una regional (no hay jugada «siempre mejor»).
## C) No dominancia: ninguna carta regional jugada en la RM rinde más aprobación nacional que su delta, y cartas nacionales y regionales conviven en cada categoría de proyectos locales.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO CARTAS APROBACION: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cartas: Array = []
	for f in ["cartas", "cartas_curadas"]:
		cartas.append_array(Datos.leer_json("res://data/%s.json" % f))
	var nac := 0
	var reg := 0
	var por_cat := {}
	var sin_aprob := {}
	for c in cartas:
		var cat := String(c["categoria"])
		var tiene := false
		for e in c["efectos"]:
			if String(e["ind"]) != "aprobacion":
				_check(not e.has("alcance"), "%s: «alcance» en un efecto que no es aprobación (%s)" % [c["id"], e["ind"]])
				continue
			tiene = true
			if e.has("alcance"):
				var a := String(e["alcance"])
				_check(a == "nacional" or a == "regional", "%s: alcance inválido «%s»" % [c["id"], a])
				var d := absf(float(e["delta"]))
				if a == "nacional":
					nac += 1
					_check(d >= 0.3 - 1e-9 and d <= 1.5 + 1e-9, "%s: delta nacional %.2f fuera de ±0,3..±1,5" % [c["id"], float(e["delta"])])
				else:
					reg += 1
					_check(d >= 0.8 - 1e-9 and d <= 3.0 + 1e-9, "%s: delta regional %.2f fuera de ±0,8..±3" % [c["id"], float(e["delta"])])
			else:
				_check(false, "%s (%s): efecto de aprobación sin alcance" % [c["id"], cat])
		por_cat[cat] = int(por_cat.get(cat, 0)) + 1
		if not tiene:
			sin_aprob[cat] = int(sin_aprob.get(cat, 0)) + 1
	_check(nac > 0 and reg > 0, "debe haber efectos nacionales (%d) y regionales (%d)" % [nac, reg])
	for cat in ["politica", "hacienda", "descentralizacion", "oposicion"]:
		var n := int(por_cat.get(cat, 0))
		var s := int(sin_aprob.get(cat, 0))
		_check(n == 0 or float(s) / float(n) <= 0.05, "%s: %d de %d cartas siguen sin efecto de aprobación" % [cat, s, n])
	# B) motor
	var m := AyudaV2.gobierno(datos, 91)
	var r_elegida := "valparaiso"
	var derrame := float(datos["leyes"]["campana"]["derrame_regional"])
	var antes: Dictionary = m.estado.aprobacion_regional.duplicate()
	m.fx.aplicar_efecto({"ind": "aprobacion", "delta": 2.0, "alcance": "nacional"}, 1.0, r_elegida)
	for id in antes:
		_check(absf(float(m.estado.aprobacion_regional[id]) - minf(100.0, float(antes[id]) + 2.0)) < 1e-6 or float(antes[id]) + 2.0 < float(m.piso.pisos().get(id, 0.0)), "nacional con región elegida: %s no recibió el delta completo" % id)
	var m2 := AyudaV2.gobierno(datos, 91)
	var base: Dictionary = m2.estado.aprobacion_regional.duplicate()
	m2.fx.aplicar_efecto({"ind": "aprobacion", "delta": 2.0, "alcance": "regional"}, 1.0, r_elegida)
	for id in base:
		var esperado: float = float(base[id]) + 2.0 * (1.0 if id == r_elegida else derrame)
		_check(absf(float(m2.estado.aprobacion_regional[id]) - esperado) < 1e-6, "regional con región: %s recibió %.3f y se esperaba %.3f" % [id, float(m2.estado.aprobacion_regional[id]), esperado])
	var m3 := AyudaV2.gobierno(datos, 91)
	var b3: Dictionary = m3.estado.aprobacion_regional.duplicate()
	m3.fx.aplicar_efecto({"ind": "aprobacion", "delta": 2.0}, 1.0, r_elegida)
	for id in b3:
		var esp3: float = float(b3[id]) + 2.0 * (1.0 if id == r_elegida else derrame)
		_check(absf(float(m3.estado.aprobacion_regional[id]) - esp3) < 1e-6, "sin alcance con región: %s cambió distinto de siempre" % id)
	var m4 := AyudaV2.gobierno(datos, 91)
	var b4: Dictionary = m4.estado.aprobacion_regional.duplicate()
	m4.fx.aplicar_efecto({"ind": "aprobacion", "delta": 2.0, "alcance": "regional"}, 1.0, "")
	var completas := 0
	for id in b4:
		completas += 1 if absf(float(m4.estado.aprobacion_regional[id]) - float(b4[id]) - 2.0) < 1e-6 else 0
	_check(completas == 1, "regional sin región: exactamente una región debe recibir el delta completo (%d)" % completas)
	# C) no dominancia: regional en la RM mueve la nacional menos que su delta
	var m5 := AyudaV2.gobierno(datos, 91)
	var n0 := m5.estado.ind("aprobacion")
	m5.fx.aplicar_efecto({"ind": "aprobacion", "delta": 2.0, "alcance": "regional"}, 1.0, "metropolitana")
	_check(m5.estado.ind("aprobacion") - n0 < 2.0 - 1e-6, "una carta regional jugada en la RM no puede mover la aprobación nacional tanto como una nacional")
	if _fallos == 0:
		print("test_cartas_aprobacion: OK (%d nacionales, %d regionales)" % [nac, reg])
	quit(1 if _fallos > 0 else 0)
