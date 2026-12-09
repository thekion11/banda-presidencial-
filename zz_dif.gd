extends SceneTree
func _init() -> void:
	var datos := Datos.cargar_todo()
	var semilla := 14
	var resp: Array[Dictionary] = []
	for p in datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][semilla % 3])
	var m := Partida.crear(datos, semilla, GeneradorPartido.construir_partido("D", "DDD", "metropolitana", resp, datos["ideologia"]))
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var tope := 900
	var k := 0
	while tope > 0 and m.estado.ciclo <= 3 and MotorTurno.ETAPAS_JUEGO.has(m.estado.etapa):
		tope -= 1
		if m.estado.eleccion_pendiente(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			var r := m.resolver_eleccion_presidencial()
			if bool(r["electo"]) or bool(r["balotaje"]):
				m.iniciar_turno()
			continue
		var na := m.estado.registro_acciones.size()
		Bots.jugar_turno(m, "completo", rng)
		for ev in m.ultimos_eventos:
			if ev.has("opciones"):
				m.eventos.decidir(String(ev["id"]), tope % 3)
		m.terminar_turno()
		k += 1
		print("T %d %s %s %s" % [k, m.estado.etapa, m.estado.calcular_huella().substr(0, 12), JSON.stringify(m.estado.registro_acciones.slice(na)).md5_text()])
		if OS.get_environment("K") != "" and k == int(OS.get_environment("K")):
			print(JSON.stringify(m.estado.registro_acciones.slice(na)))
			print(JSON.stringify(m.estado.exportar_resumen()))
		if not MotorTurno.ETAPAS_JUEGO.has(m.estado.etapa) and m.estado.etapa != "campana":
			if bool(m.continuar_carrera().get("ok", false)):
				m.iniciar_turno()
	quit()
