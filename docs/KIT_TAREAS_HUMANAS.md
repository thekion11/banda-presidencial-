# Tareas que solo puede hacer el dueño o alguien externo (bloque 2 del PDF)

Para cada una: qué hay que hacer, qué dejamos listo en el repositorio y cómo se sabe que está terminada.

| # | Tarea | Lo que ya dejamos listo | Cómo se cierra |
|---|---|---|---|
| 1 | Arte definitivo: cartas, retratos, íconos y emblema | `docs/ARTE_PROMPTS.md`; `tools/cartas_arte.py` lista las cartas sin arte; presupuesto en `docs/fondo/POSTULACION_FONDO_AUDIOVISUAL.md` §5 | Cada archivo nuevo con su cesión de derechos en `docs/LICENCIAS.md` y `tools/cartas_arte.py` en cero |
| 2 | Música y sonido con licencia clara | Buses de música y efectos ya separados (`musica.gd`); el guion del video marca dónde va la música | Contrato de cesión firmado y archivos en `assets/` con su licencia |
| 3 | Pruebas en teléfonos reales (gama baja, media y alta) y en Windows | `docs/GUIA_PROBADOR.md`, `docs/MEDICION_TELEFONO.md`, botón «Informe de prueba» | Un informe por equipo en `docs/PRUEBA_CERRADA_INFORMES.md` |
| 4 | Prueba cerrada con testers | `docs/PRUEBA_CERRADA.md`; **este PR cambia la huella de datos: los guardados viejos se descartan** | Al menos 20 sesiones registradas (también sirve como métrica para el Fondo) |
| 5 | Revisión legal del contenido satírico | Declaración de neutralidad en `docs/fondo/MATERIALES.md` §6 y `docs/COMPLIANCE_CHILE_ONU.md` | Informe firmado por un abogado chileno |
| 6 | Cuenta de Google Play y ficha de la tienda | `docs/GOOGLE_PLAY.md`, `docs/POLITICA_PRIVACIDAD.md`; capturas con `tests/captura_pendientes.gd` | Ficha publicada en la prueba interna |
| 7 | Proveedor real de anuncios (video voluntario) | `sim/motor_recompensa.gd` con `activo: false` | Elegir el SDK y luego un PR que lo integre (requiere la decisión del dueño) |
| 8 | Certificado de firma de código para Windows (opcional) | `.github/workflows/windows.yml` ya acepta la firma | Certificado cargado en los secretos del repositorio |
