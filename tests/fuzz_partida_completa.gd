extends SceneTree
## Partidas completas con bots en las 3 dificultades × 3 afiliaciones, con ruido regional de la elección en 0 y en 6 (copia de los datos; data/ no se toca): hasta 3 periodos de la
## carrera (campaña, elección con segunda vuelta, gobierno de 208 semanas, oposición, reelección). Invariantes cada 8 semanas (AyudaInvariantes), el guardado final es válido, su replay y
## la restauración por instantánea dan la misma huella, y la partida termina (sin bucles). Con ruido 6 la elección sigue siendo determinista por semilla.
## Uso: godot --headless --path . -s tests/fuzz_partida_completa.gd -- [semilla0=8100] [repeticiones=1]

var _fallos := 0
var _partidas := 0
var _ganadas := 0
var _turnos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		if _fallos <= 25:
			print("FALLO PARTIDA COMPLETA: ", msg)


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var s0 := int(a[0]) if a.size() > 0 else 8100
	var reps := int(a[1]) if a.size() > 1 else 1
	var n := 0
	for ruido in [0.0, 6.0]:
		for dif in ["facil", "normal", "dificil"]:
			for afil in ["propio", "independiente", "existente"]:
				for _r in range(reps):
					_partida(s0 + n, ruido, dif, afil)
					n += 1
	print("FUZZ PARTIDA COMPLETA %s (%d partidas, %d llegaron a gobernar, %d semanas jugadas, %d fallos)" % ["OK" if _fallos == 0 else "CON FALLOS", _partidas, _ganadas, _turnos, _fallos])
	quit(1 if _fallos > 0 else 0)


func _partida(semilla: int, ruido: float, dif: String, afil: String) -> void:
	var d := Datos.cargar_todo()
	d["leyes"]["campana"]["ruido_eleccion_regional"] = ruido
	var h := Datos.huella(d)
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var base: Dictionary = d["coalicion"][semilla % d["coalicion"].size()] if afil == "existente" else {}
	var rr: Array[Dictionary] = resp.slice(0, 3) if afil == "existente" else resp
	var partido := GeneradorPartido.construir_partido_afiliado(afil, base, "PC", "PCC", "metropolitana", rr, d["ideologia"], d["leyes"]["afiliacion"])
	partido["dificultad"] = dif
	var politica: String = ["codicioso", "completo", "ahorrador", "legislador"][semilla % 4]
	var ctx := "%s/%s/%s ruido %.0f semilla %d" % [dif, afil, politica, ruido, semilla]
	var m := Partida.crear(d, semilla, partido)
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var tope := 1800
	var gobernó := false
	while tope > 0 and m.estado.ciclo <= 3 and MotorTurno.ETAPAS_JUEGO.has(m.estado.etapa):
		tope -= 1
		if m.estado.eleccion_pendiente(int(d["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.elegir(m, d, politica, rng)
			continue
		Bots.jugar_turno(m, politica, rng)
		m.terminar_turno()
		_turnos += 1
		gobernó = gobernó or m.estado.etapa == "gobierno"
		if _turnos % 8 == 0:
			for f in AyudaInvariantes.revisar(m, ctx):
				_check(false, "%s: invariante: %s" % [ctx, f])
		if not MotorTurno.ETAPAS_JUEGO.has(m.estado.etapa) and m.estado.etapa != "campana":
			break
	_check(tope > 0, ctx + ": la partida no termina (bucle)")
	_partidas += 1
	_ganadas += 1 if gobernó else 0
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(h)))
	_check(ValidarGuardado.guardado_valido(g), ctx + ": guardado final inválido")
	var rep := Partida.reproducir(d, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), ctx + ": el replay final no es idéntico")
	var snap := Instantanea.leer(Instantanea.tomar(m, h, "sha"))
	var rest := Partida.cargar(d, g, snap, h, "sha")
	_check(rest != null and rest.estado.calcular_huella() == m.estado.calcular_huella(), ctx + ": la instantánea no restaura la misma huella")
