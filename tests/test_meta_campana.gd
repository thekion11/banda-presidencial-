extends SceneTree
## Mejora #87 (03-dic): en campaña el chip de aprobación marca el umbral para ganar la elección; en gobierno no.

var _fallos: int = 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		print("FALLO META CAMPAÑA: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var resp: Array[Dictionary] = []
	for p in main.datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("P", "P", "metropolitana", resp, main.datos["ideologia"])
	main.motor = Partida.crear(main.datos, 5, partido)
	main.mostrar_dia()
	await process_frame
	var dia: Node = main._pantalla
	var chip: Control = (dia._r["chips"]["aprobacion"] as Label).get_parent().get_parent()
	var umbral := float(main.datos["leyes"]["hemiciclo"]["umbral_victoria_presidencial"]) + float(main.motor.mandato.nivel()["umbral_delta"])
	_check(main.motor.estado.etapa == "campana", "la partida empieza en campaña")
	_check(is_equal_approx(float(chip.get_meta("meta", -1.0)), umbral / 100.0), "en campaña el chip marca el umbral (%s)" % str(chip.get_meta("meta", -1.0)))
	main.motor.estado.etapa = "gobierno"
	dia._refrescar()
	_check(float(chip.get_meta("meta", -1.0)) < 0.0, "en gobierno no hay marca de umbral")
	if _fallos == 0:
		print("META CAMPAÑA OK")
	quit(0 if _fallos == 0 else 1)
