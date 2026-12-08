extends SceneTree
## Etapa 6 (§EC): diputados por D'Hondt en los 28 distritos reales y senadores por circunscripción (docs/DISENO_CONGRESO_ELECCION.md).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO DISTRITOS: ", msg)


func _filas(voto: float, regiones: Array) -> Array:
	var f := []
	for r in regiones:
		f.append({"id": String(r["id"]), "voto": voto})
	return f


func _init() -> void:
	var datos := Datos.cargar_todo()
	var leyes: Dictionary = datos["leyes"]
	var base: Dictionary = leyes["congreso_electo"]
	var cfg := EleccionParlamentaria.con_distritos(base, leyes)
	var de: Dictionary = leyes["distritos_electorales"]
	var ds: Array = de["distritos"]
	# datos reales: 28 distritos, 155 escaños en ambos repartos, sumas por región iguales a congreso_electo y a etapa_previa
	_check(ds.size() == 28, "28 distritos (hay %d)" % ds.size())
	for clave in [["escanos", "diputados_por_region"], ["escanos_2029", "diputados_por_region_2029"]]:
		var suma := {}
		var total := 0
		for x in ds:
			suma[x["region"]] = int(suma.get(x["region"], 0)) + int(x[clave[0]])
			total += int(x[clave[0]])
			_check(int(x[clave[0]]) >= 3 and int(x[clave[0]]) <= 8, "distrito %d con %d escaños (real: 3 a 8)" % [int(x["numero"]), int(x[clave[0]])])
		_check(total == 155, "%s suma 155 (suma %d)" % [clave[0], total])
		for id in base[clave[1]]:
			_check(int(suma.get(id, 0)) == int(base[clave[1]][id]), "%s de %s coincide con %s" % [clave[0], id, clave[1]])
	var por_reg: Dictionary = leyes["etapa_previa"]["distritos_por_region"]
	for id in por_reg:
		_check(EleccionParlamentaria.distritos_de(cfg, id).size() == int(por_reg[id]), "distritos de %s = etapa_previa" % id)
	_check(EleccionParlamentaria.distritos_de(base, "metropolitana").is_empty(), "sin la fila, reparto regional de la etapa 1")
	# ruido determinista y acotado
	var p := float(de["ruido_puntos"])
	for n in range(1, 29):
		var a := EleccionParlamentaria.ruido_distrito(n, 1, p)
		_check(a == EleccionParlamentaria.ruido_distrito(n, 1, p) and absf(a) <= p, "ruido del distrito %d determinista y acotado" % n)
	# el promedio ponderado por escaños del voto de los distritos es el regional
	var rm := EleccionParlamentaria.por_distritos(cfg, 1, "metropolitana", 40.0, 999)
	var acum := 0.0
	var esc := 0
	for x in rm:
		acum += float(x["voto_lista"]) * int(x["escanos"])
		esc += int(x["escanos"])
		_check(int(x["listas"][0]) + int(x["listas"][1]) + int(x["listas"][2]) + int(x["listas"][3]) == int(x["escanos"]), "D%d reparte todos sus escaños" % int(x["numero"]))
	_check(esc == 47 and absf(acum / float(esc) - 40.0) < 0.001, "RM: 47 escaños y voto medio 40 (%.3f)" % (acum / float(maxi(1, esc))))
	_check(EleccionParlamentaria.por_distritos(cfg, 2, "metropolitana", 40.0, 999).size() == 7, "RM con 7 distritos en 2029")
	var esc29 := 0
	for x in EleccionParlamentaria.por_distritos(cfg, 2, "metropolitana", 40.0, 999):
		esc29 += int(x["escanos"])
	_check(esc29 == 54, "RM con 54 escaños en 2029 (hay %d)" % esc29)
	# elección completa: 155 diputados repartidos; determinista; más voto no da menos escaños
	var a1 := EleccionParlamentaria.calcular(_filas(45.0, datos["regiones"]), cfg, 1, 20, 50)
	var a2 := EleccionParlamentaria.calcular(_filas(45.0, datos["regiones"]), cfg, 1, 20, 50)
	_check(var_to_str(a1) == var_to_str(a2), "mismo voto, mismo Congreso")
	var b := EleccionParlamentaria.calcular(_filas(60.0, datos["regiones"]), cfg, 1, 20, 50)
	_check(int(b["diputados"]) >= int(a1["diputados"]), "más voto no da menos diputados")
	var total_dip := 0
	for id in a1["por_region"]:
		var r: Dictionary = a1["por_region"][id]
		_check(r.has("distritos"), "región %s con distritos" % id)
		for x in r.get("distritos", []):
			for k in x["listas"]:
				total_dip += int(k)
	_check(total_dip == 155, "los distritos reparten los 155 diputados (%d)" % total_dip)
	_check(int(a1["senadores"]) == int(EleccionParlamentaria.calcular(_filas(45.0, datos["regiones"]), base, 1, 20, 50)["senadores"]), "el Senado sigue por circunscripción")
	# candidaturas de la etapa previa: k candidatos en la región no ganan más de k diputados, repartidos por distrito sin pasar el tope real
	var listas := {"metropolitana": {"cupos": 3, "bono": 0.0}, "arica": {"cupos": 0, "bono": 0.0}}
	var c := EleccionParlamentaria.calcular(_filas(70.0, datos["regiones"]), cfg, 1, 20, 50, {}, listas)
	_check(int(c["por_region"]["metropolitana"]["diputados"]) <= 3, "3 candidatos en la RM: a lo más 3 diputados")
	_check(int(c["por_region"]["arica"]["diputados"]) == 0, "sin candidatos en Arica: sin diputados")
	var cands := 0
	for x in c["por_region"]["metropolitana"]["distritos"]:
		cands += int(x["candidatos"])
		_check(int(x["candidatos"]) <= int(x["escanos"]) + 1, "tope real por distrito (escaños + 1)")
		_check(int(x["listas"][0]) <= int(x["candidatos"]), "D%d: no más escaños que candidatos" % int(x["numero"]))
	_check(cands == 3, "los 3 candidatos de la RM quedan repartidos (%d)" % cands)
	# pacto (§EA): la lista común suma los aportes por distrito y reparte dentro del pacto; tuyos + aliados + rivales = escaños del distrito
	var pac := {"metropolitana": {"cupos": 54, "bono": 0.0, "pacto": [10.0]}}
	var cp := EleccionParlamentaria.calcular(_filas(30.0, datos["regiones"]), cfg, 1, 20, 50, {}, pac)
	var rp: Dictionary = cp["por_region"]["metropolitana"]
	var sp := 0
	for x in rp["distritos"]:
		_check(int(x["listas"][0]) + int(x["listas"][1]) + int(x["listas"][2]) + int(x["listas"][3]) + int(x["pacto"]) == int(x["escanos"]), "pacto: D%d suma sus escaños" % int(x["numero"]))
		sp += int(x["pacto"])
	_check(sp > 0 and sp == int(rp["pacto_diputados"]) and int(cp["pacto_diputados"]) == sp, "pacto: los aliados ganan escaños en los distritos (%d)" % sp)
	var sin := EleccionParlamentaria.calcular(_filas(30.0, datos["regiones"]), cfg, 1, 20, 50, {}, {"metropolitana": {"cupos": 54, "bono": 0.0}})
	_check(int(rp["diputados"]) + sp >= int(sin["por_region"]["metropolitana"]["diputados"]), "pacto: la lista común no saca menos que tu lista sola")
	print("test_distritos: ", "OK" if _fallos == 0 else "%d FALLOS" % _fallos)
	quit(1 if _fallos > 0 else 0)
