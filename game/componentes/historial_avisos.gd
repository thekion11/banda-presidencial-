class_name HistorialAvisos
extends RefCounted
## Mejora #35 (dueño, 9-dic-2026): los últimos 10 avisos (toasts) de la semana, para releerlos desde la pausa.
## Solo presentación: vive en memoria, no entra al guardado ni a la huella. Toast anota cada aviso; la cabecera del día
## avisa el cambio de semana (`poner_semana`) y la lista se vacía.

const MAXIMO := 10

static var _avisos: Array[String] = []
static var _semana := ""


static func anotar(txt: String) -> void:
	var t := txt.strip_edges()
	if t == "":
		return
	_avisos.append(t)
	while _avisos.size() > MAXIMO:
		_avisos.pop_front()


## Clave de la semana a la vista (ciclo y turno): si cambió, la lista empieza de nuevo.
static func poner_semana(clave: String) -> void:
	if clave != _semana:
		_semana = clave
		_avisos.clear()


## Los avisos de la semana, del más reciente al más antiguo.
static func lista() -> Array[String]:
	var r := _avisos.duplicate()
	r.reverse()
	return r


static func limpiar() -> void:
	_avisos.clear()
	_semana = ""
