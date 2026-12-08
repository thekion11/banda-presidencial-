extends SceneTree
## Partida corta (mejora 1 del estudio de mercado): con partido.duracion = «corta» el gobierno dura
## leyes.json › partida_corta › semanas_gobierno, el legado se evalúa en esa última semana y la completa no cambia.

var _fallos := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		_fallos += 1
		print("FALLO: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var semanas := int(datos["leyes"]["partida_corta"]["semanas_gobierno"])
	var completa := AyudaV2.gobierno(datos, 7, [])
	_check(completa.turnos_mandato() == int(datos["leyes"]["hemiciclo"]["duracion_mandato_dias"]) / completa.estado.dias_por_turno, "la completa sigue en 208")
	var alguna := false
	for semilla in [7, 11, 23]:
		var m := AyudaV2.gobierno(datos, semilla, [])
		m.estado.partido["duracion"] = "corta"
		_check(m.mandato.es_corta() and m.turnos_mandato() == semanas, "corta: %d semanas" % semanas)
		var vueltas := 0
		while m.estado.etapa == "gobierno" and vueltas < semanas + 5:
			for i in 5:  # juega lo que pueda para no caer en crisis
				m.jugar_carta(0)
			m.terminar_turno()
			vueltas += 1
		_check(m.estado.etapa != "gobierno", "la corta termina (semilla %d)" % semilla)
		print("semilla %d: %s en la semana %d" % [semilla, m.estado.etapa, m.estado.turno_actual])
		if m.estado.etapa == "fin_mandato":
			alguna = true
			_check(int(m.estado.resultado_final["turnos"]) == semanas + 1, "termina tras la semana %d" % semanas)
			_check(m.estado.legado_evaluado.has(semanas), "el legado se evalúa en la última semana")
	_check(alguna, "al menos una semilla llega al fin del mandato corto")
	print("test_partida_corta: ", "OK" if _fallos == 0 else "FALLOS %d" % _fallos)
	quit(1 if _fallos > 0 else 0)
