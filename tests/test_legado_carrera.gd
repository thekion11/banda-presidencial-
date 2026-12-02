extends SceneTree
## §CQ: legado acumulado. Cada gobierno cerrado cae en un tramo por su puntaje (o «caído» si terminó en crisis); una derrota electoral no
## cuenta. La suma de los bonos, acotada, es la aprobación con que parte la campaña siguiente, y el total de puntos da el nivel de la carrera.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO LEGADO: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var cfg: Dictionary = datos["leyes"]["legado_carrera"]
	var tramos: Array = cfg["tramos"]
	for i in range(1, tramos.size()):
		_check(int(tramos[i]["min_puntaje"]) < int(tramos[i - 1]["min_puntaje"]) and float(tramos[i]["bono"]) <= float(tramos[i - 1]["bono"]), "los tramos van de mayor a menor puntaje y bono")
	_check(int(tramos.back()["min_puntaje"]) == 0 and float(cfg["caido"]["bono"]) < 0.0, "todo gobierno completo tiene tramo y un gobierno caído resta")
	var niveles: Array = cfg["niveles"]
	for i in range(1, niveles.size()):
		_check(int(niveles[i]["min_total"]) < int(niveles[i - 1]["min_total"]), "los niveles van de mayor a menor")
	# 1) Sin gobiernos no hay legado; una derrota electoral no cuenta.
	var r := LegadoCarrera.resumen([{"ciclo": 1, "resultado": "derrota_electoral", "puntaje": 0}], cfg)
	_check(int(r["gobiernos"]) == 0 and float(r["bono"]) == 0.0 and String(r["nivel"]) == "", "una derrota electoral no deja legado")
	# 2) Un gran gobierno, uno correcto y uno caído.
	var alto := int(tramos[0]["min_puntaje"])
	var medio := int(tramos[1]["min_puntaje"])
	var carrera := [{"ciclo": 1, "resultado": "fin_mandato", "puntaje": alto + 10}, {"ciclo": 2, "resultado": "derrota_electoral", "puntaje": 0},
			{"ciclo": 3, "resultado": "fin_mandato", "puntaje": medio}, {"ciclo": 5, "resultado": "crisis", "puntaje": 900}]
	r = LegadoCarrera.resumen(carrera, cfg)
	_check(int(r["gobiernos"]) == 3 and int(r["puntaje_total"]) == alto + 10 + medio + 900 and int(r["mejor"]) == alto + 10, "cuenta tres gobiernos, su total y el mejor")
	_check(is_equal_approx(float(r["bono"]), float(tramos[0]["bono"]) + float(tramos[1]["bono"]) + float(cfg["caido"]["bono"])), "el bono es la suma de los tramos (%.1f)" % float(r["bono"]))
	_check(String(r["filas"][0]["nombre"]) == String(tramos[0]["nombre"]) and String(r["filas"][2]["nombre"]) == String(cfg["caido"]["nombre"]), "cada gobierno lleva el nombre de su tramo")
	_check(String(r["nivel"]) != "", "y la carrera tiene nivel (%s)" % r["nivel"])
	# 3) Tope: muchos gobiernos recordados no pasan del tope; muchos caídos tampoco bajan de él.
	var muchos: Array = []
	var caidos: Array = []
	for i in range(8):
		muchos.append({"ciclo": i, "resultado": "fin_mandato", "puntaje": alto})
		caidos.append({"ciclo": i, "resultado": "crisis", "puntaje": 500})
	_check(float(LegadoCarrera.resumen(muchos, cfg)["bono"]) == float(cfg["tope_bono"]) and float(LegadoCarrera.resumen(caidos, cfg)["bono"]) == -float(cfg["tope_bono"]), "el bono queda acotado a ±%.0f" % float(cfg["tope_bono"]))
	_check(String(LegadoCarrera.resumen(muchos, cfg)["nivel"]) == String(niveles[0]["nombre"]), "ocho gobiernos recordados dan el nivel más alto")
	# 4) En el motor: la campaña que sigue a un gobierno recordado parte más arriba que la que sigue a uno sin huella, por la diferencia de bonos.
	var aprob := {}
	for caso in [["recordado", alto + 50], ["sin_huella", 10]]:
		var resp: Array[Dictionary] = []
		for pr in datos["ideologia"]["preguntas"]:
			resp.append(pr["opciones"][1])
		var m := Partida.crear(datos, 61, GeneradorPartido.construir_partido("Legado", "LEG", "metropolitana", resp, datos["ideologia"]))
		var e := m.estado
		e.carrera.append({"ciclo": 1, "resultado": "fin_mandato", "puntaje": int(caso[1]), "aprobacion": 50.0, "turnos": 208})
		e.etapa = "oposicion"
		e.ciclo = 2
		m.mandato.cerrar_oposicion()
		_check(e.etapa == "campana", "tras la oposición empieza la campaña")
		aprob[caso[0]] = e.ind("aprobacion")
		if caso[0] == "recordado":
			var lineas := PantallaFin.lineas_legado(m)
			_check(lineas.size() == 2 and lineas[0].contains(String(tramos[0]["nombre"])) and lineas[1].contains("+") and RegEx.create_from_string("\\d\\.\\d").search(lineas[1]) == null, "la pantalla de fin dice el tramo, el total y el bono, con coma decimal: %s" % str(lineas))
		m.cerrar()
	_check(is_equal_approx(float(aprob["recordado"]) - float(aprob["sin_huella"]), float(tramos[0]["bono"]) - float(tramos.back()["bono"])), "la campaña tras un gobierno recordado parte %.1f puntos más arriba (%.2f frente a %.2f)" % [float(tramos[0]["bono"]), float(aprob["recordado"]), float(aprob["sin_huella"])])
	print("LEGADO CARRERA: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
