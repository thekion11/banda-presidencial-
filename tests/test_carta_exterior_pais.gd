extends SceneTree
## §EE (dueño, 8-dic-2026: «3 a»): una carta de relaciones exteriores se arrastra sobre un país del mapa del continente y se juega
## sobre ese país. Solo esas cartas; el replay de la entrada «destino» deja el mismo país; el mapa acepta y rechaza bien el arrastre.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO EXTERIOR: ", msg)


func _motor(datos: Dictionary) -> MotorTurno:
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var m := Partida.crear(datos, 91, GeneradorPartido.construir_partido("Ext", "EXT", "metropolitana", resp, datos["ideologia"]))
	m.estado.pa_actual = 10
	return m


func _carta(datos: Dictionary, id: String) -> Dictionary:
	for c in datos["cartas"]:
		if String(c["id"]) == id:
			return c.duplicate(true)
	return {}


func _init() -> void:
	var datos := Datos.cargar_todo()
	var m := _motor(datos)
	var ext := _carta(datos, "ext_corredor_argentina")
	_check(not ext.is_empty(), "existe la carta exterior de prueba")
	var per0 := m.mod.mundo.relacion("PER")
	var arg0 := m.mod.mundo.relacion("ARG")
	m.estado.mano.append(ext)
	var r := m.mod.mundo.jugar_exterior(m.estado.mano.size() - 1, "PER")
	_check(bool(r.get("ok", false)), "se juega sobre Perú: %s" % [r])
	_check(m.mod.mundo.relacion("PER") > per0 and is_equal_approx(m.mod.mundo.relacion("ARG"), arg0), "la relación sube con Perú, no con Argentina")
	_check(m.eventos.gestiones_exteriores().has("PER"), "el alfiler queda en Perú")
	var ult: Dictionary = m.estado.entradas[-1]
	_check(String(ult["tipo"]) == "ext" and String(ult["accion"]) == "destino" and String(ult["a"]) == "PER", "el guardado registra el destino después de la jugada")
	_check(ValidarGuardado.guardado_valido(JSON.parse_string(JSON.stringify(m.estado.exportar_guardado()))), "guardado válido")
	# replay de la entrada: una jugada normal de la misma carta queda en Perú al reproducir «destino»
	var m2 := _motor(datos)
	m2.estado.mano.append(ext.duplicate(true))
	m2.jugar_carta(m2.estado.mano.size() - 1)
	_check(m2.eventos.gestiones_exteriores().has("ARG"), "sin destino la carta va a su país de siempre")
	m2.mod.reproducir({"modulo": "mundo", "accion": "destino", "a": "PER", "b": String(ext["id"])})
	_check(m2.eventos.gestiones_exteriores().has("PER") and not m2.eventos.gestiones_exteriores().has("ARG"), "el replay mueve la gestión a Perú")
	# solo cartas exteriores
	var otra := -1
	for i in range(m.estado.mano.size()):
		if not (m.estado.mano[i] as Dictionary).has("exterior"):
			otra = i
			break
	if otra >= 0:
		_check(String(m.mod.mundo.jugar_exterior(otra, "PER").get("razon", "")) == "mundo_carta_no_exterior", "una carta que no es exterior no se suelta sobre un país")
	m.estado.mano.append(ext.duplicate(true))
	_check(String(m.mod.mundo.jugar_exterior(m.estado.mano.size() - 1, "CHL").get("razon", "")) == "mundo_opcion_invalida", "Chile no es destino")
	_check(Razones.texto({"razon": "mundo_carta_no_exterior"}) != "", "la razón tiene texto")
	# el mapa: acepta solo datos de carta exterior
	var mapa := MapaContinente.new()
	mapa.size = Vector2(390, 400)
	mapa.cargar(PanelNacionCompleto.datos_sudamerica(), PanelNacionCompleto.datos_vecinos())
	mapa.al_soltar_carta = func(_i: int, _iso: String) -> void: pass
	var punto := Vector2(-1, -1)
	for y in range(0, 400, 4):
		for x in range(0, 280, 4):
			if mapa.iso_en(Vector2(x, y)) == "PER":
				punto = Vector2(x, y)
				break
		if punto.x >= 0:
			break
	_check(punto.x >= 0, "Perú está en el mapa")
	_check(mapa._can_drop_data(punto, {"carta_exterior": true, "idx": 0}), "acepta una carta exterior sobre Perú")
	_check(not mapa._can_drop_data(punto, {"idx": 0}), "rechaza cualquier otra cosa")
	var f := FichasExteriores.crear(m)
	_check(f.get_child_count() == m.estado.mano.filter(func(c: Dictionary) -> bool: return c.has("exterior")).size(), "una ficha por carta exterior de la mano")
	f.free()
	mapa.free()
	LiberarMotor.liberar(m)
	LiberarMotor.liberar(m2)
	if _fallos == 0:
		print("EXTERIOR OK")
	quit(0 if _fallos == 0 else 1)
