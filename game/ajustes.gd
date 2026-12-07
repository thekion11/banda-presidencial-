class_name Ajustes
extends RefCounted
## Preferencias del jugador (sonido, vibración, animaciones). Se guardan en user://ajustes.json; todo es opcional y el juego funciona igual sin el archivo.

const RUTA := "user://ajustes.json"
static var sonido: bool = true
static var vibracion: bool = true
static var animaciones: bool = true
static var texto_grande: bool = false  # letra un 15 % mayor en las etiquetas con ajuste de línea
static var daltonico: bool = false  # escala de aprobación azul-naranja (Okabe-Ito) en lugar de verde-rojo
static var musica: bool = musica_por_defecto(OS.get_name())  # música ambiente por etapa (Musica); en Android parte apagada
static var avisos_largos: bool = false  # los avisos breves (Toast) duran el doble (#219)
static var reducir: bool = false  # reducir movimiento: sin temblores, golpes de cámara, destellos ni partículas
static var escala_prueba: float = 0.0  # solo pruebas: fuerza la escala de la letra (1,3 o 1,5, como la letra grande de Android)


static func escala_texto() -> float:
	## Factor de la letra en las etiquetas con ajuste de línea: «Texto grande» la sube un 15 %.
	if escala_prueba > 0.0:
		return escala_prueba
	return 1.15 if texto_grande else 1.0


static func musica_por_defecto(so: String) -> bool:
	## Dueño, 7-dic-2026 (#211, «2 si»): en Android la música parte apagada en el primer arranque (respeta el modo silencio
	## del teléfono); el jugador la enciende en Ajustes. En Windows sigue encendida.
	return so != "Android"


static func cargar() -> void:
	if not FileAccess.file_exists(RUTA):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(RUTA))
	if d is Dictionary:
		sonido = bool(d.get("sonido", true))
		vibracion = bool(d.get("vibracion", true))
		animaciones = bool(d.get("animaciones", true))
		texto_grande = bool(d.get("texto_grande", false))
		daltonico = bool(d.get("daltonico", false))
		musica = bool(d.get("musica", musica_por_defecto(OS.get_name())))
		reducir = bool(d.get("reducir", false))
		avisos_largos = bool(d.get("avisos_largos", false))


static func guardar() -> void:
	var f := FileAccess.open(RUTA, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"sonido": sonido, "vibracion": vibracion, "animaciones": animaciones, "texto_grande": texto_grande, "daltonico": daltonico, "musica": musica, "reducir": reducir, "avisos_largos": avisos_largos}))


static func leer(clave: String) -> bool:
	match clave:
		"sonido": return sonido
		"vibracion": return vibracion
		"texto_grande": return texto_grande
		"daltonico": return daltonico
		"musica": return musica
		"reducir": return reducir
		"avisos_largos": return avisos_largos
		_: return animaciones


static func poner(clave: String, valor: bool) -> void:
	match clave:
		"sonido": sonido = valor
		"vibracion": vibracion = valor
		"texto_grande": texto_grande = valor
		"daltonico": daltonico = valor
		"musica":
			musica = valor
			Musica.al_cambiar_ajuste()
		"reducir": reducir = valor
		"avisos_largos": avisos_largos = valor
		_: animaciones = valor
