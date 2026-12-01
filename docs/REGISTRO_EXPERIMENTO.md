# Registro del experimento — 26-nov a 1-dic-2026

Bitácora de cierre escrita por la sesión «Leyes + ahorro». **Cada hash de esta página se verificó contra `origin/main` (58860ba) con `git merge-base --is-ancestor`.** Las citas del usuario son las literales que quedaron escritas en `CLAUDE.md` §2 y en `docs/DECISIONES.md`; no se parafrasean. Los mensajes del usuario llegaron a las sesiones indicadas; **la sesión de origen solo se anota cuando consta en el repositorio o en los mensajes entre sesiones** (si no consta, dice «vía la coordinadora»). Lo que no pude verificar se marca «sin verificar».

Volumen en `main` (commits por día de calendario, incluidos merges): 26-nov 285, 27-nov 279, 30-nov 140, 1-dic 3.

## 1. Pedidos del usuario → PR o commit → prueba

| Fecha | Pedido (cita literal cuando existe) | Implementación (commit / PR) | Prueba que lo cubre |
|---|---|---|---|
| 24-nov | Pantalla de afiliación (partido propio, independiente o uno de 15 partidos) y dificultad: PR-01 | `CLAUDE.md` §2; presets en `data/leyes.json` | `test_afiliacion`, `test_dificultad` |
| 25-nov | Test rápido de 3 preguntas (D19, confirmada el 27-nov) | 1619c07 | `test_afiliacion` |
| 27-nov | Plan Estratégico del usuario convertido en cartas (D20) | diseño 71f00f6, cartas 27ced2a | `test_plan_cartas` |
| 27-nov | «Los movimientos deben poder guardar si no los use … la parte de movimiento de arriba solo debe marcar los movimientos disponibles no lo de 5/5 ya qué se pueden acumular» (tope 10) | ed36340 (`DECISIONES.md` §BL) | `test_movimientos`, `test_guardado`, `test_balance` (techo de crisis) |
| 27-nov | «Falta poder solicitar que se presenten leyes desdé mi gobierno» | 8a80b1c; cupo 6e4d86d; fuzz 39e5c98 (§BM) | `test_agenda_legislativa`, `test_agenda_combinada`, `test_agenda_limites`, `fuzz_acciones` |
| 27-nov | «falta poder usar las balas de plata, poder darle presupuesto extra a los ministros para qué hagan sus proyectos con prioridad en nuestras propuestas pero tienen autonomía» | PR #11, merge df36780 (§BO y §BP) | `test_balas_plata`, `test_balas_bordes`, `test_presupuesto_ministerial` |
| 27-nov | «Las elecciones deben tomar en cuenta la población» | §BS (voto por región ponderado por habitantes) | `test_voto_regional`, `test_voto_regional_bordes` |
| 27-nov | «la elección del gabinete es después de las elecciones» | §BT | `test_transicion_gabinete`, `test_gabinete` |
| 27-nov | «descongela la fila data/leyes.json › campana.ruido_eleccion_regional y ponla en 6» | fb7d490 y 895c8ed (§BV) | `test_voto_regional`, oros regenerados |
| 27-nov | «El mapa del país debe agrandarse un poco para ver todas las regiones, además de poder hacerle zoom, la elección del personal del gabinete no es tan entretenida además de qué es solo un formulario, es poco atractivo» | §BK (presentación en `game/`) | `test_mapa_zoom`, `test_gabinete_ficha` |
| 27-nov | «Y los nombres de los políticos reales si se pueden usar , sus caras solo pueden ser una recreación solamente» | §BN (alias de ministros) | `test_alias` |
| 27-nov | «Falta el llamado piso ideológico, y el periodo de luna de miel» | PR #10, merge 4ef6831 (§BW) | `test_piso_ideologico`, `test_luna_de_miel` |
| 30-nov | «siento que lo de las cartas de aprobacion no funcionan bien, revisalas, siento que sus efectos algunos deberian ser nacionales y otros regionales, ademas de esos las otras cartas igual deberian tener efectos en aprobaciones» y «si descongela las cartas» | f2880c8, f26477a (§CA) | `test_alcance_aprobacion`, `test_cartas_aprobacion` |
| 30-nov | «descongela sectra» (D25) | af111eb | `test_sectra` |
| 30-nov | «haz las 4 y las eleciones a miedo tiempo en base al servel» (PR-19) | diseño 5dac85f; motor 44f743f (incluye las 5 fuentes Servel en `data/fuentes.json`); corrección de la segunda votación c24825c; pantalla 2f57c7e (§CB) | `test_intermedias`, `test_intermedias_ui`, `fuzz_acciones` |
| 30-nov | «1 y 2 si»: efecto pequeño (±2 nacional, ±4 regional) y sin «apoyar candidaturas» | mismo PR-19 | `test_intermedias` (topes) |
| 30-nov | «considera que la aprobacion positiva puede aportar a mejorar la situacion o salir bien las eleciones de medio año» | 1d0a1b9 | `test_intermedias` (más aprobación → más voto) |
| 30-nov | «descongela afiliacion, fusiona» (independiente 1,5; existente +1,0) | e8f2459 (§CC) | `test_afiliacion`, matriz de 150 partidas por celda |
| 30-nov | «las decisiones acepto tus recomendaciones menos la de d25» | c2c34b6: 3 cartas del plan a quórum calificado y frase y bio de los 75 candidatos (§BY y §BZ) | `test_plan_cartas`, oros |
| 1-dic | «pr26 fusiona, registra todo lo que lleves y vamos cerrando» | PR #26, merge 58860ba; este registro | — |

Arreglos que pidió la coordinadora o encontró la revisión, no el usuario: instantánea con la memoria del director (980ca82, hallazgo de «Búsqueda»), mensaje propio de la bala de urgencia (3e75574), fuga de memoria de las partidas (`MotorTurno.cerrar()`, 380341b, `test_cerrar_motor`) y mediana de 3 repeticiones en `test_rendimiento` (§CD).

## 2. Autorizaciones del usuario (dónde constan)
- **Ampliaciones de alcance y filas descongeladas de `data/`:** todas están en `CLAUDE.md` §2 con su cita y su commit; cada una descongela solo la fila que dice (ahorro, agenda, balas y presupuesto, ruido regional, piso y luna de miel, intermedias, alcance de la aprobación de las cartas, SECTRA, afiliación).
- **Sesiones por las que llegaron** (según el encabezado de cada sección de `DECISIONES.md` y los mensajes entre sesiones): «mensaje directo al núcleo» el 27-nov (§BJ); «vía la coordinadora» (población §BS, gabinete tras la elección §BT, piso y luna §BW, mapa y gabinete §BK, D1 y piso 20 % de `DECISIONES_PENDIENTES.md`); «autorización directa del usuario» (ruido regional §BV, alcance de la aprobación y SECTRA §CA, afiliaciones §CC); «dicha a Visual» el 30-nov para PR-19 y la aprobación positiva (según la coordinadora); el resto de las decisiones del 30-nov (§BY) las aplicó la sesión Núcleo (c2c34b6 lleva su identificador de sesión). Ahorro, agenda legislativa, balas y presupuesto: «petición del usuario» sin sesión anotada. **Sin verificar:** la sesión exacta de las citas anteriores al 27-nov.
- **Piso nacional de aprobación:** «si funciona, pudiendo romperse» a 20 %; con vuelta a 5 % si rompe el balance (no rompió: ver §4). Decisión D1: mantener las 208 semanas (9bb5d79 la registra).

## 3. Reglas de trabajo acordadas
- Una tarea pequeña por vez, con su prueba; commits pequeños; un PR por tarea (`CLAUDE.md` §6).
- **Merges a `main` y PR solo por orden del usuario** («pr26 fusiona» fue esa orden para el #26).
- **Pushes a `main` en lotes**, como máximo uno cada ~30 minutos por sesión, salvo orden directa del usuario o arreglo urgente; antes de empujar, suite local completa (`tools/run_all_tests.sh`) y `git fetch` + merge de `origin/main`. Pausa general de push de 20 minutos el 30-nov hasta las 21:55 UTC para que la CI terminara.
- Nunca force-push; nada de secretos en el repositorio.
- **`data/` congelado desde la prueba cerrada (D17)**: cualquier cambio altera la huella y descarta los guardados de los testers; solo cambia con autorización del usuario y la cita queda en `CLAUDE.md` §2.
- Ningún número de balance en `sim/` (`check_constantes.py`); ≤ 450 líneas por archivo y `estado_simulacion.gd` y `motor_turno.gd` bajo 220 (`check_limits.py`).
- **No se ensanchan techos de balance** para que una prueba pase: se informan los números y decide el usuario.
- Cuando cambia el comportamiento, los oros se regeneran con motivo en el commit y en `DECISIONES.md`.
- Procesos largos con `setsid nohup`; reporte a la coordinadora cada 2–3 pasos; una sesión avisa a la dueña de cada carpeta que toca (`game/` Visual, `sim/` y `data/` Núcleo, `tests/fuzz` Búsqueda).

## 4. Mediciones
- **CI de `main`:** una corrida completa tarda ≈ 20–35 minutos y cada push cancela la anterior (medición de la coordinadora); por eso la regla de lotes. La suite local completa (`tools/run_all_tests.sh`) tarda ≈ 25–45 minutos en la máquina de las sesiones (según la carga); el turno medio de `test_rendimiento` sale 0,97–1,05 ms localmente y 0,79 ms en la CI de GitHub (§CD).
- **Balance (150 partidas por celda, 3 afiliaciones × 3 dificultades × 4 bots, sobre `main` con intermedias y afiliaciones ajustadas):** elecciones ganadas por el «codicioso»: fácil 100 % en las tres afiliaciones, normal 96 / 99 / 100 %, difícil 51 / 67 / 67 % (propio / independiente / existente; banda de difícil 30–75 %). Crisis entre electos: «codicioso» 9–21 % (techo 26 %), «humano» 7–12 %, «estratega» 8–12 %, «completo» 0 %. Piso 20 % y luna de miel: no rompieron el balance.
- **Fuga de memoria:** sin `cerrar()`, 25 partidas de 4 semanas dejaban 925 objetos y 13,7 MB; con `cerrar()`, 0 (`tests/test_cerrar_motor.gd`). Cuatro procesos de 150 partidas llegaron a ≈ 6 GB antes del arreglo.
- **Ritmo real (dato de un teléfono):** 9 semanas en 20 minutos ≈ 2,2 min por semana; un mandato de 208 semanas ≈ 7,6 h (D26).

## 5. Decisiones resueltas
| Decisión | Resolución |
|---|---|
| D1 y D26 (duración) | Se mantienen las 208 semanas |
| Opción A (avisos automáticos y saltar semanas) | **No se implementa** («dejalo»); el plan queda en `PLAN_PRUEBAS_OPCION_A.md` |
| Dificultad difícil | No se toca |
| Afiliaciones | independiente 1,5 y existente +1,0 (e8f2459, §CC) |
| Piso nacional | 20 % (PR #10); la vuelta a 5 % no hizo falta |
| `test_rendimiento` | Mediana de 3 repeticiones (§CD) |
| D21 (reformas 4/7 del plan) | Se dejan como están y se decide con partidas de personas |
| D22 | Textos del gabinete sí (c2c34b6); retratos solo cuando se resuelvan las licencias |
| D24 | Esperar a la prueba cerrada |
| D25 | Autorizada («descongela sectra», af111eb) |
| D27 | Quórum calificado para 3 cartas del plan (c2c34b6) |

## 6. Decisiones abiertas
**El usuario dejó D28, D29 y «propio +0,5» como «pendiente a revisar por el usuario» (1-dic): no se aplica nada.**
- **D28 — pendiente a revisar por el usuario:** las 5 fuentes de Servel ya están en `data/fuentes.json` (entraron con el motor de las intermedias, 44f743f; la de 2028 con `verificado_contra_texto: false`). *Recomendación:* dejarlas como están y marcarla cerrada.
- **D29 — pendiente a revisar por el usuario:** verificar contra el texto oficial las 4 fuentes que sostienen reglas (`cpr_chile_2026`, `ley_18603_partidos`, `ley_19039_marcas`, `servel_elecciones_2025_zip`); BCN bloquea el acceso desde las sesiones. *Recomendación:* verificar las 4 antes de la prueba cerrada ampliada y rotular la regla como aproximada mientras tanto.
- **«Propio +0,5» — pendiente a revisar por el usuario:** fundar partido queda ≈ 16 puntos bajo las otras afiliaciones en difícil. No se aplica. *Recomendación:* dejarlo así hasta tener datos de personas (fundar partido es la vía de más libertad ideológica).
- **Retratos del gabinete** (D22, licencias del arte) y **Congreso por geografía** (D24, tras la prueba cerrada).
- **Pruebas con jugadores reales:** todo el balance se midió con bots.
- **Segundo mandato de las intermedias:** el motor solo tiene el primer mandato (ciclo 1); la fila de 2032 se agrega a `leyes.json › intermedias › elecciones` cuando se defina el reloj del segundo mandato.
- **«Ejecución regional» de las intermedias:** hoy es riesgo de ejecución nacional (tope ±2); las obras no tienen modificador por región.
