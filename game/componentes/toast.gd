class_name Toast
extends Label
## Aviso breve sobre la pantalla (un mensaje a la vez; uno nuevo reemplaza al anterior).

var _tween: Tween


func _init() -> void:
	set_meta("sin_tapa", true)  # se muestra y oculta solo: Tapa no lo toca
	add_theme_font_override("font", Tema.fuente_titulo())
	add_theme_font_size_override("font_size", 12)
	add_theme_color_override("font_color", Tema.TINTA)
	add_theme_stylebox_override("normal", Tema.caja(Tema.ORO, 12))
	position = Vector2(20, 112)
	size = Vector2(350, 30)
	custom_minimum_size = Vector2(350, 0)
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # con consecuencias el aviso puede ocupar dos líneas
	visible = false


func mostrar(txt: String) -> void:
	text = txt
	var mal := txt.begins_with("Salió mal") or txt.begins_with("Falló") or txt.begins_with("Fracasó")  # malas noticias: rojo y crema (contraste 4,9:1), no oro
	add_theme_color_override("font_color", Tema.CREMA if mal else Tema.TINTA)
	add_theme_stylebox_override("normal", Tema.caja(Tema.ROJO if mal else Tema.ORO, 12))
	size = Vector2(350, 30)  # se reajusta al alto del texto
	visible = true
	if _tween != null and _tween.is_valid():
		_tween.kill()  # un aviso nuevo no debe ser ocultado por el temporizador del anterior
	_tween = create_tween()
	_tween.tween_interval(Toast.duracion())
	_tween.tween_callback(func() -> void: visible = false)


static func duracion() -> float:
	## Segundos que queda a la vista un aviso: 2,6 s, o el doble con «Avisos más largos» en Ajustes (#219).
	return 5.2 if Ajustes.avisos_largos else 2.6
