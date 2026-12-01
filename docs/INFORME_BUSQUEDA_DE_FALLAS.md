# Informe de la búsqueda continua de fallas (27-nov al 1-dic-2026)

Registro de cierre de la sesión «Búsqueda de fallas» (tests, fuzz, mutación y vigilancia de la CI). Todo lo de esta lista está fusionado en `main` (PR #8, #18, #21, #22, #25 y #26) salvo lo marcado «abierto».

## Qué se agregó
- **Fuzz y pruebas** (en `tests/`, casi todo en el CI con `fz`, que falla ante cualquier `SCRIPT ERROR`): `fuzz_carrera`, `fuzz_instantanea`, `fuzz_propiedades`, `fuzz_flujo_ui`, `fuzz_congreso`, `fuzz_calendario`, `fuzz_guardado`, `fuzz_obras`, `fuzz_coalicion`, `fuzz_ultima_config`, `fuzz_semillas_extremas`, `fuzz_mono`, `fuzz_toque_real`, `fuzz_plan_cartas`, `fuzz_zoom_mapa`, `fuzz_voto_regional`, `fuzz_ahorro`, `fuzz_tablero_gabinete`, `fuzz_agenda`, `fuzz_congreso_ui`, `fuzz_balas_presupuesto`, `fuzz_ruido_eleccion`, `fuzz_transicion`, `fuzz_carga_mixta`, `fuzz_partida_completa` (3 dificultades × 3 afiliaciones × ruido regional 0 y 6), `fuzz_piso_luna`, `fuzz_ui_total` (letra ×1,5 y 360×640, con saltos a pantallas profundas, soft-lock y nodos huérfanos), `fuzz_intermedias` y `fuzz_partido_antiguo`.
- **Pruebas dirigidas:** `test_guardados_antiguos` (fixtures v2, v3 y v4 y versión futura, 0 o negativa), `test_balas_bordes`, `test_voto_regional_bordes`, `test_cartas_aprobacion`, `test_instantanea_gemelos`, `test_agenda_limites`, `test_umbrales_exactos` y otras de bordes y estados raros.
- **Mutación** (`tools/mutacion/`, `matar.py`): mutantes de balas y presupuesto (`BA*`), de la elección con población (`VR*`) y del piso y la luna de miel (`PL*`). Cada prueba nueva se validó matando sus mutantes; solo quedaron vivos dos equivalentes de `VotoRegional`.
- **CI:** control de `SCRIPT ERROR` en todos los fuzz, límite por prueba de 480 s y `timeout-minutes` del job de 30 a 45 (la corrida verde de `d4c4ae5` tardó 25,4 min).

## Hallazgos que cambiaron el juego o su base
| Hallazgo | Dueño | Estado |
|---|---|---|
| La instantánea (carga rápida de «Continuar») dejaba la memoria del director de eventos distinta de la partida en vivo: el sorteo de eventos divergía tras cargar. | Núcleo | Corregido (`Instantanea` guarda la memoria; VERSION 2) |
| `ValidarGuardado` aceptaba versiones 0 o negativas. | Núcleo | Corregido |
| `mapa_zoom.gd:91`: el temporizador del pellizco llamaba a un callable de un mapa ya liberado (SCRIPT ERROR). | Visual | Corregido (27d7eae) |
| Efecto de aprobación de las cartas sin alcance y 12–47 % de algunas categorías sin aprobación: el diagnóstico llevó a la ampliación §CA (alcance nacional o regional). | Núcleo | Implementado |
| `fuzz_acciones` abortaba la acción de agenda en silencio (error de tipo) y el CI no lo notaba. | Leyes | Corregido; el CI ahora falla ante SCRIPT ERROR |
| `test_ciclo_vida`, botón Atrás, redimensionado del zoom, cabecera vieja de Congreso, cuelgues de `validate_data`. | varios | Corregidos |
| `test_rendimiento`: el turno medio ronda 1,0 ms en la máquina de las sesiones (0,79 ms en la CI). Se pasó a la mediana de 3 repeticiones (§CD). | Búsqueda | Hecho; ver nota |

## Medidas útiles
- Crisis con el piso ideológico: sin caídas permanentes (racha máxima del contador 2; la caída ocurre en 3); 0,1–4,1 % de las semanas en crisis (`tests/analisis_piso_crisis.gd`).
- Balance con el alcance de aprobación: sin un efecto nacional compañero en cada carta regional, los bots caían en crisis el 57 % de las veces (antes 23 %).
- Carga e instantánea: 800+ recargas por reproducción, por instantánea y por instantánea inválida, idénticas al motor en vivo.

## Abierto o por saber
- La CI de `main` se cancela a sí misma cuando entran commits seguidos (grupo `ci-<ref>`, `cancel-in-progress`): un verde completo exige una pausa de pushes. Hubo verdes en `d4c4ae5` y `8de55dd`.
- `test_rendimiento` es sensible a la máquina: la mediana de 3 no lo estabiliza bajo 1,0 ms en local. Si molesta, las salidas son otra estadística o subir el umbral (decisión del usuario).
- Los botones «Equilibrado», «Máxima eficacia» y «Deshacer» del relleno del gabinete están activos pero no hacen nada con el gabinete completo (UX de baja prioridad, no reportado a Visual).
- La cita «si. la mediana 3» de §CD llegó por la coordinadora, no directamente al agente que la implementó.

## Cómo repetir
`tools/run_all_tests.sh` corre todo lo del CI. Los fuzz aceptan semilla y tamaño por argumento (ver su cabecera); las pruebas de mutación: `python3 tools/mutacion/matar.py "<prueba -- args>" <ID>...`.
