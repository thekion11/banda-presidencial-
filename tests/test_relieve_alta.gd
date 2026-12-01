extends SceneTree
## Relieve del mapa en alta resolución (E1): en Windows el mapa usa game/arte/relieve_2x.png (1120×2400, con mipmaps); en Android sigue la imagen de
## siempre (data/geo/relieve.png, 560×1200). El 2× tiene las mismas proporciones, así que las UV normalizadas de las mallas no cambian.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		print("FALLO: ", msg)
		_fallos += 1


func _init() -> void:
	var geo: Dictionary = Datos.leer_json("res://data/geo/regiones_mapa.json")
	var normal := load("res://data/geo/relieve.png") as Texture2D
	var alto := load(MapaChile.RELIEVE_ALTA) as Texture2D
	_check(normal != null and alto != null, "existen las dos imágenes de relieve")
	if normal != null and alto != null:
		_check(alto.get_width() == normal.get_width() * 2 and alto.get_height() == normal.get_height() * 2, "el relieve 2× mide el doble que el normal (%s y %s)" % [alto.get_size(), normal.get_size()])
		_check(is_equal_approx(float(alto.get_width()) / float(alto.get_height()), float(normal.get_width()) / float(normal.get_height())), "las dos imágenes tienen la misma proporción (las UV no cambian)")
	Disposicion.escritorio = false
	var m1 := MapaChile.new()
	m1.cargar_geo(geo)
	_check(m1._relieve != null and m1._relieve.get_width() == 560, "en Android el mapa usa el relieve de siempre (560 px)")
	_check(m1.texture_filter == CanvasItem.TEXTURE_FILTER_PARENT_NODE, "en Android no cambia el filtro de texturas")
	m1.free()
	Disposicion.escritorio = true
	var m2 := MapaChile.new()
	m2.cargar_geo(geo)
	_check(m2._relieve != null and m2._relieve.get_width() == 1120, "en Windows el mapa usa el relieve al doble (1120 px)")
	_check(m2.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "en Windows el relieve se dibuja con mipmaps")
	m2.free()
	Disposicion.escritorio = false
	if _fallos == 0:
		print("RELIEVE ALTA OK")
	quit(1 if _fallos > 0 else 0)
