extends SceneTree
## Avisos legales (decisión del usuario del 30-nov-2026): el aviso completo de ficción vive en el menú y en los
## créditos; dentro de la partida, «personaje ficticio» y «cifras ilustrativas» solo van como notas pequeñas al pie
## (FilasUI.nota), nunca dentro de una frase. Recorre todas las pantallas de RecorridoUI.

const ANTES_DE_JUGAR := ["menú", "créditos", "ajustes", "afiliación", "test ideológico", "test con brújula"]
const PALABRAS := ["ficticio", "ficticia", "ilustrativ"]

var _fallos := 0
var _vistas := 0
var _notas := 0


func _check(c: bool, msg: String) -> void:
	_vistas += 1
	if not c:
		_fallos += 1
		print("FALLO: ", msg)


func _init() -> void:
	_correr.call_deferred()


func _visitar(main: Node, paso: String) -> void:
	var textos: Array[Label] = []
	for l in main.get_tree().root.find_children("*", "Label", true, false):
		if (l as Label).is_visible_in_tree():
			textos.append(l)
	if paso == "menú":
		_check(textos.any(func(l: Label) -> bool: return l.text.begins_with("Obra de ficción satírica")), "el menú muestra el aviso de ficción")
	if paso == "créditos":
		_check(textos.any(func(l: Label) -> bool: return l.text.begins_with("Aviso: obra de ficción satírica")), "los créditos abren con el aviso completo")
	if ANTES_DE_JUGAR.has(paso):
		return
	for l in textos:
		var t := l.text.to_lower()
		if not PALABRAS.any(func(p: String) -> bool: return t.contains(p)):
			continue
		if l.has_meta("nota_legal"):
			_notas += 1
			_check(l.get_theme_font_size("font_size") <= 15, "%s: la nota «%s» debe ser pequeña" % [paso, l.text])  # 10 pt (hasta ×1,5 con letra grande)
			continue
		_check(false, "%s: rótulo legal dentro de una frase, no como nota al pie: «%s»" % [paso, l.text.left(80)])


func _correr() -> void:
	await RecorridoUI.recorrer(self, _visitar)
	_check(_notas >= 3, "hay notas al pie en la partida (%d)" % _notas)
	if _fallos == 0:
		print("AVISOS LEGALES OK (%d comprobaciones, %d notas al pie)" % [_vistas, _notas])
	quit(1 if _fallos > 0 else 0)
