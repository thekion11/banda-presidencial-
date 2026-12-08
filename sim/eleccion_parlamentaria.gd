class_name EleccionParlamentaria
extends RefCounted
## Elección parlamentaria conjunta con la 1ª vuelta presidencial (decisión 3, #190; docs/DISENO_CONGRESO_ELECCION.md).
## Reparte por región (suma de los distritos reales) con el método D'Hondt: 155 diputados y la mitad del Senado que toca
## (grupo «impar» en ciclos impares, como en 2025; «par» en los pares, como en 2029). Solo cálculo: no usa el azar de la partida.


static func dhondt(votos: Array, escanos: int) -> Array[int]:
	## Escaños por lista con el método D'Hondt (cocientes votos / 1, 2, 3...). Empates: gana la lista de índice menor.
	var r: Array[int] = []
	r.resize(votos.size())
	r.fill(0)
	for _i in escanos:
		var mejor := -1
		var mejor_c := -1.0
		for j in votos.size():
			var c := float(votos[j]) / float(r[j] + 1)
			if c > mejor_c:
				mejor_c = c
				mejor = j
		if mejor >= 0:
			r[mejor] += 1
	return r


static func grupo_senado(ciclo: int) -> String:
	## Mitad del Senado que se renueva en la elección de este ciclo de la carrera.
	return "impar" if ciclo % 2 == 1 else "par"


static func diputados_del_ciclo(cfg: Dictionary, ciclo: int) -> Dictionary:
	## Escaños por región que rigen en la elección de este ciclo: los de la Ley 20.840 (2017 a 2025) y, desde el ciclo
	## de 2029, la redistribución del Servel por el Censo 2024 (Res. O 129 de 2026, art. 189 de la Ley 18.700).
	if cfg.has("diputados_por_region_2029") and ciclo >= int(cfg.get("ciclo_redistribucion", 2)):
		return cfg["diputados_por_region_2029"]
	return cfg["diputados_por_region"]


static func calcular(filas: Array, cfg: Dictionary, ciclo: int, escanos_afiliacion: int, total_senadores: int, previo: Dictionary = {}, listas: Dictionary = {}) -> Dictionary:
	## `filas`: detalle por región de VotoRegional.calcular ({id, voto}). `previo`: resultado anterior (sus senadores no renovados se conservan).
	## `listas`: candidaturas inscritas en la etapa previa ({id: {cupos, bono}}; vacío = automáticas, una lista completa por región):
	## sin candidaturas no hay escaños propios en la región; la lista gana a lo más tantos escaños como candidatos y suma su bono de voto.
	## Devuelve {diputados, senadores, por_region: {id: {voto_lista, diputados, senadores, renovado}}, grupo}.
	var dip_cfg: Dictionary = diputados_del_ciclo(cfg, ciclo)
	var sen_cfg: Dictionary = cfg["senadores_por_region"]
	var grupo := grupo_senado(ciclo)
	var renovadas: Array = cfg["renovacion_senado"][grupo]
	var rivales: Array = cfg["reparto_rivales"]
	var arrastre := float(cfg["arrastre_lista"])
	var prev_reg: Dictionary = previo.get("por_region", {})
	var no_renovados := 0
	for id in sen_cfg:
		if not renovadas.has(id):
			no_renovados += int(sen_cfg[id])
	var heredado := roundi(float(escanos_afiliacion) * float(cfg["senado_heredado_fraccion"]) * float(no_renovados) / float(maxi(1, total_senadores)))
	var por_region := {}
	var dip := 0
	var sen := 0
	var pdip := 0
	var psen := 0
	var hay_pacto := false
	for f in filas:
		var id := String(f["id"])
		if not dip_cfg.has(id):
			continue
		var li: Dictionary = listas.get(id, {})
		var sin_tope := int(dip_cfg[id]) + int(sen_cfg.get(id, 0))  # candidaturas automáticas: nunca limitan
		var cupos := int(li.get("cupos", sin_tope)) if not listas.is_empty() else sin_tope
		var propia := clampf(float(f["voto"]) * arrastre + float(li.get("bono", 0.0)), 0.0, 100.0) if cupos > 0 else 0.0
		var aportes: Array = li.get("pacto", [])  # pacto electoral (etapa 4, §EA): votos de los aliados de la lista común
		var lista := propia
		for a in aportes:
			lista += float(a)
		lista = clampf(lista, 0.0, 100.0)
		var votos: Array = [lista]
		for w in rivales:
			votos.append((100.0 - lista) * float(w))
		var dd := _dentro_pacto(dhondt(votos, int(dip_cfg[id]))[0], propia, aportes, cupos)
		var renovado := renovadas.has(id)
		var ss := [0, 0]
		if renovado:
			ss = _dentro_pacto(dhondt(votos, int(sen_cfg[id]))[0], propia, aportes, cupos)
		elif prev_reg.has(id):
			ss = [int(prev_reg[id]["senadores"]), 0]
		por_region[id] = {"voto_lista": lista, "diputados": dd[0], "senadores": ss[0], "renovado": renovado}
		if not listas.is_empty():
			por_region[id]["candidatos"] = maxi(0, cupos)
		if not aportes.is_empty():
			hay_pacto = true
			por_region[id]["pacto_diputados"] = dd[1]
			por_region[id]["pacto_senadores"] = ss[1]
		dip += dd[0]
		sen += ss[0]
		pdip += dd[1]
		psen += ss[1]
	if prev_reg.is_empty():
		sen += heredado  # primera elección: la mitad que no se vota se reparte según la afiliación (escaños de 2021)
	var res := {"diputados": dip, "senadores": sen, "por_region": por_region, "grupo": grupo, "heredado": heredado if prev_reg.is_empty() else 0}
	if hay_pacto:  # solo con pacto (§EA): sin él, el resultado es el mismo de antes y las huellas de oro no cambian
		res["pacto_diputados"] = pdip
		res["pacto_senadores"] = psen
	return res


static func _dentro_pacto(escanos_lista: int, propia: float, aportes: Array, cupos: int) -> Array:
	## Reparto dentro de la lista común: D'Hondt entre tu partido y cada aliado del pacto según su aporte de votos
	## (Ley 18.700: dentro de la lista, entre partidos). Devuelve [tuyos (a lo más tus candidatos), de los aliados].
	if aportes.is_empty():
		return [mini(escanos_lista, cupos), 0]
	var partes: Array = [propia]
	partes.append_array(aportes)
	var r := dhondt(partes, escanos_lista)
	var aliados := 0
	for i in range(1, r.size()):
		aliados += r[i]
	return [mini(r[0], cupos), aliados]
