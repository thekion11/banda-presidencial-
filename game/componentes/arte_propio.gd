class_name ArtePropio
extends RefCounted
## Ilustraciones propias del dueño (dueño, 8-dic-2026, docs/DECISIONES.md §DX: «2 si»). Si hay una imagen con el nombre
## acordado en res://game/arte/<carpeta>/, se muestra; si no, queda el diseño actual (arte por categoría o dibujo por código).
## Carpetas y nombres: docs/GUIA_ARTE_GEMINI.md § «Dónde dejar las imágenes». Carga perezosa: solo se mira si el archivo
## existe (resultado en caché) y la textura se carga la primera vez que se dibuja (Tema.textura_arte). Solo presentación.

const EXTENSIONES := ["png", "jpg", "webp"]
static var base := "res://game/arte/"  # las pruebas la apuntan a una carpeta con imágenes de muestra
const VARIANTES := {"social": ["social", "social_familia", "social_pensiones"]}  # eventos/<familia> alterna con cartas/<n>
static var _rutas := {}  # "carpeta/nombre" -> ruta encontrada o "" (no existe)


static func ruta(carpeta: String, nombre: String) -> String:
	## Primera imagen que exista como <base><carpeta>/<nombre>.png|jpg|webp, o "" si no hay ninguna.
	if nombre == "":
		return ""
	var clave := "%s%s/%s" % [base, carpeta, nombre]
	if not _rutas.has(clave):
		_rutas[clave] = ""
		for ext in EXTENSIONES:
			var r := "%s.%s" % [clave, ext]
			if ResourceLoader.exists(r):
				_rutas[clave] = r
				break
	return String(_rutas[clave])


static func olvidar() -> void:
	## Vacía la caché de rutas (pruebas, o tras cambiar `base`).
	_rutas.clear()


static func carta(c: Dictionary) -> String:
	## Ilustración propia de una carta: cartas_id/<id de la carta>.
	return ruta("cartas_id", String(c.get("id", "")))


static func evento(ev: Dictionary) -> String:
	## Fondo de un evento: eventos/<id del evento> y, si no hay, eventos/<familia> (data/eventos.json › familia).
	var r := ruta("eventos", String(ev.get("id", "")))
	if r != "":
		return r
	var fam := String(ev.get("familia", ""))
	r = ruta("eventos", fam)
	if r == "" or not VARIANTES.has(fam):
		return r
	# §EQ (dueño, 8-dic-2026): la ilustración de la familia rota con las de siempre de su categoría; elección fija por id
	# (hash del texto: sin RNG de la simulación, sin costo por semana).
	var opciones: Array[String] = [r]
	for n in VARIANTES[fam]:
		var v := ruta("cartas", String(n))
		if v != "":
			opciones.append(v)
	return opciones[posmod(String(ev.get("id", "")).hash(), opciones.size())]


static func retrato(id: String) -> String:
	## Retrato de un ministro o candidato: retratos/<id de data/ministros.json>.
	return ruta("retratos", id)


static func pantalla(nombre: String, defecto: String = "") -> String:
	## Fondo de una pantalla: pantallas/<nombre> (menu, fin_mandato, derrota, cambio_mando); si falta, `defecto`.
	var r := ruta("pantallas", nombre)
	return r if r != "" else defecto


static func textura(r: String) -> Texture2D:
	return Tema.textura_arte(r) if r != "" else null
