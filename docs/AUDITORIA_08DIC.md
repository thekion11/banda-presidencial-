# Auditoría técnica del 8-dic-2026

Pedido del dueño (8-dic-2026), hecho sin bots ni subagentes: «busca fallos de codigo, ver si el codigo puede ser mas claro y directo para su facilidad al ejecutar , ver si es rentable usar c++. buscar mejoras visuales, optimizacion mediante capas y otras opciones, ademas de buscar optimizacion de peso del juego tanto wimdos como apk».

Base medida: `main` del 8-dic-2026 y los artefactos del CI de ese día: APK de depuración 43 MB y Windows 91 MB.

## 1. Fallos de código

| Fallo | Dónde | Estado |
|---|---|---|
| Si una ley cae en el TC y la tarjeta de consecuencias se cierra antes de 0,3 s, el temporizador llama a `GolpePrensa.temblar` con un objeto ya liberado: «Cannot convert argument from Object to Object». Lo detectó la partida completa por la interfaz (`tests/e2e_ui.gd`). | `game/pantallas/overlays_dia.gd` | **Corregido**: se comprueba `is_instance_valid` antes de sacudir. |

Revisé los demás temporizadores de `game/` (`create_timer(...).timeout.connect`): `mapa_zoom` ya usa una referencia débil, `mano_ui` revisa el toque vigente y `is_inside_tree()`, y `pantalla_gabinete` y `main` llaman a funciones de la propia pantalla. En la partida de 26 semanas no apareció ningún otro error ni advertencia de script. Tampoco crecieron los nodos (400 al principio y al final) y la auditoría de 41 pantallas no encontró problemas.

## 2. Claridad del código

- **El tope de 450 líneas** empuja a comprimir el código. Ocho archivos están entre 433 y 450 líneas, entre ellos `main.gd` (450), `barras.gd` (448) y `pantalla_dia.gd` (447). Hay 61 líneas de más de 250 caracteres: 23 en `sim/` y 38 en `game/`, la mayoría con varias llamadas o un diccionario de error completo en una sola línea (`motor_balas.gd`, `panel_diplomacia.gd`).
  **Propuesta:** al tocar esos archivos, separarlos por responsabilidad, por ejemplo `pantalla_dia` en cabecera, mano y capas. No conviene acortar las líneas apretando más código.
- **Los textos para el jugador viven en `sim/`.** Los mensajes de rechazo (por ejemplo «Te faltan %d puntos…») se escriben dentro del motor. Funciona, pero mezcla el núcleo con la interfaz y complica traducir el juego.
  **Propuesta:** que el motor devuelva una clave (`razon`), que ya devuelve, más sus datos, y que `game/` arme el texto. `tests/test_razones.gd` ya obliga a que cada razón tenga texto.
- **Rendimiento:** no se ve código lento por falta de claridad. El turno cuesta 0,92 ms y cargar una partida 17 ms.

## 3. ¿Conviene C++ (GDExtension)?

**No por ahora.** Las cifras:
- Un turno completo cuesta ~0,9 ms en GDScript; el tope es 1,2 ms.
- La partida de 208 semanas se reproduce en ~0,2 s y una partida guardada se carga en 17 ms.
- El cálculo pesado al arrancar, la huella de los datos (~2 s en un teléfono modesto), ya queda en caché tras la primera vez.

Lo que costaría:
- compilar y firmar la extensión para Android arm64 y Windows x64 en el CI;
- el riesgo de que los flotantes den resultados distintos entre compiladores, lo que rompe el determinismo y las huellas de oro;
- dos lenguajes que mantener.

CLAUDE.md §3 solo permite C++ en un bucle con cuello de botella comprobado, y hoy no hay ninguno. Hay que reevaluarlo solo si el Comité 3D o el mapa urbano no alcanzan 30 fps en un teléfono real. Ese costo es del motor gráfico, no de GDScript.

## 4. Capas y rendimiento visual

Medido con `tests/medir_cuadros.gd`. Es render por software en el CI: sirve para comparar, no son los fps del teléfono.

| Escena | Llamadas de dibujo | Primitivas | Cuadro medio | Peor cuadro |
|---|---|---|---|---|
| Día (mapa de Chile y mano) | 212 | 10.755 | 11,1 ms | 17,6 ms |
| Mapa urbano de Santiago | 147 | 17.960 | 15,7 ms | 20,0 ms |
| Comité 2D | 178 | 15.474 | 14,5 ms | 24,0 ms |
| Comité 3D | 91 | 104.014 | 68,8 ms | 926,9 ms |
| Hito de obra 3D | 59 | 4.270 | 11,4 ms | 20,0 ms |

- **Capas que ya existen:** el mapa de Chile separa una capa fija de una «capa viva» que solo se redibuja con la animación encendida (`mapa_chile.gd`, `Movimiento.toca_redibujar`), y el mapa urbano tiene caché (`urbano_cache.gd`). Ese trabajo ya está hecho.
- **Comité 3D, lo pendiente:** dibuja 104 mil primitivas y tiene un primer cuadro de ~0,9 s, que suele ser la compilación de shaders.
  **Propuestas:**
  1. Precalentar los materiales en la pantalla de carga, dibujando un cuadro fuera de pantalla.
  2. Usar edificios de menor detalle (LOD, `visibility_range`) cuando la cámara está lejos.
  3. Juntar los edificios de un mismo material en un `MultiMeshInstance3D`.
  Necesitan una medición en un teléfono real antes de hacerlos.
- **Día:** 212 llamadas de dibujo. La mano y la cabecera usan muchos `StyleBoxFlat` distintos.
  **Propuesta:** compartir los estilos idénticos desde `Tema`, en vez de crear uno por carta, para que el renderizador los agrupe.

## 5. Peso de la APK y del instalador de Windows

Composición de la APK de depuración del CI (43 MB):

| Parte | Peso en la APK |
|---|---|
| Motor `libgodot_android.so` (depuración) | 25,5 MB |
| `classes.dex` | 2,0 MB |
| Texturas importadas (`.ctex`) | 10,6 MB |
| Fuentes | 0,6 MB |
| Datos JSON y geo (comprimidos) | 1,3 MB |
| Scripts | 1,0 MB |
| Audio | 0,2 MB |

**Hecho en este cambio:**
1. **Arte de cartas y portada a WebP con pérdida (calidad 0,8).** Las 39 imágenes `.jpg` se importaban sin pérdida y pesaban 4 a 6 veces más que el original, por ejemplo `social.jpg`: 80 KB de origen y 334 KB en la APK. Ahora suman 1,4 MB en vez de 9,8 MB: **−8,4 MB en la APK y en Windows.** Los ajustes quedan versionados: `.gitignore` deja subir esos `.import`, y antes el CI usaba los valores por defecto.
2. **Fuentes recortadas** a los caracteres que usa el juego, con los pesos variables intactos (`tools/subset_fuentes.py`, que comprueba que no se pierda ningún carácter de `data/`, `game/` y `sim/`): Inter pasa de 857 a 382 KB y Space Grotesk de 133 a 94 KB. La licencia OFL sin nombre reservado lo permite.
3. **`docs/.gdignore`:** Godot ya no importa las 135 imágenes de `docs/`, que nunca se exportaban. La importación y el CI son más rápidos y `.godot/` pesa menos.

**Recomendado, sin hacer:**
- **APK de lanzamiento (hecho el mismo día):** el CI de Android ahora exporta también `presidente-apk`, firmada con los secretos `ANDROID_RELEASE_*` si existen o con una clave temporal si no, y la consola de trucos ya no existe fuera de depuración. Medido en el CI con este cambio: depuración 34,1 MB (antes 43) y lanzamiento 32,3 MB. La plantilla de lanzamiento ahorra poco; lo grande fue el arte.
  En Google Play, publicar un **AAB** en vez de APK hace que cada teléfono descargue solo lo suyo.
- **Plantilla del motor a medida:** compilar Godot con `scons` sin los módulos que no se usan (por ejemplo `webrtc`, `openxr`, `navigation`, `csg`, `text_server_adv` si basta el simple, `mono`) suele recortar entre 30 % y 40 % del motor en Android y Windows. Requiere compilar el motor en el CI.
- **Windows:** el artefacto de 91 MB trae el instalador y el portable juntos, cada uno con el motor. Para descargar basta uno de los dos. `relieve_2x.png` (2,1 MB) solo se usa en escritorio; está bien que vaya solo en Windows.
