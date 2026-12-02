"""Validación del catálogo del mundo (data/mundo.json) y de su configuración en data/leyes.json › mundo. Lo usa tools/validate_data.py."""


def validar(mundo: dict, ids_fuentes: set, leyes: dict, validar_schema) -> None:
    """Catálogo del mundo: 193 países con ISO único, Chile incluido, fuentes existentes; y la configuración de leyes.json apunta a países y grupos reales."""
    validar_schema("mundo.json", mundo)
    isos = [p["iso"] for p in mundo["paises"]]
    if len(set(isos)) != len(isos):
        raise ValueError("mundo.json: códigos ISO repetidos")
    if "CHL" not in isos:
        raise ValueError("mundo.json: falta Chile (CHL)")
    for f in mundo["fuentes"]:
        if f not in ids_fuentes:
            raise ValueError(f"mundo.json: la fuente {f} no está en fuentes.json")
    cfg = leyes["mundo"]
    grupos = {p["grupo_onu"] for p in mundo["paises"]}
    if set(cfg["relacion_base_grupo"].keys()) != grupos:
        raise ValueError("leyes.json mundo: relacion_base_grupo debe tener exactamente los grupos de mundo.json")
    for iso, v in cfg["relaciones_iniciales"].items():
        if iso not in isos or iso == "CHL":
            raise ValueError(f"leyes.json mundo: relaciones_iniciales nombra un país desconocido ({iso})")
        if not 0 <= v <= 100:
            raise ValueError(f"leyes.json mundo: relación inicial fuera de 0-100 ({iso})")
    ids = [o["id"] for o in cfg["visita"]["objetivos"]]
    if len(set(ids)) != len(ids):
        raise ValueError("leyes.json mundo: objetivos de visita repetidos")
    print(f"[INFO] Mundo: {len(isos)} países, {len(ids)} objetivos de visita")
