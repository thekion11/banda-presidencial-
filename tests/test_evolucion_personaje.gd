extends SceneTree
## Evolución del personaje en la carrera (V3-23): sin personaje no hay experiencia ni estado; las promesas cumplidas, las crisis superadas
## y los escándalos sobrevividos dan experiencia con tope por gobierno; la experiencia desbloquea los nodos de personaje del árbol;
## el cambio de estilo entre gobiernos cuesta experiencia, una vez por periodo; los rasgos maduran y su contra se atenúa; el replay es idéntico.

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
		var p := GeneradorPartido.construir_partido("Evo", "EVO", "metropolitana", resp, datos["ideologia"])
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
	var ce: Dictionary = leyes["evolucion_personaje"]
	var ev_cfg: Dictionary = ce["exp_por_evento"]
	var m0 := _gobierno(datos, {})
	_check(m0 != null and m0.mod.evolucion.experiencia() == 0, "sin personaje no hay experiencia")
	m0.mod.evolucion.amanecer()
	_check(not m0.estado.extra.has("evolucion"), "sin personaje no se crea estado")
	var pj := {"nombre": "Eva", "etapas": leyes["personaje"]["trayectorias"]["gestor"], "rasgos": ["tecnico", "austero"], "estilo": "conciliador", "pasado": []}
	var m := _gobierno(datos, pj)
	_check(m != null, "con personaje se llega al gobierno")
	var ev: EvolucionPersonaje = m.mod.evolucion
	var h0 := m.estado.calcular_huella()
	_check(String(m.mod.habilidad.verificar("pj_curtido").get("razon", "")) == "hab_sin_experiencia", "sin experiencia no se abre Curtido")
	# Promesas cumplidas (leyes emblemáticas).
	if m.estado.promesas_campana.is_empty():
		m.estado.promesas_campana.append({"carta_id": "x", "titulo": "x", "cumplida": false})
	m.estado.promesas_campana[0]["cumplida"] = true
	var esperado := (m.estado.promesas_campana.size() - m.estado.promesas_pendientes().size()) * int(ev_cfg["ley_emblematica"])
	ev.amanecer()
	_check(ev.experiencia() == mini(esperado, int(ce["tope_por_gobierno"])), "las promesas cumplidas dan experiencia")
	# Crisis superada.
	var antes := ev.experiencia()
	m.estado.semanas_en_crisis = 1
	ev.amanecer()
	m.estado.semanas_en_crisis = 0
	ev.amanecer()
	_check(ev.experiencia() == mini(antes + int(ev_cfg["crisis_superada"]), int(ce["tope_por_gobierno"])), "superar una crisis da experiencia")
	ev.amanecer()
	_check(ev.experiencia() == mini(antes + int(ev_cfg["crisis_superada"]), int(ce["tope_por_gobierno"])), "la crisis no se cuenta dos veces")
	# Escándalo sobrevivido: un esqueleto revelado.
	antes = ev.experiencia()
	m.mod.personaje._st()["revelados"] = ["x"]
	ev.amanecer()
	_check(ev.experiencia() == mini(antes + int(ev_cfg["escandalo_sobrevivido"]), int(ce["tope_por_gobierno"])), "sobrevivir un escándalo da experiencia")
	_check(ev.semanas_sin_tropiezo() == 0 and not ev.madurado(), "el escándalo reinicia la maduración")
	# Tope por gobierno.
	m.estado.extra["evolucion"]["crisis"][str(m.estado.ciclo)] = 99
	ev.amanecer()
	_check(int(m.estado.extra["evolucion"]["exp"][str(m.estado.ciclo)]) == int(ce["tope_por_gobierno"]), "la experiencia por gobierno tiene tope")
	_check(m.estado.calcular_huella() != h0, "la experiencia queda en el estado")
	# Nodos de personaje: con experiencia y puntos se compra Curtido.
	m.estado.carrera.append({"ciclo": 0, "resultado": "fin_mandato", "puntaje": 3500, "aprobacion": 50.0, "turnos": 208})
	_check(ev.experiencia() >= int(leyes["puntos_habilidad"]["nodos"]["pj_curtido"]["exp_min"]), "un gobierno completo suma experiencia")
	_check(bool(m.mod.habilidad.comprar("pj_curtido")["ok"]), "con experiencia se compra Curtido")
	# Cambio de estilo entre gobiernos.
	_check(String(ev.cambiar_estilo("ejecutivo").get("razon", "")) == "evo_solo_entre_gobiernos", "gobernando no se usa el cambio entre gobiernos")
	m.estado.etapa = "oposicion"
	var disp := ev.disponible()
	_check(bool(ev.cambiar_estilo("ejecutivo")["ok"]) and m.mod.personaje.estilo() == "ejecutivo", "entre gobiernos se cambia de estilo")
	_check(ev.disponible() == disp - int(ce["costo_cambio_estilo_exp"]), "el cambio cuesta experiencia")
	_check(String(ev.cambiar_estilo("carismatico").get("razon", "")) == "evo_estilo_usado", "un solo cambio por periodo")
	# Maduración de rasgos.
	m.estado.extra["evolucion"]["ult_rev"] = m.eventos.semana_abs() - int(ce["semanas_madurar_rasgo"])
	_check(ev.madurado() and is_equal_approx(ev.factor_contra(), float(ce["factor_contra_madurado"])), "los rasgos maduran")
	var md1 := MotorPersonaje.mods({"etapas": {}, "rasgos": ["tecnico"]}, leyes["personaje"])
	var md2 := MotorPersonaje.mods({"etapas": {}, "rasgos": ["tecnico"]}, leyes["personaje"], ev.factor_contra())
	_check(float(md2["aprobacion"]) > float(md1["aprobacion"]) and float(md2["fiscal"]) == float(md1["fiscal"]), "madurar atenúa el contra y no el pro")
	# Replay: el cambio entre gobiernos se reproduce solo si es válido.
	m.estado.extra["evolucion"]["cambio"] = 0
	m.mod.reproducir({"modulo": "evolucion", "accion": "estilo", "a": "carismatico", "b": ""})
	_check(m.mod.personaje.estilo() == "carismatico", "el replay aplica un cambio válido")
	m.mod.reproducir({"modulo": "evolucion", "accion": "estilo", "a": "confrontacional", "b": ""})
	_check(m.mod.personaje.estilo() == "carismatico", "el replay ignora un cambio inválido")
	# Guardado completo con personaje: replay idéntico.
	var m2 := _gobierno(datos, pj)
	for _s in range(6):
		m2.terminar_turno()
	var g: Dictionary = JSON.parse_string(JSON.stringify(m2.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m2.estado.calcular_huella() and rep.mod.evolucion.experiencia() == m2.mod.evolucion.experiencia(), "el replay da la misma experiencia")
	if _fallos == 0:
		print("PRUEBA DE EVOLUCION DEL PERSONAJE SUPERADA")
	quit(1 if _fallos > 0 else 0)
