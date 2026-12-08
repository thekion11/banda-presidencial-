class_name PruebaCongreso
extends RefCounted
## Ayuda de pruebas (§DR): un resultado de elección parlamentaria calculado con la aprobación regional de la partida, sin votar.


static func simulado(motor: MotorTurno) -> Dictionary:
	var filas: Array = []
	for r in motor.regiones.catalogo:
		filas.append({"id": String(r["id"]), "voto": float(motor.estado.aprobacion_regional.get(r["id"], 45.0))})
	var h: Dictionary = motor.catalogo_leyes["hemiciclo"]
	var afil := int(motor.estado.partido.get("escanos_propios", motor.catalogo_leyes["congreso"]["escanos_propios_defecto"]))
	return EleccionParlamentaria.calcular(filas, EleccionParlamentaria.con_distritos(motor.catalogo_leyes["congreso_electo"], motor.catalogo_leyes), maxi(1, motor.estado.ciclo), afil, int(h["total_senadores"]))
