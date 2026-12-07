extends SceneTree
## Issue #114 (docs/MEJORAS_PRUEBA_03DIC.md ítems 275–277): pruebas de regresión de los bugs de la prueba del 03-dic-2026.
##  275 / bug 262: aprobar una propuesta con otra región seleccionada mantiene la región de la propuesta.
##  276 / bug 263: con el tutorial activo, la cola de eventos no se muestra hasta cerrarlo.
##  277 / bug 264: un partido propio (y un independiente) parte con 0 escaños propios.
## Además, ítem 273: una variante con costo 0 no divide por cero; ítems 271 (propuestas por región en la ficha) y 272 (doble toque en un evento).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO REGRESIÓN 03-DIC: ", msg)


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _init() -> void:
	_correr.call_deferred()


func _respuestas(d: Dictionary) -> Array[Dictionary]:
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	return resp


func _correr() -> void:
	var d := Datos.cargar_todo()
	var partido := GeneradorPartido.construir_partido("Regresión", "REG", "metropolitana", _respuestas(d), d["ideologia"])
	# --- 275: región de la propuesta
	var m := Partida.crear(d, 3031, partido)
	m.estado.etapa = "gobierno"
	m.estado.pa_actual = 10
	var probadas := 0
	for prop in m.catalogo_propuestas.values():
		var pid := String(prop["id"])
		var region := String(prop.get("region", ""))
		if region == "":
			continue
		if not m.estado.propuestas_abiertas.has(pid):
			m.estado.propuestas_abiertas.append(pid)
		m.estado.pa_actual = 10
		var otra := "magallanes" if region != "magallanes" else "arica"
		var r := m.aprobar_propuesta(pid, String(prop["variantes"][0]["id"]), otra)
		_check(bool(r.get("ok", false)), "%s se aprueba (%s)" % [pid, r])
		if bool(r.get("ok", false)):
			var obra: Dictionary = m.estado.obras_en_curso[-1]
			_check(String(obra["region"]) == region, "%s queda en %s y no en la región elegida en el mapa (%s)" % [pid, region, obra["region"]])
			probadas += 1
	_check(probadas >= 1, "hay al menos una propuesta con región para probar (%d)" % probadas)
	# --- 273: variante sin costo
	var m2 := Partida.crear(d, 3032, partido)
	m2.estado.etapa = "gobierno"
	m2.estado.pa_actual = 10
	var p0: Dictionary = m2.catalogo_propuestas.values()[0].duplicate(true)
	p0["variantes"][0]["costo_musd"] = 0
	m2.catalogo_propuestas[String(p0["id"])] = p0
	if not m2.estado.propuestas_abiertas.has(String(p0["id"])):
		m2.estado.propuestas_abiertas.append(String(p0["id"]))
	var r0 := m2.aprobar_propuesta(String(p0["id"]), String(p0["variantes"][0]["id"]))
	_check(bool(r0.get("ok", false)) and is_equal_approx(float(r0["ratio"]), 1.0), "una variante con costo 0 da ratio 1 sin dividir por cero (%s)" % r0)
	# --- 277: partido propio e independiente con 0 escaños
	for opcion in ["propio", "independiente"]:
		var p := GeneradorPartido.construir_partido_afiliado(opcion, {}, "Nuevo", "NUE", "metropolitana", _respuestas(d), d["ideologia"], d["leyes"]["afiliacion"])
		var mp := Partida.crear(d, 3033, p)
		_check(int(mp.estado.partido.get("escanos_propios", -1)) == 0, "afiliación «%s»: 0 escaños propios (hay %s)" % [opcion, mp.estado.partido.get("escanos_propios", "?")])
	# --- 276: tutorial delante de los eventos
	Tutorial.ruta = "user://preferencias_regresion.json"
	Tutorial.reiniciar()
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	var mc := Partida.crear(main.datos, 3034, partido)
	mc.ultimos_eventos = [{"id": "ev_prueba", "titulo": "Evento de prueba", "hora": "09:00", "descripcion": "x", "opciones": [{"texto": "Una"}, {"texto": "Otra"}]}]
	main.motor = mc
	main.mostrar_dia()
	await _cuadros(3)
	var dia: PantallaDia = main._pantalla
	var tuts: Array = dia._capa.get_children().filter(func(h: Node) -> bool: return h is Tutorial)
	_check(tuts.size() == 1, "el primer día de campaña abre el tutorial")
	_check(dia._cola_eventos.size() == 1, "con el tutorial abierto el evento sigue en la cola (no se mostró)")
	_check(dia._capa.get_children().filter(func(h: Node) -> bool: return h.has_meta("atras") and h.get_meta("atras") is String).is_empty(), "no hay tarjeta de evento encima del tutorial")
	if tuts.size() == 1:
		(tuts[0] as Tutorial)._cerrar()
		await _cuadros(3)
		_check(dia._cola_eventos.is_empty(), "al cerrar el tutorial sale el evento")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	# --- 271: «propuesta nueva» en la ficha regional según la región de cada propuesta
	var mr := Partida.crear(d, 3033, partido)
	mr.estado.propuestas_abiertas.clear()
	mr.estado.propuestas_abiertas.append("prop_tren_valparaiso")
	_check(PanelesDia._propuestas_texto(mr, "valparaiso").contains("1 propuesta nueva"), "271: Valparaíso muestra su propuesta abierta")
	_check(PanelesDia._propuestas_texto(mr, "metropolitana") == "", "271: la RM no cuenta una propuesta de Valparaíso")
	# --- 272: dos toques rápidos en «Continuar» de un evento avanzan la cola una sola vez
	var llamadas := [0]
	var ov := OverlaysDia.evento({"id": "ev_regresion", "titulo": "Prueba", "descripcion": "Prueba", "hora": "09:00", "votacion": null, "efectos": []}, func() -> void: llamadas[0] += 1, d["leyes"]["congreso"]["nombres"])
	root.add_child(ov)
	await _cuadros(2)
	var botones := ov.find_children("*", "Button", true, false).filter(func(b: Node) -> bool: return (b as Button).text == "Continuar")
	_check(botones.size() == 1, "272: el evento tiene un botón Continuar")
	if botones.size() == 1:
		(botones[0] as Button).pressed.emit()
		(botones[0] as Button).pressed.emit()
		_check(llamadas[0] == 1, "272: el doble toque llama una sola vez a al_continuar (%d)" % llamadas[0])
	await _cuadros(2)
	if _fallos == 0:
		print("REGRESIÓN 03-DIC OK")
	quit(1 if _fallos > 0 else 0)
