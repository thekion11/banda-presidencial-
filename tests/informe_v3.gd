extends SceneTree
## V3-28: Monte Carlo de los sistemas v3 por dificultad y afiliación. Por celda: victoria electoral, aprobación y fiscal finales,
## caídas en crisis y uso de cada tipo de acción (registro_acciones) para ver sistemas que dominan o que nadie usa.
## Uso: godot --headless --path . -s tests/informe_v3.gd -- [partidas=60] [politica=humano]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 else 60
	var pol := String(args[1]) if args.size() > 1 else "humano"
	var datos := Datos.cargar_todo()
	var uso_total := {}
	for dif in ["facil", "normal", "dificil"]:
		for afi in ["propio", "independiente", "existente"]:
			var electos := 0
			var crisis := 0
			var aprob := 0.0
			var fiscal := 0.0
			var fmin := 999.0
			var amax := 0.0
			for i in range(n):
				var m := Bots.partida_completa(datos, 30000 + i, pol, dif, afi)
				var e := m.estado
				for r in e.registro_acciones:
					var t := String(r["tipo"])
					uso_total[t] = int(uso_total.get(t, 0)) + 1
				if e.etapa != "derrota_electoral":
					electos += 1
					crisis += 1 if e.etapa == "crisis" else 0
					aprob += e.ind("aprobacion")
					fiscal += e.ind("fiscal")
					fmin = minf(fmin, e.ind("fiscal"))
					amax = maxf(amax, e.ind("aprobacion"))
				m.cerrar()
			var d := maxf(1.0, float(electos))
			print("CELDA %s %s %s n=%d gana=%.1f%% crisis=%d aprob=%.1f aprob_max=%.1f fiscal=%.1f fiscal_min=%.1f" % [pol, dif, afi, n, 100.0 * electos / n, crisis, aprob / d, amax, fiscal / d, fmin if electos > 0 else 0.0])
	var claves := uso_total.keys()
	claves.sort_custom(func(a, b): return int(uso_total[a]) > int(uso_total[b]))
	for k in claves:
		print("USO %s %d" % [k, int(uso_total[k])])
	quit()
