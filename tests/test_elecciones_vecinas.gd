extends SceneTree
## §EE (dueño, 8-dic-2026: «4 a»): elecciones de Argentina, Perú y Bolivia en sus fechas reales, resultado ficticio rotulado,
## noticia en la semana de la elección y relación con Chile movida desde entonces. Determinista y sin estado nuevo.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO VECINAS: ", msg)


func _gobierno(datos: Dictionary, semilla: int) -> MotorTurno:
	for sd in range(semilla, semilla + 20):
		var rng := RandomNumberGenerator.new()
		rng.seed = sd
		var resp: Array[Dictionary] = []
		for pr in datos["ideologia"]["preguntas"]:
			resp.append(pr["opciones"][1])
		var m := Partida.crear(datos, sd, GeneradorPartido.construir_partido("Vecinas", "VEC", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			return m
		LiberarMotor.liberar(m)
	return null


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["elecciones_vecinas"]
	var fuentes := {}
	for f in datos.get("fuentes", []):
		fuentes[String(f["id"])] = true
	for el in cfg["lista"]:
		_check(String(el["iso"]) in ["ARG", "PER", "BOL"], "solo vecinos: %s" % el["iso"])
		_check(String(el["fuente"]).begins_with("fuentes.json#"), "fuente rotulada en %s" % el["id"])
	var m := _gobierno(datos, 700)
	_check(m != null, "se llega al gobierno")
	if m == null:
		quit(1)
		return
	var vistas := {}
	var rel_antes := {}
	for iso in ["ARG", "PER", "BOL"]:
		rel_antes[iso] = m.mod.mundo.relacion(iso)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var movida := {}
	for _s in range(100):
		if m.estado.etapa != "gobierno":
			break
		Bots.jugar_turno(m, "codicioso", rng)
		var evs := m.terminar_turno()
		for iso in ["BOL", "PER"]:
			if m.estado.etapa == "gobierno" and absf(m.mod.vecinas.delta_relacion(iso)) > 0.0:
				movida[iso] = true
		for ev in evs:
			if String(ev["id"]).begins_with("vecina_"):
				vistas[String(ev["id"])] = ev
				_check(String(ev["descripcion"]).contains(String(cfg["rotulo"])), "el resultado va rotulado como ficticio")
				_check(not Noticiero.titulares_de([ev]).is_empty(), "la elección entra al noticiero")
	_check(vistas.has("vecina_bol_sub_2026") and vistas.has("vecina_per_eg_2026") and vistas.has("vecina_arg_pres_2027"), "las tres elecciones del mandato aparecen una vez: %s" % [vistas.keys()])
	for iso in ["BOL", "PER"]:
		_check(movida.has(iso), "%s: la elección mueve la relación" % iso)
	print("relación antes %s, BOL ahora %.1f, PER %.1f" % [rel_antes, m.mod.mundo.relacion("BOL"), m.mod.mundo.relacion("PER")])
	LiberarMotor.liberar(m)
	if _fallos == 0:
		print("VECINAS OK")
	quit(0 if _fallos == 0 else 1)
