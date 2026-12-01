extends SceneTree
## Bordes exactos de reglas del motor que la mutación del 1-dic-2026 encontró sin vigilar (un «>=» cambiado por «>» sobrevivía):
## quórum con el mínimo justo, reserva de balas agotada, cartas de oposición fuera de su etapa y formato de cifras en 10.000.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO BORDES: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var m := AyudaV2.gobierno(datos, 41, [])
	# 1) Quórum: con exactamente los votos mínimos la ley pasa; con uno menos, no.
	_check(m.legal._p_quorum(26, 0, 26, 50) == 1.0, "26 votos con mínimo 26: pasa siempre")
	_check(m.legal._p_quorum(25, 0, 26, 50) == 0.0, "25 votos con mínimo 26: no pasa")
	_check(is_equal_approx(m.legal._p_quorum(26, 1, 26, 50), 2.0 / 3.0), "en el borde con ruido ±1 pasan 2 de 3 casos (26 y 27)")
	# 2) Balas: con la reserva habilitada agotada, la siguiente se rechaza por «sin_usos».
	var defs: Array = datos["leyes"]["balas_plata"]["tipos"] if datos["leyes"]["balas_plata"].has("tipos") else []
	var ids: Array = []
	for k in datos["leyes"]["balas_plata"].keys():
		var v: Variant = datos["leyes"]["balas_plata"][k]
		if v is Array and not (v as Array).is_empty() and (v as Array)[0] is Dictionary and (v as Array)[0].has("costo_capital"):
			defs = v
	for d in defs:
		ids.append(String(d["id"]))
	_check(ids.size() >= 5, "se leyeron los tipos de bala (%d)" % ids.size())
	var hab := m.balas.usos_habilitados()
	_check(hab >= 1 and hab < ids.size(), "hay menos usos habilitados que tipos de bala (%d de %d)" % [hab, ids.size()])
	m.estado.balas = {"usadas": {}}
	for i in range(hab):
		m.estado.balas["usadas"][ids[i]] = [m.estado.ciclo, 1]
	_check(m.balas.usos_restantes() == 0, "reserva agotada")
	m.estado.indicadores["capital"] = 100.0
	var r: Dictionary = m.balas.usar(ids[hab])
	_check(not bool(r.get("ok", false)) and String(r.get("razon", "")) == "sin_usos", "con la reserva agotada otra bala se rechaza por sin_usos (%s)" % str(r.get("razon", "")))
	m.estado.balas["usadas"].erase(ids[hab - 1])
	_check(m.balas.usos_restantes() == 1 and String(m.balas.usar(ids[hab]).get("razon", "")) != "sin_usos", "con un uso libre el rechazo, si lo hay, ya no es por sin_usos")
	# 3) Cartas de oposición: solo circulan en la etapa de oposición, y allí no circula nada más.
	m.estado.etapa = "gobierno"
	_check(not m.gabinete.categoria_circula("oposicion"), "en gobierno no circulan cartas de oposición")
	m.estado.etapa = "oposicion"
	_check(m.gabinete.categoria_circula("oposicion") and not m.gabinete.categoria_circula("salud"), "en oposición circulan solo las de oposición")
	m.estado.etapa = "gobierno"
	# 4) Formato de cifras del Corrector: desde 10.000 se abrevia en miles.
	_check(MotorLegal.fmt_cifra(10000.0, "km") == "10 mil km" and MotorLegal.fmt_cifra(9999.0, "km") == "9999 km" and MotorLegal.fmt_cifra(-10000.0, "") == "-10 mil", "fmt_cifra abrevia desde 10.000 exactos")
	m.cerrar()
	print("BORDES: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
