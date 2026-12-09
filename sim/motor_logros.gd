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


var _cfg_c: Dictionary = {}  # caché de la sección de leyes (los datos no se reemplazan durante la partida; solo se ajustan en su lugar)


func _cfg() -> Dictionary:
	if _cfg_c.is_empty():
		_cfg_c = m.catalogo_leyes.get("logros", {})
	return _cfg_c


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


func _pendientes(e: EstadoSimulacion) -> int:
	## Promesas sin cumplir, contadas una vez por revisión (-1 = aún no contadas).
	if _n_pend < 0:
		var n := 0
		for p in e.promesas_campana:  # = promesas_pendientes().size(), sin armar el arreglo
			if not bool(p.get("cumplida", false)):
				n += 1
		_n_pend = n
	return _n_pend


var _n_pend := -1


func _cumple(cond: Dictionary, e: EstadoSimulacion) -> bool:
	match String(cond["tipo"]):
		"promesas_todas":
			return not e.promesas_campana.is_empty() and _pendientes(e) == 0
		"promesas_frac":
			if e.promesas_campana.is_empty():
				return false
			return float(e.promesas_campana.size() - _pendientes(e)) / float(e.promesas_campana.size()) >= float(cond["valor"])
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
	var _m := m  # una sola resolución de la referencia débil
	var e := _m.estado
	var ya := desbloqueados()
	var d: Dictionary = {}  # copia solo si algo se desbloquea
	_n_pend = -1
	for l in _cfg()["catalogo"]:
		if not ya.has(l["id"]) and not d.has(l["id"]) and _cumple(l["condicion"], e):
			if d.is_empty():
				d = ya.duplicate()
			d[l["id"]] = _m.eventos.semana_abs()
			nuevos.append(String(l["id"]))
	if not nuevos.is_empty():
		e.extra["logros"] = d
	return nuevos


func amanecer() -> void:
	## Paso 1 (gobierno): revisa logros y aplica el bono semanal, después del piso y de la luna de miel.
	if m.estado.etapa != "gobierno" or _cfg().is_empty():
		return
	revisar()
	var b := bono_semanal()
	if b > 0.0:
		m.fx.sumar_ind("aprobacion", b, String(_cfg()["texto_motivo"]))
