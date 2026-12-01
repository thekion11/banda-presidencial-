extends SceneTree
## §CJ: un aviso menor no reinicia el reloj de silencio del director; un evento de pantalla completa sí. Vale igual al registrar y al reconstruir tras una instantánea.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO DIRECTOR SILENCIO: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var m := AyudaV2.gobierno(datos, 41, [])
	var d := m.eventos.director
	var umbral := float(datos["leyes"]["director_eventos"]["umbral_menor"])
	var menor := {}
	var mayor := {}
	var decision := {}
	for e in datos["eventos"]:
		if String(e["tipo"]) != "aleatorio_semilla" or String(e.get("etapa", "gobierno")) != "gobierno":
			continue
		var suma := 0.0
		for ef in e["efectos_base"]:
			suma += absf(float(ef["delta"]))
		if e.has("opciones") and decision.is_empty():
			decision = e
		elif not e.has("opciones") and e["votacion"] == null and suma <= umbral and menor.is_empty():
			menor = e
		elif not e.has("opciones") and suma > umbral and mayor.is_empty():
			mayor = e
	_check(not menor.is_empty() and not mayor.is_empty() and not decision.is_empty(), "el catálogo tiene un aviso menor, un evento mayor y una decisión")
	_check(d.es_menor(menor) and not d.es_menor(mayor) and not d.es_menor(decision), "es_menor distingue los tres")
	d.registrar(mayor, 10)
	_check(d._silencio(15) == 5, "tras un evento mayor en la semana 10, en la 15 van 5 de silencio (%d)" % d._silencio(15))
	d.registrar(menor, 13)
	_check(d._silencio(15) == 5, "un aviso menor en la semana 13 no reinicia el reloj (%d)" % d._silencio(15))
	_check(int(m.estado.eventos_ocurridos[String(menor["id"])]) == 13, "el aviso menor igual queda registrado (descanso por evento y familia)")
	var antes := d.exportar_memoria()
	d.reconstruir()
	_check(d._silencio(15) == 5 and int(d.exportar_memoria()["ultima"]) == int(antes["ultima"]), "reconstruir tras una instantánea da el mismo reloj")
	d.registrar(decision, 14)
	_check(d._silencio(15) == 1, "una decisión sí reinicia el reloj (%d)" % d._silencio(15))
	m.cerrar()
	print("DIRECTOR SILENCIO: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
