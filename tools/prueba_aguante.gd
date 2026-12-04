extends SceneTree
## Prueba de aguante (soak) del motor, sin interfaz: juega partidas seguidas con bots y acciones al azar durante N turnos o M minutos y busca errores,
## fugas de memoria y lentitud. Tras cada turno revisa invariantes (AyudaInvariantes + indicadores finitos en 0..100, aprobación regional, cámaras del
## Congreso que suman su total, estado no nulo); mide ms por turno, memoria estática, objetos, nodos y nodos huérfanos; captura los errores del motor y de
## script con su pila (Logger de Godot) y cada 10 partidas comprueba que el guardado se reproduce idéntico.
## Informa cada 50 turnos y al final escribe un resumen (JSON y Markdown) en la carpeta de salida.
## Uso: godot --headless --path . -s tools/prueba_aguante.gd -- [--minutos 60] [--turnos 0] [--semilla 1] [--salida /ruta] [--informe 50]
##   --turnos 0 = sin límite de turnos (manda el tiempo); --minutos 0 = sin límite de tiempo (mandan los turnos). Si los dos son 0: 200 turnos.
## Código de salida: 0 bien; 1 invariantes rotos, errores de script o del motor, turno abortado o replay distinto; 2 fuga de memoria u objetos sobre el umbral.

const POLITICAS := ["azar", "azar", "humano", "codicioso", "completo", "experto", "legislador", "estratega", "ahorrador", "pasivo"]
const DIFICULTADES := ["facil", "normal", "dificil"]
const MAX_TURNOS_PARTIDA := 900
const CALENTAMIENTO_PARTIDAS := 3
const TOPE_OBJETOS := 5000  # crecimiento ajustado (recta) de objetos vivos entre partidas, tras el calentamiento
const TOPE_MEMORIA_MB := 64.0  # crecimiento ajustado de la memoria estática entre partidas
const MS_CUBETA := 0.05
const CUBETAS := 40000  # histograma hasta 2000 ms por turno (no se guarda cada turno: en una hora serían millones)


const Informe := preload("res://tools/prueba_aguante_informe.gd")


var _datos: Dictionary
var _huella := ""
var _reg: Informe.Registro
var _minutos := 0.0
var _max_turnos := 0
var _semilla0 := 1
var _salida := ""
var _cada := 50

var _m: MotorTurno = null
var _rng := RandomNumberGenerator.new()
var _semilla := 0
var _politica := ""
var _turnos_partida := 0
var _en_turno := false
var _paso := ""

var _t0 := 0
var _turnos := 0
var _partidas := 0
var _gobernadas := 0
var _replays := 0
var _finales := {}
var _fallos: Array = []  # {texto, veces, primera}
var _fallos_idx := {}
var _n_fallos := 0
var _abortados: Array = []
var _hist := PackedInt32Array()
var _ms_max := 0.0
var _ms_max_ctx := ""
var _ms_suma := 0.0
var _muestras: Array = []  # entre partidas: {partida, t, mem, obj, nodos, huerfanos, rss}
var _bloque_ms := 0.0
var _bloque_n := 0
var _primera_ventana := -1.0  # ms promedio de los primeros 2000 turnos
var _ultima_ventana: Array = []  # ms promedio por bloque de informe


func _arg(args: PackedStringArray, nombre: String, defecto: String) -> String:
	for i in range(args.size()):
		if args[i] == nombre and i + 1 < args.size():
			return args[i + 1]
		if args[i].begins_with(nombre + "="):
			return args[i].substr(nombre.length() + 1)
	return defecto


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	_minutos = float(_arg(args, "--minutos", "0"))
	_max_turnos = int(_arg(args, "--turnos", "0"))
	_semilla0 = int(_arg(args, "--semilla", "1"))
	_cada = maxi(1, int(_arg(args, "--informe", "50")))
	_salida = _arg(args, "--salida", ProjectSettings.globalize_path("user://prueba_aguante"))
	if _minutos <= 0.0 and _max_turnos <= 0:
		_max_turnos = 200
	DirAccess.make_dir_recursive_absolute(_salida)
	_reg = Informe.Registro.new()
	OS.add_logger(_reg)
	_hist.resize(CUBETAS)
	_datos = Datos.cargar_todo()
	_huella = Datos.huella(_datos)
	_semilla = _semilla0 - 1
	_t0 = Time.get_ticks_msec()
	print("AGUANTE inicio: minutos=%s turnos=%d semilla=%d salida=%s" % [_minutos, _max_turnos, _semilla0, _salida])
	print("AGUANTE turno | partida | semilla | etapa | ms prom (bloque) | ms máx | mem estática MB | objetos | nodos | huérfanos | errores")
	_muestra()
	_nueva_partida()


func _fallo(texto: String, ctx: String) -> void:
	_n_fallos += 1
	if _fallos_idx.has(texto):
		_fallos[_fallos_idx[texto]]["veces"] += 1
		return
	if _fallos.size() >= 200:
		return
	_fallos_idx[texto] = _fallos.size()
	_fallos.append({"texto": texto, "veces": 1, "primera": ctx})
	print("FALLO AGUANTE: [%s] %s" % [ctx, texto])


func _ctx() -> String:
	return "semilla %d (%s) turno %d de la partida, %s" % [_semilla, _politica, _turnos_partida, _m.estado.etapa if _m != null and _m.estado != null else "?"]


func _nueva_partida() -> void:
	_semilla += 1
	_rng.seed = _semilla * 7919 + 13
	_politica = POLITICAS[_rng.randi_range(0, POLITICAS.size() - 1)]
	var resp: Array[Dictionary] = []
	for p in _datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][_rng.randi_range(0, 2)])
	var partido := GeneradorPartido.construir_partido("Aguante", "AGU", "metropolitana", resp, _datos["ideologia"])
	partido["dificultad"] = DIFICULTADES[_rng.randi_range(0, 2)]
	_m = Partida.crear(_datos, _semilla, partido)
	_turnos_partida = 0
	_reg.contexto = "semilla %d (%s, %s)" % [_semilla, _politica, partido["dificultad"]]


func _cerrar_partida(motivo: String) -> void:
	_partidas += 1
	var e := _m.estado
	_finales[motivo] = int(_finales.get(motivo, 0)) + 1
	if _partidas % 10 == 0 and motivo != "abortada":
		_paso = "replay"
		var g: Dictionary = JSON.parse_string(JSON.stringify(e.exportar_guardado(_huella)))
		var r := Partida.reproducir(_datos, g)
		_replays += 1
		if r.estado.calcular_huella() != e.calcular_huella():
			_fallo("el replay del guardado NO es idéntico", _ctx())
		r.cerrar()
	_m.cerrar()
	_m = null
	_muestra()
	_nueva_partida()


func _muestra() -> void:
	_muestras.append({"partida": _partidas, "turno": _turnos, "t": (Time.get_ticks_msec() - _t0) / 1000.0,
			"mem": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, "obj": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
			"nodos": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), "huerfanos": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
			"rss": _rss_mb()})


func _rss_mb() -> float:
	var f := FileAccess.open("/proc/self/status", FileAccess.READ)
	if f == null:
		return 0.0
	while not f.eof_reached():
		var l := f.get_line()
		if l.begins_with("VmRSS:"):
			return float(l.split(" ", false)[1]) / 1024.0
	return 0.0


func _accion_extra() -> void:
	## Acciones válidas o casi válidas fuera de lo que hacen los bots (también algunas inválidas: deben rechazarse sin romper nada).
	var m := _m
	var e := m.estado
	match _rng.randi_range(0, 9):
		0:
			m.jugar_carta(_rng.randi_range(-1, 6), "", "")
		1:
			if not e.gabinete.is_empty():
				m.delegar_carta(_rng.randi_range(0, 5), String(e.gabinete[_rng.randi_range(0, e.gabinete.size() - 1)]))
		2:
			var metas := m.movimientos.metas_disponibles()
			if not metas.is_empty():
				m.buscar_meta(String(metas[_rng.randi_range(0, metas.size() - 1)]["id"]))
		3:
			var sectores: Array = e.indices_sector.keys()
			if not sectores.is_empty():
				m.ajustar_sector(String(sectores[_rng.randi_range(0, sectores.size() - 1)]), _rng.randi_range(-1, 1))
		4:
			m.reducir_errores()
			m.acelerar_proyecto(_rng.randi_range(0, 3))
		5:
			var ids: Array = m.equipo.asesores.keys()
			var id := String(ids[_rng.randi_range(0, ids.size() - 1)]) if not ids.is_empty() else "x"
			if _rng.randf() < 0.6:
				m.contratar_asesor(id)
			else:
				m.despedir_asesor(id)
		6:
			var ids: Array = m.coalicion.partidos.keys()
			var id := String(ids[_rng.randi_range(0, ids.size() - 1)]) if not ids.is_empty() else "x"
			if _rng.randf() < 0.7:
				m.unirse_coalicion(id)
			else:
				m.salir_coalicion(id)
		7:
			if e.etapa == "gobierno":
				var cat: Array = m.agenda.agenda_catalogo()
				if not cat.is_empty():
					m.agenda.presentar(String(cat[_rng.randi_range(0, cat.size() - 1)]["carta_id"]), ["simple", "suma", "inmediata"][_rng.randi_range(0, 2)])
		8:
			if e.etapa == "gobierno":
				var cat: Array = m.catalogo_leyes["balas_plata"]["catalogo"]
				if not cat.is_empty():
					m.balas.usar(String(cat[_rng.randi_range(0, cat.size() - 1)]["id"]), _rng.randi_range(0, 2), _rng.randf() < 0.5)
		9:
			if e.etapa == "gobierno":
				var filas: Array = m.presupuesto.panel()["ministerios"]
				if not filas.is_empty():
					var f: Dictionary = filas[_rng.randi_range(0, filas.size() - 1)]
					var niv: Array = f.get("niveles_posibles", [])
					if not niv.is_empty():
						m.presupuesto.asignar(String(f["slot"]), String(niv[_rng.randi_range(0, niv.size() - 1)]))


func _invariantes() -> void:
	var m := _m
	var ctx := _ctx()
	if m.estado == null:
		_fallo("estado nulo", ctx)
		return
	var e := m.estado
	for f in AyudaInvariantes.revisar(m, "x"):
		_fallo(String(f).trim_prefix("x: "), ctx)
	for k in e.indicadores:
		var v: Variant = e.indicadores[k]
		if v == null or not (v is float or v is int):
			_fallo("indicador %s nulo o no numérico (%s)" % [k, v], ctx)
			continue
		if not is_finite(float(v)):
			_fallo("indicador %s no finito" % k, ctx)
		elif k != "viviendas_anio" and (float(v) < -0.001 or float(v) > 100.001):
			_fallo("indicador %s fuera de 0..100" % k, ctx)
	for r in e.aprobacion_regional:
		var v := float(e.aprobacion_regional[r])
		if not is_finite(v) or v < -0.001 or v > 100.001:
			_fallo("aprobación regional fuera de 0..100 o no finita", ctx)
	if e.pa_actual < 0:
		_fallo("movimientos negativos", ctx)
	if (e.etapa == "gobierno" or e.etapa == "campana") and e.mano.size() > 5:
		_fallo("mano de más de 5 cartas", ctx)
	if e.etapa == "gobierno" or e.etapa == "oposicion":
		var h: Dictionary = m.catalogo_leyes["hemiciclo"]
		for camara in [false, true]:
			var comp: Dictionary = m.legal.composicion(e, camara)
			var total := int(h["total_diputados"]) if camara else int(h["total_senadores"])
			var nombre := "Cámara" if camara else "Senado"
			if int(comp["propios"]) < 0 or int(comp["aliados"]) < 0 or int(comp["oposicion"]) < 0:
				_fallo("%s: bloque con escaños negativos" % nombre, ctx)
			if int(comp["propios"]) + int(comp["aliados"]) > total:
				_fallo("%s: propios + aliados pasan del total" % nombre, ctx)
			if int(comp["propios"]) + int(comp["aliados"]) + int(comp["oposicion"]) < total and int(comp["oposicion"]) != 0:
				_fallo("%s: los escaños no suman el total de la cámara" % nombre, ctx)


func _turno() -> void:
	## Un turno completo: decisiones de eventos y cartas del bot, acciones extra al azar, cierre e invariantes.
	var m := _m
	var e := m.estado
	_turnos_partida += 1
	if e.etapa == "campana" and e.eleccion_pendiente(int(_datos["leyes"]["hemiciclo"]["semanas_campana"])):
		_paso = "elección"
		m.resolver_eleccion_presidencial()
		if MotorTurno.ETAPAS_JUEGO.has(m.estado.etapa):
			m.iniciar_turno()
		if m.estado.etapa == "gobierno":
			_gobernadas += 1
		return
	_paso = "bot"
	Bots.jugar_turno(m, _politica, _rng)
	_paso = "acciones"
	if _rng.randf() < 0.5:
		for _a in range(_rng.randi_range(1, 4)):
			_accion_extra()
	_paso = "terminar_turno"
	m.terminar_turno()


func _registrar_ms(ms: float) -> void:
	_turnos += 1
	_ms_suma += ms
	_bloque_ms += ms
	_bloque_n += 1
	_hist[mini(int(ms / MS_CUBETA), CUBETAS - 1)] += 1
	if ms > _ms_max:
		_ms_max = ms
		_ms_max_ctx = _ctx()
	if _turnos == 2000:
		_primera_ventana = _ms_suma / 2000.0
	if _turnos % _cada == 0:
		var mem := Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
		_ultima_ventana.append(_bloque_ms / _bloque_n)
		if _ultima_ventana.size() > 40:
			_ultima_ventana.pop_front()
		print("AGUANTE %6d | %5d | %6d | %-9s | %7.3f | %7.2f | %7.1f | %7d | %5d | %3d | %d" % [_turnos, _partidas, _semilla, _m.estado.etapa if _m != null else "-",
				_bloque_ms / _bloque_n, _ms_max, mem, int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
				int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), _reg.errores])
		_bloque_ms = 0.0
		_bloque_n = 0


func _terminado() -> bool:
	if _max_turnos > 0 and _turnos >= _max_turnos:
		return true
	return _minutos > 0.0 and (Time.get_ticks_msec() - _t0) >= _minutos * 60000.0


func _process(_delta: float) -> bool:
	if _en_turno:  # el turno anterior no terminó: un error de script abortó la llamada (Godot sigue en el siguiente cuadro)
		_en_turno = false
		var info := "%s, paso «%s»" % [_ctx(), _paso]
		_abortados.append(info)
		_fallo("turno abortado por un error de script (paso «%s»)" % _paso, info)
		print("AGUANTE turno abortado: ", info)
		if _m != null:
			_cerrar_partida("abortada")
	var limite := Time.get_ticks_usec() + 30000
	while Time.get_ticks_usec() < limite:
		if _terminado():
			_finalizar()
			return true
		if not MotorTurno.ETAPAS_JUEGO.has(_m.estado.etapa):
			_cerrar_partida(_m.estado.etapa)
			continue
		if _turnos_partida >= MAX_TURNOS_PARTIDA:
			_fallo("la partida no termina en %d turnos (bucle)" % MAX_TURNOS_PARTIDA, _ctx())
			_cerrar_partida("bucle")
			continue
		_en_turno = true
		var t := Time.get_ticks_usec()
		_turno()
		_registrar_ms((Time.get_ticks_usec() - t) / 1000.0)
		_paso = "invariantes"
		_invariantes()
		_en_turno = false
	return false


func _percentil(p: float) -> float:
	var objetivo := int(ceil(p * _turnos))
	var acum := 0
	for i in range(CUBETAS):
		acum += _hist[i]
		if acum >= objetivo:
			return (i + 1) * MS_CUBETA
	return _ms_max


func _pendiente(clave: String) -> Dictionary:
	## Recta por mínimos cuadrados de la serie «clave» contra el número de partida, tras el calentamiento. Devuelve pendiente y crecimiento ajustado.
	var xs: Array[float] = []
	var ys: Array[float] = []
	for s in _muestras:
		if int(s["partida"]) >= CALENTAMIENTO_PARTIDAS:
			xs.append(float(s["partida"]))
			ys.append(float(s[clave]))
	var n := xs.size()
	if n < 4:
		return {"n": n, "pendiente": 0.0, "crecimiento": 0.0, "inicio": ys[0] if n > 0 else 0.0, "fin": ys[n - 1] if n > 0 else 0.0, "subidas": 0.0}
	var mx := 0.0
	var my := 0.0
	for i in range(n):
		mx += xs[i]
		my += ys[i]
	mx /= n
	my /= n
	var sxy := 0.0
	var sxx := 0.0
	var subidas := 0
	for i in range(n):
		sxy += (xs[i] - mx) * (ys[i] - my)
		sxx += (xs[i] - mx) * (xs[i] - mx)
		if i > 0 and ys[i] > ys[i - 1]:
			subidas += 1
	var b := sxy / sxx if sxx > 0.0 else 0.0
	return {"n": n, "pendiente": b, "crecimiento": b * (xs[n - 1] - xs[0]), "inicio": ys[0], "fin": ys[n - 1], "subidas": float(subidas) / (n - 1)}


func _finalizar() -> void:
	if _m != null:
		_m.cerrar()
		_m = null
	_muestra()
	var seg := (Time.get_ticks_msec() - _t0) / 1000.0
	var p_obj := _pendiente("obj")
	var p_mem := _pendiente("mem")
	var p_nod := _pendiente("nodos")
	var p_rss := _pendiente("rss")
	var base_obj := float(p_obj["inicio"])
	var fuga_obj := float(p_obj["crecimiento"]) > maxf(TOPE_OBJETOS, 0.15 * base_obj) and float(p_obj["subidas"]) > 0.5
	var fuga_mem := float(p_mem["crecimiento"]) > TOPE_MEMORIA_MB and float(p_mem["subidas"]) > 0.5
	var fuga_nodos := float(p_nod["crecimiento"]) > 50.0
	var ultimo := 0.0
	for v in _ultima_ventana.slice(-10):
		ultimo += v
	ultimo /= maxf(1.0, mini(10, _ultima_ventana.size()))
	var lentitud := _primera_ventana > 0.0 and ultimo > 2.0 * _primera_ventana
	var errores_motor := _reg.errores
	var r := {
		"segundos": seg, "turnos": _turnos, "partidas": _partidas, "gobernadas": _gobernadas, "replays": _replays, "finales": _finales,
		"semilla_inicial": _semilla0, "semilla_final": _semilla,
		"ms_turno": {"promedio": _ms_suma / maxf(1, _turnos), "p50": _percentil(0.5), "p95": _percentil(0.95), "p99": _percentil(0.99), "max": _ms_max, "max_en": _ms_max_ctx,
				"primeros_2000": _primera_ventana, "ultimos_bloques": ultimo, "lentitud": lentitud},
		"memoria": {"objetos": p_obj, "memoria_estatica_mb": p_mem, "nodos": p_nod, "rss_mb": p_rss, "fuga_objetos": fuga_obj, "fuga_memoria": fuga_mem, "fuga_nodos": fuga_nodos},
		"invariantes": {"total": _n_fallos, "distintos": _fallos},
		"turnos_abortados": _abortados,
		"errores_motor": {"errores": errores_motor, "avisos": _reg.avisos, "distintos": _reg.lista},
		"muestras": _muestras,
	}
	var codigo := 0
	if _n_fallos > 0 or errores_motor > 0 or not _abortados.is_empty():
		codigo = 1
	elif fuga_obj or fuga_mem or fuga_nodos:
		codigo = 2
	r["codigo_salida"] = codigo
	var fj := FileAccess.open(_salida.path_join("prueba_aguante.json"), FileAccess.WRITE)
	if fj != null:
		fj.store_string(JSON.stringify(r, "  "))
	var md := Informe.markdown(r, CALENTAMIENTO_PARTIDAS)
	var fm := FileAccess.open(_salida.path_join("prueba_aguante.md"), FileAccess.WRITE)
	if fm != null:
		fm.store_string(md)
	print(md)
	print("AGUANTE %s (código %d)" % ["OK" if codigo == 0 else "CON PROBLEMAS", codigo])
	OS.remove_logger(_reg)
	quit(codigo)
