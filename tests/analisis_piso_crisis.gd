extends SceneTree
## Análisis (no es una prueba): con el piso ideológico, ¿alguna partida queda en crisis permanente? Por dificultad y política de bot mide: semanas de gobierno en crisis
## (aprobación < umbral de crisis efectivo = max(base, piso + margen)), semanas pegadas al piso (aprobación ≤ piso + 0,5), partidas que terminan por caída de gobierno, semanas
## consecutivas máximas en crisis y la aprobación mínima frente al piso. Al final imprime una tabla.
## Uso: godot --headless --path . -s tests/analisis_piso_crisis.gd -- [partidas_por_celda=6] [semilla0=9300]

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 6
	var s0 := int(a[1]) if a.size() > 1 else 9300
	var d := Datos.cargar_todo()
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	print("dif       politica   partidas gobernaron semanas_gob  %crisis  %pegadas  racha_max_motor caidas_por_crisis  aprob_min  piso_en_ese_momento")
	var k := 0
	for dif in ["facil", "normal", "dificil"]:
		for pol in ["pasivo", "codicioso", "completo", "legislador"]:
			var gob := 0
			var sem := 0
			var crisis := 0
			var pegadas := 0
			var racha_max := 0
			var caidas := 0
			var amin := 999.0
			var piso_amin := 0.0
			for i in range(n):
				var sd := s0 + k
				k += 1
				var partido := GeneradorPartido.construir_partido_afiliado("propio", {}, "PC", "PCC", "metropolitana", resp, d["ideologia"], d["leyes"]["afiliacion"])
				partido["dificultad"] = dif
				var m := Partida.crear(d, sd, partido)
				var rng := RandomNumberGenerator.new()
				rng.seed = sd
				var racha := 0
				var gobernó := false
				var tope := 400
				while tope > 0 and m.estado.ciclo <= 1 and MotorTurno.ETAPAS_JUEGO.has(m.estado.etapa):
					tope -= 1
					if m.estado.eleccion_pendiente(int(d["leyes"]["hemiciclo"]["semanas_campana"])):
						Bots.elegir(m, d, pol, rng)
						continue
					Bots.jugar_turno(m, pol, rng)
					m.terminar_turno()
					if m.estado.etapa == "gobierno":
						gobernó = true
						sem += 1
						var ap := m.estado.ind("aprobacion")
						var pn := m.piso.nacional()
						var um := m.piso.umbral_crisis(float(d["leyes"]["dinamica"]["umbral_crisis_aprobacion"]))
						if ap < um:
							crisis += 1
						racha = m.estado.semanas_en_crisis  # el contador real del motor
						racha_max = maxi(racha_max, racha)
						if ap <= pn + 0.5:
							pegadas += 1
						if ap < amin:
							amin = ap
							piso_amin = pn
				gob += 1 if gobernó else 0
				if m.estado.etapa == "crisis":
					caidas += 1
			print("%-9s %-10s %8d %9d %11d  %6.1f   %7.1f   %16d  %6d  %9.1f  %9.1f" % [dif, pol, n, gob, sem, 100.0 * crisis / maxf(1.0, sem), 100.0 * pegadas / maxf(1.0, sem), racha_max, caidas, amin, piso_amin])
	quit(0)
