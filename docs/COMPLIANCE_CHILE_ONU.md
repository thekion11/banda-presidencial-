# Marco normativo y de calidad (Chile, ONU y Google Play)

Lo leen obligatoriamente el planificador (`tools/fable_planner.py`) y el auditor (`tools/fable_gatekeeper.py`) antes de tocar cartas, eventos o textos. No sustituye la revisión de un abogado chileno (pendiente U4 en `docs/PENDIENTES_USUARIO.md`): las citas legales deben verificarse antes de publicar.

## 1. Legislación chilena aplicable
- **Libertad de expresión y sátira (Ley 19.733, sobre libertades de opinión e información y ejercicio del periodismo):** toda referencia a figuras públicas es ficción satírica con alias, rotulada como tal. Prohibido imputar delitos o hechos falsos a personas reales identificables (calumnia e injuria, Código Penal arts. 412 y siguientes) ni exponer su vida privada (Ley 19.628, art. 161-A del Código Penal sobre captación de comunicaciones e imágenes privadas).
- **Protección de datos personales (Ley 19.628 y Ley 21.719):** el juego no recolecta, almacena ni transmite datos personales reales sin consentimiento explícito. Verificar la fecha de entrada en vigencia de la Ley 21.719 y alinear `docs/POLITICA_PRIVACIDAD.md`.
- **No discriminación (Ley 20.609, Ley Zamudio):** prohibidos eventos, cartas o diálogos que inciten odio o discriminación por raza, género, orientación sexual, religión, discapacidad o posición socioeconómica.
- **Institucionalidad real:** respetar la estructura constitucional vigente (Congreso bicameral, Tribunal Constitucional); los artículos pendientes están en `docs/AUDITORIA_VIDA_REAL.md` y `docs/VERIFICACION_CONSTITUCIONAL.md`.
- **Proceso electoral:** no presentar resultados ilustrativos de la partida como resultados reales ni inducir desinformación electoral (rotular cifras ilustrativas, como ya exige `CLAUDE.md`).

## 2. Estándares ONU
- **Declaración Universal de Derechos Humanos:** ninguna mecánica premia crímenes de lesa humanidad, tortura o censura sistemática como solución óptima sin consecuencias políticas y sociales realistas.
- **Convención sobre los Derechos del Niño:** contenido apto para clasificación IARC/PEGI adolescentes (12+), sin violencia explícita ni lenguaje vulgar extremo.

## 3. Estándares de Google Play
- **Rendimiento:** RAM ≤ 800 MB y 30 fps estables en gama media (`CLAUDE.md` §5).
- **Retención y jugabilidad:** retroalimentación visual clara, cargas cortas y dificultad equilibrada medida con los bots de `sim/` y `tests/`.
- **Contenido sensible:** declarar en la ficha que es sátira política ficticia; evitar apología de conflictos reales activos y desinformación electoral (ver `docs/RIESGOS_PLAY_STORE.md` y `docs/GOOGLE_PLAY.md`).

## 4. Reglas operativas del ecosistema autónomo
- Solo se escribe en `game/`, `tests/` (archivos nuevos) y `docs/`; `sim/` solo con `FABLE_ALLOW_SIM=1`. `data/`, `tools/`, `.github/`, `CLAUDE.md` y `project.godot` están vedados (la congelación de `data/` es decisión del usuario, D17).
- Todo cambio sale como PR en borrador en una rama `fable/auto-*`; nada llega a `main` sin revisión humana.
