#!/usr/bin/env python3
"""Alcance nacional/regional de la aprobación de las cartas (docs/DISENO_APROBACION_ALCANCE.md; autorizado por el usuario el 30-nov-2026: «si, descongela»).

Edita data/cartas.json y data/cartas_curadas.json (cartas_reales.json no se regenera, D18). Para cada carta:
- Cada efecto {ind: "aprobacion"} de `efectos` recibe `alcance`: «regional» si la carta es un proyecto local (categorías locales y sin ley que tramitar, o con propuesta del Comité),
  «nacional» si es una reforma o ley, o de una categoría nacional. Los deltas se reescalan: nacionales x FACTOR_NACIONAL acotados a ±0,3..±2; regionales acotados a ±0,8..±3, y cada regional lleva además un efecto nacional del 75 % (buena prensa).
- Las cartas sin efecto de aprobación de política, hacienda, descentralización y oposición reciben uno pequeño con el signo de su tema.
Idempotente: un efecto que ya tiene `alcance` no se vuelve a tocar. No toca `diferido`, `riesgo` ni los efectos de obras (se aplican siempre a todo el país).
Uso: python3 tools/ajustar_aprobacion.py [--verificar]   (--verificar falla si algún archivo cambiaría)
"""
import json
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
ARCHIVOS = ["cartas.json", "cartas_curadas.json"]
CATEGORIAS_LOCALES = {"salud", "educacion", "vivienda", "obras", "transportes", "energia", "descentralizacion"}
FACTOR_NACIONAL = 1.0
COMPANERO_REGIONAL = 0.75  # un proyecto local también da algo de buena prensa nacional: efecto nacional = esta fracción del regional
NAC_MIN, NAC_MAX = 0.3, 2.0
REG_MIN, REG_MAX = 0.8, 3.0


def ind(carta, nombre):
    return sum(float(e["delta"]) for e in carta["efectos"] if e["ind"] == nombre)


def es_regional(carta):
    if carta["categoria"] == "descentralizacion":
        return True
    if carta["categoria"] not in CATEGORIAS_LOCALES:
        return False
    return carta["requisitos"].get("ley") is None or carta.get("abre_propuesta_comite") is not None


def acotar(valor, minimo, maximo):
    signo = -1.0 if valor < 0 else 1.0
    return round(signo * min(max(abs(valor), minimo), maximo), 2)


def efecto_nuevo(carta):
    """Efecto de aprobación para una carta que no tenía, según su tema; None si no corresponde."""
    cat = carta["categoria"]
    if cat == "politica":
        return {"ind": "aprobacion", "delta": 0.4 if ind(carta, "capital") + ind(carta, "cohesion") > 0 else -0.3, "alcance": "nacional"}
    if cat == "hacienda":
        return {"ind": "aprobacion", "delta": -0.6 if ind(carta, "fiscal") > 0 else 0.8, "alcance": "nacional"}  # ajuste fiscal cuesta apoyo; gastar lo da
    if cat == "descentralizacion":
        return {"ind": "aprobacion", "delta": 1.0, "alcance": "regional"}
    if cat == "oposicion":
        return {"ind": "aprobacion", "delta": 0.3 if ind(carta, "capital") > 0 else -0.3, "alcance": "nacional"}
    return None


def ajustar(carta):
    cambios = 0
    tiene = False
    compañeros = []
    for e in list(carta["efectos"]):
        if e["ind"] != "aprobacion":
            continue
        tiene = True
        if "alcance" in e:
            continue
        d = float(e["delta"])
        if es_regional(carta):
            e["alcance"] = "regional"
            e["delta"] = acotar(d, REG_MIN, REG_MAX)
            compañeros.append({"ind": "aprobacion", "delta": acotar(float(e["delta"]) * COMPANERO_REGIONAL, NAC_MIN, NAC_MAX), "alcance": "nacional"})
        else:
            e["alcance"] = "nacional"
            e["delta"] = acotar(d * FACTOR_NACIONAL, NAC_MIN, NAC_MAX)
        cambios += 1
    carta["efectos"].extend(compañeros)
    if not tiene:
        nuevo = efecto_nuevo(carta)
        if nuevo is not None:
            carta["efectos"].append(nuevo)
            cambios += 1
    return cambios


def main():
    verificar = "--verificar" in sys.argv
    pendiente = False
    for nombre in ARCHIVOS:
        ruta = RAIZ / "data" / nombre
        texto = ruta.read_text(encoding="utf-8")
        cartas = json.loads(texto)
        total = sum(ajustar(c) for c in cartas)
        nuevo = json.dumps(cartas, indent=2, ensure_ascii=False) + "\n"
        if nuevo != texto:
            pendiente = True
            if not verificar:
                ruta.write_text(nuevo, encoding="utf-8")
        print("%s: %d efectos ajustados%s" % (nombre, total, " (pendiente)" if verificar and nuevo != texto else ""))
    if verificar and pendiente:
        sys.exit(1)


if __name__ == "__main__":
    main()
