# Plan de prueba con jugadores (8-dic-2026)

Pedido del dueño (8-dic-2026): «si lanza el tutorial y planea como hacer lo de los jugadores» (`docs/DECISIONES.md` §DV). Complementa `docs/PRUEBA_CERRADA.md` (qué observar), `docs/GUIA_PROBADOR.md` (texto para el probador) y `docs/GOOGLE_PLAY.md` (subida a Play).

## 1. Cuántas personas y quiénes
- **Entre 5 y 10 personas**, en dos tandas: 5 primero; se corrige lo grave; luego 3 a 5 con la versión corregida. Cinco sesiones bastan para encontrar la mayoría de los problemas de uso graves; más personas en la misma versión repiten hallazgos.
- **Perfil (mezclar):**
  - 2–3 que juegan estrategia en el teléfono (Reigns, Plague Inc., Civilization, Football Manager).
  - 2–3 interesados en política chilena que juegan poco.
  - 1–2 que casi no juegan (sirven para medir el tutorial progresivo).
  - Al menos una persona mayor de 50 y una con lentes o letra grande en el teléfono.
- Mayores de 18 años, que no hayan visto el juego antes. Nadie del equipo ni familiares directos del dueño en la primera tanda.
- Teléfonos: al menos uno de gama baja (3–4 GB de RAM) y uno con barra de gestos.

## 2. Cómo repartir el APK
1. **Play Console › Pruebas › Prueba interna** (hasta 100 correos, disponible en minutos, sin revisión): para la primera tanda. Se agregan los correos de Google de cada persona a la lista y se les manda el enlace de inscripción.
2. **Prueba cerrada** (requiere revisión de Google, puede tardar días): para la segunda tanda o si se superan las personas de confianza. Recordar el requisito vigente de Google para cuentas personales nuevas (probadores en prueba cerrada durante un mínimo de días antes de pasar a producción; ver `docs/GOOGLE_PLAY.md`).
3. Mismo AAB firmado (`docs/FIRMA_APK_PRUEBA_CERRADA.md`), número de versión visible en el menú, y la misma versión para toda la tanda.
4. No mandar APK sueltos por WhatsApp: complica las actualizaciones y Play Protect los advierte.

## 3. Guion de sesión (45 minutos; presencial o videollamada con pantalla compartida)
| Min | Qué pasa | Quién habla |
|---|---|---|
| 0–5 | Bienvenida: «probamos el juego, no a ti; no hay respuestas malas; piensa en voz alta». Consentimiento verbal para tomar notas (sin grabar caras). | Moderador |
| 5–8 | Instalar desde el enlace de Play y abrir. Sin explicar nada del juego. | Jugador |
| 8–30 | **Tarea 1:** «Crea tu partido y gana la elección». **Tarea 2 (si gana):** «Arma tu gabinete y juega 3 semanas de gobierno». El moderador **no ayuda**; si alguien queda atascado más de 2 minutos, anota el punto y da la pista mínima. | Jugador |
| 30–35 | Pedir 3 cosas concretas: «busca dónde ves tu relación con Argentina», «sube los impuestos», «delega una carta». Anotar si la encuentra y en cuántos toques. | Moderador |
| 35–42 | Encuesta corta (sección 5). | Jugador |
| 42–45 | «¿Qué cambiarías primero?» y «¿lo volverías a abrir mañana?». Gracias. | Ambos |

Variante sin moderador (en casa): el probador sigue `docs/GUIA_PROBADOR.md`, juega 20 minutos y responde la encuesta; antes de jugar activa Opciones › «Métricas de prueba» y al final copia el «Informe de prueba» del menú y «Copiar métricas».

## 4. Qué observar (anotar con la hora)
- **Primer minuto:** ¿entiende qué es el juego y qué tiene que hacer?
- **Tutorial:** ¿lo salta? ¿lee los avisos «Nuevo: …»? ¿abre la pestaña nueva cuando aparece?
- **Mano:** ¿descubre que se desliza hacia arriba o toca dos veces? ¿intenta arrastrar a otro lado?
- **Movimientos y ahorro:** ¿entiende el número junto al rayo?
- **Atascos:** cualquier pausa de más de 20 segundos sin tocar nada; dónde fue.
- **Toques fallidos:** botones que intenta y no responden; textos que intenta tocar.
- **Lenguaje:** palabras que no entiende (quórum, glosa, urgencia, ADP…).
- **Emoción:** risas, quejas, «ah, ya entendí», ganas de seguir.
- **Abandono:** si deja el teléfono antes de tiempo, en qué pantalla.

## 5. Encuesta corta (escala de 1 a 5, más 3 abiertas)
1. Entendí qué tenía que hacer en la primera semana.
2. La cantidad de opciones al empezar era manejable.
3. Los avisos «Nuevo: …» me ayudaron a descubrir cosas.
4. Los textos se leen bien en mi teléfono.
5. Sentí que mis decisiones cambiaban el resultado.
6. El humor y los alias me parecieron bien (no ofensivos).
7. Me dan ganas de seguir jugando.
8. Lo recomendaría a alguien que le guste la política.
- Abierta A: ¿Qué fue lo más confuso?
- Abierta B: ¿Qué fue lo que más te gustó?
- Abierta C: ¿Pagarías por la versión completa o prefieres ver un video voluntario? ¿Cuánto pagarías?

## 6. Métricas a registrar
**Ya existe** el registro local `game/componentes/registro_prueba.gd` («Informe de prueba» en el menú, que el jugador copia y pega); desde el 8-dic-2026 solo anota con Opciones › «Métricas de prueba» activado. Por sesión, anotar a mano en una planilla:
- Minutos hasta la primera carta jugada; semanas jugadas en 20 minutos.
- ¿Ganó la elección? Aprobación al votar.
- Veces que pidió ayuda; tareas de la sección 3 resueltas (sí/no y toques).
- Pestañas abiertas al menos una vez (Congreso, Gabinete, Mapa › Mundo, Redes…).
- Promedio de la encuesta por pregunta.

**Métricas de prueba (implementado, §DY; dueño, 8-dic-2026: «3 si»):** Opciones › «Métricas de prueba». **Apagadas por defecto**; el probador las activa al empezar la sesión (pedírselo en el paso 1 del guion). Se guardan en `user://metricas_prueba.json` (`game/componentes/metricas.gd`), sin red, sin nombre ni semilla. Por sesión: `fecha` (solo el día), `duracion_s`, `pantallas` (cuántas veces abrió cada una), `ultima_pantalla` (dónde dejó el juego), `etapa` y `semana_max` (hasta dónde llegó), `cartas_jugadas` y `fin` (motivo de la derrota o del fin de mandato, si llegó). Se guardan las últimas 60 sesiones. Para recibirlas: el probador toca Opciones › «Copiar métricas» y pega el texto en un mensaje o correo; «Borrar métricas» lo elimina. Al cerrar la tanda, pedir que las borren.

**Propuesta anterior (lo que falta de ella queda para después):** ampliar el registro local anónimo y **opcional** con: duración de cada sesión, segundos por semana (mediana), semana de abandono, pestañas abiertas por primera vez (y si fue antes o después del aviso «Nuevo»), y saltos del tutorial. Reglas: se pregunta una vez («Guardar métricas de esta prueba en tu teléfono: Sí / No»), apagable en Opciones, **nada se envía por red**, sin identificadores (ni ID de publicidad ni de instalación), solo claves de una lista cerrada con una prueba que lo verifique; el jugador lo comparte a mano con «Copiar informe». Detalle en `docs/PRUEBA_CERRADA.md` §6.

## 7. De hallazgos a tareas
1. Después de cada sesión, cada observación va a una fila: *qué pasó · pantalla · cuántas personas · gravedad*.
2. **Gravedad:** 1 = bloquea (no puede seguir), 2 = confunde (lo logra con esfuerzo o ayuda), 3 = molestia, 4 = idea.
3. Al cerrar la tanda: lo que les pasó a 2 o más personas con gravedad 1–2 se vuelve **issue de GitHub** con la etiqueta `prueba-jugadores`, una cita textual del jugador (sin su nombre), la captura si la hay y la regla de CLAUDE.md que toca.
4. Cada issue apunta a un PR pequeño con su prueba (CLAUDE.md §6). Cambios de cifras (por ejemplo, las semanas de `tutorial_progresivo`) van a `data/leyes.json` y se anotan en `docs/DECISIONES.md`.
5. Lo de gravedad 3–4 o de una sola persona se junta en `docs/PENDIENTES_RAPIDAS.md` y se revisa con la segunda tanda.
6. Informe de una página por tanda en `docs/PRUEBA_CERRADA_INFORMES.md`: promedios de la encuesta, las 5 fricciones principales y qué PR las resolvió.

## 8. Privacidad
Notas sin nombres (P1, P2…); correos solo en la lista de Play Console; borrar notas crudas al cerrar el informe. La política vigente está en `docs/POLITICA_PRIVACIDAD.md`.
