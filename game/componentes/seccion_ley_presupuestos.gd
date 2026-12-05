class_name SeccionLeyPresupuestos
extends RefCounted
## Ley de Presupuestos anual en la pestaña «Fondos» del panel Gabinete (docs/DISENO_SISTEMAS_V3.md §G, paso V3-02; autorizado por el usuario el
## 4-dic-2026). Muestra el plazo del Art. 67 CPR y, mientras está abierto, las 3 orientaciones con su efecto en la unidad fiscal ilustrativa.
## Solo lee y llama a motor.mod.ley_presupuestos (ventana(), opciones(), presentar()).


static func crear(motor: MotorTurno, avisar: Callable, al_cambio: Callable) -> Control:
	var lp := motor.mod.ley_presupuestos
	var leyes := motor.catalogo_leyes
	var v := lp.ventana()
	var col := FilasUI.col(6)
	col.name = "LeyPresupuestos"
	if not bool(v["abierta"]):
		col.add_child(Tema.etiqueta("Ley de Presupuestos", 15, Tema.TEXTO, true))
		col.add_child(Tema.etiqueta("El proyecto se presenta cada año desde la semana del 30 de septiembre, con 60 días para que el Congreso lo despache (Art. 67 CPR).", 11, Tema.TEXTO_SUAVE))
		return FilasUI.tarjeta(col, Tema.PANEL, Color(0, 0, 0, 0))
	var anio := int(v["anio"])
	col.add_child(Tema.etiqueta("Ley de Presupuestos %d" % (anio + 1), 15, Tema.TEXTO, true))
	if bool(v["presentada"]):
		var r := lp.registro(anio)
		var nombre := String(leyes["ley_presupuestos"]["orientaciones"][String(r["orientacion"])]["nombre"])
		col.add_child(Tema.etiqueta("Orientación %s. %s" % [nombre.to_lower(), "Despachada por el Congreso." if bool(r["aprobada"]) else "El Congreso no la despachó: rige el proyecto del Ejecutivo, con costo de capital."], 12, Tema.ORO))
		return FilasUI.tarjeta(col, Tema.PANEL, Color(0, 0, 0, 0))
	col.add_child(Tema.etiqueta("Elige la orientación del gasto del próximo año. Quedan %d semanas de plazo; si el Congreso la rechaza rige igual, pero cuesta capital." % int(v["semanas_restantes"]), 11, Tema.TEXTO_SUAVE))
	for o: Dictionary in lp.opciones():
		var fis := 0.0
		for ef in o["efectos"]:
			if String(ef["ind"]) == "fiscal":
				fis += float(ef["delta"])
		var detalle := "%s\n%s · aprobación probable %s" % [String(o["texto"]), UnidadFiscal.texto(leyes, fis) if fis != 0.0 else "sin cambio fiscal", Tema.pct(minf(float(o["prob_senado"]), float(o["prob_camara"])) * 100.0)]
		var b := Tema.boton("%s\n%s" % [String(o["nombre"]), detalle], Tema.PANEL.lightened(0.08), Tema.TEXTO, 12, 72)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.name = "Orientacion_" + String(o["id"])
		var id := String(o["id"])
		b.pressed.connect(func() -> void:
			var r := lp.presentar(id)
			if not bool(r.get("ok", false)):
				avisar.call(Razones.texto(r))
				return
			avisar.call("Ley de Presupuestos %d: %s." % [int(r["anio"]) + 1, "despachada" if bool(r["aprobada"]) else "rechazada, rige la del Ejecutivo con costo de capital"])
			al_cambio.call())
		col.add_child(b)
	col.add_child(FilasUI.nota(UnidadFiscal.rotulo(leyes).capitalize()))
	return FilasUI.tarjeta(col, Tema.PANEL, Tema.ORO)
