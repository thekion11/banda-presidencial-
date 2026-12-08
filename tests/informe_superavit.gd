extends SceneTree
## Medición (pregunta del dueño): «al máximo de rentabilidad de las empresas del Estado y al máximo la ciencia y la modernización del Estado,
## ¿el Estado podría tener superávit sin impuestos?». Juega gobiernos completos con el bot «completo» de tests/bots.gd y, antes de cada
## semana de gobierno, las acciones del escenario. Solo usa la API pública del motor; no toca sim/ ni data/.
## Escenarios: base (bot normal), imp_min (impuestos a -nivel_max, sin empresas), empresario (Estado empresario máximo + ciencia +
## modernización + impuestos a -nivel_max) y empresario_imp0 (lo mismo sin bajar impuestos, para aislar el efecto).
## Uso: godot --headless --path . -s tests/informe_superavit.gd -- 10 [completo|pasivo|austero] [gobiernos]   → tabla por escenario y gobierno
## y líneas «SEMILLA». Con gobiernos > 1 (Estado empresario v2, §DU) la carrera sigue: oposición, campaña y elección; las empresas, sus
## capacidades, las tecnologías y las habilidades siguen; la caja vuelve a la de partida en cada campaña. En los escenarios con empresas
## el bot compra los nodos de Hacienda del árbol de habilidades.

const ESCENARIOS := ["base", "imp_min", "empresario", "empresario_imp0"]
const PISO_CAPITAL := 6.0  # el bot no gasta capital en leyes de empresas por debajo de esto (deja para cartas y votos)
const PISO_FISCAL := 40.0  # no invierte caja en empresas por debajo de esto
const ANIOS_RETORNO := 4.0  # invierte en capacidad solo si la ganancia anual × estos años paga el costo (jugador racional)
const NODOS_HACIENDA := ["hac_1", "hac_empresario", "hac_fondo", "hac_2", "hac_3", "hac_superavit", "ges_1", "ges_ciencia"]

var pol_gob := "completo"  # 2º argumento: política del bot en gobierno («pasivo» aísla el flujo estructural: no juega cartas)
var acciones := {}  # conteo de acciones por tipo, por escenario
var gobiernos := 1  # 3er argumento: gobiernos seguidos de la carrera


func _init() -> void:
	var n := 10
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		n = int(args[0])
	if args.size() > 1:
		pol_gob = String(args[1])
		if pol_gob == "austero":  # saldo estructural: el bot juega como «completo» pero sin cartas que restan caja
			pol_gob = "completo"
			Bots.austero = true
	if args.size() > 2:
		gobiernos = int(args[2])
	var datos := Datos.cargar_todo()
	print("escenario      gob | fiscal ini | año1  | año2  | año3  | año4  | saldo/año | aprob. final | % fiscal sube | empresas/año | recurrente/año | electos")
	for esc in ESCENARIOS:
		acciones[esc] = {}
		var por_gob: Array = []
		for _g in range(gobiernos):
			por_gob.append([])
		for i in range(n):
			var rs := _carrera(datos, 31000 + i, esc)
			for g in range(rs.size()):
				var r: Dictionary = rs[g]
				por_gob[g].append(r)
				print("SEMILLA %s g%d %d fiscal=%s empresas_anual=%+.2f recurrente=%+.2f aprob=%.1f nivel_imp=%d creadas=%d comerciales=%d tec=%d moderniz=%d hab=%d" % [esc, g + 1, 31000 + i,
						JSON.stringify(r["anios"]), r["emp"], r["rec"], r["aprob"], r["nivel"], r["creadas"], r["comerciales"], r["tec"], r["mod"], r["hab"]])
		for g in range(gobiernos):
			_fila("%s %d" % [esc, g + 1], por_gob[g], n)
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
	var emp := 0.0
	var rec := 0.0
	for r in filas:
		emp += float(r["emp"]) / float(filas.size())
		rec += float(r["rec"]) / float(filas.size())
		ini += float(r["ini"])
		aprob += float(r["aprob"])
		for k in range(4):
			anios[k] += float(r["anios"][k]) / float(filas.size())
		sube += 1 if float(r["anios"][3]) > float(r["ini"]) else 0
	ini /= float(filas.size())
	aprob /= float(filas.size())
	print("%-18s | %10.1f | %5.1f | %5.1f | %5.1f | %5.1f | %+9.2f | %12.1f | %12d%% | %+12.2f | %+14.2f | %d/%d" % [esc, ini, anios[0], anios[1], anios[2], anios[3], (anios[3] - ini) / 4.0, aprob,
			roundi(100.0 * sube / filas.size()), emp, rec, filas.size(), n])


func _carrera(datos: Dictionary, semilla: int, esc: String) -> Array:
	## Copia de Bots.partida_completa con un gancho por semana de gobierno; con gobiernos > 1 sigue la carrera (oposición, campaña, elección).
	## Devuelve una fila por gobierno ganado; se corta en la primera derrota.
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla * 31 + 7
	var respuestas: Array[Dictionary] = []
	for p in datos["ideologia"]["preguntas"]:
		respuestas.append(p["opciones"][rng.randi_range(0, 2)])
	var partido := GeneradorPartido.construir_partido("Partido Prueba", "PRU", "metropolitana", respuestas, datos["ideologia"])
	var motor := Partida.crear(datos, semilla, partido)
	var est := motor.estado
	var filas: Array = []
	for g in range(gobiernos):
		if g > 0:
			if not bool(motor.continuar_carrera().get("ok", false)):
				break
			motor.iniciar_turno()
			while est.etapa == "oposicion":
				_habilidades(motor, esc)
				Bots.jugar_turno(motor, "completo", rng)
				motor.terminar_turno()
			if est.etapa != "campana":
				break
		_habilidades(motor, esc)
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(motor, "completo", rng)
			motor.terminar_turno()
		if not Bots.elegir(motor, datos, "completo", rng):
			break
		filas.append(_gobierno(motor, esc, rng))
	return filas


func _habilidades(motor: MotorTurno, esc: String) -> void:
	if esc == "base" or esc == "imp_min":
		return
	for id in NODOS_HACIENDA:
		motor.mod.habilidad.comprar(String(id))


func _gobierno(motor: MotorTurno, esc: String, rng: RandomNumberGenerator) -> Dictionary:
	var est := motor.estado
	var ini := est.ind("fiscal")
	var anios: Array = []
	var semana := 0
	while est.etapa == "gobierno":
		_habilidades(motor, esc)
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
	var tec := motor.mod.tecnologias
	var sem := float(motor.catalogo_leyes["empresas_estado"]["semanas_por_anio"])
	var rec := (tec.recurrente("fiscal_semanal") + motor.mod.habilidad.mod("fiscal_semanal")) * sem
	return {"ini": ini, "anios": anios, "aprob": est.ind("aprobacion"), "nivel": motor.mod.ajustes.nivel_impuestos(), "comerciales": comerciales,
		"emp": float(motor.mod.empresas.aporte_anual()["total"]), "rec": rec, "creadas": motor.mod.empresas.prop.n_creadas(),
		"tec": tec.completas().size(), "mod": int(motor.mod.instituciones.modernizacion()["hechas"]), "hab": motor.mod.habilidad.comprados().size()}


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
		if prop.n_creadas() >= prop.limite_creadas() or est.ind("capital") < PISO_CAPITAL:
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
			var ac: Dictionary = motor.catalogo_leyes["empresas_estado"]["acciones"]
			var gan := absf(float(e["resultado_anual_ilustrativo"])) * float(ac[acc]["capacidad"]) / (1.0 + maxf(float(s["cap"]), 0.0) / float(ac["escala_capacidad"]))
			if gan * ANIOS_RETORNO < me.costo(acc, id):
				continue
			var r := me.actuar(acc, id)
			_contar(esc, acc, r)
			if bool(r.get("ok", false)):
				break
