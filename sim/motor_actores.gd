class_name MotorActores
extends RefCounted
## Consecuencias del marco de actores (PR-24). Las instituciones con quienes ya decidiste algo (medios, Contraloría, Banco
## Central, Fiscalía, Tribunal Constitucional, comisiones del Congreso) te ayudan cada semana de gobierno si la relación es
## alta y te estorban si es baja. Cifras en data/leyes.json › actores › consecuencias. Los ministerios tienen las suyas en
## el gabinete (renuncia y «rinde más»). Todo se deriva de estado.decisiones: sin estado ni entrada de guardado nuevos y sin RNG.

var _ref: WeakRef
var m: MotorTurno:
	get:
		return _ref.get_ref() as MotorTurno


func _init(p_motor: MotorTurno) -> void:
	_ref = weakref(p_motor)


func _cfg() -> Dictionary:
	return m.catalogo_leyes["actores"].get("consecuencias", {})


func regla(id: String) -> Dictionary:
	## Regla de consecuencias de un actor ({} si no tiene): primero el id exacto, luego una clave-prefijo terminada en «_».
	var por: Dictionary = _cfg().get("por_actor", {})
	if por.has(id):
		return por[id]
	for k in por.keys():
		if String(k).ends_with("_") and id.begins_with(String(k)):
			return por[k]
	return {}


func consecuencias() -> Array[Dictionary]:
	## [{id, nombre, relacion, estado: aliado|hostil|neutral, ind, delta, texto}] de los actores con regla y relación conocida.
	var c := _cfg()
	var res: Array[Dictionary] = []
	if c.is_empty():
		return res
	for a in m.eventos.relaciones_actores():
		var r := regla(String(a["id"]))
		if r.is_empty():
			continue
		var rel := float(a["relacion"])
		var est := "neutral"
		var delta := 0.0
		var texto := ""
		if rel >= float(c["umbral_aliado"]):
			est = "aliado"
			delta = float(r["aliado"])
			texto = String(r["texto_aliado"])
		elif rel <= float(c["umbral_hostil"]):
			est = "hostil"
			delta = float(r["hostil"])
			texto = String(r["texto_hostil"])
		res.append({"id": String(a["id"]), "nombre": String(a["nombre"]), "relacion": rel, "estado": est, "ind": String(r["ind"]), "delta": delta, "texto": texto})
	return res


func estado_de(id: String) -> String:
	## «aliado», «hostil» o «neutral» (también para un actor sin regla o sin decisiones).
	for x in consecuencias():
		if String(x["id"]) == id:
			return String(x["estado"])
	return "neutral"


func amanecer() -> void:
	## Cada semana de gobierno: aplica la ayuda o el estorbo de cada institución aliada u hostil, con su causa en los motivos.
	for x in consecuencias():
		if float(x["delta"]) != 0.0:
			m.fx.sumar_ind(String(x["ind"]), float(x["delta"]), String(x["texto"]))
