class_name MapaContinente
extends Control
## Sudamérica en 2D (Natural Earth, mapa ilustrativo): cada país coloreado por su relación con Chile; las potencias van como íconos fuera del mapa.

signal pais_tocado(iso: String)
signal carta_soltada(idx: int, iso: String)  # §EE: carta de relaciones exteriores soltada sobre un país

var _geo: Dictionary = {}
var _vec: Dictionary = {}
var seleccion: String = ""
var relaciones: Dictionary = {}  # iso -> relación actual (base + eventos de la partida)
var pines: Dictionary = {}  # iso -> texto de la gestión exterior (PR-06: cartas de política exterior jugadas)
var _tri: Dictionary = {}  # iso -> Array[PackedVector2Array] ya limpios
var margen_sup: float = 0.0  # alto de la franja de fichas exteriores (§EE), si hay
var acepta_cartas: bool = false  # §EE: el panel escucha carta_soltada


func cargar(geo: Dictionary, vecinos: Dictionary) -> void:
	_geo = geo
	_vec = vecinos
	for iso in geo["paises"].keys():
		var lista: Array[PackedVector2Array] = []
		for c in geo["paises"][iso]["contornos"]:
			var pv := PackedVector2Array()
			for p in c:
				pv.append(Vector2(float(p[0]), float(p[1])))
			for limpio in Geometry2D.offset_polygon(pv, 0.0):
				lista.append(limpio)
		_tri[iso] = lista
	queue_redraw()


func _area() -> Rect2:
	## Mapa a la izquierda y columna de potencias a la derecha; conserva la proporción.
	var ancho := size.x * 0.72
	var alto := minf(size.y - 12.0 - margen_sup, ancho / float(_geo["ancho_rel"]))
	var ancho_real := alto * float(_geo["ancho_rel"])
	return Rect2(Vector2(6.0, margen_sup + (size.y - margen_sup - alto) * 0.5), Vector2(ancho_real, alto))


func poner_fichas(f: Control) -> void:
	## Franja de cartas exteriores arriba del mapa (§EE «3 a»); el mapa se corre hacia abajo para no quedar tapado.
	add_child(f)
	f.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	f.offset_left = 6.0
	f.offset_right = -6.0
	margen_sup = 50.0 if f.visible else 0.0
	queue_redraw()


func _a_pantalla(p: Vector2, r: Rect2) -> Vector2:
	return r.position + Vector2(p.x / float(_geo["ancho_rel"]) * r.size.x, p.y * r.size.y)


func _draw() -> void:
	if _geo.is_empty():
		return
	var r := _area()
	var rel: Dictionary = _vec["paises"]
	for iso in _tri.keys():
		var col := Tema.color_aprobacion(float(relaciones.get(iso, rel.get(iso, {}).get("relacion", 50.0))))
		if iso == "CHL":
			col = Tema.ORO
		for pieza in _tri[iso]:
			var pts := PackedVector2Array()
			for p in pieza:
				pts.append(_a_pantalla(p, r))
			draw_colored_polygon(pts, col.darkened(0.15 if iso != seleccion else 0.0))
			pts.append(pts[0])
			draw_polyline(pts, Color(0.04, 0.13, 0.21) if iso != seleccion else Tema.CREMA, 1.2 if iso != seleccion else 2.2, true)
	for iso in pines.keys():  # pines internacionales: un alfiler oro sobre cada país con una gestión tuya
		if _tri.has(iso):
			_pin(_centro(String(iso), r))
	var f := Tema.fuente_texto(600)
	var x := r.end.x + 14.0
	var y := 40.0
	draw_string(f, Vector2(x, y - 14.0), "Potencias", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Tema.TEXTO_SUAVE)
	for pt in _vec["potencias"]:
		draw_circle(Vector2(x + 14.0, y + 12.0), 14.0, Tema.color_aprobacion(float(pt["relacion"])).darkened(0.1))
		draw_string(f, Vector2(x + 34.0, y + 17.0), String(pt["nombre"]), HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 36.0, 11, Tema.TEXTO)
		y += 56.0


func iso_en(pos: Vector2) -> String:
	## País bajo ese punto (coordenadas locales) o "".
	if _geo.is_empty():
		return ""
	var r := _area()
	for iso in _tri.keys():
		for pieza in _tri[iso]:
			var pts := PackedVector2Array()
			for p in pieza:
				pts.append(_a_pantalla(p, r))
			if Geometry2D.is_point_in_polygon(pos, pts):
				return String(iso)
	return ""


func _gui_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	var iso := iso_en(ev.position)
	if iso != "":
		seleccion = iso
		pais_tocado.emit(seleccion)
		queue_redraw()


func _can_drop_data(pos: Vector2, data: Variant) -> bool:
	## Solo cartas de relaciones exteriores (FichasExteriores) y sobre un país que no sea Chile; resalta el país bajo el dedo.
	if not (data is Dictionary and bool(data.get("carta_exterior", false)) and acepta_cartas):
		return false
	var iso := iso_en(pos)
	if iso != seleccion and iso != "":
		seleccion = iso
		queue_redraw()
	return iso != "" and iso != "CHL"


func _drop_data(pos: Vector2, data: Variant) -> void:
	carta_soltada.emit(int(data["idx"]), iso_en(pos))


func _centro(iso: String, r: Rect2) -> Vector2:
	## Centro (promedio de vértices) de la pieza más grande del país, en pantalla.
	var mayor := PackedVector2Array()
	for pieza in _tri[iso]:
		if pieza.size() > mayor.size():
			mayor = pieza
	var suma := Vector2.ZERO
	for p in mayor:
		suma += p
	return _a_pantalla(suma / float(maxi(mayor.size(), 1)), r)


func _pin(c: Vector2) -> void:
	## Alfiler: palo corto y cabeza oro con borde océano.
	draw_line(c, c - Vector2(0.0, 12.0), Tema.OCEANO, 2.0, true)
	draw_circle(c - Vector2(0.0, 15.0), 6.5, Tema.OCEANO)
	draw_circle(c - Vector2(0.0, 15.0), 5.0, Tema.ORO)
