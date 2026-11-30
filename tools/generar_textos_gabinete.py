#!/usr/bin/env python3
"""Rellena `frase` y `bio` de los 75 candidatos de data/ministros.json (D22, decisión del usuario del 30-nov-2026).
Idempotente. Los textos describen el ESTILO DE GOBERNAR del personaje en el juego (se derivan de su cartera, estilo y perfil); no atribuyen
citas, hechos biográficos ni opiniones a personas reales, aunque el alias haga un guiño. Uso: python3 tools/generar_textos_gabinete.py [--simular]"""
import json
import sys
from pathlib import Path

RUTA = Path(__file__).resolve().parent.parent / "data" / "ministros.json"

FOCO = {
    "min_interior": "Su desvelo es el orden público y la relación con regiones y municipios",
    "min_exteriores": "Mira el mundo: tratados, vecinos y la imagen del país afuera",
    "min_defensa": "Lleva las Fuerzas Armadas, la frontera y los presupuestos de equipamiento",
    "min_hacienda": "Cuida la caja fiscal y negocia cada peso con el Congreso",
    "min_segegob": "Vive de la conversación pública: vocería, encuestas y el relato del gobierno",
    "min_economia": "Se ocupa de las pymes, el crecimiento y el empleo formal",
    "min_social": "Atiende a las familias vulnerables y revisa que los beneficios lleguen",
    "min_educacion": "Se juega en las salas de clases, la gratuidad y la calidad",
    "min_justicia": "Pelea por cárceles, tribunales y derechos humanos",
    "min_trabajo": "Habla con sindicatos, empresarios y con quienes esperan su pensión",
    "min_obras": "Piensa en hormigón: carreteras, embalses y concesiones",
    "min_salud": "Ve las listas de espera, los hospitales y los consultorios",
    "min_vivienda": "Mide su gestión en viviendas entregadas y barrios recuperados",
    "min_agricultura": "Se mueve entre el campo, el riego y el precio de la fruta",
    "min_mineria": "Sabe que el cobre y el litio pagan buena parte de la fiesta",
    "min_transportes": "Se juega el día a día: metro, buses, trenes y la conectividad",
    "min_bienes": "Administra el territorio fiscal, los terrenos ociosos y las costas",
    "min_energia": "Vigila los precios de la luz, las renovables y el abastecimiento",
    "min_ambiente": "Equilibra la protección de la naturaleza con los proyectos de inversión",
    "min_segpres": "Es el motor legislativo: calendario, urgencias y votos en el Congreso",
    "min_deporte": "Reparte canchas y alegrías: el deporte formativo y los eventos",
    "min_mujer": "Empuja la agenda de igualdad, cuidados y violencia de género",
    "min_cultura": "Defiende el patrimonio, las artes y las industrias creativas",
    "min_ciencia": "Apuesta a la investigación, los datos y la innovación aplicada",
    "min_seguridad": "Enfrenta el crimen organizado, las policías y el miedo en las calles",
}
ESTILO = {
    "tecnico": ("Prefiere los números a los discursos.", "Trabaja con datos y plazos, y cumple lo que promete en el papel."),
    "politico": ("Conoce los pasillos del Congreso.", "Es hombre o mujer de partido: abre puertas y cobra favores."),
    "comunicador": ("Gana la conversación pública.", "Es buen vocero: convierte una medida difícil en una historia que se entiende."),
    "negociador": ("Baja la tensión antes de que explote.", "Es hábil para el acuerdo: sienta a todos a la mesa y cierra trato."),
}
ECO = [(-0.34, "se inclina por un Estado más presente"), (0.34, "busca un punto medio entre Estado y mercado"), (9, "confía más en el mercado y la inversión")]
INST = [(-0.34, "y le gusta romper moldes"), (0.34, "y es pragmático con las reglas"), (9, "y respeta las instituciones al pie de la letra")]


def tramo(v, tabla):
    for tope, txt in tabla:
        if v <= tope:
            return txt
    return tabla[-1][1]


def textos(m):
    est = ESTILO.get(m["estilo"], ESTILO["tecnico"])
    frase = est[0]
    ideo = f'{tramo(m["perfil"]["eco"], ECO)} {tramo(m["perfil"]["inst"], INST)}'
    bio = f'{FOCO[m["ministerio"]]}. {ideo[0].upper()}{ideo[1:]}.'
    return frase, bio


def main():
    datos = json.loads(RUTA.read_text(encoding="utf-8"))
    for m in datos:
        m["frase"], m["bio"] = textos(m)
    if "--simular" in sys.argv:
        for m in datos[:4]:
            print(m["alias"], "|", m["frase"], "|", m["bio"], len(m["bio"]))
        print("max bio", max(len(m["bio"]) for m in datos), "max frase", max(len(m["frase"]) for m in datos))
        return
    RUTA.write_text(json.dumps(datos, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{len(datos)} candidatos con frase y bio")


if __name__ == "__main__":
    main()
