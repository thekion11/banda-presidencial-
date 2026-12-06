extends SceneTree
## Issue #112 (docs/MEJORAS_PRUEBA_03DIC.md ítems 12, 131 y 140): feriados en el mapa vivo y Fiestas Patrias con opción de gasto.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO FERIADOS: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	_check(Feriados.fiesta_semana("2026-09-14") == "patrias", "la semana del 14-sep-2026 incluye el 18")
	_check(Feriados.fiesta_semana("2026-09-19") == "patrias", "el 19 de septiembre también")
	_check(Feriados.fiesta_semana("2026-09-20") == "", "la semana siguiente ya no")
	_check(Feriados.fiesta_semana("2026-12-20") == "navidad", "semana de Navidad")
	_check(Feriados.fiesta_semana("2026-12-27") == "anio_nuevo", "semana de Año Nuevo (cruza el año)")
	_check(Feriados.fiesta_semana("2027-01-01", 1) == "anio_nuevo", "el 1 de enero")
	_check(Feriados.fiesta_semana("2026-06-01") == "", "una semana cualquiera sin fiesta")
	_check(Feriados.fiesta_semana("") == "", "sin fecha no hay fiesta")
	# Fiestas Patrias: el 18-sep cae en el día 191 del mandato (11-mar + 191) y ofrece una opción de gasto
	var d := Datos.cargar_todo()
	var evs: Array = d["eventos"] if d["eventos"] is Array else d["eventos"]["eventos"]
	var n := 0
	for e in evs:
		if String(e["id"]).begins_with("evt_fiestas_patrias_a"):
			n += 1
			var ops: Array = e.get("opciones", [])
			_check(ops.size() == 2, "%s tiene 2 opciones" % e["id"])
			var gasto := false
			for o in ops:
				for ef in o["efectos"]:
					if String(ef["ind"]) == "fiscal" and float(ef["delta"]) < 0.0:
						gasto = true
			_check(gasto, "%s ofrece una opción de gasto" % e["id"])
	_check(n == 4, "un evento de Fiestas Patrias por año de mandato (%d)" % n)
	# la capa decorada recibe la fiesta y dibuja sin errores, también con «Reducir movimiento»
	var mapa := MapaChile.new()
	mapa.size = Vector2(390, 500)
	root.add_child(mapa)
	Movimiento.forzado = 1
	mapa.cargar_geo(Datos.leer_json("res://data/geo/regiones_mapa.json"))
	var vals := {}
	for r in d["regiones"]:
		vals[String(r["id"])] = 40.0
	mapa.actualizar(vals)
	await process_frame
	for f in ["patrias", "navidad", "anio_nuevo", ""]:
		mapa.poner_fiesta(f)
		await process_frame
		await process_frame
		_check(mapa._decor != null, "el mapa tiene capa decorada")
		if mapa._decor != null:
			_check((mapa._decor as MapaDecor).fiesta == f, "la capa decorada recibe «%s»" % f)
	# sin banderitas de Chile en el mapa (pedido del dueño, dic-2026): la capa decorada ya no tiene código de banderas
	_check(not MapaDecor.new().has_method("_bandera"), "la capa decorada no dibuja banderas")
	var fuente_decor := FileAccess.get_file_as_string("res://game/componentes/mapa_decor.gd")
	_check(not fuente_decor.contains("BANDERAS") and not fuente_decor.contains("_bandera("), "sin datos de banderas en mapa_decor.gd")
	Movimiento.forzado = 0
	mapa.poner_fiesta("patrias")
	await process_frame
	if _fallos == 0:
		print("FERIADOS OK")
	quit(1 if _fallos > 0 else 0)
