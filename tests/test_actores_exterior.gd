extends SceneTree
## PR-24 (consecuencias del marco de actores), PR-06 (cartas de política exterior y pines) y PR-17 (resultado en el baúl).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO ACTORES EXTERIOR: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["actores"]["consecuencias"]
	# PR-24: sin decisiones no hay consecuencias.
	var m := AyudaV2.gobierno(datos, 41, [])
	_check(m.mod.actores.consecuencias().is_empty(), "sin decisiones, sin consecuencias")
	_check(m.mod.actores.regla("comision_salud")["ind"] == "capital", "la clave-prefijo «comision_» cubre todas las comisiones")
	_check(m.mod.actores.regla("min_hacienda").is_empty(), "los ministerios no tienen regla aquí (ya la tienen en el gabinete)")
	# Medios aliados (tres apoyos) y Contraloría hostil (tres desaires).
	m.estado.decisiones = {"evt_medios_reportaje": 0, "evt_medios_entrevista": 0, "evt_medios_filtracion": 0,
			"evt_contraloria_objeta": 2, "evt_contraloria_auditoria": 2, "evt_mem_contraloria_exige": 2}
	_check(m.mod.actores.estado_de("medios") == "aliado", "medios aliados")
	_check(m.mod.actores.estado_de("contraloria") == "hostil", "Contraloría hostil")
	var riesgo := m.estado.ind("riesgo_ejecucion")
	m.mod.actores.amanecer()
	var esperado := float(cfg["por_actor"]["contraloria"]["hostil"])
	_check(is_equal_approx(m.estado.ind("riesgo_ejecucion") - riesgo, esperado), "la Contraloría hostil sube el riesgo %s" % esperado)
	_check(PanelGestion.texto_relaciones(m).contains("(hostil)") and PanelGestion.texto_relaciones(m).contains("(aliado)"), "el pie del gabinete lo dice")
	# PR-06: jugar una carta de política exterior sube la relación con el país y deja un pin.
	var carta: Dictionary = {}
	for c in datos["cartas"]:
		if c.has("exterior") and String(c["exterior"]["pais"]) == "BOL":
			carta = c
	_check(not carta.is_empty(), "existe la carta exterior con Bolivia")
	var base := 38.0
	var antes := m.eventos.relacion_exterior("BOL", base)
	m.estado.registrar_accion("carta", {"id": carta["id"]})
	_check(is_equal_approx(m.eventos.relacion_exterior("BOL", base), minf(100.0, antes + float(carta["exterior"]["relacion"]))), "sube la relación con Bolivia")
	_check(m.eventos.gestiones_exteriores().has("BOL"), "pin en Bolivia")
	var mapa := MapaContinente.new()
	mapa.pines["BOL"] = "x"
	_check(mapa.pines.size() == 1, "el mapa acepta pines")
	mapa.free()
	# PR-17: el baúl dice cómo salió cada bala usada.
	for it in m.balas.baul()["items"]:
		_check(it.has("salio_mal"), "cada bala trae su resultado")
	m.cerrar()
	print("RESULTADO ACTORES EXTERIOR: ", "OK" if _fallos == 0 else "%d fallos" % _fallos)
	quit(1 if _fallos > 0 else 0)
