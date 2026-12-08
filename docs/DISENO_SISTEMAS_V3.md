# Diseño de sistemas v3 (4-dic-2026)

> Autorizado por el usuario el 4-dic-2026: «pense en que deberiamos agregar personalizacion del personaje del jugador , junto a investigacion de tecnologias, puntso de habilidades. revisar el efecto fsical de las empresas del estado., el sistema de subsidio, los acuerdos economicos» y «3) autorizo». Ver `CLAUDE.md` §2.
> **Respuestas del dueño a las 8 preguntas (4-dic-2026)** incorporadas abajo: 1 «si»; 2 empresas reales + creadas por el jugador con pantalla propia; 3 «a′: y que sea mas profundo»; 4 «también hitos»; 5 «solo lo que la ley permite»; 6 «reales más inventados y poder mejorar los que existen»; 7 «por ahora 3» con meta por temas y ministerios y debate; 8 «si dale» (orden G→D→E→F→A→C→B).
> Este documento es solo diseño: no hay código todavía. Los pasos de implementación están en la sección «Orden de implementación» y copiados en `docs/PENDIENTES_USUARIO.md` (§«Sistemas v3») para los agentes nocturnos.

## 0. Reglas comunes

- **Unidad fiscal.** `fiscal` sigue siendo un índice 0–100. Para todos estos sistemas: **1 punto de fiscal ≈ 0,1 % del PIB ≈ US$330 M** (ilustrativo, rotulado en la interfaz como «cifra ilustrativa»; **confirmado por el dueño: «si»**). Se agrega `data/leyes.json › unidad_fiscal = {"pib_pct_por_punto": 0.1, "musd_por_punto": 330, "nota": "..."}` y un helper `sim/unidad_fiscal.gd` (a_musd, a_pct_pib) para que toda la UI traduzca igual.
- **Datos.** Todo número vive en `data/leyes.json` (bloques nuevos: `personaje`, `tecnologias`, `puntos_habilidad`, `empresas_estado`, `subsidios`, `acuerdos_economicos`, `ley_presupuestos`). Los catálogos largos (tecnologías, subsidios) pueden ir en JSON propio (`data/tecnologias.json`, `data/subsidios.json`) con esquema en `data/schemas/` y chequeo en `tools/validate_data.py`. Cada bloque lleva `nota` con la cita del usuario y «cifras ilustrativas».
- **sim/ determinista.** Motores RefCounted como `motor_presupuesto.gd`, con `_init(p_motor)`, `_cfg()`, `amanecer()` semanal y estado en `estado.<clave>`. Azar solo derivado de la semilla y la semana. ≤ 450 líneas por archivo.
- **Guardado por eventos.** Cada acción del jugador es una entrada nueva en `ValidarGuardado.ENTRADAS`. Se sube `VERSION` **una sola vez por PR** que agregue tipos (hoy 9). Los guardados viejos siguen cargando (los estados nuevos nacen vacíos).
- **Sin pantallas nuevas** salvo A (que extiende la pantalla de afiliación existente) y D, que tiene **pantalla propia autorizada por el dueño** («deben tener su propia pantalla»). Todo lo demás vive en paneles existentes: `panel_presupuesto.gd`, `panel_gestion.gd`, `pantalla_informe.gd`, el panel del mundo/diplomacia y `pantalla_fin.gd`.
- **Texto al jugador:** sátira, alias satíricos para personas reales, empresas reales con nombre real solo como institución (Codelco, ENAP, etc.) y cifras rotuladas como ilustrativas. Sin menciones a herramientas de generación en textos del juego.
- **Pruebas de comportamiento** en `tests/` (formato de los `test_*.gd` actuales, headless): cada sistema prueba determinismo (misma semilla, mismo resultado), efecto esperado con signo correcto, guardado/carga ida y vuelta, y un barrido de bots de 200 partidas que no rompa las tasas de victoria (`tools/` de balance actual).

---

## A. Personaje del jugador (profundo)

**Decisión del dueño (pregunta 3, 4-dic-2026): «a′: y que sea mas profundo».** La trayectoria **propone** la habilidad personal (PR-16, `leyes.json › habilidades`) por defecto; el jugador puede cambiarla; **los bonos nunca se apilan** (siempre una sola habilidad activa). Guardados viejos: se les asigna la trayectoria cuya habilidad por defecto coincide con la suya.

**Objetivo.** Que el jugador sienta que es *su* presidente, con historia, pasado y estilo que cambian cómo reacciona el mundo, y que evoluciona en la carrera. Complementa la personalización del partido (§CU).

**Creación (paso «Tu personaje» en `pantalla_afiliacion.gd`, versión corta para quien entra a un partido).**
1. **Identidad:** nombre, apodo, región natal (+`bono_region_natal` de aprobación allí), avatar por piezas (paleta de `CLAUDE.md`, sin fotos).
2. **Biografía por etapas (3 etapas):** *Formación* (liceo emblemático, universidad privada, escuela matriz, autodidacta), *Primer oficio* (dirigente sindical, empresario, académico, funcionario, militar en retiro, periodista) y *Carrera política* (alcalde, diputado, ministro, outsider). Cada elección suma pequeños modificadores y etiquetas («tecnócrata», «de la calle»). La combinación de las 3 define la **trayectoria**, que propone la habilidad.
3. **Rasgos con trade-off (2 a 3, al menos uno con costo):** cada rasgo tiene un lado bueno y uno malo en el mismo registro, p. ej. «Gran orador» (+discursos, −paciencia del Congreso con promesas), «Tuitero compulsivo» (+alcance en redes, +riesgo de escándalo), «Técnico» (+ejecución de obras, −aprobación emocional), «Caudillo» (+cohesión del partido, −coalición).
4. **Reputación y pasado:** 0 a 2 **esqueletos en el clóset** elegidos o sorteados (una boleta ideológicamente financiada, una frase viral antigua, un juicio laboral). Dan puntos de creación extra (más presupuesto de campaña o capital) pero pueden reaparecer como eventos de escándalo con probabilidad por semana. La reputación inicial (0–100, «limpio» a «quemado») sale de esto y modula el daño de escándalos futuros.
5. **Relaciones con figuras ficticias:** 3 vínculos elegidos de una lista de personajes ficticios (mentor, rival, amigo empresario, ex compañero de bancada, periodista estrella). Cada vínculo es un número −100..100 que da eventos propios (el rival filtra, el mentor intercede ante el Senado) y puede cambiar.
6. **Estilo de liderazgo (1 de 4):** *Conciliador*, *Ejecutivo*, *Carismático*, *Confrontacional*. Afecta cómo reaccionan los actores: ministros (lealtad y autonomía en `motor_presupuesto` y delegación), prensa (tono de titulares del noticiero y redes), Congreso (votos indecisos, oposición activa). Ejemplo: Confrontacional sube la cohesión propia y baja la disposición de la oposición a la mesa.

**Evolución durante la carrera (ligada a C).** El personaje gana **experiencia por eventos vividos** (crisis superada, ley emblemática, escándalo sobrevivido) que desbloquea nodos de personaje en el árbol de C («Curtido», «Estadista»), puede **cambiar de estilo** una vez por gobierno con costo de capital, y su reputación y relaciones se arrastran entre gobiernos (como el legado). Los rasgos pueden «madurar» (el defecto se atenúa tras N semanas sin que se active).

**Datos (`leyes.json › personaje`, catálogos largos en `data/personaje.json`).**
```json
"personaje": {"nota": "... cifras ilustrativas ...", "largo_nombre_max": 24, "bono_region_natal": 1.0,
  "etapas": {"formacion": {"liceo_emblematico": {"mods": {"aprobacion_regional_rm": 0.5}, "etiqueta": "de la calle"}},
             "oficio": {"sindical": {"habilidad_propuesta": "negociador", "afinidad": {"izquierda": 0.05, "gremios": -0.05}}},
             "politica": {"alcalde": {"mods": {"ejecucion_obras": 0.03}}}},
  "rasgos": {"tuitero": {"pro": {"redes_alcance": 0.15}, "contra": {"escandalo_prob": 0.10}}}, "rasgos_min": 2, "rasgos_max": 3,
  "pasado": {"max_esqueletos": 2, "puntos_por_esqueleto": 2, "prob_semana_base": 0.004, "reputacion_ini": 70},
  "relaciones": {"max": 3, "rango": [-100, 100], "eventos_umbral": 60},
  "estilos": {"conciliador": {"oposicion_mesa": 0.1, "cohesion": -0.03}, "confrontacional": {"cohesion": 0.05, "oposicion_mesa": -0.15}},
  "evolucion": {"exp_por_evento": {"crisis_superada": 2, "ley_emblematica": 1}, "costo_cambio_estilo": 6, "semanas_madurar_rasgo": 52},
  "tope_mod_indicador": 0.15}
```

**Topes de balance.** La suma de modificadores de personaje + C sobre un mismo indicador ≤ `tope_mod_indicador` (15 %); los puntos extra por esqueletos ≤ 4; una sola habilidad activa; bot «mejor combinación» no debe ganar > 5 pp más que el promedio y bot «peor combinación» debe seguir ganando en Fácil.

**Interacción.** Aprobación (región natal, estilo, escándalos), cohesión y coalición (estilo, rasgos), ministros (lealtad/autonomía), Congreso y oposición (estilo), redes y noticiero (tono), eventos (pasado, relaciones), C (evolución). Fiscal solo por la habilidad `economista` si se elige.

**Guardado.** Creación en `partido.personaje = {nombre, apodo, region, etapas: {..}, habilidad, rasgos: [..], pasado: [..], relaciones: {id: v}, estilo}` (VERSION+1). Acciones durante el juego en entrada `personaje` = `{"accion": S ("estilo"|"relacion"), "id": S, "a": S}`. Reputación, experiencia y relaciones viven en `estado.carrera` y se recalculan de los eventos (determinista).

**Pruebas.** `test_personaje.gd`: la trayectoria propone la habilidad correcta y cambiarla no apila bonos; guardado viejo carga con trayectoria derivada; cada rasgo aplica su pro y su contra; un esqueleto aparece como evento con la frecuencia esperada (semillas fijas); el estilo cambia la disposición de la oposición con el signo esperado; relaciones cruzan umbral y gatillan su evento; tope del 15 % se respeta; evolución arrastra reputación entre gobiernos.

**Riesgos.** Exceso de opciones en la creación (mitigar con «personaje rápido» al azar y valores por defecto); esqueletos que castiguen demasiado (prob. baja y reputación como colchón); estilo dominante (barrido de bots por estilo).

---

## B. Investigación de tecnologías

**Objetivo.** Una línea de progreso de mediano plazo: el gobierno financia programas (I+D, CORFO, ANID, universidades) que tras varias semanas **desbloquean cartas** y dan bonos permanentes pequeños.

**Mecánica.**
- Árbol corto de **~18 tecnologías** en 4 ramas: Energía (hidrógeno verde, litio con valor agregado, almacenamiento), Minería (fundición limpia, relaves), Estado digital (Nueva Clave Única, interoperabilidad, ciberseguridad), Agro y agua (desalación, riego tecnificado, semillas resistentes).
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
- **Fuente de puntos:** (1) al cerrar un gobierno, `LegadoCarrera.tramo()` da puntos según el tramo (recordado 3, correcto 2, sin huella 1, caído 0); (2) **dentro del mandato (confirmado por el dueño: «también hitos»)**, 1 punto por cada hito anual cumplido (metas de legado de `metas.json` al 50 %, 100 %) con tope de 2 por mandato.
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

## D. Empresas del Estado (sistema completo con pantalla propia)

**Pedido del dueño (pregunta 2):** «deberían ser todas las de la vida real, y en las que el estado aun tiene algo de control además de las que crea el jugador, deben tener su propia pantalla y poder cambiar cosas, mejoras, cuanto sacar, funcionarios, puestos, servicios, expansiones, y su déficit o utilidad».

**Objetivo.** Que el Estado empresario sea un sistema jugable: cada empresa pública tiene resultado (utilidad o déficit) que entra a la caja fiscal, y el jugador decide cuánto sacar, cuánto invertir, a quién nombrar y qué servicios dar.

**Catálogo (datos reales, con fuente y fecha de corte en `data/fuentes.json`).** `data/empresas_estado.json`, compilado de fuentes oficiales (Sistema de Empresas Públicas SEP, memorias anuales, DIPRES «Informe de empresas públicas», leyes orgánicas). Un registro por empresa con `control`: `"total"` o `"parcial"` (con % estatal y quién lo tiene: Fisco, CORFO, SEP). Lista inicial **a verificar** al compilar:
- Control total, fuera del SEP: Codelco, ENAP, ENAMI, BancoEstado, TVN, EFE (y filiales), Metro, Correos, Casa de Moneda, Polla Chilena, ZOFRI (mayoría CORFO), Empresa Nacional Aeronáutica (ENAER), ASMAR, FAMAE, Comercializadora de Trigo, Sacor/SASIPA, Econssa, empresas portuarias (Arica, Iquique, Antofagasta, Coquimbo, Valparaíso, San Antonio, Talcahuano-San Vicente, Puerto Montt, Chacabuco, Austral).
- Control parcial: participaciones de CORFO o del Fisco en sanitarias y otras sociedades (marcar el % y la fuente; si el Estado no tiene control efectivo se muestra «participación minoritaria» y solo se ve el dividendo).
- Cifras de cada empresa (ingresos, resultado, dotación) son **reales con fuente** cuando existan y, si no, **ilustrativas rotuladas**. Satírico: el gerente y el directorio son personajes ficticios.

**Mecánica (por empresa, en `sim/motor_empresas.gd`; si pasa de 450 líneas se parte en `motor_empresas.gd` + `empresas_acciones.gd`).**
- **Resultado semanal** = ingresos − costos − intereses. Ingresos = `capacidad` × precio del indicador ligado (Codelco: `cobre`; ENAP: `petroleo`, con signo invertido en margen; el resto: demanda base que crece con `crecimiento`) × tarifa. Costos = dotación × costo por funcionario + mantención + costo de servicios.
- **Retiro de utilidades («cuánto sacar»):** porcentaje 0–100 % de la utilidad anual que pasa al Fisco (en el juego, a `fiscal`). Lo no retirado queda como caja de la empresa para mejoras. Retirar mucho baja la inversión y la capacidad en años siguientes.
- **Mejoras/inversiones:** proyectos por empresa (p. ej. Codelco: nueva fundición, Rajo Inca; Metro: nueva línea; Correos: digitalización) con costo, semanas y efecto en capacidad, costos o calidad. Financiables con caja de la empresa, aporte fiscal o deuda (sube intereses).
- **Expansiones:** nueva sucursal, línea, región o filial. Expansión regional da aprobación regional; una expansión grande puede requerir ley (reutiliza `motor_agenda`).
- **Dotación y funcionarios:** número de trabajadores (± por paso); recortar baja costos pero dispara eventos sindicales (huelga en Codelco, paro portuario) y baja calidad del servicio.
- **Puestos:** presidente del directorio, directores y gerente general, elegidos de una terna ficticia con competencia y afinidad política (como el gabinete). Nombrar operadores políticos da capital y cohesión, pero baja la eficiencia y sube la probabilidad de escándalo (sátira).
- **Servicios:** cada empresa tiene 1–3 parámetros de servicio (tarifa, cobertura, calidad). Bajar tarifas sube aprobación y baja resultado; la calidad baja con poca inversión.
- **Crear empresa del Estado:** el jugador funda una empresa (p. ej. Empresa Nacional del Litio, Farmacia Nacional, Aerolínea estatal) eligiendo sector de una lista, capital inicial (costo fiscal) y región. Requiere ley de quórum calificado (Art. 19 N° 21 CPR: el Estado solo desarrolla actividades empresariales si una ley de quórum calificado lo autoriza; verificar contra BCN). Las creadas usan la misma ficha y se rotulan «empresa creada en la partida».
- **Privatizar o cerrar:** también requiere ley; da caja una vez y pierde el flujo.
- **Resultado agregado:** la suma de resultados retirados (menos aportes de capital) entra a `fiscal` cada semana; las deficitarias (EFE, TVN según el año) restan. Lo implícito del cobre en `economia` se retira de sus enlaces para no contar dos veces (coordinar con `fix/fiscal-realista`).

**UI (pantalla propia, autorizada).** `game/pantallas/pantalla_empresas.gd`, accesible desde `panel_gestion` («Empresas del Estado») y desde el informe trimestral. Lista con filtro (total, parcial, creadas), resultado del año en US$ M y semáforo; ficha por empresa con pestañas: Resumen (resultado, déficit/utilidad, caja), Retiro, Mejoras y expansiones, Personal y puestos, Servicios. Botón «Crear empresa». Paleta y reglas de `CLAUDE.md` §5, versión vertical y horizontal.

**Datos.** Catálogo en `data/empresas_estado.json` (esquema en `data/schemas/`). Balance en `leyes.json › empresas_estado`:
```json
"empresas_estado": {"nota": "... cifras ilustrativas salvo las con fuente ...",
  "costo_funcionario_semana": 0.00004, "paso_dotacion": 0.05, "retiro_defecto": 0.7,
  "efecto_retiro_capacidad": -0.002, "tope_resultado_semanal_total": 0.25,
  "operador_politico": {"capital": 2, "eficiencia": -0.08, "escandalo_prob": 0.03},
  "crear": {"quorum": "quorum_calificado", "sectores": ["litio", "farmacia", "aerolinea", "energia", "banco_regional"], "capital_min": 3.0},
  "codelco": {"indicador": "cobre", "referencia": 4.0, "elasticidad": 0.03}, "enap": {"indicador": "petroleo", "referencia": 75, "elasticidad": -0.002}}
```

**Interacción.** Fiscal (resultado semanal y aportes), economía (cobre, petróleo, crecimiento), aprobación (tarifas, servicios, expansiones regionales, huelgas), cohesión y capital (nombramientos), Congreso (crear, privatizar, expansiones grandes), G (el retiro anual se fija también en la Ley de Presupuestos), C (nodo Hacienda mejora rendimiento).

**Guardado.** Entrada `empresa` = `{"accion": S, "id": S, "a": S, "b": S}` con acciones `retiro`, `mejora`, `expansion`, `dotacion`, `nombrar`, `servicio`, `crear`, `privatizar` (a/b = parámetros). Estado `estado.empresas = {id: {capacidad, caja, dotacion, puestos, servicios, mejoras_activas, acum_anio}}`.

**Pruebas.** `test_empresas_estado.gd`: Codelco gana más con cobre alto y ENAP pierde con petróleo alto; retiro alto sube fiscal hoy y baja capacidad después; recortar dotación baja costos y gatilla evento sindical; nombrar operador baja eficiencia; crear empresa exige ley y luego aparece en la lista; tope total respetado; sin doble conteo; ida y vuelta del guardado. `tools/validate_data.py`: cada empresa real tiene fuente y fecha de corte.

**Riesgos.** Microgestión (demasiadas perillas): valores por defecto sensatos y «delegar en el directorio» como opción. Que el cobre decida la partida (tope total). Fuentes desactualizadas: fecha de corte visible.


---

## E. Subsidios con costo recurrente (leyes de gasto permanente)

**Objetivo.** Que aprobar una ley de gasto tenga costo **cada semana** mientras dure, no solo al jugarla. Hoy una carta cobra fiscal una vez.

**Mecánica.**
- Cartas marcadas `gasto_permanente: "<id_subsidio>"` crean, al aprobarse la ley, un subsidio activo en `estado.subsidios`.
- Cada subsidio: `costo_semanal` (fiscal), `aprobacion_semanal` por región/grupo (pequeña, decae con `habituacion` hasta un piso: la gente se acostumbra), `inercia` (quitarlo cuesta aprobación: `costo_retiro`).
- Catálogo inicial ~10: PGU, Bolsillo Familiar Electrónico, subsidio eléctrico, subsidio al transporte público regional, sala cuna, subsidio habitacional DS49, bono invierno, gratuidad, IFE (temporal), subsidio al agua potable rural.
- **Solo lo que la ley permite (respuesta del dueño: «solo lo que la ley permite, según la ley hay algunos gastos no modificables»).** Cada subsidio lleva `flexible: true|false`, `base_legal` y `fuente`. Los gastos legalmente inflexibles (p. ej. PGU, Ley 21.419, y otros fijados por ley permanente; verificar en DIPRES «gasto inflexible» y BCN) no se pueden ajustar ni derogar desde el panel: solo con una **ley que modifique su ley base** por la agenda, con el quórum que corresponda. Los flexibles (programas por glosa presupuestaria) sí.
- Acciones (solo flexibles): **ajustar** monto (−25 %/+25 %, una vez por año, vía G o por carta) y **derogar** (requiere ley: reutiliza `motor_agenda` con urgencia).
- La regla de iniciativa exclusiva del Presidente en gasto (Art. 65, mejora #111) se muestra en la carta.

**UI.** Lista «Gasto permanente» en `panel_presupuesto.gd` (costo semanal total en US$ M ilustrativos, cada subsidio con botón ajustar/derogar).

**Datos.** `data/subsidios.json` + `leyes.json › subsidios = {"habituacion_semanas": 52, "piso_aprobacion": 0.3, "ajuste_paso": 0.25, "tope_costo_total": 1.2}`.
```json
{"id": "pgu", "nombre": "Pensión Garantizada Universal", "costo_semanal": 0.25, "aprobacion_semanal": 0.04,
 "costo_retiro": 6.0, "flexible": false, "base_legal": "Ley 21.419", "carta": "pgu_aumento", "fuente": "ilustrativo"}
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
- **Reales e inventados (respuesta del dueño: «reales más inventados y poder mejorar los que existen»).** Cada acuerdo lleva `real: true|false`; los inventados se rotulan «acuerdo ilustrativo».
- **Modernizar** un acuerdo vigente: capítulos (digital, género, medio ambiente, servicios, inversión) que se negocian igual que un acuerdo nuevo, más rápido, y suman su propio efecto pequeño.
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

**Guardado.** Entrada `acuerdo` = `{"accion": S ("negociar"|"modernizar"|"abandonar"), "id": S, "capitulo": S}` (capitulo vacío si no aplica). La ratificación usa entradas de agenda existentes.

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
**Meta posterior (respuesta del dueño: «por ahora 3 como meta para salida que sea por temas y ministerios, y que se pueda tomar las recomendaciones o simplemente relleno automático o manual, esa parte puede ser como todo un debate que haga vivo el juego»).** Primero se entregan las 3 orientaciones (V3-02). Después:
- **Asignación por temas y ministerios:** el gasto del año se reparte en partidas (temas: salud, educación, seguridad, vivienda, transporte…; y por ministerio). Cada partida mueve los indicadores de su sector y los proyectos de `motor_presupuesto`.
- **Tres modos:** *aceptar recomendaciones* (la propuesta de Hacienda y de cada ministro, que refleja su agenda propia y su afinidad), *relleno automático* (reparte según la orientación elegida) o *manual* (sliders por partida con el total como límite).
- **Debate presupuestario (fase viva, 4–8 semanas de oct-nov):** los ministros piden más (con lealtad en juego si se les niega), la oposición y las bancadas condicionan votos a partidas (reutiliza `motor_oposicion` y la mesa con el gobierno), comisión mixta, titulares de prensa y redes. Cada semana se puede ceder o mantener; si no se despacha a tiempo rige el proyecto del Ejecutivo.
- Guardado: entradas `ley_presupuestos` con `accion` (`partida`, `ceder`, `mantener`) además de la final.


## Orden de implementación (PRs pequeños; orden confirmado por el dueño: «si dale»)

Cada paso es un PR con pruebas en verde y, si toca UI, captura comparada. Coordinar con la rama `fix/fiscal-realista` antes de V3-02 y V3-04.

| Orden | Paso | Depende de |
|---|---|---|
| V3-01 | Unidad fiscal: `leyes.json › unidad_fiscal` + `sim/unidad_fiscal.gd` + uso en `pantalla_informe` | — |
| V3-02 | G mínimo: evento anual, 3 orientaciones, votación reutilizada; entrada `ley_presupuestos`; VERSION+1 | V3-01 |
| V3-03 | D catálogo: `data/empresas_estado.json` con todas las empresas reales (total y parcial) + fuentes en `data/fuentes.json` + esquema y validador | — |
| V3-04 | D motor: `motor_empresas.gd` con resultado semanal (utilidad/déficit) a fiscal, Codelco–cobre, ENAP–petróleo; quitar doble conteo | V3-01, V3-03 |
| V3-05 | D pantalla propia: `pantalla_empresas.gd` (lista + ficha de solo lectura) y acceso desde gestión e informe | V3-04 |
| V3-06 | D retiro de utilidades y mejoras/inversiones (entrada `empresa`, VERSION+1) | V3-05 |
| V3-07 | D expansiones y servicios (tarifa, cobertura, calidad) | V3-06 |
| V3-08 | D dotación, funcionarios y puestos (directorio, gerente; eventos sindicales y escándalos) | V3-06 |
| V3-09 | D crear empresa (ley de quórum calificado) y privatizar/cerrar | V3-06 |
| V3-10 | D en G: retiro anual por empresa dentro de la Ley de Presupuestos | V3-02, V3-06 |
| V3-11 | E motor: `motor_subsidios.gd` + `data/subsidios.json` con `flexible`/`base_legal`/fuente; costo semanal y habituación | V3-01 |
| V3-12 | E UI: «Gasto permanente» en `panel_presupuesto`; ajustar/derogar solo flexibles; inflexibles por ley (entrada `subsidio`) | V3-11, V3-02 |
| V3-13 | F acuerdos reales con fuente + inventados rotulados; `motor_acuerdos.gd` con efecto | V3-01 |
| V3-14 | F negociar, modernizar capítulos y ratificar (entrada `acuerdo`); pestaña «Acuerdos» | V3-13 |
| V3-15 | A base: `leyes.json › personaje`, `data/personaje.json`, trayectoria a′ (propone habilidad, sin apilar), `partido.personaje`, migración de guardados; VERSION+1 | — |
| V3-16 | A biografía por etapas y rasgos con trade-off (pro y contra), tope del 15 % | V3-15 |
| V3-17 | A reputación y pasado: esqueletos como eventos de escándalo, reputación como colchón | V3-15 |
| V3-18 | A relaciones con figuras ficticias y sus eventos | V3-15 |
| V3-19 | A estilo de liderazgo: reacciones de ministros, prensa/redes y Congreso/oposición; entrada `personaje` | V3-15 |
| V3-20 | A UI: paso «Tu personaje» en la afiliación (etapas, rasgos, pasado, relaciones, estilo, avatar, «personaje rápido») y ficha en pausa | V3-16..V3-19 |
| V3-21 | C sim: puntos por legado y por hitos del mandato, árbol, entrada `habilidad` | V3-15 |
| V3-22 | C UI: `pantalla_fin` y pausa | V3-21 |
| V3-23 | A evolución en la carrera: experiencia por eventos, nodos de personaje en C, cambio de estilo, maduración de rasgos, arrastre entre gobiernos | V3-21, V3-19 |
| V3-24 | B sim: `data/tecnologias.json` + `motor_tecnologias.gd`, entrada `tec` | V3-01 |
| V3-25 | B UI: pestaña «Ciencia»; 2º cupo con nodo de C | V3-24, V3-21 |
| V3-26 | G meta: reparto por temas y ministerios con 3 modos (recomendaciones, automático, manual) | V3-02 |
| V3-27 | G debate presupuestario vivo (ministros, oposición, comisión mixta, prensa) | V3-26 |
| V3-28 | Balance con bots de todos los sistemas v3 (incluye barrido por estilo y combinación de personaje) y `docs/ESTADO_SISTEMAS.md` | todos |

## Preguntas del dueño

Todas resueltas el 4-dic-2026: 1 (unidad, «si»), 2 (empresas: todas las reales + creadas, pantalla propia), 4 («también hitos»), 5 («solo lo que la ley permite»), 6 («reales más inventados y poder mejorar los que existen»), 7 (3 orientaciones primero; meta por temas y ministerios con debate), 8 (orden, «si dale»).

3 resuelta el mismo día: «a′: y que sea mas profundo» (la trayectoria propone la habilidad, se puede cambiar, no se apilan; A se profundiza). No quedan preguntas abiertas.
