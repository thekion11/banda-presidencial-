extends SceneTree
## Monte Carlo por afiliación (propio, independiente, existente) × dificultad × política: electos y crisis. Informe, no prueba.
## Uso: godot --headless --path . -s tests/informe_afiliacion.gd -- 100 [aprobacion_independiente] [aprobacion_existente]
## Los dos últimos reemplazan el bono de aprobación en una COPIA de los datos (data/ no se toca).

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 else 100
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["afiliacion"]
	if args.size() > 1:
		cfg["opciones"]["independiente"]["aprobacion"] = float(args[1])
	if args.size() > 2:
		cfg["opciones"]["existente"]["aprobacion"] = float(args[2])
	for pol in ["humano", "codicioso", "completo"]:
		for dif in ["facil", "normal", "dificil"]:
			for afi in ["propio", "independiente", "existente"]:
				var electos := 0
				var crisis := 0
				for i in range(n):
					var semilla := 40000 + i
					var rng := RandomNumberGenerator.new()
					rng.seed = semilla * 31 + 7
					var resp: Array[Dictionary] = []
					for p in datos["ideologia"]["preguntas"]:
						resp.append(p["opciones"][rng.randi_range(0, 2)])
					var base: Dictionary = datos["coalicion"][i % datos["coalicion"].size()]
					var respuestas: Array[Dictionary] = resp if afi != "existente" else resp.slice(0, 3)
					var partido := GeneradorPartido.construir_partido_afiliado(afi, {} if afi != "existente" else base, String(base["nombre"]) if afi == "existente" else "Mi Partido", String(base["sigla"]) if afi == "existente" else "MPA", "metropolitana", respuestas, datos["ideologia"], cfg)
					partido["dificultad"] = dif
					var m := Partida.crear(datos, semilla, partido)
					for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
						Bots.jugar_turno(m, pol, rng)
						m.terminar_turno()
					if Bots.elegir(m, datos, pol, rng):
						electos += 1
						while m.estado.etapa == "gobierno":
							Bots.jugar_turno(m, pol, rng)
							m.terminar_turno()
						if m.estado.etapa == "crisis":
							crisis += 1
				print("AFI %s %s %s: electos=%d crisis=%d de %d" % [pol, dif, afi, electos, crisis, n])
	quit(0)
