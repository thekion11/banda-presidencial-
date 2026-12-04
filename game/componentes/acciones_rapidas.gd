class_name AccionesRapidas
extends RefCounted
## Atajos pedidos por el usuario el 4-dic-2026 (docs/DECISIONES.md §DF): cambiar la carta elegida, ir desde una promesa a su carta
## y el control de impuestos de la pestaña «Fondos». Solo llaman al motor (sim/motor_ajustes.gd); todo queda en el guardado.


static func cambiar_carta(d: Node) -> void:
	## Cambia la carta elegida en la pantalla del día por otra del mazo.
	var r: Dictionary = d.motor.mod.ajustes.cambiar_carta(int(d._sel))
	if not bool(r["ok"]):
		d._avisar(Razones.texto(r))
		return
	Feedback.sonar("toque")
	d._mano_tocada = false
	d._avisar("Cambiaste «%s». Te quedan %d cambios esta semana." % [r["sale"], d.motor.mod.ajustes.cambios_restantes()])
	d.accion_hecha.emit()
	d._refrescar()


static func ir_a_promesa(d: Node, carta_id: String) -> void:
	## Desde una promesa de campaña: si su carta está en la mano, vuelve al mapa con ella elegida; si es una ley, abre la agenda en ella;
	## si no, explica cómo traerla (cambiar cartas o esperar a que salga del mazo).
	var mano: Array = d.motor.estado.mano
	for i in mano.size():
		if String(mano[i]["id"]) == carta_id:
			d._abrir_panel("mapa")
			d._sel = i
			d._mano_tocada = true
			d._pintar_mano()
			d._actualizar_botones()
			d._avisar("Tu promesa está en la mano: deslízala hacia arriba o tócala otra vez para cumplirla.")
			return
	var carta: Dictionary = d.motor._cartas_por_id.get(carta_id, {})
	if not carta.is_empty() and carta["requisitos"]["ley"] != null and d.motor.estado.etapa == "gobierno":
		d._abrir_panel("congreso")
		d._avisar("Tu promesa es una ley: preséntala desde la agenda legislativa de esta pestaña.")
		return
	d._abrir_panel("mapa")
	d._avisar("Esa carta no está en tu mano: usa «Cambiar» para sacar cartas nuevas del mazo hasta que salga.")


static func panel_impuestos(motor: MotorTurno, avisar: Callable, al_cambiar: Callable) -> Control:
	## Fila «Impuestos»: nivel actual y botones Bajar / Subir con su efecto.
	var aj: MotorAjustes = motor.mod.ajustes
	var cfg: Dictionary = motor.catalogo_leyes.get("ajustes_rapidos", {}).get("impuestos", {})
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 6)
	if cfg.is_empty() or motor.estado.etapa != "gobierno":
		return caja
	var n := aj.nivel_impuestos()
	caja.add_child(Tema.etiqueta("Impuestos", 15, Tema.TEXTO, true))
	var espera := aj.semanas_para_tributaria()
	var nivel := "de partida" if n == 0 else ("%+d tramo%s" % [n, "" if absi(n) == 1 else "s"])
	caja.add_child(Tema.etiqueta("Nivel %s (de -%d a +%d). Cada cambio: %d movimiento y %s de capital.%s" % [nivel, int(cfg["nivel_max"]), int(cfg["nivel_max"]),
			int(cfg["costo_movimientos"]), Tema.dec(float(cfg["costo_capital"])), (" Próximo cambio en %d semanas." % espera) if espera > 0 else ""], 11, Tema.TEXTO_SUAVE, false, 600))
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	for par in [[-1, "Bajar impuestos", "bajar"], [1, "Subir impuestos", "subir"]]:
		var efectos: Array = cfg[par[2]]
		var txt: Array[String] = []
		for ef in efectos:
			txt.append("%s %s" % [String(ef["ind"]).capitalize(), Tema.signo(float(ef["delta"]))])
		var b := Tema.boton("%s\n%s" % [par[1], ", ".join(txt)], Tema.PANEL.lightened(0.1), Tema.TEXTO, 12, 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = not bool(aj.verificar_impuestos(int(par[0]))["ok"])
		b.pressed.connect(func() -> void:
			var r := aj.mover_impuestos(int(par[0]))
			avisar.call(("Impuestos: nivel %+d." % int(r["nivel"])) if bool(r["ok"]) else Razones.texto(r))
			al_cambiar.call())
		fila.add_child(b)
	caja.add_child(fila)
	return caja
