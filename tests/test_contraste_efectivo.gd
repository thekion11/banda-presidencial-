extends SceneTree
## Contraste efectivo (≥ 4,5:1, CLAUDE.md §5) de los textos que se apagan o se dibujan sobre fondos translúcidos:
## la píldora de luna de miel en todas sus intensidades y las cartas ya usadas del baúl de balas de plata.
## Hallazgos A1 y A2 de docs/AUDITORIA_CONTENIDO.md: con `modulate.a` el texto caía bajo 4,5:1 sin que ninguna prueba lo viera.

var _fallos := 0
var _vistas := 0


func _lum(c: Color) -> float:
	var f := func(v: float) -> float: return v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * f.call(c.r) + 0.7152 * f.call(c.g) + 0.0722 * f.call(c.b)


func _contraste(a: Color, b: Color) -> float:
	var la := _lum(a)
	var lb := _lum(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


func _check(c: bool, msg: String) -> void:
	_vistas += 1
	if not c:
		_fallos += 1
		print("FALLO: ", msg)


func _init() -> void:
	# Píldora de luna de miel: texto TINTA sobre un fondo opaco que va de oro (intensidad 1) a gris azulado (0).
	for i in range(0, 21):
		var k := i / 20.0
		var fondo := Tema.TEXTO_SUAVE.lerp(Tema.ORO, k)
		var r := _contraste(Tema.TINTA, fondo)
		_check(r >= 4.5, "píldora de luna de miel con intensidad %.2f: contraste %.2f" % [k, r])
	# Carta usada del baúl: panel al 50 % y toda la tarjeta al 90 % de opacidad, sobre océano o panel.
	for base: Color in [Tema.OCEANO, Tema.PANEL]:
		var tarjeta := base.lerp(Tema.PANEL, 0.5)
		var visto := base.lerp(tarjeta, 0.9)
		for texto: Color in [Tema.TEXTO, Tema.TEXTO_SUAVE]:
			var r2 := _contraste(visto.lerp(texto, 0.9), visto)
			_check(r2 >= 4.5, "carta usada del baúl sobre %s, texto %s: contraste %.2f" % [base.to_html(false), texto.to_html(false), r2])
	if _fallos == 0:
		print("CONTRASTE EFECTIVO OK (%d comprobaciones)" % _vistas)
	quit(1 if _fallos > 0 else 0)
