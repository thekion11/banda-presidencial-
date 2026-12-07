class_name RellenoGabinete
extends RefCounted
## Costo del botón «Rellenar» del gabinete (PR-05). Dueño, 7-dic-2026: la «máxima eficacia» «sip debe costar»: el modo que
## prioriza el rendimiento puro cobra capital político (`leyes.json › gabinete.relleno.modos.<modo>.costo_capital`); el
## equilibrado es gratis. El cobro queda en el guardado como entrada «ext» (módulo «relleno») para que el replay lo repita.


static func costo(m: MotorTurno, modo: String) -> float:
	## Capital político que cuesta rellenar con ese modo (0 si el modo no cobra o no existe).
	var modos: Dictionary = m.catalogo_leyes["gabinete"]["relleno"]["modos"]
	return float(modos.get(modo, {}).get("costo_capital", 0.0))


static func cobrar(m: MotorTurno, modo: String) -> Dictionary:
	## Descuenta el costo del modo antes de rellenar. Sin capital suficiente no cobra y devuelve ok = false.
	var c := costo(m, modo)
	if c <= 0.0:
		return {"ok": true, "costo": 0.0}
	if m.estado.ind("capital") < c:
		return {"ok": false, "razon": "capital_insuficiente", "costo": c}
	m.estado.registrar_entrada("ext", {"modulo": "relleno", "accion": modo, "a": "", "b": ""})
	aplicar(m, modo)
	return {"ok": true, "costo": c}


static func aplicar(m: MotorTurno, modo: String) -> void:
	## Aplica el cobro sin registrar la entrada (también lo usa el replay).
	m.fx.sumar_ind("capital", -costo(m, modo), "gabinete de máxima eficacia")
