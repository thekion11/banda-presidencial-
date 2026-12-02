extends SceneTree
## §CP: contenido de los eventos. (1) Ninguna opción con efectos directos es peor o igual en todo que otra del mismo evento: cada decisión
## tiene una razón para tomarse. (2) Ningún texto fija el género del ministro (el jugador elige a quién nombra). (3) Los eventos de
## elecciones del gobierno caen cuatro semanas antes de su elección real y cada año del mandato presenta su Ley de Presupuestos.
## (4) Cada candidato al gabinete tiene una frase propia (antes había 4 frases para 75).

const IND := ["aprobacion", "capital", "cohesion", "fiscal", "riesgo_ejecucion"]
var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO EVENTOS CONTENIDO: ", msg)


func _vec(o: Dictionary) -> Array[float]:
	var d := {}
	for k in IND:
		d[k] = 0.0
	for ef in o.get("efectos", []):
		if d.has(ef["ind"]):
			d[ef["ind"]] += float(ef["delta"])
	d["riesgo_ejecucion"] = -float(d["riesgo_ejecucion"])  # menos riesgo es mejor
	var v: Array[float] = []
	for k in IND:
		v.append(float(d[k]))
	return v


func _dominada(a: Dictionary, ops: Array) -> String:
	for k in ["riesgo", "diferido", "cadena", "congreso", "relacion"]:  # otra dimensión: no se compara solo por efectos directos
		if a.has(k):
			return ""
	var va := _vec(a)
	for b in ops:
		if is_same(a, b) or b.has("riesgo") or b.has("congreso"):
			continue
		var vb := _vec(b)
		var peor := va != vb
		for i in range(va.size()):
			if va[i] > vb[i]:
				peor = false
		if peor:
			return String(b["texto"])
	return ""


func _dias(leyes: Dictionary, iso: String) -> int:
	return int((Time.get_unix_time_from_datetime_string(iso + "T00:00:00") - Time.get_unix_time_from_datetime_string(String(leyes["calendario"]["fecha_inicio_mandato"]) + "T00:00:00")) / 86400) + 1


func _init() -> void:
	var datos := Datos.cargar_todo()
	var por_id := {}
	var con_opciones := 0
	var genero := RegEx.create_from_string("(?i)\\b(el ministro|la ministra)\\b")
	for e in datos["eventos"]:
		por_id[String(e["id"])] = e
		_check(genero.search(String(e["titulo"]) + " " + String(e["descripcion"])) == null, "%s fija el género del ministro: «%s»" % [e["id"], e["descripcion"]])
		var ops: Variant = e.get("opciones", null)
		if ops == null:
			continue
		con_opciones += 1
		for o in ops:
			var mejor := _dominada(o, ops)
			_check(mejor == "", "%s: «%s» es peor o igual en todo que «%s»" % [e["id"], o["texto"], mejor])
	_check(con_opciones >= 100, "se revisaron los eventos con decisión (%d)" % con_opciones)
	var leyes: Dictionary = datos["leyes"]
	var semana := int(leyes["hemiciclo"].get("dias_por_turno", 7))
	var d_inter := _dias(leyes, String(leyes["intermedias"]["elecciones"][0]["fecha"]))
	var a2: Dictionary = por_id["evt_elecciones_a2"]
	_check(int(a2["dia_objetivo"]) < d_inter and d_inter - int(a2["dia_objetivo"]) <= 5 * semana, "el evento de las elecciones regionales cae en las semanas previas a su fecha (día %d, elección el día %d)" % [int(a2["dia_objetivo"]), d_inter])
	_check(String(a2["titulo"]).contains("regionales"), "y dice de qué elección se trata")
	var a4: Dictionary = por_id["evt_elecciones_a4"]
	_check(int(a4["dia_objetivo"]) > int(por_id["evt_presup_decision_a4"]["dia_objetivo"]) and int(a4["dia_objetivo"]) < int(leyes["hemiciclo"]["duracion_mandato_dias"]) and String(a4["titulo"]).contains("presidencial"), "el del último año es la elección presidencial, a fines del mandato")
	var dias_pres: Array[int] = []
	for n in range(1, 5):
		_check(por_id.has("evt_presupuesto_a%d" % n), "el año %d presenta su Ley de Presupuestos" % n)
		if por_id.has("evt_presupuesto_a%d" % n):
			dias_pres.append(int(por_id["evt_presupuesto_a%d" % n]["dia_objetivo"]))
	for i in range(1, dias_pres.size()):
		_check(dias_pres[i] - dias_pres[i - 1] == 365, "las presentaciones del presupuesto están a un año una de otra")
	var frases := {}
	for mi in datos["ministros"]:
		_check(not frases.has(String(mi["frase"])), "%s repite la frase de %s: «%s»" % [mi["id"], frases.get(String(mi["frase"]), ""), mi["frase"]])
		frases[String(mi["frase"])] = String(mi["id"])
		_check(not String(mi["rasgo"]).to_lower().contains("hombre o mujer"), "%s: el rasgo no dice «hombre o mujer»" % mi["id"])
	_check(frases.size() == (datos["ministros"] as Array).size(), "cada candidato al gabinete tiene su propia frase (%d)" % frases.size())
	print("EVENTOS CONTENIDO: %s (%d eventos con decisión)" % ["OK" if _fallos == 0 else "%d fallos" % _fallos, con_opciones])
	quit(1 if _fallos > 0 else 0)
