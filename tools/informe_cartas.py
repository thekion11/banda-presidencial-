#!/usr/bin/env python3
"""Informe de arte de cartas: cuántas cartas usan cada ilustración (`arte` o, si no lleva, la de su categoría), cuáles existen en
game/arte/cartas/ y cuáles faltan por producir, priorizadas por número de cartas. No crea imágenes.
Uso: python3 tools/informe_cartas.py [--md]   (--md imprime la lista priorizada en Markdown para docs/ESTADO_FASES.md)
     python3 tools/informe_cartas.py --costo3 [umbral]   utilidad por movimiento de las cartas de costo 3 (cartas.json + curadas),
     con los mismos pesos que el bot de Monte Carlo (tests/bots.gd); lista las que quedan bajo el umbral (por defecto 0,5)."""
import json
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
from cartas_arte import DESCRIPCIONES  # noqa: E402


# Pesos del bot de balance (tests/bots.gd, PESOS); deben mantenerse iguales.
PESOS = {"aprobacion": 1.0, "capital": 0.5, "cohesion": 0.4, "fiscal": 0.6, "riesgo_ejecucion": -0.5, "viviendas_anio": 0.0002}


def utilidad(c: dict) -> float:
    """Valor esperado por movimiento (PA) como lo calcula Bots._valor sin el estado: inmediato + p·riesgo + 0,8·diferido, ×0,8 si exige ley."""
    def suma(efs):
        return sum(PESOS.get(e["ind"], 0.0) * float(e["delta"]) for e in efs)
    v = suma(c["efectos"])
    if "riesgo" in c:
        v += float(c["riesgo"]["prob"]) * suma(c["riesgo"]["efectos"])
    if "diferido" in c:
        v += 0.8 * suma(c["diferido"]["efectos"])
    v /= float(c["costo_pa"])
    return v * (0.8 if c["requisitos"]["ley"] is not None else 1.0)


def informe_costo3(umbral: float) -> int:
    filas = []
    for nombre in ("cartas.json", "cartas_curadas.json"):
        for c in json.loads((ROOT / "data" / nombre).read_text(encoding="utf-8")):
            filas.append((utilidad(c), int(c["costo_pa"]), c["id"], nombre))
    for k in (1, 2, 3):
        vals = sorted(u for u, pa, _, _ in filas if pa == k)
        if vals:
            print(f"Costo {k}: {len(vals)} cartas; utilidad/PA mediana {vals[len(vals) // 2]:+.2f}")
    bajas = sorted(f for f in filas if f[1] == 3 and f[0] < umbral)
    print(f"\nCartas de costo 3 con utilidad/PA < {umbral:+.2f}: {len(bajas)}")
    for u, _, cid, nombre in bajas:
        print(f"  {u:+.2f}  {cid:45s} {nombre}")
    return 0


def main() -> int:
    if "--costo3" in sys.argv:
        i = sys.argv.index("--costo3")
        return informe_costo3(float(sys.argv[i + 1]) if len(sys.argv) > i + 1 else 0.5)
    cartas = json.loads((ROOT / "data" / "cartas.json").read_text(encoding="utf-8")) + json.loads((ROOT / "data" / "cartas_reales.json").read_text(encoding="utf-8"))
    carpeta = ROOT / "game" / "arte" / "cartas"
    existe = {p.stem for p in carpeta.glob("*.jpg")}
    especificas = Counter(c["arte"] for c in cartas if c.get("arte"))
    categorias = Counter(c["categoria"] for c in cartas if not c.get("arte") or c["arte"] not in existe)
    efectivo = Counter()
    for c in cartas:
        a = c.get("arte")
        efectivo[a if a in existe else c["categoria"]] += 1
    faltan = [(k, n) for k, n in especificas.most_common() if k not in existe]
    sin_cat = sorted(k for k in categorias if k not in existe)
    if "--md" in sys.argv:
        print("| Prioridad | Arte (`game/arte/cartas/<arte>.jpg`) | Cartas | Motivo |\n|---|---|---|---|")
        for i, (k, n) in enumerate(faltan, 1):
            print(f"| {i} | `{k}` | {n} | {DESCRIPCIONES.get(k, '')} |")
        return 0
    print(f"Cartas: {len(cartas)}; con arte específico: {sum(especificas.values())}; ilustraciones existentes: {len(existe)}")
    print("\nIlustración efectiva por carta (la específica si existe el archivo; si no, la de su categoría):")
    for k, n in efectivo.most_common():
        print(f"  {n:5d}  {k}{'' if k in existe else '   (FALTA el archivo)'}")
    print(f"\nArtes específicas definidas: {len(especificas)}; faltan por producir: {len(faltan)} ({sum(n for _, n in faltan)} cartas las usarían)")
    for i, (k, n) in enumerate(faltan, 1):
        print(f"  {i:2d}. {k:30s} {n:4d} cartas  — {DESCRIPCIONES.get(k, '')}")
    if sin_cat:
        print("\nATENCIÓN: categorías sin archivo:", ", ".join(sin_cat))
    return 1 if sin_cat else 0


if __name__ == "__main__":
    sys.exit(main())
