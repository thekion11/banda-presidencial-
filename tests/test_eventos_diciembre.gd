extends SceneTree
## Paquete de eventos de diciembre (docs/DECISIONES.md §CI): 12 decisiones ficticias en familias con poco contenido, del mismo tamaño que las demás.

const IDS := ["evt_soc_paro_portuario", "evt_soc_toma_terrenos", "evt_soc_deudores_educacion", "evt_soc_pensionados", "evt_soc_corte_agua", "evt_comision_educacion",
	"evt_comision_seguridad", "evt_comision_obras", "evt_bcentral_advertencia", "evt_tc_requerimiento", "evt_medios_filtracion", "evt_eco_combustibles"]

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO EVENTOS DICIEMBRE: ", msg)


func _vector(o: Dictionary, e: Dictionary) -> Dictionary:
	## Lo que deja una opción, con «más es mejor» en todo: indicadores (el riesgo de ejecución invertido) y relación con el actor.
	var v := {"aprobacion": 0.0, "capital": 0.0, "cohesion": 0.0, "fiscal": 0.0, "riesgo_ejecucion": 0.0, "relacion": 0.0}
	for ef in o["efectos"]:
		v[String(ef["ind"])] += float(ef["delta"]) * (-1.0 if String(ef["ind"]) == "riesgo_ejecucion" else 1.0)
	if e.has("actor"):
		v["relacion"] = float(o.get("relacion", 0))
	return v


func _domina(a: Dictionary, b: Dictionary) -> bool:
	var mejor := false
	for k in a:
		if float(a[k]) < float(b[k]):
			return false
		mejor = mejor or float(a[k]) > float(b[k])
	return mejor


func _init() -> void:
	var datos := Datos.cargar_todo()
	var por_id := {}
	var titulos := {}
	for e in datos["eventos"]:
		por_id[String(e["id"])] = e
		titulos[String(e["titulo"])] = int(titulos.get(String(e["titulo"]), 0)) + 1
	var inds: Array = ["aprobacion", "capital", "cohesion", "fiscal", "riesgo_ejecucion"]
	for id in IDS:
		_check(por_id.has(id), "%s existe" % id)
		if not por_id.has(id):
			continue
		var e: Dictionary = por_id[id]
		_check(String(e["fuente"]) == "fuentes.json#ficticio_2026" and String(e["etapa"]) == "gobierno" and String(e["tipo"]) == "aleatorio_semilla", "%s: ficticio, de gobierno y aleatorio" % id)
		_check((e["opciones"] as Array).size() == 3 and (e["efectos_base"] as Array).is_empty(), "%s: tres opciones y sin efecto previo a decidir" % id)
		var sumas: Array[float] = []
		var rels: Array = []
		for o in e["opciones"]:
			var suma := 0.0
			_check(not (o["efectos"] as Array).is_empty() and String(o["texto"]).length() <= 48, "%s: «%s» tiene efecto y cabe en el botón" % [id, o["texto"]])
			for ef in o["efectos"]:
				_check(inds.has(String(ef["ind"])) and absf(float(ef["delta"])) <= 2.0 and float(ef["delta"]) != 0.0, "%s: efecto de tamaño normal (%s %s)" % [id, ef["ind"], ef["delta"]])
				suma += float(ef["delta"]) * (-1.0 if String(ef["ind"]) == "riesgo_ejecucion" else 1.0)  # bajar el riesgo es bueno
			sumas.append(suma)
			rels.append(o.get("relacion", null))
		_check(int(titulos[String(e["titulo"])]) == 1, "%s: el título no repite el de otro evento" % id)
		var ops: Array = e["opciones"]
		for i in range(ops.size()):
			for j in range(ops.size()):
				if i != j and not ops[i].has("riesgo"):  # una opción con riesgo de salir mal no domina a nadie
					_check(not _domina(_vector(ops[i], e), _vector(ops[j], e)), "%s: «%s» no deja sin sentido a «%s»" % [id, ops[i]["texto"], ops[j]["texto"]])
		for c in e.get("contexto", []):
			_check(inds.has(String(c["ind"])) and c.has("mult") and (c.has("alto") or c.has("bajo")), "%s: contexto con indicador y umbral que el director entiende" % id)
		_check(sumas.max() <= 1.0 and sumas.min() >= -3.0, "%s: ninguna opción es gratis ni ruinosa (saldos %s)" % [id, str(sumas)])
		if e.has("actor"):
			_check(rels == [1, 0, -1] or rels == [1.0, 0.0, -1.0], "%s: con actor, las opciones son apoyar, negociar e ignorar (%s)" % [id, str(rels)])
		else:
			_check(rels == [null, null, null], "%s: sin actor no hay relación" % id)
	# Decidir con el motor real: cada opción sin riesgo aplica exactamente sus efectos, queda registrada y mueve la relación con el actor.
	var m := AyudaV2.gobierno(datos, 41, [])
	var paso := float(datos["leyes"]["actores"]["paso"])
	for id in IDS:
		var e: Dictionary = por_id[id]
		for idx in range(3):
			var o: Dictionary = e["opciones"][idx]
			if o.has("riesgo"):
				continue
			for k in ["capital", "cohesion", "fiscal", "riesgo_ejecucion"]:
				m.estado.indicadores[k] = 50.0
			var apr_antes := m.estado.ind("aprobacion")
			m.estado.decisiones.erase(id)
			m.estado.eventos_ocurridos[id] = m.eventos.semana_abs()
			var rel_antes := m.eventos.relacion_actor(String(e["actor"]["id"])) if e.has("actor") else 0.0
			_check(bool(m.eventos.decidir(id, idx).get("ok", false)), "%s: se puede decidir la opción %d" % [id, idx])
			var esperado := {"aprobacion": 50.0, "capital": 50.0, "cohesion": 50.0, "fiscal": 50.0, "riesgo_ejecucion": 50.0}
			for ef in o["efectos"]:
				esperado[String(ef["ind"])] += float(ef["delta"])
			for k in ["capital", "cohesion", "fiscal", "riesgo_ejecucion"]:
				_check(is_equal_approx(m.estado.ind(k), float(esperado[k])), "%s opción %d: %s queda en %.1f (esperado %.1f)" % [id, idx, k, m.estado.ind(k), float(esperado[k])])
			var d_apr := m.estado.ind("aprobacion") - apr_antes  # la aprobación pasa por las regiones y el piso: se comprueba el sentido y que no exceda lo anunciado
			var anunciado := float(esperado["aprobacion"]) - 50.0
			_check((anunciado == 0.0 and is_zero_approx(d_apr)) or (anunciado != 0.0 and signf(d_apr) == signf(anunciado) and absf(d_apr) <= absf(anunciado) + 0.01), "%s opción %d: la aprobación se mueve %.2f (anunciado %.0f)" % [id, idx, d_apr, anunciado])
			if e.has("actor"):
				_check(is_equal_approx(m.eventos.relacion_actor(String(e["actor"]["id"])), rel_antes + paso * float(o["relacion"])), "%s opción %d: la relación con %s cambia %d pasos" % [id, idx, e["actor"]["nombre"], int(o["relacion"])])
	_check(m.eventos.relaciones_actores().any(func(a: Dictionary) -> bool: return a["nombre"] == "Comisión de Obras Públicas"), "el actor nuevo aparece con su nombre")
	m.cerrar()
	print("EVENTOS DICIEMBRE: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
