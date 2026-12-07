extends SceneTree
## Pendiente rápida 6 (mejora 271): la tarjeta de la región dice «N propuestas nuevas» según la región de cada propuesta
## abierta (data/propuestas.json › region), no solo en la Región Metropolitana.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO PROPUESTA REGIÓN: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var d := Datos.cargar_todo()
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20261207, partido)
	m.estado.etapa = "gobierno"
	var r := {"rg_nombre": Label.new(), "rg_valor": Label.new(), "rg_sub": Label.new(), "rg_barra": ProgressBar.new()}
	for n: Node in r.values():
		root.add_child(n)
	m.estado.propuestas_abiertas = ["prop_tren_valparaiso"]
	PanelesDia.pintar_region(r, m, d, "valparaiso")
	_check(String(r["rg_sub"].text).contains("1 propuesta nueva"), "Valparaíso ve su propuesta (%s)" % r["rg_sub"].text)
	PanelesDia.pintar_region(r, m, d, "metropolitana")
	_check(not String(r["rg_sub"].text).contains("propuesta"), "la RM no ve la de Valparaíso (%s)" % r["rg_sub"].text)
	m.estado.propuestas_abiertas = ["prop_metro_suroriente", "prop_buses_maipu"]
	PanelesDia.pintar_region(r, m, d, "metropolitana")
	_check(String(r["rg_sub"].text).contains("2 propuestas nuevas"), "la RM cuenta sus dos propuestas (%s)" % r["rg_sub"].text)
	PanelesDia.pintar_region(r, m, d, "biobio")
	_check(not String(r["rg_sub"].text).contains("propuesta"), "el Biobío no ve propuestas ajenas (%s)" % r["rg_sub"].text)
	if _fallos == 0:
		print("PROPUESTA REGIÓN OK")
	quit(1 if _fallos > 0 else 0)
