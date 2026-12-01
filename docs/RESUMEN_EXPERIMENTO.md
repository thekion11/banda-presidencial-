# Resumen del experimento de sesiones paralelas (25 y 26-nov-2026)

Cuatro sesiones trabajaron sobre el mismo repositorio con reparto de áreas. Esta es la lista de qué hizo cada una, qué encontró, qué arregló y qué queda en manos del usuario. Todo lo que cambió una decisión quedó en `docs/DECISIONES.md` (índice al inicio) y lo que espera al usuario en `docs/DECISIONES_PENDIENTES.md`.

## Reparto de áreas
| Sesión | Área | Archivos propios |
|---|---|---|
| Núcleo y datos (esta) | `sim/`, `data/`, balance, rendimiento, validadores, tests del núcleo, docs de decisiones | `sim/`, `data/`, `tools/`, `tests/` del núcleo, `docs/DECISIONES*.md` |
| Diseño visual | `game/` (presentación, audio, movimiento, lienzo de Claude Design), tests de interfaz | `game/`, `tests/captura*`, `tests/test_ui_humo.gd` |
| Búsqueda infinita de fallas | Solo pruebas y fuzzing; avisa a la dueña de cada área | PR #8 (fuzz_*, test_instantanea_fabricada, test_region_larga) |
| Mejora continua de sesiones (coordinadora) | Asigna colas de tareas, revisa avance, pide informes | — |

## Núcleo y datos (esta sesión)
**Hecho**
- **Rendimiento:** turno ≈ 0,55 ms (meta < 1 ms en 10 partidas), cargar un guardado ≈ 12 ms con instantánea (meta < 100 ms) y ≈ 130 ms sin ella. Índices de cartas, grafo y SECTRA perezosos, director de eventos incremental. Pruebas: `test_rendimiento`, `test_instantanea`, `test_carga_rapida`.
- **Carga de guardados:** instantánea desechable (`user://guardado.cache`) validada por SHA-256, huella de datos y esquema del estado; validación estructural previa (`ValidarGuardado`) tras el hallazgo de fallas; guardado dañado se descarta con aviso.
- **Mecánicas ya autorizadas, completadas:** encuestas semanales, bono de la coalición por aliado satisfecho, Congreso en oposición, escenas por rondas, accesibilidad, test ideológico rápido; números de balance movidos de código a `data/`.
- **Validadores y CI:** `check_constantes`, `validate_referencias`, `validate_tipos` (591 rutas de `leyes.json`), `test_validate` (19 datos rotos + 1.514 mutaciones), `check_presupuesto` (APK ≈ 51 de 150 MB), `validar_textos` (ahora también rechaza apellidos de políticos reales), `run_all_tests.sh`. El CI recorre todos los `tests/test_*.gd`, con límite de 300 s y falla ante «SCRIPT ERROR».
- **Balance:** cohesión de 100 constante a mediana 76 (`regen_cohesion_semanal` −1,85); análisis de ritmo (63 % de semanas sin evento; tedio del 9 % al 29 % entre el año 1 y el 4); matriz de dificultad en `test_balance`.
- **Pruebas nuevas hoy:** `test_calendario_reloj`, `test_calendario_fechas`, `test_rechazos_legales`, `test_puntaje_tc`, `test_unidades_sim`, `test_gabinete_fuzz`, `test_guardado_estructura`, `test_determinismo` (4 carreras completas en `tests/oro/huellas.json`).
- **Auditorías:** fuentes y licencias (`docs/LICENCIAS.md`), alias satíricos, trazabilidad de mecánicas (`docs/TRAZABILIDAD_MECANICAS.md`), mapa de dependencias y tamaños (`docs/ARQUITECTURA_SIM.md`), cobertura de funciones de `sim/` (98,4 %; `tools/cobertura_funciones.py`).

**Errores encontrados por las otras sesiones y corregidos aquí**
- Al ganar la elección desde el ciclo 2 el reloj retrocedía 56 días (fallas) → corregido, y también la semana perdida al caer por crisis.
- Un guardado con la forma cambiada rompía la carga en 104 de 200 mutaciones (fallas) → `ValidarGuardado`.
- Una prueba que no compilaba devolvía código 0 y contaba como pasada (fallas) → el CI y `run_all_tests.sh` fallan ante errores de script.
- Un `ci.yml` con YAML inválido y un conflicto de fusión → corregidos.

## Diseño visual
Dirección visual v4 integrada desde el lienzo de Claude Design: sistema de movimiento, telón entre semanas con encuesta, vuelo de la carta al mapa y sello de votación, cambio de mando, fuegos y música ambiente, accesibilidad (daltonismo, texto grande), créditos y brújula del perfil. Rendimiento de dibujo: mapa de Chile en 3 llamadas (antes ~385), contornos en una llamada por color (día 612 → 268), lo tapado no se dibuja; informes de RAM y de cuadros por pantalla. Divisiones de `pantalla_dia` (449 → 351 líneas) y `test_ui_humo` (450 → 337).

## Búsqueda infinita de fallas
Fuzzing y pruebas sin tocar el código de las demás: acciones inválidas, flujo completo de la interfaz con pausas (18 partidas, 74 pausas, 0 fallos), grafo real de 2.459 nodos, coalición, rechazos, calendario (80 partidas con 19 segundas vueltas), guardado (1.000 mutaciones, 0 errores de script) e instantánea fabricada. Aportó los hallazgos del reloj, del guardado y del CI, y la matriz de Monte Carlo por dificultad y política. Sus archivos entran por el PR #8.

## Mejora continua de sesiones (coordinadora)
Ordenó cinco colas de trabajo (ver los mensajes en las sesiones) con foco en cobertura, auditorías, balance y documentación, y mantuvo el reparto de áreas.

## Actualización de la tarde del 26-nov (colas 7 a 10 de la coordinadora)
**Núcleo y datos**
- **Errores corregidos:** el reloj del ciclo 2 retrocedía 56 días al ganar la elección (y la semana de la caída por crisis no contaba); la composición del Congreso con coalición sumaba más escaños que la cámara; un guardado con la forma cambiada rompía la carga (ahora `ValidarGuardado` valida estructura, versión, tipos y rangos del partido); una carta real aparecía duplicada en el mazo desde el turno ≈ 63 (lo halló `test_invariantes_estado`); `test_sectra` dejó `main` en rojo un rato por mi cambio del guardado (corregido; lección: correr toda la suite tras tocar el guardado).
- **Pruebas nuevas:** `test_calendario_reloj`, `test_calendario_fechas`, `test_rechazos_legales`, `test_puntaje_tc`, `test_unidades_sim`, `test_gabinete_fuzz`, `test_director_invariantes`, `test_finales_limite`, `test_formato_guardado`, `test_guardado_estructura`, `test_invariantes_estado` (30 propiedades), `test_monotonia`, `test_partido_absurdo`, `test_mutantes`, `test_mutantes_2`, `test_mutantes_3` (14 mutantes reales muertos) y la matriz de dificultad en `test_balance`.
- **Herramientas:** `mutar.py` (mutación acotada), `cobertura_funciones.py` (sim: 98,4 %; game: 93,1 %), `generar_api.py` (210 funciones públicas documentadas, verificado en el CI), `check_entradas.py`, `generar_changelog.py`, `informe_partida.gd` (CSV semanal), rangos de `leyes.json` en `validate_data.py`.
- **Documentos nuevos:** `INDICE`, `CONTRIBUIR`, `RESUMEN_DECISIONES`, `DURACION_SESION`, `FORMATO_GUARDADO`, `ARQUITECTURA_SIM`, `API_SIM`, `LICENCIAS`, `RIESGOS_PLAY_STORE`, `FIRMA_APK_PRUEBA_CERRADA`, `TRAZABILIDAD_MECANICAS`, `EQUIDAD_REGIONAL`, `COBERTURA_GAME`, `HIGIENE_REPO`, `PROPUESTA_EVENTOS_REGIONALES` y las secciones AF a AZ de `DECISIONES.md`.
- **Balance:** Monte Carlo de 200 partidas por política y dificultad con intervalos de confianza (`INFORME_BALANCE.md`); cohesión con desgaste; ritmo de eventos medido (sin cambios: nunca más de 4 semanas en silencio).
**Diseño visual:** dirección v4 en producción, cuenta regresiva de crisis en la cabecera («caes en N semanas»), pantallas bajas (360×640) y letra ×1,3 y ×1,5 auditadas, mapa del continente en las auditorías.
**Búsqueda infinita de fallas:** fuzz de guardado (1.000 mutaciones estructurales y 600 con valores absurdos), calendario, congreso, coalición, grafo, flujo completo de UI con pausas, última configuración y barrido de los 270 parámetros de `leyes.json`; 38 mutantes manuales de los que sobrevivían 8 (4 + 4, todos con prueba nueva). Su PR #8 sigue en borrador esperando CI y revisión del dueño.

**Cola 11 y 12 (noche del 26-nov):** contenido muerto (ningún evento ni carta es inalcanzable), guía no técnica del probador, coherencia numérica de `data/`, estado generado del proyecto (`ESTADO_ACTUAL.md`), auditoría del manifiesto del APK (`tools/auditar_apk.py`: vertical, sin permisos, pero `targetSdk` 34 y Vulkan requerido), guía `adb` para medir fps y RAM en un teléfono (`MEDICION_TELEFONO.md`), revisión de código independiente (`REVISION_CODIGO.md`: sin errores lógicos nuevos; propuesta de respaldo del guardado), ficha de Play actualizada. «Diseño visual» implementa el botón Atrás de Android y el aviso del corte de legado de la semana 104.

## Estado de la sesión del núcleo (cierre del 30-nov / 1-dic-2026)
- **Quién:** sesión «núcleo y datos» (sim/, data/, tools/, tests del núcleo, docs de decisiones). Coordinadora: «Mejora continua de sesiones» (session_015HWWmjyoDn2WhXyMEjWds8).
- **Flujo de entrega:** `git fetch && git merge origin/main`, suite verde (`tools/run_all_tests.sh`, ≈ 10 min; ahora cuenta como fallo cualquier «SCRIPT ERROR» incluido el fuzz), push a la rama y a `main` en lotes (máximo uno cada ~30 min por la regla de la coordinadora), PR fusionados por el usuario.
- **Hecho el 27 al 30-nov (todo en `main`; ver `DECISIONES.md` §BI a §CC y `ENTREGA_27NOV.md`):** 16 cartas del Plan Estratégico; elección por población con ruido regional = 6; gabinete tras la elección; `motivos_semana`, fichas y efecto de nombrar a cada candidato; instantánea con la memoria del director de eventos; `ValidarGuardado` con `version < 1`; textos del gabinete (D22) y quórum de 3 cartas (D27); SECTRA con Aysén y la RM (D25); cartas de aprobación con alcance nacional o regional; balance de las afiliaciones; vigilante de `main` (`tools/vigilante_main.sh`); informes reales de teléfono; `ENTREGA_27NOV.md` y el índice al día.
- **Sin trabajo abierto del núcleo.** PR #12, #21, #24 y #25 fusionados; ninguno abierto.
- **Pendiente del dueño:** Art. 25, Art. 66 y Art. 19 N° 21 sin verificar contra el texto oficial (solo hay una transcripción); keystore, licencias, firma; métricas con consentimiento (sin diseño); Congreso por geografía (D24, esperar); proyectos reales sin verificar (`VERIFICACION_PROYECTOS.md`, `data/` congelado salvo autorización); D14, D2/D16 y el resto de `DECISIONES_PENDIENTES.md`.
- **Cuidados aprendidos:** correr TODA la suite tras tocar el guardado o los datos; `godot --headless --import` tras traer clases nuevas de `main`; no empujar a `main` por cada commit (cada push cancela la CI en curso); pruebas de oro: regenerar solo con el motivo escrito; una autorización de `data/` debe venir directa del usuario en la sesión.

## Estado de la sesión de diseño visual (cierre del 30-nov / 1-dic-2026)
- **Quién:** sesión «Diseño visual» (game/, escenografía, animaciones, pruebas de interfaz y videos). Coordinadora: «Mejora continua de sesiones».
- **Flujo de entrega:** rama local `para-main` que sigue a `main`; antes de cada push, `godot --headless --import` y las pruebas de interfaz que toca el cambio. Después `git fetch && git merge origin/main`, push a `main` con avance rápido (fast-forward) y a la rama `ccr-d93c03f2-ag1f7o`, en lotes de máximo uno cada ~30 min, salvo pedido directo del usuario.
- **Hecho del 27 al 30-nov, todo en `main`:**
  - **Gabinete:** ficha del puesto como ventana y alias con guiño y retrato caricaturesco (DECISIONES §BN). Transición después de la elección: la ficha vuela al puesto y aparece la foto «Tu gabinete jura».
  - **Elección presidencial:** recuento animado región por región y sello.
  - **Agenda y baúl:** agenda por etapas, baúl de balas de plata (desde el que se presenta un proyecto), fondos a ministerios con los refuerzos en una fila. Ahorro de movimientos con rayos.
  - **Cabecera y resumen semanal:** píldora de la luna de miel en la línea de la fecha y rebote del piso ideológico. El resumen semanal muestra el valor de partida («100 → 98»).
  - **Escenas de TV:** debate, entrevista y franja en TV, con caras ilustradas, cronómetro y reacciones del público.
  - **Noche electoral de mitad de mandato (PR-19):** con Servel y el motor de Leyes+ahorro, en las dos vueltas. Va antes del resumen de la semana; el recuento no contradice las cifras; el sello está en la caja de cifras; en la segunda vuelta el mapa atenúa las regiones que ya no están en juego. Diseño en `ELECCIONES_INTERMEDIAS.md`.
  - **Gráfico del mandato:** años y marca de la elección.
  - **Eventos con decisión:** «Qué implica cada opción», con flechas de dirección, sin cifras.
  - **Línea de la carta elegida:** sin «Corrector: sin observaciones» y sin el número de boletín.
  - **Ícono propio del capital político:** una columna, en el chip superior, el baúl y la agenda (decisión del usuario).
  - **Avisos legales:** el aviso completo en el menú y los créditos; en la partida, notas al pie (decisión del usuario). Prueba: `test_avisos_legales`.
  - **Arreglos:** el pellizco del mapa ya no llama a un mapa liberado, la insignia EN VIVO no tapa la cabecera y la votación del Congreso no muestra cifras contradictorias.
  - **Margen de líneas:** `pantalla_dia` en 418 y `barras` en 395. Componentes nuevos: `CabeceraGobierno`, `LineaCarta`, `IntermediasUI`.
- **Pruebas nuevas o ampliadas:**
  - nuevas: `test_intermedias_ui` (simulado y motor real, dos vueltas, 390×844 y 360×640, letra ×1 y ×1,5, con y sin animaciones) y `test_avisos_legales`;
  - ampliadas: `test_veracidad` (baúl, gráfico, telón, ícono del capital, escenas de TV), `test_mapa_zoom` y `recorrido_ui` (paso de la noche electoral).
- **Videos (se regeneran con Movie Maker; los MP4 no se suben al repositorio):** `tests/grabar_animaciones.gd` (animaciones nuevas), `tests/grabar_animaciones_2.gd` (lo que faltó en el primero) y `tests/grabar_intermedias.gd` (noche electoral con las dos vueltas). Cómo correrlos: en la cabecera de cada archivo.
- **Sin trabajo abierto de la sesión visual.**
- **Pendiente** (registrado como V1, V2 y V3 en `PENDIENTES_USUARIO.md`):
  - frase y biografía de los candidatos a ministro en su ficha: los datos ya existen en `ministros.json` y falta mostrarlos;
  - informe nuevo del teléfono para confirmar los fps tras las mejoras (el último dio 34 de mínimo);
  - efecto regional de los gobernadores sobre las obras: hoy es nacional, ±2 de riesgo, porque las obras no tienen modificador por región.

## Pendiente del usuario (no decidido por ninguna sesión)
Ver `docs/DECISIONES_PENDIENTES.md` (D1 a D16, U4 a U10) y `docs/PENDIENTES_USUARIO.md`. Lo más importante:
1. **Duración de la partida** (semanas silenciosas, turno = mes o capítulos de 20 minutos).
2. **Dificultad** (D16): hoy solo cambia la campaña; si debe afectar también al gobierno.
3. **Corrector de leyes rechazadas** (D14) y **cohesión con desgaste** (D15, aplicada, revertible).
4. **Licencias abiertas:** imágenes con IA, código del repositorio, SECTRA, GeoJSON de regiones, base ODbL derivada (`docs/LICENCIAS.md`).
5. **Verificación humana** de ~600 cartas de proyectos reales y de los artículos constitucionales.
6. **Arte** definitivo y publicación (Google Play en pausa).
