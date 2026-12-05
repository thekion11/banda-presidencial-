extends SceneTree
## Parte informativa de la prueba de aguante: con ventana real (xvfb, gl_compatibility) recorre todas las pantallas de la interfaz una y otra vez
## (RecorridoUI: menú, partido, gabinete, días, paneles, eventos, votación, elección y fin) durante M minutos y mide el tiempo de cada cuadro,
## los FPS, la RSS y los objetos vivos por vuelta. En xvfb el rasterizado es por software: las cifras no valen
## para el teléfono, sirven para comparar entre versiones y para ver si algo se degrada con el tiempo. No falla salvo que no pueda medir.
## Arranque y cierre de Main fuera de la cuenta: cada vuelta crea un Main nuevo (Datos.cargar_todo, ~120-190 ms, y el menú)
## y lo libera al final (~60 ms). En el juego eso pasa una sola vez por sesión, así que esos cuadros no entran en los
## percentiles ni en los FPS (que se calculan con los cuadros medidos: Engine.get_frames_per_second mezclaría el segundo del
## arranque con los siguientes): se informan aparte («arranque» y «cierre», ms por vuelta) para que el costo siga a la vista.
## Uso: xvfb-run -a godot --path . --rendering-method gl_compatibility --resolution 390x844 -s tools/prueba_aguante_fps.gd -- [minutos] [salida.md]

var _ms: PackedFloat32Array = PackedFloat32Array()
var _fps: PackedFloat32Array = PackedFloat32Array()
var _fps_motor: PackedFloat32Array = PackedFloat32Array()  # Engine.get_frames_per_second cada 30 cuadros, con arranque y cierre (la cifra de antes, para comparar)
var _ultimo := 0
var _main: Node = null
var _medir := false  # falso desde que se libera un Main hasta que el siguiente muestra el menú (arranque y cierre, aparte)
var _aparte := 0.0  # ms de los cuadros de arranque y cierre de la vuelta en curso
var _ventana := 0.0  # ms de los cuadros medidos del último segundo (FPS = cuadros / segundo, solo con cuadros medidos)
var _ini_ventana := 0  # índice en _ms del primer cuadro de la ventana


func _init() -> void:
	_correr.call_deferred()


func _cuadro() -> void:
	var t := Time.get_ticks_usec()
	var ms := (t - _ultimo) / 1000.0
	if _ultimo > 0 and not _medir:
		_aparte += ms
	elif _ultimo > 0 and _ms.size() < 2000000:
		_ms.append(ms)
		_ventana += ms
		while _ventana > 1000.0 and _ini_ventana < _ms.size() - 1:
			_ventana -= _ms[_ini_ventana]
			_ini_ventana += 1
		if _ms.size() % 30 == 0 and _ventana >= 500.0:
			_fps.append((_ms.size() - _ini_ventana) * 1000.0 / _ventana)
	_ultimo = t
	if Engine.get_process_frames() % 30 == 0:
		_fps_motor.append(Engine.get_frames_per_second())


func _visitar(main: Node, nombre: String) -> void:
	_main = main
	if nombre == "fin de partida":  # lo que sigue es el cierre de Main (se libera para la vuelta siguiente)
		_medir = false
	elif not _medir:  # primer paso (el menú ya armado): desde el cuadro siguiente se mide
		_medir = true


func _rss_mb() -> float:
	var f := FileAccess.open("/proc/self/status", FileAccess.READ)
	while f != null and not f.eof_reached():
		var l := f.get_line()
		if l.begins_with("VmRSS:"):
			return float(l.split(" ", false)[1]) / 1024.0
	return 0.0


func _pct(a: PackedFloat32Array, p: float) -> float:
	if a.is_empty():
		return 0.0
	var b := a.duplicate()
	b.sort()
	return b[mini(b.size() - 1, int(p * b.size()))]


func _correr() -> void:
	var args := OS.get_cmdline_user_args()
	var minutos := float(args[0]) if args.size() > 0 else 3.0
	var salida := String(args[1]) if args.size() > 1 else ""
	for a in ["guardado.json", "guardado.cache", "guardado.bak", "ultima_config.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + a))
	process_frame.connect(_cuadro)
	var t0 := Time.get_ticks_msec()
	var vueltas := 0
	var filas: Array[String] = []
	var aparte := PackedFloat32Array()
	while Time.get_ticks_msec() - t0 < minutos * 60000.0:
		var n0 := _ms.size()
		_aparte = 0.0
		await RecorridoUI.recorrer(self, _visitar)
		if _main != null and is_instance_valid(_main):
			_main.queue_free()
			_main = null
		for _k in range(3):
			await process_frame
		vueltas += 1
		var tramo := _ms.slice(n0)
		var prom := 0.0
		for x in tramo:
			prom += x
		prom /= maxf(1.0, tramo.size())
		aparte.append(_aparte)
		var fila := "| %d | %d | %.1f | %.1f | %.0f | %.1f | %d | %d |" % [vueltas, tramo.size(), prom, _pct(tramo, 0.95), _aparte, _rss_mb(), int(Performance.get_monitor(Performance.OBJECT_COUNT)),
				int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))]
		filas.append(fila)
		print("FPS vuelta ", fila)
	process_frame.disconnect(_cuadro)
	print("Nodos huérfanos al terminar (para ubicar fugas):")
	Node.print_orphan_nodes()
	var L: Array[String] = ["## Prueba de aguante con ventana (informativa)", "",
			"- %.1f min, %d vueltas por toda la interfaz, %d cuadros medidos (xvfb, rasterizado por software)" % [(Time.get_ticks_msec() - t0) / 60000.0, vueltas, _ms.size()],
			"- ms por cuadro: p50 %.1f · p95 %.1f · p99 %.1f · máx %.1f" % [_pct(_ms, 0.5), _pct(_ms, 0.95), _pct(_ms, 0.99), _pct(_ms, 1.0)],
			"- FPS (cuadros medidos por segundo, ventana móvil de 1 s; misma definición que Engine.get_frames_per_second sin el arranque): p5 %.0f · p50 %.0f" % [_pct(_fps, 0.05), _pct(_fps, 0.5)],
			"- FPS como antes (Engine.get_frames_per_second cada 30 cuadros, con arranque y cierre de Main): p5 %.0f · p50 %.0f" % [_pct(_fps_motor, 0.05), _pct(_fps_motor, 0.5)],
			"- Aparte, arranque y cierre de Main por vuelta (Datos.cargar_todo, menú y liberación; en el juego, una vez por sesión): p50 %.0f ms · máx %.0f ms" % [_pct(aparte, 0.5), _pct(aparte, 1.0)], "",
			"| vuelta | cuadros | ms prom | ms p95 | arranque y cierre ms | RSS MB | objetos | huérfanos |", "|---|---|---|---|---|---|---|---|"]
	L.append_array(filas)
	var md := "\n".join(L) + "\n"
	print(md)
	if salida != "":
		var f := FileAccess.open(salida, FileAccess.WRITE)
		if f != null:
			f.store_string(md)
	quit(0 if not _ms.is_empty() else 1)
