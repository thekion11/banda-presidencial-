class_name Coleccion
extends RefCounted
## Colección entre partidas (mejora 3 del estudio de mercado, dueño 8-dic-2026: «si lanza las mejoras de estudio de mercado»):
## los finales con nombre (data/leyes.json › finales) y los logros (MotorLogros) que el jugador ya alcanzó alguna vez, guardados
## en user://coleccion.json, aparte de la partida (no toca el guardado ni la huella). Las partidas «con trucos» no suman.
## Los ids son estables para conectarlos más adelante con Google Play Games / Steam: `al_desbloquear` recibe («final» | «logro», id).

const ARCHIVO := "coleccion.json"

static var prefijo := "user://"  # solo lo cambian las pruebas, para no tocar la colección real
static var al_desbloquear := Callable()  # gancho para una futura integración con logros de tienda


static func ruta() -> String:
	return prefijo + ARCHIVO


static func cargar() -> Dictionary:
	## {finales: {id: fecha}, logros: {id: fecha}}; vacía si no existe o está dañada.
	var base := {"finales": {}, "logros": {}}
	if not FileAccess.file_exists(ruta()):
		return base
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ruta()))
	if not (d is Dictionary):
		return base
	for k in ["finales", "logros"]:
		if (d as Dictionary).get(k) is Dictionary:
			base[k] = d[k]
	return base


static func registrar(final_id: String, logros: Array, fecha: String = "") -> Dictionary:
	## Suma el final y los logros de una partida; devuelve {finales: [nuevos], logros: [nuevos]}. Idempotente.
	var c := cargar()
	var nuevos := {"finales": [], "logros": []}
	if fecha == "":
		fecha = Time.get_date_string_from_system()
	var pares := [["finales", [final_id] if final_id != "" else []], ["logros", logros]]
	for par in pares:
		for id in par[1]:
			if not (c[par[0]] as Dictionary).has(String(id)):
				c[par[0]][String(id)] = fecha
				nuevos[par[0]].append(String(id))
				if al_desbloquear.is_valid():
					al_desbloquear.call("final" if par[0] == "finales" else "logro", String(id))
	if not (nuevos["finales"].is_empty() and nuevos["logros"].is_empty()):
		var f := FileAccess.open(ruta(), FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(c))
	return nuevos


static func registrar_partida(motor: MotorTurno) -> Dictionary:
	## Al ver la pantalla de fin: el epílogo alcanzado y los logros desbloqueados en la partida (nada si hubo trucos).
	if motor.mod.trucos.con_trucos():
		return {"finales": [], "logros": []}
	return registrar(String(motor.mandato.epilogo().get("id", "")), motor.mod.logros.desbloqueados().keys())


static func texto_nuevos(nuevos: Dictionary, titulo_final: String) -> String:
	## «Nuevo en tu colección: final «…» y 2 logros» ("" si nada es nuevo).
	var partes: Array[String] = []
	if not (nuevos["finales"] as Array).is_empty():
		partes.append("final «%s»" % titulo_final)
	if not (nuevos["logros"] as Array).is_empty():
		partes.append(Tema.cuantos((nuevos["logros"] as Array).size(), "logro", "logros"))
	return "" if partes.is_empty() else "Nuevo en tu colección: " + " y ".join(partes)
