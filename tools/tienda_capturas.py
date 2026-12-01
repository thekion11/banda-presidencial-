#!/usr/bin/env python3
"""Regenera las 8 capturas de teléfono de la ficha de Google Play (docs/tienda/) desde el juego real.

Play exige que las capturas muestren la app tal como es. Este script toma las imágenes que produce
tests/captura_comparar.gd a 780x1688 (el lienzo 390x844 al doble) y las deja como JPG con el nombre de la ficha.

Uso:
  xvfb-run -a -s "-screen 0 1000x1900x24" godot --path . --rendering-method gl_compatibility --resolution 780x1688 \
      -s tests/captura_comparar.gd -- /tmp/capturas_tienda
  python3 tools/tienda_capturas.py /tmp/capturas_tienda            # escribe docs/tienda/*.jpg
  python3 tools/tienda_capturas.py --verificar                     # solo revisa lo que hay en docs/tienda/
"""
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DESTINO = ROOT / "docs" / "tienda"
TAMANO = (780, 1688)  # el lienzo del juego (390x844) al doble; Play pide de 320 a 3840 px por lado
# nombre en la ficha -> estado de tests/captura_comparar.gd
CAPTURAS = {
    "01_menu": "v3_menu",
    "02_test_ideologico": "v4_test_brujula",
    "03_dia_de_gobierno": "v2_dia_movimientos",
    "04_votacion_senado": "cmp_votacion",
    "05_congreso_bicameral": "cmp_congreso",
    "06_comite_3d_santiago": "cmp_comite_3d",
    "07_mapa_urbano_metro": "cmp_urbano",
    "08_obra_en_5_fases": "cmp_hito",
}


def verificar() -> list[str]:
    """Devuelve la lista de problemas de las capturas de docs/tienda/ (vacía si todo está bien)."""
    problemas = []
    for nombre in CAPTURAS:
        ruta = DESTINO / f"{nombre}.jpg"
        if not ruta.exists():
            problemas.append(f"falta {ruta.name}")
            continue
        with Image.open(ruta) as im:
            if im.size != TAMANO:
                problemas.append(f"{ruta.name}: mide {im.size[0]}x{im.size[1]}, se esperaba {TAMANO[0]}x{TAMANO[1]}")
        if ruta.stat().st_size > 8 * 1024 * 1024:
            problemas.append(f"{ruta.name}: pesa más de 8 MB (límite de Play)")
    return problemas


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    if sys.argv[1] != "--verificar":
        origen = Path(sys.argv[1])
        faltan = [e for e in CAPTURAS.values() if not (origen / f"{e}.png").exists()]
        if faltan:
            print("ERROR: faltan capturas de origen: " + ", ".join(faltan))
            return 1
        for nombre, estado in CAPTURAS.items():
            with Image.open(origen / f"{estado}.png") as im:
                if im.size != TAMANO:
                    print(f"ERROR: {estado}.png mide {im.size[0]}x{im.size[1]}; corre el juego con --resolution {TAMANO[0]}x{TAMANO[1]}")
                    return 1
                im.convert("RGB").save(DESTINO / f"{nombre}.jpg", quality=90, optimize=True)
            print(f"{estado}.png -> docs/tienda/{nombre}.jpg")
    problemas = verificar()
    for p in problemas:
        print("ERROR: " + p)
    if not problemas:
        print(f"OK: {len(CAPTURAS)} capturas de tienda de {TAMANO[0]}x{TAMANO[1]}")
    return 1 if problemas else 0


if __name__ == "__main__":
    sys.exit(main())
