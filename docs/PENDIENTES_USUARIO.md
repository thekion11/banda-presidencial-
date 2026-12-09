# Pendientes (actualizado el 1-dic-2026)

> Todo lo aceptado (del usuario y de Claude) está registrado en `docs/DECISIONES.md`.

Este archivo lo mantiene Claude. Lo que depende del usuario queda en «Necesito del usuario» y **no detiene** el trabajo: se sigue con la sección «Para hacer yo».

## Necesito del usuario (no bloquea nada de lo demás)
> Resumen de cierre de la segunda sesión (2-dic-2026): `docs/ENTREGA_FINAL.md`. Lo nuevo por revisar está en la tabla «Datos del mundo por revisar» (M1 a M4), al final.

| # | Qué | Por qué lo necesito | Estado |
|---|---|---|---|
| U1 | Probar el APK en el teléfono: fps, RAM, toques (zoom, arrastre y pulsación larga del mapa), teclado en los campos de nombre | Es lo único que no se puede medir aquí (hitos de las fases 1 y 2) | Pendiente |
| U2 | Tamaño del gabinete | DECIDIDO el 25-nov-2026: el de la vida real (25 ministerios) con relleno automático | Hecho |
| U3 | Decidir si quien no promete nada en campaña recibe legado completo y si una ley de 7 días debe resolverse en 1 cierre o en 2 | Reglas de diseño | Resuelto el 8-dic-2026: legado reducido y 1 cierre (§ED) |
| U4 | Revisión legal por un abogado chileno: alias satíricos de políticos reales, nombres de partidos, imágenes y textos, aviso de ficción | Mayor riesgo de bloqueo para publicar (informe de mercado) | Pendiente |
| U5 | Confirmar con Metro S.A. (metro.cl bloquea consultas automáticas): hex oficiales de L2, L3, L4, L4A, L5, L6 y L9, nombres definitivos de las estaciones de las líneas futuras, día exacto de cada apertura, color oficial de la Línea A | 8-dic-2026 (§EH, §ES): fechas por tramo registradas; **colores resueltos con la ficha de colores de Metro aportada por el dueño (§ES):** L1 #e32731 (PANTONE 186), L7 #888a8c (Cool Gray 8) y L8 #e65a0a (PANTONE 166) aplicados; familias de L2–L6 y L9 confirmadas, se mantienen los hex de OSM/Wikipedia; Línea A sin color oficial: gris provisional #9e9e9e en `metro_oficial.json` (no se dibuja aún; ícono de avión pendiente). Siguen abiertos: hex de L2–L6 y L9, nombres de estaciones de L7/L8/L9 (OSM), días de apertura; diferencias del mapa del dueño en `metro_oficial.json › mapa_dueno`, sin aplicar | Pendiente (parcial) |
| U6 | Licencias de uso comercial del arte: Gemini, Canva, Figma, Copernicus/OSM (atribuciones) | No se publica arte sin licencia confirmada | Pendiente |
| U7 | Generar en Gemini las 13 categorías y la portada vertical cuando renueve el cupo (prompts en `docs/ARTE_PROMPTS.md`) | Estilo mezclado entre el arte antiguo y el nuevo | Pendiente (cupo) |
| U8 | `main` ya existe (creada el 24-nov-2026 con todo el trabajo); falta ponerla como rama por defecto en GitHub (Settings → Branches) y protegerla | **DECIDIDO el 8-dic-2026 (§EF punto 12, «12 a»): se protege `main`.** Desde aquí no se pueden cambiar los ajustes del repositorio: lo hace el dueño en Settings → Branches (regla de protección para `main`) | Usuario (en Settings) |
| U9 | Modelo de monetización | **DECIDIDO el 1-dic-2026: video voluntario con recompensa** (+0,3 de aprobación por video, con topes; `docs/DECISIONES.md` §CK). La mecánica está hecha y **apagada**. Falta de tu lado: cuenta e identificadores del proveedor de anuncios (por ejemplo AdMob), exportar con Gradle, y actualizar la política de privacidad y la declaración de datos de Play (con anuncios la app pide Internet y usa un identificador de publicidad; revisar con el abogado) | Decidido; pendiente la parte del proveedor |
| U10 | Google Play, prueba cerrada con 12+ testers y keystore de release | En pausa por instrucción del usuario | Pausado |

## Para hacer yo (actualizado tras tu «hazlo todo»)
Hecho el 24-nov-2026: fuzzing en CI, mapa de Chile con caché, reglas de disponibilidad en un solo lugar, títulos cortos (P11), cartera con buscador, PR-01 (dificultad, afiliación, «como la última vez»), PR-05 (rellenar gabinete), PR-06c (continente y vecinos vivos), consecuencias visibles por carta, finales variados (9 epílogos) y hitos del mandato en la pantalla de fin. El tutorial ya es corto (5 pasos).
En curso, en este orden: PR-09 estadísticas de cartas → PR-08 ministros con peticiones → PR-02 arrastrar cartas al mapa → PR-07 eventos externos → PR-11/12/13 cierre, reelección y oposición → PR-14 → PR-17 balas de plata → PR-18 presupuesto → PR-19 a PR-23 → PR-24 marco de actores. PR-10 (campaña narrativa), PR-15 y PR-16 (apariencia y habilidades) después. Medición D1/D7 espera tu decisión U9.

## Pendientes registrados al cierre del 1-dic-2026 (sesión visual; pedido del usuario: «eso dejalo como pendintes registrados»)
| # | Qué | Estado hoy | Para retomarlo |
|---|---|---|---|
| V1 | Mostrar la **frase y la biografía** de cada candidato a ministro en su ficha del gabinete | **Hecho el 1-dic-2026**: al tocar un candidato, el pie de la ficha muestra su rasgo, su frase y su biografía (ficticias, `data/ministros.json`) y qué cambia si lo nombras | `TableroGabinete.texto_previa`, `tests/test_ficha_ministro.gd` |
| V2 | **Informe nuevo del teléfono** para confirmar los fps después de las mejoras de rendimiento (mapa con caché durante el gesto, vigía que apaga el MSAA del 3D) | El último informe (27-nov, V2248) dio 34 fps de mínimo, antes de las mejoras | El usuario pega un nuevo «Informe de prueba» desde el APK; guía en `docs/MEDICION_TELEFONO.md` |
| V3 | **Efecto regional de los gobernadores sobre las obras** en las elecciones de mitad de mandato (el usuario pidió ±4 por región) | **Hecho el 1-dic-2026**: cada obra suma −4 o +4 puntos de riesgo según el gobernador de su región (`docs/DECISIONES.md` §CH); el efecto nacional ±2 se mantiene | `sim/motor_obras.gd`, `tests/test_gobernadores_obras.gd` |

## PR-01 Dificultad (implementada con valores por defecto, ajustable)
- Fuente: `docs/PROPUESTAS.md` PR-01; presets en `data/leyes.json` bloque `dificultad` (umbral_delta, aprobacion_inicial, desgaste). Selector en la pantalla de fundación del partido; se guarda en `partido["dificultad"]` y se reproduce.
- Calibración vs bot codicioso (24 semillas, elección ganada): fácil 24, normal 18, difícil 12 (`tests/test_dificultad.gd`). Un humano suele ser peor que el bot: confirmar con prueba real (U1).
- Pendiente de decidir (usuario): beneficio de jugar "independiente" y afiliación a partido existente (siguiente paso de PR-01).
- Mapa de Chile: geometría triangulada una sola vez por ejecución (cache estática en MapaChile); resuelto.
- Balance fuera del código: fórmulas de indicadores iniciales del partido movidas a data/ideologia.json (bloque inicio). PR-05 sigue esperando tu «hazlo» (y la decisión U2).

## PR-01 Afiliación (implementada con valores por defecto, ajustable en `data/leyes.json` bloque `afiliacion`)
- Tres caminos: fundar partido propio (flujo anterior), candidatura independiente (+4 aprobación, bancada ×0,6, mínimo 4) o entrar a un partido ficticio (hereda ideología desplazada por 3 posturas, bancada = escaños del Senado ×2, cohesión +5; ese partido deja de ser aliado). `test_afiliacion.gd`.
- Decidido el 8-dic-2026 (§ED): el partido que «pide poder y castiga» (exigencia de cargos) y el beneficio del independiente («menos dependencia»). Falta: balance 3×3 con bots por afiliación (hoy solo la dificultad está calibrada). «Continuar como la última vez»: hecho (botón «Nueva partida como la última vez» en el menú; guarda el último partido fundado en user://ultima_config.json).
- Interfaz: ya no muestra conteos ni números de página internos (cartera, gabinete, SECTRA) ni el número de boletín.

## PR-05 Rellenar el gabinete (hecho el 24-nov-2026 tras tu «hazlo»)
- Botones «Equilibrado» y «Máxima eficacia» en la pantalla de gabinete: completan solo los vacíos, nunca pisan lo escogido, explican el porqué y se pueden deshacer. Pesos en `data/leyes.json` → `gabinete.relleno`. Prueba en `test_gabinete.gd`.
- Pendiente: que «Máxima eficacia» cueste capital político o cohesión (hoy solo cambia el criterio), y ~~los candidatos recreados desde personas reales~~ (**descartado el 8-dic-2026, §EF punto 2: solo candidatos ficticios**; ver PR-05b): no se implementó porque requiere investigación de fuentes y revisión de un abogado (U4).

## PR-06c Mapa del continente (primera etapa hecha el 24-nov-2026 tras tu «hazlo»)
- Hecho: botón «Continente» en la pantalla Nación: Sudamérica en 2D (Natural Earth 1:50m, dominio público, `tools/geo/sudamerica.py` → `data/geo/sudamerica.json`, 19 KB), países coloreados por relación con Chile (`data/vecinos.json`, cifras ilustrativas) y tres potencias como íconos (EE. UU., China, UE). Toca un país para ver su relación. Malvinas no se dibuja; aviso «mapa ilustrativo»; fuente y crédito registrados.
- Pendiente (requiere balance y tu confirmación de las dos recomendaciones): vecinos «vivos» (crisis y elecciones propias con contagio a Chile, con semilla), cartas de política exterior arrastradas sobre un país, líneas/pines de proyectos internacionales, 2,5D (relieve y paralaje). Tocar el motor cambia los hashes de oro y exige recalibrar; por eso va como etapa aparte.
- Revisión legal (U4): fronteras y reclamos del mapa.

## PR-06c segunda etapa: vecinos «vivos» (hecha el 24-nov-2026)
- 8 eventos de vecinos (crisis cambiaria y acuerdo energético con Argentina, tensión por el gas con Bolivia, elecciones en Perú, migración desde Venezuela, auge comercial con Brasil, cumbre del Pacífico con Colombia, acuerdo con Uruguay) en `data/eventos.json` con campos `pais` y `relacion_delta`; salen por el sorteo con semilla y afectan a Chile con la misma maquinaria de eventos. La relación que muestra el mapa del continente = base + eventos ocurridos en tu partida (`MotorEventos.relacion_exterior`, sin estado nuevo). Los negativos pesan menos (balance: crisis del bot activo 6,7 %).
- Los hashes de las pruebas de oro cambiaron a propósito (nuevos eventos en el sorteo).
- Sigue pendiente: cartas de política exterior arrastradas a un país, pines de proyectos internacionales y 2,5D; las elecciones propias de cada vecino con ventana fija.

## Ideas del análisis de mercado (autorizadas con tu «todo quiero todo»)
- Consecuencia visible por carta: HECHO. Al jugar una carta el aviso muestra lo que cambió («Aprob. +2 · Capital −3»). `Barras.resumen_cambios`.
- Siguientes (en este orden, una por ciclo): resumen de sesión con hitos, finales variados, tutorial corto, medición D1/D7 (esta última exige tu decisión de monetización/datos, U9, y la Ley 21.719).

## PR-09 Estadísticas de las cartas (primera etapa, 24-nov-2026)
- Hecho: el panel de detalle de la carta muestra su impacto (pequeño, mediano o grande; umbrales en `data/leyes.json` → `impacto_carta`) y si pasa por el Congreso (`FichaCarta`).
- Pendiente (más grande, requiere rebalancear con bots): efectos diferenciados por sector y tipo de carta, efectos a futuro («sube cohesión hoy, baja fiscal en 8 semanas»), texto de sabor por carta. Las 1.685 cartas reales se generan por plantilla; cambiar la plantilla en `tools/` y regenerar es el camino.

## PR-07 y PR-08: eventos con decisión (primera etapa, 25-nov-2026)
- Hecho: mecánica de eventos con opciones (`opciones` en `data/eventos.json`): el jugador elige entre 2-3 respuestas sin gastar movimientos; los efectos dependen de la respuesta; queda registrado (entrada `decision`, `estado.decisiones`) y se reproduce. 4 eventos externos (terremoto, caída del cobre, incendios, paro de camioneros) y 6 peticiones de ministerios clave (Hacienda, Salud, Educación, Seguridad, Obras, Energía). Si no respondes, el evento no aplica efectos. `test_decisiones.gd`. Los hashes de oro cambiaron a propósito.
- Pendiente: cadenas (una decisión desencadena algo 3-6 semanas después), crisis con cuenta regresiva, ventanas de oportunidad, retratos de ministros (arte), eventos propios de los otros 19 ministerios, mostrar al jugador qué ministro pide. Cada una necesita estado nuevo y rebalanceo con bots.

## PR-02 Arrastrar cartas (primera etapa, 25-nov-2026)
- Hecho: deslizar la carta elegida hacia arriba (≥ 70 px, más vertical que horizontal) desde la mano la juega; tocar «Jugar» sigue funcionando como respaldo. Si una capa (evento, tutorial) tapa la mano, el gesto no cuenta. Prueba en `test_ui_humo.gd`.
- NO hecho a propósito (contradice reglas congeladas hasta que lo confirmes): mover el botón de avanzar al centro y dejar vacía la esquina derecha (CLAUDE.md §5: botón principal siempre en la misma posición), soltar sobre una región del mapa para elegirla, soltar sobre el ícono de delegar, confirmación al terminar la semana con movimientos sin usar, sonido y vibración (no hay sonido en el juego; faltan efectos CC0). Decisiones (a)–(d) de PR-02 siguen abiertas.

## PR-11 / PR-12 / PR-13 (25-nov-2026)
- PR-11 hecho en parte: epílogo (finales variados), hitos y **resultado de la sucesión** (texto según aprobación final; umbrales en `leyes.json` → `sucesion`). Pendiente: bono de legado que pase a la próxima partida (requiere guardar progreso entre partidas: decisión de datos/privacidad, U9) y la puerta a una nueva candidatura.
- PR-12 (reelección): NO implementado. El artículo 25 de la Constitución debe contrastarse con el texto oficial antes de modelarlo (regla de CLAUDE.md §6) y hoy no está en `data/bcn/normas.json`; además exige un segundo mandato como sesión nueva con estado heredado. Necesito que confirmes si lo quieres como partida nueva heredada.
- PR-13 (oposición): NO implementado. Es un modo casi nuevo (verbos distintos: bloquear, fiscalizar, acusar, reconstruir el partido); conviene validar primero el modo de gobierno con personas (D-02).

## PR-17 Balas de plata (25-nov-2026)
- Hecho: 5 cartas únicas de «recursos extraordinarios» (urgencia legislativa, veto, DFL, plebiscito, estado de excepción) en `data/cartas.json` con `unica: true`: efectos fuertes y costo alto en capital político; entran al mazo normal y no se repiten. Prueba en `test_decisiones.gd`. Los hashes de oro cambiaron a propósito.
- Pendiente: reglas legales finas (el DFL no vale para materias vedadas, el plebiscito puede salir mal) y un mazo aparte de 3-5 cartas por mandato.

## Nota legal informal (consulta del usuario a Gemini, 25-nov-2026; NO reemplaza a U4)
Lo que el usuario recopiló, y cómo lo cumple el proyecto:
- Figuras históricas fallecidas: nombres y hechos de libre uso. Políticos vivos: la representación en su rol público suele protegerse por libertad de expresión e información **si no se difama ni se sugiere que patrocinan el juego**. → Mantener alias satíricos, aviso de ficción y cero afirmaciones de auspicio.
- Fotografías: la persona no es dueña del nombre, pero **la foto sí tiene dueño** (fotógrafo o agencia). → El juego no usa fotos de personas: solo ilustraciones propias/generadas y retratos de dominio público (Wikimedia Commons con licencia verificada).
- Banderas y escudos: símbolos públicos, sin derechos de autor comerciales; evitar usarlos como marca o logotipo y símbolos prohibidos por ley. → La bandera chilena aparece como ambientación, no como marca del juego.
- Marcas, armas comerciales, música con derechos y mapas propietarios requieren licencia. → Mapas propios/abiertos (OSM, Natural Earth), sin marcas reales; sonido solo CC0 cuando se agregue.
Sigue pendiente U4: revisión por un abogado chileno (esta nota es de una fuente general, no asesoría jurídica).

## PR-18 a PR-23, PR-10, PR-15, PR-16 (25-nov-2026, hechos con la mecánica de eventos con decisión)
- PR-18 Ley de Presupuestos: decisión anual programada (años 1 a 4) sobre qué priorizar (salud y educación, obras o austeridad). PR-19: decisión en las elecciones del año 2 y 4. PR-20: comisiones legislativas piden negociar (Hacienda) o citan a un ministro (Salud). PR-21 Contraloría: objeta un decreto (decreto de insistencia) y anuncia una auditoría. PR-22: Banco Central, Tribunal Constitucional y Fiscalía. PR-23: reportaje crítico y entrevista de fin de año. PR-10 campaña narrativa: 4 hitos programados (entrevista matinal, cabildo, entrevista de fondo, cierre) con decisiones. Todo en `data/eventos.json`; sorteo con semilla y replay.
- PR-16 habilidades: Negociador, Comunicador, Gestor o Economista al fundar el partido (suman a los indicadores iniciales; datos en `leyes.json` → `habilidades`). PR-15 apariencia: color del emblema (6 colores de la paleta). Retratos modulares del personaje quedan para cuando haya cupo de arte (U7).
- Pendiente de estas: pantallas propias de cada actor (hoy son decisiones en el overlay de evento), mini-juego de reparto de gasto por sector, conteo de votos animado (PR-19), presidentes de comisión con nombre y relación (PR-20), PR-24 marco de actores único (necesita estado por actor: lo haré al unificar ministros, aliados, instituciones y medios).
- Balance: con las decisiones el bot gana más elecciones; recalibré la dificultad difícil (umbral +1,2, aprobación −3, desgaste ×1,08): fácil 24, normal 22, difícil 11 de 24.

## PR-12, PR-13, PR-14, PR-24 (25-nov-2026)
- PR-12 reelección: carta «Reforma constitucional: reelección presidencial» (quórum de reforma, años 3 y 4, cuesta aprobación, cohesión y capital) y dos epílogos nuevos («Un segundo mandato» / «Quisiste quedarte…»). Es mecánica ILUSTRATIVA: el texto del artículo 25 sigue sin contrastarse con el oficial (bcn.cl devuelve 401 desde aquí); el juego no afirma la regla real. Un segundo mandato jugable como sesión heredada sigue pendiente.
- PR-13 oposición: «Pasar a la oposición» tras perder la elección → 4 escenas con decisiones (fiscalizar, acusación constitucional, reconstruir el partido, preparar candidatura) y un resultado según visibilidad, partido y alianzas (`leyes.json` → `oposicion`). Es un modo LIGERO: no hay Congreso ni cartas en oposición.
- PR-14 internos: sin cambios nuevos; ya muestran aviso por acción. Vincularlos a personas queda con PR-24.
- PR-24 marco de actores: NO hecho. Necesita estado por actor (relación de cada ministro, aliado, institución y medio) y unificar los eventos con decisión bajo un solo modelo; sin eso sería decoración. Es el siguiente paso grande y cambia hashes y balance.
- PR-08: los 25 ministerios ya tienen su petición (evento con decisión); 6 ministerios clave + 19 más. Los retratos siguen pendientes (U7).

## PR-24 Marco de actores (primera versión, 25-nov-2026)
- Hecho: los eventos con decisión de 25 ministerios, 2 comisiones, Contraloría, Banco Central, TC, Fiscalía y medios declaran su `actor` y cada opción un `relacion` (+1 apoyar, 0 negociar, −1 ignorar). `MotorEventos.relaciones_actores()` deriva la relación (50 ± 10 por decisión; `leyes.json` → `actores`) del registro de decisiones, sin estado nuevo, y la pantalla de fin muestra «Tu relación con los actores». Prueba en `test_decisiones.gd`.
- Pendiente: que la relación tenga consecuencias (p. ej. un ministro enojado renuncia, un medio hostil amplifica escándalos) y mostrarla durante la partida, no solo al final. Requiere rebalancear.

## Decisiones del usuario del 25-nov-2026 (hechas)
- **Gabinete real:** `leyes.json` → `gabinete.tamano = 25`. El gabinete por defecto es el relleno equilibrado sobre uno vacío (los 25). Quien quiere puede quitar y volver a elegir; «Rellenar» (equilibrado o máxima eficacia) completa los vacíos sin pisar lo escogido. Consecuencia de diseño: con los 25 ministerios todas las categorías de cartas quedan habilitadas; lo que decide ahora es quién ejecuta cada carta (delegación, bonos y riesgo de cada ministro) y la relación con cada actor. Balance recomprobado (bots: 90 % de elecciones ganadas por el bot activo; dificultad 24/22/11 de 24).
- **PR-02 completo:** el botón del medio es «Terminar semana · N mov» con confirmación si sobran movimientos; la esquina inferior derecha queda vacía; se juega deslizando la carta hacia arriba o tocándola dos veces; soltarla sobre el ícono izquierdo delega. Reglas de CLAUDE.md actualizadas. Falta (no pedido aún): sonido, vibración, animación de la carta sobre el mapa y soltar sobre una región concreta para elegirla en campaña.
- **PR-12, la pregunta precisa:** cuando la partida termine el mandato con la reforma de reelección aprobada y tu aprobación final sea alta, ¿quieres que el juego te ofrezca **continuar jugando un segundo mandato de 4 años en la misma partida** (con el mismo gabinete, partido y estado, otros 208 turnos), o prefieres que **solo aparezca el epílogo** como hoy? (Mi recomendación: continuar en la misma partida, porque conserva lo que construiste y evita guardar progreso entre partidas.) **DECIDIDO el 8-dic-2026 (§EF punto 1, «1 a»): sí; hecho** (`MotorMandato.continuar_segundo_mandato`, botón en la pantalla final).

## Verificación de cartas de proyectos reales (26-nov-2026)
De las 1.685 cartas reales, 639 (todas de proyectos públicos) siguen con `verificado: false`. No se marcan sin leer la ficha primaria; por archivo de `data/proyectos/`, sin verificar de cada total: `curados_rm` 40/93, `curados_norte` 27/59, `curados_centro` 49/56, `curados_energia_transporte` 24/70, `curados_sur` 18/56, `concesiones_vial` 23/66, `minsal_oncologico` 14/26, `curados_educ_viv` 13/75, `planes_y_gobierno_2026` 11/11, `concesiones_edificacion` 6/17, `concesiones_aeropuertos` 5/30, `metro_santiago` 4/4, `concesiones_seguridad` 3/9, `concesiones_agua` 1/6, `concesiones_salud` 1/13. Orden sugerido: primero las fichas MOP (se pueden contrastar contra concesiones.mop.gob.cl, que sí responde desde aquí), luego Minsal/Dipres y al final las de prensa. Mientras tanto la interfaz las rotula como cifras ilustrativas.

### Fichas del MOP (revisión del 26-nov-2026)
De las 39 fichas de concesiones MOP con `verificado: false`, **38 son concesiones ya terminadas** (`estado: terminado`, sin inversión publicada en la fuente) y **no generan cartas jugables**; no hay nada que contrastar para el juego. La restante, el **Sistema Nacional de Alerta Temprana de Tsunami** (licitación, 115 MUSD), no tiene región asignada y su página en concesiones.mop.gob.cl se arma con JavaScript (la ficha en HTML simple no contiene los datos), así que no se puede leer y contrastar con una descarga simple: su verificación pasa por la API de WordPress que ya es la fuente del dato, es decir, sería circular. Las ~600 cartas restantes sin verificar son de proyectos curados (`curados_*`, Minsal, planes de gobierno, Metro): ahí sí hace falta leer la fuente primaria de cada una (Dipres/Minsal/prensa), en el orden de la lista anterior.

## Medición en un teléfono real (26-nov-2026, riesgo declarado por «Diseño visual»)
En escritorio (render por software) el pico de memoria es de 578 MB y el costo de dibujo es de unos 3 a 5 ms por cuadro, pero **nada de esto se midió en un teléfono**. Faltan dos cosas que el escritorio no prueba: el costo de GPU con suavizado MSAA 2× y la nitidez y el peso de la caché del mapa urbano (una vista del tamaño de la pantalla, ≈ 1.000×1.300 px) en un teléfono de gama baja.
- **Qué hacer (10 minutos):** instalar el APK de depuración, jugar una semana, abrir el mapa urbano y el Comité 3D, y luego **Informe de prueba → Copiar informe** (trae el mínimo de cuadros por segundo, la memoria máxima, el modelo del teléfono y la versión). Meta: 30 fps estables y ≤ 800 MB.
- **Comparación:** `tests/medir_transiciones.gd`, `medir_cuadros.gd` y `medir_memoria.gd` dan las cifras de escritorio contra las que comparar.
- Pantallas bajas (360×640): **resuelto el 8-dic-2026 (§EF punto 6, «6 a»)**: la mano se achica al 82 % y el mapa del día pasa al 38,5 % del alto (antes 34,2 %; el 27 % de esta nota era de una versión anterior).

## Actualización de la verificación constitucional y de fichas (27-nov-2026)
Detalle en `docs/VERIFICACION_CONSTITUCIONAL.md`. **Verificado hoy:** primera vuelta 16-nov-2025, segunda votación 14-dic-2025 y regla de mayoría absoluta (página del Servel), asunción del 11-mar-2026 (Senado y Gob.cl), reforma constitucional 4/7 en ejercicio (cita literal de Art. 127) y 10 fichas del Minsal (hospitales de Panguipulli y Valdivia, 8 comunas del plan oncológico). **Sigue sin verificar y necesita al usuario:**
1. Texto del **Art. 25** (reelección; D11) y de los **incisos 2, 3 y 4 del Art. 66** (LOC, quórum calificado y ley simple) y de su inciso de leyes interpretativas: `bcn.cl` y `leychile.cl` responden 401 desde el entorno de desarrollo; aportar el PDF actualizado o abrir el acceso.
2. **229 de 639 proyectos públicos** sin verificar (lista por archivo en la verificación); cada lote de 10 exige leer su ficha primaria.
3. El inicio de campaña del 21-sep-2025 es una convención del juego (8 semanas antes de la primera vuelta); el umbral de victoria 52 y el piso de balotaje 38 son decisiones de balance, no derecho.
4. ~~Decidir si se regenera `cartas_reales.json`~~ **DECIDIDO y hecho el 8-dic-2026 (§EF punto 5, «5 b»):** regenerado con el generador actual (154 cartas con otra `disponibilidad`); cambia la huella.

## Pendientes registrados al cierre del 1-dic-2026 (escritorio y Windows; pedido del usuario: «regustra lo que falte»)
Contexto: Windows pasó a ser segunda plataforma (`docs/DECISIONES.md` §CE) y se rediseña un formato horizontal de escritorio (§CF). Los resultados de las investigaciones están en `docs/INVESTIGACION_PORT_PC.md`. «Usuario» = depende de una decisión o una prueba tuya.

| # | Qué | Estado hoy | Para retomarlo / quién |
|---|---|---|---|
| E1 | **Relieve del mapa en mayor resolución** (`data/geo/relieve.png`, 560×1200) | **Hecho el 1-dic-2026** (`docs/DECISIONES.md` §CG): `game/arte/relieve_2x.png` solo en Windows; mejora sutil a 1080p sin zoom. Antecedente: no confirmado que se vea pixelado en una laptop. Verificado por lectura: la imagen no entra en la huella de datos (`sim/datos.gd`), así que cambiarla no descarta guardados | Usuario: decir si lo ve pixelado (captura). Si sí: parametrizar `tools/geo/relieve.py` con factor k, generar `game/arte/relieve_2x.png` (1120×2400) y cargarlo solo en Windows con respaldo al original. Requiere acceso de red a `s3.amazonaws.com` (teselas Terrarium; hoy bloqueado en la sesión). Medir RAM con `tests/medir_memoria.gd` |
| E2 | **Rediseño horizontal de las pantallas que solo se estiran** | **Hechas**: día, Congreso, Gabinete (panel), menú, afiliación, capas (evento, votación, telón, elección, intermedias, cartera, informe, ajustes, créditos), hojas de delegar y balas, pausa; **Comité con su mapa** (mapa a la izquierda, variantes y ficha a la derecha) y **vista urbana** (mapa grande y obras a la derecha) y **hito de obra** (obra a la izquierda, fases y ficha a la derecha), 1-dic-2026. **fin** (titular a la izquierda, resumen a la derecha); 7-dic-2026: **test ideológico** (dilema y brújula a la izquierda, opciones a la derecha; ancho 1100 px) y **panel Nación** (lista de regiones en dos columnas, mapa más ancho). **Falta**: el formulario de fundación del partido (sigue en una columna centrada) y las pantallas de la integración grande en curso (empresas, personaje, habilidades, subsidios, acuerdos, tecnologías, Ley de Presupuestos) | `tests/captura_horizontal.gd` y `tests/captura_horizontal_pantallas.gd` dan las capturas; el patrón es `Disposicion.activa()`, `Disposicion.lado()` y `Disposicion.lienzo()`; pruebas `tests/test_horizontal_comite.gd` y `tests/test_horizontal_urbano.gd` y `tests/test_horizontal_hito.gd` y `tests/test_horizontal_partido.gd` |
| E3 | **Ajustes de escritorio**: ventana/pantalla completa/sin bordes, volumen de música y efectos, abrir la carpeta de guardados, borrar partida | **Hecho el 1-dic-2026**: sección «Escritorio» en Ajustes (solo Windows, segunda columna) con `game/componentes/ajustes_escritorio.gd` y `filas_escritorio.gd`; efectos con su propio bus «Efectos»; borrar pide un segundo toque; prueba `tests/test_ajustes_escritorio.gd`. No cubre el tamaño de la interfaz (E12) | Extender `game/pantallas/pantalla_ajustes.gd` con una sección solo para Windows; prueba nueva |
| E4 | **Tooltips al pasar el ratón, cursor de mano y clic derecho para ver la ficha de carta** | **Hecho el 1-dic-2026; ampliado el 8-dic-2026 (§EF punto 8, «8 a») con pista en todo botón e indicador (`PistasEscritorio`, `Barras.EXPLICA_INDICADOR`)** (solo Windows): cursor de mano en todo botón y carta, pista con título y costo al pasar el ratón sobre una carta, y clic derecho mantenido abre la ficha completa (`ManoUI._abrir_ficha_en`); prueba `tests/test_tooltips_escritorio.gd`. Faltan tooltips en otros elementos (indicadores, regiones) | `game/componentes/carta_ui.gd`, `mano_ui.gd`; sin pantallas nuevas |
| E5 | **Menú de pausa con Esc** (continuar, opciones, guardar y salir) | **Hecho el 1-dic-2026** (solo Windows): con el día a la vista y nada encima, Esc abre `PanelPausa` (Continuar, Opciones, Guardar y volver al menú, Guardar y salir); Esc de nuevo lo cierra; con un panel abierto Esc sigue volviendo al mapa. En Android sigue el doble Atrás. Prueba `tests/test_pausa_escritorio.gd` | `Main.atras` y `AtajosEscritorio` |
| E6 | **Comprobar el escalado en un PC real**: 16:10, ultraancho y DPI 125–200 % | Solo se probó en una ventana virtual (xvfb) a 960×540, 1280×720, 1366×768 y 1920×1080 | Usuario: abrir el instalador en su laptop y contar qué ve (ver `docs/WINDOWS.md`) |
| E7 | **Probar el instalador en un Windows limpio** (instalar, abrir, desinstalar) | El CI solo comprueba que compila, empaqueta y que el `.exe` arranca y cierra | Usuario |
| E8 | **Firma de código** (certificado OV) o Microsoft Store | **DECIDIDO el 8-dic-2026 (§EF punto 11, «11 a»): después, si el juego gana el fondo.** Hasta entonces sale sin firmar. El flujo ya firma si existen los secretos `WINDOWS_CERT_PFX_BASE64` y `WINDOWS_CERT_PASSWORD` (no probado con un certificado real); ver `docs/WINDOWS.md` | Diferido (fondo) |
| E9 | **Nombre real del editor** en el `.exe` y el instalador | **Hecho el 8-dic-2026 (§EF punto 10):** «The Kion» en `export_presets.cfg` (`company_name`, `copyright`) y `tools/windows/presidente.iss` (`AppPublisher`) | — |
| E10 | **Mando y Steam** | No se apunta a Steam por ahora (el usuario prueba en su laptop). El mando solo vale la pena si se apunta a Steam o Steam Deck; el gesto de deslizar cartas no tiene equivalente directo | Usuario: decidir si Steam |
| E11 | **Políticas de contenido** de Microsoft Store y Steam sobre sátira de personas reales, y clasificación por edad (IARC/PEGI) | No investigado a fondo: el informe no halló una regla específica y lo marca como inferencia | Revisar la política vigente antes de publicar; abogado chileno (U4) |
| E12 | **Opción «tamaño de interfaz» en Ajustes** | **Hecho el 8-dic-2026 (§EF punto 7, «7 a»):** selector Chica / Normal / Grande en la sección Escritorio de Ajustes (formato horizontal; `AjustesEscritorio.tamano_ui`) | — |
| E13 | **Animaciones de las pantallas horizontales** | Pasan `test_animaciones_completas`, `test_movimiento`, `test_segundo_plano` y `test_ciclo_vida`; se corrigió la entrada de las cartas. No se revisaron a ojo las de cada pantalla horizontal | Revisión visual en el PC |
| E14 | **Tarea diaria autónoma**: primera ejecución 1-dic-2026 03:23 (Chile) | No se sabe si la sesión automática podrá fusionar con `gh api`; si no puede, dejará el PR en borrador | Usuario: mirar el resultado (notificación push); `docs/FABLE_AUTONOMO.md` |
| E15 | **Atribución de la fuente del relieve** (Terrarium, AWS Terrain Tiles) | `docs/LICENCIAS.md` ya nombra la fuente y los archivos (incluido `relieve_2x.png`) y lista las fuentes probables, marcadas sin verificar | Confirmar la lista contra la página oficial de atribución (U6) |
| E16 | **PR #32 (formato horizontal)**: CI y fusión | **Hecho**: fusionado con el CI en verde, 1-dic-2026 | — |

## Datos del mundo por revisar (2-dic-2026, `docs/DECISIONES.md` §CX y §CY)
| # | Qué | Estado | Quién |
|---|---|---|---|
| M1 | **Situación de Chile en 20 organismos internacionales** con fuente secundaria (Wikipedia), porque el sitio oficial rechazó la consulta automática: OEA, OCDE, APEC, CELAC, BID, CAF, Mercosur, OIT, FAO, OIEA, Interpol, Corte IDH, CEPAL, BAII, AIE, G20, BRICS, OPEP, Prosur y Unasur (lista exacta: entradas `org_*` de `data/fuentes.json` con `verificado_contra_texto: false`) | Cargados en `data/mundo.json`; falta contrastarlos con el sitio oficial o con Cancillería | Usuario o revisor |
| M2 | **Años de ingreso vacíos** (FMI, CAF, CPTPP, OMS, OPS, FAO, Corte IDH, CEPAL, G77, BAII): no se verificaron y no se muestran | Se pueden completar con fuente. La membresía del FMI se verificó de forma indirecta (página del Banco Mundial) | Usuario o revisor |
| M3 | **Nombres de los países** — **DECIDIDO el 8-dic-2026 (§EF punto 9, «9 b»): la interfaz usa el nombre oficial largo (`nombre_oficial`), con el corto solo si no cabe**. Antes: nombres cortos (criterio editorial, p. ej. «Rusia», «Corea del Sur») y relaciones iniciales con Chile (cifras ilustrativas del juego) | Revisar si alguno incomoda o conviene cambiarlo | Usuario |
| M4 | **Fichas de instituciones** (`data/instituciones.json`): sin verificar la ley orgánica de los tribunales, quién nombra al Defensor Nacional, cómo se eligen los presidentes del Senado, la Cámara, el Tribunal Constitucional y el Tricel, y la duración del Director General de la PDI; la Constitución vigente dice «Cámara de Diputados» y el juego muestra «Cámara de Diputadas y Diputados» | Esos datos no se muestran o se muestran sin afirmar lo no verificado; conviene una revisión jurídica de las 20 fichas y de las 16 reformas ilustrativas | Usuario o abogado **8-dic-2026 (§EF punto 4):** tres fichas nuevas (Defensoría de la Niñez, CMF, Consejo ADP) **sin verificar** contra el texto oficial, y nombramiento de jefes con su quórum; revisar las reglas de esas tres. |
| M5 | **Actualización del 2-dic-2026 (§DD):** con la investigación del dueño quedaron corregidos y con fuente oficial AIE, CAF, BAII, CPTPP, Interpol, OIEA y Unasur, y en instituciones la Corte Suprema, la PDI, el Tricel y el nombre de la Cámara. **Siguen pendientes de abrir en fuente oficial:** OEA, OCDE, APEC, CELAC, BID, CEPAL, Mercosur, OIT, FAO, Corte IDH, G20, BRICS, OPEP y Prosur; los años de FMI, OMS, OPS, FAO, Corte IDH, CEPAL y G77; el nombramiento del Defensor Nacional y la elección de los presidentes del Senado, la Cámara y el Tribunal Constitucional. La revisión legal (U4) quedó zanjada por decisión del dueño | En curso | Usuario |
| M6 | **Actualización con el segundo informe (§DF-bis):** quedaron corregidos el Defensor Nacional y la elección de los presidentes del Senado, la Cámara y el Tribunal Constitucional. **Siguen pendientes de fuente oficial:** los 14 organismos internacionales y los años de ingreso de M5. **Decisiones tuyas que abre el informe:** agregar más fichas de instituciones, una mecánica de nombramientos y remociones por niveles, y activar el control preventivo del Tribunal Constitucional | En curso | Usuario |

## Sistemas v3 (autorizados el 4-dic-2026, «3) autorizo»; diseño en `docs/DISENO_SISTEMAS_V3.md`)
Hacer **en este orden** (confirmado por el dueño: «si dale»), un PR por paso, con pruebas en verde (detalle, datos y pruebas en el documento de diseño). Coordinar V3-02 y V3-04 con la rama `fix/fiscal-realista`. Pregunta 3 resuelta: «a′: y que sea mas profundo» (ver sección A).
- [x] V3-01 Unidad fiscal (1 punto ≈ 0,1 % PIB ≈ US$330 M, ilustrativo): `leyes.json › unidad_fiscal` + `sim/unidad_fiscal.gd` + uso en el informe.
- [x] V3-02 (G) Ley de Presupuestos mínima: evento del 30-sep, 3 orientaciones, votación reutilizada; entrada `ley_presupuestos`.
- [x] V3-03 (D) Catálogo `data/empresas_estado.json`: todas las empresas del Estado reales, de control total y parcial, con fuente y fecha en `data/fuentes.json`, esquema y validador.
- [x] V3-04 (D) `motor_empresas.gd`: resultado semanal (utilidad o déficit) a fiscal; Codelco ligado al cobre, ENAP al petróleo; sin doble conteo.
- [x] V3-05 (D) Pantalla propia `pantalla_empresas.gd` (autorizada): lista y ficha de solo lectura; acceso desde gestión (desde el informe trimestral, pendiente). P07-11: «ver todas» hecho; Potenciar, Expandir y Modernizar en V3-06..V3-08.
- [x] V3-06 (D) Retiro de utilidades («cuánto sacar») y mejoras/inversiones; entrada `empresa`.
- [x] V3-07 (D) Expansiones y servicios (tarifa, cobertura, calidad).
- [x] V3-08 (D) Dotación, funcionarios y puestos (directorio, gerente), con eventos sindicales y escándalos.
- [x] V3-09 (D) Crear empresa del Estado (ley de quórum calificado) y privatizar/cerrar.
- [x] V3-10 (D+G) Retiro anual por empresa dentro de la Ley de Presupuestos.
- [x] V3-11 (E) `motor_subsidios.gd` + `data/subsidios.json` con `flexible`, `base_legal` y fuente; costo semanal y habituación.
- [x] V3-12 (E) «Gasto permanente» en `panel_presupuesto`: ajustar/derogar solo los flexibles; los inflexibles solo por ley; entrada `subsidio`.
- [x] V3-13 (F) Acuerdos reales con fuente + inventados rotulados; `motor_acuerdos.gd` con efecto en inversión y crecimiento.
- [x] V3-14 (F) Negociar, modernizar capítulos de los vigentes y ratificar; entrada `acuerdo`; pestaña «Acuerdos».
- [x] V3-15 (A) Base: `personaje` en datos, trayectoria a′ (propone la habilidad, se puede cambiar, sin apilar bonos), `partido.personaje`, migración de guardados.
- [x] V3-16 (A) Biografía por etapas y rasgos con trade-off; tope 15 % por indicador.
- [x] V3-17 (A) Reputación y pasado (esqueletos en el clóset como eventos).
- [x] V3-18 (A) Relaciones con figuras ficticias y sus eventos.
- [x] V3-19 (A) Estilo de liderazgo: reacciones de ministros, prensa y Congreso; entrada `personaje`.
- [x] V3-20 (A) Paso «Tu personaje» en la afiliación y ficha en pausa.
- [x] V3-21 (C) `sim/motor_habilidades.gd` (`motor.mod.habilidad`): puntos por legado y por hitos; árbol de 4 ramas × 4 niveles + nodo «Ciencia» (gancho del 2º cupo de B); entradas «ext» módulo `habilidad` (comprar, olvidar). UI (V3-22) pendiente.
- [x] V3-22 (C) Gastar puntos en `pantalla_fin` y vista en pausa (`game/componentes/seccion_habilidades.gd`, `tests/test_habilidades_ui.gd`).
- [x] V3-23 (A+C) Evolución del personaje en la carrera (experiencia, nodos de personaje, cambio de estilo, maduración de rasgos). `sim/evolucion_personaje.gd`, `leyes.json › evolucion_personaje`, nodos «Curtido» y «Estadista» (rama Personaje) en `puntos_habilidad`, entrada `ext` (módulo «evolucion»).
- [x] V3-24 (B) `motor_tecnologias.gd` con el catálogo en `data/leyes.json › tecnologias` (18 programas, 4 ramas); entrada `ext` módulo «tec». Sección «Ciencia e innovación» provisional en la pestaña Fondos.
- [x] V3-25 (B) Pestaña «Ciencia» en `panel_gestion`; 2º cupo con el nodo de C.
- [x] V3-26 (G) Reparto por temas y ministerios con 3 modos: recomendaciones, relleno automático o manual.
- [x] V3-27 (G) Debate presupuestario vivo: ministros piden, oposición negocia, comisión mixta, prensa.
- [x] V3-28 Balance con bots de todos los sistemas v3 y actualizar `docs/ESTADO_SISTEMAS.md`. HECHO (7-dic-2026, §DQ en `docs/DECISIONES.md`).
