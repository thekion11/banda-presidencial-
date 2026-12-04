extends SceneTree
## Pendiente rápida #27: el panel Nación lee y parsea vecinos.json y sudamerica.json una sola vez; al reabrirlo reutiliza los mismos datos y se construye igual.

const RUTA_VEC := "res://data/vecinos.json"
const RUTA_GEO := "res://data/geo/sudamerica.json"

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO CACHE NACION: ", msg)


func _cuadros(n: int) -> void:
	for i in range(n):
		await process_frame


func _init() -> void:
	_correr.call_deferred()


func _disco(ruta: String) -> Dictionary:
	## Lectura independiente del caché: el contenido del archivo tal como está en disco.
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	if v is Dictionary:
		return v
	return {}


func _mapa(n: Node) -> MapaContinente:
	for c in n.find_children("*", "Control", true, false):
		if c is MapaContinente:
			return c
	return null


func _correr() -> void:
	Tutorial.ruta = "user://preferencias_cache_nacion.json"
	Tutorial.marcar_visto()
	var disco_vec := _disco(RUTA_VEC)
	var disco_geo := _disco(RUTA_GEO)
	_check(not disco_vec.is_empty() and disco_vec.has("paises"), "vecinos.json se lee del disco y trae países")
	_check(not disco_geo.is_empty() and disco_geo.has("paises"), "sudamerica.json se lee del disco y trae países")
	var main: Node = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _cuadros(2)
	var d: Dictionary = main.datos
	var resp: Array[Dictionary] = []
	for p in d["ideologia"]["preguntas"]:
		resp.append(p["opciones"][1])
	var partido := GeneradorPartido.construir_partido("Movimiento Cívico Austral", "MCA", "metropolitana", resp, d["ideologia"])
	var m := Partida.crear(d, 20260415, partido)
	m.estado.etapa = "gobierno"
	m.estado.turno_actual = 6
	m.estado.dia_actual = 36
	main.motor = m
	var refs_geo: Array = []
	var refs_vec: Array = []
	var firmas: Array[String] = []
	for vuelta in range(2):
		main.mostrar_dia()
		await _cuadros(4)
		var dia: PantallaDia = main._pantalla
		for h in dia._capa.get_children():
			if h != dia._toast:
				h.queue_free()
		await _cuadros(2)
		dia._abrir_panel("nacion")
		await _cuadros(4)
		var cont := _mapa(dia)
		_check(cont != null, "el panel Nación trae el mapa del continente (apertura %d)" % (vuelta + 1))
		if cont == null:
			continue
		var geo: Dictionary = PanelNacionCompleto.datos_sudamerica()
		var vec: Dictionary = PanelNacionCompleto.datos_vecinos()
		_check(not geo.is_empty() and not vec.is_empty(), "los datos cacheados no están vacíos (apertura %d)" % (vuelta + 1))
		_check(is_same(cont._geo, geo), "el mapa usa la geometría cacheada, la misma referencia (apertura %d)" % (vuelta + 1))
		_check(is_same(cont._vec, vec), "el mapa usa los vecinos cacheados, la misma referencia (apertura %d)" % (vuelta + 1))
		_check(PanelNacionCompleto.lecturas_disco() == 2, "cada JSON se lee del disco una sola vez (lecturas=%d, apertura %d)" % [PanelNacionCompleto.lecturas_disco(), vuelta + 1])
		refs_geo.append(cont._geo)
		refs_vec.append(cont._vec)
		# el panel se construye igual: fila de botones, mapa de Chile, continente, línea de información, redes, campaña y mundo
		var caja: Node = cont.get_parent()
		var textos := PackedStringArray()
		for b in caja.get_child(0).get_children():
			if b is Button:
				textos.append("%s:%s" % [(b as Button).text, (b as Button).visible])
		_check(caja.get_child_count() == 7, "el selector conserva sus 7 hijos (%d)" % caja.get_child_count())
		_check(textos.size() == 5 and textos[0].begins_with("Chile") and textos[1].begins_with("Continente"), "la fila conserva sus 5 botones (%s)" % ",".join(textos))
		_check(cont._tri.size() == geo["paises"].size(), "el mapa prepara todos los países del continente")
		firmas.append("%d|%s|%d" % [caja.get_child_count(), ",".join(textos), cont._tri.size()])
		# tocar un país sigue informando su relación con los datos cacheados
		var iso := ""
		for k in vec["paises"].keys():
			if geo["paises"].has(k):
				iso = String(k)
				break
		_check(iso != "", "hay al menos un país vecino con geometría")
		if iso != "":
			cont.pais_tocado.emit(iso)
			var info: Node = caja.get_child(3)
			var texto := str(info.get("text"))
			_check(texto.contains("relación") and texto.contains(String(geo["paises"][iso]["nombre"])), "tocar un país muestra su relación (%s)" % texto)
	_check(refs_geo.size() == 2 and is_same(refs_geo[0], refs_geo[1]), "las dos aperturas comparten la misma geometría")
	_check(refs_vec.size() == 2 and is_same(refs_vec[0], refs_vec[1]), "las dos aperturas comparten los mismos vecinos")
	_check(firmas.size() == 2 and firmas[0] == firmas[1], "el panel se construye igual las dos veces (%s)" % str(firmas))
	# los datos cacheados siguen siendo los del disco, sin modificaciones tras dos aperturas
	_check(PanelNacionCompleto.datos_vecinos() == disco_vec, "los vecinos cacheados son iguales al JSON en disco")
	_check(PanelNacionCompleto.datos_sudamerica() == disco_geo, "la geometría cacheada es igual al JSON en disco")
	_check(PanelNacionCompleto.lecturas_disco() == 2, "consultar el caché no vuelve a leer el disco (lecturas=%d)" % PanelNacionCompleto.lecturas_disco())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Tutorial.ruta))
	print("CACHE NACION: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
