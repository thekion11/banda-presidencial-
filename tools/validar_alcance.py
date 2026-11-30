"""Validación del alcance de la aprobación de las cartas (se importa desde validate_data.py)."""


def validar_alcance_aprobacion(cartas: list, nombre: str) -> None:
    """Alcance de la aprobación (docs/DISENO_APROBACION_ALCANCE.md): solo en efectos de aprobación, con valor válido, todo efecto de aprobación de las cartas editadas lo declara
    y sus tamaños caen en el rango de su alcance (nacional ±0,3..±1,5; regional ±0,8..±3). Las cartas reales (cartas_reales.json) no se validan aquí: sin alcance se comportan como siempre."""
    for c in cartas:
        for ef in c["efectos"]:
            ctx = f"{nombre} {c['id']}"
            if ef["ind"] != "aprobacion":
                if "alcance" in ef:
                    raise ValueError(f"{ctx}: «alcance» solo vale en efectos de aprobación")
                continue
            if ef.get("alcance") not in ("nacional", "regional"):
                raise ValueError(f"{ctx}: el efecto de aprobación debe declarar alcance «nacional» o «regional»")
            d = abs(float(ef["delta"]))
            lo, hi = (0.3, 1.5) if ef["alcance"] == "nacional" else (0.8, 3.0)
            if not lo - 1e-9 <= d <= hi + 1e-9:
                raise ValueError(f"{ctx}: delta {ef['delta']} fuera del rango de su alcance ({lo}..{hi})")
