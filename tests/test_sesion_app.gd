extends SceneTree
## Autoguardado de la sesión (SesionApp; dueño, 8-dic-2026: «al salir de la aplicación sin cerrarla y volver se pierde lo
## que se estaba haciendo»). La app pasa a segundo plano (PAUSED), pierde el foco (FOCUS_OUT) o recibe WM_CLOSE_REQUEST,
## el SO la mata y al reabrir vuelve a la misma pantalla: fundación del partido con el test a medias, el formulario con el
## nombre escrito, y el día con la pestaña abierta y el mismo estado del motor. Sesiones ajenas (otra huella, otra ranura,
## vencidas o dañadas) no se retoman, y en las pruebas que instancian Main sin ser escena principal no se retoma nada.

const SEMILLA := 41

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	_correr.call_deferred()


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _abrir() -> Node:
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	return main


func _matar_y_reabrir(main: Node, aviso: int) -> Node:
	## Aviso del SO, muerte sin más avisos y arranque como escena principal (así se retoma la sesión).
	main.propagate_notification(aviso)
	main.free()
	for f in root.find_children("*", "FichaAmpliada", true, false):
		f.free()
	var nuevo: Node = load("res://game/main.tscn").instantiate()
	root.add_child(nuevo)
	current_scene = nuevo  # antes del arranque diferido, como en la app real
	await _cuadros(3)
	current_scene = null
	return nuevo


func _correr() -> void:
	Movimiento.forzado = 0
	Tutorial.ruta = "user://preferencias_sesion.json"
	Tutorial.marcar_visto()
	SesionApp.ruta = "user://sesion_prueba.json"
	for r in ["user://guardado.json", "user://guardado.bak", "user://guardado.cache", SesionApp.ruta]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(r))
	var main: Node = await _abrir()
	var datos: Dictionary = main.datos
	# 0) Main instanciada por una prueba (no es la escena principal): no retoma nada y deja el menú
	main.mostrar_afiliacion()
	main.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_check(FileAccess.file_exists(SesionApp.ruta), "al pasar a segundo plano se escribe la sesión")
	var otra: Node = await _abrir()
	_check(otra._pantalla is PantallaMenu, "fuera de la escena principal no se retoma la sesión")
	otra.free()
	# 1) afiliación
	main = await _matar_y_reabrir(main, Node.NOTIFICATION_APPLICATION_PAUSED)
	_check(main._pantalla is PantallaAfiliacion, "afiliación: al reabrir sigue en «¿Cómo entras a la política?»")
	_check(not FileAccess.file_exists(SesionApp.ruta), "la sesión se consume al retomarla")
	# 2) test ideológico a medias (pérdida de foco)
	main.mostrar_partido("propio")
	await _cuadros(1)
	var p: PantallaPartido = main._pantalla
	p._responder(p._preguntas()[0]["opciones"][2])
	await _cuadros(1)
	main = await _matar_y_reabrir(main, Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(main._pantalla is PantallaPartido, "test: al reabrir sigue en la fundación del partido")
	if main._pantalla is PantallaPartido:
		p = main._pantalla
		_check(p._paso == 1 and p._respuestas.size() == 1, "test: conserva la respuesta dada y la pregunta en curso (paso %d)" % p._paso)
		_check(p._titulo.text.contains("Pregunta 2"), "test: muestra la pregunta 2 (%s)" % p._titulo.text)
		# 3) formulario de identidad con nombre escrito (cierre de ventana)
		while p._paso < p._preguntas().size():
			p._responder(p._preguntas()[p._paso]["opciones"][1])
		await _cuadros(1)
		p._nombre.text = "Partido Sesión"
		p._sigla.text = "PSE"
		main = await _matar_y_reabrir(main, Node.NOTIFICATION_WM_CLOSE_REQUEST)
		_check(main._pantalla is PantallaPartido and main._pantalla._nombre != null and main._pantalla._nombre.text == "Partido Sesión" and main._pantalla._sigla.text == "PSE",
				"identidad: conserva el nombre y la sigla escritos")
	# 4) día de campaña con la pestaña Congreso abierta y una carta jugada
	var resp: Array[Dictionary] = []
	for q in datos["ideologia"]["preguntas"]:
		resp.append(q["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Sesión", "SES", "metropolitana", resp, datos["ideologia"])
	main._iniciar_campana(partido)
	await _cuadros(2)
	main.motor = Partida.crear(datos, SEMILLA, partido)
	main.guardar()
	main.mostrar_dia()
	await _cuadros(2)
	var dia: PantallaDia = main._pantalla
	dia._sel = 0
	dia._jugar()
	await _cuadros(2)
	dia._abrir_panel("congreso")
	await _cuadros(1)
	var antes := [main.motor.estado.turno_actual, main.motor.estado.pa_actual, main.motor.estado.entradas.size(), str(main.motor.estado.indicadores)]
	main = await _matar_y_reabrir(main, Node.NOTIFICATION_APPLICATION_PAUSED)
	_check(main._pantalla is PantallaDia, "día: al reabrir vuelve al día sin pasar por el menú")
	if main._pantalla is PantallaDia:
		_check(main._pantalla._panel_actual == "congreso", "día: con la pestaña Congreso abierta (%s)" % main._pantalla._panel_actual)
		var despues := [main.motor.estado.turno_actual, main.motor.estado.pa_actual, main.motor.estado.entradas.size(), str(main.motor.estado.indicadores)]
		_check(antes == despues, "día: mismo estado del motor (%s → %s)" % [str(antes).left(80), str(despues).left(80)])
	# 5) sesiones que no se retoman
	var h: String = main._huella_datos
	SesionApp.escribir({"pantalla": "afiliacion", "huella": "otra", "ranura": Ajustes.ranura})
	_check(SesionApp.leer(h, Ajustes.ranura).is_empty(), "otra versión de los datos: no se retoma")
	SesionApp.escribir({"pantalla": "afiliacion", "huella": h, "ranura": Ajustes.ranura + 1})
	_check(SesionApp.leer(h, Ajustes.ranura).is_empty(), "otra ranura: no se retoma")
	SesionApp.escribir({"pantalla": "afiliacion", "huella": h, "ranura": Ajustes.ranura})
	_check(not SesionApp.leer(h, Ajustes.ranura).is_empty(), "sesión válida: se retoma")
	var f := FileAccess.open(SesionApp.ruta, FileAccess.WRITE)
	f.store_string("{dañado")
	f.close()
	_check(SesionApp.leer(h, Ajustes.ranura).is_empty(), "sesión dañada: no se retoma ni falla")
	f = FileAccess.open(SesionApp.ruta, FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": SesionApp.VERSION, "pantalla": "afiliacion", "huella": h, "ranura": Ajustes.ranura, "hora": 0}))
	f.close()
	_check(SesionApp.leer(h, Ajustes.ranura).is_empty(), "sesión vencida: no se retoma")
	_check(not SesionApp.retomar(main, {"pantalla": "partido", "borrador": 3}), "borrador inválido: no se retoma")
	main.queue_free()
	for r in [Tutorial.ruta, SesionApp.ruta, "user://guardado.json", "user://guardado.bak", "user://guardado.cache", "user://ultima_config.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(r))
	await _cuadros(2)
	if _fallos == 0:
		print("SESION APP OK")
	quit(1 if _fallos > 0 else 0)
