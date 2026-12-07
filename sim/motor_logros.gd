class_name MotorLogros
extends RefCounted
## Logros con bono de aprobación (P07-02, dueño 7-dic-2026). Catálogo y cifras en data/leyes.json › logros.
## Cada amanecer de gobierno se revisan las condiciones; lo que se cumple queda desbloqueado para siempre en
## estado.extra["logros"] = {id: semana}. Luego cada logro suma su bono semanal de aprobación «sin tope» (solo el techo de 100):
## «Palabra cumplida» (todas las promesas) suma bono_promesas y cada otro suma bono_por_logro.
## Todo se deriva del estado (no hay entrada de guardado): el replay lo vuelve a calcular igual. No usa el RNG.
## Una partida «con trucos» (P07-01) no gana logros ni bonos.

var _ref: WeakRef
var m: MotorTurno:
	get:
		return _ref.get_ref() as MotorTurno


func _init(p_motor: MotorTurno) -> void:
	_ref = weakref(p_motor)


func _cfg() -> Dictionary:
	return m.catalogo_leyes.get("logros", {})


func desbloqueados() -> Dictionary:
	## {id: semana absoluta en que se desbloqueó}.
	return m.estado.extra.get("logros", {})


func catalogo() -> Array:
	## Lista de logros con su estado: [{id, nombre, texto, logrado, semana}].
	var res: Array = []
	var d := desbloqueados()
	for l in _cfg().get("catalogo", []):
		res.append({"id": l["id"], "nombre": l["nombre"], "texto": l["texto"], "logrado": d.has(l["id"]), "semana": int(d.get(l["id"], -1))})
	return res


func bono_semanal() -> float:
	## Aprobación que suman los logros cada semana (0 en una partida con trucos).
	if m.mod.trucos.con_trucos():
		return 0.0
	var c := _cfg()
	var total := 0.0
	for id in desbloqueados():
		total += float(c["bono_promesas"]) if String(id) == String(c["id_promesas"]) else float(c["bono_por_logro"])
	return total


func _cumple(cond: Dictionary) -> bool:
	var e := m.estado
	match String(cond["tipo"]):
		"promesas_todas":
			return not e.promesas_campana.is_empty() and e.promesas_pendientes().is_empty()
		"promesas_frac":
			if e.promesas_campana.is_empty():
				return false
			return float(e.promesas_campana.size() - e.promesas_pendientes().size()) / float(e.promesas_campana.size()) >= float(cond["valor"])
		"ind_min":
			return e.ind(String(cond["ind"])) >= float(cond["valor"])
		"conteo_min":
			return (e.get(String(cond["campo"])) as Array).size() >= int(cond["valor"])
		"semanas_gobierno":
			return e.turno_actual >= int(cond["valor"])
	return false


func revisar() -> Array[String]:
	## Desbloquea los logros cuyas condiciones se cumplen ahora. Devuelve los ids nuevos.
	var nuevos: Array[String] = []
	if _cfg().is_empty() or m.estado.etapa != "gobierno" or m.mod.trucos.con_trucos():
		return nuevos
	var d: Dictionary = desbloqueados().duplicate()
	for l in _cfg()["catalogo"]:
		if not d.has(l["id"]) and _cumple(l["condicion"]):
			d[l["id"]] = m.eventos.semana_abs()
			nuevos.append(String(l["id"]))
	if not nuevos.is_empty():
		m.estado.extra["logros"] = d
	return nuevos


func amanecer() -> void:
	## Paso 1 (gobierno): revisa logros y aplica el bono semanal, después del piso y de la luna de miel.
	if m.estado.etapa != "gobierno" or _cfg().is_empty():
		return
	revisar()
	var b := bono_semanal()
	if b > 0.0:
		m.fx.sumar_ind("aprobacion", b, String(_cfg()["texto_motivo"]))
