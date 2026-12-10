extends SceneTree
## P07-01: consola de trucos escondida. Cambia cada tipo de estadística, marca la partida «con trucos» para siempre, se reproduce
## idéntica desde el guardado, no se abre sin el gesto secreto y se abre con él.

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
	var m := Partida.crear(datos, 777, GeneradorPartido.construir_partido("Tru", "TRU", "metropolitana", resp, datos["ideologia"]))
	var tr: MotorTrucos = m.mod.trucos
	var e := m.estado
	_check(not tr.con_trucos(), "una partida nueva no tiene trucos")
	var h0 := e.calcular_huella()
	_check(not bool(tr.aplicar("no_existe", 5.0)["ok"]), "un truco inválido se rechaza")
	_check(not bool(tr.aplicar("capital", 0.0)["ok"]), "un truco sin cambio se rechaza")
	_check(e.calcular_huella() == h0 and not tr.con_trucos(), "el rechazo no cambia nada ni marca la partida")
	var cap := e.ind("capital")
	_check(bool(tr.aplicar("capital", -tr.paso("capital"))["ok"]), "bajar capital")
	_check(is_equal_approx(e.ind("capital"), cap - tr.paso("capital")), "el capital baja un paso")
	_check(tr.con_trucos() and tr.usos() == 1, "el primer truco marca la partida")
	var pa := e.pa_actual
	tr.aplicar("movimientos", 1.0)
	_check(e.pa_actual == pa + 1, "sube movimientos")
	var eco: String = String(datos["leyes"]["economia"]["indicadores"][0]["id"])
	var v0 := m.economia.valor(eco)
	tr.aplicar("eco:" + eco, tr.paso("eco:" + eco))
	_check(m.economia.valor(eco) > v0, "sube un indicador económico")
	var regs: Array = e.aprobacion_regional.keys()
	if not regs.is_empty():
		var r := String(regs[0])
		var a0 := float(e.aprobacion_regional[r])
		tr.aplicar("region:" + r, -5.0)
		_check(float(e.aprobacion_regional[r]) < a0 or a0 <= 0.0, "baja la aprobación de una región")
	_check(tr.usos() >= 4, "cada truco cuenta")
	var g: Dictionary = JSON.parse_string(JSON.stringify(e.exportar_guardado(Datos.huella(datos))))
	_check(ValidarGuardado.guardado_valido(g), "el guardado con trucos es válido")
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == e.calcular_huella(), "el replay con trucos es idéntico")
	_check(rep != null and rep.mod.trucos.con_trucos(), "la marca «con trucos» sobrevive al guardado")
	_check(not bool(datos["leyes"]["trucos"]["habilitada_release"]), "la consola no está en ningún menú de lanzamiento")
	# Empresas del Estado (solo gobernando): «+» suma capacidad como un aporte de capital, sin costo; «−» la baja.
	var mg := Partida.crear(datos, 778, GeneradorPartido.construir_partido("Gob", "GOB", "metropolitana", resp, datos["ideologia"]))
	_check(not mg.mod.trucos.valido("empresa:" + String(mg.mod.empresas.empresas()[0]["id"])), "en campaña no hay trucos de empresas")
	mg.estado.etapa = "gobierno"
	var trg := mg.mod.trucos
	var eid := String(mg.mod.empresas.empresas()[0]["id"])
	var cap0 := float(mg.mod.empresas.estado_de(eid)["cap"])
	var caja0 := mg.estado.ind("fiscal")
	_check(trg.valido("empresa:" + eid), "gobernando, la capacidad de una empresa está en la consola")
	trg.aplicar("empresa:" + eid, trg.paso("empresa:" + eid))
	var cap1 := float(mg.mod.empresas.estado_de(eid)["cap"])
	_check(cap1 > cap0, "el truco sube la capacidad de la empresa")
	_check(is_equal_approx(mg.estado.ind("fiscal"), caja0), "el truco de empresa no cobra caja")
	_check(mg.mod.empresas.multiplicador(eid) > 1.0, "la empresa rinde más con la capacidad extra")
	trg.aplicar("empresa:" + eid, -trg.paso("empresa:" + eid))
	_check(float(mg.mod.empresas.estado_de(eid)["cap"]) < cap1, "el truco baja la capacidad")
	# Gesto secreto: menos toques no abre; los toques necesarios sí.
	var host := Control.new()
	host.set_script(load("res://tests/ayuda_host_motor.gd"))
	host.set("motor", m)
	root.add_child(host)
	var cab := Label.new()
	host.add_child(cab)
	ConsolaTrucos.vigilar(cab)
	var n := int(datos["leyes"]["trucos"]["toques_para_abrir"])
	var suelta := InputEventMouseButton.new()
	suelta.button_index = MOUSE_BUTTON_LEFT
	suelta.pressed = false
	for i in n - 1:
		cab.gui_input.emit(suelta)
	_check(host.get_node_or_null("ConsolaTrucos") == null, "con %d toques no se abre" % (n - 1))
	cab.gui_input.emit(suelta)
	_check(host.get_node_or_null("ConsolaTrucos") != null, "con %d toques seguidos se abre" % n)
	# Cada fila muestra su nombre y valor: la etiqueta llena el alto de la fila (con clip_text quedaba en 1 px, invisible).
	var con := ConsolaTrucos.new()
	con.motor = m
	con._ready()  # arma las filas sin esperar un cuadro: la prueba corre dentro de _init
	if con._lista != null:
		var filas_ok := con._lista.get_child_count() > 0
		for fila in con._lista.get_children():
			var nom := fila.get_child(0) as Label
			filas_ok = filas_ok and nom != null and nom.text != "" and (nom.size_flags_vertical & Control.SIZE_FILL) != 0
		_check(filas_ok, "cada fila de la consola tiene su nombre visible")
		var con_nombre := false
		for fila in con._lista.get_children():
			con_nombre = con_nombre or String((fila.get_child(0) as Label).text).begins_with("Aprobación Arica y Parinacota")
		_check(con_nombre, "las regiones aparecen con su nombre, no con su id")
	else:
		_check(false, "la consola arma su lista de filas")
	con.free()
	host.queue_free()
	if _fallos == 0:
		print("PRUEBA DE TRUCOS SUPERADA")
	quit(1 if _fallos > 0 else 0)
