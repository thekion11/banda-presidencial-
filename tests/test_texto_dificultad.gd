extends SceneTree
## Mejora #82 (03-dic): la dificultad se explica con cifras concretas de data/leyes.json.


func _init() -> void:
	var leyes: Dictionary = Datos.cargar_todo()["leyes"]
	var base := float(leyes["hemiciclo"]["umbral_victoria_presidencial"])
	var fallos := 0
	for k in leyes["dificultad"]["niveles"]:
		var n: Dictionary = leyes["dificultad"]["niveles"][k]
		var t := PantallaPartido.texto_dificultad(n, base)
		if not t.begins_with(String(n["descripcion"])) or not t.contains(Tema.pct(base + float(n["umbral_delta"]))) or not t.contains("aprobación de partida"):
			fallos += 1
			print("FALLO DIFICULTAD: ", k, " -> ", t)
	if fallos == 0:
		print("TEXTO DIFICULTAD OK")
	quit(0 if fallos == 0 else 1)
