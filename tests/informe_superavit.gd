extends SceneTree
## Medición (pregunta del dueño): «al máximo de rentabilidad de las empresas del Estado y al máximo la ciencia y la modernización del Estado,
## ¿el Estado podría tener superávit sin impuestos?». Juega gobiernos completos con el bot «completo» de tests/bots.gd y, antes de cada
## semana de gobierno, las acciones del escenario. Solo usa la API pública del motor; no toca sim/ ni data/.
## Escenarios: base (bot normal), imp_min (impuestos a -nivel_max, sin empresas), empresario (Estado empresario máximo + ciencia +
## modernización + impuestos a -nivel_max) y empresario_imp0 (lo mismo sin bajar impuestos, para aislar el efecto).
## Uso: godot --headless --path . -s tests/informe_superavit.gd -- 10 [completo|pasivo]   → tabla por escenario y líneas «SEMILLA».

const ESCENARIOS := ["base", "imp_min", "empresario", "empresario_imp0"]
const PISO_CAPITAL := 6.0  # el bot no gasta capital en leyes de empresas por debajo de esto (deja para cartas y votos)
const PISO_FISCAL := 35.0  # no invierte caja en empresas por debajo de esto

var pol_gob := "completo"  # 2º argumento: política del bot en gobierno («pasivo» aísla el flujo estructural: no juega cartas)
var acciones := {}  # conteo de acciones por tipo, por escenario


func _init() -> void:
	var n := 10
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		n = int(args[0])
	if args.size() > 1:
		pol_gob = String(args[1])
	var datos := Datos.cargar_todo()
	print("escenario        | fiscal ini | año1  | año2  | año3  | año4  | saldo/año | aprob. final | % fiscal sube | electos")
	for esc in ESCENARIOS:
		acciones[esc] = {}
		var filas: Array = []
		for i in range(n):
			var r := _partida(datos, 31000 + i, esc)
			if r.is_empty():
				continue
			filas.append(r)
			print("SEMILLA %s %d fiscal=%s empresas_anual=%+.2f aprob=%.1f nivel_imp=%d empresas_comerciales=%d tec=%d moderniz=%d" % [esc, 31000 + i, JSON.stringify(r["anios"]), r["emp"], r["aprob"], r["nivel"], r["comerciales"], r["tec"], r["mod"]])
		_fila(esc, filas, n)
	for esc in ESCENARIOS:
		print("ACCIONES %s %s" % [esc, JSON.stringify(acciones[esc])])
	quit()


func _fila(esc: String, filas: Array, n: int) -> void:
	if filas.is_empty():
		print("%-16s | sin partidas electas" % esc)
		return
	var ini := 0.0
	var anios := [0.0, 0.0, 0.0, 0.0]
	var aprob := 0.0
	var sube := 0
	for r in filas:
		ini += float(r["ini"])
		aprob += float(r["aprob"])
		for k in range(4):
			anios[k] += float(r["anios"][k]) / float(filas.size())
		sube += 1 if float(r["anios"][3]) > float(r["ini"]) else 0
	ini /= float(filas.size())
	aprob /= float(filas.size())
	print("%-16s | %10.1f | %5.1f | %5.1f | %5.1f | %5.1f | %+9.2f | %12.1f | %12d%% | %d/%d" % [esc, ini, anios[0], anios[1], anios[2], anios[3], (anios[3] - ini) / 4.0, aprob, roundi(100.0 * sube / filas.size()), filas.size(), n])


func _partida(datos: Dictionary, semilla: int, esc: String) -> Dictionary:
	## Copia de Bots.partida_completa con un gancho por semana de gobierno.
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla * 31 + 7
	var respuestas: Array[Dictionary] = []
	for p in datos["ideologia"]["preguntas"]:
		respuestas.append(p["opciones"][rng.randi_range(0, 2)])
	var partido := GeneradorPartido.construir_partido("Partido Prueba", "PRU", "metropolitana", respuestas, datos["ideologia"])
	var motor := Partida.crear(datos, semilla, partido)
	var est := motor.estado
	for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
		Bots.jugar_turno(motor, "completo", rng)
		motor.terminar_turno()
	if not Bots.elegir(motor, datos, "completo", rng):
		return {}
	var ini := est.ind("fiscal")
	var anios: Array = []
	var semana := 0
	while est.etapa == "gobierno":
		_estrategia(motor, esc)
		Bots.jugar_turno(motor, pol_gob, rng)
		motor.terminar_turno()
		semana += 1
		if semana % 52 == 0 and anios.size() < 4:
			anios.append(snappedf(est.ind("fiscal"), 0.1))
	while anios.size() < 4:  # crisis o fin anticipado: se repite el último valor
		anios.append(snappedf(est.ind("fiscal"), 0.1))
	var comerciales := 0
	for e in motor.mod.empresas.empresas():
		comerciales += 1 if motor.mod.empresas.prop.modelo_de(String(e["id"])) == "comercial" else 0
	return {"ini": ini, "anios": anios, "aprob": est.ind("aprobacion"), "nivel": motor.mod.ajustes.nivel_impuestos(), "comerciales": comerciales, "emp": motor.mod.empresas.desvio_semanal() * 52.0,
		"tec": motor.mod.tecnologias.completas().size(), "mod": int(motor.mod.instituciones.modernizacion()["hechas"])}


func _contar(esc: String, tipo: String, r: Dictionary) -> void:
	if bool(r.get("ok", false)):
		acciones[esc][tipo] = int(acciones[esc].get(tipo, 0)) + 1


func _estrategia(motor: MotorTurno, esc: String) -> void:
	if motor.estado.etapa != "gobierno" or esc == "base":
		return
	if esc != "empresario_imp0":
		var aj := motor.mod.ajustes
		if aj.nivel_impuestos() > -int(motor.catalogo_leyes["ajustes_rapidos"]["impuestos"]["nivel_max"]):
			_contar(esc, "bajar_impuestos", aj.mover_impuestos(-1))
	if esc == "imp_min":
		return
	_ciencia(motor, esc)
	var inst := motor.mod.instituciones
	var sig := String(inst.modernizacion()["siguiente"])
	if sig != "" and motor.estado.ind("capital") >= PISO_CAPITAL:
		var r := inst.proponer(sig)
		_contar(esc, "modernizacion_aprobada" if bool(r.get("aprobada", false)) else "modernizacion_intento", r)
	_empresas(motor, esc)


func _ciencia(motor: MotorTurno, esc: String) -> void:
	var tec := motor.mod.tecnologias
	for t: Dictionary in motor.catalogo_leyes["tecnologias"]["catalogo"]:
		if tec.activos().size() >= tec.cupos():
			break
		_contar(esc, "tec_iniciar", tec.iniciar(String(t["id"])))
	for id in tec.cartas_permanentes():  # cartas permanentes de las tecnologías completadas
		if motor.estado.pa_actual > tec.costo_carta():
			_contar(esc, "tec_carta", tec.jugar_carta(String(id)))


func _empresas(motor: MotorTurno, esc: String) -> void:
	var me := motor.mod.empresas
	var prop := me.prop
	var cfg := prop.cfg()
	var est := motor.estado
	# 1) Crear las permitidas, por mayor resultado base, con modelo comercial.
	var sectores: Array = cfg["orden_sectores"].duplicate()
	sectores.sort_custom(func(a: String, b: String) -> bool: return float(cfg["sectores"][a]["resultado"]) > float(cfg["sectores"][b]["resultado"]))
	for s in sectores:
		if prop.n_creadas() >= int(cfg["max_creadas"]) or est.ind("capital") < PISO_CAPITAL:
			break
		_contar(esc, "crear_comercial", me.actuar("crear", String(s), "comercial"))
	# 2) Por empresa (mayor |resultado| primero), una decisión por semana: modelo comercial, retiro 100, técnico, modernizar, expandir, tarifa, potenciar.
	var lista: Array = me.empresas().filter(func(e: Dictionary) -> bool: return String(e["control"]) == "total")
	lista.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absf(float(a["resultado_anual_ilustrativo"])) > absf(float(b["resultado_anual_ilustrativo"])))
	for e: Dictionary in lista:
		var id := String(e["id"])
		if prop.modelo_de(id) != "comercial" and est.ind("capital") >= PISO_CAPITAL:
			_contar(esc, "modelo_comercial", me.actuar("modelo", id, "comercial"))
			continue
		var s := me.estado_de(id)
		if roundi(float(s["retiro"]) * 100.0) != 100:
			_contar(esc, "retiro_100", me.actuar("retiro", id, "100"))
			continue
		if String(s["gerente"]) != "tecnico":
			_contar(esc, "gerente_tecnico", me.actuar("nombrar", id, "tecnico"))
			continue
		if int(s["tarifa"]) < 2:
			_contar(esc, "tarifa_subir", me.actuar("tarifa", id, "subir"))
			continue
		if est.ind("fiscal") < PISO_FISCAL:
			continue
		for acc in ["modernizar", "expandir", "potenciar"]:
			var r := me.actuar(acc, id)
			_contar(esc, acc, r)
			if bool(r.get("ok", false)):
				break
