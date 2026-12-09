# Video de 60 s para el Fondo Audiovisual (ítem 289, issue #115)

Recorrido del ítem 289: **campaña → elección → firma de una ley → mapa vivo con Fiestas Patrias**.
Se graba con el modo Movie Maker de Godot, igual que `tests/grabar_video.gd`:

```
xvfb-run -a -s "-screen 0 1000x1800x24" godot --path . --rendering-method gl_compatibility \
  --write-movie /tmp/video/cuadro.png --fixed-fps 30 -s tests/grabar_video_fondo.gd
ffmpeg -framerate 30 -i /tmp/video/cuadro%08d.png -i /tmp/video/cuadro.wav -c:v libx264 -pix_fmt yuv420p -shortest video_fondo.mp4
```

| Segundos | Plano | Texto en pantalla (sugerido) |
|---|---|---|
| 0–8 | Mapa de Chile en campaña, con el anillo del dedo tocando una región | «Funda tu partido. Recorre Chile.» |
| 8–20 | Cartas jugadas sobre regiones; la aprobación sube | «Cada región vota distinto.» |
| 20–30 | Pantalla de elección: voto por región frente al umbral | «Gana la elección.» |
| 30–45 | Votación en el hemiciclo, sello APROBADA y firma presidencial que se traza | «Gobierna con las reglas reales.» |
| 45–55 | Mapa vivo con banderas de Fiestas Patrias | «Vive cuatro años de Chile.» |
| 55–60 | Logo y «Android · Windows · sin conexión» | «Cuatro Años en La Moneda» |

La versión grabada en esta sesión, sin música definitiva ni textos superpuestos, es `video_fondo_borrador.mp4` (entregada fuera del repositorio por su tamaño). La versión final con música licenciada y rótulos depende de las tareas humanas 1 y 2.
