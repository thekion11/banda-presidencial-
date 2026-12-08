extends SceneTree
## Respuestas del dueño del 8-dic-2026 (docs/DECISIONES.md §EF) que tocan la interfaz: tamaño de interfaz manual (7),
## pistas de Windows en botones e indicadores (8) y nombres oficiales de los países con respaldo si no caben (9).
## El punto 6 (mano chica en 360×640) lo mide tests/test_reglas_ui.gd.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO DECISIONES EF UI: ", msg)


func _init() -> void:
	# 7: chica < normal < grande en la escala de la interfaz (lienzo lógico más grande = interfaz más chica)
	var ventana := Vector2i(1920, 1080)
	var lienzos := []
	for t in range(AjustesEscritorio.FACTORES_TAMANO_UI.size()):
		AjustesEscritorio.tamano_ui = t
		lienzos.append(Disposicion.base(ventana))
	AjustesEscritorio.tamano_ui = 1
	_check(lienzos[0].x > lienzos[1].x and lienzos[1].x > lienzos[2].x, "chica, normal y grande cambian el lienzo (%s)" % str(lienzos))
	_check(lienzos[1] == Disposicion.base(ventana), "normal es el comportamiento de antes")
	for t in range(3):
		AjustesEscritorio.tamano_ui = t
		var b := Disposicion.base(Vector2i(1280, 720))
		_check(b.x >= Disposicion.ANCHO_MINIMO and b.y >= Disposicion.ALTO_MINIMO, "con «%s» el lienzo no baja de los mínimos (%s)" % [AjustesEscritorio.NOMBRES_TAMANO_UI[t], b])
	AjustesEscritorio.tamano_ui = 1
	# 8: pistas en botones (texto o meta «ayuda») e indicadores
	var esc := Disposicion.escritorio
	Disposicion.escritorio = true
	var b1 := Button.new()
	b1.text = "Terminar semana"
	PistasEscritorio.enganchar(b1)
	PistasEscritorio.completar(b1)
	_check(b1.tooltip_text == "Terminar semana", "un botón sin pista toma su texto")
	var b2 := Button.new()
	b2.set_meta("ayuda", "Abrir el mapa del mundo")
	PistasEscritorio.completar(b2)
	_check(b2.tooltip_text == "Abrir el mapa del mundo", "un botón de ícono usa su meta «ayuda»")
	var b3 := Button.new()
	b3.text = "Otro"
	b3.tooltip_text = "Propia"
	PistasEscritorio.completar(b3)
	_check(b3.tooltip_text == "Propia", "no pisa una pista propia")
	Disposicion.escritorio = esc
	for b in [b1, b2, b3]:
		b.free()
	for k in ["aprobacion", "capital", "cohesion", "fiscal"]:
		_check(String(Barras.EXPLICA_INDICADOR.get(k, "")).length() > 20, "el indicador %s tiene explicación" % k)
	# 9: nombres oficiales de los 193 países, con respaldo si no caben
	var d := Datos.cargar_todo()
	var paises: Array = d["mundo"]["paises"]
	_check(paises.size() == 193, "193 países")
	for p in paises:
		_check(String(p.get("nombre_oficial", "")).length() >= 3, "nombre oficial de " + String(p["iso"]))
	var arg := {"iso": "ARG", "nombre": "Argentina", "nombre_oficial": "República Argentina"}
	_check(PanelMundo.nombre_visible(arg, 300.0, 13) == "República Argentina", "si cabe, el nombre oficial")
	_check(PanelMundo.nombre_visible(arg, 40.0, 13) == "Argentina", "si no cabe, el nombre corto")
	var gbr := {"iso": "GBR", "nombre": "Reino Unido", "nombre_oficial": "Reino Unido de Gran Bretaña e Irlanda del Norte"}
	var ancho_390 := 390.0 - 40.0 - 72.0
	var f := Tema.fuente_titulo()
	_check(f.get_string_size(PanelMundo.nombre_visible(gbr, ancho_390, 13), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x <= ancho_390, "a 390 px el nombre que se muestra cabe en la fila")
	print("DECISIONES EF UI OK" if _fallos == 0 else "DECISIONES EF UI FALLOS: %d" % _fallos)
	quit(1 if _fallos > 0 else 0)
