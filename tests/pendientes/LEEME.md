# Pruebas pendientes de fusión

Escritas sobre ramas que aún no están en `main`; no corren en el CI (están fuera de `tests/test_*.gd`). Al fusionarse su rama, mover a `tests/` y añadir la línea de CI con `fz`.

- `fuzz_piso_luna.gd`, `mut_piso.py` — PR #10 (piso ideológico y luna de miel; mutantes P01–P06 todos muertos). Pendiente de que #10 llegue a main.
- `mut_voto.py` — script suelto de los mutantes de `VotoRegional`; ya están en `tools/mutacion/mutantes.py` (ids VR*), se puede borrar.
