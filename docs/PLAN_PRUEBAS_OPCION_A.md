# Plan de implementación y de pruebas de la opción A (30-nov-2026) — NO implementada

**Qué es A** (`DECISIONES_PENDIENTES.md › D1 y D26`): (1) los avisos informativos de la semana se cierran solos y quedan en un «Resumen de la semana»; (2) un ajuste, **apagado por defecto**, «Saltar semanas tranquilas». **Requiere autorización explícita del usuario** y una línea en `CLAUDE.md` §2 (toca alcance congelado: comportamiento nuevo de interfaz). Sin cambio de `data/`, de oros ni de huellas.

## 1. Diseño en pocas líneas (≈ 30 min de trabajo si se autoriza)
- **`sim/semana_tranquila.gd`** (nuevo, `RefCounted`, estático, solo lectura): `SemanaTranquila.es(motor) -> Dictionary {tranquila: bool, razon: String}`. No se agrega nada a `motor_turno.gd` (211 líneas, tope 220) ni a `estado_simulacion.gd` (214). Es «tranquila» solo si **todas** se cumplen: etapa `gobierno`; no hay evento con decisión pendiente (ningún evento de `motor.ultimos_eventos` trae `opciones`); ninguna votación se resuelve esta semana (ningún elemento de `estado.proyectos_ley` ni de `estado.agenda` con el plazo de su etapa vencido dentro de los próximos 7 días; el nombre exacto del campo de plazo se confirma en `MotorAgenda`/`MotorCartas` al implementar); ningún hito de obra; la semana no es el corte del legado (104 ni 208) ni la última del periodo; no hay elección pendiente; y `ahorro_movimientos().se_pierden == 0` (si cerrar perdiera movimientos, no se salta). Los textos de razón van a `game/componentes/razones.gd` (`test_razones`).
- **Ajuste** «Saltar semanas tranquilas» en `game/ajustes.gd` (`saltar_tranquilas`, por defecto `false`, guardado en `ajustes.json`). Sin botón nuevo (CLAUDE.md §5).
- **Aviso que se cierra solo**: en `pantalla_dia.gd`/`overlays_dia.gd`, los eventos sin `opciones` se cierran a ≈ 2,5 s (constante de interfaz en `game/`, no es número de balance) y se anexan a un «Resumen de la semana» (lista en la pestaña de registro). Con «Animaciones» apagadas o texto grande ×1,5 el plazo se duplica; las decisiones nunca se cierran solas.
- **Cierre de semana saltada**: llama a la misma `motor.terminar_turno()`; el guardado recibe la misma entrada `cerrar`. Máximo 4 semanas seguidas por toque; se detiene ante cualquier razón de arriba y muestra «Se saltaron N semanas tranquilas».

## 2. Pruebas nuevas
| Prueba | Qué verifica |
|---|---|
| `tests/test_semana_tranquila.gd` (en `run_all_tests.sh` y CI) | (a) campaña, oposición, fin de periodo y semanas 104/208 → `tranquila=false` con razón; (b) evento con opciones → no; (c) votación o ley de agenda con ≤ 7 días → no; (d) ahorro lleno (`se_pierden > 0`) → no; (e) semana pasiva sin nada pendiente → sí; (f) no muta el estado (huella antes = después) |
| `tests/test_saltar_replay.gd` | Mismo `semilla + entradas`: partida A (cierra semana a semana) y partida B (usa «saltar») dan **huella idéntica** a las 52 y 208 semanas; `registro_acciones` idéntico; guardado idéntico byte a byte |
| `tests/test_saltar_invariantes.gd` | 3 dificultades × 3 afiliaciones × 20 semillas con el bot `codicioso` + saltar: nunca salta una semana con decisión, votación, corte o ahorro por perder; el puntaje y la etapa final **no** difieren de la partida sin saltar con el mismo bot (el salto solo cierra semanas en las que el bot no habría jugado) |
| `test_veracidad.gd` (ampliar) | el aviso «Se saltaron N semanas» dice lo mismo que el motor (semana y movimientos) |
| `test_estados.gd` / `test_ciclo_vida.gd` (ampliar) | pausa o muerte de la app **durante** una racha de saltos: al volver la semana y el estado coinciden con el motor y no se pierde ninguna entrada |
| `test_segundo_plano.gd` (ampliar) | el temporizador de cierre automático y la racha de saltos se detienen en segundo plano y no avanzan semanas; al volver continúan |
| `test_animaciones_completas.gd` (ampliar) | cerrar el aviso solo y cambiar de pantalla rápido no deja animaciones a medias; con «Animaciones» apagadas no hay temporizadores colgados |
| `test_fichas_largas.gd` (ampliar) | el aviso y el «Resumen de la semana» con letra ×1,15 y ×1,5: nada queda cortado ni tapado; plazo duplicado |
| `test_reglas_ui.gd` / `test_tactil.gd` | el ajuste mide ≥ 44 px, sin emojis, ≥ 4,5:1; el botón principal no cambia de posición |
| `test_razones.gd` | toda razón nueva tiene texto |
| `tests/e2e_ui.gd -- 7 26` | partida completa por la interfaz con el ajuste activo: sin errores, memoria y nodos sin crecer entre semanas |
| `tests/medir_toques.gd` | informe de toques por semana antes y después (el objetivo: bajan, no suben) |

## 3. Comandos de cierre (los de CLAUDE.md §7)
`python3 tools/check_limits.py`, `check_constantes.py` (el módulo nuevo no debe traer números de balance), `generar_api.py --verificar` (documentar `SemanaTranquila.es`), `check_entradas.py` (no hay entrada nueva), `tools/run_all_tests.sh`, y `captura_comparar` + `diferencia_maqueta.py` (el ajuste vive en Ajustes; la pantalla del día no cambia).

## 4. Criterios de aceptación y de reversa
- Huella y oros **sin cambio** (el CI lo comprueba solo): si cambia, está mal implementado.
- Con el ajuste apagado el juego es idéntico al actual (excepto los avisos informativos, que se cierran solos en ≈ 2,5 s); si el probador pierde texto, se sube el plazo o se deja el aviso manual con el resumen.
- Se revierte quitando el ajuste y el módulo: no hay migración de guardados.

## 5. Ahorro esperado y qué medir en la prueba cerrada
Entre 5 % y 29 % de las ≈ 7,6 h por mandato (según si el tiempo es proporcional o «por semana»). Medir: semanas saltadas por sesión, abandono en semanas silenciosas y si el probador activa el ajuste.
