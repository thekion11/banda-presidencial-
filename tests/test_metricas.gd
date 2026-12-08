extends SceneTree
## §DY: métricas anónimas de prueba. Apagadas por defecto (no se escribe nada); activadas anotan pantallas, semana,
## cartas jugadas y cómo terminó, en un archivo local; no tocan la partida ni la huella; Opciones las copia y borra.

const RUTA_PRUEBA := "user://metricas_test.json"

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	Metricas.ruta = RUTA_PRUEBA
	Metricas.borrar()
	_check(not Ajustes.metricas, "apagadas por defecto")
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	_check(main.get_node_or_null("Metricas") != null, "Main tiene el registrador")
	main.mostrar_afiliacion()
	await process_frame
	(main.get_node("Metricas") as Metricas).anotar()
	_check(not FileAccess.file_exists(RUTA_PRUEBA), "apagadas: no se escribe nada")
	Ajustes.poner("metricas", true)
	var resp: Array[Dictionary] = []
	for p in main.datos["ideologia"]["preguntas"]:
		resp.append(p["opciones"][0])
	main.motor = Partida.crear(main.datos, 17, GeneradorPartido.construir_partido("A", "A", "metropolitana", resp, main.datos["ideologia"]))
	var huella: String = main.motor.estado.calcular_huella()
	# §DY: el «Informe de prueba» viejo va unido al mismo interruptor y no guarda la semilla
	RegistroPrueba.borrar()
	Ajustes.poner("metricas", false)
	RegistroPrueba.anotar("accion", main.motor, "abc")
	_check(not FileAccess.file_exists(RegistroPrueba.RUTA), "informe de prueba: apagado no escribe")
	Ajustes.poner("metricas", true)
	RegistroPrueba.anotar("accion", main.motor, "abc")
	var reg := FileAccess.get_file_as_string(RegistroPrueba.RUTA)
	_check(reg != "" and not reg.contains("\"sem\":17") and not reg.contains("\"sem\":\"17\""), "informe de prueba: activado escribe, sin la semilla")
	_check(RegistroPrueba.informe().contains("partida "), "el informe habla de partidas, no de semillas")
	main.mostrar_dia()
	await process_frame
	var d := Metricas.leer()
	_check(d["sesiones"].size() == 1, "activadas: una sesión anotada")
	var s: Dictionary = d["sesiones"][0] if d["sesiones"].size() > 0 else {}
	_check(int(s.get("pantallas", {}).get("PantallaDia", 0)) == 1 and s.get("ultima_pantalla") == "PantallaDia", "anota la pantalla abierta: %s" % str(s))
	_check(s.get("etapa") == "campana" and int(s.get("semana_max", 0)) >= 1 and s.has("cartas_jugadas") and s.has("duracion_s"), "anota etapa, semana, cartas y duración")
	var txt := JSON.stringify(d)
	_check(not txt.contains("\"semilla\"") and not txt.contains("\"A\""), "sin semilla ni nombres")
	_check(main.motor.estado.calcular_huella() == huella, "no toca la partida")
	main.mostrar_menu()
	await process_frame
	_check(Metricas.leer()["sesiones"].size() == 1, "la misma sesión se actualiza, no se duplica")
	_check(Metricas.texto().contains("PantallaMenu"), "texto para copiar")
	# §EE «5 a»: retención D1/D7 local, en el mismo archivo (informe) y bajo el mismo interruptor
	var ret: Dictionary = Metricas.leer().get("retencion", {})
	var hoy := Time.get_date_string_from_system()
	_check(ret.get("primer_dia") == hoy and ret.get("d1") == null and ret.get("d7") == null, "retención: primer día hoy, D1 y D7 pendientes: %s" % str(ret))
	_check(Metricas.texto().contains("\"retencion\""), "la retención va en el informe que se copia")
	var r1 := Metricas.retencion({}, "2026-12-01")
	r1 = Metricas.retencion(r1, "2026-12-02")
	_check(r1["d1"] == true and r1["d7"] == null, "volver al día siguiente marca D1: %s" % str(r1))
	r1 = Metricas.retencion(r1, "2026-12-10")
	_check(r1["d1"] == true and r1["d7"] == false, "no volver el día 7 marca D7 en falso: %s" % str(r1))
	var r2 := Metricas.retencion(Metricas.retencion({}, "2026-12-01"), "2026-12-08")
	_check(r2["d1"] == false and r2["d7"] == true, "volver justo a la semana marca D7: %s" % str(r2))
	_check(not JSON.stringify(r2).contains("semilla"), "la retención solo guarda fechas")
	var ops := PantallaAjustes.new()
	root.add_child(ops)
	await process_frame
	var nombres: Array[String] = []
	for b in ops.find_children("*", "BaseButton", true, false):
		nombres.append((b as BaseButton).text)
		if b is Button and (b as Button).text != "" and (b as Control).size.y > 0:
			_check((b as Control).size.y >= 44.0 or not (b as Control).is_visible_in_tree(), "zona táctil ≥ 44 px: %s" % (b as Button).text)
	_check(nombres.has("Copiar métricas") and nombres.has("Borrar métricas") and nombres.any(func(n: String) -> bool: return n.begins_with("Métricas de prueba")), "Opciones: interruptor, copiar y borrar")
	for b in ops.find_children("*", "Button", true, false):
		if (b as Button).text == "Borrar métricas":
			(b as Button).pressed.emit()
	_check(not FileAccess.file_exists(RUTA_PRUEBA) and not FileAccess.file_exists(RegistroPrueba.RUTA), "«Borrar métricas» borra los dos archivos (y la retención con ellos)")
	ops.queue_free()
	Ajustes.poner("metricas", false)
	main.queue_free()
	await process_frame
	Metricas.borrar()
	print("test_metricas: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
