#!/usr/bin/env python3
"""Recorta Inter y Space Grotesk a los rangos Unicode que usa el juego (latín, griego, puntuación, flechas,
símbolos matemáticos y geométricos). Conserva los ejes variables (pesos) y todas las funciones tipográficas.

Las fuentes son OFL 1.1 sin «Reserved Font Name», así que el recorte está permitido con la misma licencia.

Uso (requiere fonttools: pip install fonttools):
    python3 tools/subset_fuentes.py ORIGEN_DIR   # ORIGEN_DIR con Inter.ttf y SpaceGrotesk.ttf originales
Comprueba además que ningún carácter de data/, game/ y sim/ que la fuente original tenía se pierda.
"""
import glob
import os
import subprocess
import sys

from fontTools.ttLib import TTFont

RANGOS = "U+0020-017F,U+0370-03FF,U+2000-206F,U+20A0-20CF,U+2100-214F,U+2190-21FF,U+2200-22FF,U+2300-23FF,U+25A0-25FF,U+2600-26FF,U+2700-27BF,U+FFFD"
FUENTES = ["Inter.ttf", "SpaceGrotesk.ttf"]
DESTINO = "game/fuentes"


def caracteres_usados() -> set:
    usados = set()
    for f in glob.glob("data/**/*.json", recursive=True) + glob.glob("game/**/*.gd", recursive=True) + glob.glob("sim/**/*.gd", recursive=True):
        with open(f, encoding="utf-8", errors="ignore") as h:
            usados |= set(h.read())
    return usados


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    origen = sys.argv[1]
    usados = caracteres_usados()
    fallos = 0
    for nombre in FUENTES:
        src = os.path.join(origen, nombre)
        dst = os.path.join(DESTINO, nombre)
        subprocess.run(["pyftsubset", src, "--unicodes=" + RANGOS, "--layout-features=*", "--name-IDs=*",
                        "--name-languages=*", "--notdef-outline", "--glyph-names", "--output-file=" + dst], check=True)
        antes = TTFont(src).getBestCmap()
        despues = TTFont(dst).getBestCmap()
        perdidos = sorted(c for c in usados if ord(c) in antes and ord(c) not in despues)
        print("%s: %d -> %d bytes; caracteres perdidos: %s" % (nombre, os.path.getsize(src), os.path.getsize(dst), perdidos or "ninguno"))
        fallos += len(perdidos)
    return 1 if fallos else 0


if __name__ == "__main__":
    sys.exit(main())
