class_name PantallaEmpresas
extends RefCounted
## «Empresas del Estado» (V3-05, docs/DISENO_SISTEMAS_V3.md §D; P07-11 de docs/PEDIDOS_07DIC.md): pantalla propia de solo lectura.
## Resumen del conjunto arriba, filtro (todas, control total, control parcial) y una fila por empresa con sector, % estatal,
## resultado del año en puntos fiscales y en US$ M (cifra ilustrativa, data/leyes.json › unidad_fiscal) y semáforo.
## «Ficha» abre el detalle: ministerio, dotación, precio ligado (cobre, petróleo) con su efecto de hoy y fuente.
## Todo sale de motor.mod.empresas (sim/motor_empresas.gd). En las de control total, la ficha trae la gestión (V3-06..V3-08, P07-11):
## Potenciar, Expandir y Modernizar, retiro de utilidades, tarifa, dotación y gerente; cada botón llama a MotorEmpresas.actuar.

const FILTROS := [["todas", "Todas"], ["total", "Control total"], ["parcial", "Parcial"]]
const SECTORES := {"agricultura": "Agricultura", "comercio": "Comercio", "defensa": "Defensa", "energia": "Energía", "finanzas": "Finanzas",
		"medios": "Medios", "mineria": "Minería", "puertos": "Puertos", "sanitario": "Sanitario", "servicios": "Servicios", "transporte": "Transporte"}
const PRECIOS := {"cobre": "el cobre", "petroleo": "el petróleo", "litio": "el litio"}


static func abrir(desde: Node, motor: MotorTurno) -> Control:
	## Abre la pantalla encima de la pantalla del día (o de la raíz si no hay una) y la devuelve.
	var p: Node = desde
	while p != null and not (p is PantallaDia):
		p = p.get_parent()
	var vista := crear(motor)
	if p != null:
		(p as PantallaDia)._capa.add_child(vista)
	else:
		desde.get_tree().root.add_child(vista)
	return vista


static func usd(motor: MotorTurno, puntos: float) -> String:
	## «+1,2 pts · US$396 M» (millones ilustrativos según data/leyes.json › unidad_fiscal).
	var musd := roundi(absf(UnidadFiscal.a_musd(motor.catalogo_leyes, puntos)))
	var s := "−" if puntos < 0.0 else "+"
	return "%s%s pts · %sUS$%s M" % [s, Tema.dec(absf(puntos), 2), "−" if puntos < 0.0 else "", Tema.miles(musd)]


static func filtrar(motor: MotorTurno, filtro: String) -> Array:
	var res: Array = []
	for e in motor.mod.empresas.empresas():
		if filtro == "todas" or String(e["control"]) == filtro:
			res.append(e)
	return res


static func crear(motor: MotorTurno) -> Control:
	var capa := ColorRect.new()
	capa.name = "PantallaEmpresas"
	capa.color = Tema.OCEANO
	capa.set_anchors_preset(Control.PRESET_FULL_RECT)
	capa.mouse_filter = Control.MOUSE_FILTER_STOP
	Tapa.cubrir(capa)  # botón Atrás de Android: cierra la pantalla
	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.offset_left = Disposicion.lado(16.0, 760.0)
	col.offset_right = -Disposicion.lado(16.0, 760.0)
	col.offset_top = Tema.margen_superior() + 8.0
	col.offset_bottom = -12.0
	col.add_theme_constant_override("separation", 8)
	capa.add_child(col)
	var cab := HBoxContainer.new()
	var tit := VBoxContainer.new()
	tit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tit.add_theme_constant_override("separation", -2)
	tit.add_child(Tema.etiqueta_corta("GOBIERNO › HACIENDA", 10, Tema.TEXTO_SUAVE, false, 700))
	tit.add_child(Tema.etiqueta_corta("Empresas del Estado", 22, Tema.TEXTO, true))
	cab.add_child(tit)
	var volver := Tema.boton_secundario("Volver", Tema.CREMA, 44)
	volver.name = "BotonVolverEmpresas"
	volver.pressed.connect(capa.queue_free)
	cab.add_child(volver)
	col.add_child(cab)
	var r: Dictionary = motor.mod.empresas.resumen()
	var res := Tema.etiqueta("%d empresas · %d con utilidad y %d con déficit este año. Resultado del conjunto: %s (base %s). Cifras ilustrativas." % [
			int(r["n"]), int(r["utilidad"]), int(r["deficit"]), usd(motor, float(r["total_hoy"])), usd(motor, float(r["total_base"]))], 11, Tema.TEXTO_SUAVE)
	res.name = "ResumenEmpresas"
	col.add_child(res)
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 6)
	col.add_child(chips)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var lista := VBoxContainer.new()
	lista.name = "ListaEmpresas"
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 8)
	scroll.add_child(lista)
	col.add_child(scroll)
	var estado := {"filtro": "todas"}
	var refs := {}
	refs["pintar"] = func() -> void:
		for h in chips.get_children() + lista.get_children():
			h.get_parent().remove_child(h)  # fuera ya: los nombres nuevos no chocan con los que se liberan
			h.queue_free()
		for f in FILTROS:
			var activo := String(f[0]) == String(estado["filtro"])
			var b := Tema.boton(String(f[1]), Tema.ORO if activo else Tema.PANEL, Tema.TINTA if activo else Tema.TEXTO, 12, 44)
			b.name = "Filtro_" + String(f[0])
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.pressed.connect(func() -> void:
				estado["filtro"] = String(f[0])
				refs["pintar"].call())
			chips.add_child(b)
		for e in filtrar(motor, String(estado["filtro"])):
			lista.add_child(_fila(motor, e, capa))
	refs["pintar"].call()
	return capa


static func _fila(motor: MotorTurno, e: Dictionary, capa: Control) -> Control:
	var tarjeta := PanelContainer.new()
	tarjeta.name = "Empresa_" + String(e["id"])
	tarjeta.add_theme_stylebox_override("panel", Tema.caja(Tema.PANEL, 14))
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	tarjeta.add_child(fila)
	var r: float = motor.mod.empresas.resultado_anual(e)
	var sem := ColorRect.new()  # semáforo: verde con utilidad, rojo con déficit
	sem.name = "Semaforo"
	sem.color = Tema.SUBE if r >= 0.0 else Tema.BAJA
	sem.custom_minimum_size = Vector2(8, 0)
	fila.add_child(sem)
	var txt := VBoxContainer.new()
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt.add_theme_constant_override("separation", 2)
	txt.add_child(Tema.etiqueta(String(e["nombre"]), 13, Tema.TEXTO, false, 600))
	txt.add_child(Tema.etiqueta("%s · %s %d %%" % [SECTORES.get(String(e["sector"]), String(e["sector"])), "Control total" if String(e["control"]) == "total" else "Participación", int(e["participacion_estado"])], 11, Tema.TEXTO_SUAVE))
	txt.add_child(Tema.etiqueta(("Utilidad " if r >= 0.0 else "Déficit ") + usd(motor, r), 11, Tema.SUBE if r >= 0.0 else Tema.BAJA, false, 600))
	fila.add_child(txt)
	var ver := Tema.boton_secundario("Ficha", Tema.CREMA, 44)
	ver.name = "Ficha_" + String(e["id"])
	ver.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ver.pressed.connect(func() -> void: capa.add_child(ficha(motor, e)))
	fila.add_child(ver)
	return tarjeta


static func texto_precio(motor: MotorTurno, e: Dictionary) -> String:
	## Precio ligado y su efecto de hoy sobre el resultado («ligada a el cobre: hoy +12 % sobre su resultado base»).
	var liga: Variant = e.get("ligada_a", null)
	if liga == null:
		return "No está ligada a un precio internacional."
	var f: float = motor.mod.empresas.factor(e)
	var nombre := String(PRECIOS.get(String(liga), String(liga)))
	if is_equal_approx(f, 1.0):
		return "Ligada al precio de %s: hoy sin efecto sobre su resultado base." % nombre
	return "Ligada al precio de %s: hoy %s %d %% sobre su resultado base." % [nombre, "+" if f > 1.0 else "−", roundi(absf(f - 1.0) * 100.0)]


static func ficha(motor: MotorTurno, e: Dictionary, aviso: String = "") -> Control:
	## Ficha de una empresa (Volver o Atrás la cierran); con control total, también su gestión. `aviso`: resultado de la última acción.
	var velo := ColorRect.new()
	velo.name = "FichaEmpresa"
	velo.color = Tema.OCEANO
	velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_STOP
	velo.set_meta("atras", velo.queue_free)
	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.offset_left = Disposicion.lado(16.0, 760.0)
	col.offset_right = -Disposicion.lado(16.0, 760.0)
	col.offset_top = Tema.margen_superior() + 8.0
	col.offset_bottom = -12.0
	col.add_theme_constant_override("separation", 8)
	velo.add_child(col)
	var cab := HBoxContainer.new()
	var t := Tema.etiqueta_corta("FICHA DE EMPRESA", 10, Tema.TEXTO_SUAVE, false, 700)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(t)
	var volver := Tema.boton_secundario("Volver", Tema.CREMA, 44)
	volver.name = "BotonVolverFicha"
	volver.pressed.connect(velo.queue_free)
	cab.add_child(volver)
	col.add_child(cab)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var cuerpo := VBoxContainer.new()
	cuerpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cuerpo.add_theme_constant_override("separation", 8)
	sc.add_child(cuerpo)
	col.add_child(sc)
	cuerpo.add_child(Tema.etiqueta(String(e["nombre"]), 20, Tema.TEXTO, true))
	var r: float = motor.mod.empresas.resultado_anual(e)
	var mid := String(e.get("ministerio_relacionado", ""))
	var mins: Dictionary = motor.catalogo_ministros.get(mid, {})
	var filas := [
		["Resultado del año", ("Utilidad " if r >= 0.0 else "Déficit ") + usd(motor, r)],
		["Resultado base", usd(motor, float(e["resultado_anual_ilustrativo"]))],
		["Sector", String(SECTORES.get(String(e["sector"]), String(e["sector"])))],
		["Control del Estado", "%s, %d %% del capital" % ["Total" if String(e["control"]) == "total" else "Parcial", int(e["participacion_estado"])]],
		["Ministerio", String(mins.get("cartera", "Sin ministerio relacionado"))],
		["Dotación", "%s personas (aprox.)" % Tema.miles(int(e.get("dotacion", 0)))],
		["Precio", texto_precio(motor, e)],
		["Fuente", String(e.get("fuente", "s/d"))],
	]
	for f in filas:
		var caja := VBoxContainer.new()
		caja.add_theme_constant_override("separation", 0)
		caja.add_child(Tema.etiqueta(String(f[0]).to_upper(), 10, Tema.ORO, false, 700))
		caja.add_child(Tema.etiqueta(String(f[1]), 13, Tema.TEXTO))
		cuerpo.add_child(caja)
	if String(e["control"]) == "total" and not motor.catalogo_leyes.get("empresas_estado", {}).get("acciones", {}).is_empty():
		_gestion(motor, e, cuerpo, velo, aviso)
	cuerpo.add_child(Tema.etiqueta("Cifras ilustrativas (1 punto fiscal ≈ US$%s M)." % Tema.miles(roundi(UnidadFiscal.a_musd(motor.catalogo_leyes, 1.0))), 10, Tema.TEXTO_SUAVE))
	return velo


static func _gestion(motor: MotorTurno, e: Dictionary, cuerpo: VBoxContainer, velo: Control, aviso: String) -> void:
	## Botones de gestión (una decisión por empresa por semana). Al actuar se rehace la ficha con el resultado o la razón del rechazo.
	var me: MotorEmpresas = motor.mod.empresas
	var id := String(e["id"])
	var s := me.estado_de(id)
	var a: Dictionary = motor.catalogo_leyes["empresas_estado"]["acciones"]
	cuerpo.add_child(Tema.etiqueta("GESTIÓN", 10, Tema.ORO, false, 700))
	var est := "Retiro %d %% · tarifa %+d · dotación %d %% · gerente %s · expansiones %d/%d" % [roundi(float(s["retiro"]) * 100.0), int(s["tarifa"]),
			roundi(float(s["dot"]) * 100.0), {"": "de partida", "tecnico": "técnico", "operador": "operador político"}.get(String(s["gerente"]), ""), int(s["exp"]), int(a["expandir"]["max"])]
	if int(s["mod_lista"]) >= 0:
		est += " · modernización lista en la semana %d" % int(s["mod_lista"])
	cuerpo.add_child(Tema.etiqueta(est, 11, Tema.TEXTO_SUAVE))
	if aviso != "":
		var av := Tema.etiqueta(aviso, 12, Tema.TEXTO, false, 600)
		av.name = "AvisoEmpresa"
		cuerpo.add_child(av)
	var grupos := [
		["", [["potenciar", "", "Potenciar"], ["expandir", "", "Expandir"], ["modernizar", "", "Modernizar"]]],
		["Retiro de utilidades al Fisco", a["retiros"].map(func(r: Variant) -> Array: return ["retiro", str(int(r)), "%d %%" % int(r)])],
		["Tarifa del servicio", [["tarifa", "bajar", "Bajar"], ["tarifa", "subir", "Subir"]]],
		["Dotación", [["dotacion", "menos", "Recortar"], ["dotacion", "mas", "Contratar"]]],
		["Gerente general", [["nombrar", "tecnico", "Técnico"], ["nombrar", "operador", "Operador"]]],
	]
	for g in grupos:
		if String(g[0]) != "":
			cuerpo.add_child(Tema.etiqueta(String(g[0]), 11, Tema.TEXTO_SUAVE))
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 6)
		for op in g[1]:
			var b := Tema.boton(String(op[2]), Tema.PANEL, Tema.TEXTO, 12, 44)
			b.name = "Accion_%s_%s" % [String(op[0]), String(op[1])]
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.pressed.connect(func() -> void:
				var r: Dictionary = me.actuar(String(op[0]), id, String(op[1]))
				var txt := String(r["texto"]) if bool(r["ok"]) else String(Razones.TEXTOS.get(String(r["razon"]), String(r["razon"])))
				var padre := velo.get_parent()
				if padre != null:
					padre.remove_child(velo)  # fuera ya: la ficha nueva conserva el nombre «FichaEmpresa»
					padre.add_child(ficha(motor, e, txt))
				velo.queue_free())
			fila.add_child(b)
		cuerpo.add_child(fila)
	cuerpo.add_child(Tema.etiqueta("Potenciar cuesta %s; Expandir %s y da aprobación; Modernizar %s y rinde en %d semanas. Retirar más da caja hoy y quita inversión; recortar personal puede traer huelga; un operador da capital pero rinde menos y arriesga escándalos." % [
			usd(motor, -float(a["potenciar"]["costo_fiscal"])), usd(motor, -float(a["expandir"]["costo_fiscal"])), usd(motor, -float(a["modernizar"]["costo_fiscal"])), int(a["modernizar"]["semanas"])], 10, Tema.TEXTO_SUAVE))
