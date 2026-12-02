class_name ModulosExtra
extends RefCounted
## Sub-motores añadidos después del núcleo (campaña activa y los que vengan): viven aquí para no hacer crecer MotorTurno, que tiene tope de
## líneas. Cada uno guarda una referencia débil al motor y su estado va en estado.extra[<clave>].

var campana: MotorCampana


func _init(p_motor: MotorTurno) -> void:
	campana = MotorCampana.new(p_motor)
