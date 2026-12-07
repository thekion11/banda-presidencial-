extends SceneTree
## PR-07: crisis con cuenta regresiva (`plazo`), cadenas de varios pasos y ventanas de oportunidad (`ventana`); PR-09 y PR-13: texto de sabor,
## efectos a futuro por sector y cartas de oposición nuevas.

var _fallos := 0

func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _vio(m: MotorTurno, semanas: int, id: String) -> bool:
	var vio := false
	for _w in range(semanas):
		m.terminar_turno()
		for ev in m.ultimos_eventos:
			vio = vio or String(ev["id"]) == id
	return vio


func _evt(datos: Dictionary, id: String) -> Dictionary:
	return datos["eventos"].filter(func(e: Dictionary) -> bool: return String(e["id"]) == id)[0]


func _init() -> void:
	var datos := Datos.cargar_todo()
	# cuenta regresiva: sin resolver, la crisis escala; resuelta, no
	var m := AyudaV2.gobierno(datos, 31)
	var res := m.eventos.aplicar_evento(_evt(datos, "evt_ext_derrame"))
	_check(int(res.get("plazo", 0)) == 3 and String(res["descripcion"]).contains("Cuenta regresiva"), "el evento con plazo avisa la cuenta regresiva")
	var cr := m.eventos.cuentas_regresivas()
	_check(cr.size() == 1 and int(cr[0]["semanas"]) == 3, "la cuenta regresiva queda abierta con 3 semanas")
	m.eventos.decidir("evt_ext_derrame", 2)  # esperar: no resuelve
	_check(_vio(m, 4, "evt_cad_marea_negra"), "sin resolver a tiempo, la crisis escala")
	var m2 := AyudaV2.gobierno(datos, 32)
	m2.eventos.aplicar_evento(_evt(datos, "evt_ext_derrame"))
	m2.eventos.decidir("evt_ext_derrame", 0)
	_check(m2.eventos.cuentas_regresivas().is_empty(), "resolver desactiva la cuenta regresiva")
	_check(not _vio(m2, 4, "evt_cad_marea_negra"), "resuelta, la crisis no escala")
	# cadena de tres pasos
	var m3 := AyudaV2.gobierno(datos, 33)
	m3.eventos.aplicar_evento(_evt(datos, "evt_ext_gripe_aviar"))
	m3.eventos.decidir("evt_ext_gripe_aviar", 1)
	_check(_vio(m3, 3, "evt_cad_precio_huevos"), "segundo paso de la cadena")
	_check(bool(m3.eventos.decidir("evt_cad_precio_huevos", 0)["ok"]), "se decide el segundo paso")
	_check(_vio(m3, 5, "evt_cad_bioseguridad"), "tercer paso de la cadena")
	# ventana de oportunidad: solo con la opción que la abre y solo por sus semanas
	var m4 := AyudaV2.gobierno(datos, 34)
	_check(is_equal_approx(m4.eventos.mult_ventana("obras"), 1.0), "sin ventana, multiplicador 1")
	m4.eventos.aplicar_evento(_evt(datos, "evt_ext_credito_multilateral"))
	_check(is_equal_approx(m4.eventos.mult_ventana("obras"), 1.0), "la ventana con opción no abre antes de decidir")
	m4.eventos.decidir("evt_ext_credito_multilateral", 0)
	_check(is_equal_approx(m4.eventos.mult_ventana("obras"), 1.4) and is_equal_approx(m4.eventos.mult_ventana("salud"), 1.0), "la ventana sube solo su categoría")
	_check(m4.eventos.ventanas_abiertas().size() == 1, "la ventana aparece como abierta")
	for _w in range(5):
		m4.terminar_turno()
	_check(is_equal_approx(m4.eventos.mult_ventana("obras"), 1.0) and m4.eventos.ventanas_abiertas().is_empty(), "la ventana se cierra a las 5 semanas")
	var m5 := AyudaV2.gobierno(datos, 35)
	m5.eventos.aplicar_evento(_evt(datos, "evt_ext_alza_litio"))
	_check(is_equal_approx(m5.eventos.mult_ventana("energia"), 1.3), "ventana sin opción: abre al ocurrir")
	# PR-09 y PR-13: sabor en todas las cartas generales y cartas de oposición más variadas
	var generales: Array = datos["cartas"].filter(func(c: Dictionary) -> bool: return not c.has("disponibilidad") and not bool(c.get("curada", false)))
	_check(generales.all(func(c: Dictionary) -> bool: return String(c.get("sabor", "")) != ""), "toda carta general tiene texto de sabor")
	var opo: Array = datos["cartas"].filter(func(c: Dictionary) -> bool: return String(c["categoria"]) == "oposicion")
	_check(opo.size() >= 34, "al menos 34 cartas de oposición (%d)" % opo.size())
	_check(opo.filter(func(c: Dictionary) -> bool: return c.has("riesgo") or c.has("diferido")).size() >= 14, "cartas de oposición con riesgo o efecto a futuro")
	print("test_eventos_cadenas: ", "OK" if _fallos == 0 else "FALLO")
	quit(1 if _fallos > 0 else 0)
