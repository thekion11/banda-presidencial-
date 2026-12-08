# Diseño: el Congreso sale de la elección (decisión 3, #190)

Decisión del dueño (7-dic-2026), cita literal de la respuesta 3: «3 si pero primero hagamos un intento igual de ser asi entonces el juego deberia emprezar antes de las semanas de elecio es y se deberia de estructurar mucho mas lo de los partidos».

Lectura: se hace **un intento** por etapas pequeñas. El Congreso del gobierno deja de ser un número fijo que se hereda de la afiliación y pasa a salir de la misma elección del 16-nov-2025; más adelante el juego empezará antes de la campaña (etapa previa de partido y candidaturas) y el partido tendrá estructura propia.

## 1. Reglas reales verificadas

| Regla | Dato real | Fuente (`data/fuentes.json`) |
|---|---|---|
| Sistema | Proporcional inclusivo desde 2017 (fin del binominal) | `ley_20840_sistema_electoral` |
| Cámara | 155 diputados en 28 distritos de 3 a 8 escaños, todos se renuevan cada 4 años; el Servel actualiza el reparto cada 10 años según el último censo (art. 189) | `ley_20840_sistema_electoral`, `loc_18700_votaciones`, `bcn_siit_distritos_2015` |
| Senado | 50 senadores en 16 circunscripciones (una por región) de 2 a 5 escaños, mandato de 8 años, renovación por mitades cada 4 años | `ley_20840_sistema_electoral` |
| Renovación 2025 | Circunscripciones impares: Arica y Parinacota (2), Tarapacá (2), Atacama (2), Valparaíso (5), Maule (5), La Araucanía (5) y Aysén (2) = 23 senadores. En 2029 votan las otras 9 regiones: Antofagasta (3), Coquimbo (3), Metropolitana (5), O'Higgins (3), Ñuble (2), Biobío (3), Los Ríos (3), Los Lagos (3) y Magallanes (2) = 27 senadores (elegidos en 2021) | `prensa_senado_2025_regiones`, `bcn_siit_distritos_2015` |
| Redistribución 2029 | Res. O 129 del Servel (16-abr-2026, Diario Oficial 18-abr-2026), por el Censo 2024: rige desde la elección de 2029 | `servel_res_o129_2026`, `lyd_tp1734_escanos_2029` |
| Escrutinio | Método D'Hondt: primero se reparten los escaños entre listas (pactos) por cifra repartidora; dentro de la lista, entre partidos y luego a los candidatos más votados | `loc_18700_votaciones` |
| Cuota de género | Ninguno de los dos sexos puede superar el 60 % de las candidaturas declaradas por cada partido (a nivel nacional); su incumplimiento rechaza todas las candidaturas del partido | `ley_20840_sistema_electoral` |
| Financiamiento | La misma ley crea un aporte fiscal por voto obtenido a los partidos y candidatos (cifras del juego: ilustrativas) | `ley_20840_sistema_electoral` |
| Fechas Servel 2025 | Inscripción de candidaturas hasta el 18-ago-2025; elección presidencial y parlamentaria conjunta el 16-nov-2025; segunda vuelta 14-dic-2025; el nuevo Congreso asume el 11-mar-2026 | `servel_elecciones_2025` |

Diputados por región (suma de sus distritos, Ley 18.700 tras la Ley 20.840): Arica 3, Tarapacá 3, Antofagasta 5, Atacama 5, Coquimbo 7, Valparaíso 16 (D6 y D7), Metropolitana 47 (D8 a D14), O'Higgins 9, Maule 11, Ñuble 5, Biobío 13, La Araucanía 11, Los Ríos 5, Los Lagos 9, Aysén 3, Magallanes 3 = **155**.

Desde 2029 (Res. O 129/2026, por distrito D1 a D28: 3, 3, 6, 3, 8, 8, 8, 8, 8, 8, 8, 8, 6, 8, 5, 3, 7, 3, 4, 8, 6, 3, 6, 3, 3, 5, 3, 3): Arica 3, Tarapacá 3, Antofagasta 6, Atacama 3, Coquimbo 8, Valparaíso 16, Metropolitana 54, O'Higgins 8, Maule 10, Ñuble 4, Biobío 14, La Araucanía 9, Los Ríos 3, Los Lagos 8, Aysén 3, Magallanes 3 = **155**. El juego usa esta tabla (`diputados_por_region_2029`) desde el ciclo 2 de la carrera.

Senadores por circunscripción: Arica 2, Tarapacá 2, Antofagasta 3, Atacama 2, Coquimbo 3, Valparaíso 5, Metropolitana 5, O'Higgins 3, Maule 5, Ñuble 2, Biobío 3, La Araucanía 5, Los Ríos 3, Los Lagos 3, Aysén 2, Magallanes 2 = **50**.

**Verificación (7-dic-2026).** Diputados 2017-2025 por distrito: tabla 1 de `bcn_siit_distritos_2015` (BCN, los 28 distritos con sus comunas), confirmada distrito por distrito con la columna «Ley 18.700 del 2015» de `lyd_tp1734_escanos_2029` y, para los 12 distritos que no cambian, con `servel_res_o129_2026`; las sumas por región coinciden con `leyes.json`. Senadores: tabla 5 de `bcn_siit_distritos_2015` (Biobío 5 antes de la Ley 21.033 de 2017, que lo divide en Biobío 3 y Ñuble 2; total 50). Regiones de 2025 y sus 23 escaños: `prensa_senado_2025_regiones` (la suma de sus escaños según la tabla del BCN da 23); las 9 restantes suman 27. No se pudo leer de forma automática el texto de Ley Chile (`loc_18700_votaciones`, queda `verificado_contra_texto: false`) ni las páginas de senado.cl y servel.cl (403); la resolución del Servel sí se leyó en el Diario Oficial. Resultado: los datos de 2025 estaban bien; faltaba la redistribución 2029, que ahora se aplica desde el ciclo 2.

**Etapa 6 (8-dic-2026, §EC):** la Cámara ya se reparte por los **28 distritos reales** (D'Hondt en cada uno, con sus escaños de 2017-2025 o los de 2029). Como el juego no tiene voto por distrito, cada distrito toma el voto regional de la lista más un desvío ILUSTRATIVO determinista de hasta `ruido_puntos` (centrado: el promedio ponderado por escaños sigue siendo el regional). Las candidaturas de la región se reparten entre sus distritos por D'Hondt sobre el tope real de cada distrito (escaños + 1). El Senado sigue por región, que es su circunscripción real. Lo que sigue es el texto de la etapa 1.

Simplificación declarada (etapa 1): el juego reparte por **región** (suma de los distritos) y no por los 28 distritos, porque el voto del juego ya es regional (`sim/voto_regional.gd`). Es una aproximación: D'Hondt sobre una magnitud mayor es algo más proporcional que sobre los distritos reales.

## 2. Qué cambia en el flujo

Hoy: afiliación → campaña (8 semanas) → elección presidencial (1ª y 2ª vuelta) → gabinete → gobierno, con escaños fijos según la afiliación (0 para partido propio e independiente; los del partido × 2 para quien entra a uno).

Objetivo: **afiliación → etapa previa → campaña → elección conjunta → gobierno**.

- **Etapa previa** (nueva, etapa 3 del plan): empieza **8 semanas antes** de la campaña, en la semana del 27-jul-2025 (21 días antes del cierre de inscripción del 18-ago-2025 y 8 semanas antes del 21-sep-2025). Se arma la directiva, se juntan militantes, se inscriben candidaturas parlamentarias por región (respetando la cuota 40/60) y se firman pactos electorales. 8 turnos semanales con la misma UI de mapa y mano.
- **Campaña** (sin cambio de duración): 8 semanas; la lista parlamentaria arrastra o resta votos según el candidato presidencial.
- **Elección conjunta** (etapa 1, esta entrega): en la 1ª vuelta se votan Presidente, los 155 diputados y la mitad del Senado que toca. La 2ª vuelta es solo presidencial.
- **Gobierno**: el Congreso inicial es el que salió de la elección; las intermedias no cambian el Congreso (en Chile no hay parlamentarias a mitad de mandato).

## 3. Modelo de partido ampliado (etapas 2 a 5)

```
partido = {
  ... lo de hoy (ideología, emblema, lema, base social),
  directiva: {presidencia, secretaria_general, tesoreria}  # figuras ficticias, cada una con un rasgo
  militancia: int  # miles ilustrativos; la ley exige un mínimo para constituir partido (se citará al implementar)
  candidatos: {region_id: {cupos, mujeres, hombres, figura}}  # cupos ≤ escaños de la región + 1 (regla real: magnitud + 1)
  pacto: id de lista (con qué partidos ficticios de coalicion.json va en lista)
  finanzas: {aporte_fiscal_por_voto, gasto_campana}  # ilustrativo
}
```

## 4. Datos en `data/leyes.json`

Fila nueva `congreso_electo` (etapa 1):

- `activo`: interruptor.
- `diputados_por_region`, `senadores_por_region`: los datos reales de arriba (diputados de 2017 a 2025).
- `diputados_por_region_2029` y `ciclo_redistribucion` (2): reparto del Servel por el Censo 2024, usado desde ese ciclo (`EleccionParlamentaria.diputados_del_ciclo`).
- `renovacion_senado`: `impar` (2025, ciclos impares de la carrera) y `par` (2029, ciclos pares).
- `arrastre_lista`: fracción del voto presidencial regional que obtiene la lista parlamentaria propia (ilustrativo, 0,8).
- `reparto_rivales`: cómo se reparte el resto del voto entre las listas rivales (ilustrativo, 3 listas).
- `senado_heredado_fraccion`: en la primera elección, qué fracción de los escaños de la afiliación se considera elegida en 2021 (la mitad que no se vota); ilustrativo.

Etapas siguientes: `etapa_previa` (semanas = 8, costos de inscripción, mínimo de militantes, cuota de género 0,6) y `financiamiento_partidos` (aporte por voto ilustrativo).

## 5. Guardado

- **Etapa 1: sin versión nueva.** El reparto es un cálculo determinista (no usa el azar de la partida) a partir del voto regional de la 1ª vuelta, que ya se reproduce desde la entrada `eleccion`. Se guarda solo en `estado.extra["congreso"]`, que se recalcula al reproducir. Igual que cualquier cambio de balance, un guardado anterior reproducido con estas reglas da otro Congreso y otra huella (se descartan como siempre que cambia `data/`).
- **Etapa 3 (etapa previa): versión 12** con las entradas nuevas (`inscribir`, `pacto`, `directiva`). Migración: un guardado de versión ≤ 11 no tiene etapa previa; se carga empezando en la campaña con candidaturas automáticas (una por región, cuota cumplida) y sin pacto, que es exactamente el comportamiento de la etapa 1.

## 6. Tiempo por turno

La elección parlamentaria se calcula **una vez** por elección (16 regiones × D'Hondt de ≤ 47 escaños y 4 listas: < 1.000 operaciones), fuera del turno semanal. Las votaciones del Congreso leen dos enteros guardados en `estado.extra`. El límite de 1,2 ms por turno (`tests/test_rendimiento.gd`) no cambia. La etapa previa agrega 8 turnos con el mismo ciclo; el costo por turno es el de campaña.

## 7. Plan por etapas

| Etapa | Contenido | Estado |
|---|---|---|
| 1 | Elección parlamentaria conjunta: D'Hondt por región con el voto regional de la 1ª vuelta; diputados (155) y mitad del Senado que toca; los escaños propios del gobierno salen de ahí y reemplazan los fijos de la afiliación (`sim/eleccion_parlamentaria.gd`, `leyes.json › congreso_electo`) | **HECHO (7-dic-2026)** |
| 2 | Mostrar el resultado parlamentario en la pantalla de la elección (hemiciclo por región, escaños ganados) | **HECHO (7-dic-2026)**, `game/pantallas/pantalla_congreso_electo.gd`, DECISIONES §DR |
| 3 | Etapa previa de 8 semanas antes de la campaña (desde el 27-jul-2025): inscripción de candidaturas hasta el 18-ago-2025, cuota de género 40/60; guardado versión 13 con migración (la 12 la tomó la ADP) | **HECHO (8-dic-2026)**, `sim/etapa_previa.gd`, `game/componentes/panel_inscripcion.gd`, `leyes.json › etapa_previa`, DECISIONES §DZ. Pactos y directiva quedan para las etapas 4 y 5 |
| 4 | Pactos electorales con partidos ficticios de `coalicion.json` (lista común: suman votos para el D'Hondt y reparten escaños dentro del pacto) | **HECHO (8-dic-2026)**, `sim/etapa_previa.gd` (pactar), `game/componentes/panel_pactos.gd`, `leyes.json › pactos_electorales`, guardado versión 14, DECISIONES §EA |
| 5 | Partido estructurado: directiva, militancia, candidatos por región con figura, financiamiento ilustrativo (aporte por voto) | **HECHO (8-dic-2026)**, `sim/partido_estructura.gd`, `game/componentes/panel_partido.gd`, `leyes.json › partido_estructura`, guardado versión 15, DECISIONES §EB |
| 6 | Reparto por los 28 distritos reales (requiere voto por distrito o una regla de reparto dentro de la región) | **HECHO (8-dic-2026)**, `EleccionParlamentaria.por_distritos`, `leyes.json › distritos_electorales` (28 distritos con comunas y escaños 2017-2025 y 2029), detalle por distrito en `pantalla_congreso_electo.gd`, DECISIONES §EC. Senado sin cambio: 16 circunscripciones = regiones |
