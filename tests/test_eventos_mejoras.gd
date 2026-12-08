extends SceneTree
## Eventos de docs/MEJORAS_PRUEBA_03DIC.md (#141, #144, #145, #147, #162, #176) y el decreto supremo ante la Contraloría (#185).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO EVENTOS MEJORAS: ", msg)


func _fecha(dia: int) -> Dictionary:
	## Fecha del calendario del día del mandato: el día 1 es el 11 de marzo de 2026, igual que game/componentes/barras.gd (§EL).
	return Time.get_datetime_dict_from_unix_time(Time.get_unix_time_from_datetime_string("2026-03-11T00:00:00") + (dia - 1) * 86400)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var por_id := {}
	for e in datos["eventos"]:
		por_id[String(e["id"])] = e
	var fuentes := {}
	for f in datos["fuentes"]:
		fuentes[String(f["id"])] = f
	# Eventos anuales: uno por año del mandato, en su fecha real (§EL). Los Pueblos Indígenas van en el solsticio
	# (21 de junio en 2026 y 2027, 20 de junio en 2028 y 2029); el reajuste del mínimo no tiene fecha fija y queda donde estaba.
	var anuales := {"evt_navidad_a": [12, 24], "evt_dia_trabajador_a": [5, 1], "evt_pueblos_indigenas_a": [6, [21, 21, 20, 20]], "evt_salario_minimo_a": [4, 21]}
	for pre in anuales:
		for a in range(1, 5):
			var id := "%s%d" % [pre, a]
			_check(por_id.has(id), "%s existe" % id)
			if not por_id.has(id):
				continue
			var e: Dictionary = por_id[id]
			var f := _fecha(int(e["dia_objetivo"]))
			var dia_esp: int = int(anuales[pre][1][a - 1]) if anuales[pre][1] is Array else int(anuales[pre][1])
			_check(e["tipo"] == "programado" and e["etapa"] == "gobierno", "%s: programado y de gobierno" % id)
			_check(int(f["month"]) == anuales[pre][0] and int(f["day"]) == dia_esp and int(f["year"]) == 2025 + a, "%s cae el %d/%d del año %d (cae %s)" % [id, dia_esp, anuales[pre][0], a, str(f)])
			var fid := String(e["fuente"]).trim_prefix("fuentes.json#")
			_check(fuentes.has(fid), "%s: su fuente existe" % id)
	# #176: el salario mínimo se vota en el Congreso.
	for a in range(1, 5):
		var v: Variant = por_id.get("evt_salario_minimo_a%d" % a, {}).get("votacion", null)
		_check(v != null and String(v["tipo_ley"]) == "ley_simple", "el reajuste del año %d es una votación de ley simple" % a)
	# #162 y #147: eventos únicos con decisión.
	_check(por_id.has("evt_censo_2024") and String(por_id["evt_censo_2024"]["descripcion"]).contains("18.480.432"), "el Censo 2024 trae su cifra real")
	_check(not bool(fuentes["ine_censo_2024"]["es_ilustrativa"]), "la cifra del Censo tiene fuente real del INE")
	_check(por_id.has("evt_buses_electricos") and String(por_id["evt_buses_electricos"]["descripcion"]).contains("ilustrativa"), "la flota de buses eléctricos está rotulada como ilustrativa")
	_check(bool(fuentes["dtpm_buses_electricos"]["es_ilustrativa"]), "la fuente de los buses dice que la cifra es ilustrativa")
	for id in ["evt_censo_2024", "evt_buses_electricos", "evt_navidad_a1", "evt_dia_trabajador_a1", "evt_pueblos_indigenas_a1"]:
		_check((por_id[id]["opciones"] as Array).size() == 3, "%s: tres opciones" % id)
	# #185: el decreto supremo va a toma de razón de la Contraloría, no al TC en primer lugar.
	var decreto: Dictionary = {}
	for t in datos["leyes"]["tipos_ley"]:
		if String(t["id"]) == "decreto_supremo":
			decreto = t
	_check(not bool(decreto.get("puede_ir_tc", true)) and String(decreto.get("control_previo", "")) == "contraloria", "el decreto supremo pasa por la Contraloría, no por el TC")
	_check(String(decreto["cita_regla"]).contains("Art. 98"), "la regla cita los Art. 98 y 99")
	var m := AyudaV2.gobierno(datos, 41, [])
	_check(not bool(m.legal.resolver_tc("decreto_supremo")["recurso"]), "el motor no manda el decreto al TC")
	m.cerrar()
	if _fallos == 0:
		print("OK EVENTOS MEJORAS")
	quit(_fallos)
