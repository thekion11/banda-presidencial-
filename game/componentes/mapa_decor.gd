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
## Puertos reales (lista de bots #129): nombre, latitud y longitud de la ciudad puerto (fuente: data/fuentes.json › puertos_chile_2026).
## Se marcan con un ancla; los dos barcos se mecen frente a Valparaíso y San Antonio.
const PUERTOS := [
	["Arica", -18.476, -70.321], ["Iquique", -20.204, -70.152], ["Antofagasta", -23.650, -70.400],
	["Coquimbo", -29.950, -71.339], ["Valparaíso", -33.036, -71.628], ["San Antonio", -33.593, -71.616],
	["Talcahuano", -36.715, -73.115], ["Puerto Montt", -41.486, -72.940], ["Punta Arenas", -53.163, -70.909],
]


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


func _ancla(c: Vector2) -> void:
	## Puerto: punto crema con anillo oceánico y un ancla mínima (sin texto: los nombres de ciudad ya están en el mapa).
	draw_circle(c, 4.2, Color(Tema.OCEANO, 0.85))
	draw_line(c + Vector2(0, -2.6), c + Vector2(0, 2.4), Tema.CREMA, 1.2)
	draw_arc(c + Vector2(0, 0.6), 2.2, PI * 0.15, PI * 0.85, 6, Tema.CREMA, 1.2)


func _draw() -> void:
	if mapa == null:
		return
	for p in PUERTOS:
		var c := mapa.punto_geo(float(p[1]), float(p[2]))
		if c == Vector2.INF:
			break
		_ancla(c)
		if p[0] == "Valparaíso" or p[0] == "San Antonio":
			_barco(c + Vector2(-16.0, 2.0))  # mar adentro, al oeste del puerto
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
