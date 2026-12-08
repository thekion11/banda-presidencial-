extends SceneTree
## Bordes que la mutación de sim/ dejaba vivos: umbral exacto del nivel de carrera, espera tributaria (0 semanas = se puede),
## semanas restantes de una tecnología en curso y relación con un país sumada (no restada) a lo ganado en visitas.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _motor(datos: Dictionary) -> MotorTurno:
	var estado := EstadoSimulacion.new()
	estado.configurar(20261208, int(datos["leyes"]["hemiciclo"]["dias_por_turno"]), datos["leyes"])
	estado.etapa = "gobierno"
	var motor := MotorTurno.new()
	motor.inicializar(estado, datos["cartas"], datos["eventos"], datos["leyes"], datos["ministros"], {"regiones": datos["regiones"], "propuestas": datos["propuestas"]})
	motor.regiones.inicializar(estado, estado.ind("aprobacion"), "", 0.0)
	motor.ejecutar_amanecer()
	motor.robar_mano(5)
	return motor


func _init() -> void:
	var datos := Datos.cargar_todo()
	# 1) Nivel de carrera: un total exactamente igual al mínimo de un nivel alcanza ese nivel.
	var cfg: Dictionary = datos["leyes"]["legado_carrera"]
	for n in cfg["niveles"]:
		var minimo := int(n["min_total"])
		if minimo <= 0:
			continue
		var r := LegadoCarrera.resumen([{"ciclo": 1, "resultado": "fin_mandato", "puntaje": minimo}], cfg)
		_check(String(r["nivel"]) == String(n["nombre"]), "total %d = mínimo da «%s» (dio «%s»)" % [minimo, n["nombre"], r["nivel"]])
	# 2) Impuestos: al empezar no hay espera y se pueden mover; después del cambio sí la hay.
	var m := _motor(datos)
	var aj: MotorAjustes = m.mod.ajustes
	m.estado.pa_actual = 10
	m.estado.indicadores["capital"] = 100.0
	_check(aj.semanas_para_tributaria() == 0, "al empezar no hay espera tributaria")
	_check(bool(aj.verificar_impuestos(1)["ok"]), "sin espera se pueden subir los impuestos: %s" % str(aj.verificar_impuestos(1)))
	_check(bool(aj.mover_impuestos(1)["ok"]) and String(aj.verificar_impuestos(-1).get("razon", "")) == "impuestos_muy_pronto", "tras moverlos hay que esperar")
	# 3) Tecnologías: lo que falta es la duración menos lo avanzado.
	var mt: MotorTecnologias = m.mod.tecnologias
	m.estado.indicadores["fiscal"] = 100.0
	var ini := mt.iniciar("ciberseguridad")
	_check(bool(ini["ok"]), "se inicia ciberseguridad: %s" % str(ini))
	m.estado.extra["tec"]["activos"]["ciberseguridad"] = 2
	_check(mt.semanas_restantes("ciberseguridad") == int(mt.definicion("ciberseguridad")["semanas"]) - 2, "semanas restantes = duración - avance")
	# 4) Mundo: lo ganado en visitas se suma a la relación.
	m.cerrar()
	var resp: Array[Dictionary] = []
	for pr in datos["ideologia"]["preguntas"]:
		resp.append(pr["opciones"][1])
	m = Partida.crear(datos, 9, GeneradorPartido.construir_partido("Bordes", "BOR", "metropolitana", resp, datos["ideologia"]))
	var mm: MotorMundo = m.mod.mundo
	var iso := "ARG"
	var antes := mm.relacion(iso)
	var delta := -5.0 if antes > 50.0 else 5.0
	mm.sumar_relacion(iso, delta)
	_check(is_equal_approx(mm.relacion(iso), clampf(antes + delta, 0.0, 100.0)), "la relación suma lo ganado (%f -> %f)" % [antes, mm.relacion(iso)])
	m.estado.etapa = "gobierno"
	# 5) Empresas: la primera decisión de la semana no choca con «ya decidiste esta semana»; la segunda sí.
	var me: MotorEmpresas = m.mod.empresas
	m.estado.indicadores["fiscal"] = 100.0
	_check(String(me.prop.verificar("cerrar", "codelco", "").get("razon", "")) != "empresa_ya_semana", "sin decisión previa no hay bloqueo semanal")
	_check(bool(me.actuar("potenciar", "codelco")["ok"]), "potenciar Codelco")
	_check(String(me.prop.verificar("cerrar", "codelco", "").get("razon", "")) == "empresa_ya_semana", "tras decidir, otra decisión espera a la semana siguiente")
	# 6) Acuerdos: negociar por cuenta propia cobra movimientos (solo la propuesta de un país es gratis).
	var ac: MotorAcuerdos = m.mod.acuerdos
	m.estado.pa_actual = 0
	m.estado.indicadores["capital"] = 100.0
	_check(String(ac.negociar("tlc_filipinas").get("razon", "")) == "pa_insuficiente", "sin movimientos no se negocia: %s" % str(ac.negociar("tlc_filipinas")))
	# 7) Epílogo: con todas las promesas pendientes el legado es 0 y no hay final de estadista.
	m.estado.etapa = "fin_mandato"
	m.estado.indicadores["aprobacion"] = 90.0
	for i in range(4):
		m.estado.obras_terminadas.append({"id": "obra_%d" % i})
	m.estado.promesas_campana.clear()
	m.estado.promesas_campana.append({"id": "p1", "cumplida": false})
	m.estado.promesas_campana.append({"id": "p2", "cumplida": false})
	_check(String(m.mandato.epilogo().get("id", "")) != "estadista", "sin promesas cumplidas no hay epílogo de estadista")
	m.cerrar()
	print("test_bordes_pulido: ", "OK" if _fallos == 0 else "%d fallos" % _fallos)
	quit(1 if _fallos > 0 else 0)
