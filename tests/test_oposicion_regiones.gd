extends SceneTree
## En oposición, la aprobación nacional y las regionales se mueven juntas: el ajuste semanal hacia el ancla no se pierde al jugar una carta
## (antes solo cambiaba la cifra nacional y la siguiente carta la recalculaba desde las regiones).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO OPOSICION REGIONES: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var m := Partida.crear(datos, 77, GeneradorPartido.construir_partido("Opo", "OPO", "metropolitana", resp, datos["ideologia"]))
	for _i in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
		m.terminar_turno()
	m.resolver_eleccion_presidencial()  # sin promesas: derrota
	m.continuar_carrera()
	m.iniciar_turno()
	var e := m.estado
	_check(e.etapa == "oposicion", "la partida de prueba llega a la oposición (%s)" % e.etapa)
	var max_dif := 0.0
	var movio := false
	for _s in range(12):
		var antes := e.ind("aprobacion")
		var reg_antes := m.regiones.promedio(e)
		m.terminar_turno()
		if e.etapa != "oposicion":
			break
		max_dif = maxf(max_dif, absf(e.ind("aprobacion") - m.regiones.promedio(e)))
		movio = movio or (absf(e.ind("aprobacion") - antes) > 0.01 and absf(m.regiones.promedio(e) - reg_antes) > 0.01)
	_check(max_dif < 0.01, "en oposición la aprobación nacional es siempre el promedio de las regiones (diferencia máxima %.3f)" % max_dif)
	_check(movio, "el ajuste semanal mueve la cifra nacional y también las regiones")
	# Una carta con aprobación no borra lo ajustado: el salto al jugarla es solo el efecto de la carta.
	var nacional := e.ind("aprobacion")
	m.fx.delta_aprobacion(0.0, "")
	_check(absf(e.ind("aprobacion") - nacional) < 0.01, "recalcular desde las regiones no cambia la aprobación nacional")
	print("OK: oposición por regiones" if _fallos == 0 else "FALLOS: %d" % _fallos)
	quit(1 if _fallos > 0 else 0)
