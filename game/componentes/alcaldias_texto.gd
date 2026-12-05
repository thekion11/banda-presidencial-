class_name AlcaldiasTexto
extends RefCounted
## Alcaldías visibles en la ficha de la región (issue #111; docs/MEJORAS_PRUEBA_03DIC.md crítica 8): antes las alcaldías
## existían solo como conteo dentro de MotorIntermedias. Sin sistema nuevo: lee data/leyes.json › intermedias › alcaldias
## (comunas por región, Servel) y, después de las municipales de la partida, el resultado guardado en estado.intermedias.


static func linea(motor: MotorTurno, region_id: String) -> String:
	## «Alcaldías: 12 de 30 afines» tras las municipales; antes, «30 comunas · municipales en N semanas» (o solo las comunas).
	var cfg: Dictionary = motor.catalogo_leyes.get("intermedias", {})
	var total := int(cfg.get("alcaldias", {}).get(region_id, 0))
	if total <= 0:
		return ""
	var res: Dictionary = motor.intermedias.resultado()
	for f in res.get("regiones", []):
		if String(f.get("id", "")) == region_id and f.has("alcaldias_oficialismo"):
			var afines := int(f["alcaldias_oficialismo"])
			return "Alcaldías: %d de %d %s" % [afines, int(f.get("alcaldias_total", total)), "afín" if afines == 1 else "afines"]
	var prox: Dictionary = motor.intermedias.proxima()
	var comunas := Tema.cuantos(total, "comuna", "comunas")
	if motor.estado.etapa == "gobierno" and prox.has("semanas_restantes") and int(prox["semanas_restantes"]) > 0:
		return "%s · municipales en %s" % [comunas, Tema.cuantos(int(prox["semanas_restantes"]), "semana", "semanas")]
	return comunas
