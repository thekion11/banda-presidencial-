#!/usr/bin/env python3
"""Alcance nacional o regional de la aprobación en las cartas (decisión del usuario, 30-nov-2026; docs/DISENO_APROBACION_ALCANCE.md).
Idempotente: parte siempre de `delta_base` (guarda el delta original de cada efecto en tools/aprobacion_base.json la primera vez).
- Efecto de aprobación existente: `alcance` = regional si la carta es de una categoría local o tiene `obra`, nacional en el resto;
  nacional se acota a ±TOPE_NAC y regional se multiplica por ESC_REG y se acota a ±TOPE_REG.
- Cartas de política, hacienda, descentralización y oposición sin aprobación: se agrega un efecto nacional pequeño con signo acorde a su tema.
No toca cartas_reales.json (D18). Uso: python3 tools/ajustar_aprobacion.py [--simular]"""
import json
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
ARCHIVOS = ["cartas.json", "cartas_curadas.json"]
BASE = RAIZ / "tools" / "aprobacion_base.json"
LOCALES = {"obras", "vivienda", "transportes", "descentralizacion", "comite"}  # obras, subsidios y decisiones locales: regionales
MIXTAS = {"salud", "educacion", "energia", "medioambiente", "economia", "social"}  # nacionales (leyes, reformas) salvo que el título sea local
PALABRAS_LOCALES = ("hospital", "liceo", "escuela", "jardin", "jardín", "consultorio", "cesfam", "regional", "local", "ruta", "puente", "embalse", "camino", "barrio", "parque", "planta", "territorial", "comuna", "municip")
SIN_APROBACION = {"politica", "hacienda", "descentralizacion", "oposicion"}
TOPE_NAC, TOPE_REG, ESC_REG, MIN_NUEVO = 4.0, 7.0, 2.2, 0.3


def r1(x):
    return round(x * 10) / 10


def nuevo_efecto(carta):
    ef = {e["ind"]: float(e["delta"]) for e in carta["efectos"]}
    score = -0.2 * ef.get("fiscal", 0.0) + 0.15 * ef.get("capital", 0.0) + 0.1 * ef.get("cohesion", 0.0)
    d = max(-1.2, min(1.2, score))
    if abs(d) < MIN_NUEVO:
        d = MIN_NUEVO if d >= 0 else -MIN_NUEVO
    return {"ind": "aprobacion", "delta": r1(d), "alcance": "nacional", "campana": 0.0}


def main():
    base = json.loads(BASE.read_text(encoding="utf-8")) if BASE.exists() else {}
    cambios = 0
    nuevas = 0
    for nombre in ARCHIVOS:
        ruta = RAIZ / "data" / nombre
        cartas = json.loads(ruta.read_text(encoding="utf-8"))
        for c in cartas:
            titulo = c["titulo"].lower()
            local = c["categoria"] in LOCALES or "obra" in c or (c["categoria"] in MIXTAS and any(p in titulo for p in PALABRAS_LOCALES) and "nacional" not in titulo and "digital" not in titulo)
            ap = [e for e in c["efectos"] if e["ind"] == "aprobacion"]
            if ap:
                for i, e in enumerate(ap):
                    clave = f'{c["id"]}#{i}'
                    base.setdefault(clave, e["delta"])
                    d0 = float(base[clave])
                    e["campana"] = d0  # la campaña conserva el valor de siempre: el alcance y el tamaño nuevo solo rigen en el gobierno
                    if local:
                        e["alcance"], e["delta"] = "regional", r1(max(-TOPE_REG, min(TOPE_REG, d0 * ESC_REG)))
                    else:
                        e["alcance"], e["delta"] = "nacional", r1(max(-TOPE_NAC, min(TOPE_NAC, d0)))
                    cambios += 1
            elif c["categoria"] in SIN_APROBACION and c["categoria"] != "comite":
                c["efectos"].append(nuevo_efecto(c))
                nuevas += 1
        if "--simular" not in sys.argv:
            ruta.write_text(json.dumps(cartas, ensure_ascii=False, indent=2 if nombre == "cartas_curadas.json" else 2) + "\n", encoding="utf-8")
    if "--simular" not in sys.argv:
        BASE.write_text(json.dumps(base, ensure_ascii=False, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    print(f"{cambios} efectos de aprobación con alcance, {nuevas} cartas con efecto de aprobación nuevo")


if __name__ == "__main__":
    main()
