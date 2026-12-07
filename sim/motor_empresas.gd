class_name MotorEmpresas
extends RefCounted
## Empresas del Estado (V3-04, sistemas v3 D): las 36 empresas reales de data/empresas_estado.json y su resultado. El resultado anual
## base de cada una ya está dentro de la caja fiscal de partida, así que aquí solo se suma su desvío: las ligadas a un precio
## (Codelco y ENAMI al cobre, ENAP al petróleo con margen invertido) ganan o pierden según el precio frente a su media y su elasticidad.
## Cada `cada_semanas` semanas de gobierno el desvío acumulado entra a `fiscal` (acotado). La economía ya no mueve la caja con el cobre,
## para no contarlo dos veces. Sin estado propio: todo sale de los precios de la economía. Cifras en data/leyes.json › empresas_estado.

var catalogo: Dictionary = {}  # data/empresas_estado.json (lo asigna Partida.armar)
var _ref: WeakRef
var m: MotorTurno:
	get:
		return _ref.get_ref() as MotorTurno


func _init(p_motor: MotorTurno) -> void:
	_ref = weakref(p_motor)


func _cfg() -> Dictionary:
	return m.catalogo_leyes.get("empresas_estado", {})


func empresas() -> Array:
	## Lista del catálogo (vacía si no se cargó).
	return catalogo.get("empresas", [])


func factor(e: Dictionary) -> float:
	## Multiplicador del resultado por el precio ligado: 1 + elasticidad × (precio / media − 1); 1 si no está ligada a un precio del juego.
	var liga: Variant = e.get("ligada_a", null)
	var el: Dictionary = _cfg().get("elasticidad", {})
	if liga == null or not el.has(String(liga)):
		return 1.0
	var media := m.economia.media(String(liga))
	if media <= 0.0:
		return 1.0
	return 1.0 + float(el[String(liga)]) * (m.economia.valor(String(liga)) / media - 1.0)


func resultado_anual(e: Dictionary) -> float:
	## Resultado anual de la empresa hoy, en puntos fiscales (base × factor del precio).
	return float(e["resultado_anual_ilustrativo"]) * factor(e)


func desvio_semanal() -> float:
	## Suma de (resultado de hoy − base) / semanas del año de todas las empresas: lo que este motor agrega a la caja por semana.
	var s := 0.0
	for e in empresas():
		s += (resultado_anual(e) - float(e["resultado_anual_ilustrativo"])) / float(_cfg()["semanas_por_anio"])
	return s


func resumen() -> Dictionary:
	## Solo salida: {total_base, total_hoy, utilidad, deficit, n} del conjunto, en puntos fiscales al año.
	var base := 0.0
	var hoy := 0.0
	var ut := 0
	var de := 0
	for e in empresas():
		base += float(e["resultado_anual_ilustrativo"])
		var r := resultado_anual(e)
		hoy += r
		if r >= 0.0:
			ut += 1
		else:
			de += 1
	return {"total_base": base, "total_hoy": hoy, "utilidad": ut, "deficit": de, "n": empresas().size()}


func amanecer() -> void:
	## En gobierno, cada `cada_semanas` semanas suma a la caja el desvío de esas semanas (acotado a ± tope_periodo).
	var c := _cfg()
	if c.is_empty() or empresas().is_empty() or m.estado.etapa != "gobierno" or m.estado.turno_actual % int(c["cada_semanas"]) != 0:
		return
	var d := clampf(desvio_semanal() * float(c["cada_semanas"]), -float(c["tope_periodo"]), float(c["tope_periodo"]))
	if not is_zero_approx(d):
		m.fx.sumar_ind("fiscal", d, String(c["texto_motivo"]))
