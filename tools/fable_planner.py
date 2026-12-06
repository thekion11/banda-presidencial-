#!/usr/bin/env python3
"""Cerebro planificador: elige UNA mejora de alto impacto y escribe los archivos (Godot 4.7, GDScript).

Dos llamadas a Fable 5.2 (esfuerzo medio):
  1) Elegir: lee CLAUDE.md, estado, pendientes y cumplimiento; devuelve la tarea y qué archivos leer/escribir.
  2) Escribir: recibe el contenido real de esos archivos y devuelve los archivos completos modificados.
Nada se confirma aquí: el auditor (fable_gatekeeper.py), las pruebas y el flujo deciden si se publica.
Uso: python3 tools/fable_planner.py        (variable ANTHROPIC_API_KEY)
"""
import json
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fable_common as fc

SISTEMA = """Eres un ingeniero senior de Godot 4.7 (GDScript) que mejora un simulador político satírico para Android.
Reglas innegociables:
- Obedece CLAUDE.md al pie de la letra: la maqueta manda, alcance congelado (sin mecánicas ni pantallas nuevas fuera de los documentos),
  máximo 450 líneas por archivo, ningún número de balance en el código, sin emojis, paleta congelada, zonas táctiles >= 44 px.
- Obedece docs/COMPLIANCE_CHILE_ONU.md: sátira con alias, sin imputar delitos reales, sin discriminación, apto 12+.
- Una sola mejora pequeña, verificable y con su prueba nueva en tests/ (archivo nuevo test_*.gd que termine con código de salida != 0 si falla).
- La prueba nueva debe comprobar COMPORTAMIENTO, no solo que algo exista o se vea: ejecuta la acción (tocar el botón,
  jugar la carta, guardar y cargar, avanzar la semana) y verifica el resultado en el motor o en la pantalla (estado, indicadores,
  texto mostrado, replay idéntico con la misma semilla). Incluye al menos un caso límite o inválido. Una prueba que solo mira
  «visible» o «no es null» se rechaza.
- Todo cambio que el jugador vea o que altere el juego (interfaz, reglas, textos, balance) se registra en docs/DECISIONES_AGENTES.md
  (registro de los agentes; docs/DECISIONES.md es demasiado grande y no se toca) con una entrada nueva al final: fecha, qué
  cambió, por qué, pendiente o issue que cierra y la prueba que lo cubre. Entrega ese archivo COMPLETO con la entrada añadida,
  sin borrar las anteriores; si no existe, créalo con el título «# Decisiones de los agentes».
- No toques tools/, .github/, CLAUDE.md ni project.godot. Entrega archivos COMPLETOS, no parches.
- Turno nocturno (pedido del dueño, 4-dic-2026). Orden de trabajo, sin fin:
  1) Mientras queden pendientes en docs/PENDIENTES_RAPIDAS.md, docs/PENDIENTES_USUARIO.md, docs/PLAN_TERMINAR_EL_JUEGO.md,
     docs/ESTADO_SISTEMAS.md o los issues abiertos,
     elige uno y termínalo. OBLIGATORIO (dueño, 5-dic-2026): toma el PRIMER ítem sin marcar de docs/LISTA_BOTS.md
     (bloque 1, luego 2, luego 3) que no esté ya en un PR abierto, y márcalo [x] en ese archivo al terminarlo. Puedes tocar sim/ y data/ si hace falta; todo cambio en data/ se registra en docs/DECISIONES_AGENTES.md
     (crea o reescribe ese archivo, menos de 450 líneas; cita «acceso completo a los agentes, 4-dic-2026») y debe pasar tools/validate_data.py.
  2) Cuando no quede ninguno, SOLO busca fallos y mejoras a fondo (lógica, guardado, determinismo, interfaz, accesibilidad, rendimiento).
- docs/DECISIONES_PENDIENTES.md lista decisiones que solo toma el dueño: no elijas tareas que dependan de ellas ni las resuelvas.
- PROHIBIDO agregar mecánicas, pantallas o sistemas nuevos que no estén ya en esos documentos: eso requiere autorización expresa del dueño.
  Tampoco contenido nuevo (cartas, eventos, lore) salvo que un pendiente lo pida de forma explícita."""

ENFOQUES = {  # FABLE_ENFOQUE: dos agentes en paralelo con tareas distintas para no pisarse
    "terminar": "Tu enfoque: TERMINAR el juego. Elige lo que falta para cerrarlo (pendientes de docs/PENDIENTES_RAPIDAS.md, "
                "docs/PENDIENTES_USUARIO.md, docs/ESTADO_SISTEMAS.md y los issues abiertos): navegación, tutorial, pantallas a medio hacer, "
                "flujos rotos. Otro agente se ocupa de fallos y optimización.",
    "fallos": "Tu enfoque: BUSCAR Y CORREGIR FALLOS y OPTIMIZAR. Lee el código, encuentra un error real (lógica, guardado, interfaz, "
              "rendimiento) o un cuello de botella, corrígelo y deja la prueba que lo demuestra. Otro agente se ocupa de terminar funciones.",
}
SISTEMA += "\n- " + ENFOQUES.get(os.environ.get("FABLE_ENFOQUE", "fallos"), ENFOQUES["fallos"])

ESQUEMA_ELEGIR = {
    "type": "object", "additionalProperties": False,
    "required": ["tarea", "justificacion", "archivos_a_leer", "archivos_a_escribir"],
    "properties": {
        "tarea": {"type": "string"}, "justificacion": {"type": "string"},
        "archivos_a_leer": {"type": "array", "items": {"type": "string"}},
        "archivos_a_escribir": {"type": "array", "items": {"type": "string"}},
    },
}
ESQUEMA_ESCRIBIR = {
    "type": "object", "additionalProperties": False,
    "required": ["titulo", "resumen", "archivos"],
    "properties": {
        "titulo": {"type": "string"}, "resumen": {"type": "string"},
        "archivos": {"type": "array", "items": {
            "type": "object", "additionalProperties": False, "required": ["ruta", "contenido"],
            "properties": {"ruta": {"type": "string"}, "contenido": {"type": "string"}}}},
    },
}


def listar(carpeta, ext=(".gd",)):
    filas = []
    for p in sorted((fc.ROOT / carpeta).rglob("*")):
        if p.is_file() and p.suffix in ext:
            filas.append(f"{p.relative_to(fc.ROOT)} ({len(p.read_text(errors='replace').splitlines())} líneas)")
    return "\n".join(filas)


def main():
    if not os.environ.get("ANTHROPIC_API_KEY"):
        sys.exit("Falta ANTHROPIC_API_KEY")
    hechas = fc.git("log", "--grep=^auto", "--format=%s", "-n", "40", "origin/main", check=False).strip() or "(ninguna todavía)"
    try:  # PR autónomos aún abiertos de esta noche: no repetir su tarea
        import subprocess
        abiertos = subprocess.run(["gh", "pr", "list", "--state", "open", "--search", "auto in:title", "--json", "title", "--jq", ".[].title"],
                                  capture_output=True, text=True, timeout=60).stdout.strip()
    except Exception:
        abiertos = ""
    try:  # issues abiertos: también son pendientes
        issues = subprocess.run(["gh", "issue", "list", "--state", "open", "--limit", "60", "--json", "number,title", "--jq", ".[]|\"#\\(.number) \\(.title)\""],
                                capture_output=True, text=True, timeout=60).stdout.strip()
    except Exception:
        issues = ""
    if abiertos:
        hechas += "\n" + abiertos
    contexto = (
        "# CLAUDE.md\n" + fc.leer("CLAUDE.md", 60000)
        + "\n\n# docs/ESTADO_SISTEMAS.md\n" + fc.leer("docs/ESTADO_SISTEMAS.md", 30000)
        + "\n\n# docs/PENDIENTES_USUARIO.md\n" + fc.leer("docs/PENDIENTES_USUARIO.md", 60000)
        + "\n\n# docs/PLAN_TERMINAR_EL_JUEGO.md\n" + fc.leer("docs/PLAN_TERMINAR_EL_JUEGO.md", 40000)
        + "\n\n# docs/DECISIONES_PENDIENTES.md (SOLO CONTEXTO: decisiones del dueño; no las resuelvas ni implementes)\n"
        + fc.leer("docs/DECISIONES_PENDIENTES.md", 40000)
        + "\n\n# Issues abiertos de GitHub\n" + (issues or "(ninguno)")
        + "\n\n# docs/DECISIONES_AGENTES.md\n" + fc.leer("docs/DECISIONES_AGENTES.md", 20000)
        + "\n\n# docs/PENDIENTES_RAPIDAS.md\n" + fc.leer("docs/PENDIENTES_RAPIDAS.md", 20000)
        + "\n\n# docs/LISTA_BOTS.md (OBLIGATORIA, en orden)\n" + fc.leer("docs/LISTA_BOTS.md", 20000)
        + "\n\n# docs/MEJORAS_PRUEBA_03DIC.md\n" + fc.leer("docs/MEJORAS_PRUEBA_03DIC.md", 20000)
        + "\n\n# docs/COMPLIANCE_CHILE_ONU.md\n" + fc.leer("docs/COMPLIANCE_CHILE_ONU.md", 20000)
        + "\n\n# Mejoras autónomas YA hechas (no repetir ni deshacer)\n" + hechas
        + "\n\n# Archivos de game/\n" + listar("game") + "\n\n# Archivos de tests/\n" + listar("tests")
    )
    carpetas = ", ".join(fc.PERMITIDAS)
    # 1) Elegir
    plan = fc.llamar_modelo(
        SISTEMA,
        contexto + f"\n\nElige UNA tarea de alto impacto y bajo riesgo (relieve 3D, FPS, pulido para Play Store, accesibilidad, cartas/textos "
        f"revisados contra el cumplimiento). Carpetas donde puedes escribir: {carpetas}. Máximo {fc.MAX_ARCHIVOS} archivos a escribir, "
        "uno de ellos una prueba nueva en tests/. Indica las rutas exactas (existentes) que necesitas leer.",
        ESQUEMA_ELEGIR, max_tokens=8000)
    print("Tarea elegida:", plan["tarea"])
    leer = [r for r in plan["archivos_a_leer"] if (fc.ROOT / r).is_file()][:12]
    fuentes = "\n\n".join(f"## {r}\n```\n{fc.leer(r, 40000)}\n```" for r in leer)
    # 2) Escribir
    obra = fc.llamar_modelo(
        SISTEMA,
        f"Tarea: {plan['tarea']}\nJustificación: {plan['justificacion']}\n\nArchivos actuales:\n{fuentes}\n\n"
        f"Entrega los archivos COMPLETOS a crear o reemplazar (máx. {fc.MAX_ARCHIVOS}, cada uno <= {fc.MAX_LINEAS_ARCHIVO} líneas), "
        f"solo en {carpetas}, con una prueba nueva en tests/. No incluyas texto fuera del JSON.",
        ESQUEMA_ESCRIBIR, max_tokens=48000)
    archivos = obra["archivos"]
    if not archivos or len(archivos) > fc.MAX_ARCHIVOS:
        sys.exit(f"Cantidad de archivos inválida: {len(archivos)}")
    for a in archivos:  # validar TODO antes de escribir algo
        ok, motivo = fc.ruta_valida(a["ruta"])
        if not ok:
            sys.exit("Planificador rechazado por política de rutas: " + motivo)
        if len(a["contenido"].splitlines()) > fc.MAX_LINEAS_ARCHIVO:
            sys.exit(f"{a['ruta']} supera {fc.MAX_LINEAS_ARCHIVO} líneas")
    for a in archivos:
        p = fc.ROOT / a["ruta"]
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(a["contenido"] if a["contenido"].endswith("\n") else a["contenido"] + "\n", encoding="utf-8")
        print("escrito:", a["ruta"])
    salida = Path(os.environ.get("RUNNER_TEMP", "/tmp")) / "fable_resumen.json"
    salida.write_text(json.dumps({"titulo": obra["titulo"], "resumen": obra["resumen"], "tarea": plan["tarea"]}, ensure_ascii=False), encoding="utf-8")


if __name__ == "__main__":
    main()
