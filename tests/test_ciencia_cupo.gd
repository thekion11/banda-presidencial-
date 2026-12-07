extends SceneTree
## V3-25 (sistemas v3, B y C): el 2º cupo de investigación lo abre el nodo «Ciencia» del árbol de habilidades (con tope cupos_max);
## la pestaña «Ciencia» del panel Gabinete existe en gobierno, muestra los cupos y no existe en campaña.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	_correr.call_deferred()


func _tiene_tab(g: Node, texto: String) -> bool:
	for b in g.find_children("*", "Button", true, false):
		if (b as Button).text == texto:
			return true
	return false


func _correr() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["tecnologias"]
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var rng := RandomNumberGenerator.new()
	var m: MotorTurno = null
	for sd in range(7710, 7730):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Cie", "CIE", "metropolitana", resp, datos["ideologia"]))
		if sd == 7710:
			PanelGestion.pestana = "ciencia"
			var g0 := PanelGestion.crear(m, func(_t: String) -> void: pass, func() -> void: pass)
			_check(not _tiene_tab(g0, "Ciencia") and PanelGestion.pestana != "ciencia", "en campaña no hay pestaña Ciencia")
			g0.free()
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var mt: MotorTecnologias = m.mod.tecnologias
	_check(mt.cupos() == int(cfg["cupos_base"]), "sin el nodo Ciencia hay cupos_base")
	_check(bool(mt.iniciar("ciberseguridad")["ok"]), "se inicia el primer programa")
	_check(String(mt.iniciar("clave_unica")["razon"]) == "tec_sin_cupo", "sin el nodo no hay 2º cupo")
	# Puntos de legado de un gobierno anterior (anotado a mano) y compra del nodo por la entrada «ext».
	m.estado.partido["dificultad"] = "normal"
	m.estado.carrera.append({"ciclo": 0, "resultado": "fin_mandato", "puntaje": 3500, "aprobacion": 50.0, "turnos": 208})
	var h := m.mod.habilidad
	_check(bool(h.comprar("ges_1")["ok"]) and bool(h.comprar("ges_ciencia")["ok"]), "se compra el nodo Ciencia")
	_check(mt.cupos() == mini(int(cfg["cupos_base"]) + 1, int(cfg["cupos_max"])), "el nodo Ciencia suma un cupo")
	_check(mt.cupos() <= int(cfg["cupos_max"]), "respeta cupos_max")
	_check(bool(mt.iniciar("clave_unica")["ok"]), "con el nodo se inicia un 2º programa a la vez")
	_check(mt.activos().size() == 2, "dos programas en curso")
	_check(String(mt.iniciar("fibra_austral")["razon"]) == "tec_sin_cupo", "no hay 3er cupo")
	# Interfaz: pestaña Ciencia con el cupo en curso y las filas de tecnologías (zonas táctiles ≥ 44 px).
	PanelGestion.pestana = "ciencia"
	var g := PanelGestion.crear(m, func(_t: String) -> void: pass, func() -> void: pass)
	_check(_tiene_tab(g, "Ciencia"), "en gobierno hay pestaña Ciencia")
	var cupo := g.find_child("CuposCiencia", true, false) as Label
	_check(cupo != null and cupo.text == "En curso: 2 de %d programas" % mt.cupos(), "la pestaña muestra los cupos del motor")
	var filas := 0
	for b in g.find_children("Tec_*", "Button", true, false):
		filas += 1
		_check((b as Button).custom_minimum_size.y >= 44.0, "fila táctil ≥ 44 px")
	_check(filas == (cfg["catalogo"] as Array).size(), "una fila por tecnología")
	g.free()
	# Fondos ya no repite la sección.
	PanelGestion.pestana = "fondos"
	var gf := PanelGestion.crear(m, func(_t: String) -> void: pass, func() -> void: pass)
	_check(gf.find_child("SeccionCiencia", true, false) == null, "Fondos ya no lleva la sección Ciencia")
	gf.free()
	PanelGestion.pestana = "gabinete"
	if _fallos == 0:
		print("OK test_ciencia_cupo")
	quit(1 if _fallos > 0 else 0)
