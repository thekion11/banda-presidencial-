class_name SiluetaMoneda
extends Control
## Silueta del Palacio de La Moneda (ítem 56 de MEJORAS_PRUEBA_03DIC, arte nuevo autorizado por el dueño el 9-dic-2026):
## fachada neoclásica dibujada por código (cuerpo largo, avance central más alto con pilastras, ático con balaustrada y
## asta con bandera), en crema translúcido sobre el telón semanal. Es arte propio, sin imágenes de terceros. Con la
## paleta congelada. Es estática: no se anima, así que no depende de «Reducir movimiento».

const ALTO := 150.0
const AVANCE := 0.55  # alto del avance central, en fracción de la franja
const ASTA := 44.0
var tono: Color = Color(Tema.CREMA, 0.09)


static func crear(p_tono: Color = Color(Tema.CREMA, 0.09)) -> SiluetaMoneda:
	var s := SiluetaMoneda.new()
	s.tono = p_tono
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	s.offset_top = -ALTO - 4.0  # sobre el filo dorado del telón
	s.offset_bottom = -4.0
	return s


static func piezas(w: float, h: float) -> Array[Rect2]:
	## Rectángulos macizos de la silueta (cuerpo, avance central, cornisa, ático, asta), de izquierda a derecha y de abajo arriba.
	var x0 := w * 0.06
	var x1 := w * 0.94
	var c := w * 0.5
	var cuerpo := h * 0.46
	var avance := h * AVANCE
	var res: Array[Rect2] = []
	res.append(Rect2(x0, h - cuerpo, x1 - x0, cuerpo))  # cuerpo largo
	res.append(Rect2(x0 - 3.0, h - cuerpo - 4.0, x1 - x0 + 6.0, 4.0))  # cornisa
	res.append(Rect2(c - w * 0.16, h - avance, w * 0.32, avance))  # avance central
	res.append(Rect2(c - w * 0.17, h - avance - 4.0, w * 0.34, 4.0))  # cornisa del avance
	res.append(Rect2(c - w * 0.1, h - avance - 16.0, w * 0.2, 12.0))  # ático
	res.append(Rect2(c - 1.0, h - avance - 16.0 - ASTA, 2.0, ASTA))  # asta
	return res


func _draw() -> void:
	var w := size.x
	var h := size.y
	for r in piezas(w, h):
		draw_rect(r, tono)
	var c := w * 0.5
	var y_atico := h - h * AVANCE - 16.0
	var bandera := Rect2(c + 1.0, y_atico - ASTA, 22.0, 14.0)  # bandera en el asta, un poco más visible que el edificio
	draw_rect(bandera, Color(tono, minf(1.0, tono.a * 1.8)))
	var hueco := Color(Tema.OCEANO, 0.55)  # ventanas y entrecolumnios, del color del fondo
	var cuerpo := h * 0.46
	var n := 14
	for i in range(n):  # ventanas de los dos pisos del cuerpo, salvo donde está el avance
		var x := w * 0.06 + (w * 0.88) * (float(i) + 0.5) / float(n)
		if absf(x - c) < w * 0.17:
			continue
		for piso in range(2):
			draw_rect(Rect2(x - 3.0, h - cuerpo + 10.0 + float(piso) * cuerpo * 0.45, 6.0, cuerpo * 0.28), hueco)
	for k in range(6):  # pilastras del avance central: los huecos entre ellas
		var x := c - w * 0.13 + w * 0.26 * float(k) / 5.0
		draw_rect(Rect2(x - 3.5, h - h * AVANCE + 12.0, 7.0, h * AVANCE - 30.0), hueco)
	draw_rect(Rect2(c - 9.0, h - 26.0, 18.0, 26.0), hueco)  # portón
	for k in range(9):  # balaustrada del ático
		draw_rect(Rect2(c - w * 0.09 + w * 0.18 * float(k) / 8.0 - 1.0, y_atico + 3.0, 2.0, 7.0), hueco)
