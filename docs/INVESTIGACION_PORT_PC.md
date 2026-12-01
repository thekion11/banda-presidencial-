# Investigación: pasar un juego de móvil a PC (1-dic-2026)

Dos informes de ayudantes (agentes de investigación) sobre fuentes públicas y sobre el propio repositorio. **No son consejo legal ni verificación exhaustiva**: marcan lo respaldado por una fuente [F] y lo que es inferencia [I]. Las decisiones que dependen del dueño del juego están en `docs/PENDIENTES_USUARIO.md` (E1 a E16).

## 1. Qué consideran los desarrolladores en un port móvil→PC
**Alcance y límites.** Unas doce búsquedas y dos lecturas de página. **No se pudieron verificar** charlas GDC ni postmortems de juegos concretos (Slay the Spire, Reigns, Mini Metro y otros): no se citan. Varias fuentes salieron de resúmenes de búsqueda, no de lectura completa.

**Lo más respaldado**
- **Entrada:** quienes hicieron ports lo describen como lo más difícil; los controles táctiles no se «pegan» sobre un juego de ratón y teclado, y se añaden opciones típicas de PC (multirresolución, remapeo) [F, anecdótico].
- **Steam Deck Verified** (y como estándar de PC): jugable completo con mando por defecto, glifos que coincidan con el mando, texto legible (mínimo 9 px, recomendado 12 px y ajustable) y 30 fps a 800p [F] (`partner.steamgames.com/doc/steamdeck/compat`).
- **Firma y SmartScreen:** Microsoft ya no recomienda EV para SmartScreen y la reputación se construye con el tiempo. Artifact Signing (antes Trusted Signing) para individuos solo en EE. UU. y Canadá; para organizaciones, EE. UU., Canadá, UE y Reino Unido [F, datos de finales de 2025]. Chile no figura.
- **Steam:** 100 USD por aplicación, recuperables tras 1.000 USD de ventas [F]; exige cuestionario de contenido.
- **Juegos verticales en PC:** suelen quedar con barras o en ventana pequeña; no se halló una práctica documentada de marcos decorativos. El panel lateral es una idea de un foro [F débil].
- **Godot:** con `keep_width` las pantallas más anchas añaden barras laterales; hay reportes de borrosidad con DPI mixto en Windows 11 (foros, referidos al editor) [F, baja confianza].

**Mejoras para este juego, por prioridad**
| Prioridad | Mejora | Estado |
|---|---|---|
| Alta | Menú de ajustes de escritorio (ventana, volumen, texto, carpeta de guardados) | Aprobado, pendiente (E3) |
| Alta | Soporte de mando completo | Solo si se apunta a Steam (E10) |
| Alta | Diseño ancho | Hecho como formato horizontal (`docs/DECISIONES.md` §CF) |
| Alta | Verificar el escalado en 16:9, 16:10, ultraancho y DPI 125–200 % | Parcial: ventana virtual; falta un PC real (E6) |
| Alta | Tooltips con hover, cursor de mano y clic derecho | Aprobado, pendiente (E4) |
| Media | Menú de pausa con Esc | Aprobado, pendiente (E5) |
| Media | Firma de código (OV) | Decisión del usuario (E8) |
| Media | Revisar `embed_pck` si hay firma o falsos positivos de antivirus | La documentación de Godot 3.4 lo advertía; la actual no. Probar en 4.7 |
| Media | Copia de seguridad rotativa de guardados y botón «Abrir carpeta de guardados» | Pendiente (E3) |
| Baja | Steam, Microsoft Store/MSIX, remapeo de teclas, telemetría | Sin objetivo por ahora (E10, E11) |

**Lo que casi todos subestiman** (anecdótico): la entrada; el texto pequeño; que los cambios del port rompan la versión móvil (aquí: cuidar `test_tactil` y `test_toque_real`); la reputación de la firma; el DPI.

**No se encontró / no se verificó:** charlas y postmortems concretos; políticas de Microsoft Store; clasificación IARC; reglas de Steam sobre sátira de personas reales; rendimiento Vulkan vs OpenGL en hardware variado; telemetría. Conviene una segunda pasada antes de decidir.

## 2. Relieve del mapa en mayor resolución
Informe sobre `data/geo/relieve.png` (560×1200), solo lectura. **Verificado en el código:**
- **Generación:** `tools/geo/relieve.py`, desde AWS Terrain Tiles (Terrarium) `s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png`, caja de Chile continental y salida fija 1200×560. Sombreado con luz del NO (315°, 42°), exageración vertical ×5 y nieve sobre 3.300 m. **No se puede regenerar sin red**; el script no admite cambiar el tamaño por argumento (hay que parametrizar).
- **Huella de datos:** `Datos.huella` y `Datos.clave_archivos` (`sim/datos.gd`) usan solo JSON. `relieve.png` **no entra** en la huella ni en la instantánea (`sim/instantanea.gd`): cambiarlo no descarta guardados. La congelación de `data/` (D17) es una convención del proyecto, no un riesgo técnico para este archivo.
- **Dependencias:** solo `game/componentes/mapa_chile.gd` (líneas 65–66 y 208–209) lo lee. Las UV son normalizadas (`mapa_geometria.gd`), así que subir a 2× o 3× no exige cambiar código, solo el PNG.
- **Costo estimado** (cálculo propio): GPU RGBA8 con mipmaps de 3,4 MiB (1×) a 13,7 MiB (2×) y 30,8 MiB (3×); PNG de unos 2 MB a 2×. Sin problema para el APK de 150 MB; medir la RAM después.
- **Corrección importante:** el informe calcula que a 720 px de alto cada píxel de la imagen ocupa unos 0,7 px de pantalla, es decir, casi no se estira. El pixelado se notaría sobre todo con zoom (`mapa_zoom.gd`, máximo 4×) o en pantallas de más de ~1200 px de alto. **No está medido con capturas.** Un diagnóstico anterior del equipo («se estira 2,7 veces») era exagerado.

**Opciones sin tocar `data/`:** (a) reescalar al cargar con Lanczos (suaviza, no añade detalle); (b) copia de mayor resolución en `game/arte/relieve_2x.png`; (c) cargarla solo en la disposición de escritorio. Recomendación del informe: (b) + (c), con respaldo al original; parametrizar `relieve.py` con un factor k (z7 basta hasta 3×) y mipmaps. Pide acceso de red a `s3.amazonaws.com`.

## 3. Revisión independiente del formato horizontal (hallazgos ya corregidos)
Confirmó **sin regresiones en Android/vertical**. Cuatro hallazgos, todos corregidos con pruebas nuevas en `tests/test_horizontal.gd`: escala mínima según el ancho y ventana mínima 960×540; pantallas que no son el día con margen y diseño viejos al redimensionar; rearmado del día con una capa abierta (ahora reintenta hasta 10 minutos) y ventana minimizada; la mano repintándose durante un arrastre o con argumentos viejos.
