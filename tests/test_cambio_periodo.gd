extends SceneTree
## Al cambiar de periodo (fin de mandato, crisis o derrota -> oposición o campaña) no quedan cosas colgando del calendario anterior:
## los proyectos de ley en trámite mueren y su carta vuelve a estar disponible, el presupuesto extra y las consecuencias programadas se
## limpian, y lo que SECTRA tenía en curso termina al empezar. Antes una ley quedaba con su votación en el día 1.457 del periodo cerrado
## y no se votaba en todo el gobierno siguiente.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO CAMBIO PERIODO: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var m := AyudaV2.gobierno(datos, 33, [])
	var e := m.estado
	e.cartas_ejecutadas["ley_en_tramite"] = true
	e.cartas_ejecutadas["ley_en_agenda"] = true
	e.cartas_ejecutadas["ley_ya_aprobada"] = true
	e.proyectos_ley.append({"carta_id": "ley_en_tramite", "tipo_ley": "ley_simple", "dia_votacion": 1457, "escala": 1.0, "region": ""})
	e.agenda.append({"carta_id": "ley_en_agenda", "etapa": 1})
	e.presupuesto = {"activos": {"min_obras": {"nivel": "alto", "desde": 200, "hasta": 213}}, "libre": {"min_salud": 215}}
	e.pendientes.append({"tipo": "efecto", "semana": 400, "origen": "x"})
	e.sectra["proyecto_x"] = {"etapa": 1, "hasta": 1460}
	e.sectra["proyecto_listo"] = {"etapa": 3, "hasta": 0}
	e.cartas_ejecutadas["reforma_reeleccion"] = true  # presentada tarde: sigue en trámite cuando termina el mandato
	e.proyectos_ley.append({"carta_id": "reforma_reeleccion", "tipo_ley": "reforma_constitucional", "dia_votacion": 1499, "escala": 1.0, "region": ""})
	e.pendientes.append({"tipo": "efecto", "semana": 400, "origen": "ley_en_tramite", "efectos": [], "texto": "", "carta": true})
	e.turno_actual = 209
	m.mandato.finalizar("fin_mandato")
	_check(not e.cartas_ejecutadas.has("reforma_reeleccion") and e.proyectos_ley.is_empty(), "al terminar el mandato, una reforma sin votar no cuenta como aprobada")
	_check(not e.pendientes.any(func(p: Dictionary) -> bool: return String(p["origen"]) == "ley_en_tramite"), "y la consecuencia que programó una ley sin votar se anula")
	_check(bool(m.continuar_carrera().get("ok", false)), "la carrera continúa")
	_check(e.etapa == "oposicion" and e.dia_actual == 1, "empieza el periodo siguiente en su día 1, en la oposición: una reelección en trámite no da derecho a reelegirse")
	_check(e.proyectos_ley.is_empty() and e.agenda.is_empty(), "no queda ningún proyecto de ley en trámite")
	_check(not e.cartas_ejecutadas.has("ley_en_tramite") and not e.cartas_ejecutadas.has("ley_en_agenda"), "las leyes que estaban en trámite se pueden volver a presentar")
	_check(e.cartas_ejecutadas.has("ley_ya_aprobada"), "las leyes ya aprobadas siguen ejecutadas")
	_check(e.presupuesto.is_empty() and e.pendientes.is_empty(), "sin presupuesto extra ni consecuencias del periodo cerrado")
	_check(int(e.sectra["proyecto_x"]["hasta"]) == e.dia_actual and int(e.sectra["proyecto_x"]["etapa"]) == 1, "lo que SECTRA tenía en curso vence al empezar el periodo")
	_check(int(e.sectra["proyecto_listo"]["etapa"]) == 3 and int(e.sectra["proyecto_listo"]["hasta"]) == 0, "lo que SECTRA ya terminó no cambia")
	m.cerrar()
	print("CAMBIO PERIODO: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
