class_name GaleriaFinales
extends Control
## Galería «Finales y logros» del menú (mejora 3 del estudio de mercado): los finales con nombre de data/leyes.json › finales
## y los logros de › logros, con los ya alcanzados en alguna partida (Coleccion) a la vista y los demás ocultos.

var leyes: Dictionary = {}


static func crear(p_leyes: Dictionary) -> GaleriaFinales:
	var g := GaleriaFinales.new()
	g.name = "GaleriaFinales"
	g.leyes = p_leyes
	g.set_meta("atras", g.queue_free)  # botón Atrás de Android
	return g


static func filas(p_leyes: Dictionary, col: Dictionary) -> Dictionary:
	## {finales: [{id, titulo, texto, logrado}], logros: [...], n_finales, n_logros}: lo que aún no se alcanza va como «???».
	var res := {"finales": [], "logros": [], "n_finales": 0, "n_logros": 0}
	var vistos: Dictionary = {}
	for f in p_leyes.get("finales", {}).get("lista", []):
		if vistos.has(f["id"]):
			continue
		vistos[f["id"]] = true
		var ok: bool = (col["finales"] as Dictionary).has(String(f["id"]))
		res["n_finales"] += 1 if ok else 0
		res["finales"].append({"id": f["id"], "titulo": f["titulo"] if ok else "???", "texto": f["texto"] if ok else "Final por descubrir.", "logrado": ok})
	for l in p_leyes.get("logros", {}).get("catalogo", []):
		var ok: bool = (col["logros"] as Dictionary).has(String(l["id"]))
		res["n_logros"] += 1 if ok else 0
		res["logros"].append({"id": l["id"], "titulo": l["nombre"], "texto": l["texto"], "logrado": ok})
	for k in ["finales", "logros"]:  # lo alcanzado primero, en el orden del catálogo
		var a: Array = (res[k] as Array).filter(func(x: Dictionary) -> bool: return x["logrado"])
		res[k] = a + (res[k] as Array).filter(func(x: Dictionary) -> bool: return not x["logrado"])
	return res


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var velo := ColorRect.new()
	velo.color = Color(0.02, 0.07, 0.12, 0.86)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(velo)
	var d := filas(leyes, Coleccion.cargar())
	var col := FilasUI.col(8)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(Tema.etiqueta("TU COLECCIÓN", 10, Tema.ORO, true))
	col.add_child(Tema.etiqueta("Finales y logros", 20, Tema.TEXTO, true))
	col.add_child(Tema.etiqueta("Se guardan entre partidas. Las partidas con trucos no suman.", 11, Tema.TEXTO_SUAVE))
	col.add_child(FilasUI.titulo("Finales: %d de %d" % [d["n_finales"], d["finales"].size()]))
	for f in d["finales"]:
		col.add_child(_ficha(f))
	col.add_child(FilasUI.titulo("Logros: %d de %d" % [d["n_logros"], d["logros"].size()]))
	for l in d["logros"]:
		col.add_child(_ficha(l))
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.add_child(col)
	var v := FilasUI.col(8)
	v.add_child(sc)
	var cerrar := Tema.boton("Cerrar", Tema.ROJO, Tema.TEXTO, 14, 48)
	cerrar.name = "Cerrar"
	cerrar.pressed.connect(queue_free)
	v.add_child(cerrar)
	var tarjeta := FilasUI.tarjeta(v)
	tarjeta.set_anchors_preset(Control.PRESET_FULL_RECT)
	tarjeta.offset_left = Disposicion.lado(12.0, 900.0)
	tarjeta.offset_right = -Disposicion.lado(12.0, 900.0)
	tarjeta.offset_top = Tema.margen_superior(24.0)
	tarjeta.offset_bottom = -maxf(12.0, Tema.margen_inferior(12.0))
	add_child(tarjeta)


func _ficha(f: Dictionary) -> Control:
	var v := FilasUI.col(2)
	v.name = "Ficha_" + String(f["id"])
	var ok := bool(f["logrado"])
	v.add_child(Tema.etiqueta(String(f["titulo"]), 14, Tema.ORO if ok else Tema.TEXTO_SUAVE, true))
	var t := Tema.etiqueta(String(f["texto"]), 11, Tema.TEXTO if ok else Tema.TEXTO_SUAVE)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	return FilasUI.tarjeta(v, Color("#0F3150") if ok else Tema.OCEANO, Tema.ORO if ok else Color(0, 0, 0, 0))
