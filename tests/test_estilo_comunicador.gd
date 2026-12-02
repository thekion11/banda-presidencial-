extends SceneTree
## El estilo «comunicador» del gabinete sube la aprobación por regiones: el efecto no se pierde cuando la cifra nacional se recalcula
## desde las regiones (antes solo cambiaba la cifra nacional y el promedio regional la pisaba).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO ESTILO: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["gabinete"]["identidad"]
	var por_semana := float(cfg["estilos"]["comunicador"]["aprobacion"])
	var comunicadores: Array = (datos["ministros"] as Array).filter(func(x: Dictionary) -> bool: return String(x.get("estilo", "")) == "comunicador").map(func(x: Dictionary) -> String: return String(x["id"]))
	_check(comunicadores.size() >= 3 and por_semana > 0.0, "hay ministros comunicadores y su estilo sube la aprobación")
	var m := AyudaV2.gobierno(datos, 9, [])
	var e := m.estado
	e.gabinete.assign(comunicadores.slice(0, 6))
	var reg0 := m.regiones.promedio(e)
	m.gabinete.amanecer()
	var subio := m.regiones.promedio(e) - reg0
	_check(subio > 0.0, "los comunicadores suben la aprobación de las regiones (%.4f)" % subio)
	_check(absf(e.ind("aprobacion") - m.regiones.promedio(e)) < 0.001, "la cifra nacional coincide con el promedio regional")
	var nacional := e.ind("aprobacion")
	m.fx.delta_aprobacion(0.0, "")
	_check(absf(e.ind("aprobacion") - nacional) < 0.001, "recalcular desde las regiones no borra el efecto")
	print("OK: estilo comunicador" if _fallos == 0 else "FALLOS: %d" % _fallos)
	quit(1 if _fallos > 0 else 0)
