# Cuatro Años en La Moneda

Simulador político por turnos para Android y Windows, hecho con Godot 4 y GDScript. Funda tu partido con un test ideológico, gana la elección en 8 semanas de campaña y gobierna 208 semanas con Congreso bicameral, Tribunal Constitucional, 25 ministros, obras en 5 fases y Corrector de Realismo.

**Estado (1 dic 2026):** jugable de punta a punta en las dos plataformas (menú, afiliación y test ideológico, campaña de 8 semanas, 208 semanas de gobierno, Congreso bicameral, gabinete, elecciones intermedias, fin de partida y carrera política). El contenido son 1.975 cartas y 192 eventos, con el Comité de Planificación y los hitos de obra en 3D, mapa urbano real (OpenStreetMap) y balance medido con bots. Windows trae instalador y versión portable generados en CI, con un formato horizontal de escritorio, atajos de teclado, ajustes y pausa (`docs/WINDOWS.md`). Android sigue siempre vertical.

**Pendiente (depende del dueño):** probar en un teléfono y en un PC reales (30 fps, RAM, escalado), firma de código y nombre del editor en Windows, prueba cerrada en Google Play, y verificar artículos constitucionales y licencias. El detalle está en `docs/PENDIENTES_USUARIO.md` y `docs/PLAN_TERMINAR_EL_JUEGO.md`.

## Cómo probarlo
1. Instala [Godot 4.7.2](https://godotengine.org/download) y abre la carpeta del proyecto (o `godot --path .`).
2. Pruebas: ver comandos en `CLAUDE.md §7`.
3. Windows: el instalador y el portable salen del flujo «Windows (instalador y portable)» (`docs/WINDOWS.md`).

## Documentación
- **Empieza por `docs/INDICE.md`**: orden de lectura y qué es cada documento.
- `docs/CONTRIBUIR.md`: guía de una página para quien herede el proyecto; `docs/RESUMEN_DECISIONES.md`: lo que espera al dueño; `docs/RESUMEN_EXPERIMENTO.md`: qué hizo cada sesión.
- `docs/HIGIENE_REPO.md`, `docs/EQUIDAD_REGIONAL.md`, `docs/ESTADO_SISTEMAS.md`: estado del repositorio, del contenido por región y de cada sistema.
- `CLAUDE.md`: reglas del proyecto y flujo de trabajo.
- `docs/AUDITORIA_VIDA_REAL.md`: qué tan fiel es la estructura a Chile real y qué falta.
- `docs/DATOS.md`: fuentes, licencias y datos por verificar.
- `docs/ANDROID.md`: compilar el APK. `docs/WINDOWS.md`: instalador, portable y firma para Windows.
- `docs/DIFERENCIAS_MAQUETA.md`: en qué se aparta el juego de la maqueta.
- `LICENSE`: términos de uso. Gratis de jugar; todos los derechos reservados (prohibido copiar, modificar o redistribuir sin permiso del autor).

Obra de ficción satírica: políticos reales con alias, personajes y cifras ilustrativas rotuladas como tales.
