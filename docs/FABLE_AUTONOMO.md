# Ecosistema autónomo de mejora

Cada día una sesión de Claude Code propone una mejora pequeña, la audita, abre un PR, arregla el CI y lo fusiona sola si todo está en verde. Funciona con la suscripción de Claude, sin clave de API de pago. Hay además un flujo de GitHub opcional que sí necesita esa clave y está apagado.

## Modo principal: tarea programada de Claude Code (activo)
- **Nombre:** «Mejora autónoma diaria del juego». **Horario:** todos los días a las 03:23 (hora de Chile). Se gestiona desde Claude Code (lista de tareas programadas); para pararla basta desactivarla ahí.
- **Autorización:** el dueño pidió el 1-dic-2026 una ejecución diaria con **fusión automática** de los PR que cumplan las condiciones de abajo.

| Paso | Qué hace | Si falla |
|---|---|---|
| Precondiciones | Existen en `main` este marco y `tools/fable_gatekeeper.py`; no hay otro PR `fable/auto-*` abierto (si lo hay, solo lo atiende) | Termina sin cambiar nada |
| 1 a 3 | Lee `CLAUDE.md`, `docs/COMPLIANCE_CHILE_ONU.md`, el estado y los pendientes; elige UNA mejora sin repetir las `auto:` ya hechas | — |
| 4 | Implementa con una prueba nueva y corre los validadores de Python | Descarta el cambio |
| 5 | `tools/fable_gatekeeper.py --solo-determinista` (rutas, tamaño, secretos, emojis) y un subagente independiente que audita el diff (legal y contenido) | Ante rechazo o duda, descarta y no sube nada |
| 6 | Rama `fable/auto-AAAAMMDD` y PR en borrador | — |
| 7 | CI de GitHub (Godot 4.7.2, toda la suite): corrige la causa si falla, máximo 3 intentos | Deja el PR en borrador y avisa |
| 8 | Si el CI está en verde, sin conflictos ni comentarios pendientes y el auditor aprobó: lo marca listo y lo fusiona (squash) | Lo deja en borrador y dice qué falta |

El dueño recibe una notificación push al terminar cada ciclo.

## Límites de seguridad
- Solo escribe en `game/`, `docs/` y archivos NUEVOS en `tests/`. No toca `sim/` (cambia los replays de los guardados).
- Vedados: `data/` (congelado, decisión D17), `tools/`, `.github/`, `CLAUDE.md`, `project.godot`, `export_presets.cfg`, `docs/COMPLIANCE_CHILE_ONU.md`, `docs/DECISIONES.md`.
- Marco legal: `docs/COMPLIANCE_CHILE_ONU.md` (pendiente la revisión de un abogado chileno, U4). Un auditor de IA no la sustituye.
- Opcional y recomendado: proteger `main` exigiendo el check `pruebas` (Settings → Branches).

## Modo opcional: flujo de GitHub (apagado)
`.github/workflows/fable_autonomous.yml` hace lo mismo llamando a la API de Anthropic (`claude-fable-5-2`, esfuerzo medio) con `tools/fable_planner.py` y `tools/fable_gatekeeper.py`. **Cuesta dinero por uso**, aparte de la suscripción, así que hoy solo corre a mano (Actions → Run workflow) y su cron está comentado.

Para activarlo:
1. Crear el secreto `ANTHROPIC_API_KEY` (Settings → Secrets and variables → Actions).
2. Marcar «Allow GitHub Actions to create and approve pull requests» (Settings → Actions → General).
3. Descomentar el bloque `schedule` del archivo y desactivar la tarea programada para no duplicar ciclos.
4. Opcional: variable `FABLE_AUTOMERGE=true` y «Allow auto-merge» para fusionar sin intervención.

Ajustes: variables de entorno `FABLE_MODEL` y `FABLE_EFFORT`; `FABLE_ALLOW_SIM=1` habilita `sim/`. Costo estimado a $8 y $40 por millón de tokens: entre $1,5 y $4 por ciclo (estimación, no medida).
