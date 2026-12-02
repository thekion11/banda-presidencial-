# Plan para terminar el juego

Lo mantiene la segunda sesión de trabajo (Fable), creada el 1-dic-2026 por encargo del dueño: «sin parar […] todo lo pendiente y todo lo necesario para terminar el juego incluso lo no mencionado», «que toque lo que quiera, tanto para Windows como Android», «autorizo lo de tocar data» (citas leídas en la sesión de escritorio el 1-dic-2026). La sesión de escritorio lleva E1 a E5, `game/componentes/disposicion.gd`, `tools/windows/` y el flujo de Windows; aquí va todo lo demás.

Estados: **Hecho** (fusionado en `main`), **En PR** (abierto, falta CI o fusión), **En curso**, **Pendiente**, **Dueño** (solo lo puede hacer el dueño; instrucciones en `docs/PENDIENTES_USUARIO.md`). Cada fila lleva la fecha de su último cambio de estado.

## Línea base medida el 1-dic-2026 (main `520bac7`, Godot 4.7.2)
- Validadores de Python: en verde (`validate_data`, `check_limits`, `check_constantes`, `validate_tipos`, `check_entradas`, `check_version`, `generar_api --verificar`).
- `tests/montecarlo.gd -- 60` (dificultad normal): azar gana la elección 48 % y completa el mandato 47 %; codicioso gana 100 % y cae en crisis 12 %; codicioso y luego completo: 0 % de crisis, aprobación final media 56,5, puntaje mediano 3.057.
- `tools/informe_partida.gd -- 7 humano normal`: 208 semanas sin errores; aprobación de 43 a 27, caja fiscal de 80 a 19, cohesión de 94 a 65. La caja fiscal baja durante todo el mandato (ver B2).
- No se corrió la suite completa en esta línea base (la corre el CI en cada PR).

> **Cierre del 2-dic-2026:** el resumen de lo hecho, lo no verificado y lo que queda está en `docs/ENTREGA_FINAL.md`.

## A. Pendientes registrados que no dependen del dueño
| # | Qué | Dónde | Estado | Fecha |
|---|---|---|---|---|
| A1 | V1: frase y biografía del candidato en su ficha del gabinete | `game/componentes/tablero_gabinete.gd`, `tests/test_ficha_ministro.gd` | Hecho (#38) | 1-dic |
| A2 | V3: el gobernador de cada región mueve el riesgo de sus obras (±4) | `sim/motor_obras.gd`, `data/leyes.json › intermedias`, `tests/test_gobernadores_obras.gd` | Hecho (#42, con revisión independiente) | 1-dic |
| A3 | PR-24: la relación con los actores se ve durante la partida (las consecuencias ya existían en el motor: renuncia, ministro estrella, lealtad, balas) | `game/pantallas/panel_gestion.gd`, `tests/test_relaciones_visibles.gd` | Hecho (#43) | 1-dic |
| A4 | Razones de rechazo: todas dicen qué hacer | `game/componentes/razones.gd`, `tests/test_razones.gd` | Hecho (#39) | 1-dic |
| A5 | Audiencia por ronda en debates y entrevistas (hoy sin efecto) | `data/eventos.json`, `sim/motor_eventos.gd` | Sin hacer: decisión de diseño o de balance; ver `docs/ENTREGA_FINAL.md` §4 | 1-dic |
| A6 | Más eventos por familia: 12 decisiones nuevas (social, comisiones, instituciones, medios, economía) | `data/eventos.json`, `tests/test_eventos_diciembre.gd`, `docs/DECISIONES.md` §CI | Hecho (#46) #46 (revisión independiente hecha y corregida; CI en curso) | 1-dic |
| A7 | PR-17: reglas finas de las balas (materias vedadas del DFL, plebiscito que puede salir mal) | `sim/motor_balas.gd` | Sin hacer: decisión de diseño o de balance; ver `docs/ENTREGA_FINAL.md` §4 | 1-dic |
| A8 | PR-05: que «Máxima eficacia» tenga un costo | `sim/motor_gabinete.gd` | Sin hacer: decisión de diseño o de balance; ver `docs/ENTREGA_FINAL.md` §4 | 1-dic |
| A9 | Monetización: video voluntario con recompensa (+0,3 de aprobación, con topes), apagado hasta tener proveedor | `sim/motor_recompensa.gd`, `data/leyes.json › recompensa_video`, `tests/test_recompensa_video.gd` | Motor hecho (§CK, #58), apagado; falta el botón y el puente con un proveedor real de anuncios (decisión del dueño) | 1-dic |
| A10 | Indicadores económicos (13) e informe económico trimestral al estilo de un banco central, que no está siempre a la vista | `sim/motor_economia.gd`, `game/componentes/informe_economico.gd`, `tests/test_economia.gd` | Hecho (§CL) | 1-dic |
| A11 | Noticiero de la semana: cortina animada de «última hora» con titulares y cinta | `game/componentes/noticiero.gd`, `tests/test_noticiero.gd` | Hecho (§CM) | 1-dic |
| A12 | Juego sin fin: elecciones de mitad de mandato en cada gobierno de la carrera | `sim/motor_intermedias.gd`, `tests/test_intermedias_carrera.gd` | Hecho (§CN) | 1-dic |
| A13 | Juego sin fin: más eventos sin fecha para los gobiernos tardíos (hoy unos 115 distintos frente a 170 del primero) e incentivo de carrera larga | `data/eventos.json` | Hecho (§DB, #86: 24 eventos nuevos). El incentivo de carrera larga quedó cubierto por el legado acumulado (§CQ) | 1-dic |
| A14 | Lista de la auditoría de mecánicas a medio hacer: 16 eventos regionales, eventos de leyes reales pobres, fechas de `evt_elecciones_a2/a4` y `evt_presupuesto_a4`, exigencias de la coalición para más ministerios, cartas para ministerios con pocas, tutorial de mecánicas tardías, duplicados y campos sin uso, `data/version.json` | `data/` | Pendiente (un PR de datos agrupado) | 1-dic |
| A15 | Legado acumulado de la carrera (tramos por gobierno, bono en la campaña siguiente, nivel) | `sim/legado_carrera.gd`, `tests/test_legado_carrera.gd` | Hecho (§CQ) | 2-dic |
| A16 | Oposición activa: postura, duración, comisiones, mesa con el gobierno, crítica y bancada | `sim/motor_oposicion.gd`, `game/componentes/panel_oposicion.gd`, `tests/test_oposicion_activa.gd` | Hecho (§CS) | 2-dic |
| A17 | Redes sociales interactivas: muro semanal ficticio, una interacción por semana | `sim/motor_redes.gd`, `game/componentes/panel_redes.gd`, `tests/test_redes.gd` | Hecho (§CR) | 2-dic |
| A18 | Mundo: ficha y relación con todos los países; organizaciones internacionales donde Chile está o puede entrar; Consejo de Seguridad de la ONU; visitas de Estado como misiones | nuevo (varios PR) | Hecho: parte 1 (§CX, #82: países y visitas de Estado) y parte 2 (§CY, #83: organismos y Consejo de Seguridad) | 2-dic |
| A19 | Instituciones del Estado (las principales primero: Congreso, tribunales, Contraloría, Banco Central, Fiscalía, Fuerzas Armadas, gobiernos regionales) con sus funciones, reformables con el quórum que corresponda | nuevo (varios PR) | Principales hechas (§CZ, #84: 20 fichas reales y 16 reformas) | 2-dic |
| A20 | Informe económico como el real: resumen escrito, tabla de proyecciones a tres años, gráficos de abanico, corredor de la tasa y escenarios | `game/componentes/informe_economico.gd`, `sim/motor_economia.gd` | Hecho (§CW) | 2-dic |
| A21 | Campañas más reales y franja de TV armable: crear el spot uniendo partes predeterminadas | `sim/motor_campana.gd`, `game/componentes/panel_campana.gd`, `data/leyes.json › campana_activa` | Hecho (§CV) | 2-dic |
| A22 | Test ideológico de 6 preguntas con 5 alternativas | `data/ideologia.json`, `game/pantallas/pantalla_partido.gd`, `tests/test_enmienda.gd` | Hecho (§CT) | 2-dic |
| A23 | Personalización del partido: símbolo, lema y base social | `sim/generador_partido.gd`, `game/pantallas/pantalla_partido.gd`, `tests/test_personalizacion_partido.gd` | Hecho (§CU) | 2-dic |

## B. Lo que encontré revisando el juego
| # | Qué | Evidencia | Estado | Fecha |
|---|---|---|---|---|
| B1 | Una prueba de interfaz con error de script no termina nunca (el árbol sigue corriendo): cuesta 8 minutos de CI por prueba y oculta la causa | Lo vi al escribir `test_ficha_ministro` | Pendiente: revisar si `run_all_tests.sh` puede cortar antes sin tocar `.github/` | 1-dic |
| B2 | Curva de la caja fiscal y de la aprobación a lo largo del mandato | Ya medido por sesiones anteriores con n=150 por celda (`docs/DECISIONES.md`, piso y crisis); no repito la medición | Cerrado sin cambio | 1-dic |
| B3 | El codicioso gana el 100 % de las elecciones en normal | Coherente con `test_dificultad` (22 de 24) y con la matriz n=150 | Cerrado sin cambio | 1-dic |
| B4 | `docs/ESTADO_ACTUAL.md` es del 27-nov y `docs/ESTADO_SISTEMAS.md` del 26-nov | Fechas de los archivos | Pendiente: regenerar al cerrar cada tanda | 1-dic |
| B6 | El título del hito de obra quedaba debajo de la «×» con nombres largos | Visto en las capturas | Hecho (#40) | 1-dic |
| B7 | Puede haber hasta unas 13 semanas sin un evento de pantalla completa: los avisos menores cuentan para el reloj de silencio del director | Medido con 30 semillas (`docs/DECISIONES.md` §CI) | En PR (#56): reloj aparte para eventos mayores; silencio máximo 10 -> 7 | 1-dic |
| B8 | `tests/test_relieve_alta.gd.uid` no está en el repositorio (lo genera la importación) | `git status` tras importar | Resuelto (ya está en `main`) | 1-dic |
| B5 | `docs/INFORME_BALANCE.md` describe mediciones del 23 y 25-nov, anteriores a balas, presupuesto, piso, luna de miel e intermedias | Fecha del informe | Pendiente: repetir la ablación con todo | 1-dic |

## C. Android y Google Play (lo que se puede hacer sin el dueño)
| # | Qué | Estado | Fecha |
|---|---|---|---|
| C1 | Capturas de la tienda regeneradas desde el juego real (`tools/tienda_capturas.py`) | Hecho (#41) | 1-dic |
| C2 | Ficha de Play al día con balas, presupuesto, agenda, ahorro e intermedias | Hecho (#45) | 1-dic |
| C3 | Política de privacidad y declaración de datos coherentes con el binario actual (`tools/auditar_apk.py`) | Pendiente: releer | 1-dic |
| C4 | AAB con Gradle, `versionCode`, páginas de 16 KB | Dueño para la firma; el parche está en `docs/parches/` (no puedo tocar `.github/`) | 1-dic |
| C5 | Rendimiento en gama baja: revisar llamadas de dibujo y memoria con las mediciones de escritorio tras los cambios de diciembre | Pendiente | 1-dic |

## D. Primeras partidas, textos y pulido
| # | Qué | Estado | Fecha |
|---|---|---|---|
| D1 | Jugar la primera hora por la interfaz (`tests/e2e_ui.gd`) y revisar tutorial, avisos y textos con ojos de jugador nuevo | Pendiente | 1-dic |
| D2 | Sonido: revisar que cada acción importante tenga su efecto y que la música no se corte | Pendiente | 1-dic |
| D3 | Textos de la interfaz: sin plurales entre paréntesis (`Tema.cuantos`); revisión de los 378 textos sin otras erratas a la vista | Hecho (#44) | 1-dic |

## E. Calidad
| # | Qué | Estado | Fecha |
|---|---|---|---|
| E-a | Mutación acotada y cobertura de funciones de `sim/` tras los cambios de diciembre | Pendiente | 1-dic |
| E-b | Cobertura de funciones de `game/`: 31 nunca ejercitadas | Pendiente | 1-dic |

## F. Solo el dueño (no se hace aquí; ver `docs/PENDIENTES_USUARIO.md`)
U1 y V2 (probar en un teléfono real), U3 (dos reglas de diseño), U4 (abogado), U5 (Metro S.A.), U6 (licencias del arte), U7 (arte con cupo), U8 (rama por defecto), U9 (monetización), U10 (Play, testers, keystore), E6 a E11 (PC real, firma, editor, Steam, políticas de tiendas), texto oficial de los artículos 25 y 66 (`bcn.cl` responde 401 desde aquí) y los 229 proyectos públicos sin verificar que exigen leer la ficha primaria.

## Fusiones (1-dic-2026)
El dueño autorizó en esta sesión fusionar los PR («autorzio a fusionatr todos los pr y sigue sin parar»). Fusionados #38 a #45; #46 espera su CI.

## Reglas de trabajo de esta sesión
- Un PR pequeño por tarea, con su prueba; se fusiona con el CI en verde, sin conflictos y sin comentarios pendientes. Los cambios de `sim/`, `data/` o guardado pasan antes por una revisión independiente.
- Los cambios de `data/` se agrupan en pocos PR, se registran en `docs/DECISIONES.md` con la cita del dueño y actualizan la huella y la versión.
- Si existe `PARAR_AUTONOMO` en la raíz de `main`, la sesión se detiene.
