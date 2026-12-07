# Lista obligatoria de los bots (dueño, 5-dic-2026)

Pedido del dueño: «quiero que empiecen desde ahora y que si o si terminen una gran cantidad de los pendientes».
Los bots nocturnos trabajan esta lista **en orden**, un ítem por PR, con su prueba. Al terminar uno, márcalo `[x]` aquí en el mismo PR.
No toques lo que dependa de `docs/DECISIONES_PENDIENTES.md` (D30 armar pantallas, D31 montaje 3D).

## Bloque 0 — Pedidos del dueño 7-dic (prioridad, `docs/PEDIDOS_07DIC.md`)
Van **antes** que todo lo demás, en este orden (de lo más sencillo a lo más complejo).
- [x] P07-01 Consola de trucos (por ahora solo pruebas, quizás fija más adelante; oculta en release; marca la partida «con trucos»; sin tocar el RNG).
- [x] P07-02 Logros: «Palabra cumplida» +1 %/semana, cada otro logro +0,4 %/semana, SIN tope (dueño); sin logros con trucos.
- [x] P07-03 Vocería semanal que sube la aprobación (rendimiento decreciente, riesgo con escándalo).
- [x] P07-04 Asesores que avisan de los proyectos propios sin terminar (tope 2 mensajes/semana).
- [x] P07-05 Ministros que hablan y consultan (eventos `consulta_ministro_*`).
- [x] P07-06 Internos: «Empujar una promesa» y canje de carta por la de la promesa.
- [x] P07-07 Aprobación ligada al partido, al sector político y al personaje (peso del personaje 0 hasta V3-15).
- [x] P07-10 Modernizar el Estado (reforma por etapas, ligada a instituciones).
- [x] P07-08 Países que proponen acuerdos económicos (después de V3-13).
- [x] P07-09 Empresas del Estado: modelo de gestión al aprobar y «Estado empresario» — **se hace dentro de V3-03..V3-10** (Bloque 2), no aparte.
- [x] P07-11 Pantalla de empresas del Estado: ver todas, **Potenciar, Expandir y Modernizar** — dentro de V3-05..V3-08 (Bloque 2), adelantados al inicio del Bloque 2. Avance: V3-05 hecho (ver todas y ficha de solo lectura); Potenciar, Expandir y Modernizar hechos en la ficha (V3-06..V3-08).

## Bloque 1 — Arreglos sencillos verificados (`docs/MEJORAS_PRUEBA_03DIC.md`)
- [x] #9 / #114 Zoom del mapa: `MapaZoom.MAX` de 4.0 a 8.0.
- [x] #41 Botones de la fila Chile/Continente/Redes/Campaña/Mundo a 48 px de alto.
- [x] #15 Callbacks vacíos de `_abrir_hito` y `_abrir_urbano` refrescan la pantalla.
- [x] #14 Al volver de `PantallaUrbano`, regresar a la pestaña anterior.
- [x] #4 / #71 / #72 Bloquear la cola de eventos mientras el tutorial (y la ayuda del primer día de gobierno) está abierto.
- [x] #77 Objetivos del tutorial sin `_nav` repetido.
- [x] #106 Mostrar en la UI que `asistencia_presentes` es un supuesto ilustrativo.
- [x] #174 Mostrar siempre la alternativa que devuelve `motor_presupuesto.gd`.
- [x] #92 Separar «Promulgación» y «Tribunal Constitucional» en el paso 3 del camino de la ley.
- [x] #1 / #13 Botón «Transporte» fijo para abrir el mapa del Metro.
- [x] #6 / #121 Acceso directo al mapa del continente.
- [x] #18 El detalle de regiones que no son la RM abre la ficha de esa región.
- [x] #3 Las obras de Metro quedan como proyectos de la Región Metropolitana.
- [x] #5 / #45 / #89 Firma presidencial con animación (ya existía, `firma_ley.gd`) y decisión Firmar/Vetar (veto a mociones del Congreso).
- [x] #8 Alcaldes visibles (lista ilustrativa por región, sin pantalla nueva). HECHO: `game/componentes/alcaldias_texto.gd` en la ficha regional (issue #111).
- [x] #129 Puertos reales en `mapa_decor.gd` (Valparaíso, San Antonio, Antofagasta, Iquique…), con fuente.
- [ ] El resto de `docs/PENDIENTES_RAPIDAS.md` que no diga HECHO, de lo más sencillo a lo más complejo.

## Bloque 2 — Sistemas v3: Estado y economía (`docs/PENDIENTES_USUARIO.md`, `docs/DISENO_SISTEMAS_V3.md`)
- [x] V3-03 Catálogo `data/empresas_estado.json` (todas las reales, control total y parcial, con fuente).
- [x] V3-04 `motor_empresas.gd`: resultado semanal a fiscal (Codelco ↔ cobre, ENAP ↔ petróleo), sin doble conteo.
- [x] V3-05 Pantalla propia `pantalla_empresas.gd` (autorizada): lista y ficha (acceso desde Gabinete; desde el informe trimestral queda pendiente).
- [x] V3-06 Retiro de utilidades y mejoras; entrada `empresa`.
- [x] V3-07 Expansiones y servicios.
- [x] V3-08 Dotación, funcionarios y puestos.
- [x] V3-09 Crear, privatizar o cerrar empresas.
- [x] V3-10 Retiro anual dentro de la Ley de Presupuestos.
- [x] V3-11 `motor_subsidios.gd` + `data/subsidios.json`.
- [x] V3-12 «Gasto permanente» en `panel_presupuesto`.
- [x] V3-13 Acuerdos y TLC reales + inventados rotulados.
- [x] V3-14 Negociar, modernizar y ratificar acuerdos.

## Bloque 3 — Resto de Sistemas v3 (V3-15 a V3-28), en el orden de `docs/PENDIENTES_USUARIO.md`.
- [x] V3-23 (A+C) Evolución del personaje en la carrera: experiencia por promesas cumplidas, crisis superadas, escándalos sobrevividos y gobiernos completos; nodos «Curtido» y «Estadista» en el árbol de C; cambio de estilo entre gobiernos pagando experiencia (entrada `ext`, módulo «evolucion»); maduración de rasgos (`sim/evolucion_personaje.gd`).
- [x] V3-24 (B) Investigación de tecnologías: `sim/motor_tecnologias.gd`, catálogo en `leyes.json › tecnologias`, entrada `ext` (módulo «tec»); sección «Ciencia e innovación» en la pestaña Fondos.
- [x] V3-25 (B) Pestaña «Ciencia» en `panel_gestion` (sale de Fondos) y 2º cupo de investigación con el nodo «Ciencia» del árbol de habilidades (`ges_ciencia`, tope `tecnologias › cupos_max`).
- [x] V3-26 Reparto de la Ley de Presupuestos por temas y ministerios (recomendaciones, relleno automático o manual).
- [x] V3-27 Debate presupuestario vivo (ministros, oposición, comisión mixta, prensa; votación con el apoyo ganado).
- [x] V3-21 (C) Puntos de habilidad en sim (`sim/motor_habilidades.gd`): legado + hitos, árbol con nodo «Ciencia», entradas «ext» `habilidad`. Falta V3-22 (UI en `pantalla_fin` y pausa).
- [x] V3-15 Base del personaje (`sim/motor_personaje.gd`, `partido.personaje`, trayectoria que propone la habilidad sin apilar bonos).
- [x] V3-16 Biografía por etapas y rasgos con pro y contra; tope 15 % por indicador.
- [x] V3-17 Pasado y reputación: esqueletos sorteados con azar propio que salen a la luz como eventos.
- [x] V3-18 Relaciones con 3 figuras ficticias (estilo, gestos y pasado las mueven; eventos al cruzar ±60).
- [x] V3-19 Estilo de liderazgo: reacciones de ministros (lealtad), Congreso (apoyo), oposición (`oposicion_mesa`) y prensa.
