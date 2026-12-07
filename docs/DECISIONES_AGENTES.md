# Decisiones de los agentes

## 5-dic-2026 — Fila del panel Nación a 48 px y cierre del zoom 8x en la lista (lista de bots #41 y #9)

- Qué cambió: los botones de la fila Chile / Continente / Redes / Campaña / Mundo del panel Nación pasan de 44 a 48 px de alto, con la constante `PanelNacionCompleto.ALTO_FILA` (sin número suelto en el código). Con letra grande la altura mínima sigue siendo la de la zona táctil (44 px, CLAUDE.md §5). Se marcan `[x]` en `docs/LISTA_BOTS.md` los ítems #9 (el zoom a 8x ya estaba en el código, issue #103 / #129, cubierto por `tests/test_zoom_maximo_8x.gd`) y #41.
- Por qué: botones táctiles más cómodos en la fila de navegación principal de Nación; no cambia reglas, balance ni `data/`.
- Pendiente o issue que cierra: ítems #9 y #41 del Bloque 1 de `docs/LISTA_BOTS.md`.
- Prueba que lo cubre: `tests/test_fila_nacion_48px.gd` (abre el panel, mide cada botón visible, pulsa cada uno y exige que cambie la vista mostrada; caso inválido: Campaña oculta fuera de campaña; caso límite: letra x1,3 y x1,5 con botones de al menos 44 px que siguen cambiando de pestaña).

## 5-dic-2026 — Sistemas v3: unidad fiscal y Ley de Presupuestos mínima (V3-01 y V3-02, rama `feat/v3-presupuesto`)

Autorización del usuario (4-dic-2026, `docs/DISENO_SISTEMAS_V3.md`, CLAUDE.md §2): «3) autorizo», unidad fiscal «si» y orientaciones «por ahora 3». Cambios en `data/` bajo las condiciones de CLAUDE.md §CG.

| Ruta | Antes | Después | Por qué |
|---|---|---|---|
| `leyes.json › unidad_fiscal` | — | `pib_pct_por_punto` 0,1; `musd_por_punto` 330; `rotulo` | V3-01: una sola escala para traducir el índice fiscal a dinero (ilustrativa). Helper `sim/unidad_fiscal.gd`. Fuente nueva `fuentes.json#bcch_pib_2024` (orden de magnitud del PIB). |
| `leyes.json › economia › informe_real › resumen › fiscal` | — | título y plantilla | V3-01: el informe económico trimestral suma un párrafo «Finanzas públicas» con la caja fiscal en US$ y % del PIB (`sim/informe_economia.gd`). |
| `leyes.json › ley_presupuestos` | — | ingreso 30-sep, plazo 60 días, ley simple, 3 orientaciones (expansivo −3 fiscal +1,5 aprobación +0,2 crecimiento; neutro sin efecto; austero +2,5 fiscal −1,5 aprobación −0,15 crecimiento), costo sin despacho 5 de capital, meta de balance (tolerancia 2, 0,5 de riesgo por punto) | V3-02, cifras del documento de diseño. Art. 67 CPR (`fuentes.json#cpr_chile_2026`). |

Decisiones de implementación (`sim/motor_ley_presupuestos.gd`, en `ModulosExtra`):
- El plazo se abre la semana que contiene el 30-sep y dura `plazo_dias`; en esa primera semana sale un aviso sin decisión genérica (no usa `eventos.decidir`, así bots y oros que deciden eventos no cambian). La elección se hace en Gabinete › Fondos (`game/componentes/seccion_ley_presupuestos.gd`), con el costo en dólares de la unidad fiscal.
- Se vota con la votación del Congreso de siempre (`MotorLegal.votar`, tipo `ley_simple`). Si se rechaza, rige igual la orientación del Ejecutivo y cobra capital. Si el jugador no presenta nada, rige la inercia: sin efectos ni estado nuevo (las partidas sin ley no cambian de huella).
- La meta de balance se revisa al abrirse el plazo del año siguiente: si la caja fiscal quedó más de la tolerancia bajo la del momento de la ley, sube `riesgo_ejecucion` (el indicador 0-100 de la tabla de diseño; el riesgo país en puntos base tiene otra escala).
- Retiros (empresas, V3-06/V3-10) y ajustes (subsidios, V3-12) ya van en la entrada del guardado, pero hoy deben ir vacíos (`lp_subdecision_no_disponible`).
- Guardado versión 10 con la entrada `ley_presupuestos`; firma de `tests/oro/formato_guardado.json` regenerada. Prueba: `tests/test_ley_presupuestos.gd`.

## 4-dic-2026 — Fiscal realista y partido nuevo con 0 escaños (rama `fix/fiscal-realista`)

Autorización del usuario (4-dic-2026): «2) si dale» (arreglos fiscales) y «yo acepto 0» (bug 3). Cambios en `data/` bajo las condiciones de CLAUDE.md §CG.

Escala de referencia (auditoría): `fiscal` es un índice 0–100; **1 punto de fiscal ≈ 0,1 % del PIB ≈ US$330 millones (ilustrativo)**. Queda anotada en `data/leyes.json › limites_indicadores › nota`.

| Ruta en `data/leyes.json` | Antes | Después | Por qué |
|---|---|---|---|
| `dinamica.regen_fiscal_semanal` | 0,8 | 0,2 | 0,8 pt/semana ≈ 4 % del PIB al año de superávit pasivo, irreal; 0,2 ≈ 1 % del PIB al año. |
| `sectra.fiscal_por_musd` | 0,05 | 0,003 | Con 1 pt ≈ US$330 M, 1 MUSD ≈ 0,003 pt; 0,05 era ~16 veces más caro de lo real. |
| `sectra.tope_fiscal` | 5 | 8 | Con el costo más bajo, el tope solo acota proyectos muy grandes (≈ US$2.600 M). |
| `economia.efectos.fiscal.riesgo` | — | −0,002 | El riesgo país (puntos base) sube el costo de la deuda: +100 pb sobre la media ≈ −0,2 pt/semana antes del tope. |
| `economia.efectos.tope_fiscal` | 0,2 | 0,3 | Deja espacio al nuevo término de riesgo país. |
| `afiliacion.opciones.propio.escanos_fijos` | — | 0 | Bug 3: el partido recién fundado parte sin escaños propios (los independientes y quienes entran a un partido no cambian). Código: `sim/generador_partido.gd`; prueba: `tests/test_partido_nuevo_cero.gd`. |
| `afiliacion.opciones.independiente.escanos_fijos` (reemplaza `escanos_factor` 0,6 y `escanos_min` 4) | ideología × 0,6, mínimo 4 | 0 | Punto 102 de `docs/MEJORAS_PRUEBA_03DIC.md`. Decisión del dueño (4-dic-2026, textual: «quita»): el independiente también parte sin escaños propios, igual que el fundador; entrar a un partido existente conserva su bancada. Código: `sim/generador_partido.gd`; pruebas: `tests/test_partido_nuevo_cero.gd`, `tests/test_afiliacion.gd`, `tests/test_congreso_invariantes.gd`. |

`sim/motor_economia.gd` ya lee cualquier id de indicador en `efectos.fiscal`: no requiere cambio de código. Validadores: `validate_data`, `validate_tipos` (esqueleto regenerado), `check_constantes`, `check_limits`, `test_validate` en verde.

Efecto secundario corregido: con menos regeneración fiscal, una carta con `fiscal_min` podía quedar en la mano tras una jugada que bajó el fiscal (lo detectó `tests/test_gabinete.gd`). `sim/motor_cartas.gd` ahora llama a `refiltrar_mano()` (en vez de solo robar) al reponer la mano continua. Se regeneraron las huellas de oro (`tests/oro/huellas.json` y las tres `test_prueba_oro_*`) por el cambio intencional de datos; `test_afiliacion` y `test_congreso_invariantes` se ajustaron a la regla nueva (fundador = 0 escaños) sin quitar comprobaciones. `test_rendimiento` falla en local también en `main` (máquina lenta), no por este cambio.

## 5-dic-2026 — Lista de bots, bloque 1: #15 (cierre refresca el día) y marcas de #9 y #41

- Qué cambió: no hay cambio de código ni de `data/`. En `game/pantallas/pantalla_dia.gd`, `_abrir_hito` y `_abrir_urbano` ya pasan `_refrescar` como callback de cierre (cabecera, mano y pantalla). Se añade la prueba que lo demuestra y se marcan `[x]` en `docs/LISTA_BOTS.md` los ítems #15, #9 (zoom a 8x) y #41 (botones a 48 px); estos dos últimos ya estaban hechos según el dueño.
- Por qué: al volver de Transporte u Obra la cabecera y la mano deben reflejar el estado actual del motor, no el de antes de abrir.
- Pendiente que cierra: #15, #9 y #41 de `docs/LISTA_BOTS.md` (bloque 1).
- Prueba: `tests/test_cierre_refresca_dia.gd`. Cierra la obra con el botón de cerrar tras subir los movimientos del motor, y vuelve del mapa urbano tras quitar una carta de la mano, y verifica la pastilla, el texto de movimientos y la selección. Caso límite: abrir y cerrar sin cambios no altera nada. Complementa `tests/test_retorno_refresca.gd`.

## 6-dic-2026 — Mapa sin banderitas, mapa más fino y botones más separados

- Pedido del dueño (textual): «en el juego veo banderitas de chile por el mapa, sacalas, mejora la calidad visual» y «separa un poco los botones».
- Qué cambió: `game/componentes/mapa_decor.gd` ya no dibuja las banderitas de Fiestas Patrias (se quitan `BANDERAS`, `AZUL_BANDERA` y `_bandera`); Navidad (luces) y Año Nuevo (fuegos) se mantienen. El feriado se sigue detectando (`Feriados.fiesta_semana`) y el evento de Fiestas Patrias no cambia. `game/componentes/mapa_chile.gd`: al pintar la caché de la capa base (una vez por cambio, sin costo por cuadro) los contornos van suavizados a 1 px, la sombra de las regiones va en dos capas (más suave) y los nombres de ciudades llevan halo oscuro para leerse nítidos; en vivo (golpe de cámara) se dibuja como antes, sin suavizado, por rendimiento. Paleta congelada intacta (solo colores ya existentes).
- Botones: accesos del mapa (Transporte/Mundo) 8 → 12 px; selector de Nación (Chile/Continente/Redes/Mundo) se queda en 8 px porque ya llena los 390 px (con 12 px «Mundo» se salía de la pantalla, `tests/test_tactil.gd`); barra inferior (Mapa/Comité/Congreso/Gestión) 4 → 8 px. Alturas táctiles sin cambio (≥ 48 px).
- Pruebas: `tests/test_feriados_mapa.gd` comprueba que la capa decorada ya no tiene código ni datos de banderas.

## 7-dic-2026 — P07-06: «Empujar una promesa» y canje de carta (internos)

- Pedido del dueño (textual): «en la parte de internos deben haber facilidades para cumplir nuestras promesas incluso pudiendo canjear la carta que nos lleva a cumplirla» y «hace lo del canjeo de la carta para cumplir promesa» (`docs/PEDIDOS_07DIC.md` P07-06, autorizado en CLAUDE.md, ampliación del 7-dic-2026).
- Qué cambió: en la pestaña «Internos» del panel de Gestión aparece «Empujar una promesa» (`game/componentes/panel_canje_promesa.gd`, sin pantalla nueva). Lista las promesas de campaña pendientes con su carta; si se puede, el jugador entrega una carta de su mano y recibe la de la promesa en el mismo lugar (la entregada va al descarte). Cuesta 1 movimiento interno y 2 de capital, o 6 de satisfacción del aliado más satisfecho si no alcanza el capital; tope de 4 canjes por mandato (se renueva con cada periodo de la carrera). No se ofrece si la promesa ya está cumplida, si su carta ya está en la mano, si no está disponible (sin ministro del área o ya ejecutada) ni si es una ley (las leyes van por la agenda legislativa); cada caso muestra su razón (`game/componentes/razones.gd`).
- Atajo de promesas (`game/componentes/acciones_rapidas.gd › ir_a_promesa`): si la carta no está en la mano y el canje es posible, abre Gestión › Internos con esa promesa primero.
- Motor: `sim/motor_canje_promesa.gd` (`motor.mod.canje`), determinista. Guardado versión 11 con la entrada `canje_promesa` (idx, carta, pago), reproducida en `sim/partida.gd`; `docs/FORMATO_GUARDADO.md` y `tests/oro/formato_guardado.json` al día.
- Datos (§CG, «autorizo lo de tocar data»): nueva sección `data/leyes.json › internos_promesas` (costo_internos 1, costo_capital 2,0, costo_satisfaccion 6,0, tope_por_mandato 4; cifras ilustrativas). Esqueleto de `validate_tipos` regenerado.
- Prueba: `tests/test_canje_promesa.gd` (carta correcta en la mano y la elegida fuera, costo, tope, rechazos sin cambio de estado, promesa cumplida no ofrecida, leyes excluidas, replay idéntico y botón del panel).

## 7-dic-2026 — Cuatro bugs de la prueba del dueño: semanas, «Salir», caja fiscal y efectos a futuro

1. **Cabecera en semanas.** Dueño (textual): «en el lado izquierdo superior debería decir semanas no días». En gobierno la cabecera de la pantalla del día decía «Día N» (días internos); ahora dice «Semana N» (`estado.turno_actual`; 1 turno = 1 semana), en vertical y en el formato horizontal de escritorio (los dos usan la misma etiqueta). Campaña y oposición ya decían «Sem.». Código: `game/pantallas/pantalla_dia.gd`; `tests/test_veracidad.gd` espera «Semana N». Prueba: `tests/test_cabecera_semanas.gd`.
2. **«Salir» en el mapa urbano.** Dueño (textual): «al momento de meterse al mapa debería el botón de salida decir salir no 2d». El botón que cierra el mapa del Gran Santiago (Transporte) decía «2D»; ahora dice «Salir». El par «2D / 3D» del Comité no se toca: allí no es una salida sino el cambio de vista. Código: `game/pantallas/pantalla_urbano.gd`; pruebas: `tests/test_cabecera_semanas.gd`, `tests/test_retorno_refresca.gd`, `tests/test_cierre_refresca_dia.gd`.
3. **Sin caja fiscal no se juega lo que cuesta fiscal.** Dueño (textual): «cuando el fiscal llega a 0 nos sigue permitiendo usar cartas con fisco y eso está mal». Causa: el motor no validaba el costo fiscal; el indicador solo se recortaba en 0, así que con la caja vacía las cartas con costo fiscal salían gratis. Arreglo en `sim/` (paso Presupuesto, después de Legal): `MotorLegal.presupuesto()` rechaza con razón `fiscal_insuficiente` cuando lo que pide la acción (suma de sus efectos negativos de `fiscal`) supera la caja, y trae el Corrector (cuánto hay, cuánto pide y qué hacer). Regla 6 (nunca un «no» seco): una carta de efecto inmediato (sin ley, obra ni propuesta) se juega en su **versión viable**, escalada a lo que la caja alcanza a pagar, si eso es al menos `dinamica.ratio_obra_min` (10 %); con la caja en 0 se rechaza. Las leyes y las variantes del Comité se rechazan enteras. Se aplica al jugar o delegar una carta, al presentar una ley por la agenda y al aprobar una variante del Comité; la campaña no tiene caja. El rechazo no gasta movimientos ni registra entrada. `vista_carta` suma `fiscal_ok`. Texto en `game/componentes/razones.gd`. Prueba: `tests/test_fiscal_insuficiente.gd`.
4. **Efectos a futuro de las leyes.** Dueño (textual): «el impacto de las cartas parece no seguir durante la historia». Causa encontrada: una ley con efecto a futuro (`diferido`) lo programaba **al presentarse**; con la tramitación por etapas (agenda) el beneficio llegaba antes de que la ley rigiera, o llegaba aunque el Congreso la rechazara. Ahora se programa **al aprobarse** y cuenta desde ese día; la ficha dice «En N semanas desde que se apruebe». Las cartas sin ley no cambian. Los efectos pendientes ya sobrevivían al guardado y la carga (se comprueba). Código: `sim/motor_cartas.gd`, `game/componentes/ficha_ampliada.gd`. Prueba: `tests/test_diferido_persiste.gd`.
   - Lo que no es un bug pero explica la sensación (no se cambia, queda como propuesta): la aprobación que da una carta vuelve cada semana hacia el ancla (`dinamica.reversion_semanal` = 0,1 en gobierno: la mitad del efecto se va en unas 6–7 semanas; `campana.reversion_semanal` = 0,38 en campaña: la mitad en 1–2 semanas). El jugador no ve por qué baja. Propuesta mínima, sin pantallas nuevas: anotar la reversión como motivo de la semana («la novedad se diluye») con `fx.anotar`, como ya se hace con la luna de miel, y que el dueño decida si quiere una reversión más lenta en `data/leyes.json`.
- Determinismo y balance: los cambios 3 y 4 cambian partidas (ya no se juegan cartas sin caja y los efectos a futuro de las leyes llegan en otra semana); se regeneraron a propósito las huellas de oro (`tests/oro/huellas.json`, `test_prueba_oro_30_dias`, `test_prueba_oro_completa`). Los bots (`tests/bots.gd`) ya no eligen cartas o leyes que la caja no paga. En `tests/test_balance.gd` la crisis del bot «codicioso» sube de ≈ 4 % a ≈ 19 % (techo 26 %): antes la caja en 0 no frenaba nada. Sin la versión viable subía a ≈ 37 % y rompía el balance; si el dueño quiere el gobierno menos exigente, la palanca es `dinamica.regen_fiscal_semanal` en `data/leyes.json` (no se tocó).

## 7-dic-2026 — P07-01: consola de trucos escondida

- Dueño (textual): «la consola de trucos es por ahora solo de prueba quizás más adelante sea fija» y «la consola de comando debe estar escondida, y debe poder abrirse de forma secreta».
- Gesto secreto: 7 toques seguidos (en 3 s) sobre la cabecera «Semana N» del día (`data/leyes.json › trucos`). No aparece en ningún menú ni botón; la cabecera se ve igual.
- Motor: `sim/motor_trucos.gd` (`motor.mod.trucos`): aprobación nacional y por región, capital, cohesión, caja fiscal, movimientos, internos, indicadores económicos y satisfacción de cada aliado. Cada cambio es una entrada «ext» (módulo «trucos»), así que el guardado se reproduce idéntico sin subir la versión; no usa el RNG.
- La partida queda marcada «con trucos» desde el primer uso y no se puede quitar; los logros (P07-02) deberán ignorarla.
- UI: `game/componentes/consola_trucos.gd`. Prueba: `tests/test_trucos.gd`.

## 7-dic-2026 — P07-02: logros con bono de aprobación (sin tope)

- Dueño (textual): «de cumplir todas las promesas se agrega un logro y da un beneficio de 1 por ciento de aprobación por semana», «agregar logros, por cada logro un 0,4 de aprobación por semana» y «sin tope».
- 10 logros en `data/leyes.json › logros › catalogo` (el catálogo vive ahí y no en un `data/logros.json` aparte, para no sumar un archivo al validador). «Palabra cumplida» suma 1,0 por semana; cada otro, 0,4. Se suman sin tope y solo respetan el techo de 100 de la aprobación.
- Motor: `sim/motor_logros.gd` (`motor.mod.logros`), al final del amanecer de gobierno (después del piso y de la luna de miel). Se derivan del estado: no hay entrada nueva en el guardado y el replay los recalcula igual. Una partida «con trucos» no gana logros.
- UI: sección «Logros» en Gestión › Internos, junto a «Empujar una promesa» (`game/componentes/seccion_logros.gd`).
- Balance: `test_balance` sigue OK. Las huellas de oro (4 semanas, 30 días, integral y `tests/oro/huellas.json`) se regeneraron a propósito porque el bono cambia la aprobación de los bots.
- Prueba: `tests/test_logros.gd`.

## 7-dic-2026 — P07-07: aprobación ligada al partido y al sector

- Dueño (textual): «la aprobación también debe estar ligada a la opinión del partido, sector político y al jugador».
- `sim/sintonia.gd` (`motor.mod.sintonia`): cada semana de gobierno suma a la aprobación nacional 0,4 × ánimo de tu partido + 0,3 × ánimo de tus aliados (pesado por afinidad), acotado a ±3 (`data/leyes.json › aprobacion_sintonia`). Va en los motivos de la semana («sintonía con tu partido y tu sector»). El peso del personaje es 0 hasta que exista V3-15.
- No se tocó el piso ideológico (ya sube o baja con la satisfacción de la coalición en `sim/piso_ideologico.gd`).
- Huellas de oro regeneradas a propósito. `test_balance` OK. Prueba: `tests/test_sintonia.gd`.

## P07-03 Vocería de gobierno (7-dic-2026)
- Dueño: «vocería que sube aprobación» (`docs/PEDIDOS_07DIC.md`).
- `sim/motor_voceria.gd` (`motor.mod.voceria`): una vocería por semana de gobierno (instalar tema, desmentir, defender un logro), cuesta 1 movimiento, rinde menos si se repite el mismo tipo (decaimiento 0,6) y puede salir mal con su riesgo; con aprobación bajo 35 el riesgo sube. «Defender» exige un logro. Cifras en `data/leyes.json › voceria`. RNG propio con `Huella.fnv32`, entrada `ext` en el guardado (sin cambio de versión).
- Interfaz: sección al inicio del panel de redes en gobierno. Prueba: `tests/test_voceria.gd`.

## P07-05 Ministros que consultan (7-dic-2026)
- Dueño: «ministros que consultan» (`docs/PEDIDOS_07DIC.md`).
- `sim/motor_consultas.gd` (`motor.mod.consultas`): cada 4 semanas de gobierno un ministro del gabinete (azar propio sembrado) consulta un proyecto de su cartera: aprobarlo (+lealtad, −capital), darle presupuesto (+lealtad mayor, −fiscal) o posponer (−lealtad, −cohesión). Si vence (2 semanas) sin respuesta cuenta como posponer. La lealtad por cartera se suma a la relación en `MotorPresupuesto.fraccion_alineada`. Cifras en `data/leyes.json › consultas_ministros`; entrada `ext` (módulo «consultas»), sin cambio de versión de guardado.
- Adaptación: en vez de eventos `consulta_ministro_*` en `data/eventos.json` (que alterarían el sorteo de todos los eventos), es un módulo con su propia tarjeta arriba de los movimientos internos (Gabinete › Internos).
- Huellas de oro regeneradas a propósito. `test_balance` OK. Prueba: `tests/test_consultas.gd`.

## P07-04 Asesores que avisan (7-dic-2026)
- Dueño: «asesores que avisan de proyectos sin terminar» (`docs/PEDIDOS_07DIC.md`).
- `sim/avisos_asesores.gd` (`motor.mod.avisos`): solo lectura. Con asesores contratados, revisa las obras en curso con retrasos y las leyes de tu agenda con urgencia simple que aún tardan ≥ 28 días en su etapa, y da hasta 2 avisos por semana (lo más atrasado primero), cada uno firmado por un asesor y con la acción que lo empuja (acelerar con un movimiento interno o subir la urgencia). Cifras en `data/leyes.json › asesores_aviso`. No toca guardado ni huella de la partida.
- Interfaz: tarjeta «Avisos de tus asesores» arriba de los movimientos internos (Gabinete › Internos), en vez del botón «Ir al proyecto» en la cola de eventos. Prueba: `tests/test_avisos_asesores.gd`.

## P07-10 Modernizar el Estado (7-dic-2026)
- Dueño: «modernización del Estado» (`docs/PEDIDOS_07DIC.md`).
- Cuatro etapas en orden como reformas de la Presidencia en `data/leyes.json › instituciones › reformas` (`mod_*`, campo `modernizacion` y `requiere`): gobierno digital, compras públicas, servicio civil (LOC, resistencia de los gremios: −cohesión) y simplificación de trámites. Cada una baja el riesgo de ejecución de obras y mueve fiscal, capital o aprobación; se votan con el quórum de su tipo de norma. `MotorInstituciones.modernizacion()` da el avance y el panel de instituciones lo muestra. Se guarda con la entrada `ext` de instituciones (sin cambio de versión).
- Adaptación: en vez de cartas `modernizacion_*` en el mazo, reusa las reformas institucionales (mismo costo y espera). Prueba: `tests/test_modernizacion.gd`.

## #14 Volver de Transporte a la pestaña anterior (7-dic-2026)
- Al cerrar `PantallaUrbano` se repinta la cabecera y, si había una pestaña abierta (Congreso, Comité, Gabinete, Nación), se rehace con `_abrir_panel(_panel_actual)` (`game/pantallas/pantalla_dia.gd`). Sin cambios en `data/`.

## #4 / #71 / #72 La cola de eventos espera al tutorial (7-dic-2026)
- `Tutorial.abierto(capa)` dice si hay un tutorial o la ayuda del primer día de gobierno en la capa; `PantallaDia._siguiente_evento` no saca eventos mientras tanto (antes `retomar_decisiones` podía abrir uno encima). `_cerrar` libera el nodo antes de emitir `cerrado`, para que la cola siga al cerrarlo. Sin cambios en `data/`.

## #77 El tutorial resalta el botón exacto (7-dic-2026)
- Los botones de `Barras.nav` llevan nombre `Nav_<pestaña>` y `Barras.boton_nav(nav, id)` los busca (si no está, devuelve la barra). Los objetivos del tutorial y de la ayuda de gobierno apuntan a Gabinete, Mapa o Congreso según el texto del paso, en vez de repetir `_nav`. Sin cambios en `data/`.

## #106 Asistencia de presentes rotulada como supuesto (7-dic-2026)
- Bajo el hemiciclo del Congreso, una línea: «Asistencia a las votaciones: 90 % de presentes (supuesto ilustrativo).», leída de `data/leyes.json › congreso › asistencia_presentes` (solo lectura; `game/pantallas/paneles_dia.gd`).

## #174 La alternativa del Corrector siempre a la vista (7-dic-2026)
- `Razones.texto` agrega la `alternativa` de cualquier rechazo que la traiga (antes solo con `fiscal_insuficiente`), sin repetirla. En el panel de presupuesto, si el motor no trae alternativa se muestra una salida genérica. `sim/motor_presupuesto.gd` no cambia.

## #92 Tribunal Constitucional y Promulgación en pasos separados (7-dic-2026)
- El «Camino de la ley» (`OverlaysDia._camino`) pasa de 3 a 4 pasos: origen, revisora, «Tribunal Constitucional (control o recurso, si corresponde)» y «Promulgación», en el orden real. Sin cambios en `data/`.

## #1 / #13 Botón «Transporte» fijo: ya estaba hecho (7-dic-2026)
- Ya resuelto por el issue #99 (commit 3df8838): `CuerpoDia._accesos` pone el botón redondo «BotonTransporte» (48 px) en la esquina del mapa, en campaña y gobierno, y abre `PantallaUrbano`. Comprobado con `tests/test_accesos_mapa.gd`. Solo se marca en la lista; no se agrega un sexto botón a la barra inferior (eso sería una decisión de diseño).

## #6 / #121 Acceso directo al continente (7-dic-2026)
- Junto a «Transporte» y «Mundo», en la esquina del mapa (`CuerpoDia._accesos`), un tercer botón redondo de 48 px «AccesoContinente» abre Nación › Continente (vista 1), en campaña y gobierno. Prueba ampliada: `tests/test_accesos_mapa.gd`. Sin cambios en `data/`.

## #3 Obras de Metro en la Región Metropolitana: ya estaba hecho (7-dic-2026)
- Resuelto en el commit 23aec98: `MotorCartas.aprobar_propuesta` usa `prop.region` antes que la región elegida en el mapa, y las 5 propuestas de `data/propuestas.json` traen región (4 en la RM, el tren a Valparaíso en Valparaíso). Solo se marca en la lista; sin cambios de código ni en `data/`.

## #8 Alcaldes visibles, ilustrativos (7-dic-2026)
- Sin pantalla nueva: al pedir el detalle de una región (que no sea la RM, que abre el Metro) desde el riel del mapa, el aviso con la ficha breve suma «Alcaldes (ilustrativo): <comuna>, <nombre> · <comuna>, <nombre>»: la capital regional y otra comuna grande, con **nombres ficticios** (`AlcaldiasTexto.ALCALDES` / `alcaldes()`, `game/componentes/alcaldias_texto.gd`). Solo presentación: no entra en la simulación, el guardado ni la huella. Prueba: `tests/test_alcaldias_gira.gd`. Sin cambios en `data/`.

## #129 Puertos reales en el mapa (7-dic-2026)
- `MapaDecor.PUERTOS`: Arica, Iquique, Antofagasta, Coquimbo, Valparaíso, San Antonio, Talcahuano, Puerto Montt y Punta Arenas con su latitud y longitud reales, marcados con un ancla pequeña; los dos barcos que se mecen ahora están frente a Valparaíso y San Antonio (antes, en posiciones fijas sin sentido geográfico). `MapaChile.punto_geo(lat, lon)` usa la misma proyección que `tools/geo/simplificar_regiones.py` (`regiones_mapa.json › proy`) y sigue el zoom. Fuente nueva en `data/fuentes.json`: `puertos_chile_2026` (único cambio en `data/`; no altera la huella: la prueba de oro integral sigue igual).

## Pendiente rápida 6: «N propuestas nuevas» según la región (7-dic-2026)
- La tarjeta de la región (`PanelesDia.pintar_region`) cuenta las `propuestas_abiertas` cuya `region` en `data/propuestas.json` es la elegida (antes decía «1 propuesta nueva» solo en la RM, aunque la propuesta fuera de Valparaíso). Prueba: `tests/test_propuesta_region.gd`. Sin cambios en `data/`.

## Pendientes rápidas que ya estaban hechas (7-dic-2026)
- Comprobado en el código y marcado HECHO en `docs/PENDIENTES_RAPIDAS.md`: 2 (fila Nación a 48 px, #41), 3 (Mundo también en campaña, #100), 4 (`MapaDecor` respeta «Reducir movimiento»), 5 (respaldo con `push_warning`), 9 (callbacks de Transporte/Obra, #15), 10 (botón Transporte, #1/#13), 13 (asistencia como supuesto, #106), 19 (botón exacto del tutorial, #77), 20 (`Feedback.vibrar` en `mano_ui.gd`), 21 (pausa: «Continuar» primero y más alto), 26 (confeti en `pantalla_eleccion.gd`), 27 (caché estática de `vecinos.json` y `sudamerica.json`) y 28 (`Barras.fecha_texto` en la cabecera). Sin cambios de código.

## Pendiente rápida 15: margen de la votación (7-dic-2026)
- En la página de cada cámara, la línea «Requiere N votos de M» suma « · X votos de margen» (o « · justo en el umbral») cuando se aprueba, igual que ya decía « · faltaron X» al rechazarse (`OverlaysDia._pagina_votacion`). Prueba ampliada: `tests/test_claridad.gd`. Las pendientes 12 (la afiliación ya dice «Sin escaños propios al partir», desde `data/leyes.json › afiliacion`) y 14 (la línea «Requiere N votos de M» ya existía) se marcan como hechas.

## Pendiente rápida 23: distintivos en Comité y Congreso (7-dic-2026)
- `Barras.distintivos(nav, motor)` pone un número en oro sobre «Comité» (propuestas abiertas) y «Congreso» (proyectos propios de la agenda en trámite), solo en gobierno; se repinta al cambiar de pestaña y con la cabecera (`pantalla_dia.gd`). Prueba: `tests/test_distintivos.gd`. Se marcan como ya hechas la 16 (el tutorial ya dice «PASO N DE M») y la 24 (la agenda y la coalición ya tenían textos de vacío; Cartera no tiene listas vacías). Sin cambios en `data/`.

## Pendiente rápida 29: «¿Sabías que…?» con el artículo de la CPR (7-dic-2026)
- Al promulgarse una ley votada en la semana, la tarjeta de consecuencias suma «¿Sabías que…? Este tipo de norma se rige por el <artículo>.», leído de `data/leyes.json › tipos_ley › articulo_constitucional` (solo lectura; `OverlaysDia.eventos_de_votaciones` lo pasa en `votacion.articulo`). Prueba ampliada: `tests/test_claridad.gd`.
