extends SceneTree
## V3-11/V3-12: subsidios con costo recurrente. Ajustar un flexible cambia el fiscal cada semana; los fijados por ley se rechazan sin
## cambiar la huella; una vez por año; derogar resta aprobación; el replay es idéntico.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	var datos := Datos.cargar_todo()
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	var m: MotorTurno = null
	var rng := RandomNumberGenerator.new()
	for sd in range(5150, 5170):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Sub", "SUB", "metropolitana", resp, datos["ideologia"]))
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var sb: MotorSubsidios = m.mod.subsidios
	var cfg: Dictionary = datos["leyes"]["subsidios"]
	_check(sb.catalogo.size() >= 10, "catálogo de subsidios cargado")
	var hay_fijo := false
	for s in sb.catalogo:
		hay_fijo = hay_fijo or not bool(s["flexible"])
		_check(String(s["base_legal"]) != "" and String(s["fuente"]) != "", "cada subsidio cita base legal y fuente")
	_check(hay_fijo, "hay subsidios fijados por ley")
	_check(is_equal_approx(sb.costo_total(), sb.costo_base()), "al empezar el costo es el de partida")
	var h0 := m.estado.calcular_huella()
	var r := sb.ajustar("pgu", -1)
	_check(not bool(r["ok"]) and String(r["razon"]) == "subsidio_inflexible", "la PGU (Ley 21.419) no se ajusta desde el panel")
	_check(not bool(sb.derogar("gratuidad")["ok"]), "la gratuidad no se deroga desde el panel")
	_check(not bool(sb.ajustar("no_existe", 1)["ok"]) and not bool(sb.ajustar("ds49", 3)["ok"]), "id o dirección inválidos se rechazan")
	_check(m.estado.calcular_huella() == h0, "los rechazos no cambian la huella")
	var aprob := m.estado.ind("aprobacion")
	r = sb.ajustar("pae_junaeb", -1)
	_check(bool(r["ok"]) and is_equal_approx(float(r["factor"]), 1.0 - float(cfg["ajuste_paso"])), "recortar un flexible baja su factor")
	_check(m.estado.ind("aprobacion") <= aprob, "recortar no sube la aprobación")
	_check(sb.costo_total() < sb.costo_base(), "el costo semanal baja")
	_check(String(sb.ajustar("pae_junaeb", 1).get("razon", "")) == "subsidio_ajustado", "un ajuste por año")
	r = sb.ajustar("ds49", 1)
	_check(bool(r["ok"]), "subir otro flexible")
	m.terminar_turno()
	var ap := m.estado.ind("aprobacion")
	_check(bool(sb.derogar("ds52_arriendo")["ok"]) and is_zero_approx(sb.factor("ds52_arriendo")), "derogar un flexible")
	_check(m.estado.ind("aprobacion") <= ap, "derogar cuesta aprobación")
	_check(String(sb.ajustar("ds52_arriendo", 1).get("razon", "")) == "subsidio_derogado", "un derogado no se ajusta")
	m.terminar_turno()
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "el replay con subsidios es idéntico")
	_check(rep != null and is_equal_approx(rep.mod.subsidios.costo_total(), sb.costo_total()), "el replay reconstruye el gasto permanente")
	var esperado := sb.costo_base() - sb.costo_total()
	var fis := m.estado.ind("fiscal")
	sb.amanecer()
	_check(is_equal_approx(m.estado.ind("fiscal"), clampf(fis + esperado, 0.0, 100.0)), "el amanecer aplica la diferencia de costo al fiscal")
	if _fallos == 0:
		print("PRUEBA DE SUBSIDIOS SUPERADA")
	quit(1 if _fallos > 0 else 0)
