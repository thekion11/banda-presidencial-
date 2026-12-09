# Materiales de la postulación (ítems 291 a 300 del catálogo)

Corte: 5-dic-2026. Cada sección es una página que se puede adjuntar.

## 1. Objetivos de educación cívica y su vínculo con Formación Ciudadana (ítem 291)

Formación Ciudadana es una asignatura obligatoria de 3.° y 4.° medio desde 2020 (Bases Curriculares de 3.° y 4.° medio, Mineduc). **[Por verificar]**: los códigos exactos de los objetivos de aprendizaje (OA) en <https://www.curriculumnacional.cl>, antes de citarlos en la postulación.

| Qué aprende quien juega | Cómo lo aprende | Tema del currículo |
|---|---|---|
| Cómo se forma una ley: cámara de origen, cámara revisora, comisión mixta, Tribunal Constitucional y promulgación | Cada ley pasa por esas etapas con sus quórums reales (Art. 66), urgencias (simple, suma y discusión inmediata) y control preventivo del TC (Art. 93 N° 1) | Institucionalidad democrática y Estado de derecho |
| Qué es un quórum y por qué cambia según la norma | Ley simple, quórum calificado, LOC, interpretativa y reforma constitucional (4/7), con su cita en pantalla | Constitución y poderes del Estado |
| Elecciones y representación | Voto por región ponderado por población, segunda vuelta y elecciones regionales y municipales según Servel | Participación y sistema electoral |
| Presupuesto público y responsabilidad fiscal | Ley de Presupuestos anual (Art. 67) y decisiones con costo fiscal rotulado como ilustrativo | Economía y bien común |
| Descentralización y territorio | Aprobación por región, alcaldías, gobernadores, giras presidenciales y obras regionales | Territorio, regiones y participación local |
| Relaciones internacionales | Los 193 Estados de la ONU, organismos y el Consejo de Seguridad | Chile en el mundo |

## 2. Métricas de la prueba cerrada (ítem 293)

Del único informe real registrado hasta hoy (`docs/PRUEBA_CERRADA_INFORMES.md`, 27-nov-2026): 1 partida, 20 minutos de sesión, 65 acciones, mínimo de 34 cuadros por segundo y 128 MB de memoria, en un Android V2248 de 1080×2388. **Es una muestra de 1:** antes de postular hay que juntar al menos 20 sesiones de distintos testers (ver `KIT_TAREAS_HUMANAS.md`, tarea 4).

## 3. Plan de accesibilidad y regionalidad (ítem 294)

- **Las 16 regiones** están representadas en el mapa, con su aprobación, sus obras, su bastión y, desde este PR, sus alcaldías. Hay giras presidenciales a cualquier región y transporte de Santiago, Valparaíso y Concepción.
- **Accesibilidad ya disponible:** «Reducir movimiento» (también en el mapa decorado), zonas táctiles de 44 a 48 px, contraste de al menos 4,5:1 sobre la paleta congelada, sin depender solo del color en las cifras clave, guía para el lector de pantalla (`docs/ACCESIBILIDAD_LECTOR.md`) y el botón Atrás de Android, que cierra la capa superior.
- **Durante el proyecto:** tamaño de texto ajustable, modo para daltónicos en el mapa vivo, revisión con TalkBack y pruebas con estudiantes de al menos 3 regiones distintas de la Metropolitana.

## 4. Presupuesto de la Beta (ítem 296)

Ver `POSTULACION_FONDO_AUDIOVISUAL.md` §5 (arte, audio, pruebas, legal y operación).

## 5. Cronograma de la Beta en 3 hitos (ítem 297)

1. **Hito 1, contenido final:** arte 2D definitivo de cartas, retratos y emblema; música y efectos con licencia. Entregable: build con todo el arte reemplazado y una lista de licencias firmada.
2. **Hito 2, calidad y accesibilidad:** pruebas en teléfonos de gama baja, media y alta y en Windows; TalkBack; tamaño de texto; corrección de fallos. Entregable: informe de pruebas y build Beta.
3. **Hito 3, publicación:** ficha de Google Play (capturas, clasificación de edad, política de privacidad), instalador de Windows firmado y lanzamiento con liceos. Entregable: Release Candidate publicada en al menos una plataforma.

## 6. Declaración de neutralidad política y uso de alias satíricos (ítem 298)

«Cuatro Años en La Moneda» es un juego de ficción satírica y educativa. No promueve partidos, candidaturas ni posiciones. Los 15 partidos del juego son ficticios. Las figuras públicas reales aparecen solo con alias satíricos, sin imputarles delitos ni hechos falsos, y sin exponer su vida privada (Ley 19.733; Código Penal, arts. 412 y siguientes). Toda cifra de la partida va rotulada como ilustrativa, y los resultados electorales del juego nunca se presentan como reales. Las reglas institucionales (quórums, plazos y competencias) se toman de la Constitución vigente y de Servel, con su fuente en `data/fuentes.json`. El contenido apunta a una clasificación de 12 años o más. Marco completo en `docs/COMPLIANCE_CHILE_ONU.md`. *La revisión de un abogado chileno sigue pendiente (tarea humana 5).*

## 7. Ficha técnica (ítem 299)

| Campo | Valor |
|---|---|
| Título | Cuatro Años en La Moneda |
| Género | Simulador político estratégico por turnos, casual y educativo |
| Motor | Godot 4.7 (GDScript tipado), renderizador `gl_compatibility` |
| Plataformas | Android (principal, vertical 390×844) y Windows (instalador y portable, también en horizontal) |
| Conexión | Funciona sin conexión |
| Anuncios | Sin anuncios intrusivos; video voluntario con recompensa, apagado hasta tener un proveedor |
| Sesión | Unos 20 minutos; mandato de 208 semanas; carrera sin fin |
| Idioma | Español de Chile |
| Edad sugerida | 12 años o más |
| Datos personales | No recolecta datos personales (`docs/POLITICA_PRIVACIDAD.md`) |
| Presupuesto técnico | APK de menos de 150 MB, 800 MB de RAM como máximo y 30 cuadros por segundo estables |
| Estado | Alfa jugable completo, más de 180 pruebas automáticas en el CI |

## 8. Carta de apoyo de un docente o liceo: modelo (ítem 295)

> [Ciudad], [fecha]
> Señores Fondo de Fomento Audiovisual, Ministerio de las Culturas, las Artes y el Patrimonio:
> Yo, [nombre], profesor(a) de [asignatura] del [establecimiento], comuna de [comuna], región de [región], declaro que el [fecha] probé con [N] estudiantes de [curso] el videojuego «Cuatro Años en La Moneda». La experiencia sirvió para trabajar [contenido: por ejemplo, la formación de la ley y los quórums]. Apoyo su postulación y, si se adjudica, me comprometo a participar en [una o dos sesiones de prueba de la Beta].
> [Firma, RUT y contacto]

*No se puede firmar a nombre de nadie: el dueño debe conseguirla con una prueba real.*

## 9. Kit de prensa corto (ítem 300)

- **Logo:** `icon.svg` (raíz del repositorio).
- **Capturas:** `docs/fondo/capturas/` (mapa de Chile, hemiciclo votando y transporte público; las genera `tests/captura_pendientes.gd`).
- **Párrafo 1:** «Cuatro Años en La Moneda» es un simulador político por turnos para el teléfono: fundas un partido, haces campaña región por región y gobiernas cuatro años con las reglas reales de la Constitución, del Congreso y del Tribunal Constitucional.
- **Párrafo 2:** Hecho en Chile con Godot, funciona sin conexión en Android y Windows, con sesiones de 20 minutos, fuentes oficiales citadas y sátira con alias. Una herramienta para que estudiantes y adultos entiendan la política jugando.
