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
FRASES = {  # tres por cartera (titular, _b y _c): cada candidato tiene la suya; hablan del cargo en el juego, no de personas reales
    "min_interior": ["Duerme con el teléfono en la almohada.", "Sabe qué alcalde llama antes de que suene.", "Apaga incendios que todavía no empiezan."],
    "min_exteriores": ["Tiene más millas que discursos.", "Sonríe en cuatro idiomas.", "Lee los tratados hasta la letra chica."],
    "min_defensa": ["Pasa revista también al presupuesto.", "Habla poco y anota todo.", "Conoce la frontera kilómetro a kilómetro."],
    "min_hacienda": ["Dice que no antes de oír la pregunta.", "Cuenta cada peso dos veces.", "Sueña con planillas que cuadran."],
    "min_segegob": ["Tiene una cuña lista para cada día.", "Lee las encuestas antes del desayuno.", "Nunca deja un micrófono solo."],
    "min_economia": ["Pregunta por las pymes en cada reunión.", "Celebra cada décima de crecimiento.", "Odia los trámites tanto como tú."],
    "min_social": ["Revisa que la ayuda llegue a la puerta.", "Conoce las ferias mejor que los salones.", "Ordena las filas con paciencia."],
    "min_educacion": ["Todavía corrige con lápiz rojo.", "Sabe cuánto cuesta abrir una sala.", "Escucha a los profesores hasta el timbre."],
    "min_justicia": ["Lee los fallos completos.", "Cuenta las plazas de cada cárcel.", "No firma nada sin leerlo tres veces."],
    "min_trabajo": ["Se sienta entre sindicatos y empresas.", "Calcula pensiones de memoria.", "Cierra la mesa cuando todos están cansados."],
    "min_obras": ["Mide el éxito en kilómetros pavimentados.", "Visita las obras con casco propio.", "Prefiere la obra lenta a la obra mal hecha."],
    "min_salud": ["Se sabe las listas de espera de memoria.", "Recorre los hospitales sin avisar.", "Prefiere prevenir antes que inaugurar."],
    "min_vivienda": ["Cuenta las llaves que entrega.", "Quiere barrios, no solo casas.", "Camina los campamentos antes de opinar."],
    "min_agricultura": ["Mira el cielo antes que la agenda.", "Sabe cuánto vale la fruta en el puerto.", "Defiende el riego gota a gota."],
    "min_mineria": ["Sigue el precio del cobre cada mañana.", "Baja a la mina antes de hablar de ella.", "Pide el estudio antes que el titular."],
    "min_transportes": ["Llega a las reuniones en transporte público.", "Sabe a qué hora pasa cada recorrido.", "Piensa la ciudad a veinte años."],
    "min_bienes": ["Tiene el mapa del suelo fiscal en la cabeza.", "Recupera terrenos que nadie recordaba.", "Abre al público las playas cerradas."],
    "min_energia": ["Revisa la cuenta de la luz como todos.", "Apuesta por el sol y el viento.", "No deja que se apague una ciudad."],
    "min_ambiente": ["Lee cada estudio de impacto completo.", "Planta árboles y también plazos.", "Busca que la industria firme el acuerdo."],
    "min_segpres": ["Cuenta los votos antes de dormir.", "Sabe en qué comisión se traba cada ley.", "Maneja las urgencias con calendario en mano."],
    "min_deporte": ["Quiere una cancha en cada barrio.", "Celebra los goles y cuida el presupuesto.", "Ordena las federaciones sin pitar faltas."],
    "min_mujer": ["Pone los cuidados en cada tabla.", "Convoca primero y discute después.", "Avanza con acuerdos, paso a paso."],
    "min_cultura": ["Va al teatro también los lunes.", "Defiende el patrimonio con presupuesto en mano.", "Llena las salas y pide más fondos."],
    "min_ciencia": ["Pide la evidencia antes de la decisión.", "Explica lo difícil en palabras simples.", "Junta laboratorios con empresas."],
    "min_seguridad": ["Revisa las cifras de delitos cada mañana.", "Coordina a las policías sin levantar la voz.", "Prefiere prevenir antes que perseguir."],
}
ESTILO = {
    "tecnico": ("Prefiere los números a los discursos.", "Trabaja con datos y plazos, y cumple lo que promete en el papel."),
    "politico": ("Conoce los pasillos del Congreso.", "Viene de la política de partido: abre puertas y cobra favores."),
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
    sufijo = m["id"][len(m["ministerio"]):]  # "", "_b" o "_c"
    frase = FRASES[m["ministerio"]][{"": 0, "_b": 1, "_c": 2}[sufijo]]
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
