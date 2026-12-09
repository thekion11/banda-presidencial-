class_name CajasCompartidas
extends RefCounted
## Estilos de caja compartidos por todo el juego (auditoría 08-dic §4, docs/DECISIONES.md §ET).

static var _cajas: Dictionary = {}


static func caja(color: Color, radio: int = 14, borde: Color = Color(0, 0, 0, 0), grosor: int = 0) -> StyleBoxFlat:
	## Igual que `Tema.caja`, pero un solo objeto por combinación para todo el juego (auditoría 08-dic §4): las cartas lo
	## dibujan en cada `_draw` y antes creaban uno nuevo por carta y por cuadro. NO se modifica el resultado: es de todos.
	var clave := "%s|%d|%s|%d" % [color.to_html(), radio, borde.to_html(), grosor]
	if not _cajas.has(clave):
		_cajas[clave] = Tema.caja(color, radio, borde, grosor)
	return _cajas[clave]


static var _cajas_grad: Dictionary = {}


static func degradada(arriba: Color, abajo: Color, radio: int = 27) -> StyleBoxTexture:
	## Como `Tema.caja_degradada`, con un solo StyleBoxTexture por combinación. NO se modifica el resultado: es de todos.
	var clave := "%s|%s|%d" % [arriba.to_html(), abajo.to_html(), radio]
	if not _cajas_grad.has(clave):
		_cajas_grad[clave] = Tema.caja_degradada(arriba, abajo, radio)
	return _cajas_grad[clave]
