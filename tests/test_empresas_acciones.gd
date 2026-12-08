extends SceneTree
## V3-06..V3-08: acciones por empresa. Fuera del gobierno se rechazan; en gobierno: retiro, potenciar, modernizar (lista en su plazo),
## expandir (sin tope duro: costo creciente y crecimiento cada vez más lento), tarifa, dotación y gerente cambian el estado y el resultado; una por empresa por semana; las parciales no
## se gestionan; las razones tienen texto; sin acciones no se crea estado; el replay con acciones es idéntico.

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
	for sd in range(5652, 5670):
		rng.seed = sd
		m = Partida.crear(datos, sd, GeneradorPartido.construir_partido("Emp", "EMP", "metropolitana", resp, datos["ideologia"]))
		_check(not bool(m.mod.empresas.verificar("potenciar", "codelco", "")["ok"]), "en campaña no se gestionan empresas")
		for _s in range(int(datos["leyes"]["hemiciclo"]["semanas_campana"])):
			Bots.jugar_turno(m, "codicioso", rng)
			m.terminar_turno()
		if Bots.elegir(m, datos, "codicioso", rng) and m.estado.etapa == "gobierno":
			break
	_check(m.estado.etapa == "gobierno", "un bot llega al gobierno")
	var me: MotorEmpresas = m.mod.empresas
	_check(not m.estado.extra.has("empresas"), "sin acciones no hay estado de empresas")
	var parcial := ""
	for e in me.empresas():
		if String(e["control"]) == "parcial":
			parcial = String(e["id"])
			break
	_check(String(me.actuar("potenciar", parcial).get("razon", "")) == "empresa_parcial", "una empresa parcial no se gestiona")
	_check(String(me.actuar("volar", "codelco").get("razon", "")) == "empresa_invalida", "acción inexistente")
	var cod := me.buscar("codelco")
	var r0 := me.resultado_anual(cod)
	var f0 := m.estado.ind("fiscal")
	_check(bool(me.actuar("potenciar", "codelco")["ok"]), "potenciar Codelco")
	_check(m.estado.ind("fiscal") < f0 and me.resultado_anual(cod) > r0, "potenciar cuesta caja y sube el resultado")
	_check(String(me.actuar("expandir", "codelco").get("razon", "")) == "empresa_ya_semana", "una decisión por empresa por semana")
	_check(bool(me.actuar("retiro", "metro", "100")["ok"]), "retiro al 100 % en Metro")
	_check(String(me.actuar("retiro", "asmar", "33").get("razon", "")) == "empresa_parametro", "retiro fuera de la lista")
	_check(bool(me.actuar("modernizar", "enap")["ok"]), "modernizar ENAP")
	_check(bool(me.actuar("tarifa", "correos", "bajar")["ok"]), "bajar tarifa de Correos")
	_check(bool(me.actuar("dotacion", "efe", "menos")["ok"]), "recortar dotación de EFE")
	_check(bool(me.actuar("nombrar", "tvn", "operador")["ok"]), "nombrar operador en TVN")
	_check(String(me.actuar("nombrar", "bancoestado", "costo_fiscal").get("razon", "")) == "empresa_parametro", "gerente inexistente")
	for _i in range(16):
		Bots.jugar_turno(m, "codicioso", rng)  # §EN: con el umbral de crisis más alto, pasar 16 semanas sin gobernar puede hacer caer al gobierno
		m.terminar_turno()
	_check(int(me.estado_de("enap")["mod_lista"]) == -1 and float(me.estado_de("enap")["cap"]) > 0.0, "la modernización queda lista en su plazo")
	_check(String(me.actuar("modernizar", "enap").get("razon", "")) != "empresa_obra_en_curso", "tras terminar se puede modernizar de nuevo")
	var n := 0
	var costos: Array = []
	var ganancias: Array = []
	for _i in range(5):  # §DU: sin tope duro de expansiones; cada una cuesta más y suma menos capacidad
		var c0 := me.costo("expandir", "polla")
		var cap0 := float(me.estado_de("polla")["cap"])
		var f1 := m.estado.ind("fiscal")
		if bool(me.actuar("expandir", "polla")["ok"]):
			n += 1
			costos.append(c0)
			ganancias.append(float(me.estado_de("polla")["cap"]) - cap0)
			_check(is_equal_approx(f1 - m.estado.ind("fiscal"), c0), "la expansión cobra su costo creciente")
		Bots.jugar_turno(m, "codicioso", rng)  # el gobierno sigue jugando: si solo pasa semanas, la aprobación cae y la partida puede terminar en crisis según el mazo
		m.terminar_turno()
	_check(n == 5, "las expansiones no tienen tope duro (%d de 5)" % n)
	for k in range(1, costos.size()):
		_check(float(costos[k]) > float(costos[k - 1]) and float(ganancias[k]) < float(ganancias[k - 1]) and float(ganancias[k]) > 0.0, "cada expansión cuesta más y crece menos (%d)" % k)
	for r in ["empresa_invalida", "empresa_sin_gobierno", "empresa_parcial", "empresa_ya_semana", "empresa_sin_caja", "empresa_parametro", "empresa_obra_en_curso", "empresa_tope"]:
		_check(Razones.TEXTOS.has(r), "la razón %s tiene texto" % r)
	var g: Dictionary = JSON.parse_string(JSON.stringify(m.estado.exportar_guardado(Datos.huella(datos))))
	var rep := Partida.reproducir(datos, g)
	_check(rep != null and rep.estado.calcular_huella() == m.estado.calcular_huella(), "el replay con acciones de empresas es idéntico")
	if _fallos == 0:
		print("PRUEBA DE ACCIONES DE EMPRESAS SUPERADA")
	quit(1 if _fallos > 0 else 0)
