"""Validación del catálogo de empresas del Estado (data/empresas_estado.json, V3-03). Lo usan tools/validate_data.py y tools/test_validate.py."""

CLAVES = ("id", "nombre", "sector", "control", "participacion_estado", "ministerio_relacionado", "ligada_a",
          "resultado_anual_ilustrativo", "dotacion", "fuente")


def validar(cat: dict, ids_fuentes: set, ministerios: set) -> None:
    """Claves obligatorias, ids únicos, control total/parcial con % coherente, ministerio y fuente existentes."""
    if not cat.get("cifras_ilustrativas") or "ilustrativ" not in cat.get("nota", "").lower():
        raise ValueError("empresas_estado.json: falta el rótulo de cifras ilustrativas")
    vistos = set()
    for e in cat["empresas"]:
        ctx = f"empresas_estado.json {e.get('id', '?')}"
        for k in CLAVES:
            if k not in e:
                raise ValueError(f"{ctx}: falta la clave '{k}'")
        if e["id"] in vistos:
            raise ValueError(f"{ctx}: id de empresa duplicado")
        vistos.add(e["id"])
        if e["control"] not in ("total", "parcial"):
            raise ValueError(f"{ctx}: control debe ser 'total' o 'parcial'")
        p = e["participacion_estado"]
        if not isinstance(p, (int, float)) or not 0 < p <= 100:
            raise ValueError(f"{ctx}: participacion_estado fuera de 0-100")
        if e["fuente"] not in ids_fuentes:
            raise ValueError(f"{ctx}: la fuente '{e['fuente']}' no existe en fuentes.json")
        if e["ministerio_relacionado"] not in ministerios:
            raise ValueError(f"{ctx}: ministerio desconocido '{e['ministerio_relacionado']}'")
        if not isinstance(e["resultado_anual_ilustrativo"], (int, float)) or abs(e["resultado_anual_ilustrativo"]) > 20:
            raise ValueError(f"{ctx}: resultado_anual_ilustrativo fuera de ±20 puntos")
        if not isinstance(e["dotacion"], int) or e["dotacion"] < 0:
            raise ValueError(f"{ctx}: dotacion inválida")
    print(f"[INFO] Empresas del Estado: {len(vistos)} en el catálogo")
