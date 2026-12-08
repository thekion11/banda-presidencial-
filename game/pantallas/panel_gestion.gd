class_name PanelGestion
extends VBoxContainer
## Panel "Gabinete" de la barra inferior: pestañas Gabinete, Equipo (asesores), Coalición e Internos (movimientos internos), Fondos, Ciencia (investigación de tecnologías, V3-25) y Nombramientos (Alta Dirección Pública, §DS).
## Solo llama al facade MotorTurno; cada acción queda en el guardado por eventos.

const TABS := [["gabinete", "Gabinete"], ["equipo", "Equipo"], ["coalicion", "Coalición"], ["internos", "Internos"], ["fondos", "Fondos"], ["ciencia", "Ciencia"], ["nombramientos", "Nombramientos"]]
static var pestana: String = "gabinete"

var motor: MotorTurno
var avisar: Callable
var cambio: Callable  # tras una acción: guardar y refrescar la pantalla de día
var _zona: Control


static func crear(p_motor: MotorTurno, p_avisar: Callable, p_cambio: Callable) -> PanelGestion:
	var g := PanelGestion.new()
	g.motor = p_motor
	g.avisar = p_avisar
	g.cambio = p_cambio
	g.add_theme_constant_override("separation", 8)
	g.construir()
	return g


func construir() -> void:
	var fila := GridContainer.new()  # siete pestañas no caben en una fila de 358 px: filas de tres
	fila.add_theme_constant_override("h_separation", 4)
	fila.add_theme_constant_override("v_separation", 4)
	var tabs: Array = TABS
	if motor.estado.etapa == "oposicion":  # sin gabinete ni movimientos internos: solo alianzas
		tabs = [["coalicion", "Coalición"]]
		pestana = "coalicion"
	elif motor.estado.etapa != "gobierno":  # el presupuesto extra a ministerios solo existe gobernando
		tabs = TABS.filter(func(t: Array) -> bool: return t[0] != "fondos" and t[0] != "ciencia" and t[0] != "nombramientos")
		if pestana == "fondos" or pestana == "ciencia" or pestana == "nombramientos":
			pestana = "gabinete"
	if not motor.catalogo_leyes.has("tecnologias"):
		tabs = tabs.filter(func(t: Array) -> bool: return t[0] != "ciencia")
		if pestana == "ciencia":
			pestana = "gabinete"
	if not motor.catalogo_leyes.has("adp"):
		tabs = tabs.filter(func(t: Array) -> bool: return t[0] != "nombramientos")
		if pestana == "nombramientos":
			pestana = "gabinete"
	var ocultas: Array = tabs.filter(func(t: Array) -> bool: return not Desbloqueos.visible(motor, t[0]))  # §DV: entrada gradual
	if ocultas.size() < tabs.size():
		tabs = tabs.filter(func(t: Array) -> bool: return not ocultas.has(t))
		if not tabs.any(func(t: Array) -> bool: return t[0] == pestana):
			pestana = String(tabs[0][0])
	fila.columns = mini(tabs.size(), 3)
	for t in tabs:
		var b := Tema.boton(t[1], Tema.ORO if pestana == t[0] else Tema.PANEL, Tema.TINTA if pestana == t[0] else Tema.TEXTO, 12, 44)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.x = 0.0
		b.pressed.connect(func() -> void:
			pestana = t[0]
			reconstruir())
		fila.add_child(b)
	add_child(fila)
	_zona = Control.new()
	_zona.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_zona)
	_pintar()


func reconstruir() -> void:
	for h in get_children():
		h.queue_free()
	construir()


func _accion() -> void:
	cambio.call()
	reconstruir()


func _pintar() -> void:
	var c: Control
	match pestana:
		"equipo":
			c = PanelEquipo.crear(motor, avisar, _accion)
		"coalicion":
			c = PanelCoalicion.crear(motor, avisar, _accion)
		"internos":
			c = PanelInternos.crear(motor, avisar, _accion)
		"fondos":
			c = VBoxContainer.new()  # impuestos arriba (§DF) y el presupuesto extra debajo
			c.add_child(AccionesRapidas.panel_impuestos(motor, avisar, _accion))
			var pp := PanelPresupuesto.crear(motor, avisar, _accion)
			pp.size_flags_vertical = Control.SIZE_EXPAND_FILL
			c.add_child(pp)
		"nombramientos":
			c = PanelNombramientos.crear(motor, avisar, _accion)
		"ciencia":
			c = FilasUI.scroll(SeccionCiencia.crear(motor, avisar, _accion))
		_:
			c = _gabinete()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_zona.add_child(c)


func _gabinete() -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var emp := Tema.boton_secundario("Empresas del Estado  ›", Tema.CREMA, 44)  # V3-05: pantalla propia de solo lectura
	emp.name = "BotonEmpresasEstado"
	emp.visible = Desbloqueos.visible(motor, "empresas")
	emp.pressed.connect(func() -> void: PantallaEmpresas.abrir(self, motor))
	col.add_child(emp)
	var sel := PanelGabinete.crear(motor, "Confirmar gabinete", func() -> void:
		avisar.call("Gabinete actualizado: tu mano se ajustó a las nuevas áreas.")
		_accion(), avisar, true)
	sel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(sel)
	var rel := texto_relaciones(motor)
	if rel != "":
		var l := Tema.etiqueta(rel, 11, Tema.TEXTO_SUAVE)
		l.name = "RelacionesActores"
		col.add_child(l)
	if motor.catalogo_leyes.has("personaje"):  # V3-20: ficha del personaje (en el teléfono no hay menú de pausa)
		var bp := Tema.boton("Tu personaje", Tema.PANEL, Tema.TEXTO, 13, 44)
		bp.name = "AbrirFichaPersonaje"
		bp.pressed.connect(func() -> void:
			var dia := find_parent("*") as Node
			while dia != null and not dia is PantallaDia:
				dia = dia.get_parent()
			var f := FichaPersonaje.crear(motor, avisar, cambio)
			if dia != null:
				(dia as PantallaDia)._capa.add_child(f)
			else:
				add_child(f))
		col.add_child(bp)
	return col


const MAX_RELACIONES := 5  # cuántos actores caben en el pie del gabinete (los más tensos primero)


static func texto_relaciones(p_motor: MotorTurno) -> String:
	## PR-24: tu relación (0 a 100) con los actores con quienes ya decidiste algo, visible durante la partida y no solo al final.
	## Avisa del ministro que renunciará con un desaire más y del que ya rinde más (umbrales de leyes.json › gabinete › identidad).
	var actores := p_motor.eventos.relaciones_actores()
	if actores.is_empty():
		return ""
	actores.reverse()  # vienen de mejor a peor: primero lo que pide atención
	var ident: Dictionary = p_motor.catalogo_leyes["gabinete"]["identidad"]
	var paso := float(p_motor.catalogo_leyes["actores"]["paso"])
	var partes: Array[String] = []
	for a in actores.slice(0, MAX_RELACIONES):
		var r := float(a["relacion"])
		var t := "%s %d" % [String(a["nombre"]).replace("Ministerio: ", ""), roundi(r)]
		if p_motor.gabinete.de_ministerio(String(a["id"])) != "":
			if r - paso <= float(ident["renuncia_bajo"]):
				t += " (otro desaire y renuncia)"
			elif r >= float(ident["estrella_sobre"]):
				t += " (rinde más)"
		else:  # PR-24: instituciones aliadas u hostiles ayudan o estorban cada semana
			var est := p_motor.mod.actores.estado_de(String(a["id"]))
			if est != "neutral":
				t += " (%s)" % est
		partes.append(t)
	var resto := actores.size() - partes.size()
	return "Tu relación con los actores (0 a 100): %s%s." % [" · ".join(partes), (" y %d más" % resto) if resto > 0 else ""]
