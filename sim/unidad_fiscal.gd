class_name UnidadFiscal
extends RefCounted
## Unidad fiscal de los sistemas v3 (docs/DISENO_SISTEMAS_V3.md §0; autorizado por el usuario el 4-dic-2026: «si»). El indicador `fiscal` es un
## índice 0-100; para que toda la interfaz lo traduzca igual, un punto equivale a una fracción del PIB y a millones de dólares según
## data/leyes.json › unidad_fiscal (hoy 1 punto ≈ 0,1 % del PIB ≈ US$330 M). Cifras ilustrativas: el texto siempre lleva el rótulo.
## Solo funciones puras sobre el diccionario de leyes: no toca el estado ni el azar.


static func _cfg(leyes: Dictionary) -> Dictionary:
	return leyes["unidad_fiscal"]


static func a_musd(leyes: Dictionary, puntos: float) -> float:
	## Millones de dólares (ilustrativos) que representan `puntos` del índice fiscal.
	return puntos * float(_cfg(leyes)["musd_por_punto"])


static func a_pct_pib(leyes: Dictionary, puntos: float) -> float:
	## Porcentaje del PIB (ilustrativo) que representan `puntos` del índice fiscal.
	return puntos * float(_cfg(leyes)["pib_pct_por_punto"])


static func rotulo(leyes: Dictionary) -> String:
	## Rótulo que acompaña a toda cifra traducida («cifra ilustrativa»).
	return String(_cfg(leyes)["rotulo"])


static func texto(leyes: Dictionary, puntos: float) -> String:
	## «−3 de fiscal ≈ US$990 M (0,3 % del PIB; cifra ilustrativa)», con coma decimal y punto de miles, para la interfaz.
	var musd := roundi(absf(a_musd(leyes, puntos)))
	var miles := str(musd)
	var i := miles.length() - 3
	while i > 0:
		miles = miles.insert(i, ".")
		i -= 3
	var pct := ("%.2f" % absf(a_pct_pib(leyes, puntos))).rstrip("0").rstrip(".").replace(".", ",")
	var signo := "−" if puntos < 0.0 else ("+" if puntos > 0.0 else "")
	var pts := ("%.1f" % absf(puntos)).trim_suffix(".0").replace(".", ",")
	return "%s%s de fiscal ≈ US$%s M (%s %% del PIB; %s)" % [signo, pts, miles, pct, rotulo(leyes)]
