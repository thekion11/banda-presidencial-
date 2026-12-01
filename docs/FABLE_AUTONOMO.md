# Ecosistema autónomo Fable 5.2

Un flujo de GitHub Actions que cada 6 horas propone una mejora pequeña, la audita, corre toda la suite y deja un PR en borrador. Nada llega a `main` sin pasar todas las barreras.

## Puesta en marcha (una sola vez, solo tú puedes hacerlo)
1. **Fusionar este PR a `main`**: los cron de GitHub solo corren desde la rama por defecto.
2. **Secreto `ANTHROPIC_API_KEY`**: Settings → Secrets and variables → Actions → New repository secret.
3. **Permitir PR desde Actions**: Settings → Actions → General → Workflow permissions → marcar «Allow GitHub Actions to create and approve pull requests».
4. **Probar a mano**: pestaña Actions → «Fable 5.2 Autonomous Game Dev» → Run workflow. El resumen del job dice qué pasó.

Sin el paso 2 el flujo falla con un mensaje claro; sin el 3 publica la rama pero no abre el PR (aviso amarillo).

## Qué hace cada ciclo
| Paso | Qué | Si falla |
|---|---|---|
| 0 | Revisa que exista la clave y que no haya ya un PR `fable/auto-*` abierto | Falla con aviso, o se salta el ciclo |
| 2 | `tools/fable_planner.py`: elige UNA tarea (sin repetir las ya hechas) y escribe archivos | El ciclo se detiene |
| 3 | `tools/fable_gatekeeper.py`: rutas, tamaño, secretos, emojis y auditoría legal por IA | Revierte todo y detiene |
| 5 | `tools/run_all_tests.sh`: validadores, import y todas las pruebas de Godot 4.7.2 | Detiene; registros en el artefacto `registros-fable` |
| 6 | Rama `fable/auto-<id>` y PR en borrador | Aviso si no puede abrir el PR |

## Límites de seguridad (no se pueden saltar desde el flujo)
- Solo escribe en `game/`, `tests/` (archivos nuevos) y `docs/`. `sim/` requiere `FABLE_ALLOW_SIM=1`.
- Vedados: `data/`, `tools/`, `.github/`, `CLAUDE.md`, `project.godot`, `docs/COMPLIANCE_CHILE_ONU.md`, `docs/DECISIONES.md`.
- Marco legal: `docs/COMPLIANCE_CHILE_ONU.md` (pendiente la revisión del abogado, U4).

## Cero intervención (opcional, apagado por defecto)
Crea la variable de repositorio `FABLE_AUTOMERGE` = `true` (Settings → Secrets and variables → Actions → Variables) y activa Settings → General → «Allow auto-merge». El PR se marca listo y se fusiona solo al pasar la CI. Recomendación: protege `main` exigiendo la CI y déjalo apagado hasta confiar en el auditor, porque un auditor de IA no sustituye una revisión legal.

## Costo y ajustes
- Cada ciclo gasta tokens de Fable 5.2; para reducir, cambia el cron (p. ej. `0 6 * * *` una vez al día).
- Modelo y esfuerzo: variables `FABLE_MODEL` y `FABLE_EFFORT` (por defecto `claude-fable-5-2` y `medium`).
- Para parar todo: Actions → el flujo → «Disable workflow».
