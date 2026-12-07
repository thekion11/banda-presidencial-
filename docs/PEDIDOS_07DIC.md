# Pedidos del dueño del 7-dic-2026

Autorización del dueño (7-dic-2026), texto original tal cual:

> «as empresas del estado se debe escpger el modelo al aporbar, y estas pueden ser rentables con el enfoque de unestado empresario y no dependder de impuestos, agregar que los consejeros nos hablen y nos ayuden a seguir los proyectos que creamos y no hemos terminado, en la parte de interernos deben haber facilidades para cumplir nustras promesas incluso pudiendo canjear la carta que nos lleva a cumplirla, los ministros nos deben hablar y consultar, la voceria deberia de buscar sunir la aprobacion, los demas paises que propongan acuerdos economicos, de cumplir todos las promesas se agrega un logro y da un benefcio de 1 por ciento de aprobacion por semana, ... las empresas estatales deben aportar mas benef ios, poder modernizar el estado, agragr logros por cads logro un 0,4 de aporbacion por semana, ... fata agregar una consola de trucos para subir cada estadisctica de fomra artificla, ... la aporbacion tambien debe estar ligado a la opion del partido, sector politico y al jugador»

Alcance: estas son las **únicas** mecánicas y pantallas nuevas que autoriza este pedido (ver `CLAUDE.md` §2). Toda cifra nueva vive en `data/leyes.json` (una fila por sistema), es ilustrativa salvo fuente en `data/fuentes.json`, y se valida con los bots de balance antes de cerrarse. Cada ítem: un PR, con prueba en `tests/`, y se marca en `docs/LISTA_BOTS.md` (Bloque 0).

Reglas comunes:
- Simulación en `sim/`, determinista (mismo `seed` → misma partida); la UI en `game/` solo muestra y llama.
- Toda entrada de guardado nueva sube la versión del guardado, migra las partidas viejas con valores por defecto y la reconoce `sim/validar_guardado.gd`.
- Mensajes de ministros, asesores, vocería y países usan la cola de eventos ya existente (`motor_eventos.gd` / `director_eventos.gd`), con tope por semana para no saturar.

---

## P07-01 Consola de trucos (por ahora solo pruebas; el dueño evaluará más adelante dejarla fija)
- **Qué:** subir o bajar a mano cada estadística (aprobación nacional y regional, capital, cohesión, caja fiscal, movimientos, internos, indicadores económicos, satisfacción de cada partido aliado).
- **Dónde:** panel superpuesto en `game/` que se abre con un gesto oculto (p. ej. 7 toques al número de versión en Opciones) o siempre en compilaciones de depuración (`OS.is_debug_build()`). En la exportación de lanzamiento queda **desactivada** salvo el gesto oculto; nunca aparece en menús visibles.
- **Datos:** `leyes.json › trucos` (`habilitada_release: false`, pasos de ajuste por estadística, límites 0..100 donde corresponda).
- **Guardado:** marca `con_trucos: true` en la partida desde el primer uso; no se puede quitar. La partida «con trucos» lo muestra en Guardar/Cargar y en el informe final, y **no otorga logros** (P07-02). Los cambios se aplican por una función de `sim/` (`motor_trucos.gd`) que no consume el RNG, para no alterar la secuencia de una partida normal.
- **Pruebas:** aplicar un truco cambia la estadística y fija `con_trucos`; sin trucos, dos partidas con la misma semilla dan el mismo resultado; en release sin gesto la consola no abre; una partida con trucos no desbloquea logros.

## P07-02 Logros con bono de aprobación
- **Qué:** catálogo de logros (`data/logros.json`: id, nombre, condición, texto). El logro **«Palabra cumplida» (todas las promesas de campaña cumplidas) da +1,0 % de aprobación por semana**; **cada otro logro da +0,4 % por semana**.
- **Sin tope (dueño, 7-dic-2026: «sin tope»):** los bonos se suman tal cual (1,0 por todas las promesas + 0,4 por cada otro logro, por semana) y se aplican después del piso ideológico y de la luna de miel; la aprobación nacional solo respeta su techo de escala (100 %). Cifras en `leyes.json › logros` (`bono_promesas: 1.0`, `bono_por_logro: 0.4`).
- **Dónde:** ficha «Logros» dentro de la pausa/informe (sin pestaña nueva de primer nivel); aviso al desbloquear por la cola de eventos.
- **Guardado:** entrada `logros` (ids desbloqueados y semana). Los logros desbloqueados en una partida «con trucos» no cuentan.
- **Pruebas:** cumplir todas las promesas desbloquea el logro y suma 1,0 por semana; tres logros suman 1,2; sin tope, la aprobación no pasa de 100 %; la serie de aprobación de 200 semanas de un bot no se dispara (control de desbordamiento).

## P07-03 Vocería que busca subir la aprobación
- **Qué:** acción de vocería (vocero/a de gobierno, SEGEGOB) una vez por semana: «Instalar mensaje», «Desmentir», «Defender un logro». Sube aprobación nacional con rendimiento decreciente si se repite el mismo tipo; riesgo de efecto contrario si la credibilidad está baja o hay escándalo abierto.
- **Dónde:** botón en el panel del día de gobierno (`game/pantallas/paneles_dia.gd`), cuesta 1 movimiento o 1 interno.
- **Datos:** `leyes.json › voceria` (efecto base, decaimiento, riesgo). **Guardado:** `voceria` (último uso por tipo).
- **Pruebas:** efecto positivo en estado normal, decreciente al repetir, negativo posible con escándalo.

## P07-04 Asesores que hablan y siguen tus proyectos
- **Qué:** los asesores contratados (`estado.asesores`, `data/asesores.json`) revisan cada semana los proyectos que **el jugador creó y no ha terminado** (leyes en trámite de la agenda `motor_agenda.gd`, obras `motor_obras.gd`, proyectos SECTRA, cartas con efecto diferido) y avisan: atrasos, próximo paso, carta que lo empuja. Máximo 2 mensajes por semana.
- **Dónde:** mensaje en la cola de eventos con botón «Ir al proyecto»; lista «Pendientes» en la ficha de asesores.
- **Datos:** `leyes.json › asesores_aviso` (semanas sin avance para avisar, tope). **Guardado:** no requiere (se calcula del estado); como mucho `avisos_vistos`.
- **Pruebas:** un proyecto estancado N semanas genera aviso; uno terminado no; el tope semanal se cumple.

## P07-05 Ministros que hablan y consultan
- **Qué:** cada cierto tiempo un ministro plantea una consulta de su cartera (2–3 opciones: aprobar su proyecto, darle presupuesto, posponer), con efectos en lealtad, afinidad y en su sector. Reutiliza los atributos de `motor_gabinete.gd` y `motor_presupuesto.gd`.
- **Dónde:** cola de eventos (tarjeta con la foto/nombre del ministro). **Datos:** `data/eventos.json` (eventos `consulta_ministro_*` por cartera) y `leyes.json › consultas_ministros` (frecuencia, tope semanal).
- **Guardado:** `consultas` (pendientes y respuestas recientes para no repetir).
- **Pruebas:** frecuencia dentro del tope; la respuesta cambia lealtad; determinista con semilla.

## P07-06 Internos que ayudan a cumplir promesas (canje de cartas)
- **Qué:** en los movimientos internos de coalición aparece «Empujar una promesa»: muestra las promesas de campaña aún sin cumplir y la carta que las cumple; permite **canjear una carta de la mano por la carta de esa promesa** (costo: 1 interno + algo de capital o satisfacción de un aliado), con tope por mandato.
- **Dónde:** sección de internos del panel de gobierno; sin pantalla nueva.
- **Datos:** `leyes.json › internos_promesas` (costo, tope de canjes por mandato). **Guardado:** `canjes_promesa` (contador).
- **Pruebas:** el canje pone la carta correcta en la mano y quita la elegida; respeta tope y costo; no se ofrece si la promesa ya se cumplió.

## P07-07 Aprobación ligada al partido, al sector político y al personaje
- **Qué:** la aprobación nacional suma un término de **sintonía**: opinión de tu partido sobre el gobierno (satisfacción/cohesión), del sector político afín (coalición, `motor_coalicion.gd`) y la imagen del **personaje** (V3-15..V3-20). Se integra con el piso ideológico (`sim/piso_ideologico.gd`): un partido descontento baja el piso; uno satisfecho lo sostiene.
- **Datos:** `leyes.json › aprobacion_sintonia` (pesos de partido, sector, personaje; efecto máximo ±3 puntos por semana). Mientras V3-15 no exista, el peso del personaje es 0.
- **Guardado:** no requiere (se deriva). **Pruebas:** partido descontento resta, satisfecho suma, efecto acotado; sin cambio con peso 0.

## P07-08 Países que proponen acuerdos económicos
- **Qué:** otros países proponen por iniciativa propia acuerdos (comercio, inversión, cooperación energética/minera); el jugador acepta, negocia o rechaza. Se apoya en V3-13/V3-14 (`motor_acuerdos.gd`, pestaña «Acuerdos») y en `motor_diplomacia.gd`/`motor_mundo.gd` (relaciones). Acuerdos inventados rotulados como ilustrativos; los reales con fuente.
- **Datos:** `leyes.json › propuestas_paises` (frecuencia, efectos en inversión/crecimiento/relación). **Guardado:** la entrada `acuerdo` de V3-14, más `propuestas_pendientes`.
- **Pruebas:** llega una propuesta en la ventana esperada; aceptar crea el acuerdo; rechazar baja la relación. **Depende de V3-13.**

## P07-09 Empresas del Estado: modelo de gestión y «Estado empresario»
Se integra en **V3-03..V3-10** (`docs/PENDIENTES_USUARIO.md`, `docs/DISENO_SISTEMAS_V3.md`); no es un sistema aparte.
- **Modelo de gestión elegido al aprobar la empresa** (en V3-09, al crearla; las existentes traen un modelo por defecto que se puede cambiar por ley en V3-07): 
  - *Servicio público*: tarifa baja, cobertura alta, utilidad baja o déficit; sube aprobación regional.
  - *Comercial rentable («Estado empresario»)*: precios de mercado, reinversión, utilidad alta que va a la caja fiscal; algo menos de aprobación y riesgo de críticas por competencia.
  - *Mixta*: socio privado minoritario, utilidad media, menos riesgo y menos control.
- **Más beneficios:** las rentables aportan utilidades suficientes para **reducir la dependencia de impuestos**: en `panel_presupuesto` se muestra el porcentaje del gasto financiado por empresas, y con un umbral permite bajar un impuesto (vía `motor_ley_presupuestos.gd`) sin perder caja. Riesgos: ciclo del cobre/petróleo, mala gestión si el directorio es político (V3-08).
- **Datos:** `data/empresas_estado.json › modelo` por empresa; `leyes.json › empresas.modelos` (multiplicadores de utilidad, tarifa, aprobación). **Guardado:** la entrada `empresa` de V3-06 suma `modelo`.
- **Pruebas:** el modelo cambia la utilidad semanal en el sentido esperado; sin doble conteo con Codelco/ENAP; los bots no logran caja infinita (tope por ciclo de precios).

## P07-10 Modernizar el Estado
- **Qué:** acción/reforma «Modernización del Estado» por etapas (gobierno digital, compras públicas, servicio civil, simplificación de trámites). Cada etapa es una carta/ley que pasa por la agenda; al completarse mejora la ejecución de obras, reduce costo administrativo y sube el índice de instituciones (`motor_instituciones.gd`). Costo inicial y resistencia gremial (evento).
- **Dónde:** cartas `modernizacion_*` en `data/cartas_curadas.json` + indicador de avance en la ficha de instituciones; sin pantalla nueva.
- **Datos:** `leyes.json › modernizacion` (etapas, costo, efectos). **Guardado:** `modernizacion` (etapa alcanzada).
- **Pruebas:** completar una etapa aplica sus efectos una sola vez; el avance se guarda y se carga.

## P07-11 Pantalla de empresas del Estado (dueño, 7-dic-2026)
Cita: «un lugar para ver todas las empresas del estado, potenciarlas, expandir, modernizar».
- Es la pantalla propia ya autorizada en V3-05 (`pantalla_empresas.gd`): lista de **todas** las empresas (reales y creadas), con ficha y tres acciones: **Potenciar** (inversión que sube la utilidad), **Expandir** (nuevas plantas, servicios o regiones; V3-07) y **Modernizar** (tecnología y gestión: baja costos y riesgo de incidentes). Se hace dentro de V3-05 a V3-08, con los números en `leyes.json › empresas_estado`.
