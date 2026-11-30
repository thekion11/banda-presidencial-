# Parches pendientes de la interfaz (piso ideológico y luna de miel)

Dos commits de la sesión de diseño visual que dependen del PR #10 (rama `piso-luna`), todavía sin fusionar a main. Se aplican **después** de que `piso-luna` entre a main, encima del main resultante:

```
git am docs/parches_pendientes/0001-*.patch docs/parches_pendientes/0002-*.patch
godot --headless --import --path .
```

- `0001`: marca del piso ideológico en la mini barra de aprobación; píldora «Luna de miel · N sem» junto al «Día N» (tocarla explica el impulso) y aviso «Se acabó la luna de miel»; en la elección, voto duro y blando, «duro N %» por región y el texto de `gano_por`.
- `0002`: la píldora se apaga según la intensidad de la luna de miel, y la barra de aprobación late con un destello cuando el piso frena la caída (una vez por semana).

Probados el 30-nov-2026 sobre `main` (bdb3d28) más una mezcla local de `piso-luna` (ebef9cb). En verde: test_veracidad (píldora y marca iguales al motor cada semana), test_ui_humo, test_textos, test_tactil, test_reglas_ui, test_claridad, test_animaciones_completas y check_limits. Solo tocan `game/` y `docs/`. Si `git am` choca porque main cambió, lo que manda es la intención descrita arriba.
