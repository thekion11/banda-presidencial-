extends SceneTree
## Capturas de los menús propios de Gestión (Hacienda, Mundo, Partido), el informe económico a pedido y el acceso a las
## facultades presidenciales desde Congreso. Herramienta de revisión visual, no una prueba.
## Vertical:   xvfb-run -a godot --path . --rendering-method gl_compatibility --resolution 390x844 -s tests/captura_menus.gd -- /tmp/capturas
## Horizontal: xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-method gl_compatibility --resolution 1280x720 -s tests/captura_menus.gd -- /tmp/capturas h

var _dir := "/tmp"
var _pre := "v"


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		_dir = a[0]
	if a.size() > 1 and a[1] == "h":
		_pre = "h"
		Disposicion.escritorio = true
	_correr.call_deferred()


func _guardar(nombre: String) -> void:
	for i in range(4):
		await process_frame
	await create_timer(Movimiento.ENFASIS + 0.6).timeout
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [_dir, _pre, nombre])
	print("captura ", _pre, "_", nombre)


func _limpiar(dia: PantallaDia) -> void:
	for h in dia._capa.get_children():
		if h is Control and h != dia._toast:
			h.queue_free()
	await process_frame


func _correr() -> void:
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var m := AyudaV2.gobierno(main.datos, 7)
	for i in range(14):  # pasa el primer trimestre: ya hay informe económico
		m.terminar_turno()
	m.ultimos_eventos = []
	main.motor = m
	main.mostrar_dia()
	await process_frame
	var dia: PantallaDia = main._pantalla
	await _limpiar(dia)
	dia._abrir_panel("gabinete")
	await _guardar("gestion")
	for h in HojasGestion.disponibles(m):
		HojasGestion.abrir(dia._zona_panel, String(h[0]), m, func(_t: String) -> void: pass, func() -> void: pass)
		await _guardar("hoja_" + String(h[0]))
		if h[0] == "hacienda":
			var b := dia.find_child("BotonInformeEconomico", true, false) as Button
			if b != null and not b.disabled:
				b.pressed.emit()
				await _guardar("informe")
		await _limpiar(dia)
	dia._abrir_panel("congreso")
	await _guardar("congreso")
	var f := dia.find_child("BotonFacultadesCongreso", true, false) as Button
	if f != null:
		f.pressed.emit()
		await _guardar("facultades")
	quit()
