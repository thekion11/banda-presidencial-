# Plan para terminar el juego

Lo mantiene la segunda sesión de trabajo (Fable), creada el 1-dic-2026 por encargo del dueño: «sin parar […] todo lo pendiente y todo lo necesario para terminar el juego incluso lo no mencionado», «que toque lo que quiera, tanto para Windows como Android», «autorizo lo de tocar data» (citas leídas en la sesión de escritorio el 1-dic-2026). La sesión de escritorio lleva E1 a E5, `game/componentes/disposicion.gd`, `tools/windows/` y el flujo de Windows; aquí va todo lo demás.

Estados: **Hecho** (fusionado en `main`), **En PR** (abierto, falta CI o fusión), **En curso**, **Pendiente**, **Dueño** (solo lo puede hacer el dueño; instrucciones en `docs/PENDIENTES_USUARIO.md`). Cada fila lleva la fecha de su último cambio de estado.

## Línea base medida el 1-dic-2026 (main `520bac7`, Godot 4.7.2)
- Validadores de Python: en verde (`validate_data`, `check_limits`, `check_constantes`, `validate_tipos`, `check_entradas`, `check_version`, `generar_api --verificar`).
- `tests/montecarlo.gd -- 60` (dificultad normal): azar gana la elección 48 % y completa el mandato 47 %; codicioso gana 100 % y cae en crisis 12 %; codicioso y luego completo: 0 % de crisis, aprobación final media 56,5, puntaje mediano 3.057.
- `tools/informe_partida.gd -- 7 humano normal`: 208 semanas sin errores; aprobación de 43 a 27, caja fiscal de 80 a 19, cohesión de 94 a 65. La caja fiscal baja durante todo el mandato (ver B2).
- No se corrió la suite completa en esta línea base (la corre el CI en cada PR).

## A. Pendientes registrados que no dependen del dueño
| # | Qué | Dónde | Estado | Fecha |
|---|---|---|---|---|
| A1 | V1: frase y biografía del candidato en su ficha del gabinete | `game/componentes/tablero_gabinete.gd`, `game/pantallas/panel_gabinete.gd`, `tests/test_ficha_ministro.gd` | En PR | 1-dic |
| A2 | V3: efecto de los gobernadores sobre las obras por región (el dueño pidió ±4 por región; hoy es nacional ±2) | `sim/motor_intermedias.gd`, `sim/motor_obras.gd`, `data/leyes.json › intermedias` | Pendiente | 1-dic |
| A3 | PR-24: que la relación con cada actor tenga consecuencias y se vea durante la partida, no solo al final | `sim/motor_eventos.gd`, `data/leyes.json › actores` | Pendiente | 1-dic |
| A4 | Razones de rechazo con indicación de qué hacer | `game/componentes/razones.gd` | Pendiente | 1-dic |
| A5 | Audiencia por ronda en debates y entrevistas (hoy sin efecto) | `data/eventos.json`, `sim/motor_eventos.gd` | Pendiente | 1-dic |
| A6 | Más eventos por familia (las familias con menos contenido primero) | `data/eventos.json` | Pendiente | 1-dic |
| A7 | PR-17: reglas finas de las balas (materias vedadas del DFL, plebiscito que puede salir mal) | `sim/motor_balas.gd` | Pendiente: revisar qué quedó sin hacer tras D21 | 1-dic |
| A8 | PR-05: que «Máxima eficacia» tenga un costo | `sim/motor_gabinete.gd` | Pendiente (decisión de balance; medir antes) | 1-dic |

## B. Lo que encontré revisando el juego
| # | Qué | Evidencia | Estado | Fecha |
|---|---|---|---|---|
| B1 | Una prueba de interfaz con error de script no termina nunca (el árbol sigue corriendo): cuesta 8 minutos de CI por prueba y oculta la causa | Lo vi al escribir `test_ficha_ministro` | Pendiente: revisar si `run_all_tests.sh` puede cortar antes sin tocar `.github/` | 1-dic |
| B2 | Curva de la caja fiscal y de la aprobación a lo largo del mandato con el bot «humano» (¿se siente como una caída inevitable?) | `informe_partida` semilla 7 | Pendiente: medir con 30 semillas por dificultad antes de tocar nada | 1-dic |
| B3 | El codicioso gana el 100 % de las elecciones en normal | Monte Carlo n=60 | Pendiente: contrastar con `test_dificultad` (22 de 24) y decidir si es un problema | 1-dic |
| B4 | `docs/ESTADO_ACTUAL.md` es del 27-nov y `docs/ESTADO_SISTEMAS.md` del 26-nov | Fechas de los archivos | Pendiente: regenerar al cerrar cada tanda | 1-dic |
| B5 | `docs/INFORME_BALANCE.md` describe mediciones del 23 y 25-nov, anteriores a balas, presupuesto, piso, luna de miel e intermedias | Fecha del informe | Pendiente: repetir la ablación con todo | 1-dic |

## C. Android y Google Play (lo que se puede hacer sin el dueño)
| # | Qué | Estado | Fecha |
|---|---|---|---|
| C1 | Capturas de la tienda regeneradas desde el juego real (las de `docs/tienda/` son de la maqueta y Play exige la app real) | Pendiente | 1-dic |
| C2 | Repasar la ficha (`docs/GOOGLE_PLAY.md`) contra lo que hoy existe: balas, presupuesto, agenda, intermedias, Windows | Pendiente | 1-dic |
| C3 | Política de privacidad y declaración de datos coherentes con el binario actual (`tools/auditar_apk.py`) | Pendiente: releer | 1-dic |
| C4 | AAB con Gradle, `versionCode`, páginas de 16 KB | Dueño para la firma; el parche está en `docs/parches/` (no puedo tocar `.github/`) | 1-dic |
| C5 | Rendimiento en gama baja: revisar llamadas de dibujo y memoria con las mediciones de escritorio tras los cambios de diciembre | Pendiente | 1-dic |

## D. Primeras partidas, textos y pulido
| # | Qué | Estado | Fecha |
|---|---|---|---|
| D1 | Jugar la primera hora por la interfaz (`tests/e2e_ui.gd`) y revisar tutorial, avisos y textos con ojos de jugador nuevo | Pendiente | 1-dic |
| D2 | Sonido: revisar que cada acción importante tenga su efecto y que la música no se corte | Pendiente | 1-dic |
| D3 | Textos de la interfaz: exportar con `tools/textos_ui.py` y corregir erratas, tuteo y frases largas | Pendiente | 1-dic |

## E. Calidad
| # | Qué | Estado | Fecha |
|---|---|---|---|
| E-a | Mutación acotada y cobertura de funciones de `sim/` tras los cambios de diciembre | Pendiente | 1-dic |
| E-b | Cobertura de funciones de `game/`: 31 nunca ejercitadas | Pendiente | 1-dic |

## F. Solo el dueño (no se hace aquí; ver `docs/PENDIENTES_USUARIO.md`)
U1 y V2 (probar en un teléfono real), U3 (dos reglas de diseño), U4 (abogado), U5 (Metro S.A.), U6 (licencias del arte), U7 (arte con cupo), U8 (rama por defecto), U9 (monetización), U10 (Play, testers, keystore), E6 a E11 (PC real, firma, editor, Steam, políticas de tiendas), texto oficial de los artículos 25 y 66 (`bcn.cl` responde 401 desde aquí) y los 229 proyectos públicos sin verificar que exigen leer la ficha primaria.

## Reglas de trabajo de esta sesión
- Un PR pequeño por tarea, con su prueba; se fusiona con el CI en verde, sin conflictos y sin comentarios pendientes. Los cambios de `sim/`, `data/` o guardado pasan antes por una revisión independiente.
- Los cambios de `data/` se agrupan en pocos PR, se registran en `docs/DECISIONES.md` con la cita del dueño y actualizan la huella y la versión.
- Si existe `PARAR_AUTONOMO` en la raíz de `main`, la sesión se detiene.
