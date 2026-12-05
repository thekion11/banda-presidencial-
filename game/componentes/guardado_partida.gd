class_name GuardadoPartida
extends RefCounted
## Escritura segura del guardado: se escribe aparte (.tmp), se comprueba que quedó completo, el guardado bueno anterior pasa a respaldo y recién entonces
## se reemplaza. Con el disco lleno o sin permiso, el guardado anterior queda intacto y se devuelve un error (revisión de robustez del 1-dic-2026:
## antes un .tmp truncado podía reemplazar al guardado y perderse las dos copias).
## Revisión del 4-dic-2026 (pendiente rápida 5, issue 109): ya no se descartan los códigos de copy_absolute y rename_absolute; cada fallo se registra
## con push_warning y el respaldo anterior solo se reemplaza si la copia nueva quedó completa.

## Código de la última copia de respaldo: OK si se hizo (o no había guardado anterior que respaldar); si no, el Error devuelto por DirAccess.
static var ultimo_error_respaldo: int = OK


## Escribe `texto` en `ruta` de forma segura. `respaldo` recibe una copia del guardado anterior. Devuelve true si el guardado quedó completo.
static func escribir(texto: String, ruta: String, respaldo: String) -> bool:
	return escribir_codigo(texto, ruta, respaldo) == OK


## Igual que escribir, pero devuelve el código Error: OK si el guardado quedó completo, o la causa del fallo. Un fallo del respaldo no impide guardar
## (se anota en ultimo_error_respaldo), porque perder el avance actual sería peor que quedarse sin copia.
static func escribir_codigo(texto: String, ruta: String, respaldo: String) -> int:
	ultimo_error_respaldo = OK
	var tmp := ruta + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		var abierto := FileAccess.get_open_error()
		push_warning("Guardado: no se pudo abrir %s para escribir (error %d)" % [tmp, abierto])
		return abierto if abierto != OK else ERR_CANT_OPEN
	f.store_string(texto)
	var error := f.get_error()
	f.close()
	if error != OK or not completo(tmp, texto.to_utf8_buffer().size()):
		push_warning("Guardado: escritura incompleta de %s (error %d)" % [tmp, error])
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))  # un .tmp a medias nunca reemplaza al guardado bueno
		return error if error != OK else ERR_FILE_CORRUPT
	if FileAccess.file_exists(ruta):  # el guardado anterior (bueno) queda como respaldo antes de reemplazarlo
		ultimo_error_respaldo = _respaldar(ruta, respaldo)
	var e := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(ruta))
	if e != OK:
		push_warning("Guardado: no se pudo renombrar %s a %s (error %d)" % [tmp, ruta, e])
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
	return e


## Issue #109 (Windows): DirAccess.rename_absolute de Godot en Windows borra el destino y luego mueve (no es atómico, ver
## drivers/windows/dir_access_windows.cpp). Si el juego se corta justo entre ambos pasos queda solo el .tmp, que ya se
## comprobó completo antes de renombrar. Al arrancar se recupera: si falta `ruta` y su .tmp es JSON válido, pasa a ser
## el guardado. Devuelve true si recuperó algo. En Android y Linux el rename reemplaza de forma atómica y nunca ocurre.
static func recuperar_tmp(ruta: String) -> bool:
	var tmp := ruta + ".tmp"
	if FileAccess.file_exists(ruta) or not FileAccess.file_exists(tmp):
		return false
	if not (JSON.parse_string(FileAccess.get_file_as_string(tmp)) is Dictionary):
		return false
	var e := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(ruta))
	if e != OK:
		push_warning("Guardado: no se pudo recuperar %s (error %d)" % [tmp, e])
	return e == OK


## Copia `ruta` a `respaldo` pasando por un .tmp: si la copia falla, el respaldo anterior queda como estaba. Devuelve el código Error.
static func _respaldar(ruta: String, respaldo: String) -> int:
	var rtmp := respaldo + ".tmp"
	var e := DirAccess.copy_absolute(ProjectSettings.globalize_path(ruta), ProjectSettings.globalize_path(rtmp))
	if e == OK:
		e = DirAccess.rename_absolute(ProjectSettings.globalize_path(rtmp), ProjectSettings.globalize_path(respaldo))
		if e != OK:
			push_warning("Guardado: no se pudo renombrar el respaldo %s (error %d)" % [rtmp, e])
	else:
		push_warning("Guardado: no se pudo copiar el respaldo a %s (error %d); se conserva el respaldo anterior" % [rtmp, e])
	if e != OK and FileAccess.file_exists(rtmp):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(rtmp))
	return e


## ¿El archivo existe y mide exactamente `bytes`? (Un disco lleno deja archivos más cortos sin avisar siempre.)
static func completo(ruta: String, bytes: int) -> bool:
	var f := FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		return false
	var largo := f.get_length()
	f.close()
	return largo == bytes
