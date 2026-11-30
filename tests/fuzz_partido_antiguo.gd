extends SceneTree
## Partido guardado «raro» o de una versión anterior (sin dificultad, sin afiliación, con textos que no existen: dificultad «xx», región o partido base inexistentes, escaños 0 / decimales / 1.000.000,
## ejes en ±1): si ValidarGuardado lo acepta, reproducirlo y jugar con él (campaña, elección, gobierno) nunca cae en un error de script, no deja indicadores fuera de 0..100 ni infinitos y da la misma huella
## dos veces; si lo rechaza, Partida.cargar no toca el motor (devuelve null). Cubre las 3 dificultades × 3 afiliaciones al cargar partidas antiguas.
## Uso: godot --headless --path . -s tests/fuzz_partido_antiguo.gd -- [casos=60] [semilla=9100]

var _fallos := 0
var _aceptados := 0
var _rechazados := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		if _fallos <= 25:
			print("FALLO PARTIDO ANTIGUO: ", msg)


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 60
	var s0 := int(a[1]) if a.size() > 1 else 9100
	var d := Datos.cargar_todo()
	var h := Datos.huella(d)
	var base: Dictionary = Datos.leer_json("res://tests/fixtures/guardado_v3.json")
	for i in range(n):
		var rng := RandomNumberGenerator.new()
		rng.seed = s0 + i
		var g: Dictionary = base.duplicate(true)
		g["huella_datos"] = h
		var p: Dictionary = g["partido"]
		var ctx := "caso %d" % i
		for clave in ["dificultad", "afiliacion", "partido_base", "region_bastion"]:
			var r := rng.randf()
			if r < 0.3:
				p.erase(clave)
			elif r < 0.6:
				p[clave] = ["facil", "normal", "dificil", "propio", "independiente", "existente"][rng.randi_range(0, 5)]
			elif r < 0.8:
				p[clave] = ["xx", "", "FACIL", "no_existe"][rng.randi_range(0, 3)]
		if rng.randf() < 0.5:
			p["escanos_propios"] = [0, 1, 51, 1000, 1000000, 3.7][rng.randi_range(0, 5)]
		if rng.randf() < 0.4:
			p["eje_eco"] = [-1.0, 1.0, 0.99, 0.0][rng.randi_range(0, 3)]
			p["eje_inst"] = [-1.0, 1.0, -0.5, 0.0][rng.randi_range(0, 3)]
		ctx += " " + str(p.get("dificultad", "-")) + "/" + str(p.get("afiliacion", "-"))
		if not ValidarGuardado.guardado_valido(g):
			_rechazados += 1
			_check(Partida.cargar(d, g) == null, ctx + ": un guardado inválido debía cargar como null")
			continue
		_aceptados += 1
		var m := Partida.reproducir(d, g)
		_check(m != null, ctx + ": un guardado válido no se pudo reproducir")
		if m == null:
			continue
		var m2 := Partida.reproducir(d, g)
		_check(m2 != null and m2.estado.calcular_huella() == m.estado.calcular_huella(), ctx + ": dos reproducciones del mismo guardado difieren")
		# se sigue jugando: del punto del guardado (en campaña) hasta la elección y unas semanas de gobierno
		var rj := RandomNumberGenerator.new()
		rj.seed = s0 + i + 7
		var tope := 60
		while tope > 0 and MotorTurno.ETAPAS_JUEGO.has(m.estado.etapa):
			tope -= 1
			if m.estado.eleccion_pendiente(int(d["leyes"]["hemiciclo"]["semanas_campana"])):
				if not Bots.elegir(m, d, "codicioso", rj):
					break
				continue
			Bots.jugar_turno(m, "codicioso", rj)
			m.terminar_turno()
			for k in m.estado.indicadores:
				var v := float(m.estado.indicadores[k])
				_check(is_finite(v), "%s: indicador %s no finito (semana %d)" % [ctx, k, m.estado.turno_actual])
				if k != "viviendas_anio":
					_check(v >= -1e-9 and v <= 100.0 + 1e-9, "%s: %s = %.3f fuera de 0..100" % [ctx, k, v])
		for f in AyudaInvariantes.revisar(m, ctx):
			_check(false, ctx + ": invariante: " + f)
	print("FUZZ PARTIDO ANTIGUO %s (%d casos: %d aceptados, %d rechazados; %d fallos)" % ["OK" if _fallos == 0 else "CON FALLOS", n, _aceptados, _rechazados, _fallos])
	quit(1 if _fallos > 0 else 0)
