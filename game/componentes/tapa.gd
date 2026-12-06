class_name Tapa
extends RefCounted
## Las vistas opacas a pantalla completa (mapa urbano, hito de obra, cartera, elecciones, ajustes) tapan lo que hay debajo.
## Mientras están abiertas, todo lo que queda debajo se oculta para no dibujarlo en cada cuadro: la pantalla del día (su mapa y
## su mano costaban unas 970 llamadas de dibujo, tests/medir_cuadros.gd), el menú y el degradado de fondo de Main (con el
## rasterizado por software, cada capa a pantalla completa cuesta ~1,5 ms por cuadro). Al cerrarse la vista, todo vuelve a verse.
## «Debajo» = los hermanos anteriores de la vista y de cada uno de sus ancestros hasta la raíz, salvo los que se ocultan y
## muestran solos (meta «sin_tapa», como el aviso breve).


static func cubrir(vista: Control, con_atras: bool = true) -> Control:
	if con_atras:
		vista.set_meta("atras", vista.queue_free)  # botón Atrás de Android: cierra la vista (Main.atras)
	if vista.is_inside_tree():
		_ocultar(vista)
	else:
		vista.tree_entered.connect(_ocultar.bind(vista), CONNECT_ONE_SHOT)
	return vista


static func _ocultar(vista: Control) -> void:
	## Cuenta las tapas por nodo (meta «_tapas»): con dos vistas encima, lo de abajo vuelve a verse solo al cerrar ambas.
	var debajo: Array[CanvasItem] = []
	var n: Node = vista
	while n != null and n.get_parent() != null and not (n.get_parent() is Window):
		var padre := n.get_parent()
		for h in padre.get_children():
			if h == n:
				break
			if not (h is CanvasItem) or h.has_meta("sin_tapa") or (h as CanvasItem).top_level:
				continue
			var ci := h as CanvasItem
			if ci.has_meta("_tapas"):
				ci.set_meta("_tapas", int(ci.get_meta("_tapas")) + 1)
				debajo.append(ci)
			elif ci.visible:
				ci.set_meta("_tapas", 1)
				ci.visible = false
				debajo.append(ci)
		n = padre
	vista.tree_exiting.connect(func() -> void:
		for h in debajo:
			if is_instance_valid(h) and h.has_meta("_tapas"):
				var k := int(h.get_meta("_tapas")) - 1
				if k <= 0:
					h.remove_meta("_tapas")
					h.visible = true
				else:
					h.set_meta("_tapas", k), CONNECT_ONE_SHOT)
