class_name AtajosEscritorio
extends RefCounted
## Atajos de teclado de la versión de escritorio (Windows): Esc hace lo mismo que el botón Atrás de Android; F11 o Alt+Enter
## alternan la pantalla completa. La decisión de qué atajo es una función pura (se prueba sin ventana); Main la ejecuta.

const ATRAS := "atras"
const PANTALLA_COMPLETA := "pantalla_completa"


## Devuelve la acción de un evento de teclado (ATRAS, PANTALLA_COMPLETA) o "" si no es un atajo. Ignora soltar tecla y repetición.
static func accion(ev: InputEvent) -> String:
	var k := ev as InputEventKey
	if k == null or not k.pressed or k.echo:
		return ""
	if k.keycode == KEY_ESCAPE:
		return ATRAS
	if k.keycode == KEY_F11 or (k.keycode == KEY_ENTER and k.alt_pressed):
		return PANTALLA_COMPLETA
	return ""


static func alternar_pantalla_completa() -> void:
	var completa := AjustesEscritorio.modo_actual() == AjustesEscritorio.MODO_COMPLETA  # también la pantalla completa exclusiva
	AjustesEscritorio.poner_modo(AjustesEscritorio.MODO_VENTANA if completa else AjustesEscritorio.MODO_COMPLETA)
	AjustesEscritorio.guardar()  # la próxima vez el juego abre como se quedó
