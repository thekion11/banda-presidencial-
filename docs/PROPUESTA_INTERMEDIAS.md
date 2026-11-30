# Propuesta (1 página): elecciones intermedias municipales y regionales (PR-19) — 30-nov-2026

**Fuente de la autorización:** pedido literal del usuario, relayado por la coordinadora (30-nov-2026): «haz las 4 y las eleciones a miedo tiempo en base al servel». **Estado: propuesta; no hay código ni `data/` tocados.** Las fechas, los cargos y los resultados 2024 por región los entrega Visual en `docs/` (no los invento aquí). *Pendiente:* la línea de «AMPLIACIÓN AUTORIZADA» en `CLAUDE.md` §2 (texto sugerido abajo; que la escriba Núcleo).

## Qué es
Una **elección de mitad de mandato** (municipal y regional, oct-2028, ≈ semana 137 del gobierno según `calendario.fecha_inicio_mandato` = 2026-03-11 y `dias_por_turno`; el turno se **calcula** desde la fecha de `leyes.json › intermedias`, nunca fijo). Se resuelve **sola**, sin acción del jugador: ni cartas ni pantallas de decisión nuevas (la pantalla de resultados la diseña Visual). Cargos: alcaldías y concejos, gobernadores y consejeros regionales (segunda vuelta de gobernador si nadie pasa el 40 %, según Servel; Visual confirma).

## Motor (archivos nuevos; `motor_turno.gd` 211 y `estado_simulacion.gd` 214 casi al tope)
- `sim/motor_intermedias.gd` (RefCounted): `debe_correr(motor)`, `resolver(motor)` y `ultima()` (solo lectura para la UI). Se engancha con **una línea** en el cierre de turno vía una lista de «hitos del calendario» ya existente o un único `call` (a confirmar; si no cabe en 220 líneas se sube el gancho a `partida.gd`).
- **Resultado por región:** reutiliza `VotoRegional` (aprobación regional + choque nacional de la semana + ruido regional determinista de la semilla) y lo compara con la **base Servel 2024 de la región** (dato de Visual, `data/leyes.json › intermedias.base_region`, ilustrativo y rotulado). Salida por región: `{voto, gana_oficialismo, alcaldias_ganadas_pct}` y un total nacional.
- **Estado:** `estado.intermedias` (diccionario; vacío antes de la fecha); entra en `resumen_estado` **solo si ya ocurrió** (igual que `agenda`): las partidas anteriores a la semana 137 no cambian su huella.

## Efectos propuestos (todo en `data/leyes.json › intermedias`, valores iniciales conservadores)
1. **Aprobación regional:** `delta_region = ±efecto_max_region × (voto_region − base_region)/escala`, tope ±4 puntos, por región; la nacional cambia sola (es el promedio ponderado por población), ≈ ±2.
2. **Coalición:** satisfacción de los partidos de tu coalición ±3 y cohesión ±2 según el resultado nacional (ganar fortalece al oficialismo; perder lo tensiona).
3. **Congreso: ninguno** (las intermedias no eligen parlamentarios; el Congreso se renueva en la elección parlamentaria, que el motor ya trata aparte). Se puede añadir después un efecto leve en «capital político».
4. **Luna de miel / piso ideológico:** sin cambios; el piso nacional (20 %) sigue acotando la caída, así que una derrota intermedia no puede por sí sola gatillar crisis.

## Guardado y pruebas
- **Sin entrada nueva del jugador → `ValidarGuardado.ENTRADAS` y `VERSION` (hoy 4) no cambian.** Solo cambia la huella de las partidas que pasan la semana 137 → **oros regenerados con motivo** (`DECISIONES.md`). Aviso: como toda fila nueva de `data/`, descarta los guardados de los testers que ya pasaron esa semana (aún ninguno llega; hoy van en la semana 9).
- Pruebas: `tests/test_intermedias.gd` (turno calculado desde la fecha; determinista; una fila por región; suma de pesos; no corre antes ni dos veces; efectos dentro de tope), replay idéntico a 52/137/208 semanas, `fuzz_acciones` sin errores, `test_balance` re-medido (n=60, tres dificultades): **criterio:** la crisis del `codicioso` sigue < 0,26 y los electos no cambian (la elección es posterior a la presidencial); límites de línea y `check_constantes`.

## Decisiones para el usuario
(a) ¿Efecto en aprobación + coalición como arriba, o solo informativo (sin efectos)? Recomiendo **con efecto pequeño** (±2 nacional): una elección sin consecuencias se siente vacía y el piso evita que rompa el balance. (b) ¿Se puede **influir** (p. ej. gastar movimientos «apoyando candidaturas» las semanas previas)? Sería mecánica nueva; recomiendo **no** en la primera versión.

**Texto sugerido para `CLAUDE.md` §2:** «AMPLIACIÓN AUTORIZADA POR EL USUARIO (30-nov-2026, PR-19, `docs/PROPUESTA_INTERMEDIAS.md`): elecciones municipales y regionales de mitad de mandato (oct-2028, base Servel), resueltas por el motor (`sim/motor_intermedias.gd`, `leyes.json › intermedias`) con efecto en aprobación regional y coalición; sin cartas ni mecánicas nuevas del jugador. Cita: «las eleciones a miedo tiempo en base al servel».»
