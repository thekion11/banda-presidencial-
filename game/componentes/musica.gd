class_name Musica
extends RefCounted
## Música ambiente (dirección visual v4): una pista en bucle por etapa (campaña, gobierno, oposición) y una de
## tensión durante las votaciones del Congreso. Las pistas se funden entre sí en ~1,5 s con dos reproductores.
## Pistas sintetizadas por tools/audio/generar_musica.py (sin muestras de terceros). Respeta Ajustes › Música y
## Sonido; en headless no hace nada.

const VOLUMEN := -17.0  # dB: debajo de los efectos (-6 dB)
const FUNDIDO := 1.5
const PISTAS := {"campana": "musica_campana", "gobierno": "musica_gobierno", "oposicion": "musica_oposicion", "tension": "musica_tension",
	"eleccion": "musica_eleccion", "fin": "musica_fin"}  # eleccion y fin: ítem 201 (noche electoral y pantalla final)
const REALCE := 2.0  # dB: ítem 64, la banda sonora sube 2 dB en la semana de la elección (sobre el volumen que eligió el usuario)

static var _a: AudioStreamPlayer
static var _b: AudioStreamPlayer
static var _actual: String = ""  # pista que suena
static var _base: String = ""  # pista de la etapa (vuelve aquí al terminar la tensión)
static var _tension: int = 0  # capas de tensión abiertas (votaciones encadenadas)
static var _streams: Dictionary = {}
static var _fundido: Tween  # fundido en curso: se corta si llega otro cambio, para que no peleen dos tweens por el volumen
static var realzada := false  # semana de la elección (ítem 64)
static var atenuada := false  # foco perdido (llamada entrante, cortina de notificaciones): la música baja y vuelve al recuperarlo
const BUS := "Musica"
const ATENUACION := -14.0  # dB sobre el bus de la música mientras la app no tiene el foco


static func iniciar(raiz: Node) -> void:
	if DisplayServer.get_name() == "headless" or (_a != null and is_instance_valid(_a)):
		return
	if AudioServer.get_bus_index(BUS) < 0:  # bus propio: atenuar la música no toca los efectos de sonido
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, BUS)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	for i in range(2):
		var p := AudioStreamPlayer.new()
		p.bus = BUS
		p.volume_db = -80.0
		raiz.add_child(p)
		if i == 0:
			_a = p
		else:
			_b = p


static func pausar(on: bool) -> void:
	## App en segundo plano: la música se detiene en su lugar y sigue desde ahí al volver.
	for p in [_a, _b]:
		if p != null and is_instance_valid(p):
			p.stream_paused = on


static func atenuar(on: bool) -> void:
	## Foco perdido sin pasar a segundo plano (una llamada que se superpone, la cortina de notificaciones, el asistente):
	## la música baja 14 dB en su bus y vuelve al recuperar el foco. Los efectos no cambian.
	atenuada = on
	var i := AudioServer.get_bus_index(BUS)
	if i >= 0:
		var base := AjustesEscritorio.db(AjustesEscritorio.musica) if Disposicion.escritorio else 0.0  # el volumen elegido en Ajustes (Windows)
		AudioServer.set_bus_volume_db(i, base + (ATENUACION if on else 0.0))


static func _activa() -> bool:
	return _a != null and is_instance_valid(_a) and Ajustes.musica and Ajustes.sonido


static func _stream(pista: String) -> AudioStream:
	if not _streams.has(pista):
		var ruta := "res://game/audio/%s.ogg" % String(PISTAS.get(pista, ""))
		var s: AudioStream = load(ruta) if ResourceLoader.exists(ruta) else null
		if s is AudioStreamOggVorbis:
			(s as AudioStreamOggVorbis).loop = true
		_streams[pista] = s
	return _streams[pista]


static func etapa(nombre: String, semana_eleccion: bool = false) -> void:
	## Pista de la etapa: «campana», «gobierno», «oposicion», «eleccion» o «fin» (cualquier otra, gobierno).
	## semana_eleccion (ítem 64): la pista suena REALCE dB más alta mientras dure esa semana.
	_base = nombre if PISTAS.has(nombre) and nombre != "tension" else "gobierno"
	realce(semana_eleccion)
	if _tension == 0:
		_poner(_base)


static func es_semana_eleccion(estado: EstadoSimulacion, semanas_campana: int) -> bool:
	## La última semana de campaña (o de la segunda vuelta) y el paso a las urnas que le sigue (EstadoSimulacion.eleccion_pendiente).
	return estado.etapa == "campana" and estado.turno_actual >= semanas_campana + (estado.semanas_balotaje if estado.ronda_electoral == 2 else 0)


static func volumen() -> float:
	return VOLUMEN + (REALCE if realzada else 0.0)


static func realce(on: bool) -> void:
	## Sube o baja la pista en curso REALCE dB en 1 s. No toca el bus: el volumen de Ajustes y la atenuación sin foco siguen igual.
	if on == realzada:
		return
	realzada = on
	if _actual == "" or not _activa():
		return
	for p in [_a, _b]:
		if p.playing and p.volume_db > -30.0:  # solo la que suena (la que sale en un fundido va hacia -60)
			p.create_tween().tween_property(p, "volume_db", volumen(), 1.0).set_trans(Tween.TRANS_SINE)


static func tension(on: bool) -> void:
	## Votación en pantalla: la pista se funde a la de tensión y vuelve a la de la etapa al cerrarse.
	_tension = maxi(0, _tension + (1 if on else -1))
	_poner("tension" if _tension > 0 else _base)


static func al_cambiar_ajuste() -> void:
	if not _activa():
		_detener()
		return
	var p := _actual
	_actual = ""
	_poner(p if p != "" else _base)


static func _poner(pista: String) -> void:
	if not _activa() or pista == "" or pista == _actual:
		return
	var s := _stream(pista)
	if s == null:
		return
	_actual = pista
	var sale := _a if _a.playing else _b
	var entra := _b if sale == _a else _a
	entra.stream = s
	if _fundido != null and _fundido.is_valid():
		_fundido.kill()
	entra.volume_db = -40.0
	entra.play()
	var tw := entra.create_tween().set_parallel(true)
	_fundido = tw
	tw.tween_property(entra, "volume_db", volumen(), FUNDIDO).set_trans(Tween.TRANS_SINE)
	if sale.playing and sale != entra:
		tw.tween_property(sale, "volume_db", -60.0, FUNDIDO).set_trans(Tween.TRANS_SINE)
		tw.chain().tween_callback(sale.stop)


static func _detener() -> void:
	_actual = ""
	for p in [_a, _b]:
		if p != null and is_instance_valid(p):
			p.stop()
