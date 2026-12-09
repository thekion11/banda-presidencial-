# Estado actual del proyecto (generado)

Generado con `python3 tools/estado_proyecto.py` el 2026-12-09 15:58 UTC. No editar a mano. Lo medido en el momento está marcado «medido»; lo demás se lee de las secciones de `docs/DECISIONES.md` y `docs/COBERTURA_GAME.md` donde se registró.

| Qué | Valor |
|---|---|
| Código del núcleo `sim/` (medido) | 13832 líneas en 75 archivos |
| Interfaz `game/` (medido) | 21960 líneas en 162 archivos |
| Pruebas (medido) | 269 `test_*.gd` + 34 fuzz + 19 validadores de datos y tools |
| Datos (medido) | 2026 cartas, 296 eventos, 10 MB en `data/` |
| Decisiones pendientes del dueño (medido) | 32 filas en `DECISIONES_PENDIENTES.md` (las 5 clave están arriba) |
| Secciones de la bitácora de decisiones (medido) | 150 |
| Cobertura de funciones `sim/` (registrada) | 239 de 243 ejecutadas |
| Cobertura de funciones `game/` (registrada) | 451 funciones, 420 ejecutadas (93,1 %), 31 nunca ejercitadas |
| Rendimiento (registrado) | turno p99 1,5 ms; carga con instantánea p99 13 ms |
| Mutantes reales vivos (registrado) | 0 conocidos; los equivalentes están documentados en `DECISIONES.md` (secciones AV y AX) |
| PR abiertos | no disponible (sin `gh` o sin permisos) |

Qué leer: `docs/INDICE.md` (orden de lectura) y `docs/RESUMEN_DECISIONES.md` (lo que espera al dueño).
