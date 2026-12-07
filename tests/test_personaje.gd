extends SceneTree
## Personaje del jugador (V3-15, V3-16, estilo base de V3-19): la trayectoria propone la habilidad; cambiarla no apila bonos; partido sin
## personaje no cambia nada y ve la trayectoria derivada; validación de rasgos; cada rasgo aplica pro y contra; tope por indicador;
## mods al empezar el gobierno; estilo semanal y cambio una vez por gobierno; el replay es idéntico.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _gobierno(datos: Dictionary, pj: Dictionary) -> MotorTurno:
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var rng := RandomNumberGenerator.new()
	for sd in range(7710, 7740):
		rng.seed = sd
		var p := GeneradorPartido.construir_partido("Per", "PER", "metropolitana", resp, datos["ideologia"])
		if not pj.is_empty():
			MotorPersonaje.crear(p, pj, datos["leyes"])
		var m: MotorTurno = Partida.crear(datos, sd, p)
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			return m
	return null


func _init() -> void:
	var datos := Datos.cargar_todo()
	var leyes: Dictionary = datos["leyes"]
	var cfg: Dictionary = leyes["personaje"]
	var hab: Dictionary = leyes["habilidades"]
	for h in cfg["trayectorias"]:
		_check(MotorPersonaje.habilidad_propuesta(cfg["trayectorias"][h], cfg, hab) == h, "la trayectoria de %s propone %s" % [h, h])
	var p := {"indicadores_iniciales": {"aprobacion": 40.0, "capital": 40.0, "cohesion": 40.0, "fiscal": 40.0}}
	GeneradorPartido.aplicar_habilidad(p, "gestor", "", hab)
	MotorPersonaje.cambiar_habilidad(p, "economista", hab)
	MotorPersonaje.cambiar_habilidad(p, "gestor", hab)
	_check(is_equal_approx(float(p["indicadores_iniciales"]["capital"]), 40.0 + float(hab["opciones"]["gestor"]["capital"])), "cambiar la habilidad no apila bonos")
	_check(is_equal_approx(float(p["indicadores_iniciales"]["fiscal"]), 40.0), "el bono de la habilidad anterior se quita")
	var base := {"nombre": "Ana", "etapas": cfg["trayectorias"]["gestor"], "estilo": "conciliador"}
	var b1 := base.duplicate()
	b1["rasgos"] = ["tecnico"]
	_check(not bool(MotorPersonaje.validar(b1, cfg)["ok"]), "un solo rasgo no basta")
	b1["rasgos"] = ["tecnico", "tecnico"]
	_check(not bool(MotorPersonaje.validar(b1, cfg)["ok"]), "rasgos repetidos no valen")
	for id in cfg["rasgos"]:
		var r: Dictionary = cfg["rasgos"][id]
		var md := MotorPersonaje.mods({"etapas": {}, "rasgos": [id]}, cfg)
		for k in r["pro"]:
			_check(float(md[k]) > 0.0, "el rasgo %s aplica su pro" % id)
		for k in r["contra"]:
			_check(float(md[k]) < 0.0, "el rasgo %s aplica su contra" % id)
	var extremo := MotorPersonaje.mods({"etapas": cfg["trayectorias"]["comunicador"], "rasgos": ["gran_orador", "tuitero"]}, cfg)
	_check(float(extremo["aprobacion"]) <= float(cfg["tope_mod_indicador"]) + 0.000001, "el tope por indicador se respeta")
	# Sin personaje: nada cambia y se ve la trayectoria derivada.
	var m0 := _gobierno(datos, {})
	_check(m0 != null, "sin personaje se llega al gobierno")
	_check(not m0.mod.personaje.activo() and bool(m0.mod.personaje.personaje().get("derivado", false)), "guardado viejo: trayectoria derivada sin efectos")
	_check(not m0.estado.extra.has("personaje"), "sin personaje no se guarda estado")
	# Con personaje.
	var pj := base.duplicate()
	pj["rasgos"] = ["caudillo", "tecnico"]
	var m := _gobierno(datos, pj)
	_check(m != null and m.mod.personaje.activo(), "con personaje se llega al gobierno")
	_check(int(m.estado.extra["personaje"]["aplicado"]) == m.estado.ciclo, "los mods se aplican al empezar el gobierno")
	var mp: MotorPersonaje = m.mod.personaje
	m.estado.indicadores["capital"] = maxf(m.estado.ind("capital"), 30.0)
	var cap := m.estado.ind("capital")
	_check(not bool(mp.cambiar_estilo("conciliador")["ok"]), "no se cambia al mismo estilo")
	_check(bool(mp.cambiar_estilo("confrontacional")["ok"]), "se cambia de estilo")
	_check(m.estado.ind("capital") < cap and mp.estilo() == "confrontacional", "cambiar de estilo cuesta capital")
	_check(not bool(mp.cambiar_estilo("ejecutivo")["ok"]), "solo un cambio por gobierno")
	var coh := m.estado.ind("cohesion")
	m.terminar_turno()
	_check(m.estado.ind("cohesion") != coh, "el estilo mueve la cohesión cada semana")
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "el replay con personaje es idéntico")
	if _fallos == 0:
		print("PRUEBA DE PERSONAJE SUPERADA")
	quit(1 if _fallos > 0 else 0)
