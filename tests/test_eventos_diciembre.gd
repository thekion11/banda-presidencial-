extends SceneTree
## Paquete de eventos de diciembre (docs/DECISIONES.md §CI): 12 decisiones ficticias en familias con poco contenido, del mismo tamaño que las demás.

const IDS := ["evt_soc_paro_portuario", "evt_soc_toma_terrenos", "evt_soc_deudores_educacion", "evt_soc_pensionados", "evt_soc_corte_agua", "evt_comision_educacion",
	"evt_comision_seguridad", "evt_comision_obras", "evt_bcentral_advertencia", "evt_tc_requerimiento", "evt_medios_filtracion", "evt_eco_combustibles"]

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO EVENTOS DICIEMBRE: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var por_id := {}
	var titulos := {}
	var decisiones_por_familia := {}
	for e in datos["eventos"]:
		por_id[String(e["id"])] = e
		_check(not titulos.has(String(e["titulo"])) or not IDS.has(String(e["id"])), "%s: el título no repite el de otro evento" % e["id"])
		titulos[String(e["titulo"])] = true
		if e.has("opciones") and String(e.get("tipo", "")) == "aleatorio_semilla" and String(e.get("etapa", "")) == "gobierno":
			decisiones_por_familia[e["familia"]] = int(decisiones_por_familia.get(e["familia"], 0)) + 1
	var inds: Array = datos["leyes"]["indicadores"].keys() if datos["leyes"].has("indicadores") else ["aprobacion", "capital", "cohesion", "fiscal", "riesgo_ejecucion"]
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
		_check(sumas.max() <= 1.0 and sumas.min() >= -3.0, "%s: ninguna opción es gratis ni ruinosa (saldos %s)" % [id, str(sumas)])
		if e.has("actor"):
			_check(rels == [1, 0, -1] or rels == [1.0, 0.0, -1.0], "%s: con actor, las opciones son apoyar, negociar e ignorar (%s)" % [id, str(rels)])
		else:
			_check(rels == [null, null, null], "%s: sin actor no hay relación" % id)
	var minimos := {"social": 5, "comision": 5, "institucion": 3, "medios": 3, "economia": 1}
	for fam in minimos:
		_check(int(decisiones_por_familia.get(fam, 0)) >= int(minimos[fam]), "la familia %s tiene al menos %d decisiones de gobierno (%d)" % [fam, int(minimos[fam]), int(decisiones_por_familia.get(fam, 0))])
	# Decidir en el motor: cada opción aplica exactamente sus efectos y deja la relación con el actor.
	var m := AyudaV2.gobierno(datos, 41, [])
	var antes := m.eventos.relacion_actor("comision_obras")
	m.estado.decisiones["evt_comision_obras"] = 0
	_check(m.eventos.relacion_actor("comision_obras") == antes + float(datos["leyes"]["actores"]["paso"]), "apoyar a la Comisión de Obras Públicas sube la relación un paso")
	_check(m.eventos.relaciones_actores().any(func(a: Dictionary) -> bool: return a["nombre"] == "Comisión de Obras Públicas"), "el actor nuevo aparece con su nombre")
	m.cerrar()
	print("EVENTOS DICIEMBRE: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
