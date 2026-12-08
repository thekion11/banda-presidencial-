extends SceneTree
## Fuzz de interfaz TOTAL con letra ×1,5 y pantalla 360×640 (ancho lógico 390, alto 693): toques, deslizamientos, doble toque, pellizcos (MagnifyGesture), rueda, Escape, botón atrás de
## Android y pausa, por el camino real de entrada (Input.parse_input_event + root.get_final_transform). Además «teletransporta» a pantallas profundas (día de gobierno, baúl de balas, Gabinete ›
## Fondos, Congreso/agenda, Nación, Comité, mapa urbano, elección, transición del gabinete y pantalla de fin) para que el azar las alcance. Invariantes: sin errores de script (la salida no
## debe traer «SCRIPT ERROR», lo comprueba quien lo lanza), la pantalla actual siempre existe, los indicadores son finitos, SIEMPRE hay salida (algún botón visible y activo, o el botón atrás
## cambia de pantalla) tras cada ráfaga, y no se acumulan nodos huérfanos. Respalda y restaura los archivos de usuario.
## Uso: godot --headless --path . -s tests/fuzz_ui_total.gd -- [pasos=900] [semilla=7300]

const ARCHIVOS := ["guardado.json", "guardado.cache", "guardado.bak", "ultima_config.json", "guardado_descartado.json"]
const ALTO := 693  # 360×640 con ancho lógico 390
var _fallos := 0
var _pasos := 0
var _saltos := {}
var _pantallas := {}
var _datos: Dictionary
var _huerfanos_ini := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		if _fallos <= 25:
			print("FALLO UI TOTAL: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 900
	var s0 := int(a[1]) if a.size() > 1 else 7300
	_datos = Datos.cargar_todo()
	for f in ARCHIVOS:
		if FileAccess.file_exists("user://" + f):
			DirAccess.rename_absolute(ProjectSettings.globalize_path("user://" + f), ProjectSettings.globalize_path("user://" + f + ".bak_uit"))
	Tutorial.ruta = "user://preferencias_uit.json"
	Ajustes.escala_prueba = 1.5
	Movimiento.forzado = 1
	root.content_scale_size = Vector2i(390, ALTO)
	var rng := RandomNumberGenerator.new()
	rng.seed = s0
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	_huerfanos_ini = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	for i in range(n):
		if main._pantalla == null or not is_instance_valid(main._pantalla):
			_check(false, "paso %d: la pantalla actual no existe" % i)
			break
		await _paso(main, rng, i)
		_pasos += 1
		if i % 4 == 0:
			await process_frame
		_inv(main, i)
		if i % 25 == 24:
			await _salida(main, i)
		if i % 150 == 149 and main.motor == null:
			main._repetir_ultima()
			await process_frame
	main.queue_free()
	for _k in range(4):
		await process_frame
	var huerfanos := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	_check(huerfanos <= _huerfanos_ini + 40, "nodos huérfanos acumulados: %d (al inicio %d)" % [huerfanos, _huerfanos_ini])
	Ajustes.escala_prueba = 0.0
	Movimiento.forzado = -1
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	for f in ARCHIVOS:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + f))
		if FileAccess.file_exists("user://" + f + ".bak_uit"):
			DirAccess.rename_absolute(ProjectSettings.globalize_path("user://" + f + ".bak_uit"), ProjectSettings.globalize_path("user://" + f))
	print("FUZZ UI TOTAL %s (%d pasos; saltos %s; %d pantallas distintas: %s; huérfanos %d→%d; %d fallos)" % ["OK" if _fallos == 0 else "CON FALLOS", _pasos, str(_saltos), _pantallas.size(), ", ".join(_pantallas.keys()), _huerfanos_ini, huerfanos, _fallos])
	quit(1 if _fallos > 0 else 0)


func _tx(p: Vector2) -> Vector2:
	return root.get_final_transform() * p


func _toque(p: Vector2, pulsado: bool, dedo: int = 0) -> void:
	var e := InputEventScreenTouch.new()
	e.index = dedo
	e.pressed = pulsado
	e.position = _tx(p)
	Input.parse_input_event(e)


func _arrastre(a: Vector2, b: Vector2, pasos: int) -> void:
	_toque(a, true)
	for k in range(1, pasos + 1):
		var d := InputEventScreenDrag.new()
		d.index = 0
		d.position = _tx(a.lerp(b, float(k) / pasos))
		d.relative = (b - a) / pasos
		Input.parse_input_event(d)
	_toque(b, false)


func _controles(main: Node) -> Array[Control]:
	var r: Array[Control] = []
	for c in main.find_children("*", "Control", true, false):
		if (c as Control).is_visible_in_tree() and (c is BaseButton or c is LineEdit or c is OptionButton or c is ScrollContainer):
			var rc := (c as Control).get_global_rect()
			if rc.size.x > 2.0 and rc.size.y > 2.0:
				r.append(c)
	return r


func _pos_al_azar(rng: RandomNumberGenerator) -> Vector2:
	return Vector2(rng.randf() * 390.0, rng.randf() * float(ALTO))


func _paso(main: Node, rng: RandomNumberGenerator, i: int) -> void:
	var t := rng.randf()
	var cs := _controles(main)
	if t < 0.05:
		await _saltar(main, rng)
	elif t < 0.40 and not cs.is_empty():
		var p := cs[rng.randi_range(0, cs.size() - 1)].get_global_rect().get_center()
		_toque(p, true)
		_toque(p, false)
	elif t < 0.50:
		var p2 := _pos_al_azar(rng)
		_toque(p2, true)
		_toque(p2, false)
	elif t < 0.58 and not cs.is_empty():
		var p3 := cs[rng.randi_range(0, cs.size() - 1)].get_global_rect().get_center()  # doble toque (juega una carta)
		for _k in range(2):
			_toque(p3, true)
			_toque(p3, false)
	elif t < 0.72:
		_arrastre(_pos_al_azar(rng), _pos_al_azar(rng), rng.randi_range(2, 8))
	elif t < 0.78 and not cs.is_empty():  # deslizar hacia arriba desde un control (jugar carta / cerrar hoja)
		var p4 := cs[rng.randi_range(0, cs.size() - 1)].get_global_rect().get_center()
		_arrastre(p4, p4 + Vector2(0, -rng.randf_range(60.0, 320.0)), 6)
	elif t < 0.85:  # pellizco
		var m := InputEventMagnifyGesture.new()
		m.position = _tx(_pos_al_azar(rng))
		m.factor = [0.5, 0.8, 1.25, 2.0, 4.0][rng.randi_range(0, 4)]
		Input.parse_input_event(m)
	elif t < 0.90:
		var w := InputEventMouseButton.new()
		w.button_index = MOUSE_BUTTON_WHEEL_UP if rng.randf() < 0.5 else MOUSE_BUTTON_WHEEL_DOWN
		w.position = _tx(_pos_al_azar(rng))
		w.pressed = true
		Input.parse_input_event(w)
	elif t < 0.93:
		var k := InputEventKey.new()
		k.keycode = KEY_ESCAPE
		k.pressed = true
		Input.parse_input_event(k)
	elif t < 0.97:
		if not (main._pantalla is PantallaMenu):
			root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	else:
		main._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		main._notification(Node.NOTIFICATION_APPLICATION_RESUMED)


func _gobierno(semilla: int) -> MotorTurno:
	var m := AyudaV2.gobierno(_datos, semilla)
	m.elegir_gabinete(m.estado.gabinete.duplicate())  # transición presidencial ya confirmada
	return m


func _saltar(main: Node, rng: RandomNumberGenerator) -> void:
	var destinos := ["gobierno", "baul", "fondos", "congreso", "nacion", "comite", "urbano", "eleccion", "transicion", "fin"]
	var d: String = destinos[rng.randi_range(0, destinos.size() - 1)]
	var en_dia: bool = main._pantalla is PantallaDia and main.motor != null and main.motor.estado.etapa == "gobierno"
	if d in ["baul", "fondos", "congreso", "nacion", "comite", "urbano"] and not en_dia:
		d = "gobierno"
	_saltos[d] = int(_saltos.get(d, 0)) + 1
	var sem := rng.randi_range(1, 99999)
	match d:
		"gobierno":
			main.motor = _gobierno(sem)
			main.mostrar_dia()
		"baul":
			main._pantalla._abrir_baul()
		"fondos":
			main._pantalla._abrir_panel("gabinete")  # Hacienda (antes la pestaña «Fondos»)
			var bh := main._pantalla.find_child("Hoja_hacienda", true, false) as Button
			if bh != null:
				bh.pressed.emit()
		"congreso":
			main._pantalla._abrir_panel("congreso")
		"nacion":
			main._pantalla._abrir_panel("nacion")
		"comite":
			main._pantalla._abrir_panel("comite")
		"urbano":
			main._pantalla._abrir_urbano()
		"eleccion", "transicion":
			var resp: Array[Dictionary] = []
			for p in _datos["ideologia"]["preguntas"]:
				resp.append(p["opciones"][rng.randi_range(0, 2)])
			var m := Partida.crear(_datos, sem, GeneradorPartido.construir_partido("UI", "UIT", "metropolitana", resp, _datos["ideologia"]))
			var r2 := RandomNumberGenerator.new()
			r2.seed = sem
			for _s in range(int(_datos["leyes"]["hemiciclo"]["semanas_campana"])):
				Bots.jugar_turno(m, "codicioso", r2)
				m.terminar_turno()
			main.motor = m
			if d == "transicion":
				var r := m.resolver_eleccion_presidencial()
				if bool(r["balotaje"]) or bool(r["electo"]):
					m.iniciar_turno()
			main.mostrar_dia()
		"fin":
			var m2 := _gobierno(sem)
			m2.mandato.finalizar("crisis")
			main.motor = m2
			main.mostrar_dia()
	await process_frame
	await process_frame


func _inv(main: Node, i: int) -> void:
	_check(main._pantalla != null and is_instance_valid(main._pantalla), "paso %d: pantalla nula o liberada" % i)
	if main._pantalla == null or not is_instance_valid(main._pantalla):
		return
	var nombre: String = main._pantalla.get_script().get_global_name() if main._pantalla.get_script() != null else main._pantalla.get_class()
	_pantallas[nombre] = true
	if main.motor != null:
		for k in main.motor.estado.indicadores:
			_check(is_finite(float(main.motor.estado.indicadores[k])), "paso %d: indicador %s no finito" % [i, k])


func _salida(main: Node, i: int) -> void:
	## Nunca un callejón sin salida: debe haber algo tocable y activo.
	await process_frame
	if main._pantalla == null or not is_instance_valid(main._pantalla):
		return
	var activos := 0
	for c in main.find_children("*", "BaseButton", true, false):
		var b := c as BaseButton
		if b.is_visible_in_tree() and not b.disabled and b.get_global_rect().size.x > 8.0 and b.get_global_rect().size.y > 8.0:
			activos += 1
	if activos == 0:
		var antes: Node = main._pantalla
		if not (antes is PantallaMenu):
			root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await process_frame
		await process_frame
		_check(main._pantalla != antes, "paso %d: soft-lock en %s (ningún botón activo y el botón atrás no cambia de pantalla)" % [i, str(antes.get_script().get_global_name()) if antes.get_script() != null else antes.get_class()])
