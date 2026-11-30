extends SceneTree
## Datos de la aprobación por alcance (docs/DISENO_APROBACION_ALCANCE.md; la semántica del motor la prueba test_alcance_aprobacion): en cartas.json y cartas_curadas.json
## A) `alcance` solo en efectos de aprobación y con valor «nacional» o «regional»; todo efecto de aprobación lo declara y trae su valor de campaña (`campana`, número del mismo signo);
## B) tamaños dentro de rango (nacionales ±0,3..±4; regionales ±0,7..±7) y hay de los dos tipos en cantidad;
## C) cobertura: política, hacienda, descentralización y oposición ya tienen efecto de aprobación (≥ 95 % de sus cartas) y ninguna categoría queda sin ninguno;
## D) no dominancia: ningún regional rinde más aprobación nacional jugado en la región más grande (RM) que su equivalente nacional del mismo tamaño.

const NAC_MIN := 0.3
const NAC_MAX := 4.0
const REG_MIN := 0.7
const REG_MAX := 7.0
var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		if _fallos <= 40:
			print("FALLO CARTAS APROBACION: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var nac := 0
	var reg := 0
	var n_cat := {}
	var con_cat := {}
	for f in ["cartas", "cartas_curadas"]:
		for c in Datos.leer_json("res://data/%s.json" % f):
			var cat := String(c["categoria"])
			n_cat[cat] = int(n_cat.get(cat, 0)) + 1
			var tiene := false
			for e in c["efectos"]:
				if String(e["ind"]) != "aprobacion":
					_check(not e.has("alcance") and not e.has("campana"), "%s: «alcance» o «campana» en un efecto que no es aprobación (%s)" % [c["id"], e["ind"]])
					continue
				tiene = true
				var a := String(e.get("alcance", ""))
				_check(a == "nacional" or a == "regional", "%s: el efecto de aprobación debe declarar alcance (tiene «%s»)" % [c["id"], a])
				_check(e.has("campana") and (is_zero_approx(float(e["campana"])) or (float(e["campana"]) > 0.0) == (float(e["delta"]) > 0.0)), "%s: falta el valor de campaña o tiene otro signo (%s; las cartas nuevas llevan 0,0)" % [c["id"], str(e.get("campana"))])
				var d := absf(float(e["delta"]))
				if a == "nacional":
					nac += 1
					_check(d >= NAC_MIN - 1e-9 and d <= NAC_MAX + 1e-9, "%s: delta nacional %.2f fuera de ±%.1f..±%.1f" % [c["id"], float(e["delta"]), NAC_MIN, NAC_MAX])
				elif a == "regional":
					reg += 1
					_check(d >= REG_MIN - 1e-9 and d <= REG_MAX + 1e-9, "%s: delta regional %.2f fuera de ±%.1f..±%.1f" % [c["id"], float(e["delta"]), REG_MIN, REG_MAX])
			if tiene:
				con_cat[cat] = int(con_cat.get(cat, 0)) + 1
	_check(nac >= 100 and reg >= 50, "debe haber efectos nacionales (%d) y regionales (%d) en cantidad" % [nac, reg])
	for cat in ["politica", "hacienda", "descentralizacion", "oposicion"]:
		var n := int(n_cat.get(cat, 0))
		_check(n == 0 or float(int(con_cat.get(cat, 0))) / float(n) >= 0.95, "%s: solo %d de %d cartas mueven la aprobación" % [cat, int(con_cat.get(cat, 0)), n])
	for cat in n_cat:
		_check(int(con_cat.get(cat, 0)) > 0, "la categoría %s no tiene ninguna carta con efecto de aprobación" % cat)
	# D) no dominancia
	var n0 := 0.0
	var m1 := AyudaV2.gobierno(datos, 91)
	n0 = m1.estado.ind("aprobacion")
	m1.fx.aplicar_efecto({"ind": "aprobacion", "delta": 3.0, "alcance": "regional"}, 1.0, "metropolitana")
	var gana_reg := m1.estado.ind("aprobacion") - n0
	var m2 := AyudaV2.gobierno(datos, 91)
	m2.fx.aplicar_efecto({"ind": "aprobacion", "delta": 3.0, "alcance": "nacional"}, 1.0, "metropolitana")
	var gana_nac := m2.estado.ind("aprobacion") - n0
	_check(gana_reg < gana_nac - 1e-6, "un regional jugado en la RM no puede mover la aprobación nacional tanto como un nacional del mismo tamaño (%.3f contra %.3f)" % [gana_reg, gana_nac])
	if _fallos == 0:
		print("test_cartas_aprobacion: OK (%d nacionales, %d regionales)" % [nac, reg])
	quit(1 if _fallos > 0 else 0)
