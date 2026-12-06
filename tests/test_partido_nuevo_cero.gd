extends SceneTree
## Bug 3 (decisión del usuario del 4-dic-2026, «yo acepto 0»): un partido recién fundado parte con 0 escaños propios.
## Punto 102: el independiente también parte con 0. Entrar a un partido existente conserva su bancada. Con 0 escaños, el Congreso, la coalición y una partida corta siguen funcionando.

var _fallos := 0

func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["afiliacion"]
	var preguntas: Array = datos["ideologia"]["preguntas"]
	# Fundar: 0 escaños con cualquier ideología (centro y extremos; el borde es la ideología que más escaños daba antes).
	for idx in range(5):
		var resp: Array[Dictionary] = []
		for p in preguntas:
			resp.append(p["opciones"][idx])
		var propio := GeneradorPartido.construir_partido_afiliado("propio", {}, "Nuevo", "NUE", "metropolitana", resp, datos["ideologia"], cfg)
		_check(int(propio["escanos_propios"]) == 0, "fundar (opción %d): %d escaños propios, se esperaban 0" % [idx, int(propio["escanos_propios"])])
		# Punto 102 (decisión del dueño del 4-dic-2026, «quita»): el independiente tampoco recibe escaños por su ideología.
		var indep := GeneradorPartido.construir_partido_afiliado("independiente", {}, "Indep", "IND", "metropolitana", resp, datos["ideologia"], cfg)
		_check(int(indep["escanos_propios"]) == 0, "independiente (opción %d): %d escaños propios, se esperaban 0" % [idx, int(indep["escanos_propios"])])
	# Entrar a un partido existente: conserva escaños (> 0).
	var r3: Array[Dictionary] = []
	for p in preguntas.slice(0, 3):
		r3.append(p["opciones"][2])
	var base: Dictionary = datos["coalicion"][0]
	var ex := GeneradorPartido.construir_partido_afiliado("existente", base, "X", "XXX", "metropolitana", r3, datos["ideologia"], cfg)
	_check(int(ex["escanos_propios"]) > 0, "entrar a un partido debe conservar escaños (tiene %d)" % int(ex["escanos_propios"]))
	# Borde: partida con 0 escaños propios juega campaña y gobierno sin errores ni valores no finitos.
	var resp0: Array[Dictionary] = []
	for p in preguntas:
		resp0.append(p["opciones"][2])
	var partido := GeneradorPartido.construir_partido_afiliado("propio", {}, "Cero", "CER", "metropolitana", resp0, datos["ideologia"], cfg)
	var m := Partida.crear(datos, 77, partido)
	_check(int(m.estado.partido["escanos_propios"]) == 0, "la partida debe arrancar con 0 escaños propios")
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var tope := 60
	while tope > 0 and MotorTurno.ETAPAS_JUEGO.has(m.estado.etapa):
		tope -= 1
		if m.estado.eleccion_pendiente(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			var r := m.resolver_eleccion_presidencial()
			if bool(r["electo"]) or bool(r["balotaje"]):
				m.iniciar_turno()
			continue
		Bots.jugar_turno(m, "completo", rng)
		m.terminar_turno()
		for k in ["aprobacion", "capital", "cohesion", "fiscal"]:
			var v := float(m.estado.indicadores.get(k, 0.0))
			_check(is_finite(v), "indicador %s no finito con 0 escaños" % k)
	if _fallos == 0:
		print("OK: test_partido_nuevo_cero")
	quit(1 if _fallos > 0 else 0)
