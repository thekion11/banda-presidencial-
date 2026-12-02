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
<<<<<<< HEAD
    orgs = {o["id"]: o for o in mundo["organismos"]}
    if len(orgs) != len(mundo["organismos"]):
        raise ValueError("mundo.json: organismos repetidos")
    for o in mundo["organismos"]:
        if o["fuente"] not in ids_fuentes:
            raise ValueError(f"mundo.json: la fuente {o['fuente']} del organismo {o['id']} no está en fuentes.json")
    for f in mundo["consejo"]["fuentes"]:
        if f not in ids_fuentes:
            raise ValueError(f"mundo.json: la fuente {f} del Consejo no está en fuentes.json")
    for iso in mundo["consejo"]["permanentes"]:
        if iso not in isos:
            raise ValueError(f"mundo.json: miembro permanente desconocido ({iso})")
    dip = leyes["diplomacia"]
    for c in dip["ingresos"]["candidatos"]:
        if c["id"] not in orgs or orgs[c["id"]]["estado_chile"] == "miembro":
            raise ValueError(f"leyes.json diplomacia: {c['id']} no es un organismo al que Chile pueda ingresar")
        for iso in list(c["paises_clave"]) + list(c["relaciones"].keys()):
            if iso not in isos or iso == "CHL":
                raise ValueError(f"leyes.json diplomacia: país desconocido en {c['id']} ({iso})")
    cs = dip["consejo"]
    if cs["votantes"] != len(isos):
        raise ValueError("leyes.json diplomacia: votantes debe ser el número de Estados Miembros de mundo.json")
    for bloque, lista in cs["bloques"].items():
        for iso in lista:
            if iso not in mundo["consejo"]["permanentes"]:
                raise ValueError(f"leyes.json diplomacia: el bloque {bloque} nombra a un país que no es miembro permanente ({iso})")
    for r in cs["resoluciones"]:
        if set(r["opciones"].keys()) != {"favor", "abstencion", "contra"}:
            raise ValueError(f"leyes.json diplomacia: la resolución {r['id']} debe tener favor, abstencion y contra")
        for o in r["opciones"].values():
            for b in o["bloques"]:
                if b not in cs["bloques"]:
                    raise ValueError(f"leyes.json diplomacia: bloque desconocido en la resolución {r['id']} ({b})")
    print(f"[INFO] Mundo: {len(isos)} países, {len(ids)} objetivos de visita, {len(orgs)} organismos")
=======
    print(f"[INFO] Mundo: {len(isos)} países, {len(ids)} objetivos de visita")
>>>>>>> origin/main
