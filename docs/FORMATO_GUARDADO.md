# Formato del guardado y del replay (26-nov-2026)

El juego guarda **solo lo que el jugador decidió**; todo lo demás se reconstruye jugando de nuevo, de forma exacta, porque el núcleo es determinista (misma semilla + mismas entradas = mismo resultado).

## Ranuras de guardado (7-dic-2026, decisión 11)
Hay tres ranuras (`game/componentes/ranuras.gd`, elegidas en Opciones). La **ranura 1 es `user://guardado.json`** con su `.bak` y `.cache` de siempre: el guardado que ya existía pasa a ser la ranura 1 sin mover ni reescribir nada. Las ranuras 2 y 3 son `user://guardado_2.*` y `user://guardado_3.*`, con el mismo formato y las mismas reglas de respaldo e instantánea. La ranura activa se guarda en `user://ajustes.json` (`ranura`) y `Main` la toma al mostrar el menú. El formato del archivo no cambia (versión igual).

## Archivo `user://guardado.json`
| Clave | Tipo | Qué es |
|---|---|---|
| `version` | entero | Versión del formato (`ValidarGuardado.VERSION`, hoy 13; la 13 agrega la entrada `inscribir` (region, mujeres, hombres) de la etapa previa y la marca opcional `previa` (booleana) del partido: `docs/DECISIONES.md` §DZ; la 12 agrega la entrada `adp` (accion «directo», «mantener» o «concurso», id del servicio, perfil «tecnico», «politico» o vacío) de los nombramientos de la Alta Dirección Pública: `docs/DECISIONES.md` §DS; la 11 agrega la entrada `canje_promesa` (idx, carta, pago) de «Empujar una promesa»: `docs/PEDIDOS_07DIC.md` P07-06 y `docs/DECISIONES_AGENTES.md`; la 10 agrega la entrada `ley_presupuestos` (anio, orientacion, retiros, ajustes) de la Ley de Presupuestos anual: `docs/DISENO_SISTEMAS_V3.md` §G y `docs/DECISIONES_AGENTES.md`; la 5 agrega la entrada `recompensa`, sin claves, del video voluntario: `docs/DECISIONES.md` §CK; la 6 agrega la entrada `red` (idx, accion) de las redes sociales: §CR; la 7 agrega la entrada `opo` (accion, id) de la oposición activa: §CS; la 8 agrega la entrada `camp` (accion, a, b, c) de la campaña activa: §CV; la 9 agrega la entrada genérica `ext` (modulo, accion, a, b) de los módulos añadidos, hoy las visitas de Estado: §CX). Un guardado con versión mayor que la del juego se rechaza. |
| `huella_datos` | texto | Huella de los datos (`Datos.huella_rapida`) con que se jugó. Si no coincide con la del juego, el guardado se descarta. |
| `semilla` | entero | Semilla de la partida (todo el azar sale de ella). |
| `partido` | diccionario | El partido creado o elegido (nombre, sigla, ejes, escaños, `indicadores_iniciales`, afiliación, dificultad, habilidad…). Los decimales se redondean a 6 cifras para que JSON los reproduzca exactos. |
| `entradas` | lista | Historial de decisiones, en orden. Cada una lleva `tipo` y las claves de su tipo. |

### Tipos de entrada (tabla `ENTRADAS` en `sim/validar_guardado.gd`)
`ley_presupuestos` (anio: año de ingreso; orientacion: «expansivo», «neutro» o «austero»; retiros y ajustes: diccionarios, hoy siempre vacíos hasta V3-06 y V3-12; se reproduce con `MotorLeyPresupuestos.presentar`), `canje_promesa` (idx: carta de la mano que se entrega; carta: id de la carta de la promesa; pago: «capital» o id del aliado que paga con satisfacción; se reproduce con `MotorCanjePromesa.canjear`), `inscribir` (region, mujeres, hombres: candidaturas parlamentarias de la etapa previa, versión 13; 0 y 0 retira la lista; se reproduce con `EtapaPrevia.inscribir`), `adp` (accion «directo» con perfil «tecnico» o «politico», «mantener» (ratificar al jefe vigente, sin gastar cupo) o «concurso», estas dos con perfil vacío; id del servicio de `data/leyes.json › adp › servicios`; se reproduce con `MotorAdp.reproducir`), `red` (idx, accion), `opo` (accion, id), `ext` (modulo, accion, a, b: acción de un módulo añadido; modulo «mundo», accion «visita», país en `a` y objetivo en `b`; modulo «dip», acciones «ingreso», «cerrar_ingreso», «candidatura», «gestion», «votacion» y «voto», con el organismo, el grupo o la postura en `a`; modulo «inst», accion «reforma», con la reforma en `a`; modulo «lpd», debate de la Ley de Presupuestos: «abrir» con orientación en `a` y modo en `b`, «mover» hacia `a` desde `b`, «ceder», «mantener» y «votar»), `camp` (accion, a, b, c: spot con sus tres partes, o trabajo en terreno con la región en `a`), `jugar` (idx, ministro, region, delegada), `gabinete` (ids), `asesor` (accion, id), `coalicion` (accion, id), `cuota` (id, clase, valor, quitar), `meta`, `sector` (sector, dir), `errores`, `acelerar` (idx), `aprobar_propuesta` (prop, variante, region, custom, nombres), `sectra` (pid), `presentar` (carta, urgencia, ministro, region, delegar: agenda legislativa, BM), `continuar`, `decision` (evento, idx), `bala` (id, objetivo, reducida), `recompensa` (sin datos; video voluntario, versión 5), `presupuesto` (accion, slot, nivel, prio), `cerrar`, `eleccion`. Las tres últimas sin datos propios marcan el paso del tiempo: `cerrar` termina la semana, `eleccion` vota, `continuar` abre el periodo siguiente de la carrera.

## Cómo se carga (`Partida.cargar`)
1. `Main.continuar_guardado` descarta (renombra a `guardado_descartado.json` y vuelve al menú con aviso) un archivo ilegible, sin semilla o entradas, o de otra huella de datos.
2. `ValidarGuardado.guardado_valido` revisa la forma: versión, semilla, partido con sus indicadores y cada entrada con las claves y tipos de su tipo. Si falla, se descarta igual.
3. Con una **instantánea** válida (`user://guardado.cache`, ver `sim/instantanea.gd`) el estado se restaura directo (≈ 12 ms). La instantánea solo vale si coinciden el SHA-256 del `guardado.json`, la huella de datos y el esquema completo de `EstadoSimulacion`; si no, se ignora.
4. Sin instantánea, `Partida.reproducir` crea la partida con semilla y partido y aplica cada entrada con el mismo código que usa la interfaz (≈ 130 ms; 54 guardados intermedios de partidas de 208 turnos probados en `test_replay_intermedio`).

## Qué se rompe al cambiar algo
| Cambio | Efecto en los guardados viejos | Qué hacer |
|---|---|---|
| Cualquier archivo de `data/` que entra en `Datos.cargar_todo` (cartas, eventos, leyes, ministros, regiones…) | Cambia `huella_datos`: los guardados se descartan con aviso | Es lo esperado entre versiones; no hay migración. Para una prueba cerrada, congelar los datos. |
| Orden o semántica del azar (cuántas veces se llama al RNG, en qué orden) | El replay diverge: otra partida con las mismas entradas | Regenerar los oros (`tests/test_prueba_oro_*`, `tests/oro/huellas.json`) y asumir que los guardados viejos no valen |
| Una clave nueva obligatoria en una entrada, o un tipo nuevo | `ValidarGuardado` rechaza los guardados viejos (o los nuevos, si falta en la tabla) | Subir `ValidarGuardado.VERSION`, actualizar `ENTRADAS`, regenerar `tests/oro/formato_guardado.json` |
| Un campo nuevo o con otro tipo en `EstadoSimulacion` | La instantánea vieja se ignora (el esquema no coincide); el guardado sigue valiendo | Nada; se vuelve a reproducir una vez |
| El significado de un campo del estado sin cambiar su nombre ni tipo | La instantánea vieja se restauraría mal | Subir `Instantanea.VERSION` |

## Pruebas que vigilan el formato
- `tests/test_formato_guardado.gd`: **falla si cambian las claves del archivo o las de las entradas sin subir `VERSION`** (firma en `tests/oro/formato_guardado.json`; regenerar con `-- --regenerar` solo tras subir la versión).
- `tools/check_entradas.py`: todo tipo que el motor registra está en la tabla.
- `tests/test_guardado_estructura.gd`, `test_guardado_danado`, `test_instantanea`, `test_carga_rapida`, `test_replay_intermedio`, `test_determinismo` (4 carreras completas con huella fija).

## Corrupción a mitad de escritura (revisión del 26-nov-2026)
- **Hoy:** `Main.guardar()` escribe `guardado.json.tmp` y lo renombra sobre `guardado.json`; un corte durante la escritura deja el archivo anterior intacto (probado en `test_guardado_danado`). La caché de carga (`guardado.cache`) es desechable: solo se usa si su SHA coincide con el archivo existente.
- **Respaldo (resuelto el 26-nov-2026, commit f7ffd8c de «Diseño visual»):** `guardar()` copia el guardado bueno a `user://guardado.bak` antes de renombrar el `.tmp`; `continuar_guardado()` prueba el respaldo cuando el guardado no pasa la validación (huella, semilla, entradas y `ValidarGuardado`) y avisa «Recuperamos tu partida de hace un momento»; si tampoco sirve, descarta como antes (`guardado_descartado.json`). Una partida nueva borra el guardado y su respaldo. Prueba: `test_estados` (guardado truncado a 0 bytes y al 40 % con respaldo válido).
- **Higiene de pruebas:** `user://` se comparte entre pruebas; toda prueba que escriba un guardado dañado a propósito y espere el descarte debe borrar antes `user://guardado.bak`.

## Etapa previa y migración (versión 13, 8-dic-2026, §DZ)
- El partido de una partida nueva lleva `previa: true` (lo pone `Main` al crear la partida si `leyes.json › etapa_previa › activo`); `MotorTurno.aplicar_partido_inicial` deja entonces la partida en la etapa `previa` (8 semanas desde el 27-jul-2025) y la reproducción hace lo mismo, porque el partido viaja en el guardado.
- **Migración:** un guardado de versión ≤ 12 se reproduce empezando en la campaña con candidaturas automáticas (una lista completa por región, cuota cumplida), que es la elección de la etapa 1: `Partida.reproducir` quita la marca `previa` si la versión es menor que `ValidarGuardado.VERSION_ETAPA_PREVIA`.
- **Si otra rama sube la versión** (ya pasó con la ADP, que tomó la 12): al fusionar, `VERSION` pasa a la siguiente libre y `VERSION_ETAPA_PREVIA` al número en que entró la etapa previa; se regenera `tests/oro/formato_guardado.json` con `-- --regenerar` y se ajusta `tools/constantes_aceptadas.json`.

## Carta exterior sobre un país (versión 14, 8-dic-2026, §EE)
- Al arrastrar una carta de relaciones exteriores sobre un país del mapa del continente, después de la entrada `jugar` va una entrada `ext` con `modulo = "mundo"`, `accion = "destino"`, `a` = ISO del país y `b` = id de la carta (`MotorMundo.jugar_exterior`). El replay marca ese país en la última jugada de la carta y la relación se mueve con él (`MotorEventos.gestiones_exteriores`).
- No cambia la forma de las entradas; se sube la versión para que una versión anterior del juego no cargue un guardado que reproduciría con otra relación. Los guardados ≤ 13 se cargan igual que antes.
