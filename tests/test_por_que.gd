extends SceneTree
## Panel «¿Por qué pasó esto?» (mejora 4 del estudio de mercado): MotorEfectos.motivos_de lista todas las causas de la semana
## de un indicador, anota las cartas jugadas, cuadra (causas + otras = cambio total) y es solo salida (no cambia el guardado).

var _fallos := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		_fallos += 1
		print("FALLO: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var m := AyudaV2.gobierno(datos, 7, [])
	m.terminar_turno()
	var jugada := ""
	for i in m.estado.mano.size():
		var c: Dictionary = m.estado.mano[i]
		if c.get("obra", null) == null and c["requisitos"]["ley"] == null and m.costo_carta(c) <= m.estado.pa_actual:
			var r := m.jugar_carta(i)
			if bool(r.get("ok", false)) and not bool((r.get("corrector", {}) as Dictionary).get("aplica", false)):
				jugada = String(c["titulo"])
				break
	_check(jugada != "", "se pudo jugar una carta directa")
	var vista := false
	for ind in ["aprobacion", "capital", "cohesion", "fiscal"]:
		var d: Dictionary = m.fx.motivos_de(ind)
		_check(bool(d["conocido"]), "%s: cambio de la semana conocido tras un cierre" % ind)
		var suma := float(d["otros"])
		var previo := 1e9
		for f in d["filas"]:
			suma += float(f["delta"])
			_check(absf(float(f["delta"])) <= previo, "%s: orden por |delta|" % ind)
			previo = absf(float(f["delta"]))
			vista = vista or String(f["causa"]).contains(jugada)
		_check(absf(suma - float(d["total"])) < 0.001, "%s: causas + otras = total (%s vs %s)" % [ind, suma, d["total"]])
		for l in PanelPorQue.lineas(m, ind):
			_check(String(l["texto"]) != "", "%s: línea con texto" % ind)
	_check(vista, "la carta «%s» aparece como causa" % jugada)
	# panel: se arma con filas y botón de 48 px
	var p := PanelPorQue.crear(m, "capital")
	p._ready()  # sin árbol: se arma el contenido directo
	_check(p.find_child("Cerrar", true, false) != null and (p.find_child("Cerrar", true, false) as Control).custom_minimum_size.y >= 44.0, "botón Cerrar táctil")
	var pf := PanelPorQue.crear(m, "fiscal")
	pf._ready()
	var txt := ""
	for n in pf.find_children("*", "Label", true, false):
		txt += (n as Label).text
	_check(txt.contains(Barras.EXPLICA_FISCAL), "fiscal incluye la explicación de credibilidad fiscal")
	p.free()
	pf.free()
	# solo salida: consultar no cambia el guardado
	var m2 := AyudaV2.gobierno(datos, 7, [])
	m2.terminar_turno()
	for i in m2.estado.mano.size():
		var c: Dictionary = m2.estado.mano[i]
		if String(c["titulo"]) == jugada:
			m2.jugar_carta(i)
			break
	_check(m.estado.exportar_json("") == m2.estado.exportar_json(""), "mismo guardado consultando o no")
	print("test_por_que: ", "OK" if _fallos == 0 else "FALLOS %d" % _fallos)
	quit(1 if _fallos > 0 else 0)
