# Diseño de sistemas v3 (4-dic-2026)

> Autorizado por el usuario el 4-dic-2026: «pense en que deberiamos agregar personalizacion del personaje del jugador , junto a investigacion de tecnologias, puntso de habilidades. revisar el efecto fsical de las empresas del estado., el sistema de subsidio, los acuerdos economicos» y «3) autorizo». Ver `CLAUDE.md` §2.
> Este documento es solo diseño: no hay código todavía. Los pasos de implementación están en la sección «Orden de implementación» y copiados en `docs/PENDIENTES_USUARIO.md` (§«Sistemas v3») para los agentes nocturnos.

## 0. Reglas comunes

- **Unidad fiscal.** `fiscal` sigue siendo un índice 0–100. Para todos estos sistemas: **1 punto de fiscal ≈ 0,1 % del PIB ≈ US$330 M** (ilustrativo, rotulado en la interfaz como «cifra ilustrativa»). Se agrega `data/leyes.json › unidad_fiscal = {"pib_pct_por_punto": 0.1, "musd_por_punto": 330, "nota": "..."}` y un helper `sim/unidad_fiscal.gd` (a_musd, a_pct_pib) para que toda la UI traduzca igual.
- **Datos.** Todo número vive en `data/leyes.json` (bloques nuevos: `personaje`, `tecnologias`, `puntos_habilidad`, `empresas_estado`, `subsidios`, `acuerdos_economicos`, `ley_presupuestos`). Los catálogos largos (tecnologías, subsidios) pueden ir en JSON propio (`data/tecnologias.json`, `data/subsidios.json`) con esquema en `data/schemas/` y chequeo en `tools/validate_data.py`. Cada bloque lleva `nota` con la cita del usuario y «cifras ilustrativas».
- **sim/ determinista.** Motores RefCounted como `motor_presupuesto.gd`, con `_init(p_motor)`, `_cfg()`, `amanecer()` semanal y estado en `estado.<clave>`. Azar solo derivado de la semilla y la semana. ≤ 450 líneas por archivo.
- **Guardado por eventos.** Cada acción del jugador es una entrada nueva en `ValidarGuardado.ENTRADAS`. Se sube `VERSION` **una sola vez por PR** que agregue tipos (hoy 9). Los guardados viejos siguen cargando (los estados nuevos nacen vacíos).
- **Sin pantallas nuevas** salvo A (que extiende la pantalla de afiliación existente). Todo lo demás vive en paneles existentes: `panel_presupuesto.gd`, `panel_gestion.gd`, `pantalla_informe.gd`, el panel del mundo/diplomacia y `pantalla_fin.gd`.
- **Texto al jugador:** sátira, alias satíricos para personas reales, empresas reales con nombre real solo como institución (Codelco, ENAP, etc.) y cifras rotuladas como ilustrativas. Sin menciones a herramientas de generación en textos del juego.
- **Pruebas de comportamiento** en `tests/` (formato de los `test_*.gd` actuales, headless): cada sistema prueba determinismo (misma semilla, mismo resultado), efecto esperado con signo correcto, guardado/carga ida y vuelta, y un barrido de bots de 200 partidas que no rompa las tasas de victoria (`tools/` de balance actual).

---

## A. Personalización del personaje del jugador

**Objetivo.** Que el jugador sienta que es *su* presidente: nombre, trayectoria y rasgos con efecto mecánico pequeño, complementando la personalización del partido (§CU) y la habilidad PR-16.

**Mecánica.**
- Al fundar partido o ir como independiente (y en versión corta al entrar a un partido): nombre y apodo (texto libre, filtrado de longitud), **origen** (región natal: +1 aprobación en esa región, −0 en el resto), **trayectoria** (una de 5: dirigente sindical, empresario, académico, alcalde, militar en retiro) y **dos rasgos** de una lista de 8 (uno positivo obligatorio y uno «defecto» obligatorio, estilo sátira: «Tuitero compulsivo», «Le teme a la prensa», «Duerme 4 horas»).
- La trayectoria reemplaza y absorbe la «habilidad personal» actual (`leyes.json › habilidades`): se mantiene la clave para compatibilidad y cada trayectoria apunta a una habilidad existente (`negociador`, `comunicador`, `gestor`, `economista`) + un pequeño sesgo de afinidad con sectores (p. ej. sindicalista: +lealtad de ministros de izquierda, −con gremios).
- Los rasgos dan modificadores porcentuales a sistemas existentes (redes, prensa, eventos de escándalo, cohesión) y un rasgo «defecto» habilita 1–2 eventos propios en `data/eventos.json`.
- El retrato es un avatar armado con piezas fijas (paleta de `CLAUDE.md`), sin fotos.

**UI.** Se extiende `pantalla_afiliacion.gd` con un paso «Tu personaje» (mismo estilo que emblema/lema de §CU). En el juego: ficha en `panel_pausa.gd` o cabecera de `panel_gestion.gd`.

**Datos (`leyes.json › personaje`).**
```json
"personaje": {"nota": "...", "largo_nombre_max": 24, "bono_region_natal": 1.0,
  "trayectorias": {"sindical": {"nombre": "Dirigente sindical", "habilidad": "negociador", "afinidad": {"izquierda": 0.05, "gremios": -0.05}},
                   "empresario": {"nombre": "Empresario", "habilidad": "economista", "afinidad": {"gremios": 0.05}}, "...": {}},
  "rasgos": {"tuitero": {"nombre": "Tuitero compulsivo", "tipo": "defecto", "mods": {"redes_alcance": 0.15, "escandalo_prob": 0.10}},
             "orador": {"nombre": "Gran orador", "tipo": "virtud", "mods": {"aprobacion_discurso": 0.10}}, "...": {}},
  "rasgos_virtud": 1, "rasgos_defecto": 1}
```

**Interacción.** Aprobación (región natal, rasgos), cohesión, redes y eventos. Ningún efecto directo sobre fiscal salvo la trayectoria «empresario» vía la habilidad existente `economista`.

**Guardado.** Va en `partido` (el bloque que valida `partido_valido`): campos opcionales `personaje: {nombre, apodo, region, trayectoria, rasgos: [..]}`. Sin tipo de entrada nuevo; versión sube (claves nuevas en el archivo). Partidas viejas: personaje por defecto derivado de la habilidad.

**Pruebas.** `test_personaje.gd`: la trayectoria aplica la habilidad correcta; el bono natal solo toca la región natal; los mods de rasgo cambian la probabilidad de escándalo en la dirección esperada; guardado sin `personaje` carga con defecto; nombre largo se recorta.

**Riesgos de balance.** Combinación de virtud + trayectoria que haga trivial la campaña. Tope: suma de mods de un mismo indicador ≤ 15 %; bot «mejor combinación» no debe ganar > 5 pp más que el promedio.

---

## B. Investigación de tecnologías

**Objetivo.** Una línea de progreso de mediano plazo: el gobierno financia programas (I+D, CORFO, ANID, universidades) que tras varias semanas **desbloquean cartas** y dan bonos permanentes pequeños.

**Mecánica.**
- Árbol corto de **~18 tecnologías** en 4 ramas: Energía (hidrógeno verde, litio con valor agregado, almacenamiento), Minería (fundición limpia, relaves), Estado digital (Clave Única 2.0, interoperabilidad, ciberseguridad), Agro y agua (desalación, riego tecnificado, semillas resistentes).
- Un **cupo de investigación**: 1 programa activo (2 con el punto de habilidad «Ciencia», ver C). Cada tecnología tiene `costo_fiscal_semanal`, `semanas`, `requisitos` y `desbloquea` (ids de cartas en `cartas_curadas.json` o nuevas `tec_*`).
- Progreso semanal en `amanecer()`; puede acelerarse con presupuesto ministerial del sector (reutiliza `motor_presupuesto.fraccion_alineada`).
- Al completar: cartas al mazo (`motor_mazo`), un bono permanente (p. ej. +0,02 al crecimiento de `motor_economia` vía «empujar» la media, o −riesgo_ejecucion en obras del sector) y un titular en el noticiero.
- Cancelar devuelve 0: lo gastado se pierde (decisión real).

**UI.** Pestaña «Ciencia» dentro de `panel_gestion.gd` (lista por rama, estado, semanas restantes). Sin pantalla nueva.

**Datos.** `data/tecnologias.json` (catálogo) + `leyes.json › tecnologias = {"cupos_base": 1, "aceleracion_max": 0.5, "nota": "..."}`.
```json
{"id": "hidrogeno_verde", "rama": "energia", "nombre": "Hidrógeno verde a escala", "semanas": 26,
 "costo_fiscal_semanal": 0.05, "requisitos": ["almacenamiento"], "desbloquea": ["plan_hidrogeno_magallanes"],
 "bono": {"economia_media": {"crecimiento": 0.05}}, "fuente": "ilustrativo"}
```
(0,05 punto/semana ≈ US$16 M/semana ≈ US$430 M por 26 semanas, ilustrativo).

**Interacción.** Fiscal (costo semanal), economía (bonos de media), mazo (cartas), obras (riesgo). Aprobación solo vía titular (+0,3 una vez).

**Guardado.** Entrada `tec` = `{"accion": S ("iniciar"|"cancelar"), "id": S}`.

**Pruebas.** `test_tecnologias.gd`: no se inicia sin requisitos; costo semanal descuenta fiscal; al completar aparecen las cartas en el mazo; cancelar no devuelve; determinismo; ida y vuelta del guardado.

**Riesgos.** Que una rama (energía) domine. Bonos acotados por `leyes.json`; total de bonos al crecimiento ≤ 0,3 pp por mandato.

---

## C. Puntos de habilidad

**Objetivo.** Progresión del jugador **entre gobiernos** (y algo dentro del mandato), coherente con `legado_carrera`.

**Mecánica.**
- **Fuente de puntos:** (1) al cerrar un gobierno, `LegadoCarrera.tramo()` da puntos según el tramo (recordado 3, correcto 2, sin huella 1, caído 0); (2) dentro del mandato, 1 punto por cada hito anual cumplido (metas de legado de `metas.json` al 50 %, 100 %) con tope de 2 por mandato.
- **Árbol de 4 ramas × 4 niveles** (16 nodos): Negociación (cohesión, Congreso), Comunicación (aprobación, redes), Gestión (capital, ejecución de obras), Hacienda (fiscal, costo de subsidios), más un nodo «Ciencia» en Gestión que abre el 2º cupo de B.
- Cada nodo cuesta 1–3 puntos, requiere el anterior de su rama. Efectos son **porcentuales y pequeños** (2–5 %) aplicados donde ya se leen esos indicadores.
- Los puntos y nodos persisten en la carrera (`estado.carrera`), como el legado. Reinicio («olvidar») solo entre gobiernos.

**UI.** Sección en `pantalla_fin.gd` (al cerrar el gobierno se gastan) y vista de solo lectura en `panel_pausa.gd`. Los puntos ganados a mitad de mandato se gastan desde el mismo panel de pausa.

**Datos (`leyes.json › puntos_habilidad`).**
```json
"puntos_habilidad": {"nota": "...", "por_tramo": {"recordado": 3, "correcto": 2, "sin_huella": 1, "caido": 0},
  "por_hito": 1, "tope_hitos_mandato": 2,
  "nodos": {"neg_1": {"rama": "negociacion", "costo": 1, "req": [], "mods": {"cohesion_desgaste": -0.05}},
            "hac_2": {"rama": "hacienda", "costo": 2, "req": ["hac_1"], "mods": {"costo_subsidios": -0.05}},
            "ges_ciencia": {"rama": "gestion", "costo": 2, "req": ["ges_1"], "mods": {"cupos_tecnologia": 1}}}}
```

**Interacción.** Modificadores sobre cohesión, aprobación, capital, fiscal (costo de subsidios, rendimiento de empresas), B (cupos). Se suma al tope de A (≤ 15 % por indicador entre ambos).

**Guardado.** Entrada `habilidad` = `{"accion": S ("comprar"|"olvidar"), "id": S}`. Los puntos ganados no se guardan: se recalculan de `carrera` + hitos (sin estado propio, como `LegadoCarrera`).

**Pruebas.** `test_puntos_habilidad.gd`: puntos = suma de tramos + hitos con tope; no se compra sin requisito ni sin puntos; los mods se aplican y desaparecen al «olvidar»; recalcular de carrera da lo mismo tras cargar.

**Riesgos.** Bola de nieve: tras 3 gobiernos buenos el juego se vuelve fácil. Mitigar con costo creciente y con la dificultad (`dificultad › mult_puntos`).

---

## D. Empresas del Estado con flujo fiscal

**Objetivo.** Que el cobre y las empresas públicas muevan la caja: Codelco ligado al precio del cobre de `motor_economia`, ENAP al petróleo, y el resto con su aporte o déficit.

**Mecánica.**
- 5 empresas: **Codelco**, **ENAP**, **BancoEstado**, **EFE** y **Correos/ENAMI** (agrupar si se quiere menos). Cada una tiene un aporte semanal base al fiscal y una elasticidad a un indicador:
  `aporte = base + elasticidad × (indicador − referencia)` (Codelco con `cobre`; ENAP con `petroleo`, signo negativo; EFE deficitaria fija).
- **Decisión anual** (en la Ley de Presupuestos, G): por empresa, «retiro de utilidades» alto/normal/bajo. Alto da más caja hoy y baja la `capacidad` (producción/inversión) de la empresa en semanas siguientes; bajo al revés. Así hay un trade-off intertemporal sin pantalla nueva.
- Eventos existentes de Codelco/ENAP (si los hay en `eventos.json`) se enlazan por id a la empresa para modificar su capacidad.
- Lo que hoy esté implícito en la media de `fiscal` por el cobre se **retira** de los enlaces de `economia` para no contar dos veces (revisar con el agente de `fix/fiscal-realista`).

**UI.** Sección «Empresas del Estado» en `pantalla_informe.gd` (tabla: aporte de la semana, del año, en US$ M ilustrativos) y la decisión de retiro dentro de G.

**Datos (`leyes.json › empresas_estado`).**
```json
"empresas_estado": {"nota": "... cifras ilustrativas ...",
  "codelco": {"nombre": "Codelco", "base": 0.06, "indicador": "cobre", "referencia": 4.0, "elasticidad": 0.03, "capacidad_ini": 1.0},
  "enap": {"nombre": "ENAP", "base": 0.0, "indicador": "petroleo", "referencia": 75, "elasticidad": -0.002, "capacidad_ini": 1.0},
  "efe": {"nombre": "EFE", "base": -0.01},
  "retiro": {"alto": {"mult_aporte": 1.3, "capacidad_semana": -0.002}, "normal": {"mult_aporte": 1.0, "capacidad_semana": 0.0},
             "bajo": {"mult_aporte": 0.7, "capacidad_semana": 0.002}}, "capacidad_min": 0.7, "capacidad_max": 1.2}
```
(Codelco a base ≈ 0,06 punto/semana ≈ US$20 M/semana ≈ US$1.000 M/año; ilustrativo.)

**Interacción.** Fiscal semanal (principal), economía (cobre/petróleo ya existentes), aprobación solo vía eventos (huelga en Codelco).

**Guardado.** Sin entrada propia: la decisión de retiro va dentro de la entrada de G. Estado `estado.empresas = {capacidad: {id: x}, retiro: {id: nivel}, acum_anio: {id: x}}`.

**Pruebas.** `test_empresas_estado.gd`: con cobre sobre la referencia Codelco aporta más; ENAP pierde con petróleo alto; retiro alto sube aporte y baja capacidad; capacidad acotada; suma anual coincide con el informe; sin doble conteo frente a `economia`.

**Riesgos.** Ciclo del cobre que decida solo la partida. Acotar el aporte semanal total a ±0,15 punto.

---

## E. Subsidios con costo recurrente (leyes de gasto permanente)

**Objetivo.** Que aprobar una ley de gasto tenga costo **cada semana** mientras dure, no solo al jugarla. Hoy una carta cobra fiscal una vez.

**Mecánica.**
- Cartas marcadas `gasto_permanente: "<id_subsidio>"` crean, al aprobarse la ley, un subsidio activo en `estado.subsidios`.
- Cada subsidio: `costo_semanal` (fiscal), `aprobacion_semanal` por región/grupo (pequeña, decae con `habituacion` hasta un piso: la gente se acostumbra), `inercia` (quitarlo cuesta aprobación: `costo_retiro`).
- Catálogo inicial ~10: PGU, Bolsillo Familiar Electrónico, subsidio eléctrico, subsidio al transporte público regional, sala cuna, subsidio habitacional DS49, bono invierno, gratuidad, IFE (temporal), subsidio al agua potable rural.
- Acciones: **ajustar** monto (−25 %/+25 %, una vez por año, vía G o por carta) y **derogar** (requiere ley: reutiliza `motor_agenda` con urgencia).
- La regla de iniciativa exclusiva del Presidente en gasto (Art. 65, mejora #111) se muestra en la carta.

**UI.** Lista «Gasto permanente» en `panel_presupuesto.gd` (costo semanal total en US$ M ilustrativos, cada subsidio con botón ajustar/derogar).

**Datos.** `data/subsidios.json` + `leyes.json › subsidios = {"habituacion_semanas": 52, "piso_aprobacion": 0.3, "ajuste_paso": 0.25, "tope_costo_total": 1.2}`.
```json
{"id": "pgu", "nombre": "Pensión Garantizada Universal", "costo_semanal": 0.25, "aprobacion_semanal": 0.04,
 "costo_retiro": 6.0, "carta": "pgu_aumento", "fuente": "ilustrativo"}
```
(PGU 0,25 punto/semana ≈ US$80 M/semana ≈ 1,3 % PIB anual; ilustrativo, orden de magnitud real.)

**Interacción.** Fiscal semanal (principal), aprobación con decaimiento, agenda legislativa (derogar), G (ajustes anuales), C (nodo Hacienda baja costo).

**Guardado.** Entrada `subsidio` = `{"accion": S ("ajustar"|"derogar"), "id": S, "dir": I}`. La creación sale de la entrada `jugar`/`presentar` ya existente (determinista).

**Pruebas.** `test_subsidios.gd`: aprobar la carta crea el subsidio; el fiscal baja cada semana por su costo; la aprobación ganada decae hasta el piso; derogar cobra `costo_retiro`; tope total respetado; ida y vuelta del guardado.

**Riesgos.** Espiral fiscal sin salida o, al revés, subsidios «gratis». Calibrar con bots: un gobierno que aprueba todo debe acabar con fiscal < 30 a los 4 años; uno austero no debe ganar fácil.

---

## F. Acuerdos económicos / TLC con efecto

**Objetivo.** Que los TLC y acuerdos (catálogo de `data/mundo.json`) muevan inversión y crecimiento, conectando diplomacia con economía.

**Mecánica.**
- En `leyes.json › acuerdos_economicos` se listan acuerdos por país o bloque (`iso` de `mundo.json` o id de organismo): vigentes al inicio (reales: EE. UU., China, UE, CPTPP, Alianza del Pacífico, etc.; se marca la fuente) y **negociables** (ilustrativos: profundización, nuevo capítulo digital, acuerdo con India ampliado…).
- Negociar: acción en el panel del mundo, cuesta capital y semanas (`semanas_negociacion`), con probabilidad basada en `motor_mundo.relacion(iso)` igual que las visitas. Al firmarse va a **ratificación** en el Congreso (reutiliza `motor_agenda` como ley simple).
- Efecto vigente: empuja la media de `inversion` y `crecimiento` en `motor_economia` (peso por tamaño del socio) y suma relación con el socio; puede tener costo sectorial (aprobación −0,5 en regiones agrícolas para ciertos acuerdos).
- Un acuerdo puede **suspenderse** por evento (relación < umbral).

**UI.** En el panel del mundo/diplomacia existente: pestaña «Acuerdos» (lista con estado: vigente, negociando, en Congreso).

**Datos (`leyes.json › acuerdos_economicos`).**
```json
"acuerdos_economicos": {"nota": "...", "semanas_negociacion": 12, "costo_capital": 4, "exito_base": 0.4, "exito_por_relacion": 0.01,
  "lista": [{"id": "tlc_eeuu", "socio": "USA", "vigente": true, "peso": 0.15, "fuente": "dirección general de relaciones económicas"},
            {"id": "cepa_india", "socio": "IND", "vigente": false, "peso": 0.05, "efecto": {"inversion": 0.1, "crecimiento": 0.02},
             "costo_regional": {"region": ["maule", "nuble"], "aprobacion": -0.5}}]}
```

**Interacción.** Economía (medias de inversión/crecimiento → fiscal indirecto), mundo (relaciones), Congreso (ratificación), aprobación regional.

**Guardado.** Entrada `acuerdo` = `{"accion": S ("negociar"|"abandonar"), "id": S}`. La ratificación usa entradas de agenda existentes.

**Pruebas.** `test_acuerdos.gd`: con relación alta la probabilidad sube; firmado pero no ratificado no tiene efecto; vigente empuja la media de inversión; suspensión al bajar la relación; determinismo.

**Riesgos.** Sumar acuerdos hasta crecimiento infinito: efecto total acotado (`tope_crecimiento` 0,3 pp).

---

## G. Ley de Presupuestos anual

**Objetivo.** El hito fiscal del año (Art. 67 CPR): el proyecto ingresa a más tardar el 30 de septiembre y debe despacharse en 60 días; si no, rige el del Ejecutivo. Pedido también en `docs/MEJORAS_PRUEBA_03DIC.md` #11.

**Mecánica.**
- Evento fijo anual (semana del 30-sep, fecha en `leyes.json › calendario`). Abre una decisión con **3 orientaciones**: expansivo, neutro, austero (versión mínima de #11), más las sub-decisiones de D (retiro por empresa) y E (ajuste de subsidios), y el reparto del **presupuesto ministerial** del año (`motor_presupuesto` existente usa este tope).
- Votación en el Congreso reutilizando la de `overlays_dia.gd`; si no despacha antes del 1-dic, se aprueba el del Ejecutivo pero con costo de capital (fiel a Art. 67, satirizado).
- Efectos: expansivo sube aprobación y crecimiento a corto plazo y baja fiscal; austero al revés; el **fiscal del año siguiente** tiene una meta (regla de balance estructural ilustrativa) que, si se incumple, sube el `riesgo` (indicador existente).

**UI.** Overlay de decisión existente (eventos con decisión, PR-07/08) + resumen en `panel_presupuesto.gd` («Presupuesto 2027»).

**Datos (`leyes.json › ley_presupuestos`).**
```json
"ley_presupuestos": {"nota": "... Art. 67 CPR ...", "semana_ingreso": "09-30", "plazo_dias": 60,
  "orientaciones": {"expansivo": {"fiscal": -3.0, "aprobacion": 1.5, "crecimiento": 0.2},
                    "neutro": {"fiscal": 0.0}, "austero": {"fiscal": 2.5, "aprobacion": -1.5, "crecimiento": -0.15}},
  "costo_capital_sin_despacho": 5, "meta_balance": {"tolerancia": 2.0, "riesgo_por_punto": 0.5}}
```

**Interacción.** Es el punto de encuentro: fiscal, aprobación, crecimiento, empresas (D), subsidios (E), presupuesto ministerial.

**Guardado.** Entrada `ley_presupuestos` = `{"anio": I, "orientacion": S, "retiros": D, "ajustes": D}`.

**Pruebas.** `test_ley_presupuestos.gd`: el evento aparece una vez por año en la semana correcta; cada orientación mueve los indicadores con el signo esperado; sin despacho cobra capital y aplica la del Ejecutivo; retiros y ajustes llegan a D y E; ida y vuelta.

**Riesgos.** Que «expansivo» siempre convenga antes de una elección. Aceptable (es sátira realista), pero el riesgo y la meta de balance deben castigar repetirlo.

---

## Orden de implementación (PRs pequeños)

Cada paso es un PR con pruebas en verde y, si toca UI, captura comparada. Coordinar con la rama `fix/fiscal-realista` antes de V3-02.

| Orden | Paso | Depende de |
|---|---|---|
| V3-01 | `unidad_fiscal` en `leyes.json` + `sim/unidad_fiscal.gd` + uso en `pantalla_informe` (solo traducción a US$ M y % PIB) | — |
| V3-02 | G mínimo: evento anual de Ley de Presupuestos con 3 orientaciones y votación reutilizada; entrada `ley_presupuestos`; VERSION+1 | V3-01 |
| V3-03 | D: `motor_empresas.gd` (aporte semanal Codelco/ENAP/EFE ligado a cobre/petróleo), sección en informe; quitar doble conteo en `economia` | V3-01 |
| V3-04 | D en G: decisión de retiro por empresa dentro de la Ley de Presupuestos | V3-02, V3-03 |
| V3-05 | E: `motor_subsidios.gd` + `data/subsidios.json` + esquema; cartas con `gasto_permanente`; costo semanal y habituación | V3-01 |
| V3-06 | E UI y acciones: lista en `panel_presupuesto`, ajustar/derogar (entrada `subsidio`, VERSION+1), ajuste anual dentro de G | V3-05, V3-02 |
| V3-07 | F: acuerdos en `leyes.json`, `motor_acuerdos.gd` (efecto en medias de economía), vigentes al inicio | V3-01 |
| V3-08 | F negociación y ratificación (entrada `acuerdo`, VERSION+1), pestaña «Acuerdos» en panel del mundo | V3-07 |
| V3-09 | A datos y sim: `personaje` en `leyes.json`, trayectorias→habilidades, rasgos con mods; campo `partido.personaje`; VERSION+1 | — |
| V3-10 | A UI: paso «Tu personaje» en `pantalla_afiliacion` + avatar por piezas + ficha en pausa; 2 eventos de rasgo | V3-09 |
| V3-11 | C: `sim/puntos_habilidad.gd` (puntos desde `legado_carrera` + hitos), nodos y mods; entrada `habilidad`; VERSION+1 | V3-09 |
| V3-12 | C UI: gastar puntos en `pantalla_fin` y vista en `panel_pausa` | V3-11 |
| V3-13 | B: `data/tecnologias.json` + esquema + `motor_tecnologias.gd` (cupo, progreso, costo semanal, desbloqueo de cartas); entrada `tec`; VERSION+1 | V3-01 |
| V3-14 | B UI: pestaña «Ciencia» en `panel_gestion`; nodo «Ciencia» de C abre 2º cupo | V3-13, V3-11 |
| V3-15 | Balance: barrido de bots con todos los sistemas, ajustar cifras en `data/`, actualizar `docs/ESTADO_SISTEMAS.md` | todos |

## Preguntas abiertas para el dueño

1. ¿Confirmas la unidad 1 punto de fiscal ≈ 0,1 % PIB ≈ US$330 M, y que se muestre en la UI como «ilustrativo»?
2. Empresas del Estado: ¿basta con Codelco, ENAP, BancoEstado y EFE, o quieres más (ENAMI, Correos, TVN, Metro)?
3. Personaje: ¿la trayectoria reemplaza la «habilidad personal» actual (recomendado) o conviven las dos?
4. Puntos de habilidad: ¿solo entre gobiernos (más simple) o también a mitad de mandato por hitos (propuesto)?
5. Subsidios: ¿se pueden derogar siempre (con costo) o algunos (PGU) son políticamente intocables?
6. TLC: ¿los acuerdos negociables pueden ser ficticios/ilustrativos o solo los que Chile realmente negocia hoy?
7. Ley de Presupuestos: ¿basta con 3 orientaciones (mínimo de #11) o quieres repartir por ministerio en la misma decisión?
8. ¿Prioridad del orden? Propuesto: G → D → E → F → A → C → B (lo fiscal primero, porque se apoya en `fix/fiscal-realista`).
