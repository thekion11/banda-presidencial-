class_name TransicionEtapa
extends Control
## Fundido entre etapas (ítem 67 de MEJORAS_PRUEBA_03DIC, autorizado por el dueño el 9-dic-2026): al pasar de Campaña a
## Gobierno la pantalla se cubre con el tono cálido de la campaña (rojo y oro), vira al océano del gobierno y se
## desvanece. Solo colores de la paleta congelada. Solo presentación: no toca el estado. Sin animaciones no aparece;
## con «Reducir movimiento» el fundido es más corto y suave.

const TONOS := {"campana": [Tema.ROJO, Tema.ORO], "gobierno": [Tema.OCEANO, Tema.PANEL], "oposicion": [Tema.PANEL, Tema.OCEANO]}
const DURACION := 1.2

var de: String = "campana"
var a: String = "gobierno"
var _t: float = 0.0


static func mostrar(capa: Node, p_de: String, p_a: String) -> TransicionEtapa:
	if capa == null or not Movimiento.activo() or not TONOS.has(p_de) or not TONOS.has(p_a):
		return null
	var tr := TransicionEtapa.new()
	tr.de = p_de
	tr.a = p_a
	capa.add_child(tr)
	return tr


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE  # no bloquea: el juego sigue debajo mientras se desvanece
	var dur := DURACION if Movimiento.intenso() else DURACION * 0.5
	var tw := create_tween()
	tw.tween_method(func(x: float) -> void:
		_t = x
		queue_redraw(), 0.0, 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(queue_free)


static func color_en(p_de: String, p_a: String, t: float) -> Color:
	## Color del velo en el instante t (0..1): primera mitad vira de la paleta de origen a la de destino, segunda mitad se desvanece.
	var c0: Color = (TONOS[p_de][0] as Color).lerp(TONOS[p_de][1], 0.25)
	var c1: Color = (TONOS[p_a][0] as Color).lerp(TONOS[p_a][1], 0.25)
	var c := c0.lerp(c1, clampf(t * 2.0, 0.0, 1.0))
	c.a = 0.85 * (1.0 - clampf((t - 0.5) * 2.0, 0.0, 1.0))
	return c


func _draw() -> void:
	var c := color_en(de, a, _t)
	draw_rect(Rect2(Vector2.ZERO, size), c)
	var filo := Color(Tema.ORO, c.a * 0.6)  # filo dorado que baja con el cambio, como el telón
	draw_rect(Rect2(0.0, size.y * _t - 2.0, size.x, 4.0), filo)
