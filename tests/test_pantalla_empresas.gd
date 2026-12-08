extends SceneTree
## V3-05: «Empresas del Estado» se abre desde la pestaña Gabinete, lista todas las empresas, el filtro total/parcial funciona,
## la ficha se abre y se cierra con Atrás, todo cabe en 390×693 con letra ×1,5 (y en 844), los botones miden ≥ 44 px
## y Atrás devuelve a la pestaña. Abrirla no cambia el estado.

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


static func _en_scroll(n: Node) -> bool:
	var p := n.get_parent()
	while p != null:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


func _auditar(raiz: Node, donde: String, alto: int) -> void:
	for n in raiz.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree():
			continue
		var r := c.get_global_rect()
		if c is BaseButton:
			_check(r.size.x >= Tema.TACTIL - 0.5 and r.size.y >= Tema.TACTIL - 0.5, "%s: botón «%s» mide %s" % [donde, String(c.get("text")), r.size])
		if _en_scroll(c):
			continue
		if (c is Label or c is Button) and String(c.get("text")).strip_edges() != "":
			_check(r.position.x >= -0.5 and r.end.x <= Tema.ANCHO + 0.5 and r.end.y <= alto + 0.5, "%s: «%s» se sale (%s)" % [donde, String(c.get("text")).left(30), r])


func _correr() -> void:
	Movimiento.forzado = 0
	Tutorial.ruta = "user://preferencias_pantalla_empresas.json"
	Tutorial.marcar_visto()
	var datos := Datos.cargar_todo()
	var resp: Array[Dictionary] = []
	for p in datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var motor := Partida.crear(datos, 61, GeneradorPartido.construir_partido("Empresas", "EMP", "metropolitana", resp, datos["ideologia"]))
	var todas: Array = motor.mod.empresas.empresas()
	_check(todas.size() > 30, "el catálogo trae las empresas (%d)" % todas.size())
	var n_total := PantallaEmpresas.filtrar(motor, "total").size()
	var n_parcial := PantallaEmpresas.filtrar(motor, "parcial").size()
	_check(n_total > 0 and n_parcial > 0 and n_total + n_parcial == todas.size(), "total + parcial = todas")
	for caso in [[693, 1.5], [844, 0.0]]:
		Ajustes.escala_prueba = caso[1]
		root.content_scale_size = Vector2i(390, int(caso[0]))
		var main: Node = load("res://game/main.tscn").instantiate()
		root.add_child(main)
		await process_frame
		main.motor = motor
		main.mostrar_dia()
		await _cuadros(3)
		var dia: PantallaDia = main._pantalla
		PanelGestion.pestana = "gabinete"
		dia._abrir_panel("gabinete")
		await _cuadros(3)
		var h0 := motor.estado.calcular_huella()
		var bh := dia.find_child("Hoja_hacienda", true, false) as Button
		_check(bh != null, "Gestión tiene el acceso «Hacienda»")
		if bh != null:
			bh.pressed.emit()
			await _cuadros(3)
		var b := dia.find_child("BotonEmpresasEstado", true, false) as Button
		_check(b != null, "Hacienda tiene «Empresas del Estado»")
		if b == null:
			main.queue_free()
			await _cuadros(2)
			continue
		b.pressed.emit()
		await _cuadros(3)
		var pe := dia.find_child("PantallaEmpresas", true, false) as Control
		_check(pe != null and pe.is_visible_in_tree(), "se abre la pantalla de empresas")
		if pe != null:
			var lista := pe.find_child("ListaEmpresas", true, false)
			_check(lista.get_child_count() == todas.size(), "lista todas las empresas (%d de %d)" % [lista.get_child_count(), todas.size()])
			_check(pe.find_child("Semaforo", true, false) != null, "cada fila tiene semáforo")
			_auditar(pe, "lista %d" % caso[0], int(caso[0]))
			(pe.find_child("Filtro_parcial", true, false) as Button).pressed.emit()
			await _cuadros(2)
			_check(lista.get_child_count() == n_parcial, "el filtro parcial deja %d (hay %d)" % [n_parcial, lista.get_child_count()])
			(pe.find_child("Filtro_total", true, false) as Button).pressed.emit()
			await _cuadros(2)
			_check(lista.get_child_count() == n_total, "el filtro total deja %d" % n_total)
			var fb := lista.find_child("Ficha_codelco", true, false) as Button
			_check(fb != null, "Codelco está en control total")
			if fb != null:
				fb.pressed.emit()
				await _cuadros(3)
				var fi := pe.find_child("FichaEmpresa", true, false) as Control
				_check(fi != null, "se abre la ficha")
				if fi != null:
					_auditar(fi, "ficha %d" % caso[0], int(caso[0]))
					var pot := fi.find_child("Accion_potenciar_", true, false) as Button
					_check(pot != null and fi.find_child("Accion_retiro_100", true, false) != null, "la ficha de Codelco trae Potenciar, Expandir, Modernizar y la gestión (P07-11)")
					if pot != null:
						pot.pressed.emit()  # en campaña se rechaza: la ficha se rehace con la razón y no cambia el estado
						await _cuadros(3)
						fi = pe.find_child("FichaEmpresa", true, false) as Control
						_check(fi != null and fi.find_child("AvisoEmpresa", true, false) != null, "la acción rechazada muestra su razón")
						if fi == null:
							fi = Control.new()
					main.atras()
					await _cuadros(2)
					_check(not is_instance_valid(fi) or fi.is_queued_for_deletion(), "Atrás cierra la ficha")
					_check(is_instance_valid(pe) and not pe.is_queued_for_deletion(), "Atrás en la ficha deja la lista")
			main.atras()
			await _cuadros(2)
			_check(not is_instance_valid(pe) or pe.is_queued_for_deletion(), "Atrás cierra la pantalla")
			var hh := dia.find_child("HojaHacienda", true, false) as Control
			_check(dia.find_child("BotonEmpresasEstado", true, false) != null and hh != null and hh.is_visible_in_tree(), "vuelve a Hacienda")
			main.atras()
			await _cuadros(2)
			_check(dia._zona_panel.is_visible_in_tree(), "Atrás en Hacienda vuelve a la pestaña Gestión")
		_check(motor.estado.calcular_huella() == h0, "abrir la pantalla no cambia el estado")
		main.queue_free()
		await _cuadros(2)
	Ajustes.escala_prueba = 0.0
	root.content_scale_size = Vector2i(390, 844)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://guardado.json"))
	if _fallos == 0:
		print("PANTALLA DE EMPRESAS OK")
	quit(1 if _fallos > 0 else 0)
