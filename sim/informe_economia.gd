class_name InformeEconomia
extends RefCounted
## Parte larga del informe económico, al estilo de un informe de política monetaria (docs/DECISIONES.md §CW; pedido del usuario: «el inform me
## gustaria que sea mas como el real»): resumen escrito por temas, tabla de proyecciones a uno, dos y tres años, corredor de la tasa por
## trimestre, escenarios de sensibilidad y balance de riesgos. Solo lectura: se calcula con los valores de hoy y la vuelta a la media de cada
## indicador; no cambia el estado ni usa azar. Textos y cifras en data/leyes.json › economia › informe_real. Todo es ilustrativo.


static func _tramo(x: float, media: float, banda: float, umbral: float) -> String:
	## «sobre», «en» o «bajo» según cuánto se aleja el valor de su media, medido en bandas.
	return "sobre" if x > media + banda * umbral else ("bajo" if x < media - banda * umbral else "en")


static func ampliar(eco: MotorEconomia, cfg: Dictionary, base: Dictionary, valores: Variant = null, fiscal: Variant = null) -> Dictionary:
	## Devuelve las secciones extra del informe: {resumen: [{tema, estado, plantilla, cifras}], tabla: [{id, nombre, unidad, decimales, rangos}],
	## horizontes, corredor: [{trimestre, centro, min, max}], trayectoria, escenarios: [{id, nombre, texto, tasa, inflacion}], riesgos: {sesgo, texto}}.
	## `valores` y `fiscal`: los de la semana del informe si se arma después (MotorEconomia.completar_informe); si no, los de hoy.
	var r: Dictionary = cfg["informe_real"]
	var defs := {}
	for ind in cfg["indicadores"]:
		defs[String(ind["id"])] = ind
	# Tabla de proyecciones: un rango por horizonte.
	var v: Dictionary = eco.m.estado.economia["valores"] if valores == null else valores  # valores de hoy, leídos una vez (proyeccion() los vuelve a leer en cada llamada)
	var base_h := float(cfg["semanas_proyeccion"])
	var tabla: Array[Dictionary] = []
	for id in r["tabla"]:
		var d: Dictionary = defs[String(id)]
		var rangos: Array[Dictionary] = []
		var di := eco._def(String(id))
		var xi := float(v.get(String(id), 0.0))
		for h in r["horizontes_semanas"]:
			rangos.append(MotorEconomia._proyectar(di, xi, base_h, int(h)))
		tabla.append({"id": String(id), "nombre": String(d["nombre"]), "unidad": String(d["unidad"]), "decimales": int(d["decimales"]), "rangos": rangos})
	# Corredor de la tasa: trayectoria central por trimestre y una banda que se abre con el tiempo.
	var c: Dictionary = r["corredor"]
	var dt: Dictionary = defs["tasa"]
	var paso := float(cfg["paso_tasa"])
	var hoy := float(base["tasa"]["valor"])
	var corredor: Array[Dictionary] = []
	var tasa_hoy := float(v.get("tasa", 0.0))
	for q in range(1, int(c["trimestres"]) + 1):
		var centro := snappedf(float(dt["media"]) + (tasa_hoy - float(dt["media"])) * pow(1.0 - float(c["reversion_trimestral"]), float(q)), paso)
		var ancho := float(c["banda_inicial"]) + float(c["banda_por_trimestre"]) * float(q)
		corredor.append({"trimestre": q, "centro": centro, "min": maxf(float(dt["min"]), snappedf(centro - ancho, paso)), "max": minf(float(dt["max"]), snappedf(centro + ancho, paso))})
	var fin := float(corredor.back()["centro"])
	var trayectoria := "estable" if absf(fin - hoy) < paso else ("al_alza" if fin > hoy else "a_la_baja")
	# Escenarios de sensibilidad: dónde terminarían la tasa y la inflación si el escenario se cumple.
	var inf_fin: Dictionary = MotorEconomia._proyectar(eco._def("inflacion"), float(v.get("inflacion", 0.0)), base_h, int(c["trimestres"]) * int(c["semanas_trimestre"]))
	var inf_centro := (float(inf_fin["min"]) + float(inf_fin["max"])) * 0.5
	var escenarios: Array[Dictionary] = []
	for es in r["escenarios"]:
		escenarios.append({"id": String(es["id"]), "nombre": String(es["nombre"]), "texto": String(es["texto"]), "tasa": clampf(snappedf(fin + float(es["delta_tasa"]), paso), float(dt["min"]), float(dt["max"])),
				"inflacion": inf_centro + float(es["delta_inflacion"])})
	# Balance de riesgos para la inflación: suma de desvíos (en bandas) de lo que la empuja.
	var rg: Dictionary = r["riesgos"]
	var suma := 0.0
	for id in rg["pesos"].keys():
		var d: Dictionary = defs[String(id)]
		suma += float(rg["pesos"][id]) * (float(v.get(String(id), 0.0)) - float(d["media"])) / float(d["banda"])
	var sesgo := "alza" if suma > float(rg["umbral"]) else ("baja" if suma < -float(rg["umbral"]) else "equilibrado")
	# Resumen por temas: una plantilla según el estado, con sus cifras.
	var res: Dictionary = r["resumen"]
	var u := float(r["umbral_tramo"])
	var resumen: Array[Dictionary] = []
	for tema in res["temas"]:
		var id := String(tema["indicador"])
		var d: Dictionary = defs[id]
		var x := float(v.get(id, 0.0))
		var estado := String(base["inflacion"]["estado"]) if id == "inflacion" else _tramo(x, float(d["media"]), float(d["banda"]), u)
		var p := MotorEconomia._proyectar(eco._def(id), x, base_h, 0)
		resumen.append({"tema": String(tema["id"]), "titulo": String(tema["titulo"]), "estado": estado, "plantilla": String(tema["textos"][estado]),
				"cifras": {"valor": [x, int(d["decimales"])], "min": [float(p["min"]), int(d["decimales"])], "max": [float(p["max"]), int(d["decimales"])]}})
	resumen.append({"tema": "politica", "titulo": String(res["politica"]["titulo"]), "estado": trayectoria, "plantilla": "%s %s" % [String(res["politica"]["decision"][String(base["tasa"]["decision"])]), String(res["politica"]["trayectoria"][trayectoria])],
			"cifras": {"valor": [hoy, int(dt["decimales"])], "fin": [fin, int(dt["decimales"])]}})
	var em := eco.m
	var fis: float = em.estado.ind("fiscal") if fiscal == null else float(fiscal)  # finanzas públicas en la unidad fiscal de los sistemas v3 (leyes.json › unidad_fiscal)
	resumen.append({"tema": "fiscal", "titulo": String(res["fiscal"]["titulo"]), "estado": "en", "plantilla": String(res["fiscal"]["texto"]),
			"cifras": {"valor": [fis, 0], "musd": [UnidadFiscal.a_musd(em.catalogo_leyes, fis) / 1000.0, 1], "pct": [UnidadFiscal.a_pct_pib(em.catalogo_leyes, fis), 1]}})
	return {"resumen": resumen, "tabla": tabla, "horizontes": r["horizontes_semanas"], "corredor": corredor, "trayectoria": trayectoria, "escenarios": escenarios,
			"riesgos": {"sesgo": sesgo, "texto": String(rg["textos"][sesgo])}}
