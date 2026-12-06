#!/usr/bin/env python3
"""Utilidades comunes del ecosistema autónomo (planificador + auditor).

Reglas de seguridad (política de rutas) que usan los dos scripts:
- El planificador solo puede escribir donde dice PERMITIDAS y nunca en PROHIBIDAS.
- tools/, data/, .github/, CLAUDE.md y project.godot quedan fuera: ahí viven los
  validadores, la huella de datos y la propia puerta de calidad (no se puede aflojar sola).
- En tests/ solo se pueden CREAR archivos nuevos, no modificar los existentes.
- sim/ está apagado por defecto (cambia el replay de los guardados); se activa con FABLE_ALLOW_SIM=1.
"""
import json
import os
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODELO = os.environ.get("FABLE_MODEL", "claude-fable-5-2")
ESFUERZO = os.environ.get("FABLE_EFFORT", "medium")  # esfuerzo medio: output_config.effort (budget_tokens ya no existe)
PERMITE_SIM = os.environ.get("FABLE_ALLOW_SIM") == "1"
PERMITE_DATA = os.environ.get("FABLE_ALLOW_DATA") == "1"  # 4-dic-2026: el dueño da acceso completo a data/ (con entrada en DECISIONES)

PERMITIDAS = ["game/", "tests/", "docs/"] + (["sim/"] if PERMITE_SIM else []) + (["data/"] if PERMITE_DATA else [])
PROHIBIDAS = [  # las barreras de seguridad del propio agente nunca son editables por él
    "tools/", ".github/", "CLAUDE.md", "project.godot", "export_presets.cfg",
    "docs/COMPLIANCE_CHILE_ONU.md", ".gitignore", "addons/", "android/",
] + ([] if PERMITE_DATA else ["data/", "docs/DECISIONES.md"])
MAX_ARCHIVOS = 6
MAX_LINEAS_ARCHIVO = 450  # igual que tools/check_limits.py


def leer(ruta, maximo=None):
    p = ROOT / ruta
    if not p.is_file():
        return ""
    t = p.read_text(encoding="utf-8", errors="replace")
    return t if maximo is None else t[:maximo]


def ruta_valida(ruta, para_escribir=True):
    """Devuelve (ok, motivo). Rechaza rutas absolutas, con .., symlinks y fuera de la política."""
    if not isinstance(ruta, str) or not ruta or ruta.startswith("/") or "\\" in ruta or ".." in Path(ruta).parts:
        return False, f"ruta insegura: {ruta!r}"
    p = ROOT / ruta
    if p.is_symlink() or any(q.is_symlink() for q in p.parents if ROOT in q.parents):
        return False, f"enlace simbólico: {ruta}"
    if any(ruta == x or ruta.startswith(x) for x in PROHIBIDAS):
        return False, f"ruta prohibida: {ruta}"
    if not any(ruta.startswith(x) for x in PERMITIDAS):
        return False, f"fuera de las carpetas permitidas {PERMITIDAS}: {ruta}"
    if para_escribir and ruta.startswith("tests/") and p.exists():
        return False, f"no se modifican pruebas existentes (solo nuevas): {ruta}"
    return True, ""


def git(*args, check=True):
    r = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True)
    if check and r.returncode != 0:
        raise RuntimeError(f"git {' '.join(args)} falló: {r.stderr.strip()}")
    return r.stdout


def llamar_modelo(sistema, usuario, esquema, max_tokens=32000):
    """Una llamada a Fable 5.2 con salida JSON validada por esquema. Falla cerrado ante refusal o truncado."""
    import anthropic  # import tardío: el auditor determinista no lo necesita

    cliente = anthropic.Anthropic(api_key=os.environ.get("ANTHROPIC_API_KEY", "").strip())  # sin espacios ni saltos de línea pegados al copiar el secreto
    # Fable 5.2: el pensamiento siempre está activo (no se envía `thinking`), sin temperature ni tool_choice forzado.
    with cliente.messages.stream(
        model=MODELO,
        max_tokens=max_tokens,
        system=sistema,
        messages=[{"role": "user", "content": usuario}],
        output_config={"effort": ESFUERZO, "format": {"type": "json_schema", "schema": esquema}},
    ) as flujo:
        msg = flujo.get_final_message()
    if msg.stop_reason == "refusal":
        raise RuntimeError(f"el modelo se negó: {getattr(msg, 'stop_details', None)}")
    if msg.stop_reason == "max_tokens":
        raise RuntimeError("respuesta truncada por max_tokens")
    texto = "".join(b.text for b in msg.content if b.type == "text")
    return json.loads(texto)


PATRON_SECRETOS = re.compile(
    r"(sk-ant-[A-Za-z0-9_-]{10,}|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{30,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|"
    r"(api[_-]?key|secret|token|password)\s*[:=]\s*['\"][^'\"]{12,}['\"])", re.I)
# Sin emojis en la interfaz (CLAUDE.md §5)
PATRON_EMOJI = re.compile("[\U0001F300-\U0001FAFF☀-➿\U0001F000-\U0001F2FF]")
