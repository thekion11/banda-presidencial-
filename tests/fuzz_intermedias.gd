extends SceneTree
## Elecciones regionales y municipales de mitad de mandato (sim/motor_intermedias.gd, PR-19) con fechas movidas en una COPIA de los datos (antes del mandato, la primera semana, semanas 3 y 14, la 138 real), umbral de
## gobernador en 0 (nunca segunda vuelta), 40 (el real) y 100 (todas a segunda vuelta), ruido 0 y 6, en las 3 dificultades × 3 afiliaciones. Invariantes: nada se resuelve antes de su semana ni dos veces;
## cada región suma el tope de voto (oficialismo + oposición + otros), las alcaldías cuadran con sus totales, los gobernadores suman 16, con umbral 100 todas pasan a segunda y al final ninguna queda «segunda_vuelta»,
## con umbral 0 nunca hay segunda; los indicadores quedan finitos y entre 0 y 100; el resultado es estable en las semanas siguientes; guardado y replay idénticos y una recarga por instantánea entre las dos
## vueltas sigue igual que el motor vivo (huella) varias semanas después.
## Uso: godot --headless --path . -s tests/fuzz_intermedias.gd -- [partidas=24] [semilla=8800]

var _fallos := 0
var _votaciones := 0
var _segundas := 0
var _recargas := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		if _fallos <= 25:
			print("FALLO INTERMEDIAS: ", msg)


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 24
	var s0 := int(a[1]) if a.size() > 1 else 8800
	for i in range(n):
		_partida(s0 + i, i)
	print("FUZZ INTERMEDIAS %s (%d partidas; %d votaciones, %d segundas vueltas, %d recargas; %d fallos)" % ["OK" if _fallos == 0 else "CON FALLOS", n, _votaciones, _segundas, _recargas, _fallos])
	quit(1 if _fallos > 0 else 0)


func _iso(d: Dictionary, dias: int) -> String:
	var base := Time.get_unix_time_from_datetime_string(String(d["leyes"]["calendario"]["fecha_inicio_mandato"]) + "T00:00:00")
	return Time.get_date_string_from_unix_time(int(base) + dias * 86400)


func _partida(semilla: int, i: int) -> void:
	var d := Datos.cargar_todo()
	var dias_primera: int = [-7, 0, 14, 90, 963, 14, 1330, 963][i % 8]  # 963 días = semana 138 (la fecha real del 29-oct-2028); 1330 = semana 191
	var umbral: float = [40.0, 100.0, 0.0][i % 3]
	var ruido: float = 6.0 if i % 2 == 0 else 0.0
	var ic: Dictionary = d["leyes"]["intermedias"]
	ic["elecciones"] = [{"ciclo": 1, "fecha": _iso(d, dias_primera), "fecha_segunda": _iso(d, dias_primera + 28)}]
	ic["umbral_gobernador"] = umbral
	ic["ruido"] = ruido
	var h := Datos.huella(d)
	var dif: String = ["facil", "normal", "dificil"][(i / 3) % 3]
	var afil: String = ["propio", "independiente", "existente"][(i / 9) % 3]
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var base: Dictionary = d["coalicion"][semilla % d["coalicion"].size()] if afil == "existente" else {}
	var rr: Array[Dictionary] = resp.slice(0, 3) if afil == "existente" else resp
	var partido := GeneradorPartido.construir_partido_afiliado(afil, base, "IN", "INT", "metropolitana", rr, d["ideologia"], d["leyes"]["afiliacion"])
	partido["dificultad"] = dif
	var ctx := "%s/%s semilla %d fecha +%dd umbral %.0f ruido %.0f" % [dif, afil, semilla, dias_primera, umbral, ruido]
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var m := Partida.crear(d, semilla, partido)
	for _s in range(int(d["leyes"]["hemiciclo"]["semanas_campana"])):
		Bots.jugar_turno(m, "codicioso", rng)
		m.terminar_turno()
	if not Bots.elegir(m, d, "codicioso", rng):
		return
	var t1 := m.intermedias.turno_de(_iso(d, dias_primera))
	var t2 := m.intermedias.turno_de(_iso(d, dias_primera + 28))
	var hasta := maxi(t1, t2) + 4
	var gemelo: MotorTurno = null
	var resuelta_en := -1
	var congelado := ""
	for w in range(1, hasta + 1):
		if m.estado.etapa != "gobierno":
			return
		var antes := m.estado.intermedias.is_empty()
		var turno_cerrado := m.estado.turno_actual
		if gemelo != null:  # el vivo y el recargado juegan la misma semana con la misma semilla
			var r1 := RandomNumberGenerator.new()
			r1.seed = semilla * 131 + w
			var r2 := RandomNumberGenerator.new()
			r2.seed = semilla * 131 + w
			Bots.jugar_turno(m, "codicioso", r1)
			Bots.jugar_turno(gemelo, "codicioso", r2)
			m.terminar_turno()
			gemelo.terminar_turno()
		else:
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if m.estado.etapa != "gobierno":
			return
		var res := m.intermedias.resultado()
		if antes and not res.is_empty():
			resuelta_en = turno_cerrado
			_votaciones += 1
			_check(turno_cerrado >= t1, "%s: la primera vuelta se resolvió en la semana %d, antes de la %d" % [ctx, turno_cerrado, t1])
			_revisar(m, res, ctx, umbral, false)
		if int(res.get("vuelta", 0)) == 2:
			if congelado == "":
				_segundas += 1
				_check(turno_cerrado >= t2, "%s: la segunda vuelta se resolvió en la semana %d, antes de la %d" % [ctx, turno_cerrado, t2])
				_revisar(m, res, ctx, umbral, true)
				congelado = JSON.stringify(res)
			else:
				_check(JSON.stringify(res) == congelado, "%s: el resultado cambió en una semana posterior" % ctx)
		_check(not (t1 > turno_cerrado and not res.is_empty()), "%s: resultado antes de su semana (semana %d, fecha en la %d)" % [ctx, turno_cerrado, t1])
		for k in m.estado.indicadores:
			var v := float(m.estado.indicadores[k])
			_check(is_finite(v), "%s: indicador %s no finito" % [ctx, k])
		for f in AyudaInvariantes.revisar(m, "%s semana %d" % [ctx, turno_cerrado]):
			_check(false, "%s: invariante: %s" % [ctx, f])
		if gemelo != null:
			_check(m.estado.calcular_huella() == gemelo.estado.calcular_huella(), "%s semana %d: el recargado por instantánea diverge del vivo" % [ctx, turno_cerrado])
		# recarga entre vueltas, o en la semana de la primera vuelta, y el motor recargado sigue en paralelo
		if gemelo == null and (not m.estado.intermedias.is_empty() or w == t1 - 1) and w % 2 == 0:
			var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(h)))
			_check(ValidarGuardado.guardado_valido(g), ctx + ": guardado inválido")
			var rep := Partida.reproducir(d, g)
			_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "%s semana %d: el replay no es idéntico (intermedias %s)" % [ctx, turno_cerrado, str(m.estado.intermedias.get("vuelta", 0))])
			var snap := Instantanea.leer(Instantanea.tomar(m, h, "sha"))
			gemelo = Partida.cargar(d, g, snap, h, "sha")
			_recargas += 1
			_check(gemelo != null and gemelo.estado.calcular_huella() == m.estado.calcular_huella(), ctx + ": la recarga por instantánea no coincide")
	if not m.estado.intermedias.is_empty():
		var g2: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(h)))
		var rep2 := Partida.reproducir(d, g2)
		_check(rep2 != null and rep2.estado.calcular_huella() == m.estado.calcular_huella(), ctx + ": el replay final no es idéntico")
	if t1 <= hasta and dias_primera >= -7 and not (t1 > hasta):
		_check(resuelta_en >= 0 or t1 > hasta, "%s: la elección (semana %d) nunca se resolvió" % [ctx, t1])


func _revisar(m: MotorTurno, res: Dictionary, ctx: String, umbral: float, final: bool) -> void:
	var c: Dictionary = m.catalogo_leyes["intermedias"]
	var tope := float(c["tope_voto"])
	var alc := 0
	var alc_tot := 0
	var en_segunda := 0
	var regiones: Array = res["regiones"]
	_check(regiones.size() == m.regiones.catalogo.size(), "%s: filas de región %d de %d" % [ctx, regiones.size(), m.regiones.catalogo.size()])
	for f in regiones:
		var s := float(f["voto_oficialismo"]) + float(f["voto_oposicion"]) + float(f["voto_otros"])
		_check(absf(s - tope) < 1e-6 and float(f["voto_oficialismo"]) >= -1e-9 and float(f["voto_oposicion"]) >= -1e-9 and float(f["voto_otros"]) >= -1e-9, "%s: la región %s no suma el tope (%.3f)" % [ctx, f["id"], s])
		_check(int(f["alcaldias_oficialismo"]) >= 0 and int(f["alcaldias_oficialismo"]) <= int(c["alcaldias"][f["id"]]), "%s: alcaldías de %s fuera de rango" % [ctx, f["id"]])
		alc += int(f["alcaldias_oficialismo"])
		alc_tot += int(c["alcaldias"][f["id"]])
		en_segunda += 1 if String(f["gobernador"]) == "segunda_vuelta" else 0
		_check(String(f["gobernador"]) in ["oficialismo", "oposicion", "segunda_vuelta"], "%s: gobernador «%s» inválido" % [ctx, f["gobernador"]])
	_check(alc == int(res["alcaldias_oficialismo"]) and alc_tot == int(res["alcaldias_total"]), "%s: las alcaldías no cuadran (%d/%d contra %d/%d)" % [ctx, alc, alc_tot, int(res["alcaldias_oficialismo"]), int(res["alcaldias_total"])])
	_check(int(res["gobernadores_total"]) == regiones.size() and int(res["gobernadores_oficialismo"]) + en_segunda <= regiones.size(), "%s: gobernadores no cuadran" % ctx)
	if final:
		_check(en_segunda == 0 and not bool(res["segunda_pendiente"]), "%s: tras la segunda vuelta quedan %d regiones sin resolver" % [ctx, en_segunda])
	else:
		if umbral >= 100.0:
			_check(en_segunda == regiones.size() and bool(res["segunda_pendiente"]), "%s: con umbral 100 todas deben ir a segunda (%d)" % [ctx, en_segunda])
		if umbral <= 0.0:
			_check(en_segunda == 0 and not bool(res["segunda_pendiente"]), "%s: con umbral 0 no puede haber segunda (%d)" % [ctx, en_segunda])
