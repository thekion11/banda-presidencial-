extends SceneTree
## El presupuesto extra a un ministerio también ve y acelera las leyes presentadas por la agenda legislativa (fallo M6 de la auditoría:
## vivían en la agenda y el presupuesto solo miraba las leyes nacidas de cartas).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO PRESUPUESTO AGENDA: ", msg)


func _init() -> void:
	var d := Datos.cargar_todo()
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var m := Partida.crear(d, 20260415, GeneradorPartido.construir_partido("Agenda", "AGE", "metropolitana", resp, d["ideologia"]))
	var e := m.estado
	e.etapa = "gobierno"
	e.turno_actual = 6
	e.indicadores["fiscal"] = 90.0
	e.indicadores["capital"] = 60.0
	var presentada := ""
	var slot := ""
	for it in m.agenda.agenda_catalogo():
		var cid := String(it["carta_id"])
		var s := ""
		for id in e.gabinete:
			if m.presupuesto._es_del_sector(cid, m.gabinete.slot_de(String(id))):
				s = m.gabinete.slot_de(String(id))
				break
		if s != "" and bool(m.agenda.presentar(cid, "simple").get("ok", false)):
			presentada = cid
			slot = s
			break
	_check(presentada != "", "se pudo presentar por la agenda una ley de un ministerio con titular")
	if presentada != "":
		_check(not e.proyectos_ley.any(func(p: Dictionary) -> bool: return String(p["carta_id"]) == presentada), "la ley vive en la agenda, no entre las leyes nacidas de cartas")
		_check(m.presupuesto._sector(slot).any(func(x: Dictionary) -> bool: return String(x["carta_id"]) == presentada and String(x["tipo"]) == "ley"), "el presupuesto la cuenta entre los proyectos del sector")
		var r := m.presupuesto.asignar(slot, m.presupuesto.niveles_posibles(slot)[0], [presentada])
		_check(bool(r.get("ok", false)), "se puede dar presupuesto extra priorizando esa ley (%s)" % str(r.get("razon", "")))
		var fila: Dictionary = (e.agenda as Array).filter(func(p: Dictionary) -> bool: return String(p["carta_id"]) == presentada)[0]
		var antes := int(fila["dia_etapa_fin"])
		_check(String(fila["etapa"]) != "", "la ley ya está en una etapa de tramitación")
		m.presupuesto.amanecer()
		_check(int(fila["dia_etapa_fin"]) < antes and int(fila["dia_etapa_fin"]) >= e.dia_actual, "el presupuesto adelanta el fin de la etapa sin pasarse de hoy (%d -> %d)" % [antes, int(fila["dia_etapa_fin"])])
	print("OK: presupuesto y agenda" if _fallos == 0 else "FALLOS: %d" % _fallos)
	quit(1 if _fallos > 0 else 0)
