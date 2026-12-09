# Mis Años en La Moneda: las ~30 mejoras más rápidas (04-12-2026)

> **Prioridad del dueño (05-12-2026):** los agentes nocturnos hacen PRIMERO esta lista, de la más sencilla a la más compleja, saltando las marcadas HECHO. Cuando se acabe, siguen con las mejoras marcadas **[V]** y de bajo costo de `docs/MEJORAS_PRUEBA_03DIC.md`, y solo después con los pasos de «Sistemas v3» de `docs/PENDIENTES_USUARIO.md`.

Fuentes: `presidente-mejoras.md` (300 + Top 20), `README.md` (crítica del 03-12, pulido, ideas extra) e issues abiertos #98–#115. Rutas comprobadas con grep en `mi-tiempo-en-la-moneda`.

**Quedan fuera** las que ya están en curso: promesas clicables → carta, cambiar una carta de la mano, visitas/alianzas más fáciles, +50 % de aprobación en cartas positivas y el deslizador de impuestos en Hacienda. También las ya arregladas: la región de las propuestas (Metro en la RM) y los eventos encima del tutorial.

**Ya resuelto en el código, conviene cerrar los issues tras probarlo:** #106 (botón atrás: `main.gd` ya atiende `NOTIFICATION_WM_GO_BACK_REQUEST` → `atras()`) y #108 (autoguardado: `main.gd` ya guarda con `NOTIFICATION_APPLICATION_PAUSED`). Solo falta comprobar en un Android real que el botón atrás cierre el overlay de arriba.

«data/ = sí» significa que el cambio toca `data/` y necesita una entrada en `docs/DECISIONES.md`.

| # | Título | Por qué es rápido | Archivos probables | data/ |
|---|---|---|---|---|
| 1 | ~~Zoom del mapa a 8x (#103, mejora 114)~~ **HECHO (04-12-2026)** | Es cambiar una constante: `const MAX := 4.0` → `8.0` | `game/componentes/mapa_zoom.gd` | no |
| 2 | ~~Botones de la fila Nación a 48 px (41, 40)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | Es cambiar el último argumento de `Tema.boton(..., 13, 44)` | `game/componentes/panel_nacion_completo.gd`, `game/pantallas/pantalla_urbano.gd`, `panel_internos.gd`, `panel_comite.gd` | no |
| 3 | ~~No ocultar «Mundo» en campaña (#100, 270)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | Es quitar la línea `b_mundo.visible = not b_camp.visible` y la condición de la línea 66 | `game/componentes/panel_nacion_completo.gd` | no |
| 4 | ~~«Reducir movimiento» en el decorado del mapa (#107, 226, 268)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | `_process` ya redibuja con un acumulador: hay que agregar `Movimiento.activo()` o `toca_redibujar`, igual que en `escena_tv.gd` | `game/componentes/mapa_decor.gd`, `game/componentes/movimiento.gd` | no |
| 5 | ~~Comprobar el respaldo del guardado (#109, 240, 266)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | Es guardar el código que devuelve `copy_absolute` y registrarlo con `push_warning` | `game/componentes/guardado_partida.gd` (línea 21), `game/main.gd` (línea 262) | no |
| 6 | ~~«1 propuesta nueva» según la región de la propuesta (271)~~ **HECHO (07-12-2026)** | Es cambiar `_region == "metropolitana"` por un filtro de `propuestas_abiertas` por región | `game/pantallas/paneles_dia.gd` (línea 155) | no |
| 7 | ~~Rotular el umbral presidencial de 52 % (#104, 180, 265)~~ **HECHO** (`PantallaEleccion.nota_umbral`) | Opción rápida: mostrar «52 % (ajuste de dificultad)»; la otra opción es bajarlo a 50,01 | `sim/encuestas.gd`, `sim/motor_mandato.gd`, pantalla de campaña; `data/leyes.json` si se cambia el valor | sí, si se cambia el número |
| 8 | ~~Partido nuevo con 0 parlamentarios (#98, 7, 102, 264)~~ **HECHO (04-12-2026)** | Son datos: `escanos_propios_defecto` 16 → 0 y el rango de `ideologia.json › escanos`. Hay que correr los tests | `data/leyes.json` (línea 101), `data/ideologia.json` (línea 266), `sim/generador_partido.gd` | **sí** |
| 9 | ~~Volver de Transporte u Obra refrescando la cabecera (14, 15)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | Es reemplazar los dos callbacks vacíos `func() -> void: pass` | `game/pantallas/pantalla_dia.gd` (líneas 440 y 444) | no |
| 10 | ~~Botón «Transporte» fijo en la navegación (#99, 1, 13)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | `_abrir_urbano()` ya existe: basta un botón más en `Barras.nav` / `_poner_nav` | `game/pantallas/pantalla_dia.gd` (línea 357), `game/componentes/barras.gd` | no |
| 11 | ~~Acceso directo a «Continente/Mundo» (#100, 6, 121)~~ **HECHO (07-12-2026)** | Igual que el anterior: un botón que abre el panel Nación en la pestaña 1 o 4 | `game/pantallas/pantalla_dia.gd`, `game/componentes/panel_nacion_completo.gd` | no |
| 12 | ~~Explicar en la afiliación que fundar un partido = 0 parlamentarios (83)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | Es una sola etiqueta de texto (va después del punto 8) | `game/pantallas/pantalla_afiliacion.gd` | no |
| 13 | ~~Mostrar como supuesto `asistencia_presentes` = 0,9 (106)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | Es una etiqueta «supuesto ilustrativo» donde se calcula el quórum | `game/pantallas/overlays_dia.gd` / `panel_agenda.gd` | no |
| 14 | ~~Quórum en números antes de votar («necesitas 78 de 155») (93)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | El motor ya calcula el quórum: falta formatearlo en una etiqueta | `game/pantallas/overlays_dia.gd`, `sim/motor_legal.gd` (solo lectura) | no |
| 15 | ~~Margen de la votación («se aprueba por X votos») (107)~~ **HECHO (07-12-2026)** | Es restar votos a favor menos el umbral en el resultado que ya se muestra | `game/pantallas/overlays_dia.gd`, `game/componentes/hemiciclo.gd` | no |
| 16 | ~~«Paso 3 de 6» en la tarjeta del tutorial (78)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | Solo hay que pintar el índice y el total del arreglo de pasos | `game/componentes/tutorial.gd` | no |
| 17 | ~~Botón «Saltar tutorial» desde el primer paso (73)~~ **HECHO (04-12-2026)** | El botón ya estaba en la fila de la tarjeta desde el paso 1 (48 px, `Tema.PANEL`, llama a `_cerrar`, que guarda la clave de visto). Se agregó la prueba `tests/test_tutorial_saltar.gd`: botón en el paso 1, ≥ 44 px, la capa desaparece, se guarda `tutorial_visto` y nada tapa la mano | `game/componentes/tutorial.gd` (sin cambios), `tests/test_tutorial_saltar.gd` | no |
| 18 | **HECHO** «Repetir tutorial» en Ajustes (74) | Botón en Ajustes que llama a `Tutorial.reiniciar()` (nueva función estática que borra `tutorial_visto` y `ayuda_gobierno`) y muestra un aviso. Prueba: `tests/test_repetir_tutorial.gd` | `game/pantallas/pantalla_ajustes.gd`, `game/componentes/tutorial.gd` | no |
| 19 | ~~Resaltar el botón exacto en el tutorial y no toda la barra (77)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | Es cambiar los `_nav` repetidos del arreglo `objetivos` por cada botón | `game/pantallas/pantalla_dia.gd`, `game/componentes/barras.gd` | no |
| 20 | ~~Vibración corta al jugar una carta (49)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | `feedback.gd` ya trae `Input.vibrate_handheld(ms)`: falta llamarlo desde la mano | `game/componentes/mano_ui.gd`, `game/componentes/feedback.gd` | no |
| 21 | ~~«Reanudar» primero y más grande en la pausa (39)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | Es reordenar los botones y ajustar su tamaño | `game/pantallas/panel_pausa.gd` | no |
| 22 | ~~«Avanzar · N sin usar» en el botón de turno (26)~~ **HECHO (04-12-2026)** | Es interpolar los PA que quedan en el texto que ya arma `_poner_nav` | `game/pantallas/pantalla_dia.gd` (línea 358) | no |
| 23 | ~~Distintivo en «Comité» con propuesta nueva (23) y en «Congreso» con proyectos pendientes (22)~~ **HECHO (07-12-2026)** | Los datos ya están en `estado`: es un número sobre el botón | `game/componentes/barras.gd`, `game/pantallas/pantalla_dia.gd` | no |
| 24 | ~~Mensajes de vacío amables en paneles sin contenido (42)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | Son textos fijos dentro de un `if lista.is_empty()` | `game/pantallas/panel_agenda.gd`, `pantalla_cartera.gd`, `panel_coalicion.gd` | no |
| 25 | Leyenda de colores del mapa visible (126) | **Hecho el 7-dic-2026**: visible en horizontal (escritorio), a la izquierda del riel (`MapaChile.margen_leyenda`); apagada en vertical, donde el riel ya da porcentaje y color. Ver `docs/DECISIONES_AGENTES.md` «E2 parcial» | `game/pantallas/cuerpo_dia.gd` | sí |
| 26 | ~~Confeti al ganar la elección (55)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | `particulas.gd` ya tiene el modo «confeti»: es instanciarlo | `game/pantallas/pantalla_eleccion.gd`, `game/componentes/particulas.gd` | no |
| 27 | ~~Cachear `vecinos.json` y `sudamerica.json` (229, 230)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | Es guardar el resultado en una `static var`: hoy se leen cada vez que se abre Nación | `game/componentes/panel_nacion_completo.gd` (líneas 52 y 55) | no |
| 28 | ~~Fecha real en la cabecera («lun 16-mar-2026») (36)~~ **HECHO (ya estaba; comprobado 07-12-2026)** | La fecha sale de `dia_actual` más una fecha de inicio fija; solo es formateo | `game/componentes/cabecera_gobierno.gd` | no |
| 29 | ~~Ficha «¿Sabías que…?» con el artículo de la CPR al aprobar una ley (197)~~ **HECHO (07-12-2026)** | `articulo_constitucional` ya está en los datos: es una etiqueta en las consecuencias | `game/pantallas/overlays_dia.gd::_consecuencias` | no (solo lee) |
| 30 | ~~Firma animada al aprobar una ley, sin veto (#101, 5, 45)~~ **HECHO** (`firma_ley.gd`; veto en `seccion_veto.gd`) | Reutiliza el tween de `sello_voto.gd` y `exito.wav` dentro de `_consecuencias`. El veto queda para después | `game/pantallas/overlays_dia.gd`, `game/componentes/sello_voto.gd` | no (el veto sí tocaría `data/leyes.json`) |
| 31 | ~~Carta «Gira presidencial» (#110, 10, 138)~~ **HECHO** (`pol_gira_presidencial` en `data/cartas.json`) | Es una carta más en JSON con efecto regional que ya existe, sin código nuevo. Revisar que no se cruce con «visitas más fáciles», que ya está en curso | `data/cartas.json` (o `data/curadas/`) | **sí** |
| 32 | ~~Dos cartas de alcaldes (#111, parte de 8, 139)~~ **HECHO** (`des_alcalde_fondos`, `des_alcalde_coalicion`) | Son entradas JSON: «Alcalde pide fondos» y «Alcalde se suma». La ficha con el conteo de alcaldías es aparte y más larga | `data/cartas.json`, `data/eventos.json` | **sí** |

## Orden sugerido para una tarde

Primero del 1 al 6 (cambios de una línea, menos de 15 minutos cada uno). Luego el 8 con su entrada en `DECISIONES.md` y el 12. Después del 9 al 11 (navegación) y del 16 al 19 (tutorial; el 17 ya está hecho). El resto es pulido.

Los números entre paréntesis son las mejoras de `presidente-mejoras.md`; los «#» son issues de GitHub.
