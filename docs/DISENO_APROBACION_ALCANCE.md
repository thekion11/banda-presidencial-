# Diseño: alcance nacional o regional de los efectos de aprobación (30-nov-2026)

**Origen:** el usuario escribió «siento que lo de las cartas de aprobacion no funcionan bien, revisalas, siento que sus efectos algunos deberian ser nacionales y otros regionales, ademas de esos las otras cartas igual deberian tener efectos en aprobaciones» y, a la pregunta de si se descongelaban las cartas, respondió «si, descongela» (cita recibida de «Búsqueda» y de la coordinadora; **pendiente de que el usuario la confirme en esta sesión antes de tocar `data/`**). Alcance: `data/cartas.json` y `data/cartas_curadas.json`; `cartas_reales.json` no se regenera (D18).

## Cómo funciona hoy (leído del código)
Todo efecto de aprobación es `{ind: "aprobacion", delta}` sin alcance. `MotorEfectos.aplicar_efecto` lo aplica con la región que el jugador elige al jugar la carta: sin región, `delta` a todas las regiones (nacional); con región, `delta` completo a esa región y el derrame `campana.derrame_regional` (0,15) a las demás. O sea el alcance depende del toque del jugador, no de la carta. Aprobación media por efecto (cartas y curadas): salud +2,2; vivienda +2,1; social +2,1; seguridad +1,7; educación +1,6; transportes +1,4; obras +1,3; energía +1,1; economía +1,1; medioambiente +0,9; oposición +0,6; política +0,6; estado +0,1; hacienda −0,2.

## Propuesta
1. **Campo** `alcance` en cada efecto de aprobación: `"nacional"` (el mismo delta a todas las regiones, se ignora la región elegida), `"regional"` (a la región elegida con el derrame de siempre; si no se eligió ninguna, a la región ligada a la carta —obra o proyecto con región— y si no hay, a la de menor aprobación). **Sin `alcance` = comportamiento de hoy** (la región elegida decide): así las ~1.700 `cartas_reales` y los guardados no cambian, y el cambio de huella viene solo de las cartas editadas. (Búsqueda proponía «sin alcance = nacional»; mi variante evita alterar `cartas_reales.json`, que no se regenera.)
2. **Quién es regional:** obras, hospitales, liceos, viviendas, transportes y proyectos locales (salud, educación, vivienda, obras, energía local, descentralización). **Nacional:** reformas, impuestos, leyes, seguridad, política, hacienda, estado, oposición, economía general.
3. **Cartas sin aprobación** (política, hacienda, descentralización, oposición): se agrega un efecto pequeño con signo acorde a su tema (p. ej. recorte de gasto −0,5 a −1; diálogo político +0,3 a +0,5; descentralización +0,8 regional). Tamaño por categoría en vez del +2,5 uniforme: nacionales entre ±0,3 y ±1,5; regionales entre ±0,8 y ±3 (la región elegida recibe el delta completo y el resto 0,15 de él).
4. **Motor:** `aplicar_efecto` lee `alcance` (≈ 10 líneas en `sim/motor_efectos.gd`); sin cambios en el guardado ni en `ValidarGuardado`. La obra sigue aplicando su aprobación al inaugurarse, ahora con su alcance.
5. **Datos y validadores:** `cartas.schema.json` acepta `alcance` solo con `ind == aprobacion`; `validate_data.py` exige que toda carta de las categorías tocadas tenga alcance válido. Generador idempotente `tools/ajustar_aprobacion.py` (como `generar_plan.py`).
6. **Balance y oros:** se mide con `test_balance` e `informe_dificultad` (100 partidas por celda, antes y después) para que las tasas de victoria y crisis no salgan de rango; los oros se regeneran con el motivo documentado.
7. **Interfaz (Visual):** la ficha puede decir «Nacional» o «Regional» junto al efecto. **Pruebas (Búsqueda):** `test_cartas_aprobacion` (alcance válido, cobertura por categoría, no dominancia).

## Riesgos
Las cartas regionales rinden poco en la aprobación nacional si se juegan en regiones chicas (la RM pesa 40 %): hay que cuidar que no haya una jugada «siempre mejor»; el balance puede mover algo la dificultad (por eso la medición antes y después).


## Implementación final (30-nov-2026)
Autorizada por el usuario: «si, descongela» (en la sesión de Búsqueda, respuesta a la pregunta de si se descongelaban las cartas de aprobación). Cambios respecto de la propuesta:
- **Generador:** `tools/ajustar_aprobacion.py` (idempotente; `--verificar` falla si algo cambiaría). Edita `cartas.json` y `cartas_curadas.json` (277 efectos con alcance: 180 nacionales y 97 regionales al principio; ver el informe del generador); `cartas_reales.json` no se toca.
- **Rangos:** nacionales ±0,3..±2 (no ±1,5) y regionales ±0,8..±3. Los nacionales ya no se reescalan (factor 1,0): las existentes quedan como estaban, con tope 2.
- **Compañero nacional:** cada efecto regional lleva además un efecto nacional del 75 % de su tamaño (la buena prensa de un proyecto local). Sin él, una carta regional jugada sin elegir región (la región más débil) casi no movía la aprobación nacional y los bots caían en crisis el 57 % de las veces (antes 23 %); con él, `test_balance` queda en verde (codicioso 25 % de crisis).
- **Motor:** `MotorEfectos.aplicar_efecto` lee `alcance`; `Regiones.menor_aprobacion` elige la región de la regional sin región. Sin `alcance`, igual que antes.
- **Validadores:** `data/schemas/cartas.schema.json` (alcance solo con aprobación) y `tools/validar_alcance.py` (rangos y cobertura; lo llama `validate_data.py`).
- **Pruebas:** `tests/test_cartas_aprobacion.gd`; oros regenerados (`tests/oro/huellas.json`, `test_prueba_oro_30_dias`, `test_prueba_oro_completa`); `test_encuestas` suma el ruido regional a su tolerancia y `test_veracidad` mira la primera ley del filtro «En tu mano».
- **Pendiente para Visual:** que la ficha de la carta diga «Nacional» o «Regional» junto al efecto.
