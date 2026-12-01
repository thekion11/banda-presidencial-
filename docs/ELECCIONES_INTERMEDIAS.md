# Elecciones regionales y municipales de mitad de mandato (PR-19)

**Autorización del usuario (30-nov-2026), cita literal:** «haz las 4 y las eleciones a miedo tiempo en base al servel».
Es una mecánica nueva (PR-19 de `docs/PROPUESTAS.md`) que el usuario autoriza con fechas y reglas de Servel.
Reparto (coordinadora, 30-nov-2026):
- **Diseño, fuentes y pantalla:** sesión Visual.
- **Motor** (`sim/motor_intermedias.gd`, `data/leyes.json › intermedias`): sesión Leyes+ahorro.

Investigación hecha por la sesión Visual el 30-nov-2026. Fecha de corte de las fuentes: 2026-11-30.

## 1. Lo real (con fuente)
| Dato | Valor | Fuente | Estado |
|---|---|---|---|
| Qué se elige | Gobernadores regionales, consejeros regionales, alcaldes y concejales, en una sola jornada | Servel, «Cartilla informativa candidaturas independientes – Gobernadores y Consejeros Regionales 2024» (las regionales «se efectuarán cada cuatro años y en conjunto con las Elecciones Municipales») | Leído en el PDF oficial |
| Gobernador: regla de elección | Gana la mayoría de los votos válidamente emitidos si llega **al menos al 40 %**. Si hay más de dos candidatos y nadie llega al 40 %, hay **segunda votación** entre las dos más altas mayorías (art. 111 CPR) | Misma cartilla de Servel, que cita el art. 111 de la Constitución | Leído en el PDF oficial |
| Segunda votación | 4 semanas después: en 2024 la primera vuelta fue el 26-27 de octubre y la segunda el **domingo 24 de noviembre** | Servel, «Cronograma Elecciones Regionales y Municipales 2024» (PDF), con cita del art. 111 CPR y del art. 98 bis de la Ley 19.175 | Leído en el PDF oficial |
| Fecha 2028 | **Domingo 29 de octubre de 2028**. Segunda vuelta eventual de gobernadores: **domingo 26 de noviembre de 2028**. Primarias eventuales: 9 de julio de 2028 (no se modelan) | Regla legal: «Las elecciones municipales se efectuarán cada cuatro años, el último domingo del mes de octubre» (Ley 19.689, que sustituyó el art. 106 de la Ley 18.695; la numeración vigente puede diferir). Calendarios de prensa: Emol (17-nov-2025) y BioBioChile (15-dic-2025). El 29-oct-2028 es el último domingo de octubre (comprobado) | **Servel no ha publicado aún el cronograma 2028** (al 30-nov-2026). El texto consolidado de la ley no es accesible desde aquí (BCN responde 401). Va rotulada como fecha legal prevista |
| Dos días de votación | En 2024 se votó sábado y domingo por la Ley 21.693, una regla solo para ese año. Para 2028 se modela un solo día (domingo) | Servel, 26-ago-2024: «26 y 27 de octubre: Elecciones Regionales y Municipales» | Rotulado |
| Alcaldías | **345** municipios; Cabo de Hornos y Antártica eligen juntas | Servel, Resolución O N° 0156 (28-mar-2024), que lista «Cabo de Hornos y Antártica» como una sola comuna | PDF escaneado, leído con OCR |
| Concejales por comuna | 6, 8 o 10, según el número de electores de la comuna | Servel, Resolución O N° 0156 (28-mar-2024) | PDF escaneado, leído con OCR |
| Gobernadores | 16, uno por región | Art. 111 CPR, citado por Servel | Leído |
| Precedente 2024 | **11 de 16 regiones** fueron a segunda vuelta de gobernador | Servel, «Boletín informativo de resultados preliminares de la segunda votación de Gobernadores Regionales» (24-nov-2024) | Leído vía buscador; contrastar con el boletín final |

### Alcaldías por región (suman 345)
Arica y Parinacota 4 · Tarapacá 7 · Antofagasta 9 · Atacama 9 · Coquimbo 15 · Valparaíso 38 · Metropolitana 52 · O'Higgins 33 · Maule 30 · Ñuble 21 · Biobío 33 · La Araucanía 32 · Los Ríos 12 · Los Lagos 30 · Aysén 10 · Magallanes 10.

Fuente: la división político-administrativa (346 comunas; SUBDERE), con Cabo de Hornos y Antártica como una sola alcaldía según Servel (RO 0156).

Verificación: contrasté la lista con el OCR de la RO 0156 de Servel. Coincide en Arica, Antofagasta, Atacama, O'Higgins, Ñuble, Biobío, Los Ríos, Los Lagos y Aysén. En las otras 7 regiones la diferencia es de 1 a 6 comunas y se explica por filas que el OCR no leyó (por ejemplo, Huara en Tarapacá). Queda rotulado: «verificado por OCR en 9 de 16 regiones».

### Fuentes que hay que agregar a `data/fuentes.json` (con fecha de corte 2026-11-30)
- `servel_cartilla_regionales_2024`: https://www.servel.cl/wp-content/uploads/2024/06/Cartilla-Informativa-Candidaturas-Independientes-Regionales.pdf
- `servel_cronograma_2024`: https://www.servel.cl/wp-content/uploads/2024/08/Cronograma-Elecciones-Regionales-y-Municipales-2024.pdf
- `servel_ro0156_concejales_2024`: https://www.servel.cl/wp-content/uploads/2024/03/RO_0156-Determina-numero-Concejales-a-elegir-2024.pdf
- `servel_segunda_gore_2024`: https://www.servel.cl/2024/11/24/boletin-informativo-de-resultados-preliminares-de-la-segunda-votacion-de-gobernadores-regionales/
- `calendario_2028_prensa`: Emol 17-nov-2025 (https://www.emol.com/noticias/Nacional/2025/11/17/1183253/calendario-elecciones-chile-2028-2029.html) y BioBioChile 15-dic-2025, como fuente secundaria. Debe llevar `verificado: false` hasta que Servel publique el cronograma 2028.

## 2. Cómo se juega (sin pantallas nuevas fuera de la de resultados, que es la misma de la elección)
- **Cuándo:** el motor ubica la semana que contiene la fecha (`leyes.json › intermedias › fecha`, ISO) contando desde `calendario.fecha_inicio_mandato`.
  - Con el mandato del 11-mar-2026, la primera vuelta cae en el día 964 de gobierno, que es la **semana 138**.
  - La segunda vuelta cae en el día 992, la **semana 142**.
  - Ningún número de semana va fijo en el código.
  - En un segundo mandato (carrera, reforma de reelección), la próxima es el último domingo de octubre de 2032, con la misma regla.
- **Antes:** desde 8 semanas antes, el día muestra un aviso: «Elecciones regionales y municipales en N semanas».
  - Lo que haces en esas semanas cuenta, porque el voto sale de tu aprobación regional al cierre de la semana de la elección.
  - No se agrega ninguna acción nueva: las cartas, la agenda y las balas ya mueven la aprobación regional.
- **El voto por región:**
  - Base: aprobación regional del gobierno, más el piso ideológico de esa región (voto duro, `PisoIdeologico`) y un ruido con semilla (la fila `campana.ruido_eleccion_regional` u otra propia).
  - El resto se reparte entre la oposición principal y otros (independientes y partidos menores), con proporciones en `leyes.json`.
  - Se sugiere que la luna de miel no aplique (ya terminó en la semana 13).
- **Gobernador:**
  - Si el más votado tiene 40 % o más, gana en primera vuelta (regla de Servel).
  - Si no, la región va a segunda vuelta entre los dos primeros, 4 semanas después. Ahí el oficialismo saca su aprobación regional de esa semana contra el 100 %, con medio ruido.
- **Alcaldías por región:** `round(alcaldías_región × curva(voto))`. La curva da un premio a la mayoría, porque en los municipios gana el más votado; por ejemplo, el voto elevado a 1,5 y normalizado. El exponente va en `leyes.json`.
- **Indicación del usuario (30-nov-2026), literal:** «considera que la aprobacion positiva puede aportar a mejorar la situacion o salir bien las eleciones de medio año». La aprobación alta debe premiar de forma visible:
  - el voto del oficialismo crece con la aprobación (nacional y regional);
  - con aprobación sobre el umbral de victoria, el gobierno tiene una ventaja clara para ganar gobernaciones y alcaldías;
  - una mitad de mandato ganada **mejora la situación**: capital y cohesión suben (dentro del tope de +2) y los gobernadores aliados aceleran la ejecución en su región (hasta +4).
  - La noche electoral lo dice en su «por qué»: «Tu buena aprobación (N %) empujó a tus candidatos».
- **Decisión del usuario (30-nov-2026, transmitida por la coordinadora):** efecto pequeño, **±2 en lo nacional y ±4 en lo regional**, y **sin «apoyar candidaturas»** en la primera versión (no hay acción nueva del jugador).
- **Efectos al conocerse los resultados** (todas las cifras van en `leyes.json › intermedias`, ilustrativas y rotuladas; topes: ±2 en los indicadores nacionales y ±4 en la aprobación o la ejecución de cada región):
  - **Mitad de mandato ganada** (alcaldías oficialistas ≥ un umbral, por ejemplo 50 %): capital y cohesión suben.
  - **Castigo en las urnas** (alcaldías bajo otro umbral, por ejemplo 35 %): capital y cohesión bajan, y la coalición se tensa.
  - **Por gobernador aliado:** la ejecución de obras en esa región sube un poco hasta el fin del mandato.
  - **Por gobernador opositor:** la ejecución baja un poco.
  - **Segunda vuelta:** los efectos de los gobernadores se aplican al resolverse la segunda vuelta, no antes.
- **Determinismo:** no hay decisión nueva del jugador, así que el resultado sale de la semilla y del estado. No hace falta una entrada de guardado nueva, a menos que el motor decida otra cosa. El resultado se guarda en `estado.intermedias` y entra a la huella y al resumen. Las huellas de oro cambian y hay que regenerarlas.

## 3. Lo que la pantalla necesita del motor (solo lectura)
- `motor.intermedias.proxima() -> Dictionary`: `{fecha_iso, turno, semanas_restantes, segunda_iso, turno_segunda}`, o `{}` si no queda ninguna en el mandato.
- `motor.intermedias.resultado() -> Dictionary`: `{}` hasta la semana de la elección; después (con `turno`, la semana en que se resolvió, y `aprobacion_nacional`, la de ese cierre):
  - `fecha_iso`, `vuelta` (1 o 2).
  - `regiones: [{id, voto_oficialismo, voto_oposicion, voto_otros, voto_duro, gobernador: "oficialismo" | "oposicion" | "otros" | "segunda_vuelta", segunda: {oficialismo, oposicion, ganador} o {}, alcaldias_oficialismo, alcaldias_total}]`.
  - `gobernadores_oficialismo`, `gobernadores_en_segunda`, `alcaldias_oficialismo`, `alcaldias_total` (345).
  - `veredicto`: "ganada" | "empate" | "castigo".
  - `efectos: [{ind, delta, por}]`, para el telón y el «por qué».
- El cierre de la semana de la elección agrega la línea al resumen (`resumen` del turno). Así el telón dice por qué cambió el capital («Capital −5: castigo en las elecciones municipales»).

## 4. La pantalla (sesión Visual, cuando el motor esté)
- **Aviso en el día** desde 8 semanas antes, en la línea de la fecha, como la píldora de la luna de miel.
- **Noche electoral:** se abre al terminar la semana de la elección, con la misma escenografía de la presidencial:
  - el mapa se pinta de la región más poblada a la menos poblada;
  - contadores «Gobernadores: N de 16» y «Alcaldías: N de 345»;
  - las regiones con segunda vuelta van rayadas en oro;
  - sello «TRIUNFO EN REGIONES», «RESULTADO DIVIDIDO» o «CASTIGO EN LAS URNAS»;
  - el porqué, con la aprobación regional y el piso.
- **Segunda vuelta**, 4 semanas después: solo las regiones que la tuvieron.
- **Gráfico del mandato:** marca dorada en cada semana electoral (ya preparado: `GraficoMandato.elecciones`).
- **Rótulo:** «Fechas y reglas de Servel; resultados ilustrativos de tu partida».

## 5. Estado (1-dic-2026)
- **Motor:** `sim/motor_intermedias.gd`, de Leyes+ahorro. La elección de gobernador es fragmentada (`fragmentacion_gobernador` 0,8) para que haya segunda vuelta.
- **API:** `resultado()` trae `turno`, `aprobacion_nacional` y `gobernadores_total`.
- **Ejecución:** el efecto nacional sobre las obras (riesgo de ejecución ±2) se mantiene y, desde el 1-dic-2026 (V3, `docs/DECISIONES.md` §CH), cada obra suma además el ajuste del gobernador de su región: −4 puntos de riesgo si es del oficialismo y +4 si es de la oposición (`leyes.json › intermedias › riesgo_regional_gobernador`; `MotorObras.prob_retraso`).
- **Pantalla:** `game/pantallas/pantalla_intermedias.gd`, con el puente `game/componentes/intermedias_ui.gd`.
  - La noche electoral se abre al cerrar la semana 138 (y la 142 si hay segunda vuelta), antes del resumen de la semana.
  - La píldora de la fecha avisa 8 semanas antes.
- **Prueba:** `tests/test_intermedias_ui.gd`, con el resultado simulado y partidas reales en las dos vueltas.
- **Video:** `tests/grabar_intermedias.gd`.
