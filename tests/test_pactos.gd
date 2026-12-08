extends SceneTree
## Pactos electorales (etapa 4 de docs/DISENO_CONGRESO_ELECCION.md, §DX): tope de aliados, distancia ideológica, cierre de
## inscripción, suma de escaños del pacto (D'Hondt entre listas y dentro de la lista), entrada «pacto» y replay idéntico.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO PACTOS: ", msg)


func _partido(datos: Dictionary) -> Dictionary:
	var resp: Array[Dictionary] = []
	for p in datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var p := GeneradorPartido.construir_partido_afiliado("propio", {}, "S", "SSS", "metropolitana", resp, datos["ideologia"], datos["leyes"]["afiliacion"])
	p["previa"] = true
	return p


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["pactos_electorales"]
	_check(bool(cfg["cifras_ilustrativas"]) and int(cfg["max_aliados"]) >= 1, "cifras rotuladas")
	var m := Partida.crear(datos, 21, _partido(datos))
	var pv := m.mod.previa
	var cerca: Array[String] = []
	var lejos := ""
	for id in m.coalicion.partidos:
		if pv.distancia(String(id)) <= float(cfg["distancia_max"]):
			cerca.append(String(id))
		else:
			lejos = String(id)
	cerca.sort_custom(func(a, b) -> bool: return pv.distancia(a) < pv.distancia(b))
	_check(cerca.size() > int(cfg["max_aliados"]) and lejos != "", "hay partidos afines y lejanos para probar")
	_check(String(pv.pactar(lejos, true).get("razon", "")) == "pacto_lejano", "partido lejano rechazado")
	_check(String(pv.pactar("nada", true).get("razon", "")) == "partido_invalido", "partido inexistente rechazado")
	for i in int(cfg["max_aliados"]):
		_check(bool(pv.pactar(cerca[i], true)["ok"]), "firma aliado %d" % i)
	_check(String(pv.pactar(cerca[0], true).get("razon", "")) == "ya_en_pacto", "no se firma dos veces")
	_check(String(pv.pactar(cerca[int(cfg["max_aliados"])], true).get("razon", "")) == "pacto_lleno", "tope de aliados")
	_check(bool(pv.pactar(cerca[0], false)["ok"]) and bool(pv.pactar(cerca[0], true)["ok"]), "salir y volver a firmar")
	pv.inscribir_todas()
	var ls := pv.listas_para_eleccion()
	_check((ls["metropolitana"]["pacto"] as Array).size() == int(cfg["max_aliados"]), "las listas llevan el aporte del pacto")
	# cierre de inscripción: ya no se firma
	while pv.inscripcion_abierta():
		m.terminar_turno()
	_check(String(pv.pactar(cerca[0], false).get("razon", "")) == "inscripcion_cerrada", "tras el cierre no se cambia el pacto")
	var g := m.estado.exportar_guardado()
	var n := 0
	for e in g["entradas"]:
		n += 1 if String(e["tipo"]) == "pacto" else 0
	_check(n == int(cfg["max_aliados"]) + 2, "cada firma y salida queda en el guardado")
	var rep := Partida.reproducir(datos, JSON.parse_string(JSON.stringify(g)))
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella() and rep.mod.previa.pacto() == pv.pacto(), "replay idéntico")
	if rep != null:
		rep.cerrar()
	m.cerrar()
	# D'Hondt: el pacto suma voto a la lista; tuyos + aliados = escaños de la lista; nunca más que tus candidatos
	var ce: Dictionary = datos["leyes"]["congreso_electo"]
	var filas := []
	for r in datos["regiones"]:
		filas.append({"id": String(r["id"]), "voto": 30.0})
	var solo := {}
	var con := {}
	for id in ce["diputados_por_region"]:
		solo[id] = {"cupos": 100, "bono": 0.0}
		con[id] = {"cupos": 100, "bono": 0.0, "pacto": [8.0, 4.0]}
	var a := EleccionParlamentaria.calcular(filas, ce, 1, 0, 50, {}, solo)
	var b := EleccionParlamentaria.calcular(filas, ce, 1, 0, 50, {}, con)
	_check(int(a.get("pacto_diputados", 0)) == 0 and int(b["pacto_diputados"]) > 0, "el pacto elige aliados")
	_check(int(b["diputados"]) + int(b["pacto_diputados"]) >= int(a["diputados"]), "la lista común no pierde escaños")
	var rm: Dictionary = b["por_region"]["metropolitana"]
	_check(int(rm["diputados"]) <= int(rm.get("candidatos", 100)), "tus electos no superan tus candidatos")
	_check(not ValidarGuardado.entrada_valida({"tipo": "pacto", "accion": "firmar"}), "entrada «pacto» sin id no es válida")
	print("test_pactos: ", "OK" if _fallos == 0 else "%d FALLOS" % _fallos)
	quit(1 if _fallos > 0 else 0)
