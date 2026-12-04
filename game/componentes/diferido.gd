class_name Diferido
extends RefCounted
## Contenido que no se ve al abrir una pantalla (lo que queda bajo el pliegue de un desplazable) se arma en los cuadros
## siguientes, por partes, en vez de sumar su costo al cuadro de la apertura: con el rasterizado por software cada
## tarjeta con texto ajustado cuesta ~0,5 ms entre armarla y su primer diseño (tools/prueba_aguante_fps.gd). Si la
## pantalla se cierra antes, no se arma nada. El resultado final es el mismo árbol que antes, en el mismo orden.


static func por_partes(padre: Node, preparar: Callable, crear: Callable, por_cuadro: int = 8) -> void:
	## preparar() -> Array: los elementos (se llama en el primer cuadro diferido); crear(elemento) -> Node: cada hijo de `padre`.
	var arrancar := func() -> void:
		var tree := padre.get_tree()
		await tree.process_frame
		if not is_instance_valid(padre) or not padre.is_inside_tree():
			return
		var items: Array = preparar.call()
		var i := 0
		while i < items.size():
			if not is_instance_valid(padre) or not padre.is_inside_tree():
				return
			for k in range(i, mini(i + por_cuadro, items.size())):
				var hijo: Node = crear.call(items[k])
				if hijo != null:
					padre.add_child(hijo)
			i += por_cuadro
			if i < items.size():
				await tree.process_frame
	if padre.is_inside_tree():
		arrancar.call()
	else:
		padre.tree_entered.connect(arrancar, CONNECT_ONE_SHOT)


static func luego(padre: Control, armar: Callable) -> void:
	## armar(padre) en el cuadro siguiente al de la apertura (antes de que la prueba o el jugador lo vean asentado).
	por_partes(padre, func() -> Array: return [null], func(_x: Variant) -> Node:
		armar.call(padre)
		return null)
