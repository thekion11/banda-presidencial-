class_name MotorRecompensa
extends RefCounted
## Recompensa voluntaria por ver un video (D30, docs/DECISIONES.md §CK): un pequeño empujón de aprobación nacional, con tope por semana y por periodo.
## El motor no sabe de anuncios: la interfaz llama a `cobrar()` solo cuando el proveedor confirma que el video se vio entero. Queda en el guardado
## como una entrada más, así que la partida se reproduce igual. Cifras en data/leyes.json › recompensa_video (apagada mientras `activo` sea false).
## Estado: estado.recompensas = {ciclo, etapa, total, turno, en_turno}.

var _ref: WeakRef  # referencia débil: evita el ciclo RefCounted motor <-> módulo
var m: MotorTurno:
	get:
		return _ref.get_ref() as MotorTurno


func _init(p_motor: MotorTurno) -> void:
	_ref = weakref(p_motor)


func _cfg() -> Dictionary:
	return m.catalogo_leyes["recompensa_video"]


func activa() -> bool:
	## ¿Está encendida la recompensa en los datos? Con `activo` en false la interfaz no la ofrece y `cobrar` la rechaza.
	return bool(_cfg()["activo"])


func usadas_periodo() -> int:
	## Recompensas cobradas en el periodo actual (campaña o gobierno de este ciclo).
	var r: Dictionary = m.estado.recompensas
	return int(r.get("total", 0)) if int(r.get("ciclo", -1)) == m.estado.ciclo and String(r.get("etapa", "")) == m.estado.etapa else 0


func usadas_semana() -> int:
	## Recompensas cobradas en la semana en curso.
	return int(m.estado.recompensas.get("en_turno", 0)) if usadas_periodo() > 0 and int(m.estado.recompensas.get("turno", -1)) == m.estado.turno_actual else 0


func tope_periodo() -> int:
	## Tope de recompensas del periodo actual (0 si la etapa no las admite).
	return int((_cfg()["max_por_periodo"] as Dictionary).get(m.estado.etapa, 0))


func estado() -> Dictionary:
	## Para la interfaz (solo lectura): {activa, delta, restantes_semana, restantes_periodo, ok, razon}; `ok` dice si hoy se puede cobrar una.
	var v := verificar()
	return {"activa": activa(), "delta": float(_cfg()["delta_aprobacion"]), "restantes_semana": maxi(0, int(_cfg()["max_por_semana"]) - usadas_semana()),
			"restantes_periodo": maxi(0, tope_periodo() - usadas_periodo()), "ok": bool(v["ok"]), "razon": String(v.get("razon", ""))}


func verificar() -> Dictionary:
	## Comprueba sin cambiar nada si se puede cobrar una recompensa ahora; {ok} o {ok:false, razon}.
	if not activa():
		return {"ok": false, "razon": "recompensa_apagada"}
	if tope_periodo() <= 0:
		return {"ok": false, "razon": "recompensa_fuera_de_etapa"}
	if usadas_semana() >= int(_cfg()["max_por_semana"]):
		return {"ok": false, "razon": "recompensa_tope_semana"}
	if usadas_periodo() >= tope_periodo():
		return {"ok": false, "razon": "recompensa_tope_periodo"}
	return {"ok": true}


func cobrar() -> Dictionary:
	## Aplica la recompensa (aprobación nacional) y la registra en el guardado; {ok, delta} o {ok:false, razon} sin cambiar nada.
	var v := verificar()
	if not bool(v["ok"]):
		return v
	var e := m.estado
	var antes := e.ind("aprobacion")
	e.recompensas = {"ciclo": e.ciclo, "etapa": e.etapa, "total": usadas_periodo() + 1, "turno": e.turno_actual, "en_turno": usadas_semana() + 1}
	e.registrar_entrada("recompensa", {})
	m.fx.aplicar_efecto({"ind": "aprobacion", "delta": float(_cfg()["delta_aprobacion"])}, 1.0, "")
	e.registrar_accion("recompensa_video", {"total": int(e.recompensas["total"])})
	return {"ok": true, "delta": e.ind("aprobacion") - antes}
