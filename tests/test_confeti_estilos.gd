extends SceneTree
## §DT-7 (8-dic-2026, dueño: «ambos pero difrentes estilos»): confeti al cumplir una meta de «Buscar metas» (chispas) y al cumplir una
## meta de legado de la campaña (serpentinas), con estilos distintos del confeti de la elección. Solo presentación: no toca la huella.

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO CONFETI: ", msg)


func _muestra(estilo: String) -> Dictionary:
	var p := Particulas.new()
	p.modo = "confeti"
	p.estilo = estilo
	var d: Dictionary = p._nueva(true)
	p.free()
	return d


func _init() -> void:
	var el := _muestra("eleccion")
	var me := _muestra("metas")
	var lg := _muestra("legado")
	_check(float(me["vel"].y) < 0.0 and float(me.get("grav", 0.0)) > 0.0, "metas: chispas que saltan hacia arriba y caen por gravedad")
	_check(float(lg["vel"].y) > 0.0 and float(lg["vel"].y) < float(el["vel"].y), "legado: serpentinas que bajan más lento que el confeti de la elección")
	_check(float(lg["tam"].y) > float(el["tam"].y) * 1.5, "legado: tiras más largas que los papelitos de la elección")
	_check(me["tam"] != el["tam"] and lg["tam"] != me["tam"], "los tres estilos tienen forma distinta")
	# Meta de legado: se celebra solo cuando sube la cuenta de cumplidas en el gobierno, sin tocar la huella.
	var datos := Datos.cargar_todo()
	var m := AyudaV2.gobierno(datos, 5)
	m.estado.promesas_campana = [{"carta_id": "a", "cumplida": false, "titulo": "A"}, {"carta_id": "b", "cumplida": false, "titulo": "B"}]
	var huella := m.estado.calcular_huella()
	_check(not Particulas.revisar_legado(self, m.estado), "la primera revisión solo anota")
	_check(not Particulas.revisar_legado(self, m.estado), "sin cambios no hay confeti")
	m.estado.promesas_campana[0]["cumplida"] = true
	_check(m.estado.calcular_huella() != huella, "(control) cumplir cambia la huella")
	huella = m.estado.calcular_huella()
	_check(Particulas.revisar_legado(self, m.estado), "al cumplir una meta de legado hay serpentinas")
	_check(m.estado.calcular_huella() == huella, "celebrar no cambia la huella")
	_check(not Particulas.revisar_legado(self, m.estado), "no se repite sin una meta nueva")
	m.estado.etapa = "campana"
	m.estado.promesas_campana[1]["cumplida"] = true
	_check(not Particulas.revisar_legado(self, m.estado), "en campaña no se celebra (ahí las metas se registran, no se cumplen)")
	m.cerrar()
	print("CONFETI: %s" % ("OK" if _fallos == 0 else "%d fallos" % _fallos))
	quit(1 if _fallos > 0 else 0)
