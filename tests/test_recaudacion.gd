extends SceneTree
## §DT-5 (8-dic-2026, dueño: «sube un poco y la actividad economica y cosumo crecimientp debe impacatr en la recaudacion junto a las
## leyes, los efectos de las cartas algunos son permanentes aunque disminuidos despues del boom»). Las leyes que suben la caja dejan
## una recaudación permanente menor que su impulso, movida por crecimiento y consumo; el consumo también pesa en la caja.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO RECAUDACION: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var eco: Dictionary = datos["leyes"]["economia"]
	_check(float(eco["efectos"]["fiscal"].get("consumo", 0.0)) > 0.0, "el consumo mueve la caja")
	var m := AyudaV2.gobierno(datos, 21)
	_check(is_zero_approx(m.economia.recaudacion_semanal()), "sin leyes no hay recaudación permanente")
	var ley := {"categoria": "hacienda", "requisitos": {"ley": "simple"}, "efectos": [{"ind": "fiscal", "delta": 4.0}, {"ind": "aprobacion", "delta": -1.0}]}
	m.economia.carta_jugada("hacienda", 1.0, ley)
	m.economia.carta_jugada("hacienda", 1.0, {"categoria": "hacienda", "requisitos": {"ley": null}, "efectos": [{"ind": "fiscal", "delta": 4.0}]})
	var v: Dictionary = m.estado.economia["valores"]
	v["crecimiento"] = m.economia.media("crecimiento")
	v["consumo"] = m.economia.media("consumo")
	var base := m.economia.recaudacion_semanal()
	_check(is_equal_approx(base, 4.0 * float(eco["recaudacion"]["fraccion_semanal"])), "solo la ley deja recaudación, menor que su impulso (%.3f)" % base)
	_check(base > 0.0 and base < 4.0, "permanente pero disminuida tras el boom")
	v["crecimiento"] = m.economia.media("crecimiento") + 2.0
	v["consumo"] = m.economia.media("consumo") + 2.0
	var alta := m.economia.recaudacion_semanal()
	v["crecimiento"] = m.economia.media("crecimiento") - 2.0
	v["consumo"] = m.economia.media("consumo") - 2.0
	var baja := m.economia.recaudacion_semanal()
	_check(alta > base and base > baja and baja > 0.0, "la actividad mueve la recaudación (%.3f > %.3f > %.3f)" % [alta, base, baja])
	m.cerrar()
	# Medición: caja final del bot completo (para el registro de balance).
	var suma := 0.0
	var n := 0
	for s in 12:
		var b := Bots.partida_completa(datos, 300 + s, "codicioso>completo")
		if b.estado.etapa != "derrota_electoral":
			suma += b.estado.ind("fiscal")
			n += 1
	print("caja final media (codicioso>completo, %d partidas): %.1f" % [n, suma / maxf(1.0, float(n))])
	print("RECAUDACION: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
