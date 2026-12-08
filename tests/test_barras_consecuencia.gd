extends SceneTree
## Barras de consecuencia (mejora 2 del estudio de mercado): al jugar una carta se ven en grande los indicadores que cambiaron.

var _fallos := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		_fallos += 1
		print("FALLO: ", msg)


func _init() -> void:
	var antes := {"aprobacion": 40.0, "capital": 60.0, "cohesion": 70.0, "fiscal": 50.0}
	var despues := {"aprobacion": 42.5, "capital": 57.0, "cohesion": 70.2, "fiscal": 50.0}
	var f := BarrasConsecuencia.filas(antes, despues)
	_check(f.size() == 2, "solo los que se movieron al menos medio punto (%d)" % f.size())
	_check(f[0]["ind"] == "aprobacion" and absf(float(f[0]["delta"]) - 2.5) < 0.001, "aprobación +2,5 primero")
	_check(f[1]["ind"] == "capital" and float(f[1]["delta"]) < 0.0, "capital baja")
	var capa := Control.new()
	var txt := BarrasConsecuencia.mostrar(capa, antes, despues)
	_check(txt == Barras.resumen_cambios(antes, despues), "devuelve el resumen corto de siempre")
	var b := capa.get_node_or_null("BarrasConsecuencia") as BarrasConsecuencia
	_check(b != null, "aparecen las barras")
	if b != null:
		b._ready()
		_check(b.mouse_filter == Control.MOUSE_FILTER_IGNORE, "no bloquea toques")
		_check(b.find_child("Fila_aprobacion", true, false) != null and b.find_child("Fila_capital", true, false) != null, "una fila por indicador")
		var d := b.find_child("Delta", true, false) as Label
		_check(d != null and d.get_theme_font_size("font_size") >= 13, "cifra grande")
	BarrasConsecuencia.mostrar(capa, antes, despues)
	_check(capa.get_child_count() == 1, "una jugada rápida reemplaza las barras anteriores")
	var capa2 := Control.new()
	BarrasConsecuencia.mostrar(capa2, antes, antes)
	_check(capa2.get_child_count() == 0, "sin cambios no aparece nada")
	capa.free()
	capa2.free()
	print("test_barras_consecuencia: ", "OK" if _fallos == 0 else "FALLOS %d" % _fallos)
	quit(1 if _fallos > 0 else 0)
