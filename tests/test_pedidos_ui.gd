extends SceneTree
## Cierra cuatro huecos de docs/TRAZABILIDAD_PEDIDOS.md por la interfaz: (2) el selector de SECTRA trae las 16 regiones de
## norte a sur; (8) la cabecera de movimientos lleva el rayo, sin «x/5», y mide lo táctil; (12) «Hacienda» asigna un extra por
## el botón de la pantalla; (13) el recuento de la elección anima con el movimiento encendido y no con él apagado.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _hijos(n: Node, acc: Array = []) -> Array:
	for h in n.get_children():
		acc.append(h)
		_hijos(h, acc)
	return acc


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var datos := Datos.cargar_todo()
	var motor := AyudaV2.gobierno(datos, 7)
	_sectra(motor)
	_rayo()
	await _fondos(datos)
	await _animacion(motor)
	print("PEDIDOS UI OK" if _fallos == 0 else "PEDIDOS UI FALLÓ")
	quit(1 if _fallos > 0 else 0)


func _sectra(motor: MotorTurno) -> void:
	var panel := PanelSectra.crear(motor, "arica", func(_p: String) -> void: pass)
	root.add_child(panel)
	var botones: Array = _hijos(panel).filter(func(n: Node) -> bool: return n is Button and String((n as Button).text).contains(" · "))
	var cat: Array = motor.regiones.catalogo
	_check(cat.size() == 16, "el catálogo tiene 16 regiones (%d)" % cat.size())
	_check(botones.size() == 16, "el selector de SECTRA muestra 16 chips (%d)" % botones.size())
	var esperado: Array = cat.map(func(r: Dictionary) -> String: return PanelSectra.nombre_corto(String(r["nombre"])))
	var visto: Array = botones.map(func(b: Button) -> String: return String(b.text).split(" · ")[0])
	_check(visto == esperado, "los chips van en el orden de data/regiones.json (norte a sur): %s" % str(visto))
	_check(visto.has(PanelSectra.nombre_corto(String(cat[cat.size() - 1]["nombre"]))), "la última región (sur) está")
	var rm := botones.filter(func(b: Button) -> bool: return String(b.text).begins_with(PanelSectra.nombre_corto(_nombre(cat, "metropolitana"))))
	_check(rm.size() == 1 and String((rm[0] as Button).text).ends_with("—"), "la Metropolitana está, sin cartera («—»)")
	var ay := botones.filter(func(b: Button) -> bool: return String(b.text).begins_with(PanelSectra.nombre_corto(_nombre(cat, "aysen"))))
	_check(ay.size() == 1, "Aysén está")
	for b: Button in botones:
		_check(b.custom_minimum_size.y >= 44.0, "chip «%s» de al menos 44 px" % b.text)
	panel.queue_free()


func _nombre(cat: Array, id: String) -> String:
	for r: Dictionary in cat:
		if String(r["id"]) == id:
			return String(r["nombre"])
	return id


func _rayo() -> void:
	var refs := {}
	var p := Barras.pastilla_pa(refs)
	root.add_child(p)
	var iconos: Array = _hijos(p).filter(func(n: Node) -> bool: return n is Icono)
	_check(iconos.size() == 1 and (iconos[0] as Icono).tipo == "bolt", "la pastilla de movimientos lleva el ícono del rayo")
	_check(p.custom_minimum_size.y >= 32.0, "la pastilla mide 32 px o más de alto")
	var est := EstadoSimulacion.new()
	for n in [0, 5, 9]:
		est.pa_actual = n
		var t := ManoUI.texto_pastilla(est, 10)
		_check(t == str(n) and not t.contains("/"), "con %d movimientos la pastilla dice solo el número (sin «x/5»): «%s»" % [n, t])
	est.pa_actual = 10
	_check(ManoUI.texto_pastilla(est, 10) == "10 · tope", "en el tope avisa discreto: «10 · tope»")
	_check(not ManoUI.texto_pastilla(est, 10).to_lower().contains("mov"), "sin la palabra «movimientos» (se cortaba)")
	p.queue_free()


func _fondos(datos: Dictionary) -> void:
	var motor := AyudaV2.gobierno(datos, 7)
	motor.estado.indicadores["fiscal"] = 80.0
	motor.estado.indicadores["capital"] = 60.0
	var vistos := {}
	for c in motor.catalogo_cartas:  # un proyecto de ley en trámite por sector atendido: sin proyectos no hay a dónde enviar el extra
		if c["requisitos"]["ley"] == null:
			continue
		var tit := motor.gabinete.titular(String(c["categoria"]))
		if tit == "" or vistos.has(motor.gabinete.slot_de(tit)):
			continue
		vistos[motor.gabinete.slot_de(tit)] = true
		motor.estado.proyectos_ley.append({"carta_id": c["id"], "tipo_ley": c["requisitos"]["ley"], "escala": 1.0, "region": "", "origen": "camara",
				"dia_ingreso": motor.estado.dia_actual, "dia_votacion": motor.estado.dia_actual + 56})
	var fila: Dictionary = {}
	for m: Dictionary in motor.presupuesto.panel()["ministerios"]:
		if bool(m["puede_asignar"]):
			fila = m
			break
	_check(not fila.is_empty(), "hay un ministerio al que se le puede dar extra")
	if fila.is_empty():
		return
	var slot := String(fila["slot"])
	var avisos: Array = []
	var estado := {"cambios": 0}
	PanelPresupuesto._abierto = slot  # la fila desplegada, como tras tocarla
	var panel := PanelPresupuesto.crear(motor, func(t: String) -> void: avisos.append(t), func() -> void: estado["cambios"] = int(estado["cambios"]) + 1)
	root.add_child(panel)
	await process_frame
	var boton: Button = null
	for n in _hijos(panel):
		if n is Button and String((n as Button).text).contains("fiscal −"):
			boton = n
			break
	_check(boton != null, "la fila desplegada ofrece un botón de nivel con su costo fiscal")
	if boton == null:
		return
	var fiscal0 := motor.estado.ind("fiscal")
	boton.pressed.emit()
	_check(motor.presupuesto.panel()["simultaneos"] == 1, "tocar el botón activa el extra en el motor")
	_check(motor.estado.ind("fiscal") < fiscal0, "el costo fiscal se descuenta")
	_check(avisos.size() == 1 and String(avisos[0]).contains("semanas"), "la pantalla avisa con la duración")
	_check(int(estado["cambios"]) == 1, "la pantalla se rehace una vez")
	var otra := PanelPresupuesto.crear(motor, func(_t: String) -> void: pass, func() -> void: pass)
	root.add_child(otra)
	var etiqueta := _hijos(otra).filter(func(n: Node) -> bool: return n is Label and String((n as Label).text).contains("sem"))
	_check(not etiqueta.is_empty(), "al volver a abrir, la fila muestra las semanas restantes")
	PanelPresupuesto._abierto = ""
	panel.queue_free()
	otra.queue_free()


func _animacion(motor: MotorTurno) -> void:
	var regiones: Array = motor.regiones.catalogo.map(func(r: Dictionary) -> Dictionary:
		return {"id": r["id"], "habitantes_miles": float(r.get("habitantes_miles", 100.0)), "gana_gobierno": int(str(r["id"]).hash()) % 2 == 0})
	var ver := ["x", Tema.ORO, "Asumir el gobierno"]
	var final := ""
	for forzado in [0, 1]:
		Movimiento.forzado = forzado
		var raiz := Control.new()
		raiz.size = Vector2(390, 844)
		root.add_child(raiz)
		var mapa := MapaChile.new()
		mapa.animar = false
		mapa.custom_minimum_size = Vector2(300, 400)
		mapa.cargar_geo(Datos.leer_json("res://data/geo/regiones_mapa.json"))
		raiz.add_child(mapa)
		var conteo := Label.new()
		raiz.add_child(conteo)
		PantallaEleccion._animar_recuento(raiz, mapa, conteo, regiones, ver)
		if forzado == 0:
			final = conteo.text
			_check(final.contains("Regiones ganadas"), "sin animación el recuento aparece ya contado")
			await create_timer(0.8).timeout
			_check(conteo.text == final, "con «Animaciones» apagadas el contador no se mueve")
			_check(not _hijos(raiz).any(func(n: Node) -> bool: return n is Label and n != conteo), "sin animación no sale el sello")
		else:
			_check(conteo.text.contains("0 de"), "con animación el contador arranca en cero: «%s»" % conteo.text)
			await create_timer(0.9).timeout
			_check(conteo.text != "" and not conteo.text.contains("ganadas: 0 de"), "el contador sube mientras se pinta región por región: «%s»" % conteo.text)
			await create_timer(3.2).timeout
			_check(conteo.text == final, "al terminar queda en el resultado final: «%s» vs «%s»" % [conteo.text, final])
			_check(_hijos(raiz).any(func(n: Node) -> bool: return n is Label and n != conteo), "cae el sello con el veredicto")
		raiz.queue_free()
	Movimiento.forzado = -1
