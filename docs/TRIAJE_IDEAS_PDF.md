# Catálogo de ideas: estado ítem por ítem (bloque 4 del PDF)

Fuente: `docs/Pendientes_no_cubiertos.pdf` §4 (240 ideas, que el PDF marca como opcionales). Corte: 5-dic-2026.

Ideas leídas: 235 · resueltas o verificadas en esta tanda: 34 · pendientes (opcionales): 201.

| # | Sección | Idea | Estado |
|---|---|---|---|
| 2 | 0. Críticas de la prueba (del dueño) | [S] Ampliar esa vista a «Transporte público de Chile». Agregar a data/metro_oficial.json (o a un data/trenes_efe.json hermano) los servicios de EFE como líneas de solo lectura: Tren Nos (Alameda–Nos), Metrotren Rancagua, | Hecho en parte (#113): Nos, Rancagua, Limache–Puerto, Biotren L1 y L2 y Corto Laja. Faltan Santiago–Chillán y los teleféricos |
| 11 | 0. Críticas de la prueba (del dueño) | [V] Falta la Ley de Presupuestos anual. sim/motor_presupuesto.gd solo maneja «presupuesto extra» por ministerio. Versión mínima: un evento fijo cada año (el proyecto ingresa el 30 de septiembre y debe despacharse antes d | Hecho antes (V3-02, #142, y los eventos de presupuesto) |
| 16 | 1. Interfaz y navegación | [S] Gesto de «volver» de Android (botón atrás) que cierre el overlay superior en vez de abrir la pausa. | Hecho antes; se completó la ficha del gabinete (#106) |
| 17 | 1. Interfaz y navegación | [S] Breadcrumb simple («Nación › Continente › Perú») en los paneles anidados. | Pendiente (opcional) |
| 19 | 1. Interfaz y navegación | [S] Ordenar el riel por aprobación o por nombre con un toque en su cabecera ( riel_regiones.gd ). | Pendiente (opcional) |
| 24 | 1. Interfaz y navegación | [S] Pulsación larga sobre una carta = ficha ampliada ( ficha_ampliada.gd ) en todos los contextos, no solo en la mano. | Pendiente (opcional) |
| 25 | 1. Interfaz y navegación | [S] Confirmar con un toque doble antes de «Terminar semana» si quedan movimientos sin usar. | Pendiente (opcional) |
| 27 | 1. Interfaz y navegación | [S] Deslizar a izquierda o derecha entre pestañas en el teléfono. | Pendiente (opcional) |
| 28 | 1. Interfaz y navegación | [S] En horizontal (Windows), atajos 1–6 para las pestañas (ya existe atajos_escritorio.gd : revisar cuáles faltan). | Pendiente (opcional) |
| 29 | 1. Interfaz y navegación | [S] Tooltip con el atajo de teclado al pasar el mouse por cada botón en Windows. | Pendiente (opcional) |
| 30 | 1. Interfaz y navegación | [S] Cerrar overlays con un toque fuera de la tarjeta (con confirmación si se pierde una decisión). | Pendiente (opcional) |
| 31 | 1. Interfaz y navegación | [S] Filtro «solo mi región» en la cartera de obras ( pantalla_cartera.gd , ya tiene chips de región: dejar la región seleccionada marcada por defecto). | Pendiente (opcional) |
| 32 | 1. Interfaz y navegación | [S] Buscador de cartas por texto en el baúl o la mano. | Pendiente (opcional) |
| 33 | 1. Interfaz y navegación | [S] Botón «Ir a la región» en cada evento regional. | Pendiente (opcional) |
| 34 | 1. Interfaz y navegación | [S] Que el toast ( toast.gd ) se pueda tocar para abrir el panel relacionado. | Pendiente (opcional) |
| 35 | 1. Interfaz y navegación | [S] Historial de toasts de la semana (los últimos 10) en la pausa. | Pendiente (opcional) |
| 37 | 1. Interfaz y navegación | [S] Contador «faltan N semanas para…» del próximo hito (intermedias, cuenta pública del 1 de junio, presupuesto). | Pendiente (opcional) |
| 38 | 1. Interfaz y navegación | [S] Cerrar la ficha de obra con deslizamiento hacia abajo. | Pendiente (opcional) |
| 43 | 1. Interfaz y navegación | [S] Volver al menú desde la pantalla de fin sin pasar por la pausa. | Pendiente (opcional) |
| 46 | 2. Feedback y «juice» | [S] Pequeño temblor de cámara ( movimiento.gd ) al caer una ley en el TC. | Pendiente (opcional) |
| 47 | 2. Feedback y «juice» | [S] Contador animado de aprobación al cerrar la semana (si telon_semana.gd no lo hace ya, verificar). | Pendiente (opcional) |
| 48 | 2. Feedback y «juice» | [S] Partículas doradas ( particulas.gd ) al cumplir una meta de legado. | Pendiente (opcional) |
| 51 | 2. Feedback y «juice» | [S] Que la carta jugada «vuele» hasta la región elegida en el mapa ( mano_vuelo.gd ya existe: confirmar que tenga como destino la región). | Pendiente (opcional) |
| 52 | 2. Feedback y «juice» | [S] Número flotante «+1,2 %» sobre la región al aplicar un efecto regional. | Pendiente (opcional) |
| 53 | 2. Feedback y «juice» | [S] Pulso rojo en el indicador fiscal al cruzar fiscal_critico (el aviso de texto ya existe en pantalla_dia.gd ). | Pendiente (opcional) |
| 54 | 2. Feedback y «juice» | [S] Animación de banda presidencial en cambio_mando.gd con un sonido de fanfarria corto. | Pendiente (opcional) |
| 56 | 2. Feedback y «juice» | [S] Silueta de La Moneda en el telón semanal ( telon_semana.gd ). | Pendiente (opcional) |
| 57 | 2. Feedback y «juice» | [S] Barra de progreso de obra que «se llena» al abrir la ficha ( pantalla_hito.gd ). | Pendiente (opcional) |
| 58 | 2. Feedback y «juice» | [S] Fuegos de obra terminada ( fuegos_mapa.gd ) también al terminar líneas de Metro. | Pendiente (opcional) |
| 59 | 2. Feedback y «juice» | [S] Pulso en la región al llegar un evento regional. | Pendiente (opcional) |
| 60 | 2. Feedback y «juice» | [S] Rebote leve de la mano al reponer cartas. | Pendiente (opcional) |
| 61 | 2. Feedback y «juice» | [S] Efecto de «sello» al delegar a un ministro ( panel_delegar.gd ). | Pendiente (opcional) |
| 62 | 2. Feedback y «juice» | [S] Indicador de «racha» de semanas con aprobación al alza. | Pendiente (opcional) |
| 63 | 2. Feedback y «juice» | [S] Titular tipo diario ( golpe_prensa.gd ) con la tipografía del periódico ficticio al aprobar una ley grande. | Pendiente (opcional) |
| 64 | 2. Feedback y «juice» | [S] Banda sonora que sube 2 dB en la semana de la elección. | Pendiente (opcional) |
| 65 | 2. Feedback y «juice» | [S] Mostrar en el hemiciclo ( hemiciclo.gd ) los asientos del oficialismo destacados al votar. | Pendiente (opcional) |
| 66 | 2. Feedback y «juice» | [S] Pequeña animación de «tic» verde en cada etapa del camino de la ley ( overlays_dia.gd::_camino ). | Pendiente (opcional) |
| 67 | 2. Feedback y «juice» | [S] Transición suave entre «Campaña» y «Gobierno» (fundido con cambio de paleta). | Pendiente (opcional) |
| 68 | 2. Feedback y «juice» | [S] Retrato del ministro que «asiente» o «niega» al delegar. 6/12 | Pendiente (opcional) |
| 69 | 2. Feedback y «juice» | [S] Sonido de multitud lejana en las giras o visitas regionales (crítica 10). | Pendiente (opcional) |
| 70 | 2. Feedback y «juice» | [S] Etiqueta «¡Nuevo!» en las cartas que entran a la mano por primera vez. | Pendiente (opcional) |
| 75 | 3. Tutorial y onboarding | [S] Paso del tutorial dedicado al mapa de transporte. | Pendiente (opcional) |
| 76 | 3. Tutorial y onboarding | [S] Paso del tutorial dedicado al Congreso: «cámara de origen, revisora, TC». | Pendiente (opcional) |
| 79 | 3. Tutorial y onboarding | [S] Primera semana guiada: sugerir qué carta jugar (resaltada). | Pendiente (opcional) |
| 80 | 3. Tutorial y onboarding | [S] Glosario corto (PA, capital político, cohesión, TC, quórum) accesible desde la pausa. | Pendiente (opcional) |
| 81 | 3. Tutorial y onboarding | [S] Tooltips de primera vez en cada panel (una sola vez por panel). | Pendiente (opcional) |
| 82 | 3. Tutorial y onboarding | [S] Explicar la dificultad en la pantalla de afiliación con un ejemplo concreto de escaños de partida. | Pendiente (opcional) |
| 84 | 3. Tutorial y onboarding | [S] Mensaje de bienvenida en la primera apertura con el objetivo en una frase. | Pendiente (opcional) |
| 85 | 3. Tutorial y onboarding | [S] Pista contextual si el jugador no juega cartas en 2 semanas seguidas. | Pendiente (opcional) |
| 86 | 3. Tutorial y onboarding | [S] Pista si la aprobación cae 3 semanas seguidas («prueba con cartas regionales»). | Pendiente (opcional) |
| 87 | 3. Tutorial y onboarding | [S] Mostrar el umbral para ganar la elección en la campaña de forma visible (barra con línea de meta). | Pendiente (opcional) |
| 88 | 3. Tutorial y onboarding | [V] El marco dorado del tutorial late con sin() en cada fotograma: está bien, pero comprobar que respete «Reducir movimiento» (sí lo hace con Movimiento.activo() ). | Pendiente (opcional) |
| 90 | 4. Congreso y leyes | [S] Para el veto: insistencia con 2/3 de los miembros presentes de ambas cámaras (Art. 73 CPR) como un número en data/leyes.json . | Pendiente (opcional) |
| 91 | 4. Congreso y leyes | [S] Plazo de promulgación (10 días, Art. 75) mostrado en el camino de la ley. | Pendiente (opcional) |
| 94 | 4. Congreso y leyes | [S] Simulación de conteo: «hoy tendrías ~X votos» al elegir la urgencia. | Pendiente (opcional) |
| 95 | 4. Congreso y leyes | [S] Explicar cada urgencia (simple 30 días, suma 15, discusión inmediata 6) con su plazo real en panel_agenda.gd . | Pendiente (opcional) |
| 96 | 4. Congreso y leyes | [S] Lista de «proyectos muertos» con la razón por la que cayeron. | Pendiente (opcional) |
| 97 | 4. Congreso y leyes | [S] Etiqueta de qué ministerio patrocina cada proyecto. | Pendiente (opcional) |
| 98 | 4. Congreso y leyes | [S] Colorear las etapas de panel_agenda.gd::ETAPAS según el estado (en curso, aprobada, rechazada). | Pendiente (opcional) |
| 99 | 4. Congreso y leyes | [S] Botón «retirar proyecto» (recupera una fracción de capital). | Pendiente (opcional) |
| 100 | 4. Congreso y leyes | [S] Mostrar el nombre del presidente de cada cámara (ficticio). | Pendiente (opcional) |
| 103 | 4. Congreso y leyes | [S] Mostrar los escaños como «propios + coalición + independientes» en el hemiciclo. | Pendiente (opcional) |
| 104 | 4. Congreso y leyes | [S] Bancadas con color por partido en hemiciclo.gd . | Pendiente (opcional) |
| 105 | 4. Congreso y leyes | [S] Mostrar los votos en contra y las abstenciones (hoy fraccion_abstencion = 0,35 en congreso ). | Pendiente (opcional) |
| 108 | 4. Congreso y leyes | [S] Cuenta Pública del 1 de junio como evento fijo anual (Art. 24 CPR), reutilizando escena_tv.gd . | Pendiente (opcional) |
| 109 | 4. Congreso y leyes | [S] Interpelación de ministros (evento simple: el ministro pierde o gana cohesión). | Pendiente (opcional) |
| 110 | 4. Congreso y leyes | [S] Acusación constitucional como evento raro con votación reutilizada. | Pendiente (opcional) |
| 111 | 4. Congreso y leyes | [S] Indicar cuando una ley es de iniciativa exclusiva del Presidente (gasto, Art. 65). | Pendiente (opcional) |
| 112 | 4. Congreso y leyes | [S] Al rechazarse una ley, ofrecer «reintentar en 1 año» (Art. 68: no se puede renovar antes de un año). | Pendiente (opcional) |
| 113 | 4. Congreso y leyes | [S] Archivar las leyes aprobadas en una lista «Mis leyes» con número ficticio (Ley N° 21.xxx). | Pendiente (opcional) |
| 115 | 5. Mapa | [S] Límite de zoom adaptativo por región (Aysén y Magallanes necesitan más). | Pendiente (opcional) |
| 116 | 5. Mapa | [S] Rótulos de capitales regionales al pasar de zoom 2x. | Pendiente (opcional) |
| 117 | 5. Mapa | [S] Rótulos de comunas sobre zoom 5x (con datos simplificados). | Pendiente (opcional) |
| 118 | 5. Mapa | [S] Pellizco (pinch) suave con inercia en Android. | Pendiente (opcional) |
| 119 | 5. Mapa | [S] Botón «Ver todo» siempre visible al hacer zoom ( ir_a ya existe en mapa_zoom.gd ). | Pendiente (opcional) |
| 120 | 5. Mapa | [S] Mini-mapa de Chile completo en la esquina cuando hay zoom. | Pendiente (opcional) |
| 122 | 5. Mapa | [S] Mostrar capitales de los países vecinos en mapa_continente.gd . 7/12 | Pendiente (opcional) |
| 123 | 5. Mapa | [S] Rutas de exportación (líneas punteadas a China, EE. UU., UE) en la vista Mundo. | Pendiente (opcional) |
| 124 | 5. Mapa | [S] Islas: Rapa Nui y Juan Fernández como recuadros (verificar si data/geo las incluye). | Pendiente (opcional) |
| 125 | 5. Mapa | [S] Territorio Chileno Antártico como recuadro (verificar los datos y la nota de reclamación). | Pendiente (opcional) |
| 127 | 5. Mapa | [S] Selector de capa: aprobación, obras, alcaldías, gobernadores. | Pendiente (opcional) |
| 128 | 5. Mapa | [S] Íconos de obra según el tipo (tren, hospital, escuela). | Pendiente (opcional) |
| 130 | 5. Mapa | [S] Nieve en la cordillera en invierno (junio–agosto). | Pendiente (opcional) |
| 131 | 5. Mapa | [S] Feriados: banderas el 18 de septiembre, luces en Navidad, fuegos el Año Nuevo en Valparaíso. | Hecho (#112) |
| 132 | 5. Mapa | [S] Indicador de incendios forestales en verano (eventos reales existentes). | Pendiente (opcional) |
| 133 | 5. Mapa | [S] Animación de un bus eléctrico que llega (crítica 12). | Pendiente (opcional) |
| 134 | 5. Mapa | [S] Doble toque en una región = zoom + selección (verificar el comportamiento actual). | Pendiente (opcional) |
| 135 | 5. Mapa | [S] Resaltar el borde de la región seleccionada con un trazo más grueso. | Pendiente (opcional) |
| 136 | 5. Mapa | [S] Nombre de la región seleccionada siempre visible arriba. | Pendiente (opcional) |
| 137 | 5. Mapa | [S] Mostrar el gobernador regional (de las intermedias) en la ficha regional. | Pendiente (opcional) |
| 140 | 6. Cartas y eventos | [S] Evento anual de Fiestas Patrias (18 y 19 de septiembre) con una opción de gasto. | Hecho (#112) |
| 141 | 6. Cartas y eventos | [S] Evento de Navidad: aguinaldo para el sector público. | Pendiente (opcional) |
| 142 | 6. Cartas y eventos | [S] Evento del Te Deum (ecuménico, 18 de septiembre). | Pendiente (opcional) |
| 143 | 6. Cartas y eventos | [S] Evento de la Parada Militar (19 de septiembre). | Pendiente (opcional) |
| 144 | 6. Cartas y eventos | [S] Evento del Día del Trabajador (1 de mayo) con la CUT. | Pendiente (opcional) |
| 145 | 6. Cartas y eventos | [S] Evento del Día de los Pueblos Indígenas (en torno al 20 de junio, solsticio de invierno). | Pendiente (opcional) |
| 146 | 6. Cartas y eventos | [S] Evento de sequía en la zona central. | Pendiente (opcional) |
| 147 | 6. Cartas y eventos | [S] Evento de llegada de buses eléctricos para Red Movilidad. | Pendiente (opcional) |
| 148 | 6. Cartas y eventos | [S] Revisar que cada carta tenga una línea educativa «Dato real» con su fuente ( data/fuentes.json ). | Pendiente (opcional) |
| 149 | 6. Cartas y eventos | [S] Filtrar las cartas «muertas» detectadas por tests/analisis_cartas_muertas.gd . | Pendiente (opcional) |
| 150 | 6. Cartas y eventos | [S] Equilibrar el costo de las cartas de 3 PA con baja utilidad (usar tools/informe_cartas.py ). | Pendiente (opcional) |
| 151 | 6. Cartas y eventos | [S] Indicar en la carta si su efecto es nacional o regional (ícono). | Pendiente (opcional) |
| 152 | 6. Cartas y eventos | [S] Mostrar en la carta la etapa en que se puede jugar (campaña, gobierno, oposición). | Pendiente (opcional) |
| 153 | 6. Cartas y eventos | [S] Ilustraciones faltantes: listar las cartas sin arte con tools/cartas_arte.py . | Pendiente (opcional) |
| 154 | 6. Cartas y eventos | [S] Evitar que se repita la misma carta 2 semanas seguidas en la mano. | Pendiente (opcional) |
| 156 | 6. Cartas y eventos | [S] Eventos con imagen de televisión ( escena_tv.gd ) para los más importantes. | Pendiente (opcional) |
| 157 | 6. Cartas y eventos | [S] Agregar a la ficha de la carta la etiqueta «Proyecto real» para las cartas de cartas_reales.json . | Pendiente (opcional) |
| 158 | 6. Cartas y eventos | [S] Agrupar en la mano las cartas por color de ministerio. | Pendiente (opcional) |
| 159 | 6. Cartas y eventos | [S] Descartar con deslizamiento hacia abajo (si el gesto no existe). | Pendiente (opcional) |
| 160 | 6. Cartas y eventos | [S] Deshacer la última jugada (solo antes de cerrar la semana, si el motor lo permite: [S]). | Pendiente (opcional) |
| 161 | 6. Cartas y eventos | [S] Evento de terremoto con una opción de reconstrucción (realista para Chile). | Pendiente (opcional) |
| 162 | 6. Cartas y eventos | [S] Evento del Censo (2024: resultados), carta de datos demográficos. | Pendiente (opcional) |
| 163 | 6. Cartas y eventos | [S] Evento de la COP o cumbre APEC. | Pendiente (opcional) |
| 164 | 6. Cartas y eventos | [S] Evento «Llega el litio a precio récord». | Pendiente (opcional) |
| 165 | 7. Economía y presupuesto | [V] Ley de Presupuestos anual (crítica 11) como evento fijo. | Hecho antes (#142) |
| 166 | 7. Economía y presupuesto | [S] Mostrar el presupuesto total en millones de dólares con la etiqueta «ilustrativo». | Pendiente (opcional) |
| 167 | 7. Economía y presupuesto | [S] Gráfico simple de gasto por ministerio (barras) en panel_presupuesto.gd . | Pendiente (opcional) |
| 168 | 7. Economía y presupuesto | [S] Precio del cobre en la cabecera económica ( informe_economico.gd ). 8/12 | Pendiente (opcional) |
| 169 | 7. Economía y presupuesto | [S] Regla de balance estructural como texto educativo. | Pendiente (opcional) |
| 170 | 7. Economía y presupuesto | [S] Indicar la deuda pública (% PIB) como indicador de solo lectura. | Pendiente (opcional) |
| 171 | 7. Economía y presupuesto | [S] Mostrar el IPC y el desempleo de la semana en el informe. | Pendiente (opcional) |
| 172 | 7. Economía y presupuesto | [S] Explicar «Credibilidad fiscal» en una línea dentro del indicador. | Pendiente (opcional) |
| 173 | 7. Economía y presupuesto | [S] Advertir antes de asignar presupuesto extra si eso baja lo fiscal por debajo del umbral crítico. | Pendiente (opcional) |
| 175 | 7. Economía y presupuesto | [S] Reajuste del sector público como evento anual (noviembre–diciembre). | Pendiente (opcional) |
| 176 | 7. Economía y presupuesto | [S] Salario mínimo como evento anual con votación. | Pendiente (opcional) |
| 177 | 7. Economía y presupuesto | [S] Fondo de Estabilización (FEES) como «colchón» visible. | Pendiente (opcional) |
| 178 | 7. Economía y presupuesto | [S] Mostrar las exportaciones por sector (cobre, fruta, celulosa, salmón). | Pendiente (opcional) |
| 179 | 7. Economía y presupuesto | [S] Unificar el formato de miles con punto y decimales con coma en todo el juego ( Tema.dec , Tema.pct : auditar los usos directos de %d ). | Pendiente (opcional) |
| 181 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [V] Quórum de leyes interpretativas: en tipos_ley figura 4/7 en ejercicio. Verificar contra el texto vigente de la CPR (la reforma de 2022, Ley 21.481, bajó la reforma constitucional a 4/7 y las LOC a mayoría absoluta; c | Hecho (#105): verificado en BCN |
| 182 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [V] Reforma constitucional en 4/7 en ejercicio: coincide con el texto vigente tras la Ley 21.481. | Verificado (#105) |
| 183 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [V] LOC con mayoría absoluta en ejercicio: coincide con la reforma de 2022. | Verificado (#105) |
| 184 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Control preventivo obligatorio del TC para las LOC: hoy se modela como un recurso probabilístico ( prob_recurso_tc ): para las LOC debería ser siempre. | Hecho (#105) |
| 185 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Decretos supremos: aclarar que van a toma de razón de la Contraloría, no al TC en primer lugar. | Pendiente (opcional) |
| 186 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Feriados legales en el calendario: 1 de enero, Viernes y Sábado Santo, 1 de mayo, 21 de mayo, 20 de junio (Pueblos Indígenas), 29 de junio, 16 de julio, 15 de agosto, 18 y 19 de septiembre, 12 de octubre, 31 de octub | Pendiente (opcional) |
| 187 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Cuenta Pública el 1 de junio (Art. 24). | Pendiente (opcional) |
| 188 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Ley de Presupuestos: ingreso a más tardar 3 meses antes del 1 de diciembre de cada año (en la práctica, 30 de septiembre); si no se despacha en 60 días, rige el proyecto del Ejecutivo (Art. 67). | Pendiente (opcional) |
| 189 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Mandato de 4 años sin reelección inmediata (Art. 25): mencionarlo en la pantalla de fin. | Pendiente (opcional) |
| 190 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Las elecciones parlamentarias coinciden con la presidencial (noviembre de 2025): el Congreso del juego debería salir de esa elección (crítica 7). | Pendiente (opcional) |
| 191 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Diputados 155 y senadores 50: coinciden con hemiciclo [V]. | Ya coincidía |
| 192 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Gobernadores regionales: segunda vuelta si nadie llega al 40 % (Art. 111). Coincide con motor_intermedias.gd [V]. | Ya coincidía |
| 193 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Municipales: los alcaldes se eligen por mayoría simple (sin segunda vuelta); verificar que el «premio a la mayoría» del motor no contradiga esto en el texto. | Pendiente (opcional) |
| 194 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Delegados presidenciales regionales: el Presidente los designa (dato útil para las giras). | Pendiente (opcional) |
| 195 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Ministerios: 25 en gabinete.tamano [V]: revisar que la lista corresponda a la estructura vigente de 2026. | Pendiente (opcional) |
| 196 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Rotular todas las cifras ilustrativas con «(ilustrativo)» de forma consistente, como pide CLAUDE.md . | Pendiente (opcional) |
| 198 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Revisar el uso de «Cámara de Diputadas y Diputados» (nombre oficial desde 2022) en congreso.nombres.camara [V: hoy dice «Cámara de Diputados»]. | Pendiente (opcional) |
| 199 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Cargo de «Ministra o Ministro del Interior» (desde 2025 existe el Ministerio de Seguridad Pública separado: verificar la lista). | Pendiente (opcional) |
| 200 | 8. Precisión cívica (Constitución, quórums, feriados legales) | [S] Votación obligatoria desde 2022: mencionarla en la elección y en la participación. | Pendiente (opcional) |
| 201 | 9. Audio | [V] Solo hay 3 pistas de música (campaña, gobierno, oposición): agregar una pista corta para la elección y otra para el fin. 9/12 | Pendiente (opcional) |
| 202 | 9. Audio | [V] Los efectos de sonido son .wav : están bien por la latencia, pero son pequeños; revisar que se importen como «ADPCM» para ahorrar memoria. | Pendiente (opcional) |
| 203 | 9. Audio | [S] Deslizadores separados para música y efectos (ya existe el bus propio en musica.gd [V]). | Pendiente (opcional) |
| 204 | 9. Audio | [S] Bus «SFX» propio para poder silenciar los efectos sin tocar Master. | Pendiente (opcional) |
| 205 | 9. Audio | [V] La atenuación de -14 dB al perder el foco ya existe: confirmar que pause del todo en Android al ir a segundo plano (ahorro de batería). | Pendiente (opcional) |
| 206 | 9. Audio | [S] Sonido de pluma para la firma de ley. | Pendiente (opcional) |
| 207 | 9. Audio | [S] Sonido de mazo para la votación del Congreso. | Pendiente (opcional) |
| 208 | 9. Audio | [S] Cueca corta (sintetizada) para Fiestas Patrias. | Pendiente (opcional) |
| 209 | 9. Audio | [S] Variar el tono de toque.wav ±5 % para que no canse. | Pendiente (opcional) |
| 210 | 9. Audio | [S] Fundido cruzado de 1 s entre pistas al cambiar de etapa. | Pendiente (opcional) |
| 211 | 9. Audio | [S] Respetar el modo silencio del teléfono en el primer arranque (música apagada por defecto en Android). | Pendiente (opcional) |
| 212 | 10. Accesibilidad | [S] Modo daltónico: el verde y coral de mapa_vivo.gd cuesta distinguirlos con deuteranopía; agregar un patrón o flecha ▲/▼. | Pendiente (opcional) |
| 213 | 10. Accesibilidad | [S] Tamaño de texto ajustable (85 %, 100 %, 120 %) en Ajustes. | Pendiente (opcional) |
| 214 | 10. Accesibilidad | [S] Contraste: revisar TEXTO_SUAVE sobre PANEL (mínimo 4,5:1). | Pendiente (opcional) |
| 215 | 10. Accesibilidad | [V] Ya existe «Reducir movimiento» ( Movimiento.activo() ): aplicarlo también en mapa_decor.gd (ver bug 268). | Hecho antes (#127) |
| 216 | 10. Accesibilidad | [S] Etiquetas tooltip_text o accessibility_name en los botones de solo ícono ( icono.gd ). | Pendiente (opcional) |
| 217 | 10. Accesibilidad | [S] Lectura con TalkBack: seguir docs/ACCESIBILIDAD_LECTOR.md y revisar lo pendiente. | Pendiente (opcional) |
| 218 | 10. Accesibilidad | [S] Evitar que la información dependa solo del color en el hemiciclo. | Pendiente (opcional) |
| 219 | 10. Accesibilidad | [S] Duración ajustable de los toasts. | Pendiente (opcional) |
| 220 | 10. Accesibilidad | [S] Opción para desactivar la vibración. | Pendiente (opcional) |
| 221 | 10. Accesibilidad | [S] Fuente legible para dislexia como opción (si la licencia lo permite). | Pendiente (opcional) |
| 222 | 10. Accesibilidad | [S] Zonas táctiles mínimas de 48×48 dp en el riel de regiones. | Hecho en parte: los accesos nuevos miden 48 px; falta el riel |
| 223 | 10. Accesibilidad | [S] Texto alternativo en las fichas de cartas para lectores de pantalla. | Pendiente (opcional) |
| 224 | 10. Accesibilidad | [S] Pausar el juego al abrir el teclado o una notificación. | Pendiente (opcional) |
| 225 | 10. Accesibilidad | [S] Subtítulos para cualquier audio con voz futuro. | Pendiente (opcional) |
| 227 | 11. Rendimiento Android | [V] mapa_chile.gd ya limita el redibujo con Movimiento.toca_redibujar : reutilizar el mismo patrón en particulas.gd y escena_tv.gd . | Pendiente (opcional) |
| 228 | 11. Rendimiento Android | [S] Detener _process de los nodos ocultos ( set_process(false) en visibility_changed ). | Pendiente (opcional) |
| 231 | 11. Rendimiento Android | [S] Medir el tiempo de arranque y diferir la carga de cartas_reales.json hasta que se necesite. | Pendiente (opcional) |
| 232 | 11. Rendimiento Android | [S] Limitar los FPS a 30 en los menús y a 60 en el mapa ( Engine.max_fps ). | Pendiente (opcional) |
| 233 | 11. Rendimiento Android | [S] Modo «ahorro de batería» que apague el mapa vivo. | Pendiente (opcional) |
| 234 | 11. Rendimiento Android | [S] Comprimir texturas a ETC2 (ya está activo [V]) y revisar el tamaño del APK con tools/auditar_apk.py . | Pendiente (opcional) |
| 235 | 11. Rendimiento Android | [S] Dividir los JSON grandes de cartas por etapa. | Pendiente (opcional) |
| 236 | 11. Rendimiento Android | [S] Evitar queue_free y la reconstrucción completa de paneles en cada _abrir_panel ( pantalla_dia.gd libera y rehace todo) [V]: reutilizar el panel si no cambió el estado. | Pendiente (opcional) |
| 237 | 11. Rendimiento Android | [S] Pool de toasts en vez de crearlos cada vez. | Pendiente (opcional) |
| 238 | 11. Rendimiento Android | [S] Reducir los vértices de los contornos regionales en zoom bajo (LOD simple). | Pendiente (opcional) |
| 239 | 11. Rendimiento Android | [S] Comprobar el uso de memoria en un teléfono de 3 GB ( docs/MEDICION_TELEFONO.md ). | Pendiente (opcional) |
| 241 | 12. Guardado y estabilidad | [S] Verificar en Windows que DirAccess.rename_absolute sobre un archivo existente reemplace (en algunas plataformas falla si el destino existe); si falla, borrar el destino antes. | Hecho (#109): se recupera el .tmp si se corta en Windows |
| 242 | 12. Guardado y estabilidad | [S] Autoguardado al ir a segundo plano en Android ( NOTIFICATION_APPLICATION_PAUSED ). | Hecho antes (main.gd guarda en APPLICATION_PAUSED) |
| 243 | 12. Guardado y estabilidad | [S] Mostrar «Guardado» con un ícono discreto tras cada semana. | Pendiente (opcional) |
| 244 | 12. Guardado y estabilidad | [S] Opción «Restaurar respaldo» en el menú si guardado.json está dañado ( guardado.bak ya existe [V]). | Pendiente (opcional) |
| 245 | 12. Guardado y estabilidad | [S] Varios espacios de guardado (3). | Pendiente (opcional) |
| 246 | 12. Guardado y estabilidad | [S] Exportar la partida a un archivo (para soporte técnico). | Pendiente (opcional) |
| 247 | 12. Guardado y estabilidad | [S] Comprobar que instancia.lock no quede huérfano tras un cierre forzado en Windows. | Pendiente (opcional) |
| 248 | 12. Guardado y estabilidad | [S] Versión del formato en el guardado con un aviso claro si no es compatible ( docs/FORMATO_GUARDADO.md ). | Pendiente (opcional) |
| 249 | 12. Guardado y estabilidad | [S] Borrar guardado.cache al actualizar la versión. | Pendiente (opcional) |
| 250 | 12. Guardado y estabilidad | [S] Prueba de «matar la app a mitad del guardado» en tests/ . | Pendiente (opcional) |
| 251 | 13. Textos y ortografía | [S] Pasar tools/validar_textos.py también por las cadenas de game/ . | Pendiente (opcional) |
| 252 | 13. Textos y ortografía | [S] Unificar «Región Metropolitana» y «RM» en las etiquetas. | Pendiente (opcional) |
| 253 | 13. Textos y ortografía | [S] Revisar los nombres regionales con tilde: Ñuble, Biobío, Aysén, Tarapacá, Los Ríos, Valparaíso. | Pendiente (opcional) |
| 254 | 13. Textos y ortografía | [S] Unificar las formas de tratamiento (tú en toda la UI). | Pendiente (opcional) |
| 255 | 13. Textos y ortografía | [S] Evitar mezclar «turno» y «semana» en la misma pantalla. | Pendiente (opcional) |
| 256 | 13. Textos y ortografía | [S] Glosario de siglas (PA, TC, LOC, FEES, SECTRA) con texto educativo. | Pendiente (opcional) |
| 257 | 13. Textos y ortografía | [S] Revisar los textos largos de eventos que se cortan en pantallas de 390 px. | Pendiente (opcional) |
| 258 | 13. Textos y ortografía | [V] CLAUDE.md tiene un error tipográfico («indepdata», por «independientes») — documento interno. | Pendiente (opcional) |
| 259 | 13. Textos y ortografía | [S] Plurales correctos en todos los contadores (ya existe el patrón "obra" if n == 1 [V]; extenderlo). | Pendiente (opcional) |
| 260 | 13. Textos y ortografía | [S] Signos de apertura ¿¡ en todas las preguntas y exclamaciones. | Pendiente (opcional) |
| 261 | 13. Textos y ortografía | [S] Revisar comillas: usar «» en toda la UI de forma consistente. | Pendiente (opcional) |
| 263 | 14. Bugs encontrados en el código | [V] Eventos encima del tutorial ( game/pantallas/pantalla_dia.gd::_ready ): _siguiente_evento() se llama antes de crear el Tutorial . | Hecho antes (#97), con prueba (#114) |
| 269 | 14. Bugs encontrados en el código | [V] Al cambiar de semana con un panel abierto, _abrir_panel(_panel_actual) reconstruye el panel antes de los eventos: puede mostrar datos de la semana nueva tras un evento que los cambia. Verificar el orden [S]. | Pendiente (opcional) |
| 272 | 14. Bugs encontrados en el código | [S] Posibles condiciones de carrera al cerrar overlays con dos toques rápidos (doble llamada a _siguiente_evento ). | Pendiente (opcional) |
| 273 | 14. Bugs encontrados en el código | [S] Revisar la división por cero en aprobar_propuesta si variante["costo_musd"] = 0 (hoy no ocurre con los datos, pero falta la guarda). | Hecho: guarda contra costo cero |
| 274 | 14. Bugs encontrados en el código | [S] MotorObras.iniciar : el id usa obras_en_curso.size() + obras_terminadas.size() ; si se cancelan obras, se pueden repetir ids. Verificar. | Pendiente (opcional) |
| 275 | 15. Herramientas y tests | [S] Test: aprobar una propuesta con otra región seleccionada mantiene la región de la propuesta (bug 262). | Hecho (#114) |
| 276 | 15. Herramientas y tests | [S] Test: con el tutorial activo, la cola de eventos no se muestra (bug 263). | Hecho (#114) |
| 277 | 15. Herramientas y tests | [S] Test: un partido «propio» parte con 0 escaños. | Hecho antes (test_afiliacion) y en #114 |
| 278 | 15. Herramientas y tests | [S] Test de datos: cada propuesta de data/propuestas.json tiene region . | Pendiente (opcional) |
| 279 | 15. Herramientas y tests | [S] Test que valide los feriados contra una tabla de data/ . | Pendiente (opcional) |
| 280 | 15. Herramientas y tests | [S] Agregar los tests nuevos a tools/run_all_tests.sh . | Hecho: run_all_tests.sh corre tests/test_*.gd por patrón; se sumó validar_trenes |
| 281 | 15. Herramientas y tests | [S] Validador de que ningún _process corra con Movimiento apagado (grep en tools/check_limits.py ). | Pendiente (opcional) |
| 282 | 15. Herramientas y tests | [S] Captura automática de las pantallas nuevas en tests/captura.gd (regla de oro del proyecto). | Pendiente (opcional) |
| 283 | 15. Herramientas y tests | [S] Test de rendimiento: 208 semanas simuladas en menos de X segundos (ya existen bots: docs/INFORME_BOTS.md ). 11/12 | Pendiente (opcional) |
| 284 | 15. Herramientas y tests | [S] Script que liste las cartas sin fuente en fuentes.json . | Pendiente (opcional) |
| 285 | 15. Herramientas y tests | [S] Integración continua (CI) que corra validate_data.py y validar_textos.py antes de exportar el APK. | Pendiente (opcional) |
| 286 | 15. Herramientas y tests | [S] Informe de cobertura de pantallas ( docs/COBERTURA_GAME.md ) actualizado de forma automática. | Pendiente (opcional) |
| 287 | 15. Herramientas y tests | [S] Semilla fija para reproducir partidas reportadas por los probadores ( registro_prueba.jsonl [V]). | Pendiente (opcional) |
| 288 | 15. Herramientas y tests | [S] Botón «Enviar informe» en la pausa que exporte el registro de prueba. | Pendiente (opcional) |
| 289 | 16. Presentación para el Fondo Audiovisual | [S] Video de 60 s grabado del juego: campaña → elección → firma de una ley → mapa vivo con Fiestas Patrias. | Borrador hecho (#115): tests/grabar_video_fondo.gd. Falta la música definitiva |
| 290 | 16. Presentación para el Fondo Audiovisual | [S] Tres capturas clave: mapa de Chile, hemiciclo votando, mapa de transporte público. | Hecho (#115): tests/captura_pendientes.gd y docs/fondo/capturas |
| 291 | 16. Presentación para el Fondo Audiovisual | [S] Una página con los objetivos de educación cívica y su vínculo con el currículo de Formación Ciudadana (3.° y 4.° medio). | Hecho: docs/fondo/MATERIALES.md §1 |
| 292 | 16. Presentación para el Fondo Audiovisual | [S] Tabla de fuentes oficiales usadas (BCN, Servel, DIPRES, EFE, Metro) a partir de data/fuentes.json . | Hecho: docs/fondo/FUENTES_OFICIALES.md |
| 293 | 16. Presentación para el Fondo Audiovisual | [S] Métricas de la prueba cerrada (sesiones, duración media de ~20 min) desde docs/PRUEBA_CERRADA_INFORMES.md . | Hecho con dato insuficiente (1 sesión): MATERIALES §2 |
| 294 | 16. Presentación para el Fondo Audiovisual | [S] Plan de accesibilidad y regionalidad (las 16 regiones representadas). | Hecho: MATERIALES §3 |
| 295 | 16. Presentación para el Fondo Audiovisual | [S] Carta de apoyo de un docente o liceo que lo haya probado. | Modelo listo; falta la firma real (tarea humana) |
| 296 | 16. Presentación para el Fondo Audiovisual | [S] Presupuesto desglosado de la Beta (arte, audio, pruebas). | Hecho: POSTULACION §5 |
| 297 | 16. Presentación para el Fondo Audiovisual | [S] Cronograma de la Beta en 3 hitos. | Hecho: MATERIALES §5 |
| 298 | 16. Presentación para el Fondo Audiovisual | [S] Declaración de neutralidad política y de uso de alias satíricos ( docs/COMPLIANCE_CHILE_ONU.md ). | Hecho: MATERIALES §6 |
| 299 | 16. Presentación para el Fondo Audiovisual | [S] Ficha técnica: Godot 4, Android y Windows, sin conexión, sin anuncios intrusivos. | Hecho: MATERIALES §7 |
| 300 | 16. Presentación para el Fondo Audiovisual | [S] Kit de prensa corto (logo icon.svg , 3 capturas, 2 párrafos). | Hecho: MATERIALES §9 |
