# Resumen para ti — noche del 27-nov-2026 (actualizado el 30-nov-2026)
Escrito por la sesión «Leyes + ahorro». **Cada afirmación sobre lo que está hecho se verificó contra `origin/main` (hash entre paréntesis).** Lo que vive solo en otras ramas se marca «NO está en main» y no lo doy por hecho.

## 0. Lo que se fusionó en main el 30-nov-2026 (verificado contra `origin/main`, 9634146)
| Tu pedido o decisión | Estado en `main` |
|---|---|
| «haz las 4 y las eleciones a miedo tiempo en base al servel» + «1 y 2 si» + «la aprobación positiva puede aportar…» | **Hecho (PR-19):** elecciones regionales y municipales de mitad de mandato el 29-oct-2028 (semana 138) y segunda votación de gobernador 4 semanas después (semana 142), con reglas y fuentes de Servel; efecto pequeño (±2 nacional, ±4 por región); la aprobación positiva ayuda al voto; sin «apoyar candidaturas» (motor 44f743f, corrección de la segunda votación c24825c, aprobación positiva 1d0a1b9; noche electoral en pantalla 2f57c7e; `DECISIONES.md` §CB). La «ejecución regional» quedó como riesgo de ejecución nacional (tope ±2): las obras no tienen modificador por región |
| «siento que lo de las cartas de aprobación no funcionan bien…» | **Hecho:** los efectos de aprobación de las cartas tienen alcance nacional o regional y las cartas sin aprobación ahora la tienen (f2880c8, f26477a; `DECISIONES.md` §CA) |
| D27 y D22 (acepto tus recomendaciones) | **Hecho:** 3 cartas del plan pasan a quórum calificado, frase y mini biografía de los 75 candidatos del gabinete (c2c34b6) |
| D25 «descongela sectra» | **Hecho:** SECTRA lista 7 proyectos de Aysén y 4 de la Región Metropolitana con su fuente (af111eb) |
| Ajuste de afiliaciones (independiente dominaba) | **Hecho:** independiente +1,5 y existente +1,0 de aprobación (e8f2459; medición en `DECISIONES.md`) |
| Avisos legales y cifras ilustrativas | **Hecho:** como notas al pie y con el rótulo en fondos y baúl (3f6c26c, 5402fc5); auditoría de contenido contra `CLAUDE.md` §2 (51a0117) |
| Opción A (avisos automáticos y saltar semanas) | **NO se implementa** («dejalo»); el plan sigue en `PLAN_PRUEBAS_OPCION_A.md` por si cambias de idea |
| Dificultad difícil | No se toca |
| Bala de urgencia con el proyecto ya en «inmediata» | **Arreglado:** el mensaje ya no dice que no hay proyectos (3e75574) |

## 1. Qué pediste y qué quedó
| Tu pedido | Estado en `main` |
|---|---|
| Plan Estratégico convertido en cartas | Hecho: 16 cartas `plan_*` (27ced2a); anotado en `CLAUDE.md` (d30c4ad) |
| Test rápido de 3 preguntas, congelar `data/`, renderizador `gl_compatibility` | Hecho y anotado (d30c4ad; `project.godot` usa `gl_compatibility`) |
| Mapa del país más grande con zoom | Hecho (b9a09ec) y riel con las 16 regiones de norte a sur (1644057) |
| Gabinete menos «formulario» | Hecho: tablero de 25 puestos con tu opción A (fab29d1), fichas de contratación (ebd8503, 5826deb), el gabinete se elige tras ganar la elección (ba4f537); alias satíricos y retrato con canas (04e0798) |
| «Los movimientos deben poder guardarse… solo marcar los disponibles» | Hecho: ahorro con tope 10 (ed36340); la cabecera muestra solo los disponibles (51fa451); cerrar semana ya no pide confirmar (0c3a55e) |
| «Falta poder solicitar que se presenten leyes desde mi gobierno» | Hecho: agenda legislativa con urgencia simple (30 días), suma (15) e inmediata (6), etapas, delegación y máximo de 3 proyectos (8a80b1c); pantalla en «Congreso» (0c3a55e, cf618fd) |
| Elección con población por región | Motor (f220b36) y pantalla (c0e39bd) hechos |

Calidad: la última suite completa que corrí pasó en verde en 6e4d86d; después solo cambiaron pruebas y scripts (39e5c98) y la interfaz de otras sesiones, que no volví a correr entera.

## 2. Qué necesito que decidas (mi recomendación en una línea)
1. **D1/D26 · duración — DECIDIDA: mantener las 208 semanas.** La mejora barata «A» (avisos automáticos y saltar semanas tranquilas) **NO se implementa** (tu «dejalo» del 30-nov); el plan queda en `PLAN_PRUEBAS_OPCION_A.md`. Antecedente: un teléfono real da ≈ 2,2 min por semana: un mandato son ≈ 7,6 h (≈ 22 sesiones de 20 min), no 20 minutos. Con D1 decidida, el turno de 2 semanas y las dos legislaturas de `PROPUESTA_D1_D26.md` quedan descartados por ahora. Ojo: la cifra viene de una sola partida (65 acciones y turno 9 en 20 min); el informe ya está en main (`PRUEBA_CERRADA_INFORMES.md`).
2. **D21 · reformas 4/7 del plan** pasan en 88–100 % de los casos (muy fáciles). **DECIDIDA el 30-nov:** se dejan como están y se decide con partidas de personas.
3. **D27 · quórum de las 3 cartas del plan: HECHO el 30-nov** (quórum calificado, c2c34b6).
4. **D17 · `data/` congelado.** Se descongelaron solo las filas que tú autorizaste (ahorro, agenda, balas y presupuesto, ruido regional, piso y luna de miel, intermedias, alcance de la aprobación de las cartas, SECTRA, afiliaciones, quórum y textos del gabinete); cada cambio descarta los guardados de los testers. *Recomiendo* mantener el congelamiento para todo lo demás.
5. **D23/D24 · ruido regional y Congreso por geografía.** *Recomiendo* esperar a la prueba cerrada. **Piso nacional de aprobación — DECIDIDO: 20 % «si funciona, pudiendo romperse»; si rompe el balance, vuelta a 5 %** **YA está en main** (PR #10, 4ef6831, junto con la «luna de miel» de 13 semanas; `DECISIONES.md` §BW, `leyes.json › luna_de_miel`); si el balance se rompe, la vuelta a 5 % es un cambio de una fila de `data/`, que hoy está congelado y exige tu autorización. **El «ruido regional = 6» SÍ está en main** (`data/leyes.json › ruido_eleccion_regional`, autorizado por el usuario; oros regenerados, commits fb7d490 y 895c8ed).
6. **Orden de fusión de los PR #11 → #12 → #10.** **El #11 YA está fusionado en main** (df36780; trae las balas de plata y la instantánea que guarda la memoria del director de eventos, 980ca82); el guardado está hoy en `VERSION` 4. **El #10 (piso 20 % y luna de miel) también está fusionado.** Queda sin fusionar el #12: *recomiendo* fusionarlo y volver a pasar la suite completa.
7. **D22 y D25: HECHOS el 30-nov** (textos del gabinete y SECTRA de la RM y Aysén). Sigue pendiente solo el **retrato** de los candidatos, hasta resolver las licencias del arte.
8. **Pendientes a revisar por ti (los dejaste así el 1-dic; no se aplica nada):**
   - **D28 · fuentes de Servel de las intermedias:** ya están en `data/fuentes.json` (44f743f; la de 2028 sin verificar contra el texto oficial). *Recomiendo* dejarlas y darla por cerrada.
   - **D29 · verificar contra el texto oficial las 4 fuentes que sostienen reglas** (`cpr_chile_2026`, `ley_18603_partidos`, `ley_19039_marcas`, `servel_elecciones_2025_zip`). *Recomiendo* hacerlo antes de la prueba cerrada ampliada (BCN bloquea el acceso desde las sesiones: lo haría una persona).
   - **«Propio +0,5»:** fundar partido queda ≈ 16 puntos bajo las otras afiliaciones en difícil. *Recomiendo* dejarlo así hasta tener datos de personas.

## 3. Riesgos que conozco
- **Ritmo:** probablemente demasiado lento para «sesiones de 20 minutos» (ver 1). `CLAUDE.md` §2 y varias páginas aún dicen 20 minutos y «5 movimientos»: lista en `AUDITORIA_NUMEROS_27NOV.md`; no toqué `CLAUDE.md` sin tu autorización.
- **Balance solo medido con bots** (150 partidas por celda, 3 afiliaciones × 3 dificultades × 4 bots, sobre `main` con intermedias, piso, luna de miel y afiliaciones ajustadas, 30-nov). Elecciones ganadas por el bot «codicioso»: fácil 100 % en las tres afiliaciones; normal 96 % (fundar partido), 99 % (independiente), 100 % (entrar a un partido); difícil 51 %, 67 % y 67 %. El bot «humano» (el más parecido a un jugador sin optimizar) gana 81–93 % en normal y 29–45 % en difícil. Caída por crisis del gobierno entre quienes ganan: «codicioso» 9–21 % (máximo 21 %: entrar a un partido en fácil), «humano» 7–12 %, «estratega» 8–12 %, «completo» 0 % en todas. Ninguna celda queda fuera de las bandas de `test_balance`. Nada se midió con jugadores reales.
- **Guardados:** los cambios de datos y reglas de hoy descartan las partidas guardadas anteriores (huella de datos). Sin testers aún, no hay pérdida real.
- **Lo constitucional no está verificado:** `bcn.cl` bloquea el acceso; Art. 25/66 y 229 proyectos reales siguen sin verificar (`VERIFICACION_CONSTITUCIONAL.md`).
- **Rendimiento en teléfono no medido** (30 fps y 800 MB son de un PC).
- **Cupo de la agenda:** lo corregí hoy (6e4d86d); antes lo llenaban las leyes de la mano y la función quedaba inutilizable. Si ves «Agenda llena» con la agenda vacía, avisa.
- **Pruebas de la otra sesión de búsqueda** (`fuzz_ahorro`, `fuzz_agenda`, `test_agenda_limites`) siguen en su rama, no en main.
