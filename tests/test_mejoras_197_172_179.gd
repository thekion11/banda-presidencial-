extends SceneTree
## Ítems 197, 172 y 179 de docs/MEJORAS_PRUEBA_03DIC.md: ficha «¿Sabías que…?» al aprobar una ley,
## explicación de la credibilidad fiscal en el chip y formato chileno de números (miles con punto, coma decimal).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO MEJORAS 197/172/179: ", msg)


func _init() -> void:
	# 179: formato único
	_check(Tema.miles(1200) == "1.200", "miles 1200")
	_check(Tema.miles(1234567) == "1.234.567", "miles 1234567")
	_check(Tema.dec(3.5) == "3,5", "dec")
	_check(Tema.pct_frac(0.37) == "37 %", "pct_frac")
	_check(Tema.dec_signo(-1.5) == "−1,5", "dec_signo negativo: " + Tema.dec_signo(-1.5))
	_check(Tema.dec_signo(0.4) == "+0,4", "dec_signo positivo")
	_check(FichaAmpliada._cifra(8000.0) == "+8.000", "cifra de la ficha ampliada")
	# 179: auditoría, nadie arma porcentajes de fracciones a mano fuera de tema.gd
	for dir in ["res://game/pantallas", "res://game/componentes"]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".gd"):
				continue
			var txt := FileAccess.get_file_as_string(dir + "/" + f)
			_check(not txt.contains("%d %%\" % roundi("), "porcentaje armado a mano en " + f)
	# 197: ficha con el artículo constitucional
	var d := Datos.cargar_todo()
	var con_articulo := 0
	for t in d["leyes"]["tipos_ley"]:
		var art := String(t.get("articulo_constitucional", ""))
		if art == "":
			continue
		con_articulo += 1
		var ev := {"tipo_ley": String(t["nombre"]), "articulo": art}
		_check(OverlaysDia.texto_sabias_que(ev).contains(art), "la ficha cita el artículo de " + String(t["id"]))
		var ficha := OverlaysDia.sabias_que(ev)
		_check(ficha != null and ficha.name == "SabiasQue", "ficha creada para " + String(t["id"]))
		if ficha != null:
			ficha.free()
	_check(con_articulo > 0, "hay tipos de ley con artículo")
	_check(OverlaysDia.sabias_que({}) == null, "sin artículo no hay ficha")
	# 197: solo aparece si la ley se promulga
	var ev2 := {"titulo": "X", "tipo_ley": "Ley Simple", "articulo": "Art. 66 CPR"}
	var nombres := {"camara": "Cámara de Diputadas y Diputados", "senado": "Senado"}
	var col := VBoxContainer.new()
	OverlaysDia._consecuencias(col, ev2, {"camara": 100, "min_camara": 78, "senado": 30, "min_senado": 26}, {"recurso": false, "cae": false}, nombres, ["camara", "senado"])
	_check(col.find_child("SabiasQue", true, false) != null, "aprobada: aparece la ficha")
	var col2 := VBoxContainer.new()
	OverlaysDia._consecuencias(col2, ev2, {"camara": 10, "min_camara": 78, "senado": 30, "min_senado": 26}, {"recurso": false, "cae": false}, nombres, ["camara", "senado"])
	_check(col2.find_child("SabiasQue", true, false) == null, "rechazada: sin ficha")
	col.free()
	col2.free()
	# 172: la explicación existe, cabe en una línea y llega al chip al tocarlo
	_check(Barras.EXPLICA_FISCAL.begins_with("Credibilidad fiscal") and not Barras.EXPLICA_FISCAL.contains("\n"), "explicación fiscal en una línea")
	var refs := {}
	var cab := Barras.cabecera(refs)
	if refs.has("chips") and refs.has("pa"):
		var oido: Array[String] = []
		Barras.conectar_ayudas(refs, func(t: String) -> void: oido.append(t))
		var capa := Control.new()
		PanelPorQue.conectar(refs, func() -> Control: return capa, func() -> MotorTurno: return null)
		var chip := (refs["chips"]["fiscal"] as Control).get_parent().get_parent() as Control
		_check(chip.tooltip_text.begins_with(Barras.EXPLICA_FISCAL), "tooltip del chip fiscal")
		var clic := InputEventMouseButton.new()
		clic.pressed = true
		clic.button_index = MOUSE_BUTTON_LEFT
		(refs["pa"] as Control).get_parent().get_parent().gui_input.emit(clic)
		_check(oido.has(ManoUI.AYUDA_MOVIMIENTOS), "tocar el rayo explica los movimientos")
		capa.free()  # tocar «Fiscal» abre «¿Por qué pasó esto?», que incluye la explicación (tests/test_por_que.gd)
	if cab != null:
		cab.free()
	print("MEJORAS 197/172/179: ", "OK" if _fallos == 0 else "%d fallos" % _fallos)
	quit(1 if _fallos > 0 else 0)
