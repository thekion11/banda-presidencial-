# Lista obligatoria de los bots (dueño, 5-dic-2026)

Pedido del dueño: «quiero que empiecen desde ahora y que si o si terminen una gran cantidad de los pendientes».
Los bots nocturnos trabajan esta lista **en orden**, un ítem por PR, con su prueba. Al terminar uno, márcalo `[x]` aquí en el mismo PR.
No toques lo que dependa de `docs/DECISIONES_PENDIENTES.md` (D30 armar pantallas, D31 montaje 3D).

## Bloque 1 — Arreglos sencillos verificados (`docs/MEJORAS_PRUEBA_03DIC.md`)
- [ ] #9 / #114 Zoom del mapa: `MapaZoom.MAX` de 4.0 a 8.0.
- [x] #41 Botones de la fila Chile/Continente/Redes/Campaña/Mundo a 48 px de alto.
- [ ] #15 Callbacks vacíos de `_abrir_hito` y `_abrir_urbano` refrescan la pantalla.
- [ ] #14 Al volver de `PantallaUrbano`, regresar a la pestaña anterior.
- [ ] #4 / #71 / #72 Bloquear la cola de eventos mientras el tutorial (y la ayuda del primer día de gobierno) está abierto.
- [ ] #77 Objetivos del tutorial sin `_nav` repetido.
- [ ] #106 Mostrar en la UI que `asistencia_presentes` es un supuesto ilustrativo.
- [ ] #174 Mostrar siempre la alternativa que devuelve `motor_presupuesto.gd`.
- [ ] #92 Separar «Promulgación» y «Tribunal Constitucional» en el paso 3 del camino de la ley.
- [ ] #1 / #13 Botón «Transporte» fijo para abrir el mapa del Metro.
- [ ] #6 / #121 Acceso directo al mapa del continente.
- [ ] #18 El detalle de regiones que no son la RM abre la ficha de esa región.
- [ ] #3 Las obras de Metro quedan como proyectos de la Región Metropolitana.
- [ ] #5 / #45 / #89 Firma presidencial con animación (reutiliza `sello_voto.gd`) y decisión Firmar/Vetar.
- [ ] #8 Alcaldes visibles (lista ilustrativa por región, sin pantalla nueva).
- [ ] #129 Puertos reales en `mapa_decor.gd` (Valparaíso, San Antonio, Antofagasta, Iquique…), con fuente.
- [ ] El resto de `docs/PENDIENTES_RAPIDAS.md` que no diga HECHO, de lo más sencillo a lo más complejo.

## Bloque 2 — Sistemas v3: Estado y economía (`docs/PENDIENTES_USUARIO.md`, `docs/DISENO_SISTEMAS_V3.md`)
- [ ] V3-03 Catálogo `data/empresas_estado.json` (todas las reales, control total y parcial, con fuente).
- [ ] V3-04 `motor_empresas.gd`: resultado semanal a fiscal (Codelco ↔ cobre, ENAP ↔ petróleo), sin doble conteo.
- [ ] V3-05 Pantalla propia `pantalla_empresas.gd` (autorizada): lista y ficha.
- [ ] V3-06 Retiro de utilidades y mejoras; entrada `empresa`.
- [ ] V3-07 Expansiones y servicios.
- [ ] V3-08 Dotación, funcionarios y puestos.
- [ ] V3-09 Crear, privatizar o cerrar empresas.
- [ ] V3-10 Retiro anual dentro de la Ley de Presupuestos.
- [ ] V3-11 `motor_subsidios.gd` + `data/subsidios.json`.
- [ ] V3-12 «Gasto permanente» en `panel_presupuesto`.
- [ ] V3-13 Acuerdos y TLC reales + inventados rotulados.
- [ ] V3-14 Negociar, modernizar y ratificar acuerdos.

## Bloque 3 — Resto de Sistemas v3 (V3-15 a V3-28), en el orden de `docs/PENDIENTES_USUARIO.md`.
