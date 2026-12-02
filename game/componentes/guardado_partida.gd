class_name GuardadoPartida
extends RefCounted
## Escritura segura del guardado: se escribe aparte (.tmp), se comprueba que quedó completo, el guardado bueno anterior pasa a respaldo y recién entonces
## se reemplaza. Con el disco lleno o sin permiso, el guardado anterior queda intacto y se devuelve false (revisión de robustez del 1-dic-2026:
## antes un .tmp truncado podía reemplazar al guardado y perderse las dos copias).


## Escribe `texto` en `ruta` de forma segura. `respaldo` recibe una copia del guardado anterior. Devuelve true si el guardado quedó completo.
static func escribir(texto: String, ruta: String, respaldo: String) -> bool:
	var tmp := ruta + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(texto)
	var error := f.get_error()
	f.close()
	if error != OK or not completo(tmp, texto.to_utf8_buffer().size()):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))  # un .tmp a medias nunca reemplaza al guardado bueno
		return false
	if FileAccess.file_exists(ruta):  # el guardado anterior (bueno) queda como respaldo antes de reemplazarlo
		DirAccess.copy_absolute(ProjectSettings.globalize_path(ruta), ProjectSettings.globalize_path(respaldo))
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(ruta)) == OK


## ¿El archivo existe y mide exactamente `bytes`? (Un disco lleno deja archivos más cortos sin avisar siempre.)
static func completo(ruta: String, bytes: int) -> bool:
	var f := FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		return false
	var largo := f.get_length()
	f.close()
	return largo == bytes
