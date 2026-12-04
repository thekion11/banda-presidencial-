# Decisiones de los agentes

## 4-dic-2026 — Fiscal realista y partido nuevo con 0 escaños (rama `fix/fiscal-realista`)

Autorización del usuario (4-dic-2026): «2) si dale» (arreglos fiscales) y «yo acepto 0» (bug 3). Cambios en `data/` bajo las condiciones de CLAUDE.md §CG.

Escala de referencia (auditoría): `fiscal` es un índice 0–100; **1 punto de fiscal ≈ 0,1 % del PIB ≈ US$330 millones (ilustrativo)**. Queda anotada en `data/leyes.json › limites_indicadores › nota`.

| Ruta en `data/leyes.json` | Antes | Después | Por qué |
|---|---|---|---|
| `dinamica.regen_fiscal_semanal` | 0,8 | 0,2 | 0,8 pt/semana ≈ 4 % del PIB al año de superávit pasivo, irreal; 0,2 ≈ 1 % del PIB al año. |
| `sectra.fiscal_por_musd` | 0,05 | 0,003 | Con 1 pt ≈ US$330 M, 1 MUSD ≈ 0,003 pt; 0,05 era ~16 veces más caro de lo real. |
| `sectra.tope_fiscal` | 5 | 8 | Con el costo más bajo, el tope solo acota proyectos muy grandes (≈ US$2.600 M). |
| `economia.efectos.fiscal.riesgo` | — | −0,002 | El riesgo país (puntos base) sube el costo de la deuda: +100 pb sobre la media ≈ −0,2 pt/semana antes del tope. |
| `economia.efectos.tope_fiscal` | 0,2 | 0,3 | Deja espacio al nuevo término de riesgo país. |
| `afiliacion.opciones.propio.escanos_fijos` | — | 0 | Bug 3: el partido recién fundado parte sin escaños propios (los independientes y quienes entran a un partido no cambian). Código: `sim/generador_partido.gd`; prueba: `tests/test_partido_nuevo_cero.gd`. |
| `afiliacion.opciones.independiente.escanos_fijos` (reemplaza `escanos_factor` 0,6 y `escanos_min` 4) | ideología × 0,6, mínimo 4 | 0 | Punto 102 de `docs/MEJORAS_PRUEBA_03DIC.md`. Decisión del dueño (4-dic-2026, textual: «quita»): el independiente también parte sin escaños propios, igual que el fundador; entrar a un partido existente conserva su bancada. Código: `sim/generador_partido.gd`; pruebas: `tests/test_partido_nuevo_cero.gd`, `tests/test_afiliacion.gd`, `tests/test_congreso_invariantes.gd`. |

`sim/motor_economia.gd` ya lee cualquier id de indicador en `efectos.fiscal`: no requiere cambio de código. Validadores: `validate_data`, `validate_tipos` (esqueleto regenerado), `check_constantes`, `check_limits`, `test_validate` en verde.

Efecto secundario corregido: con menos regeneración fiscal, una carta con `fiscal_min` podía quedar en la mano tras una jugada que bajó el fiscal (lo detectó `tests/test_gabinete.gd`). `sim/motor_cartas.gd` ahora llama a `refiltrar_mano()` (en vez de solo robar) al reponer la mano continua. Se regeneraron las huellas de oro (`tests/oro/huellas.json` y las tres `test_prueba_oro_*`) por el cambio intencional de datos; `test_afiliacion` y `test_congreso_invariantes` se ajustaron a la regla nueva (fundador = 0 escaños) sin quitar comprobaciones. `test_rendimiento` falla en local también en `main` (máquina lenta), no por este cambio.
