extends SceneTree
## Issue #101: al promulgarse una ley aparece la firma presidencial animada; si cae en una cámara o en el TC, no.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO FIRMA: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _firmas(col: Node) -> Array:
	return col.find_children("*", "Control", true, false).filter(func(n: Node) -> bool: return n is FirmaLey)


func _correr() -> void:
	var nombres: Dictionary = Datos.leer_json("res://data/leyes.json")["congreso"]["nombres"]
	var ok := {"aprobada": true, "senado": 29, "camara": 96, "min_senado": 26, "min_camara": 78}
	var no := {"aprobada": false, "senado": 20, "camara": 96, "min_senado": 26, "min_camara": 78}
	var casos := [[ok, {"recurso": false, "cae": false}, 1, "aprobada sin TC"], [ok, {"recurso": true, "cae": false}, 1, "aprobada tras el TC"],
		[ok, {"recurso": true, "cae": true}, 0, "cae en el TC"], [no, {"recurso": false, "cae": false}, 0, "rechazada en el Senado"]]
	for c in casos:
		var col := VBoxContainer.new()
		root.add_child(col)
		OverlaysDia._consecuencias(col, {"efectos": []}, c[0], c[1], nombres, ["senado", "camara"])
		_check(_firmas(col).size() == c[2], "%s: %d firma(s)" % [c[3], _firmas(col).size()])
		col.queue_free()
	Movimiento.forzado = 0
	var f := FirmaLey.crear()
	root.add_child(f)
	await process_frame
	_check(is_equal_approx(f.progreso, 1.0), "sin animaciones queda firmada desde el inicio")
	Movimiento.forzado = 1
	var g := FirmaLey.crear(0.0)
	root.add_child(g)
	await process_frame
	_check(g.progreso < 1.0, "con animaciones la firma se traza de a poco")
	Movimiento.forzado = -1
	if _fallos == 0:
		print("FIRMA OK")
	quit(1 if _fallos > 0 else 0)
