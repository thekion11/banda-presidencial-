# Auditoría de contenido contra CLAUDE.md §2 (30-nov-2026)

Pedida por la coordinadora (sesión «Piso + luna»). **Solo lectura:** no se tocó `data/`, `sim/` ni `game/`; las correcciones son propuestas.
Alcance: `game/`, `sim/`, `data/` (rama `main` en 5dac85f), `export_presets.cfg`, `docs/ELECCIONES_INTERMEDIAS.md`.
Continúa la auditoría §AH de `docs/DECISIONES.md` (26-nov-2026), que ya había dado cero infracciones de nombres.

Resumen: **0 infracciones graves.** 2 hallazgos de contraste (A1, A2), 1 de zona táctil (A3), 2 de rotulado de cifras (B1, B2), 3 de fuentes (C1–C3) y 1 nota de nombres reales fuera del juego (D1).

## 1. ¿Algún texto del juego nombra a un político real sin alias?

**No.** Se buscaron apellidos de presidentes, candidatos, ministros y expresidentes (Kast, Boric, Jara, Matthei, Kaiser, Parisi, Bachelet, Piñera, Quiroz, Tohá, Marcel, Allende, etc.) en `game/`, `sim/` y `data/*.json`, sin contar URL.

- `game/` y `sim/`: cero coincidencias. Los 75 ministros usan alias («La Ex Alcaldesa de Santiago»); `data/ministros.json` no tiene campo de nombre real (decisión BN: alias con guiño, sin nombre ni apellido).
- Lo que sí carga el juego (`sim/datos.gd:22-33`): `cartas_reales.json`, `cartas_curadas.json`, `juego_eventos_reales.json`, `sectra_planes.json`. Ninguno nombra políticos. `juego_eventos_reales.json` (38 eventos) tiene 0 coincidencias.
- `cartas_reales.json:6873,6885`: «Plaza Paula Jaraquemada» es un nombre de plaza, no una persona (falso positivo).
- `sectra_planes.json` y `metro_oficial.json` contienen nombres de calles y estaciones («Salvador Allende», «Presidente Ibáñez», «Villa Frei», «Ricardo Lagos»): son topónimos oficiales de la fuente; el juego no los presenta como personas. Sin acción.

**D1 (nota, sin riesgo para el jugador).** Sí hay nombres reales en archivos que el juego no lee:
- `data/eventos_reales.json` (≈25 líneas, p. ej. 189, 216, 727, 838, 1047, 1530): «Gabriel Boric», «José Antonio Kast», «Jeannette Jara», «Jorge Quiroz», resultados por candidato.
- `data/partidos/partidos_juego.json:109,564` y `partidos_reales.json`: «Johannes Kaiser» como presidente de partido, en el campo `justificacion`.
- Ambos grupos están en `exclude_filter` de `export_presets.cfg:10` (`data/partidos/*`, `data/eventos_reales.json`), así que **no viajan en el APK**. `sim/datos.gd` tampoco los carga.
- Propuesta: dejar como está, porque es la fuente de trabajo de `tools/generar_eventos.py`. Si el repositorio se hace público, conviene un aviso en `docs/` de que esos archivos son material de investigación con nombres reales (no se publican en la app).

## 2. ¿Las cifras ilustrativas están rotuladas?

Lo que **sí** está rotulado (UI): menú (`pantalla_menu.gd:75,131,136`), Agenda (`panel_agenda.gd:117`), elección (`pantalla_eleccion.gd:134`), encuesta («· ILUSTRATIVA», `telon_semana.gd:194`), ficha de carta (`ficha_ampliada.gd:86`, bandera `cifras_ilustrativas`), afiliación (`pantalla_afiliacion.gd:50`), Comité (`panel_comite.gd:32`), cartera (`pantalla_cartera.gd:228`), obra (`pantalla_hito.gd:157`), continente (`panel_nacion_completo.gd:47`). En `data/`, `es_ilustrativa` está en las 124 fuentes y las notas de `leyes.json` dicen «cifras ilustrativas» donde corresponde (212, 259, 301, 315–316).

Hallazgos:

- **B1. Luna de miel y piso ideológico sin rótulo.** La píldora «Luna de miel · N sem» (`game/componentes/barras.gd:153-158`) y la explicación al tocarla (`pantalla_dia.gd:44-47`) dan semanas y efectos, y la marca del piso en la barra de aprobación (`barras.gd:99-104`) muestra un porcentaje, sin decir que son cifras de juego, no datos reales. **Propuesta:** agregar «(cifras ilustrativas)» al texto del aviso de `pantalla_dia.gd:47` y a la nota «Piso» de la barra. Es solo texto de `game/`; no cambia `data/`.
- **B2. Presupuesto extra («Fondos») y baúl de balas de plata sin rótulo.** `panel_presupuesto.gd:14-16` muestra «X de Y de fiscal usados» y el piso fiscal; `panel_balas.gd:103,108` muestra «capital N» y «Riesgo N %». Son parámetros de juego, pero la regla pide que toda cifra ilustrativa lleve rótulo. **Propuesta:** una línea «Cifras ilustrativas» al pie de cada panel, como en `panel_comite.gd:32`.
- **B3. Alcance.** Los textos de `leyes.json › piso_ideologico` y `luna_de_miel` no necesitan rótulo propio (el campo es de balance, no se muestra tal cual).

## 3. Emojis, texto bajo 10 pt y contraste < 4,5:1

**Emojis.** Ninguno en cadenas visibles de `game/`, `sim/` o `data/`. Solo hay dos símbolos en comentarios de código: `game/pantallas/panel_agenda.gd:19` («⚡») y `game/componentes/leyenda_metro.gd:118` («✕»). Sin acción.

**Tamaño de letra.** Ninguna llamada a `Tema.etiqueta*` ni `font_size` con valor menor que 10 en `game/`. Hay varias de exactamente 10 (píldora de luna `barras.gd:153`, etapas de la Agenda `panel_agenda.gd:70`, título del baúl `panel_balas.gd:50`, `leyenda_metro`): en el límite permitido, no por debajo.

**Contraste (calculado con la fórmula WCAG sobre la paleta de `game/tema.gd`).**

| Caso | Contraste | Veredicto |
|---|---|---|
| TEXTO_SUAVE sobre PANEL / OCEANO | 6,42 / 9,57 | Cumple |
| Agenda: etapas futuras (TEXTO_SUAVE sobre OCEANO al 40 %) | 7,6–9,6 | Cumple |
| Agenda: etapa actual (TEXTO) y hechas (TINTA sobre ORO) | 16,2 / 9,65 | Cumple |
| Baúl, carta usada, TEXTO sobre fondo OCEANO / PANEL | 8,57 / 6,88 | Cumple |
| **A1. Píldora «Luna de miel» con `modulate.a` < ~0,8** | 9,65 (a=1) → 4,67 (a=0,8) → **2,14 (a=0,55)** | **Falla** |
| **A2. Baúl, carta usada, TEXTO_SUAVE sobre PANEL (tarjeta al 50 % y `modulate` 0,75)** | **4,35** | **Falla por poco** |

- **A1** (`game/componentes/barras.gd:99`): `modulate.a = 0.55 + 0.45 × intensidad` apaga la píldora a medida que se acaba la luna de miel. Con intensidad menor que ≈ 0,55 (a partir de la semana ≈ 7 de 13) el texto oscuro sobre oro cae por debajo de 4,5:1, y llega a 2,14 en la última semana. **Propuesta:** no usar `modulate.a`; mantener el fondo y el texto opacos y mostrar el apagado con el color (p. ej. de ORO a una mezcla con PANEL que conserve ≥ 4,5) o con la propia cuenta de semanas. Alternativa mínima: piso de `a` en 0,85.
- **A2** (`game/pantallas/panel_balas.gd:151-153,105,117,121`): las cartas ya usadas llevan fondo PANEL al 50 % y `modulate.a = 0.75`; el texto en TEXTO_SUAVE queda en 4,35. **Propuesta:** subir `modulate.a` a 0,85 o usar TEXTO para las descripciones de las usadas.
- Por qué no lo detectó nadie: `tests/test_accesibilidad.gd` y `test_paleta.gd` miden pares de color de la paleta, no el efecto de `modulate`. **Propuesta:** una prueba que calcule el contraste efectivo con el alfa de cada nodo rotulado como «apagado».

**A3. Zona táctil (< 44 px).** La píldora de luna de miel es tocable (`barras.gd:158`, `MOUSE_FILTER_STOP`, y `pantalla_dia.gd:44`) pero mide unos 20 px de alto (letra 10 + márgenes). Incumple la regla de ≥ 44 px (CLAUDE.md §5). **Propuesta:** `custom_minimum_size.y = Tema.TACTIL` con el texto centrado, o ampliar el área de toque con un contenedor transparente.

## 4. Datos reales con fuente y fecha de corte (`data/fuentes.json`)

- 124 fuentes; **todas** tienen `fecha_corte`, `url` y `vigencia_dias`. Ninguna está vencida al 30-nov-2026 (`tools/validate_data.py`).
- Las 287 referencias `fuentes.json#id` de `data/` apuntan a ids que existen: cero huérfanas.
- `servel`, `servel_calendario_2025`, `servel_elecciones_2025_zip`, `tricel_proclamacion_2025`, `ley_18603_partidos` y `servel_fecha_constitucion_regiones_2026` tienen fecha de corte del 23-nov-2026.

Hallazgos:

- **C1. Elecciones intermedias (PR-19) sin fuentes registradas.** `docs/ELECCIONES_INTERMEDIAS.md:31-36` lista 5 fuentes «que hay que agregar» (`servel_cartilla_regionales_2024`, `servel_cronograma_2024`, `servel_ro0156_concejales_2024`, `servel_segunda_gore_2024`, `calendario_2028_prensa`); **ninguna está aún en `data/fuentes.json`** (búsqueda: 0 coincidencias). Los datos que usará el motor (fechas 29-oct y 26-nov-2028, regla del 40 %, 345 alcaldías) quedarían sin fuente. **Propuesta:** agregarlas con fecha de corte 2026-11-30 antes del commit del motor; `calendario_2028_prensa` con `verificado_contra_texto: false` (es prensa). Hace falta autorización del usuario para tocar `data/` (D17), que la ampliación del 30-nov ya cubre en la parte de intermedias. Nota: las fechas coinciden con domingos (29-oct-2028 y 26-nov-2028).
- **C2. 99 fuentes con aviso «sin verificar contra el texto oficial»** (`validate_data.py`: `cpr_chile_2026`, `mop_concesiones`, `mop_obras`, `efe_proyectos`, `ley_18603_partidos`, `ley_19039_marcas`, `servel_elecciones_2025_zip`, `wikipedia_*`, ~40 `dipres_siap_*`, ~30 `prensa_*`, `curados_*`). Es coherente con que sean fuentes de cartas de obras o prensa, pero CLAUDE.md §6 pide verificar contra el texto oficial los **artículos constitucionales**. Revisar que las que sostienen reglas constitucionales o electorales (`cpr_chile_2026`, `ley_18603_partidos`, `ley_19039_marcas`, `servel_elecciones_2025_zip`) pasen a verificadas o digan en el texto de la carta que son aproximaciones. La regla de reelección ya se declara «ilustrativa» (`leyes.json:315`).
- **C3. 17 fuentes sin ningún uso.** Ids sin ninguna referencia `fuentes.json#id` desde `data/`: `servel`, `gtfs_red_metro`, `osm_odbl`, `copernicus_dem`, `geojson_regiones`, `metro_estaciones_wikipedia`, `metro_futuro_osm`, `servel_partidos_constituidos`, `servel_fecha_constitucion_regiones_2026`, `ley_18603_partidos`, `ley_19039_marcas`, `wikipedia_parlamentarias_2021/2025`, `servel_elecciones_2025_zip`, `senado_votaciones_xml`, `google_play_suplantacion`, `google_play_conducta_enganosa`. La mayoría respalda geodatos, `data/partidos/` o la política de la tienda (se citan desde herramientas o documentos), así que es esperable. **Propuesta:** no borrar; solo anotar en cada una qué archivo o herramienta la usa, para que no parezcan huérfanas.
- **C4 (menor).** `ideologia.json`, `ministros.json` y `version.json` no citan fuente: son contenido ficticio o de versión (alias, test), sin datos reales. Sin acción.

## Resumen de correcciones propuestas (ninguna aplicada)

| Id | Archivo y línea | Corrección | Toca `data/`/`sim/` |
|---|---|---|---|
| A1 | `game/componentes/barras.gd:99` | Quitar `modulate.a` de la píldora; apagar con color manteniendo ≥ 4,5:1 | No |
| A2 | `game/pantallas/panel_balas.gd:151-153` | `modulate.a` 0,85 o TEXTO en cartas usadas | No |
| A3 | `game/componentes/barras.gd:153-158` | Píldora de luna de miel con alto táctil de 44 px | No |
| B1 | `game/pantallas/pantalla_dia.gd:47`, `barras.gd:99-104` | «(cifras ilustrativas)» en el aviso y en la nota del piso | No |
| B2 | `game/pantallas/panel_presupuesto.gd:14-16`, `panel_balas.gd:50-51` | Línea «Cifras ilustrativas» en Fondos y en el baúl | No |
| C1 | `data/fuentes.json` | Agregar las 5 fuentes de las intermedias | Sí (con autorización) |
| C2 | `data/fuentes.json` | Verificar o rotular las que sostienen reglas constitucionales y electorales | Sí (con autorización) |
| — | `tests/test_accesibilidad.gd` | Contraste efectivo con alfa/`modulate` | No |

Nota: los cambios de `game/` (A1–A3, B1–B2) no alteran la huella de datos ni los oros; los de `data/` descartan los guardados, así que deben ir con autorización del usuario (D17).

## Estado de las correcciones (30-nov-2026, segundo PR)

Aplicadas solo en `game/` (pedido de la coordinadora; no tocan `data/` ni `sim/`, así que no cambian la huella ni los oros):

| Id | Qué se hizo | Resultado |
|---|---|---|
| A1 | `barras.gd`: la píldora de luna de miel ya no usa `modulate.a`; el fondo pasa de oro a gris azulado según la intensidad, siempre opaco | Contraste mínimo 9,57:1 (antes 2,14) |
| A2 | `panel_balas.gd`: cartas usadas con `modulate.a` 0,9 (antes 0,75) | 5,53:1 sobre panel y 6,86:1 sobre océano (antes 4,35) |
| A3 | `barras.gd`: mientras la píldora está visible, su fila mide 44 px | Zona táctil cumplida; la cabecera crece unos px solo las primeras 13 semanas |
| B1 | Los avisos de la luna de miel y de las elecciones no llevan el rótulo dentro de la frase (regla del 30-nov: solo como nota al pie, `FilasUI.nota`) | Sin cambio de texto; la marca del piso en la barra queda sin rótulo |
| B2 | `panel_presupuesto.gd` y `panel_balas.gd`: nota al pie «Cifras ilustrativas» (`FilasUI.nota`) | Hecho; `test_avisos_legales` pasa |

Pendientes para decisión del usuario (tocan `data/`): C1 (5 fuentes de las intermedias) y C2 (verificación de fuentes constitucionales y electorales). Pendiente menor sin `data/`: prueba de contraste efectivo con `modulate`, y rótulo para la marca del piso.

## Estado final (30-nov-2026, tercer PR)

- **Hecho en `main`:** A1, A2, A3, B1 y B2 (PR #23).
- **Prueba agregada:** `tests/test_contraste_efectivo.gd` mide el contraste real de la píldora de luna de miel (21 intensidades) y de las cartas usadas del baúl; antes ninguna prueba lo veía.
- **Marca del piso en la barra de aprobación:** es un trazo sin texto; no lleva rótulo (la regla del 30-nov exige nota al pie solo donde hay texto con cifras). Sin cambio.
- **Para decisión del usuario:** C1 y C2 pasan a `docs/DECISIONES_PENDIENTES.md` como D28 y D29, con recomendación.
