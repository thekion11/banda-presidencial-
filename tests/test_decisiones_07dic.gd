extends SceneTree
## Decisiones del dueño del 7-dic-2026 (docs/DECISIONES.md): nombre de la Cámara (#198), música apagada por defecto en
## Android (#211), mano agrupada por color de ministerio (#158), costo de la «máxima eficacia» del gabinete y «Nueva Clave Única».

var _fallos: int = 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		print("FALLO DECISIONES 07DIC: ", msg)


func _init() -> void:
	var datos := Datos.cargar_todo()
	var leyes: Dictionary = datos["leyes"]
	# 1: nombre de la Cámara
	_check(String(leyes["congreso"]["nombres"]["camara"]) == "Cámara de Diputadas y Diputados", "la Cámara se llama «Cámara de Diputadas y Diputados»")
	# 10: Nueva Clave Única
	var nombres: Array = leyes["tecnologias"]["catalogo"].map(func(t: Dictionary) -> String: return String(t["nombre"]))
	_check(nombres.has("Nueva Clave Única") and not nombres.has("Clave Única 2.0"), "la tecnología se llama «Nueva Clave Única»")
	# 2: música apagada por defecto en Android, encendida en Windows
	_check(not Ajustes.musica_por_defecto("Android") and Ajustes.musica_por_defecto("Windows"), "música: apagada en Android, encendida en Windows")
	# 5: la mano se agrupa por color (categoría) sin tocar la mano
	var mano := [{"categoria": "salud"}, {"categoria": "obras"}, {"categoria": "salud"}, {"categoria": "hacienda"}, {"categoria": "obras"}]
	var copia := mano.duplicate(true)
	var lugar := ManoUI.lugares_agrupados(mano)
	_check(lugar == [0, 2, 1, 4, 3], "lugares agrupados por color (%s)" % str(lugar))
	_check(mano == copia, "agrupar no cambia la mano")
	# 8: la máxima eficacia cuesta capital político; el equilibrado es gratis
	var motor := AyudaV2.gobierno(datos, 11)
	var costo := RellenoGabinete.costo(motor, "eficaz")
	_check(costo > 0.0 and costo <= 5.0, "la máxima eficacia tiene un costo bajo en capital (%s)" % str(costo))
	_check(RellenoGabinete.costo(motor, "equilibrado") == 0.0, "el relleno equilibrado es gratis")
	var antes := motor.estado.ind("capital")
	var n_ent := motor.estado.entradas.size()
	_check(bool(RellenoGabinete.cobrar(motor, "eficaz")["ok"]), "se puede pagar la máxima eficacia")
	_check(is_equal_approx(motor.estado.ind("capital"), antes - costo), "se descuenta el capital (%s -> %s)" % [str(antes), str(motor.estado.ind("capital"))])
	_check(motor.estado.entradas.size() == n_ent + 1, "el cobro queda en el guardado")
	var antes2 := motor.estado.ind("capital")
	_check(bool(RellenoGabinete.cobrar(motor, "equilibrado")["ok"]) and motor.estado.ind("capital") == antes2, "el equilibrado no cobra")
	motor.estado.indicadores["capital"] = costo - 0.5
	_check(String(RellenoGabinete.cobrar(motor, "eficaz").get("razon", "")) == "capital_insuficiente", "sin capital no se cobra")
	_check(motor.estado.ind("capital") == costo - 0.5, "sin capital no cambia nada")
	motor.estado.indicadores["capital"] = 50.0
	motor.mod.reproducir({"modulo": "relleno", "accion": "eficaz", "a": "", "b": ""})
	_check(is_equal_approx(motor.estado.ind("capital"), 50.0 - costo), "el replay repite el cobro")
	# 7-dic-2026 (b): al deshacer, el capital vuelve en cuotas semanales, no de golpe; el replay agenda lo mismo
	var sem := RellenoGabinete.semanas_reembolso(motor, "eficaz")
	_check(sem >= 2, "la devolución dura varias semanas (%d)" % sem)
	motor.estado.indicadores["capital"] = 50.0
	var n_dev := motor.estado.entradas.size()
	var dev := RellenoGabinete.devolver(motor, "eficaz")
	_check(bool(dev["ok"]) and motor.estado.ind("capital") == 50.0, "deshacer no devuelve de golpe")
	_check(motor.estado.entradas.size() == n_dev + 1, "la devolución queda en el guardado")
	_check(not bool(RellenoGabinete.devolver(motor, "equilibrado")["ok"]), "el equilibrado no tiene nada que devolver")
	var copia_extra: Dictionary = motor.estado.extra.duplicate(true)
	for i in sem:
		RellenoGabinete.amanecer(motor)
		_check(is_equal_approx(motor.estado.ind("capital"), 50.0 + costo * float(i + 1) / float(sem)), "cuota %d de %d" % [i + 1, sem])
	RellenoGabinete.amanecer(motor)
	_check(is_equal_approx(motor.estado.ind("capital"), 50.0 + costo) and not motor.estado.extra.has("reembolso_relleno"), "se devuelve exactamente el costo")
	motor.estado.extra.erase("reembolso_relleno")
	motor.mod.reproducir({"modulo": "relleno", "accion": "eficaz", "a": "devolver", "b": ""})
	_check(motor.estado.extra.get("reembolso_relleno") == copia_extra.get("reembolso_relleno"), "el replay agenda las mismas cuotas")
	print("DECISIONES 07DIC OK" if _fallos == 0 else "DECISIONES 07DIC FALLÓ")
	quit(1 if _fallos > 0 else 0)
