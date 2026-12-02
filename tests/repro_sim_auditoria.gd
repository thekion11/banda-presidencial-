extends SceneTree
## Reproductores de la auditoría de sim/ del 2-dic-2026 (no es prueba del CI: informa PRESENTE o CORREGIDO y sale siempre con 0).
## Uso: XDG_DATA_HOME=$(mktemp -d) godot --headless --path . -s tests/repro_sim_auditoria.gd
## M6: el presupuesto extra a un ministerio no ve las leyes presentadas por la agenda legislativa (viven en motor.agenda, no en estado.proyectos_ley),
##     así que no las acelera y puede responder «sin proyectos». Se corrige cuando `_sector` incluya los proyectos de la agenda.
## M7: `leyes.json › control_preventivo_tc` está en true pero nada de sim/ lo lee: las leyes LOC e interpretativas solo van al Tribunal Constitucional con
##     probabilidad de recurso (`prob_recurso`). Se corrige cuando el control preventivo las lleve siempre.


func _init() -> void:
	var d := Datos.cargar_todo()
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Repro", "RPR", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20260415, partido)
	m.estado.etapa = "gobierno"
	m.estado.turno_actual = 6
	# M6
	var presentada := ""
	for e in m.agenda.agenda_catalogo():
		var r := m.agenda.presentar(String(e["carta_id"]), "simple")
		if bool(r.get("ok", false)):
			presentada = String(e["carta_id"])
			break
	if presentada == "":
		print("M6: no se pudo presentar ninguna ley por la agenda (el reproductor no aplica)")
	else:
		var en_ley := m.estado.proyectos_ley.any(func(p: Dictionary) -> bool: return String(p["carta_id"]) == presentada)
		var en_agenda := m.agenda.en_tramite().any(func(p: Dictionary) -> bool: return String(p["carta_id"]) == presentada)
		var visto := false
		for id in m.estado.gabinete:
			var slot := m.gabinete.slot_de(String(id))
			if m.presupuesto._es_del_sector(presentada, slot):
				visto = m.presupuesto._sector(slot).any(func(x: Dictionary) -> bool: return String(x["carta_id"]) == presentada)
				break
		print("M6 (presupuesto ignora la agenda): %s [«%s» en proyectos_ley=%s, en la agenda=%s, vista por el presupuesto=%s]" % ["CORREGIDO" if visto else "PRESENTE", presentada, en_ley, en_agenda, visto])
	# M7
	var usos := 0
	for f in DirAccess.get_files_at("res://sim"):
		if f.ends_with(".gd") and FileAccess.get_file_as_string("res://sim/" + f).contains("control_preventivo_tc"):
			usos += 1
	print("M7 (control preventivo del TC): %s [archivos de sim/ que leen control_preventivo_tc: %d; en leyes.json está en true para LOC e interpretativa]" % ["CORREGIDO" if usos > 0 else "PRESENTE", usos])
	quit()
