extends SceneTree
## La tarjeta «Próximo evento» del día no falla con ningún evento programado, tampoco con las votaciones cuyos votos se calculan ese día
## (votos_firmes_base nulo: la Ley de Presupuestos de cada año). Antes, con una de ellas como próximo evento, la pantalla del día daba error.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO PROXIMO EVENTO: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var m := AyudaV2.gobierno(datos, 41, [])
	var sin_votos := 0
	var con_votos := 0
	for e in m.catalogo_eventos:
		if String(e["tipo"]) != "programado":
			continue
		var t := Barras.sub_proximo(e, m)
		_check(t != "" and not t.contains("null"), "%s: la tarjeta tiene texto (%s)" % [e["id"], t])
		var v: Variant = e.get("votacion", null)
		if v != null and v.get("votos_firmes_base", null) == null:
			sin_votos += 1
			_check(t == String(e["descripcion"]), "%s: sin votos fijos muestra la descripción" % e["id"])
		elif v != null:
			con_votos += 1
			_check(t.begins_with("%d votos firmes" % int(v["votos_firmes_base"])), "%s: con votos fijos los muestra (%s)" % [e["id"], t])
	_check(sin_votos >= 1 and con_votos >= 1, "el catálogo tiene votaciones programadas de los dos tipos (%d sin votos fijos, %d con)" % [sin_votos, con_votos])
	# Por la tarjeta real: cada votación sin votos fijos como próximo evento.
	var refs := {"ev_hora": Label.new(), "ev_titulo": Label.new(), "ev_sub": Label.new()}
	m.ultimos_eventos = []
	for e in m.catalogo_eventos:
		var v: Variant = e.get("votacion", null)
		if String(e["tipo"]) == "programado" and String(e.get("etapa", "gobierno")) == "gobierno" and v != null and v.get("votos_firmes_base", null) == null:
			m.estado.dia_actual = int(e["dia_objetivo"])
			Barras.actualizar_evento(refs, m)
			_check((refs["ev_hora"] as Label).text.contains("PRÓXIMO") and (refs["ev_sub"] as Label).text != "", "%s como próximo evento: la tarjeta se llena sin error" % e["id"])
	for k in refs:
		(refs[k] as Label).free()
	m.cerrar()
	print("PROXIMO EVENTO: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
