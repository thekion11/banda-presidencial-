# Versión de prueba para Windows

Solo para probar el juego en el PC. **El producto sigue siendo exclusivo de Android** (CLAUDE.md §2): esta compilación no se publica ni cambia el alcance. La ventana abre en formato de teléfono (390×844) y se puede redimensionar.

## Obtener el .exe (sin instalar nada)
1. En GitHub: pestaña **Actions** → **Windows (prueba de escritorio)** → **Run workflow** (o espera al siguiente push a `main`).
2. Abre la ejecución terminada y baja el artefacto **presidente-windows** (un .zip con `presidente-de-chile.exe`, datos incluidos).
3. Descomprime y ejecuta. Windows puede avisar «aplicación no reconocida» porque el .exe no está firmado: «Más información» → «Ejecutar de todas formas».

## Compilarlo en tu PC
Con Godot 4.7.2 y sus plantillas de exportación instaladas:
```
godot --headless --import --path .
godot --headless --path . --export-release "Windows" build/windows/presidente-de-chile.exe
```

## Límites conocidos
- Sin icono ni metadatos del .exe (`application/modify_resources=false`: exportar desde Linux no tiene `rcedit`).
- Sin firma de código; el guardado va a `%APPDATA%\Godot\app_userdata\` como en cualquier proyecto de Godot.
- No está medido en rendimiento ni verificado con la maqueta: la referencia sigue siendo el teléfono (U1).
