extends RefCounted
## Piezas de tools/prueba_aguante.gd: registro de errores del motor (Logger) y resumen en Markdown.


class Registro extends Logger:
	## Captura los errores y avisos del motor y de GDScript (con pila) sin cortar la prueba.
	var mutex := Mutex.new()
	var vistos := {}  # clave archivo:línea:texto -> índice en «lista»
	var lista: Array = []
	var errores := 0
	var avisos := 0
	var contexto := ""

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		mutex.lock()
		if error_type == ERROR_TYPE_WARNING:
			avisos += 1
		else:
			errores += 1
		var texto := rationale if rationale != "" else code
		var clave := "%s:%d:%s" % [file, line, texto]
		if vistos.has(clave):
			lista[vistos[clave]]["veces"] += 1
		elif lista.size() < 100:
			var pila := ""
			for bt in script_backtraces:
				if not bt.is_empty():
					pila += bt.format(0, 2)
			vistos[clave] = lista.size()
			lista.append({"tipo": ["error", "aviso", "script", "shader"][clamp(error_type, 0, 3)], "archivo": file, "linea": line, "funcion": function,
					"texto": texto, "veces": 1, "contexto": contexto, "pila": pila.strip_edges()})
		mutex.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass


static func markdown(r: Dictionary, calentamiento: int) -> String:
	var t := r["ms_turno"] as Dictionary
	var mm := r["memoria"] as Dictionary
	var L: Array[String] = []
	L.append("## Prueba de aguante del motor")
	L.append("")
	L.append("- Duración: %.1f min · turnos: %d · partidas: %d (llegaron a gobernar: %d) · replays revisados: %d · semillas %d..%d" % [float(r["segundos"]) / 60.0, r["turnos"], r["partidas"], r["gobernadas"], r["replays"], r["semilla_inicial"], r["semilla_final"]])
	L.append("- Finales: %s" % JSON.stringify(r["finales"]))
	L.append("- **Resultado: %s**" % ["OK", "FALLOS (invariantes, errores o turnos abortados)", "FUGA sobre el umbral"][int(r["codigo_salida"])])
	L.append("")
	L.append("### Tiempo por turno (ms)")
	L.append("| promedio | p50 | p95 | p99 | máximo | primeros 2000 | últimos bloques |")
	L.append("|---|---|---|---|---|---|---|")
	L.append("| %.3f | %.2f | %.2f | %.2f | %.1f | %.3f | %.3f |" % [t["promedio"], t["p50"], t["p95"], t["p99"], t["max"], t["primeros_2000"], t["ultimos_bloques"]])
	L.append("")
	L.append("Turno más lento: %s%s" % [t["max_en"], " · **se volvió más lento (x2)**" if bool(t["lentitud"]) else ""])
	L.append("")
	L.append("### Memoria entre partidas (recta tras %d partidas de calentamiento)" % calentamiento)
	L.append("| serie | inicio | fin | crecimiento ajustado | pendiente por partida | fracción de subidas | ¿fuga? |")
	L.append("|---|---|---|---|---|---|---|")
	for par in [["objetos", "obj", "fuga_objetos"], ["memoria estática (MB)", "memoria_estatica_mb", "fuga_memoria"], ["nodos", "nodos", "fuga_nodos"], ["RSS (MB)", "rss_mb", ""]]:
		var s: Dictionary = mm[par[1]] if mm.has(par[1]) else mm["objetos"]
		L.append("| %s | %.1f | %.1f | %+.1f | %+.4f | %.2f | %s |" % [par[0], s["inicio"], s["fin"], s["crecimiento"], s["pendiente"], s["subidas"], ("**sí**" if bool(mm[par[2]]) else "no") if par[2] != "" else "—"])
	L.append("")
	var inv := r["invariantes"] as Dictionary
	L.append("### Invariantes rotos: %d" % inv["total"])
	for f in inv["distintos"]:
		L.append("- %s ×%d (primera vez: %s)" % [f["texto"], f["veces"], f["primera"]])
	L.append("")
	L.append("### Turnos abortados por error de script: %d" % (r["turnos_abortados"] as Array).size())
	for a in (r["turnos_abortados"] as Array).slice(0, 20):
		L.append("- %s" % a)
	L.append("")
	var em := r["errores_motor"] as Dictionary
	L.append("### Errores del motor/script: %d (avisos: %d)" % [em["errores"], em["avisos"]])
	for e in em["distintos"]:
		L.append("- `%s:%d` (%s, %s) ×%d — %s · %s" % [e["archivo"], e["linea"], e["funcion"], e["tipo"], e["veces"], e["texto"], e["contexto"]])
		if String(e["pila"]) != "":
			L.append("  ```")
			for linea in String(e["pila"]).split("\n").slice(0, 12):
				L.append("  " + linea)
			L.append("  ```")
	return "\n".join(L) + "\n"
