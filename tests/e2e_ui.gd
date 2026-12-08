extends SceneTree
## Partida de punta a punta por la interfaz (informe de la cola 9, no prueba del CI): campaña, urnas, cambio de mando,
## transición del gabinete y semanas de gobierno, todo con los mismos botones que toca un jugador. Mide por semana
## los nodos vivos, la memoria estática y el tiempo de la semana, y avisa si los nodos crecen semana a semana (fuga).
## Uso: godot --headless --path . -s tests/e2e_ui.gd -- [semilla] [semanas_de_gobierno] [letra] [alto]
## Con «h» como tercer argumento (-- 7 8 h) corre en el formato horizontal de escritorio (1280×720) y audita contra ese lienzo.
## Con letra y alto (p. ej. 1.5 693 = 360×640 con letra grande) audita cada pantalla nueva que aparece: textos dentro de
## la pantalla (o en una zona desplazable) y toques de al menos 44 px.

var _pantallas := {}  # clase de pantalla -> veces que apareció
var _auditadas := {}
var _fallos: Array[String] = []
var _alto := 844
var _ancho := Tema.ANCHO  # ancho lógico contra el que se audita (1280 en el formato horizontal)


func _en_scroll(n: Node) -> bool:
	var p := n.get_parent()
	while p != null:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


func _auditar(raiz: Node, donde: String) -> void:
	## Una vez por clase de pantalla: nada se sale y los botones visibles miden al menos 44 px.
	if _auditadas.has(donde):
		return
	_auditadas[donde] = true
	for n in raiz.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree() or _en_scroll(c):
			continue
		var r := c.get_global_rect()
		if (c is Label and String((c as Label).text).strip_edges() != "") and (r.end.y > _alto + 0.5 or r.end.x > _ancho + 0.5 or r.position.x < -0.5):
			_fallos.append("%s: «%s» se sale (%s)" % [donde, String((c as Label).text).left(30), r])
		if c is Button and not (c as Button).disabled and (c as Button).text != "" and (r.size.x < Tema.TACTIL - 0.5 or r.size.y < Tema.TACTIL - 0.5):
			_fallos.append("%s: botón «%s» chico (%s)" % [donde, (c as Button).text.left(20), r.size])


func _init() -> void:
	_correr.call_deferred()


const CONTROL := 26  # semanas entre controles de fuga por rearmado (solo en mandatos largos; 7 8 no llega)


func _fuera_de_pantalla(main: Node) -> int:
	## Nodos del árbol que no cuelgan de la pantalla actual: lo que se acumula ahí sobrevive a los cambios de pantalla (fuga global).
	var total := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var p: Node = main._pantalla
	return total - (p.find_children("*", "", true, false).size() + 1 if p != null and is_instance_valid(p) else 0)


func _asentar() -> void:
	## Deja terminar transiciones y fundidos (la pantalla anterior sigue viva mientras se desvanece) antes de contar nodos.
	await create_timer(1.5).timeout
	await _cuadros(3)


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _boton(raiz: Node, texto: String) -> Button:
	for b in raiz.find_children("*", "Button", true, false):
		if (b as Button).text == texto and (b as Button).is_visible_in_tree() and not (b as Button).disabled:
			return b
	return null


func _vaciar_capa(main: Node) -> void:
	## Cierra eventos, votaciones, elección y cambio de mando con su botón principal, como un jugador.
	for _vuelta in range(80):
		await _cuadros(2)
		var p: Node = main._pantalla
		if not (p is PantallaDia):
			return
		var dia: PantallaDia = p
		var abierto: Control = null
		for h in dia._capa.get_children():
			if h is Control and h != dia._toast and not (h is TelonSemana) and not h.is_queued_for_deletion() and (h as Control).visible:
				abierto = h
		var telon := dia._capa.get_children().filter(func(h: Node) -> bool: return h is TelonSemana and not h.is_queued_for_deletion())
		if abierto == null and telon.is_empty():
			return
		if abierto == null:
			(telon[0] as TelonSemana)._salir()
			continue
		var clase := String(abierto.get_script().get_global_name()) if abierto.get_script() != null else abierto.get_class()
		_pantallas[clase] = int(_pantallas.get(clase, 0)) + 1
		await _cuadros(2)
		var textos: Array = abierto.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree())
		_auditar(abierto, "%s «%s»" % [clase, String(textos[0].text).left(24) if not textos.is_empty() else ""])
		var botones: Array = abierto.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.is_visible_in_tree() and not b.disabled)
		if botones.is_empty():
			abierto.queue_free()
			continue
		(botones[botones.size() - 1] as Button).pressed.emit()


func _desglose(n: Node, nivel: int) -> void:
	## Dónde están los nodos: los subárboles de más de 40 nodos, hasta 4 niveles.
	for h in n.get_children():
		var c := h.find_children("*", "", true, false).size() + 1
		if c > 40 and nivel < 9:
			print("NODOS %s%s (%s) %d%s" % ["  ".repeat(nivel), h.name, h.get_script().get_global_name() if h.get_script() != null else h.get_class(), c, "" if (not (h is CanvasItem) or (h as CanvasItem).visible) else " oculto"])
			_desglose(h, nivel + 1)


func _semana(main: Node) -> void:
	var dia: PantallaDia = main._pantalla
	var est: EstadoSimulacion = main.motor.estado
	var jugo := true
	while jugo and est.pa_actual > 0:  # juega lo que alcance: elegir y tocar otra vez, como un jugador
		jugo = false
		for i in range(est.mano.size()):
			var antes := est.pa_actual
			dia._mano_tocada = false
			dia._on_carta(i)
			dia._on_carta(i)
			await _cuadros(1)
			await _vaciar_capa(main)
			if not (main._pantalla is PantallaDia):
				return
			if est.pa_actual < antes:
				jugo = true
				break
	dia._avanzar()
	if dia._confirmar_fin:
		dia._avanzar()
	await _cuadros(2)
	await _vaciar_capa(main)


func _correr() -> void:
	Movimiento.forzado = 0
	Tutorial.ruta = "user://preferencias_e2e.json"
	Tutorial.marcar_visto()
	var args := OS.get_cmdline_user_args()
	if args.size() > 2 and args[2] == "h":  # escritorio horizontal
		Disposicion.escritorio = true
		root.size = Vector2i(1280, 720)
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		root.content_scale_size = Vector2i(1280, 720)
		_ancho = 1280
		_alto = 720
	var semilla := int(args[0]) if args.size() > 0 else 7
	var gobierno := int(args[1]) if args.size() > 1 else 26
	if args.size() > 3 and args[2] != "h":  # letra grande y teléfono bajo
		Ajustes.escala_prueba = float(args[2])
		_alto = int(args[3])
		root.content_scale_size = Vector2i(390, _alto)
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	var resp: Array[Dictionary] = []
	for p in main.datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Prueba de Punta a Punta", "PPP", "metropolitana", resp, main.datos["ideologia"])
	partido["indicadores_iniciales"]["aprobacion"] = 90.0  # para llegar al gobierno y medirlo también
	main.motor = Partida.crear(main.datos, semilla, partido)
	main.guardar()
	main.mostrar_dia()
	await _cuadros(3)
	var filas: Array[String] = []
	var nodos0 := 0
	var base_pest := {}  # pestaña -> nodos la primera vez que se vio (desde la semana 3): la fuga se mide contra la misma pestaña
	var pest_fin := ""
	var pest_dia_ult := ""
	var nodos_dia_ult := 0  # nodos tras la última semana que terminó aún en la pantalla del día (al cerrar el mandato la pantalla final no es fuga)
	# En un mandato largo el Comité y otras pestañas crecen con el contenido (más obras y leyes), no por fuga: cada CONTROL semanas se rearma la pantalla
	# del día en la misma pestaña y se compara con la que venía abierta: la fuga es lo que sobra en la pantalla abierta (al final, el desglose muestra lo de fuera).
	var fuera0 := 0  # nodos fuera de la pantalla actual en la semana 3 (Main, música, capas)
	var control := {}  # {antes, fresco, mapa_fresco, semana} del último control
	var t_max := 0.0
	var t_suma := 0.0
	var semanas := 0
	var transicion := false
	for _w in range(int(main.datos["leyes"]["hemiciclo"]["semanas_campana"]) + 4 + gobierno):
		if main._pantalla is PantallaGabinete:  # transición presidencial: confirmar el equipo preseleccionado
			transicion = true
			await _cuadros(2)
			_auditar(main._pantalla, "transición del gabinete")
			_pantallas["PantallaGabinete"] = int(_pantallas.get("PantallaGabinete", 0)) + 1
			var conf := _boton(main._pantalla, "Confirmar gabinete y asumir")
			if conf == null:
				break
			conf.pressed.emit()
			await _cuadros(3)
			await _vaciar_capa(main)
		if not (main._pantalla is PantallaDia):
			break
		var est: EstadoSimulacion = main.motor.estado
		_auditar(main._pantalla, "día de %s" % est.etapa)
		var t0 := Time.get_ticks_usec()
		await _semana(main)
		var ms := float(Time.get_ticks_usec() - t0) / 1000.0
		await _cuadros(2)
		var nodos := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		var mem := float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0
		semanas += 1
		if semanas == 3:
			nodos0 = nodos  # base tras estabilizarse
			fuera0 = _fuera_de_pantalla(main)
		t_max = maxf(t_max, ms)
		t_suma += ms
		var pest: String = main._pantalla._panel_actual if main._pantalla is PantallaDia else "-"
		if semanas >= 3 and not base_pest.has(pest):
			base_pest[pest] = nodos
		pest_fin = pest
		if main._pantalla is PantallaDia:
			nodos_dia_ult = nodos
			pest_dia_ult = pest
		filas.append("CSV,%d,%s,%d,%s,%d,%.1f,%.0f" % [semanas, est.etapa, est.turno_actual, pest, nodos, mem, ms])
		if semanas % CONTROL == 0 and main._pantalla is PantallaDia:
			await _asentar()
			var antes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			main.mostrar_dia()
			await _asentar()
			if pest != "mapa":
				main._pantalla._abrir_panel(pest)
				await _asentar()
			var fresco := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			main._pantalla._abrir_panel("mapa")
			await _asentar()
			control = {"antes": antes, "fresco": fresco, "mapa_fresco": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), "semana": semanas}
			print("CONTROL,%d,%s,%d,%d,%d" % [semanas, pest, antes, fresco, control["mapa_fresco"]])
			if pest != "mapa":
				main._pantalla._abrir_panel(pest)
				await _asentar()
	print("CSV,semana,etapa,turno,pestaña,nodos,memoria_estatica_MB,ms_semana")
	for f in filas:
		print(f)
	var nodos_fin := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	if not (main._pantalla is PantallaDia) and nodos_dia_ult > 0:  # mandato cerrado (pantalla final): se compara la última semana en la pantalla del día
		nodos_fin = nodos_dia_ult
		pest_fin = pest_dia_ult
	if base_pest.has(pest_fin):
		nodos0 = int(base_pest[pest_fin])  # misma pestaña abierta: un panel abierto no es fuga
	print("Semanas jugadas por la interfaz: %d · etapa final: %s · transición del gabinete: %s" % [semanas, main.motor.estado.etapa, "sí" if transicion else "no"])
	print("Tiempo por semana (con eventos y animaciones en headless): medio %.0f ms · máximo %.0f ms" % [t_suma / maxf(1.0, float(semanas)), t_max])
	print("Nodos: base (semana 3 o primera vez con la pestaña «%s») = %d · final = %d (%+d)" % [pest_fin, nodos0, nodos_fin, nodos_fin - nodos0])
	print("Pantallas atendidas: ", _pantallas)
	print("Pantallas auditadas (letra ×%s, alto %d): %d · problemas: %d" % [str(Ajustes.escala_prueba) if Ajustes.escala_prueba > 0.0 else "1", _alto, _auditadas.size(), _fallos.size()])
	for f in _fallos:
		print("FALLO: ", f)
	if nodos0 > 0 and nodos_fin > nodos0 * 1.25:
		_desglose(root, 0)  # dónde están los nodos de más (una pestaña abierta no es fuga: ver la columna «pestaña»)
	if nodos0 > 0 and nodos_fin > nodos0 * 1.25:
		print("AVISO: los nodos crecieron más de 25 % desde la semana 3: posible fuga")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(main.RUTA_GUARDADO))
	var fuga := nodos0 > 0 and nodos_fin > nodos0 * 1.25  # nodos que crecen más de 25 %: fuga
	if not control.is_empty():  # mandato largo: manda el último control (el contenido creció; ver arriba)
		var base_mapa := int(base_pest.get("mapa", nodos0))
		print("Control de la semana %d: abierta %d · rearmada %d · mapa rearmado %d (semana 3: %d)" % [control["semana"], control["antes"], control["fresco"], control["mapa_fresco"], base_mapa])
		var fuera := _fuera_de_pantalla(main)
		print("Nodos fuera de la pantalla: semana 3 = %d · final = %d" % [fuera0, fuera])
		fuga = int(control["antes"]) > int(control["fresco"]) * 1.25 or fuera > maxi(fuera0 * 2, fuera0 + 30)  # el mapa rearmado es informativo: con el informe trimestral abierto (semanas múltiplo de 13) cuenta su capa
		if fuga:
			print("FUGA: la pantalla que venía abierta tiene más de 25 % de nodos de más que la misma pestaña rearmada")
	quit(1 if (not _fallos.is_empty() or fuga) else 0)  # sale con error si alguna pantalla desborda, un botón es chico o hay fuga de nodos (ahora lo corre el CI)
