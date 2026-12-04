extends SceneTree
## Contrato del zoom máximo del mapa (issue #103): 8x. Pellizco, rueda, doble toque y «Ver todo» lo respetan,
## el zoom llega a 8x y el reinicio vuelve a 1x. Sale con código != 0 si algo falla.

const TOPE := 8.0
var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	_correr.call_deferred()


static func _clic(pos: Vector2, p: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = p
	e.position = pos
	return e


func _en_limites(z: MapaZoom, tam: Vector2) -> bool:
	return z.pan.x <= 0.001 and z.pan.y <= 0.001 and z.pan.x >= tam.x * (1.0 - z.zoom) - 0.001 and z.pan.y >= tam.y * (1.0 - z.zoom) - 0.001


func _correr() -> void:
	Movimiento.forzado = 0
	var tam := Vector2(400.0, 800.0)
	var nada := func() -> void: pass
	_check(is_equal_approx(MapaZoom.MAX, TOPE), "MapaZoom.MAX debe ser 8x (%.2f)" % MapaZoom.MAX)
	# pellizco enorme: llega al tope y no lo pasa
	var z := MapaZoom.new()
	var punto := Vector2(120.0, 500.0)
	var g := InputEventMagnifyGesture.new()
	g.factor = 100.0
	g.position = punto
	z.gestionar(g, tam, null, nada)
	_check(is_equal_approx(z.zoom, TOPE), "el pellizco llega a 8x y no más (%.3f)" % z.zoom)
	_check(_en_limites(z, tam), "a 8x el desplazamiento queda dentro de los límites (%s)" % z.pan)
	z.gestionar(g, tam, null, nada)
	_check(z.zoom <= TOPE, "un segundo pellizco no supera 8x (%.3f)" % z.zoom)
	# rueda: desde 1x, pasos repetidos llegan a 8x y se detienen
	var r := MapaZoom.new()
	var rueda := InputEventMouseButton.new()
	rueda.button_index = MOUSE_BUTTON_WHEEL_UP
	rueda.pressed = true
	rueda.position = punto
	var max_visto := 0.0
	for k in range(40):
		r.gestionar(rueda, tam, null, nada)
		max_visto = maxf(max_visto, r.zoom)
		_check(_en_limites(r, tam), "la rueda mantiene la vista dentro de los límites (paso %d)" % k)
	_check(is_equal_approx(r.zoom, TOPE) and max_visto <= TOPE, "la rueda llega a 8x sin pasarse (%.3f)" % max_visto)
	# rueda hacia afuera vuelve a 1x como mínimo
	var abajo := InputEventMouseButton.new()
	abajo.button_index = MOUSE_BUTTON_WHEEL_DOWN
	abajo.pressed = true
	abajo.position = punto
	for k in range(60):
		r.gestionar(abajo, tam, null, nada)
	_check(is_equal_approx(r.zoom, 1.0) and r.pan.is_zero_approx(), "alejar con la rueda no baja de 1x (%.3f)" % r.zoom)
	# doble toque: acerca por debajo del tope; a 8x, otro doble toque vuelve a 1x
	var d := MapaZoom.new()
	d.gestionar(_clic(punto, true), tam, null, nada)
	d.gestionar(_clic(punto, false), tam, null, nada)
	d.gestionar(_clic(punto, true), tam, null, nada)
	d.gestionar(_clic(punto, false), tam, null, nada)
	_check(is_equal_approx(d.zoom, MapaZoom.DOBLE) and d.zoom <= TOPE, "el doble toque acerca %.1fx (%.3f)" % [MapaZoom.DOBLE, d.zoom])
	var l := MapaZoom.new()
	l.ir_a(100.0, punto, tam, root, nada)
	_check(l.zoom <= TOPE and is_equal_approx(l.zoom, TOPE), "ir_a nunca pasa de 8x (%.3f)" % l.zoom)
	l.gestionar(_clic(punto, true), tam, null, nada)
	l.gestionar(_clic(punto, false), tam, null, nada)
	l.gestionar(_clic(punto, true), tam, null, nada)
	l.gestionar(_clic(punto, false), tam, null, nada)
	_check(is_equal_approx(l.zoom, 1.0) and l.pan == Vector2.ZERO, "el doble toque a 8x vuelve a 1x (%.3f)" % l.zoom)
	# «Ver todo» desde 8x: vuelve a 1x sin desplazamiento
	z.ir_a(1.0, tam * 0.5, tam, root, nada)
	_check(is_equal_approx(z.zoom, 1.0) and z.pan == Vector2.ZERO and not z.acercado(), "«Ver todo» desde 8x vuelve a 1x (%.3f)" % z.zoom)
	# límites tras achicar el control a 8x
	var w := MapaZoom.new()
	w.zoom = TOPE
	w.pan = Vector2(-99999.0, -99999.0)
	w.limitar(tam)
	_check(_en_limites(w, tam) and w.zoom == TOPE, "limitar corrige un desplazamiento fuera de rango a 8x (%s)" % w.pan)
	w.zoom = 50.0
	w.limitar(tam)
	_check(w.zoom == TOPE, "limitar recorta un zoom mayor a 8x (%.3f)" % w.zoom)
	if _fallos == 0:
		print("ZOOM MAXIMO 8X OK")
	quit(1 if _fallos > 0 else 0)
