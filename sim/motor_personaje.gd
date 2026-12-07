class_name MotorPersonaje
extends RefCounted
## Personaje del jugador (sistemas v3, A; dueño, 4-dic-2026: «a′: y que sea mas profundo»). V3-15: `partido.personaje` con biografía por
## 3 etapas cuya combinación es la trayectoria, que propone la habilidad de PR-16 (el jugador puede cambiarla; los bonos nunca se apilan:
## una sola habilidad activa). V3-16: 2 a 3 rasgos con pro y contra (al menos uno con costo); los mods de etapas y rasgos son fracciones
## que se aplican una vez al empezar cada gobierno sobre el valor del indicador, con tope ±tope_mod_indicador por indicador. Estilo de
## liderazgo (base de V3-19): deltas semanales en gobierno; se cambia una vez por gobierno pagando capital (entrada «ext», módulo
## «personaje»). Sin `partido.personaje` (guardados viejos) no hace nada: la UI ve la trayectoria derivada de la habilidad.
## Estado: estado.extra["personaje"] = {aplicado: ciclo, estilo: S, cambio: ciclo}. Cifras en data/leyes.json › personaje.

const INDICADORES := ["aprobacion", "capital", "cohesion", "fiscal"]
const ETAPAS := ["formacion", "oficio", "politica"]

var _ref: WeakRef
var m: MotorTurno:
	get:
		return _ref.get_ref() as MotorTurno


func _init(p_motor: MotorTurno) -> void:
	_ref = weakref(p_motor)


static func habilidad_propuesta(etapas: Dictionary, cfg: Dictionary, cfg_hab: Dictionary) -> String:
	## Habilidad que propone la trayectoria: la que más puntos suman las 3 etapas (empate: el orden de leyes.json › habilidades).
	var mejor := String(cfg_hab["defecto"])
	var max_p := 0
	for h in cfg_hab["opciones"]:
		var p := 0
		for et in ETAPAS:
			var op: Dictionary = cfg["etapas"][et].get(String(etapas.get(et, "")), {})
			p += int(op.get("habilidad", {}).get(h, 0))
		if p > max_p:
			max_p = p
			mejor = String(h)
	return mejor


static func trayectoria_de(habilidad: String, cfg: Dictionary) -> Dictionary:
	## Etapas por defecto de una habilidad (migración de guardados viejos y «personaje rápido»).
	var t: Dictionary = cfg["trayectorias"]
	return (t.get(habilidad, t.values()[0]) as Dictionary).duplicate()


static func validar(pj: Dictionary, cfg: Dictionary) -> Dictionary:
	## ¿Es válido el personaje? {ok} o {ok:false, razon}: etapas conocidas, 2 a 3 rasgos distintos y conocidos, estilo conocido.
	for et in ETAPAS:
		if not cfg["etapas"][et].has(String(pj.get("etapas", {}).get(et, ""))):
			return {"ok": false, "razon": "personaje_etapa"}
	var r: Array = pj.get("rasgos", [])
	var unicos := {}
	for id in r:
		if not cfg["rasgos"].has(String(id)):
			return {"ok": false, "razon": "personaje_rasgo"}
		unicos[String(id)] = true
	if unicos.size() != r.size() or r.size() < int(cfg["rasgos_min"]) or r.size() > int(cfg["rasgos_max"]):
		return {"ok": false, "razon": "personaje_rasgos_cantidad"}
	if not cfg["estilos"].has(String(pj.get("estilo", ""))):
		return {"ok": false, "razon": "personaje_estilo"}
	return {"ok": true}


static func crear(partido: Dictionary, pj: Dictionary, leyes: Dictionary) -> Dictionary:
	## Fija partido.personaje (nombre acortado, etapas, rasgos, estilo) si es válido; la habilidad queda la del partido. {ok} o {ok:false, razon}.
	var cfg: Dictionary = leyes["personaje"]
	var v := validar(pj, cfg)
	if not bool(v["ok"]):
		return v
	partido["personaje"] = {"nombre": MotorCartas.limpiar_nombre(String(pj.get("nombre", "")), int(cfg["largo_nombre_max"])),
		"etapas": (pj["etapas"] as Dictionary).duplicate(), "rasgos": (pj["rasgos"] as Array).duplicate(), "estilo": String(pj["estilo"])}
	return {"ok": true}


static func cambiar_habilidad(partido: Dictionary, nueva: String, cfg_hab: Dictionary) -> void:
	## Cambia la habilidad del partido quitando el bono de la anterior antes de sumar el de la nueva (nunca se apilan).
	var vieja: Dictionary = cfg_hab["opciones"].get(String(partido.get("habilidad", "")), {})
	var ind: Dictionary = partido["indicadores_iniciales"]
	for k in INDICADORES:
		if vieja.has(k):
			ind[k] = float(ind[k]) - float(vieja[k])
	GeneradorPartido.aplicar_habilidad(partido, nueva, String(partido.get("color_emblema", "")), cfg_hab)


static func mods(pj: Dictionary, cfg: Dictionary) -> Dictionary:
	## Suma de mods de etapas y rasgos (pro y contra) por indicador, acotada a ±tope_mod_indicador.
	var tot := {}
	var fuentes: Array = []
	for et in ETAPAS:
		fuentes.append(cfg["etapas"][et].get(String(pj.get("etapas", {}).get(et, "")), {}).get("mods", {}))
	for id in pj.get("rasgos", []):
		var r: Dictionary = cfg["rasgos"].get(String(id), {})
		fuentes.append(r.get("pro", {}))
		fuentes.append(r.get("contra", {}))
	for f in fuentes:
		for k in f:
			tot[k] = float(tot.get(k, 0.0)) + float(f[k])
	var tope := float(cfg["tope_mod_indicador"])
	for k in tot:
		tot[k] = clampf(float(tot[k]), -tope, tope)
	return tot


func _cfg() -> Dictionary:
	return m.catalogo_leyes.get("personaje", {})


func personaje() -> Dictionary:
	## Personaje de la partida; sin uno guardado, el derivado de la habilidad (solo lectura, sin efectos).
	var pj: Dictionary = m.estado.partido.get("personaje", {})
	if not pj.is_empty() or _cfg().is_empty():
		return pj
	var hab := String(m.estado.partido.get("habilidad", m.catalogo_leyes["habilidades"]["defecto"]))
	return {"nombre": "", "etapas": trayectoria_de(hab, _cfg()), "rasgos": [], "estilo": String(_cfg()["estilo_defecto"]), "derivado": true}


func activo() -> bool:
	## ¿La partida tiene personaje propio (con efectos)?
	return not _cfg().is_empty() and not (m.estado.partido.get("personaje", {}) as Dictionary).is_empty()


func _st() -> Dictionary:
	if not m.estado.extra.has("personaje"):
		m.estado.extra["personaje"] = {"aplicado": 0, "estilo": String(m.estado.partido["personaje"]["estilo"]), "cambio": 0}
	return m.estado.extra["personaje"]


func estilo() -> String:
	## Estilo de liderazgo vigente (el elegido o el último cambio).
	return String(_st()["estilo"]) if activo() else String(personaje().get("estilo", ""))


func amanecer() -> void:
	## Gobierno: al empezar cada gobierno aplica los mods de biografía y rasgos; cada semana, los del estilo.
	if not activo() or m.estado.etapa != "gobierno":
		return
	var st := _st()
	var c := _cfg()
	if int(st["aplicado"]) != m.estado.ciclo:
		st["aplicado"] = m.estado.ciclo
		var md := mods(m.estado.partido["personaje"], c)
		for k in md:
			m.fx.sumar_ind(String(k), m.estado.ind(String(k)) * float(md[k]), String(c["texto_motivo"]))
	var sem: Dictionary = c["estilos"][String(st["estilo"])]["semanal"]
	for k in sem:
		m.fx.sumar_ind(String(k), float(sem[k]), String(c["texto_motivo_estilo"]))


func verificar_cambio(nuevo: String) -> Dictionary:
	## ¿Se puede cambiar al estilo `nuevo`? Una vez por gobierno, con capital suficiente.
	if not activo() or m.estado.etapa != "gobierno":
		return {"ok": false, "razon": "personaje_sin_gobierno"}
	if not _cfg()["estilos"].has(nuevo) or nuevo == estilo():
		return {"ok": false, "razon": "personaje_estilo"}
	if int(_st()["cambio"]) == m.estado.ciclo:
		return {"ok": false, "razon": "personaje_estilo_usado"}
	if m.estado.ind("capital") < float(_cfg()["costo_cambio_estilo"]):
		return {"ok": false, "razon": "personaje_sin_capital"}
	return {"ok": true}


func cambiar_estilo(nuevo: String) -> Dictionary:
	## Cambia el estilo de liderazgo pagando capital; se registra como entrada «ext». {ok} o {ok:false, razon} sin cambiar nada.
	var v := verificar_cambio(nuevo)
	if not bool(v["ok"]):
		return v
	m.estado.registrar_entrada("ext", {"modulo": "personaje", "accion": "estilo", "a": nuevo, "b": ""})
	_aplicar_cambio(nuevo)
	return {"ok": true}


func _aplicar_cambio(nuevo: String) -> void:
	var st := _st()
	st["estilo"] = nuevo
	st["cambio"] = m.estado.ciclo
	m.fx.sumar_ind("capital", -float(_cfg()["costo_cambio_estilo"]), String(_cfg()["texto_motivo_estilo"]))
	m.estado.registrar_accion("personaje_estilo", {"estilo": nuevo})


func reproducir(ent: Dictionary) -> void:
	## Replay de un cambio de estilo.
	if String(ent["accion"]) == "estilo" and bool(verificar_cambio(String(ent["a"]))["ok"]):
		_aplicar_cambio(String(ent["a"]))
