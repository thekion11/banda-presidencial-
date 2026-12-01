class_name InformeEconomico
extends RefCounted
## Informe trimestral de la economía (docs/DECISIONES.md §CL): tabla con el valor de cada indicador, su cambio desde el informe anterior y la
## proyección a un año; la inflación frente a su meta y su rango de tolerancia, con la serie de los últimos informes. Cifras ilustrativas.
## No vive en ninguna pantalla fija: aparece con el aviso trimestral (MotorEconomia.evento_informe).


static func _num(x: float, decimales: int) -> String:
	return Tema.dec(x, decimales) if decimales > 0 else Tema.miles(roundi(x))


static func texto_valor(f: Dictionary, clave: String = "valor") -> String:
	## Solo la cifra, con coma decimal: «3,8», «950», «4,30» (la unidad va bajo el nombre del indicador).
	return _num(float(f[clave]), int(f["decimales"]))


static func texto_cambio(f: Dictionary) -> String:
	## «+0,3», «−12», «=» (sin cambio visible con sus decimales).
	var d := float(f["cambio"])
	var paso := pow(10.0, -float(int(f["decimales"])))
	if absf(d) < paso / 2.0:
		return "="
	return ("+" if d > 0.0 else "−") + _num(absf(d), int(f["decimales"]))


static func texto_proyeccion(f: Dictionary) -> String:
	## «2,1 a 3,1»: el rango proyectado a un año.
	return "%s a %s" % [_num(float(f["proy_min"]), int(f["decimales"])), _num(float(f["proy_max"]), int(f["decimales"]))]


static func color_cambio(f: Dictionary) -> Color:
	var bueno: Variant = f.get("bueno_si_sube", null)
	if bueno == null or texto_cambio(f) == "=":
		return Tema.TEXTO_SUAVE
	return Tema.bien() if (float(f["cambio"]) > 0.0) == bool(bueno) else Tema.mal()


static func crear(informe: Dictionary) -> Control:
	var caja := PanelContainer.new()
	caja.name = "InformeEconomico"
	caja.add_theme_stylebox_override("panel", Tema.caja(Color("#14405F"), 12))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	caja.add_child(col)
	var filas: Array = informe["filas"]
	for f in filas:
		if f.get("meta", null) != null:
			col.add_child(_grafico(informe["serie"], f))
			var m: Dictionary = f["meta"]
			var dc := int(f["decimales"])
			var nota := Tema.etiqueta("%s: %s %s · meta %s (tolerancia %s a %s)" % [String(f["nombre"]), texto_valor(f), String(f["unidad"]), Tema.dec(float(m["centro"]), dc), Tema.dec(float(m["min"]), dc), Tema.dec(float(m["max"]), dc)], 11, Tema.TEXTO_SUAVE)
			nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			col.add_child(nota)
	var tabla := GridContainer.new()
	tabla.columns = 4
	tabla.add_theme_constant_override("h_separation", 8)
	tabla.add_theme_constant_override("v_separation", 4)
	for t in ["Indicador", "Hoy", "Cambio", "A un año"]:
		var c := Tema.etiqueta_corta(t, 10, Tema.ORO, false, 600)
		if t == "Indicador":
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		tabla.add_child(c)
	for f in filas:
		var nom := VBoxContainer.new()
		nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nom.add_theme_constant_override("separation", 0)
		nom.add_child(Tema.etiqueta(String(f["nombre"]), 11, Tema.TEXTO))
		nom.add_child(Tema.etiqueta(String(f["unidad"]), 10, Tema.TEXTO_SUAVE))
		tabla.add_child(nom)
		for par in [[texto_valor(f), Tema.TEXTO], [texto_cambio(f), color_cambio(f)], [texto_proyeccion(f), Tema.TEXTO_SUAVE]]:
			var c := Tema.etiqueta_corta(String(par[0]), 12, par[1], false, 600)
			c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			tabla.add_child(c)
	col.add_child(tabla)
	var pie := Tema.etiqueta("Cifras ilustrativas del juego. No es un informe oficial ni un pronóstico.", 10, Tema.TEXTO_SUAVE)
	pie.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(pie)
	return caja


static func _grafico(serie: Array, f: Dictionary) -> Control:
	## Serie de la inflación en los últimos informes, sobre la banda de tolerancia y la línea de la meta.
	var g := Control.new()
	g.name = "GraficoInflacion"
	g.custom_minimum_size = Vector2(0, 72)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var id := String(f["id"])
	var meta: Dictionary = f["meta"]
	var pts: Array[float] = []
	for p in serie:
		pts.append(float(p["valores"][id]))
	pts.append(float(f["valor"]))
	var lo := float(meta["min"]) - 1.0
	var hi := float(meta["max"]) + 1.0
	for x in pts:
		lo = minf(lo, x - 0.5)
		hi = maxf(hi, x + 0.5)
	g.draw.connect(func() -> void:
		var w := g.size.x
		var h := g.size.y
		var y := func(x: float) -> float: return h - (x - lo) / (hi - lo) * h
		g.draw_rect(Rect2(0, y.call(float(meta["max"])), w, y.call(float(meta["min"])) - y.call(float(meta["max"]))), Color(Tema.bien(), 0.16))
		g.draw_dashed_line(Vector2(0, y.call(float(meta["centro"]))), Vector2(w, y.call(float(meta["centro"]))), Color(Tema.bien(), 0.7), 1.0, 4.0)
		var n := pts.size()
		var linea := PackedVector2Array()
		for i in range(n):
			linea.append(Vector2(6.0 + (w - 12.0) * (float(i) / float(maxi(1, n - 1))), y.call(pts[i])))
		if n > 1:
			g.draw_polyline(linea, Tema.ORO, 2.0, true)
		g.draw_circle(linea[n - 1], 4.0, Tema.ORO))
	return g
