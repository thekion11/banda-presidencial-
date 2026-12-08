class_name SelectorDuracion
extends RefCounted
## «Duración de la partida» al fundar (mejora 1 del estudio de mercado, dueño 8-dic-2026: «si lanza las mejoras de estudio
## de mercado»): completa (4 años de gobierno) o corta (campaña y 1 año, data/leyes.json › partida_corta). Queda en partido.duracion.


static func agregar(form: Control, leyes: Dictionary) -> OptionButton:
	## Agrega al formulario el título, el selector (48 px) y su descripción; devuelve el selector.
	var pc: Dictionary = leyes.get("partida_corta", {})
	var op := OptionButton.new()
	op.name = "Duracion"
	op.custom_minimum_size = Vector2(0, 48)
	if pc.is_empty():
		return op
	form.add_child(Tema.etiqueta("Duración de la partida", 12, Tema.TEXTO_SUAVE))
	for k in ["completa", "corta"]:
		op.add_item(String(pc["nombre_" + k]))
		op.set_item_metadata(op.item_count - 1, k)
	form.add_child(op)
	var desc := Tema.etiqueta(String(pc["descripcion_completa"]), 11, Tema.TEXTO_SUAVE)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	op.item_selected.connect(func(i: int) -> void: desc.text = String(pc["descripcion_" + String(op.get_item_metadata(i))]))
	form.add_child(desc)
	return op


static func aplicar(partido: Dictionary, op: OptionButton) -> void:
	## Solo la partida corta se marca (la completa deja el partido igual que antes: mismo guardado y misma huella).
	if op != null and op.item_count > 0 and String(op.get_item_metadata(op.selected)) == "corta":
		partido["duracion"] = "corta"
