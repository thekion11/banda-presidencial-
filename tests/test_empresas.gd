extends SceneTree
## V3-04: empresas del Estado. Se cargan las 36 del catálogo; sin desvío de precios el motor no suma nada (el resultado base ya está
## en la caja); con el cobre sobre su media Codelco gana más y la caja sube; con el petróleo caro ENAP gana menos; la economía ya
## no mueve la caja por el cobre (sin doble conteo); el replay es idéntico.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	var datos := Datos.cargar_todo()
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var m: MotorTurno = null
	var rng := RandomNumberGenerator.new()
	for sd in range(5650, 5670):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Emp", "EMP", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var me: MotorEmpresas = m.mod.empresas
	_check(me.empresas().size() == datos["empresas_estado"]["empresas"].size() and me.empresas().size() >= 30, "se cargan todas las empresas del catálogo")
	_check(is_zero_approx(float(datos["leyes"]["economia"]["efectos"]["fiscal"].get("cobre", 0.0))), "la economía no mueve la caja por el cobre (sin doble conteo)")
	var cod: Dictionary = {}
	var enap: Dictionary = {}
	for e in me.empresas():
		if String(e["id"]) == "codelco":
			cod = e
		elif String(e["id"]) == "enap":
			enap = e
	var vals: Dictionary = m.estado.economia["valores"]
	var c0 := float(vals.get("cobre", 0.0))
	var p0 := float(vals.get("petroleo", 0.0))
	vals["cobre"] = m.economia.media("cobre")
	vals["petroleo"] = m.economia.media("petroleo")
	_check(absf(me.desvio_semanal()) < 0.0001, "con precios en su media el motor no suma nada")
	vals["cobre"] = m.economia.media("cobre") * 1.2
	_check(me.resultado_anual(cod) > float(cod["resultado_anual_ilustrativo"]), "con el cobre caro Codelco gana más")
	_check(me.desvio_semanal() > 0.0, "con el cobre caro la caja sube")
	vals["cobre"] = m.economia.media("cobre")
	vals["petroleo"] = m.economia.media("petroleo") * 1.3
	_check(me.resultado_anual(enap) < float(enap["resultado_anual_ilustrativo"]), "con el petróleo caro ENAP gana menos")
	vals["cobre"] = c0
	vals["petroleo"] = p0
	var r := me.resumen()
	_check(int(r["n"]) == me.empresas().size() and int(r["utilidad"]) + int(r["deficit"]) == int(r["n"]), "el resumen cuenta todas las empresas")
	for _i in range(8):
		m.terminar_turno()
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "el replay con empresas es idéntico")
	if _fallos == 0:
		print("PRUEBA DE EMPRESAS DEL ESTADO SUPERADA")
	quit(1 if _fallos > 0 else 0)
