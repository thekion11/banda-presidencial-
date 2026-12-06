class_name Feriados
extends RefCounted
## Fiestas que se ven en el mapa vivo (issue #112; docs/MEJORAS_PRUEBA_03DIC.md ítems 12 y 131): Fiestas Patrias
## (18 y 19 de septiembre) se reconocen pero no dibujan banderas en el mapa (pedido del dueño, dic-2026); luces en Navidad (25 de diciembre) y
## fuegos de Año Nuevo en Valparaíso (31 de diciembre y 1 de enero). Son feriados de fecha fija (Código del Trabajo y
## leyes de feriados; calendario oficial en https://www.feriados.cl y BCN). Solo presentación: no cambia la simulación.
## Los feriados que se trasladan (San Pedro y San Pablo, Encuentro de Dos Mundos, Iglesias Evangélicas, Pueblos
## Indígenas según el solsticio) no se usan aquí.

const FIESTAS := [
	["patrias", ["09-18", "09-19"]],
	["anio_nuevo", ["12-31", "01-01"]],
	["navidad", ["12-24", "12-25"]],
]


static func fiesta_semana(iso_inicio: String, dias: int = 7) -> String:
	## «patrias», «navidad», «anio_nuevo» o «» según los días [iso_inicio, iso_inicio + dias) de la semana en juego.
	if iso_inicio.length() < 10:
		return ""
	var base := Time.get_unix_time_from_datetime_string(iso_inicio.substr(0, 10) + "T12:00:00")
	var mmdd: Array[String] = []
	for k in range(dias):
		mmdd.append(Time.get_datetime_string_from_unix_time(base + k * 86400).substr(5, 5))
	for f: Array in FIESTAS:
		for d: String in f[1]:
			if mmdd.has(d):
				return String(f[0])
	return ""
