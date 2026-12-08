# Decisiones de los agentes

## 7-dic-2026 — Ley de Presupuestos: reparto por partidas y debate en el Congreso (V3-26 y V3-27, rama `feat/ley-presupuestos`)

Autorización del usuario (4-dic-2026, `docs/DISENO_SISTEMAS_V3.md` §G «Meta posterior», CLAUDE.md §2): «por ahora 3 como meta para salida que sea por temas y ministerios, y que se pueda tomar las recomendaciones o simplemente relleno automático o manual, esa parte puede ser como todo un debate que haga vivo el juego». Cambios en `data/` bajo las condiciones de CLAUDE.md §CG.

| Ruta | Antes | Después | Por qué |
|---|---|---|---|
| `leyes.json › ley_presupuestos › debate` | — | 6 partidas (salud, educación, seguridad y justicia, vivienda y desarrollo social, obras y transporte, resto del Estado) con sus ministerios, base (suma 100) y efectos por punto sobre la base; reparto automático por orientación; recomendación (bono 2 si el ministro del área tiene afinidad ≥ 0,6); paso 2 y mínimo 4; apoyo entre −0,10 y +0,15; 3 demandas (ministro, oposición, comisión mixta) con ceder/mantener y titular de prensa | V3-26 y V3-27. Cifras ilustrativas. |

Decisiones de implementación (`sim/debate_presupuestos.gd`, `motor.mod.debate_lp`):
- El proyecto se ingresa en el plazo con orientación y modo (`abrir`); se ajusta con `mover` (de una partida a otra, de a `paso`), y cada semana llega una demanda determinista (`Huella.fnv32` de semilla, ciclo, año y semana) que se responde con `ceder` o `mantener`. Todo son entradas «ext» del módulo `lpd`; el estado vive en `estado.extra["lpd"]` (se lee con valor por defecto, la clave solo se crea al ingresar).
- El apoyo ganado entra como recargo negativo de `MotorLegal.votar` (votos extra en cada cámara). La votación se pide a mano o llega sola en la última semana del plazo (`amanecer`). `MotorLeyPresupuestos.presentar` se separó en `presentar` (registra) y `aplicar` (sin registro), que usa también el debate. Con un debate abierto, presentar sin debate se rechaza (`lp_en_debate`).
- El reparto rige aunque el Congreso no despache (Art. 67 CPR): cada punto sobre o bajo la base aplica los efectos de su partida.
- «Lealtad en juego» de los ministros se modela con la cohesión del gobierno (no se tocó el gabinete). La oposición condiciona votos con el apoyo; no se reutilizó `motor_oposicion` para no mezclar estados.
- Interfaz sin pantalla nueva: la tarjeta de Gabinete › Fondos marca la orientación, ofrece los 3 modos y «Presentar sin debate»; con debate abierto muestra partidas con «−»/«+», la demanda con su titular, la probabilidad de despacho y «Pedir la votación» (`game/componentes/seccion_debate_presupuestos.gd`), con nota al pie de cifras ilustrativas.
- Gancho V3-10: el retiro anual de empresas entrará en `MotorLeyPresupuestos.aplicar` como otra subdecisión; hoy `retiros` y `ajustes` siguen rechazándose si no van vacíos.
- Huellas: sin cambios (las partidas que no abren el debate no tocan el estado nuevo); las pruebas de oro pasan con las mismas constantes.
- Prueba que lo cubre: `tests/test_debate_presupuestos.gd` (modos que suman 100, rechazos sin cambios, mover hasta el mínimo, una respuesta por semana, apoyo, votación pedida y automática, efecto del reparto en la aprobación, replay idéntico e interfaz); `tests/test_ley_presupuestos.gd` ajustado al toque que ahora marca la orientación.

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
## Veto presidencial (7-dic-2026)
- Dueño: «si haz el veto». La firma animada ya existía (`game/componentes/firma_ley.gd`); faltaba decidir Firmar o Vetar.
- `sim/motor_veto.gd` (`motor.mod.veto`): desde la semana 3 de gobierno y cada 6 semanas el Congreso despacha una moción parlamentaria ilustrativa a tu escritorio. Promulgar aplica sus efectos; vetar cuesta 3 de capital y la moción cae, salvo que las Cámaras insistan con dos tercios (probabilidad mayor con baja aprobación): entonces se promulga igual y pierdes más capital y algo de aprobación. Sin decisión en 4 semanas se promulga sola (art. 73 y 75 CPR). Cifras y mociones en `data/leyes.json › veto`; entrada `ext` (módulo «veto»).
- Interfaz: tarjeta arriba de la pestaña «Congreso» cuando hay proyecto pendiente. Huella de oro completa regenerada a propósito. Prueba: `tests/test_veto.gd`.

## #18 Ficha de región (7-dic-2026)
- Dueño: «si crea la ficha de region».
- `game/componentes/ficha_region.gd`: tocar otra vez una región elegida en el riel (que no sea la Metropolitana, que sigue abriendo el mapa urbano) abre una ficha propia: población, aprobación regional frente a la nacional, piso del voto duro, obras en curso y terminadas en la región y alcaldías, con «Ver todo el país» (Nación) y «Cerrar». La región queda elegida para la próxima carta. Solo presentación. Prueba: `tests/test_ficha_region.gd`; `tests/test_mapa_zoom.gd` actualizado.
## V3-03 Catálogo de empresas del Estado (7-dic-2026)
- Dueño: «deberían ser todas las de la vida real, y en las que el estado aun tiene algo de control» (`docs/DISENO_SISTEMAS_V3.md` §D).
- `data/empresas_estado.json`: 36 empresas (31 de control total, 5 parciales): Codelco, ENAP, ENAMI, BancoEstado, TVN, ASMAR, ENAER, FAMAE, EFE y sus filiales Merval, Trenes Metropolitanos y Fesur, Metro, Correos, Casa de Moneda, Polla, COTRISA, Econssa, Sacor, SASIPA, ZOFRI (parcial, mayoría CORFO), las 10 empresas portuarias, las participaciones minoritarias de CORFO (5 %) en Aguas Andinas, Esval, Essbio y Essal, y NovaAndino Litio (Codelco–SQM). Cartera SEP y participaciones según la Memoria Anual SEP 2024; el resto, por las memorias de cada empresa.
- `resultado_anual_ilustrativo` (puntos fiscales, 1 punto ≈ US$ 330 M) y `dotacion` son cifras ilustrativas redondeadas (las dotaciones de Metro, Correos, Casa de Moneda, Polla, SASIPA y ZOFRI salen de la memoria SEP 2024). Fuentes nuevas en `data/fuentes.json` (`sep_memoria_2024`, `empresas_estatales_2025`, memorias de Codelco, ENAP, ENAMI, BancoEstado, TVN, empresas de defensa, EFE y `novandino_2025`), corte 31-dic-2024.
- Se excluye EMAZA (no figura en la cartera SEP vigente). Validador en `tools/validar_empresas.py` (llamado desde `validate_data.py`) con 3 casos negativos en `tools/test_validate.py`. Sin lógica de juego: `Datos` no carga el archivo, la huella y los oros no cambian.

## V3-04 Motor de empresas del Estado (7-dic-2026)
- `sim/motor_empresas.gd` (`motor.mod.empresas`) sobre el catálogo real `data/empresas_estado.json` (V3-03, ahora cargado por `Datos` y en la huella de datos). El resultado anual base de cada empresa ya está en la caja de partida; el motor solo suma su desvío: Codelco y ENAMI según el cobre, ENAP según el petróleo (margen invertido), con elasticidad, cada 4 semanas de gobierno y acotado (`data/leyes.json › empresas_estado`).
- Sin doble conteo: `economia › efectos › fiscal › cobre` pasa de 0,08 a 0. `MotorEconomia.media(id)` nuevo.
- Huellas de oro regeneradas a propósito (cambia la huella de datos). Prueba: `tests/test_empresas.gd`. Falta: pantalla propia (V3-05) y decisiones (V3-06..V3-10).

## Margen de la prueba de rendimiento (7-dic-2026)
El tope del turno medio en `tests/test_rendimiento.gd` sube de 1,0 a 1,2 ms: main medía 0,97–1,01 ms y el CI fallaba por ruido. Dueño: «si sube el margen y sigue». El tope del peor caso (2,0 ms) no cambia.
## V3-05 Pantalla de empresas del Estado (7-dic-2026)
- Pantalla autorizada en `docs/DISENO_SISTEMAS_V3.md` §D y P07-11 («un lugar para ver todas las empresas del estado»). `game/pantallas/pantalla_empresas.gd`: resumen del conjunto (`resumen()`), filtro Todas / Control total / Parcial, una fila por empresa con sector, % estatal, resultado del año en puntos fiscales y US$ M (ilustrativo, `UnidadFiscal`, 1 punto ≈ US$330 M) y semáforo verde/rojo; «Ficha» abre el detalle de solo lectura (ministerio, dotación, precio ligado con su efecto de hoy, fuente).
- Acceso: botón «Empresas del Estado ›» en la pestaña Gabinete (`panel_gestion.gd`). Volver o Atrás de Android cierran ficha y pantalla (`Tapa.cubrir` y meta «atras»). El acceso desde el informe trimestral no se hizo: `overlays_dia.evento` no recibe el motor y `pantalla_dia.gd` está en el tope de 450 líneas.
- Sin cambios en `sim/` ni en `data/`; la huella no cambia. Prueba: `tests/test_pantalla_empresas.gd` (390×693 con letra ×1,5 y 390×844).

## V3-06, V3-07 y V3-08 Acciones por empresa del Estado (7-dic-2026, rama `feat/empresas-acciones`)
- Autorizado en `docs/DISENO_SISTEMAS_V3.md` §D (dueño 4-dic-2026: «poder cambiar cosas, mejoras, cuanto sacar, funcionarios, puestos, servicios, expansiones») y P07-11 (Potenciar, Expandir y Modernizar en la ficha).
- `sim/motor_empresas.gd`: `verificar`/`actuar`/`reproducir` con acciones `retiro` (30/50/70/100 %), `potenciar` (aporte de capital), `modernizar` (obra con plazo), `expandir` (con tope y algo de aprobación), `tarifa` (subir/bajar), `dotacion` (más/menos; recortar puede traer huelga), `nombrar` (gerente técnico u operador político, que da capital, rinde menos y arriesga escándalo). Solo control total, en gobierno, una decisión por empresa por semana.
- Patrón de `modulos_extra`: estado en `estado.extra["empresas"]` solo tras la primera acción (sin acciones la huella no cambia por el estado), entrada «ext» `{modulo: "empresas", accion, a: id, b: parámetro}` (no se creó un tipo de entrada `empresa` nuevo ni se subió VERSION), azar propio sembrado con `Huella.fnv32` (huelga y escándalo).
- La gestión suma |resultado base| × (multiplicador − 1) al resultado anual; el retiro distinto de `retiro_defecto` mueve caja cada periodo y baja o sube la capacidad. Cifras ilustrativas en `leyes.json › empresas_estado › acciones` (insertadas textualmente; `validate_tipos.py --regenerar`). Razones nuevas `empresa_*` en `razones.gd`.
- UI: sección «Gestión» en la ficha (`pantalla_empresas.gd`); cada botón rehace la ficha con el resultado o la razón del rechazo.
- Omitido: pestañas separadas de la ficha, calidad/cobertura como parámetros propios (la cobertura va por Expandir), directorio completo y terna con nombres, mejoras específicas por empresa, huelga como evento con decisión. Pruebas: `tests/test_empresas_acciones.gd` y `tests/test_pantalla_empresas.gd`.

## V3-09, V3-10 y P07-09 Crear, privatizar y cerrar empresas; modelo de gestión y retiro anual (7-dic-2026, rama `feat/empresas-modelo`)
- Autorizado en `docs/DISENO_SISTEMAS_V3.md` §D y P07-09 (dueño, 7-dic-2026: «as empresas del estado se debe escpger el modelo al aporbar, y estas pueden ser rentables con el enfoque de unestado empresario y no dependder de impuestos»).
- `sim/empresas_propiedad.gd` (nuevo, `motor.mod.empresas.prop`): acciones `crear` (a = sector, b = modelo), `privatizar` (parcial/total), `cerrar` y `modelo`, por las mismas entradas «ext» del módulo `empresas`; cada una es una ley simple que cuesta capital político (sin votación). Estado en `estado.extra["empresas_prop"]` solo tras actuar; azar propio `Huella.fnv32` (críticas al Estado empresario).
- Modelos: servicio público (rinde menos, sube aprobación), Estado empresario (rinde más y financia gasto sin impuestos; algo menos de aprobación y críticas), mixta (el socio privado pone parte del capital, 60 % estatal). Las existentes conservan el modelo de partida (sin efecto) hasta cambiarlo por ley.
- Caja: las creadas suman su resultado completo (no estaban en la caja de partida); vender da un ingreso único (múltiplo × resultado, con piso) y resta para siempre el resultado base de la parte vendida; cerrar paga indemnizaciones y deja de sumar o restar. Todo sigue bajo el tope por periodo de `empresas_estado`.
- V3-10: gancho público `MotorEmpresas.fijar_retiros_ley(anio, {id: %})` (y `prop.verificar_retiros`) para que la Ley de Presupuestos fije los retiros; no registra entrada, se reproduce con la ley. `sim/motor_ley_presupuestos.gd` no se tocó (hoy exige retiros vacíos: falta que llame al gancho). Sin ley, en la última semana del plazo de la ley de cada año el directorio aplica el retiro de su modelo a las empresas con modelo.
- Cifras ilustrativas en `leyes.json › empresas_estado › propiedad` (insertadas textualmente; `validate_tipos.py --regenerar`). Razones nuevas `empresa_sin_capital` y `empresa_ya_creada`. UI en `pantalla_empresas.gd`: botón «Crear empresa» (sector × modelo), filtro «Creadas» y, en la ficha, modelo de gestión y propiedad (vender 49 %, privatizar, cerrar); rótulos con `FilasUI.nota`.
- Omitido: porcentaje del gasto financiado por empresas en `panel_presupuesto` y bajar un impuesto con ese umbral; votación real en el Congreso; campo `modelo` en `data/empresas_estado.json`. Prueba: `tests/test_empresas_modelo.gd`.
## V3-11/V3-12 Subsidios con costo recurrente (7-dic-2026)
- Dueño: «solo lo que la ley permite, según la ley hay algunos gastos no modificables» (`docs/DISENO_SISTEMAS_V3.md` §E).
- `data/subsidios.json`: 10 subsidios reales con `base_legal`, `flexible` y fuente (`bcn_leyes_subsidios_2026`, `dipres_subsidios_2026`). Fijados por ley (no modificables desde el panel): PGU (Ley 21.419), gratuidad (Ley 21.091), SUF (Ley 18.020), Aporte Familiar Permanente (Ley 20.743), subsidio eléctrico (Ley 21.667), agua potable (Ley 18.778), transporte público (Ley 20.378). Ajustables (glosa presupuestaria): DS 49, DS 52 y PAE de Junaeb. Montos semanales ilustrativos en puntos de fiscal.
- `sim/motor_subsidios.gd` (`motor.mod.subsidios`): ajustar ±25 % (una vez cada 52 semanas, factor entre 0,5 y 1,5) o derogar (cobra `costo_retiro` en aprobación) solo los flexibles. Cada semana de gobierno el fiscal se mueve por la diferencia entre el costo vigente y el de partida (el gasto inicial ya está en el fiscal de partida: sin acciones no cambia nada y las huellas de oro no se tocan). Cifras en `data/leyes.json › subsidios`; entrada `ext` (módulo «subsidios»), sin cambio de versión de guardado. Sin azar.
- Adaptación: sin cartas `gasto_permanente` ni habituación de aprobación por ahora; los inflexibles solo cambian con una ley que modifique su ley base (el rechazo lo explica). Quedan para una etapa siguiente.
- Interfaz: sección «Gasto permanente» en Gabinete › Fondos (`game/componentes/seccion_subsidios.gd`, dentro de `panel_presupuesto`). Prueba: `tests/test_subsidios.gd`.

## V3-13, V3-14 y P07-08 Acuerdos comerciales y países que proponen (7-dic-2026)
- Dueño: «reales más inventados y poder mejorar los que existen» (4-dic-2026) y «países que proponen acuerdos» (`docs/PEDIDOS_07DIC.md`).
- `data/acuerdos.json`: los 36 acuerdos vigentes de la lista oficial de SUBREI (corte 7-dic-2026, fuente `subrei_acuerdos_vigentes` en `data/fuentes.json`) con tipo, socios (ISO de `data/mundo.json`; Hong Kong se cuenta con China) y año de vigencia, más 7 acuerdos inventados rotulados «inventado». El «peso» de cada socio es ilustrativo.
- `sim/motor_acuerdos.gd` (`motor.mod.acuerdos`, estado en `estado.extra["acuerdos"]`): negociar un acuerdo nuevo (12 semanas) o modernizar un capítulo de uno vigente (6 semanas) cuesta movimientos y capital; al terminar resulta según la relación media con los socios (azar propio) y el Congreso lo ratifica (`m.legal.votar`, ley simple). Los vigentes de partida ya están en la economía inicial: solo los nuevos y los capítulos modernizados empujan cada semana inversión y crecimiento (`MotorEconomia.ajustar`, con tope). Cada 10 semanas un país (ponderado por la relación) propone un acuerdo inventado; aceptar abre la negociación sin costo de movimientos y con bono de éxito, rechazar baja la relación; la propuesta se calcula sin guardar estado, así la partida sin acuerdos no cambia (oros intactos). Entrada `ext` (módulo «acuerdos»: negociar, modernizar, aceptar, rechazar). Cifras en `data/leyes.json › acuerdos`.
- Adaptación: la ratificación vota al cerrar la negociación en vez de entrar a la agenda legislativa; sin «abandonar» ni suspensión por relación (quedan para después). Interfaz: sección «Acuerdos» del panel del mundo (los modos pasan a una grilla de 2×2). Prueba: `tests/test_acuerdos.gd`.

## V3-24 Investigación de tecnologías (7-dic-2026)
- Dueño (4-dic-2026): «junto a investigacion de tecnologias» y «3) autorizo» (`docs/DISENO_SISTEMAS_V3.md` §B).
- `sim/motor_tecnologias.gd` (`motor.mod.tecnologias`): 18 programas ilustrativos en 4 ramas (energía, minería, Estado digital, agro y agua) con requisitos, semanas y costo fiscal semanal; 1 cupo (`cupos_base`). Cada semana de gobierno cobra el costo y avanza, salvo un retraso con azar propio (`Huella.fnv32` con semilla, ciclo, semana e id). Al completar: sus cartas curadas pasan al tope del mazo (`MotorMazo.incorporar`, como los desbloqueos por evento), un empuje único a la economía, efectos pequeños y +0,3 de aprobación. Cancelar no devuelve lo gastado. Estado en `estado.extra["tec"]`; decisiones como entrada `ext` (módulo «tec»), sin cambio de versión del guardado.
- Adaptaciones: el catálogo vive en `data/leyes.json › tecnologias › catalogo` en vez de un `data/tecnologias.json` aparte (evita un esquema y validador nuevos); las cartas «desbloqueadas» son cartas curadas existentes que ya circulaban y ahora se adelantan al mazo (no se agregaron cartas `tec_*` ni se bloquean antes, para no tocar `cartas*.json` ni la huella). El bono económico es un empuje único (los indicadores vuelven a su media), no una media desplazada. La aceleración con presupuesto ministerial y el 2º cupo con el nodo «Ciencia» de C (V3-25, depende de V3-21) quedan pendientes.
- Interfaz: tarjeta «Ciencia e innovación» en la pestaña Fondos del panel Gabinete (`game/componentes/seccion_ciencia.gd`), en gobierno. Huellas de oro sin cambio. Prueba: `tests/test_tecnologias.gd`.

## Cartas permanentes de tecnología (7-dic-2026)
- Dueño: «… deben estar como agregado al mazo pudiendo ejecutarlas siepre al tener las en la mano … una carta con borde celeste …» y «si autorizo» (`docs/DECISIONES.md` §DI).
- `sim/motor_tecnologias.gd`: `cartas_permanentes()` (una por tecnología completada), `verificar_carta`, `jugar_carta` (cobra `costo_movimientos`, aplica `efectos_rama` y deja `estado.extra["tec"]["recarga"][id]` = semana absoluta de regreso), `recarga_restante`, `titular_nueva`. Jugadas como entrada `ext` (módulo «tec», acción «jugar») con `reproducir()`: replay idéntico, sin cambio de versión del guardado. Razones nuevas `tec_carta_no_tuya` y `tec_carta_recargando` con texto de qué hacer.
- Interfaz: `game/componentes/ranura_tecnologia.gd` (ranura a la izquierda de la mano, creada en `cuerpo_dia.gd`; `pantalla_dia.gd` está en el tope de 450 líneas y no se tocó; se repinta sola al cambiar tecnologías, movimientos o semana) y `game/componentes/carta_tecnologia.gd` (dibujo de la carta). Primer toque elige, segundo juega. `Tema.CELESTE` agregado a la paleta y a `tests/test_paleta.gd`. Sin tecnologías completas la ranura no se ve y la pantalla no cambia: huellas de oro sin cambio. Prueba: `tests/test_cartas_tecnologia.gd`.

## V3-21 Puntos de habilidad, simulación (7-dic-2026)
- Diseño: `docs/DISENO_SISTEMAS_V3.md` §C (cita del dueño del 4-dic-2026: «puntso de habilidades»; «también hitos»).
- `sim/motor_habilidades.gd` (`motor.mod.habilidad`): puntos = tramo de cada gobierno cerrado (`LegadoCarrera.tramo`: recordado 3, correcto 2, sin huella 1, caído 0; × `mult_puntos` de la dificultad, hacia abajo) + hitos del mandato (1 por cada umbral 50 % y 100 % de promesas de campaña cumplidas, tope 2). Árbol de 4 ramas × 4 niveles (costos 1-2-2-3) más «Ciencia» en Gestión (`cupos_tecnologia: 1`, gancho para B) y `costo_subsidios` en Hacienda 2 (gancho para E; nadie lo lee aún).
- Efectos: proporción sobre la dinámica semanal ya existente (desgaste de cohesión y de aprobación, regeneración de capital y fiscal), acotada a ±`tope_mod_indicador` (15 %) por clave; se aplican en `ModulosExtra.amanecer_gobierno`, sin tocar `motor_turno.gd`.
- Estado: `estado.extra["habilidad"] = {nodos, hitos: {ciclo: n}}`, creado solo al comprar o al alcanzar un hito (los hitos se anotan para que sobrevivan al cierre del gobierno). Entradas «ext» módulo `habilidad` (`comprar` con `a` = id; `olvidar`, solo fuera del gobierno). Se usó «ext» y no una entrada `habilidad` nueva para no subir la versión del guardado.
- Cifras ilustrativas en `data/leyes.json › puntos_habilidad` (insertadas a mano; esqueleto regenerado). Razones nuevas `hab_*` con texto en `razones.gd`.
- Huellas: cambian (datos nuevos y el hito anotado en partidas largas); se regeneraron el ORO de `test_prueba_oro_completa` y `tests/oro/huellas.json`. Las de 4 semanas y 30 días no cambiaron. Prueba: `tests/test_puntos_habilidad.gd`. Pendiente: V3-22 (UI) y la conexión con personaje (tope compartido del 15 %).

## V3-22 Puntos de habilidad, interfaz (7-dic-2026)
- Diseño: `docs/DISENO_SISTEMAS_V3.md` §C, UI (cita del dueño del 4-dic-2026: «puntso de habilidades»). Sin pantallas nuevas.
- `game/componentes/seccion_habilidades.gd`: árbol por ramas (Negociación, Comunicación, Gestión, Hacienda) con un botón por nodo (64 px), puntos para gastar y ganados, razón del rechazo con `Razones.texto`, «Olvidar habilidades» y nota `FilasUI.nota` de efectos ilustrativos.
- `pantalla_fin.gd`: la sección se puede usar fuera del gobierno (comprar y olvidar). Como el periodo recién cerrado entra a `estado.carrera` recién al continuar, sus puntos se suman al empezar el siguiente; la sección lo dice.
- `panel_pausa.gd`: botón «Tus habilidades» (solo si `main.gd` pasa el motor) que abre una capa de solo lectura con «Atrás» (también Esc/Atrás vía meta `atras`) que vuelve a la pausa. `tests/test_pausa_escritorio.gd` ahora espera cinco opciones.
- Sin `Tema.CELESTE` (no existe en esta base). Prueba: `tests/test_habilidades_ui.gd`.
- V3-23 (evolución del personaje) queda pendiente: requiere `sim/motor_personaje.gd`, que vive en otra rama.

## V3-15 y V3-16 Personaje del jugador (7-dic-2026)
- Dueño (4-dic-2026): «a′: y que sea mas profundo» (`docs/DISENO_SISTEMAS_V3.md` §A).
- `sim/motor_personaje.gd` (`motor.mod.personaje`): `partido.personaje = {nombre, etapas, rasgos, estilo}` fijado con `MotorPersonaje.crear`. Las 3 etapas (formación, oficio, carrera) suman puntos de habilidad y la trayectoria propone la habilidad de PR-16; `cambiar_habilidad` quita el bono anterior antes de sumar el nuevo (nunca se apilan). 2 a 3 rasgos con pro y contra. Los mods de etapas y rasgos se aplican una vez al empezar cada gobierno como fracción del indicador, con tope ±15 % por indicador. Estilo de liderazgo (base de V3-19): deltas semanales y un cambio por gobierno pagando capital (entrada `ext`, módulo «personaje»). Cifras ilustrativas en `data/leyes.json › personaje`.
- Adaptación: sin cambio de VERSION; `partido.personaje` es opcional y un guardado viejo (sin él) no cambia en nada y ve la trayectoria derivada de su habilidad. Por eso las huellas de oro no cambiaron. Falta la UI (V3-20) y las reacciones del estilo (V3-19). Prueba: `tests/test_personaje.gd`.

## V3-20 Paso «Tu personaje» y ficha del personaje (7-dic-2026)
- Dueño (4-dic-2026): «a′: y que sea mas profundo»; el diseño (`docs/DISENO_SISTEMAS_V3.md` §A) autoriza un paso en la afiliación y ninguna otra pantalla nueva.
- `game/componentes/paso_personaje.gd`: tras elegir afiliación (o el partido, si entras a uno) se abre «Tu personaje» dentro de `pantalla_afiliacion.gd`: nombre, biografía por 3 etapas, 2 a 3 rasgos con su pro y su contra, estilo de liderazgo y habilidad (la trayectoria la propone; se puede cambiar). «Continuar» solo con un personaje válido (`MotorPersonaje.validar`; el motivo se muestra con `Razones`). «Volver» y Atrás (meta «atras») regresan a las tarjetas. Valores por defecto: la trayectoria de la habilidad por defecto y los 2 primeros rasgos.
- `pantalla_partido.gd`: recibe el personaje, preselecciona y oculta su selector de habilidad (ya elegida) y al fundar llama a `MotorPersonaje.crear`. La partida rápida sigue sin personaje (ve la trayectoria derivada).
- `game/componentes/ficha_personaje.gd`: ficha a pantalla completa (biografía, habilidad, rasgos, estilo vigente) que se abre con «Tu personaje» en la pausa de escritorio y en la pestaña Gabinete del teléfono (allí no hay pausa). Gobernando ofrece cambiar de estilo una vez por gobierno con su costo (`cambiar_estilo`, entrada `ext` ya existente).
- Sin cambios en `sim/` ni `data/`: las huellas de oro no cambian. Prueba: `tests/test_personaje_ui.gd`; `tests/recorrido_ui.gd` visita el paso y la ficha (táctil, textos).

## V3-17, V3-18 y V3-19 Personaje profundo (7-dic-2026)
- Dueño (4-dic-2026): «a′: y que sea mas profundo» (`docs/DISENO_SISTEMAS_V3.md` §A). Rama `feat/personaje-profundo` (sobre `feat/personaje-ui`).
- V3-17 (`MotorPersonaje.pasado/reputacion`): 0 a 2 esqueletos ficticios (de `partido.personaje.pasado` o sorteados con `Huella.fnv32` de la semilla, sin tocar el azar de la partida); suman capital al empezar el primer gobierno y cada semana de gobierno pueden salir a la luz con su `prob_semana` (azar propio por semana y esqueleto) como evento de pantalla completa: daño de aprobación amortiguado por la reputación (0-100), efectos propios y baja el vínculo con la periodista.
- V3-18 (`figuras/relacion/gesto`): 3 figuras ficticias (mentor, rival, empresario, ex compañero de bancada, periodista; sorteadas o de `partido.personaje.relaciones`) con vínculo −100..100 que cambia con el estilo cada semana, con un gesto por semana (entrada `ext` del módulo «personaje», accion «relacion»: «acercar» cuesta capital, «enfrentar» da cohesión) y con el pasado. Al cruzar ±60 dan su evento una vez por gobierno.
- V3-19 (`reaccion`, `apoyo_congreso`): cada estilo trae `ministros_lealtad` (suma a la lealtad del presupuesto ministerial), `congreso` (suma al apoyo base de `MotorLegal`), `oposicion_mesa` (suma a la probabilidad de negociar mesa y comisiones en oposición; la clave del diseño) y `prensa` (titular en la cinta del noticiero cada 6 semanas con un pequeño efecto en la aprobación).
- Estado en `estado.extra["personaje"]` con claves opcionales `revelados`, `rel`, `gatillo` y `gesto` creadas solo al ocurrir algo. Sin personaje nada cambia: las huellas de oro no cambiaron. Cifras ilustrativas en `data/leyes.json › personaje` (insertadas textualmente; esqueleto regenerado). Ficha del personaje: reputación y pasado, relaciones con botones «Acercarte» y «Enfrentar», y la reacción de los actores al estilo, con rótulos `FilasUI.nota`.
- `test_textos`: no falla ni en esta rama ni en `origin/main` (copia limpia importada) en este entorno; no se tocó el texto del menú. Pruebas: `tests/test_personaje_profundo.gd` y `tests/test_personaje_ui.gd` ampliado.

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

## Top 20 para la Beta: revisión (7-dic-2026)
- Rama `feat/top20-beta`. Se revisó cada ítem del «Top 20 para la Beta» de `docs/MEJORAS_PRUEBA_03DIC.md` contra el código de main: 19 ya estaban resueltos (se anota el commit en cada uno) y el 20 (video de 60 s) queda pendiente del arte definitivo. Sin cambios de código, de `data/` ni de huellas.

## Mejoras de accesibilidad, rendimiento, guardado y textos (7-dic-2026)
- Rama `feat/mejoras-a11y` (desde `feat/top20-beta`). Se revisaron los ítems 212–261 de `docs/MEJORAS_PRUEBA_03DIC.md` (secciones 10 a 13) y se anotó el estado de cada uno.
- Hechos: #219 «Avisos más largos» en Ajustes (los avisos duran 5,2 s en vez de 2,6; clave opcional `avisos_largos` en `user://ajustes.json`) y #222 riel de regiones con botones de 48 px. Sin cambios en `data/`, `main.gd` ni `pantalla_dia.gd`; huellas intactas.
- Quedan como decisión del dueño: tres tamaños de texto (#213), fuente para dislexia (#221), modo ahorro que apague el mapa (#233), varios espacios de guardado (#245) y exportar la partida en Android (#246).

## Mejoras de las secciones 1 a 5: interfaz, juice, tutorial, Congreso y mapa (7-dic-2026)
- Rama `feat/mejoras-s1-5` (desde `feat/mejoras-a11y`). Se revisaron los ítems 13–137 de `docs/MEJORAS_PRUEBA_03DIC.md` y se anotó el estado de cada uno (ya resuelto con su commit, decisión del dueño o pendiente con motivo).
- Hechos (un commit por ítem): #83 la fundación dice que propio e independiente parten con 0 escaños (antes mostraba una proyección ideológica que el motor no usa; era un error de claridad), #91 plazo de promulgación de 10 días (Art. 75) en el camino de la ley, #101 explicación de la comisión mixta en la agenda y #107 margen de votos al aprobarse.
- Sin cambios en `data/`, `main.gd`, `pantalla_dia.gd`, `razones.gd` ni `modulos_extra.gd`; huellas de oro intactas. Muchos pendientes quedan así porque viven en `pantalla_dia.gd` (tope de 450 líneas).

## Mejoras de las secciones 6 a 9 y 16: cartas, economía, precisión cívica, audio y Fondo Audiovisual (7-dic-2026)
- Rama `feat/mejoras-s6-9` (desde `feat/mejoras-s1-5`). Se revisaron los ítems 138–211 y 289–300 de `docs/MEJORAS_PRUEBA_03DIC.md` y se anotó el estado de cada uno.
- Precisión cívica: los quórums (Art. 66 y 127), el control preventivo del TC (Art. 93), el umbral rotulado (Art. 26), la Cuenta Pública (Art. 24) y los 40 % de gobernadores (Art. 111) ya estaban verificados contra el texto vigente (`data/bcn/normas.json`, fuente `cpr_leychile_2026`). Ley Chile respondió 401 desde este entorno, así que los textos nuevos (Art. 15 voto obligatorio, Art. 25 sin reelección inmediata) citan la fuente ya registrada `cpr_leychile_2026`; no se tocó `data/`.
- Hechos (un commit por ítem): #151 alcance nacional/regional y #157 «proyecto real» en la ficha de la carta, #189 Art. 25 en la pantalla de fin, #200 voto obligatorio en la elección, #204 bus de efectos en todas las plataformas, #206 pluma y #207 mazo (sintetizados en `tools/audio/generar_sonidos.py`; los `.wav` existentes salen idénticos) y #209 tono variable del toque. Prueba: `tests/test_civica_s8.gd`.
- Decisión del dueño: #198 «Cámara de Diputadas y Diputados» (la CPR vigente dice «Cámara de Diputados»), #211 música apagada por defecto, #190 Congreso elegido con la presidencial, entre otros. Los eventos nuevos (#141, #144, #145, #147, #162, #176) quedan para un solo PR de datos (§CG).
- Sin cambios en `data/`, `main.gd`, `pantalla_dia.gd`, `razones.gd` ni `modulos_extra.gd`; huellas de oro intactas.
## Bugs y herramientas de la prueba del 03-dic (ítems 262–288, 7-dic-2026)
- Revisados contra el código; casi todos ya estaban resueltos (anotados en `docs/MEJORAS_PRUEBA_03DIC.md` §14 y §15 con «YA RESUELTO», «HECHO (commit)» o «DESCARTADO: motivo»).
- Arreglados: 271 (la ficha regional cuenta las propuestas abiertas por su propia región, `PanelesDia._propuestas_texto`), 272 (un doble toque en un evento ya no llama dos veces a `al_continuar`: se ignora si la hoja ya está por liberarse) y 264 (la proyección de escaños de la pantalla de fundación usa `escanos_fijos` de la afiliación, como el motor). Pruebas en `tests/test_regresion_03dic.gd`. Solo `game/`: sin cambios en `sim/` ni `data/`, las huellas de oro no cambian.
- Casillas marcadas tras verificarlas en el código: V3-03 (`docs/PENDIENTES_USUARIO.md`), #8 alcaldes (`docs/LISTA_BOTS.md`) y filas 7, 30, 31 y 32 de `docs/PENDIENTES_RAPIDAS.md`.
## E2 parcial: test ideológico y panel Nación en horizontal; leyenda del mapa (7-dic-2026)
- Test ideológico (`pantalla_partido.gd`): en horizontal, imagen, dilema y brújula a la izquierda; opciones A–E a la derecha. Ancho de lectura 900 → 1100 px (`Disposicion.ANCHOS`). El formulario de fundación sigue en una columna.
- Panel Nación (`panel_nacion.gd`): en horizontal y con 760 px o más, la lista de regiones va en dos columnas de 8 y el mapa se corre a la izquierda.
- Rápida #25: la leyenda de colores del mapa del día es visible solo en horizontal, a la izquierda del riel (`MapaChile.margen_leyenda`); en vertical sigue apagada porque el riel ya dice porcentaje y color y no hay espacio. Sin interruptor en Ajustes: no hace falta.
- En Android (vertical 390×844) nada cambia. No se tocaron empresas, personaje, habilidades, subsidios, acuerdos, tecnologías, presupuesto, `main.gd` ni `pantalla_dia.gd`. Prueba nueva: `tests/test_horizontal_partido.gd`.

## Ítems 197, 172 y 179 de la prueba del 03-dic (7-dic-2026)
- 197: ficha «¿Sabías que…?» bajo las consecuencias de una votación cuando la ley se promulga (no si cae en una cámara o en el TC), con el tipo de norma y su `articulo_constitucional` de `data/leyes.json` (`OverlaysDia.sabias_que`).
- 172: «Credibilidad fiscal: cuánto confían los mercados en que el Estado puede pagar lo que promete.» en el tooltip del chip «Fiscal» y al tocarlo (aviso, porque en el teléfono no hay tooltip); en oposición no, porque el chip muestra al rival. `Barras.conectar_ayudas` agrupa esto con la ayuda de la pastilla de movimientos (así `pantalla_dia.gd` sigue en 450 líneas o menos).
- 179: `Tema.pct_frac` (fracción a «37 %») y `Tema.dec_signo` («−1,5»); los porcentajes, decimales con `replace(".", ",")` y miles hechos a mano en `game/` pasan por `Tema`. El puntaje final usa punto de miles.
- Solo `game/`: sin cambios en `sim/` ni `data/`; las huellas de oro no cambian. Prueba: `tests/test_mejoras_197_172_179.gd` (incluye una auditoría que impide volver a armar porcentajes a mano).

## PR-07 / PR-09 / PR-13: eventos con cuenta regresiva, cadenas, ventanas, sabor y cartas de oposición (7-dic-2026)
- Rama `feat/propuestas-eventos`. Campos opcionales `plazo` y `ventana` en eventos (`sim/motor_eventos.gd`, sin estado nuevo en el guardado), 10 eventos, 8 cartas de oposición, sabor en las 97 cartas generales y 14 efectos a futuro por sector. Detalle y cita en `docs/DECISIONES.md` §DI.
- PR-04/05 («máxima eficacia» cuesta capital) no se hizo: requiere una entrada nueva del guardado. No se tocaron empresas, subsidios, acuerdos, tecnologías, Ley de Presupuestos, habilidades ni personaje.
## V3-25: pestaña «Ciencia» y 2º cupo de investigación (7-dic-2026)
- `MotorTecnologias.cupos()` = `cupos_base` + `MotorHabilidades.mod("cupos_tecnologia")` (nodo `ges_ciencia` de C), con tope nuevo `data/leyes.json › tecnologias › cupos_max` = 2 (editado a mano; esqueleto regenerado). Sin entradas nuevas: el nodo se compra con la entrada «ext» `habilidad` y los programas con «ext» `tec`, así que el replay es el mismo.
- La sección `SeccionCiencia` pasa de la pestaña «Fondos» a una pestaña propia «Ciencia» en `panel_gestion.gd` (solo en gobierno), con «En curso: N de M programas» y una pista del nodo si no se ha comprado. Diseño: `docs/DISENO_SISTEMAS_V3.md` §B (UI) y §C.
- Las huellas de oro no cambian. Prueba: `tests/test_ciencia_cupo.gd`.
## V3-23: evolución del personaje en la carrera (7-dic-2026)
- `sim/evolucion_personaje.gd` (`motor.mod.evolucion`), cifras en `data/leyes.json › evolucion_personaje`. Solo actúa con personaje propio; sin él no crea estado ni cambia nada (las huellas de oro no cambian).
- Experiencia: cada promesa de campaña cumplida cuenta como «ley emblemática», cada salida de crisis (`semanas_en_crisis` vuelve a 0) como «crisis superada», cada esqueleto revelado como «escándalo sobrevivido» y cada gobierno completo de `estado.carrera`; la de cada gobierno se anota en `estado.extra.evolucion.exp[ciclo]` con tope por gobierno (como los hitos de C).
- Nodos de personaje «Curtido» y «Estadista» (rama nueva «Personaje» del árbol, `exp_min`); `MotorHabilidades.verificar` devuelve `hab_sin_experiencia`.
- Cambio de estilo entre gobiernos (oposición, campaña, fin de mandato): una vez por periodo, cuesta experiencia; entrada `ext` módulo «evolucion». Gobernando sigue el cambio pagado con capital de V3-19.
- Interpretación de «madurar»: el defecto «se activa» cuando sale a la luz un esqueleto; tras `semanas_madurar_rasgo` semanas de carrera sin eso, el contra de todos los rasgos se multiplica por `factor_contra_madurado` al empezar el gobierno siguiente (`MotorPersonaje.mods`).
- Reputación y relaciones ya se arrastraban entre gobiernos (`estado.extra.personaje`). UI: sección «Evolución en la carrera» en `ficha_personaje.gd` y requisito de experiencia en `seccion_habilidades.gd`. Prueba: `tests/test_evolucion_personaje.gd`.

## PR-06 / PR-24 / PR-17: política exterior, consecuencias de actores y resultado del baúl (7-dic-2026)
- Rama `feat/propuestas-actores`. Detalle y cita de autorización en `docs/DECISIONES.md` §DK. Sin tocar `main.gd` ni `pantalla_dia.gd`, ni los sistemas v3 ni PR-07/09/13/04-05 (otro agente).
- 4 cartas exteriores con pin en el mapa del continente; `sim/motor_actores.gd` con consecuencias semanales; resultado de cada bala en el baúl. Huellas de oro regeneradas. Prueba: `tests/test_actores_exterior.gd`.
