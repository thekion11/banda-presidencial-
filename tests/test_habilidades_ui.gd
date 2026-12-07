extends SceneTree
## Interfaz del árbol de habilidades (V3-22): en pantalla_fin se compra y se olvida (zonas táctiles ≥ 44 px, razón visible al rechazar);
## en la pausa es de solo lectura y Atrás vuelve a la pausa.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _init() -> void:
	_correr.call_deferred()


func _boton(raiz: Node, id: String) -> Button:
	for b in raiz.find_children("*", "Button", true, false):
		if b.has_meta("nodo") and String(b.get_meta("nodo")) == id and not b.is_queued_for_deletion():
			return b
	return null


func _seccion(raiz: Node) -> Node:
	for n in raiz.find_children("*", "VBoxContainer", true, false):
		if n.has_meta("habilidades") and not n.is_queued_for_deletion():
			return n
	return null


func _correr() -> void:
	var datos := Datos.cargar_todo()
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var m := Partida.crear(datos, 7711, GeneradorPartido.construir_partido("Hab", "HAB", "metropolitana", resp, datos["ideologia"]))
	m.estado.extra["habilidad"] = {"nodos": [], "hitos": {"1": 2}}  # 2 puntos por hitos de un gobierno anterior
	m.estado.etapa = "fin_mandato"
	var fin := PantallaFin.new()
	fin.motor = m
	fin.datos = datos
	root.add_child(fin)
	await _cuadros(3)
	var sec := _seccion(fin)
	_check(sec != null, "pantalla_fin muestra la sección de habilidades")
	var b := _boton(fin, "neg_1")
	_check(b != null and not b.disabled and b.get_global_rect().size.y >= 44.0, "el nodo se puede tocar con zona táctil de 44 px")
	b.pressed.emit()
	await _cuadros(2)
	_check(m.mod.habilidad.comprados() == ["neg_1"], "tocar el nodo lo compra")
	_check(_boton(fin, "neg_1").disabled, "un nodo comprado queda deshabilitado")
	_boton(fin, "neg_3").pressed.emit()
	await _cuadros(1)
	var esperado := Razones.texto({"razon": "hab_sin_requisito"})
	var avisos: Array = sec.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.visible and l.text == esperado)
	_check(not avisos.is_empty(), "sin requisito se explica la razón")
	var olvs: Array = sec.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.has_meta("olvidar") and not x.is_queued_for_deletion())
	_check(olvs.size() == 1 and not olvs[0].disabled and olvs[0].get_global_rect().size.y >= 44.0, "olvidar está disponible entre gobiernos")
	olvs[0].pressed.emit()
	await _cuadros(2)
	_check(m.mod.habilidad.comprados().is_empty() and m.mod.habilidad.disponibles() == 2, "olvidar devuelve los puntos")
	_check(not sec.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.has_meta("nota_legal")).is_empty(), "lleva su nota ilustrativa")
	fin.queue_free()
	# Pausa: solo lectura y Atrás
	m.estado.etapa = "gobierno"
	m.mod.habilidad.comprar("neg_1")
	var pausa := PanelPausa.crear(func(_r: Control) -> void: pass, func(_r: Control) -> void: pass, func() -> void: pass, func() -> void: pass, m)
	root.add_child(pausa)
	await _cuadros(2)
	var hab: Array = pausa.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.text == "Tus habilidades")
	_check(hab.size() == 1, "la pausa ofrece ver las habilidades")
	hab[0].pressed.emit()
	await _cuadros(2)
	var vista := _seccion(pausa)
	_check(vista != null, "se abre la vista del árbol")
	var nodos: Array = vista.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.has_meta("nodo"))
	_check(not nodos.is_empty() and nodos.all(func(x: Button) -> bool: return x.disabled), "en la pausa el árbol es de solo lectura")
	_check(vista.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.has_meta("olvidar")).is_empty(), "en la pausa no se olvida")
	(pausa.get_meta("atras") as Callable).call()
	await _cuadros(2)
	_check(_seccion(pausa) == null and is_instance_valid(pausa) and not pausa.is_queued_for_deletion(), "Atrás vuelve a la pausa")
	print("test_habilidades_ui: ", "OK" if _fallos == 0 else "%d fallos" % _fallos)
	quit(0 if _fallos == 0 else 1)
