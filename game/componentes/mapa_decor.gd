class_name MapaDecor
extends Control
## Capa animada sobre el mapa: barcos que se mecen y pulso sobre la región elegida. Barata: solo redibuja ~20 fps.
## Con Ajustes › «Reducir movimiento» (o sin animaciones) se dibuja quieta: un solo dibujado y sin redibujar en _process.

var mapa: MapaChile
var _t: float = 0.0
var _acum: float = 0.0
var _animado: bool = true
var fiesta: String = "":  # Feriados.fiesta_semana(): luces en Navidad o fuegos de Año Nuevo (issue #112); Fiestas Patrias sin banderas en el mapa
	set(v):
		if v != fiesta:
			fiesta = v
			queue_redraw()
var _fuegos_prox: float = 0.0


func _ready() -> void:
	_actualizar_modo()


func _actualizar_modo() -> void:
	## Fija el modo según el ajuste; al pasar a estático se dibuja una última vez con la fase en cero.
	var nuevo := Movimiento.intenso()
	if nuevo == _animado and is_processing() == nuevo:
		return
	_animado = nuevo
	set_process(_animado)
	if not _animado:
		_t = 0.0
		_acum = 0.0
		queue_redraw()


func _process(delta: float) -> void:
	if not Movimiento.intenso():
		_actualizar_modo()
		return
	_t += delta
	_acum += delta
	if _acum >= 0.05 and is_visible_in_tree():
		_acum = 0.0
		queue_redraw()
	if fiesta == "anio_nuevo" and mapa != null and _t >= _fuegos_prox and is_visible_in_tree():
		_fuegos_prox = _t + 2.4
		mapa.lanzar_fuegos("valparaiso", 0.0, false)  # Año Nuevo en Valparaíso, sin sonido para no cansar


func _barco(c: Vector2) -> void:
	var y := sin(_t * 1.6 + c.x) * 1.6
	var o := c + Vector2(0, y)
	draw_colored_polygon(PackedVector2Array([o + Vector2(-9, 0), o + Vector2(9, 0), o + Vector2(6, 5), o + Vector2(-6, 5)]), Tema.CREMA)
	draw_colored_polygon(PackedVector2Array([o + Vector2(-1, -1), o + Vector2(-1, -12), o + Vector2(7, -1)]), Tema.ROJO)
	draw_line(o + Vector2(-1, -1), o + Vector2(-1, -13), Tema.CREMA, 1.2)
	draw_arc(o + Vector2(0, 7), 8.0, PI * 0.1, PI * 0.9, 8, Color(0.6, 0.85, 1.0, 0.35), 1.2)


func _draw() -> void:
	if mapa == null:
		return
	var h := size.y - 16.0
	_barco(Vector2(size.x * 0.06 + 6.0, 8.0 + h * 0.37))
	_barco(Vector2(size.x * 0.05 + 12.0, 8.0 + h * 0.62))
	# Fiestas Patrias: sin banderitas en el mapa («en el juego veo banderitas de chile por el mapa, sacalas», dueño, dic-2026)
	if fiesta == "navidad":
		var colores := [Tema.ORO, Tema.ROJO, Tema.CREMA, Color("#4CC38A")]
		var k := 0
		for id: String in mapa.valores.keys():
			var c0 := mapa.a_pantalla(mapa.centro(id))
			for j in range(4):  # guirnalda de cuatro luces sobre cada región
				var brillo := 0.6 + 0.4 * sin(_t * 4.0 + float(k * 3 + j))
				var pl := c0 + Vector2(-12.0 + 8.0 * float(j), -12.0 + 3.0 * float(j % 2))
				draw_circle(pl, 4.5, Color(colores[(k + j) % colores.size()], 0.25 * brillo))
				draw_circle(pl, 2.6, Color(colores[(k + j) % colores.size()], brillo))
			k += 1
	if mapa.seleccion != "" and mapa.valores.has(mapa.seleccion):
		var c := mapa.a_pantalla(mapa.centro(mapa.seleccion))  # con el zoom del jugador
		var f := fmod(_t * 0.9, 1.0)
		draw_arc(c, 8.0 + f * 18.0, 0.0, TAU, 28, Color(Tema.ORO, 1.0 - f), 2.0)
		draw_arc(c, 6.0, 0.0, TAU, 20, Tema.ORO, 2.0)
