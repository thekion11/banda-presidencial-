# Entrega final de la segunda sesión de trabajo (2-dic-2026)

Este documento cierra el encargo del dueño a la segunda sesión («sin parar, todo lo pendiente y todo lo necesario para terminar el juego»). Dice qué quedó hecho en `main`, qué quedó sin hacer y por qué, y qué solo puede hacer el dueño. El detalle de cada decisión está en `docs/DECISIONES.md` (secciones §CH a §DC) y el estado fila por fila en `docs/PLAN_TERMINAR_EL_JUEGO.md`.

## 1. Qué quedó hecho en `main`

| Tema | Qué es | Decisión | PR |
|---|---|---|---|
| Director de eventos y recompensa por video | Ritmo de eventos; video voluntario con +0,3 de aprobación y topes, **apagado** hasta tener proveedor | §CH–§CK | #56, #58 |
| Economía | 13 indicadores e informe trimestral que no está siempre a la vista | §CL | #66 |
| Noticiero | Cortina animada de «última hora» con titulares | §CM | #67 |
| Juego sin fin | Elecciones de mitad de mandato en cada gobierno de la carrera | §CN | #69 |
| Arreglos del motor | Trámites tras rechazo, caducidad, reelección en trámite | §CO | #70 |
| Contenido | Opciones de eventos sin dominadas, textos neutros, frases de ministros | §CP | #72 |
| Legado acumulado | Tramos por gobierno y bono en la campaña siguiente | §CQ | #73 |
| Redes sociales | Muro semanal ficticio con una interacción por semana | §CR | #74 |
| Oposición activa | Postura, duración, comisiones, mesa con el gobierno, crítica y bancada | §CS | #76 |
| Test ideológico | 6 preguntas con 5 alternativas | §CT | #78 |
| Personalización del partido | Símbolo, lema y base social | §CU | #79 |
| Campaña activa | Presupuesto de campaña, spot de la franja armado por partes y trabajo en terreno | §CV | #80 |
| Informe económico «como el real» | Resumen, proyecciones a tres años, corredor de la tasa, escenarios y riesgos | §CW | #81 |
| El mundo, parte 1 | 193 países con fuente de la ONU, relación con Chile y visitas de Estado | §CX | #82 |
| El mundo, parte 2 | 36 organismos internacionales y Consejo de Seguridad de la ONU | §CY | #83 |
| Instituciones del Estado | 20 fichas reales y 16 reformas votadas en el Congreso | §CZ | #84 |
| Tutorial y balance | Pasos nuevos del tutorial; medición de balance sin cambio de números | §DA | #85 |
| Eventos tardíos | 24 eventos nuevos sin fecha | §DB | #86 |
| Aprobación por regiones | La aprobación ya no se pierde en oposición, redes, intermedias ni estilo del gabinete | §DC | #87 (ver estado abajo) |

El formato del guardado quedó en la **versión 9**. Cada cambio de `data/` descarta los guardados anteriores de los testers (`docs/FORMATO_GUARDADO.md`).

## 2. Qué es dato real y qué es invención del juego

- **Real, con fuente y fecha de corte en `data/fuentes.json`:** los 193 Estados Miembros de la ONU y sus grupos; las reglas del Consejo de Seguridad (Carta, arts. 18, 23 y 27) y los periodos de Chile; la situación de Chile en 36 organismos; las 20 fichas de instituciones (Constitución vigente en Ley Chile) y los quórums de los arts. 66 y 127.
- **Ilustrativo y rotulado así en pantalla:** todas las cifras de relación entre países, la economía y sus proyecciones, los presupuestos de campaña, las reformas institucionales y sus efectos, las resoluciones del Consejo y todos los eventos nuevos.

## 3. Lo que NO se verificó o no se midió (dicho tal cual)

- 20 de los 36 organismos internacionales tienen como fuente Wikipedia, porque el sitio oficial rechazó la consulta automática (`verificado_contra_texto: false`).
- Años de ingreso de Chile a diez organismos: sin verificar; no se muestran.
- En las fichas de instituciones: la ley orgánica de los tribunales, quién nombra al Defensor Nacional, cómo se eligen los presidentes del Senado, la Cámara, el Tribunal Constitucional y el Tricel, y la duración del Director General de la PDI.
- Nada de lo nuevo se probó en un teléfono real ni en un PC con Windows: solo en el emulador de pantalla del contenedor (390×844) y con las pruebas automáticas.
- Las pantallas nuevas (Campaña, Mundo, Organismos, Consejo ONU, Instituciones) se revisaron en vertical; **no** se rediseñaron para el formato horizontal de Windows (usan la misma columna).
- Los bots de balance no usan las mecánicas nuevas (campaña activa, visitas, diplomacia, reformas, redes, oposición activa): su efecto se midió con guiones aparte y con menos semillas (40 a 150), no dentro de `tests/montecarlo.gd`.
- No se midió cuántos eventos distintos ve cada gobierno tardío después de los 24 eventos nuevos.

## 4. Lo que quedó sin hacer y no depende del dueño

| Qué | Por qué quedó |
|---|---|
| Endurecer la partida del jugador competente | Los ajustes globales probados castigaban al jugador casual (§DA); hace falta un diseño sobre asesores, coalición y movimientos internos, con su medición |
| El puntaje premia el volumen de cartas | Observado (§DA); cambiarlo altera los récords de los testers |
| Audiencia en debates y entrevistas (A5) | El medidor es decorativo; darle efecto es una mecánica nueva |
| Reglas finas de las balas de plata (A7) y costo de «Máxima eficacia» (A8) | Decisiones de balance sin medir |
| Presupuesto extra que mire la agenda (M6) y `control_preventivo_tc` sin uso (M7) | Fallos menores de la auditoría, sin efecto visible |
| Botón y puente del video con recompensa | Necesita un proveedor real de anuncios (decisión del dueño) |
| Rediseño horizontal de las pantallas nuevas | Lo lleva la sesión de escritorio |
| Resto de la auditoría de contenido (A14) | Eventos regionales, cartas para ministerios con pocas, sabor de los partidos de la coalición |

## 5. Lo que solo puede hacer el dueño

Está en `docs/PENDIENTES_USUARIO.md`. Lo más importante para publicar:

1. **Probar en un teléfono real y en un PC real** (U1, E6, E7): rendimiento, toques y las pantallas nuevas.
2. **Revisión de un abogado** (U4): alias satíricos, y ahora también las fichas de instituciones, las reformas ilustrativas y el uso de países y organismos reales (M1 a M4).
3. **Contrastar los 20 organismos con fuente secundaria** (M1) y completar los años vacíos (M2).
4. **Monetización**: elegir proveedor de anuncios para encender el video con recompensa (U9).
5. **Firmas, certificados y tiendas** (U10, E8 a E11).

## 6. Cómo comprobar el estado

```
python3 tools/validate_data.py && python3 tools/check_limits.py && python3 tools/check_constantes.py
tools/run_all_tests.sh
godot --headless --path . -s tests/montecarlo.gd -- 150
```
