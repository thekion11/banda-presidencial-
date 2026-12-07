extends SceneTree
## Ítems 151, 157, 189 y 200 de docs/MEJORAS_PRUEBA_03DIC.md: textos cívicos verificados contra la CPR (fuentes.json#cpr_leychile_2026).

var _fallos := 0


func _check(c: bool, msg: String) -> void:
	if not c:
		_fallos += 1
		print("FALLO CIVICA S8: ", msg)


func _init() -> void:
	_check(PantallaFin.nota_mandato(false).contains("Art. 25") and PantallaFin.nota_mandato(false).contains("4 años"), "fin cita el Art. 25")
	_check(PantallaFin.nota_mandato(true).contains("tu reforma"), "con reforma de reelección se rotula como de la partida")
	_check(PantallaEleccion.NOTA_VOTO.contains("obligatorio") and PantallaEleccion.NOTA_VOTO.contains("Art. 15"), "elección menciona el voto obligatorio")
	var f := FileAccess.get_file_as_string("res://data/fuentes.json")
	_check(f.contains("\"cpr_leychile_2026\""), "la fuente de la CPR existe en data/fuentes.json")
	# Ítems 151 y 157: ficha de carta con alcance de la aprobación y origen real
	_check(FichaCarta.etiquetas({"id": "x", "efectos": [{"ind": "aprobacion", "delta": 1, "alcance": "regional"}]}) == "aprobación regional", "alcance regional")
	_check(FichaCarta.etiquetas({"id": "real_obra", "efectos": []}) == "proyecto real", "carta real rotulada")
	_check(FichaCarta.etiquetas({"id": "x", "efectos": []}) == "", "sin etiquetas no hay línea")
	if _fallos == 0:
		print("CIVICA S8 OK")
	quit(1 if _fallos > 0 else 0)
