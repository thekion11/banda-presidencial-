extends SceneTree
## Alcance de la aprobación: «nacional» ignora la región elegida; «regional» da el delta completo a la elegida (y el derrame al resto) o, sin región, a una sola región;
## sin alcance decide la región elegida (comportamiento de siempre). `campana` fija el valor de la aprobación en campaña.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO ALCANCE: ", msg)


func _regiones_cambiadas(m: MotorTurno, antes: Dictionary) -> Array:
	var r := []
	for id in m.estado.aprobacion_regional.keys():
		if absf(float(m.estado.aprobacion_regional[id]) - float(antes[id])) > 0.0005:
			r.append(id)
	return r


func _init() -> void:
	var datos := Datos.cargar_todo()
	var m := AyudaV2.gobierno(datos, 61, [])
	var antes := m.estado.aprobacion_regional.duplicate()
	m.fx.aplicar_efecto({"ind": "aprobacion", "delta": 2.0, "alcance": "nacional"}, 1.0, "arica")
	var ca := _regiones_cambiadas(m, antes)
	_check(ca.size() == m.estado.aprobacion_regional.size(), "nacional mueve todas las regiones (la elegida no pesa)")
	var d0 := float(m.estado.aprobacion_regional["arica"]) - float(antes["arica"])
	var d1 := float(m.estado.aprobacion_regional["metropolitana"]) - float(antes["metropolitana"])
	_check(absf(d0 - d1) < 1e-6, "nacional da lo mismo a todas (%f contra %f)" % [d0, d1])
	# regional con región elegida: delta completo a la elegida, derrame al resto
	m = AyudaV2.gobierno(datos, 61, [])
	antes = m.estado.aprobacion_regional.duplicate()
	m.fx.aplicar_efecto({"ind": "aprobacion", "delta": 2.0, "alcance": "regional"}, 1.0, "loslagos")
	var dl := float(m.estado.aprobacion_regional["loslagos"]) - float(antes["loslagos"])
	var da := float(m.estado.aprobacion_regional["arica"]) - float(antes["arica"])
	_check(dl > da * 3.0 and da >= 0.0, "regional: la elegida recibe mucho más que las demás (%f contra %f)" % [dl, da])
	# regional sin región: cae en una región concreta (la de mayor potencial)
	m = AyudaV2.gobierno(datos, 61, [])
	var objetivo := m.regiones.mayor_potencial(m.estado, 100.0)
	antes = m.estado.aprobacion_regional.duplicate()
	m.fx.aplicar_efecto({"ind": "aprobacion", "delta": 2.0, "alcance": "regional"}, 1.0, "")
	var mayor := ""
	var v_mayor := -1.0
	for id in m.estado.aprobacion_regional.keys():
		var dd := float(m.estado.aprobacion_regional[id]) - float(antes[id])
		if dd > v_mayor:
			v_mayor = dd
			mayor = String(id)
	_check(mayor == objetivo and objetivo != "", "regional sin región cae en la de mayor potencial (%s contra %s)" % [mayor, objetivo])
	# sin alcance: decide la región elegida (comportamiento de siempre): sin región, a todas por igual
	m = AyudaV2.gobierno(datos, 61, [])
	antes = m.estado.aprobacion_regional.duplicate()
	m.fx.aplicar_efecto({"ind": "aprobacion", "delta": 2.0}, 1.0, "")
	_check(_regiones_cambiadas(m, antes).size() == m.estado.aprobacion_regional.size(), "sin alcance y sin región: todas las regiones")
	m = AyudaV2.gobierno(datos, 61, [])
	antes = m.estado.aprobacion_regional.duplicate()
	m.fx.aplicar_efecto({"ind": "aprobacion", "delta": 2.0}, 1.0, "loslagos")
	var dl2 := float(m.estado.aprobacion_regional["loslagos"]) - float(antes["loslagos"])
	_check(dl2 > 0.0 and dl2 > (float(m.estado.aprobacion_regional["arica"]) - float(antes["arica"])) * 3.0, "sin alcance y con región: la elegida pesa más")
	# toda carta con aprobación de los catálogos editados lleva alcance válido
	var sin := 0
	for c in datos["cartas"]:
		if String(c["id"]).begins_with("rea_") or String(c["id"]).begins_with("real_"):
			continue
		for ef in c["efectos"]:
			if ef["ind"] == "aprobacion" and c.get("curada", false) == true and not ef.has("alcance"):
				sin += 1
	_check(sin == 0, "toda carta curada con aprobación declara su alcance (%d sin alcance)" % sin)
	print("test_alcance_aprobacion: ", "OK" if _fallos == 0 else "FALLOS %d" % _fallos)
	quit(1 if _fallos > 0 else 0)
