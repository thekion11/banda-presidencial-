extends SceneTree
## Pendiente rápida 23 (mejoras 22 y 23): número sobre «Comité» con propuestas abiertas y sobre «Congreso» con proyectos propios en trámite.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO DISTINTIVOS: ", msg)


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _init() -> void:
	_correr.call_deferred()


func _distintivo(dia: PantallaDia, id: String) -> Label:
	var b := dia._nav.find_child("Nav_" + id, true, false)
	return null if b == null else b.get_node_or_null("Distintivo") as Label


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_distintivos.json"
	Tutorial.marcar_visto()
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20261207, partido)
	m.estado.etapa = "gobierno"
	m.estado.propuestas_abiertas = ["prop_metro_suroriente", "prop_tren_valparaiso"]
	main.motor = m
	main.mostrar_dia()
	await _cuadros(4)
	var dia: PantallaDia = main._pantalla
	var dc := _distintivo(dia, "comite")
	_check(dc != null and dc.visible and dc.text == "2", "«Comité» muestra 2 propuestas (%s)" % (dc.text if dc else "sin distintivo"))
	var dg := _distintivo(dia, "congreso")
	_check(dg == null or not dg.visible or dg.text == str(m.agenda.en_tramite().size()), "«Congreso» cuenta los proyectos en trámite")
	m.estado.propuestas_abiertas = []
	dia._abrir_panel("congreso")
	await _cuadros(2)
	dc = _distintivo(dia, "comite")
	_check(dc == null or not dc.visible, "sin propuestas no hay distintivo en «Comité»")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	if _fallos == 0:
		print("DISTINTIVOS OK")
	quit(1 if _fallos > 0 else 0)
