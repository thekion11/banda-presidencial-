# D30 y D31: análisis para la decisión del dueño (5-dic-2026)

No se tocó código de estas dos decisiones: según `docs/Pendientes_no_cubiertos.pdf`, las toma el dueño. Aquí va lo necesario para decidir.

## D30: armar pantallas actualizándolas en el lugar

**Hoy:** `PantallaDia._abrir_panel` libera y vuelve a construir el panel en cada apertura y en cada refresco (`queue_free` y `crear`). Lo mismo pasa con la barra de navegación (`_poner_nav`). El selector de Nación ya arma Redes, Campaña y Mundo de forma diferida (PR #140).
**Costo medido antes:** la ronda 2 de rendimiento (#140) bajó los picos al abrir paneles; no hay mediciones nuevas en teléfono.

| Opción | Ventaja | Riesgo |
|---|---|---|
| A. No hacer nada | Ninguno | Pequeños tirones al abrir paneles pesados (Congreso y Nación) en gama baja |
| B. Solo la barra de navegación y la cabecera se actualizan en el lugar | Afecta un solo archivo y es fácil de probar (`test_veracidad`, `test_atras`) | Bajo |
| C. Caché por panel: se reutiliza si el estado no cambió (huella = turno + cantidad de entradas) | Abrir y cerrar sin costo | Medio: hay que invalidar bien la caché; un panel desactualizado es un fallo visible |
| D. Todos los paneles con `refrescar(motor)` en vez de reconstruirse | Lo más fluido | Alto: toca unas 20 pantallas, con regresiones probables |

**Recomendación:** B ahora y C para Congreso y Nación después de medir en un teléfono de gama baja (`tests/medir_cuadros.gd` y `docs/MEDICION_TELEFONO.md`). D no compensa antes de la Beta.

## D31: evaluar un montaje visual en 3D

**Presupuesto técnico vigente:** 30 cuadros por segundo, 800 MB de RAM como máximo, APK de menos de 150 MB y `gl_compatibility`. El Comité ya tiene una vista 3D (`ComiteMapa`), y la escena urbana 3D está medida en `docs/RENDIMIENTO*`.

| Vista | Valor para jugar y enseñar | Costo y riesgo | Veredicto |
|---|---|---|---|
| Mapa nacional en 3D (relieve) | Bajo: el 2D con relieve rasterizado ya se lee bien; Chile es angosto | Más llamadas de dibujo en la pantalla que más se usa | **No** |
| Congreso en 3D (hemiciclo) | Medio: sirve para el video y la vitrina | Un modelo y una cámara; solo se ve en las votaciones | **Prototipo opcional**, solo para el tráiler |
| Ciudad en 3D (Santiago) | Medio | Ya existe en el Comité; ampliarla pesa en RAM y en el tamaño del APK | **Mantener lo que hay** |

**Recomendación:** no llevar más vistas a 3D antes de la Beta. Si se quiere algo para el Fondo, conviene un hemiciclo 3D solo para el video, fuera del APK. Cualquier prueba necesita el visto bueno del dueño (lo dice el PDF).
