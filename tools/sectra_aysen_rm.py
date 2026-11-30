#!/usr/bin/env python3
"""Completa data/sectra_planes.json con la Región de Aysén (7 proyectos de Coyhaique leídos de la página oficial de SECTRA) y la Región Metropolitana
(SECTRA no publica proyectos: se cargan los leídos en páginas oficiales de EFE y del MTT). Decisión del usuario del 30-nov-2026 («descongela sectra»;
D25: «la mayor cantidad posible»). Idempotente. Los montos en US$ o en pesos se convierten a UF con los tipos de cambio ilustrativos de leyes.json › sectra
(uf_en_usd, clp_por_usd) solo para dimensionar costos; la cifra original queda en la descripción. Uso: python3 tools/sectra_aysen_rm.py"""
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sectra_planes as sp  # noqa: E402

RAIZ = sp.ROOT
URL_AYSEN = "https://www.sectra.gob.cl/plan-y-proyecto/region-de-aysen-del-general-carlos-ibanez-del-campo/"
FECHA = "2026-11-30"


def numero_chileno(txt: str):
    """«359.081» son miles; «17.72» no tiene formato de miles ni coma decimal: ambiguo, se deja sin dato."""
    t = txt.strip()
    if re.fullmatch(r"\d{1,3}(\.\d{3})+", t):
        return float(t.replace(".", ""))
    if re.fullmatch(r"\d+,\d+", t):
        return float(t.replace(",", "."))
    return None


def proyectos_aysen():
    L = sp.lineas(sp.get(URL_AYSEN))
    res = []
    k = 0
    while k < len(L):
        if k + 1 < len(L) and L[k + 1] == sp.CAMPOS[0]:
            p = {"nombre": L[k]}
            k += 1
            clave = None
            while k < len(L) and not (k + 1 < len(L) and L[k + 1] == sp.CAMPOS[0]):
                if L[k] in sp.CAMPOS:
                    clave = L[k][:-1]
                    p[clave] = ""
                elif clave:
                    p[clave] = (p[clave] + " " + L[k]).strip()
                k += 1
            ini = p.get("Inversión", "")
            tir = p.get("TIR", "").replace("%", "")
            res.append({"nombre": p["nombre"], "inversion_uf": numero_chileno(ini), "tir_pct": numero_chileno(tir) if tir else None,
                        "mandante": p.get("Mandante", ""), "estado": p.get("Estado", ""),
                        "descripcion": p.get("Descripción", "") + (" (La página de SECTRA no indica la unidad de la inversión «%s»: no se usa como dato.)" % ini if numero_chileno(ini) is None else "")})
        else:
            k += 1
    return res


def proyectos_rm(uf_usd: float, clp_usd: float):
    def uf_de_usd(musd): return round(musd * 1.0e6 / uf_usd)
    return [
        {"nombre": "Tren Santiago–Batuco (obras superficiales y soterradas)", "inversion_uf": uf_de_usd(950.0), "tir_pct": None, "mandante": "EFE",
         "estado": "Ejecución (contrato del 25-ago-2025)", "descripcion": "Tren de cercanías Mapocho–Batuco; servicio parcial 2028 y total 2030. Cifra original: US$ 950 millones en total, US$ 470 millones el contrato de obras superficiales (EFE, 25-ago-2025). Convertido a UF con un tipo de cambio ilustrativo del juego."},
        {"nombre": "Tren Alameda–Melipilla", "inversion_uf": uf_de_usd(1877.0), "tir_pct": None, "mandante": "EFE",
         "estado": "Ejecución parcial (Melipilla–Lo Errázuriz); tramo a Estación Central en licitación", "descripcion": "Línea de cercanías de Estación Central a Melipilla. Cifra original: US$ 1.877 millones estimados (EFE, página del proyecto); servicio Talagante–Lo Errázuriz 2028 y Melipilla 2029. Convertido a UF con un tipo de cambio ilustrativo del juego."},
        {"nombre": "Señalización ferroviaria Batuco y Melipilla", "inversion_uf": 4450000.0, "tir_pct": None, "mandante": "EFE",
         "estado": "Adjudicado", "descripcion": "Sistema de señalización de las líneas Santiago–Batuco y Alameda–Melipilla. Cifra original: 4,45 millones de UF (EFE, ofertas abiertas el 27-jun-2025)."},
        {"nombre": "Reapertura del Eje Bandera (vía exclusiva de buses)", "inversion_uf": round(1249.0e6 / clp_usd * 1.0 / uf_usd), "tir_pct": None, "mandante": "MTT",
         "estado": "Reapertura anunciada, marcha blanca", "descripcion": "Vía exclusiva de buses y paseo semipeatonal de 1,6 km entre San Diego y Bandera, Santiago centro. Cifra original: $ 1.249 millones (MTT, 2-oct-2026; unidad inferida del signo $). Convertido a UF con tipos de cambio ilustrativos del juego."},
    ]


def main():
    ruta = RAIZ / "data" / "sectra_planes.json"
    d = json.loads(ruta.read_text(encoding="utf-8"))
    ley = json.loads((RAIZ / "data" / "leyes.json").read_text(encoding="utf-8"))["sectra"]
    for c in d["ciudades"]:
        if c["region_id"] == "aysen":
            c["proyectos"] = proyectos_aysen()
            c["plazo"] = c.get("plazo") or "Sin información"
            c["vacia"] = False
            c["nota"] = "Proyectos de Coyhaique leídos de la página oficial de SECTRA (30-nov-2026); sin unidad ni fecha de actualización en la página."
        elif c["region_id"] == "metropolitana":
            c["proyectos"] = proyectos_rm(float(ley["uf_en_usd"]), float(ley["clp_por_usd"]))
            c["plazo"] = c.get("plazo") or "Sin información"
            c["vacia"] = False
            c["nota"] = "SECTRA no publica proyectos para la Región Metropolitana: se cargan los leídos en páginas oficiales de EFE y del MTT (fuentes efe_proyectos_2026 y mtt_eje_bandera_2026)."
    d["fecha_corte"] = FECHA
    d["nota"] = "Datos de SECTRA (Programa de Vialidad y Transporte Urbano, MTT). La página de la Región Metropolitana no publica proyectos: se completó con EFE y MTT (ver nota de la ciudad). La Región de Aysén se completó el 30-nov-2026 con su página de SECTRA."
    ruta.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
    fu = RAIZ / "data" / "fuentes.json"
    f = json.loads(fu.read_text(encoding="utf-8"))
    ids = {x["id"] for x in f}
    nuevas = [{"id": "efe_proyectos_2026", "institucion": "Empresa de los Ferrocarriles del Estado (EFE)", "titulo": "Proyectos Santiago–Batuco, Alameda–Melipilla y señalización", "url": "https://www.efe.cl/proyectos/", "fecha_corte": FECHA, "vigencia_dias": 365, "es_ilustrativa": False},
              {"id": "mtt_eje_bandera_2026", "institucion": "Ministerio de Transportes y Telecomunicaciones (MTT)", "titulo": "Reapertura del Eje Bandera", "url": "https://mtt.gob.cl/", "fecha_corte": FECHA, "vigencia_dias": 365, "es_ilustrativa": False}]
    f += [x for x in nuevas if x["id"] not in ids]
    for x in f:
        if x["id"] == "sectra_planes":
            x["fecha_corte"] = FECHA
    fu.write_text(json.dumps(f, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("Aysén:", len([c for c in d["ciudades"] if c["region_id"] == "aysen"][0]["proyectos"]), "proyectos; RM:", len([c for c in d["ciudades"] if c["region_id"] == "metropolitana"][0]["proyectos"]))


if __name__ == "__main__":
    main()
