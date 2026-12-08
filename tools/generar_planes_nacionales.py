#!/usr/bin/env python3
"""Genera las cartas `pnac_*` de los planes nacionales aportados por el dueño (8-dic-2026) dentro de data/cartas_curadas.json.
Idempotente: reemplaza las cartas cuyo id empieza por `pnac_`. Registro: docs/DECISIONES.md §EI.
Documentos (data/fuentes.json): PNIM 2020-2050 (MOP), Política Nacional Ferroviaria (F. Figueroa, sin verificar), Plan Metropolitano
de Movilidad Santiago 2030 (MTT), Energía 2050 (Ministerio de Energía), Estrategia Climática de Largo Plazo (MMA) y PNDU (2014).
Las cifras de efecto son ilustrativas y siguen la escala de las cartas curadas parecidas; el proyecto, su región y su origen son los del documento."""
import json
from pathlib import Path

RUTA = Path(__file__).resolve().parent.parent / "data" / "cartas_curadas.json"
LS = "ley_simple"
CC = "mop_costanera_central"
PNIM, FFCC, PMMS, E2050, ECLP, PNDU = ("mop_pnim_2020_2050", "figueroa_politica_ffcc_2026", "mtt_pmms_2030_diagnostico",
                                       "minenergia_energia_2050", "mma_eclp_2021", "minvu_pndu_2014")
VERIFICADO = {CC: True, PNIM: True, FFCC: False, PMMS: True, E2050: True, ECLP: True, PNDU: True}


def ef(ind, d, region=None):
    if ind != "aprobacion":
        return {"ind": ind, "delta": d}
    if region:  # mismo criterio que las curadas de obras y transportes (§CA): alcance regional y la mitad larga en campaña
        return {"ind": ind, "delta": d, "alcance": "regional", "campana": round(d / 2.2, 1)}
    return {"ind": ind, "delta": d, "alcance": "nacional", "campana": d}


def carta(id_, cat, costo, titulo, fuente, region, efectos, sabor, anios, ley=None, camara=None, riesgo=None, diferido=None):
    c = {"id": "pnac_" + id_, "categoria": cat, "costo_pa": costo, "titulo": titulo,
         "efectos": [ef(i, d, region) for i, d in efectos],
         "requisitos": {"ley": ley, "quorum": ley}, "corrector": None, "abre_propuesta_comite": None,
         "fuente": "fuentes.json#" + fuente, "curada": True, "cifras_ilustrativas": True, "sabor": sabor,
         "disponibilidad": {"anio_desde": anios[0], "anio_hasta": anios[1], "evento": None, "fiscal_min": None, "meta": None},
         "meta": {"tipo": "plan_nacional", "verificado": VERIFICADO[fuente]}}
    if region:
        c["meta"]["region_id"] = region
    if camara:
        c["camara_origen"] = camara
    if riesgo:
        c["riesgo"] = {"prob": riesgo[0], "efectos": [{"ind": i, "delta": d} for i, d in riesgo[1]]}
    if diferido:
        c["diferido"] = {"semanas": diferido[0], "texto": diferido[1], "efectos": [{"ind": i, "delta": d} for i, d in diferido[2]]}
    return c


CARTAS = [
    # Plan Nacional de Infraestructura para la Movilidad 2020-2050 (MOP, Dirección de Planeamiento, nov-2020)
    carta("orbital_oriente", "obras", 3, "Orbital Oriente de Santiago", PNIM, "metropolitana",
          [("aprobacion", 2.2), ("fiscal", -3.5), ("riesgo_ejecucion", 1.5), ("capital", 1)],
          "Tramo g2 del PNIM: 69 km por la precordillera para que el tráfico de paso no cruce la ciudad.", (1, 3),
          riesgo=(0.35, [("aprobacion", -2), ("cohesion", -1)]),
          diferido=(52, "La orbital abre y el tráfico de paso deja las avenidas.", [("aprobacion", 3), ("fiscal", 1)])),
    carta("aeropuerto_macrozona_central", "obras", 3, "Nuevo aeropuerto de la Macrozona Central", PNIM, "metropolitana",
          [("aprobacion", 1.1), ("fiscal", -4), ("riesgo_ejecucion", 2), ("capital", 1)],
          "El PNIM calcula que el Arturo Merino Benítez, en Pudahuel, llega a su límite entre 2030 y 2040.", (1, 2),
          riesgo=(0.45, [("aprobacion", -2), ("fiscal", -2)]),
          diferido=(78, "El segundo aeropuerto recibe sus primeros vuelos.", [("aprobacion", 2.5), ("fiscal", 3)])),
    carta("ffcc_carga_san_antonio", "transportes", 3, "Corredor ferroviario de carga San Antonio–Santiago", PNIM, "valparaiso",
          [("aprobacion", 2.2), ("fiscal", -3.5), ("riesgo_ejecucion", 1), ("capital", 1)],
          "Prioridad de carga del PNIM, con un centro de intercambio modal cerca de Santiago.", (1, 3),
          riesgo=(0.3, [("fiscal", -2), ("cohesion", -1)]),
          diferido=(52, "Los contenedores suben al tren y bajan los camiones en la Ruta 78.", [("fiscal", 2.5), ("aprobacion", 1.5)])),
    carta("paso_cristo_redentor", "obras", 2, "Mejoramiento del Paso Cristo Redentor", PNIM, "valparaiso",
          [("aprobacion", 2.2), ("fiscal", -2), ("riesgo_ejecucion", 0.5), ("capital", 1)],
          "Los Andes–Cristo Redentor: menos filas de camiones cuando nieva en la cordillera.", (1, 4),
          diferido=(26, "El paso cierra menos días en invierno.", [("fiscal", 1), ("aprobacion", 1)])),
    carta("tunel_agua_negra", "obras", 3, "Túnel binacional de Agua Negra", PNIM, "coquimbo",
          [("aprobacion", 2.2), ("fiscal", -4), ("riesgo_ejecucion", 2), ("capital", 1)],
          "Iniciativa estratégica del PNIM con Argentina: depende de dos tesorerías y una cordillera.", (1, 2),
          riesgo=(0.45, [("fiscal", -2), ("capital", -1)]),
          diferido=(78, "El túnel conecta Coquimbo con San Juan todo el año.", [("aprobacion", 2.5), ("fiscal", 2)])),
    carta("tunel_las_lenas", "obras", 3, "Túnel binacional Las Leñas", PNIM, "ohiggins",
          [("aprobacion", 2.2), ("fiscal", -4), ("riesgo_ejecucion", 2), ("capital", 1)],
          "Segundo túnel estratégico del PNIM, al final de la ruta Alhué–Las Leñas.", (1, 2),
          riesgo=(0.5, [("fiscal", -2), ("capital", -1)]),
          diferido=(78, "O'Higgins gana su propio paso a Mendoza.", [("aprobacion", 2.5), ("fiscal", 2)])),
    carta("bypass_capitales", "obras", 2, "Estudios de bypass en las capitales regionales", PNIM, None,
          [("aprobacion", 1), ("fiscal", -1), ("riesgo_ejecucion", -0.5), ("capital", 1)],
          "El PNIM pide que cada capital regional estudie su bypass antes de que la ciudad ocupe el trazado.", (1, 3),
          diferido=(26, "Los trazados quedan protegidos en los planes reguladores.", [("aprobacion", 1.5)])),
    carta("circunvalacion_la_serena", "obras", 2, "Circunvalación La Serena–Coquimbo", PNIM, "coquimbo",
          [("aprobacion", 4.4), ("fiscal", -2.5), ("riesgo_ejecucion", 1)],
          "La Ruta 5 cruza la conurbación sin peaje: el PNIM propone sacarla del centro.", (1, 3),
          diferido=(30, "La avenida del Mar respira en verano.", [("aprobacion", 1.5)])),
    carta("orbital_valparaiso", "obras", 2, "Orbital de Valparaíso por La Pólvora", PNIM, "valparaiso",
          [("aprobacion", 2.2), ("fiscal", -2.5), ("cohesion", 1), ("riesgo_ejecucion", 1)],
          "Mejorar Las Palmas para que los camiones entren al puerto sin bajar al plan.", (1, 3),
          diferido=(30, "Menos camiones en la avenida España.", [("aprobacion", 2), ("fiscal", 0.5)])),
    carta("orbital_concepcion", "obras", 2, "Orbital del Gran Concepción", PNIM, "biobio",
          [("aprobacion", 4.4), ("fiscal", -2.5), ("riesgo_ejecucion", 1)],
          "Una de las tres orbitales metropolitanas del PNIM, junto a Santiago y Valparaíso.", (1, 3),
          riesgo=(0.3, [("aprobacion", -1.5)]),
          diferido=(36, "Talcahuano y San Pedro se conectan sin pasar por el centro.", [("aprobacion", 1.5)])),
    carta("circunvalacion_rancagua", "obras", 1, "Circunvalación norte de Rancagua", PNIM, "ohiggins",
          [("aprobacion", 2.2), ("fiscal", -1), ("riesgo_ejecucion", 0.5)],
          "Obra corta del PNIM que da continuidad a la ruta hacia Las Leñas.", (1, 4)),
    carta("tren_rancagua_chimbarongo", "transportes", 2, "Cercanías Rancagua–Chimbarongo", PNIM, "ohiggins",
          [("aprobacion", 4.4), ("fiscal", -2), ("cohesion", 1), ("riesgo_ejecucion", 1)],
          "Propuesta de EFE recogida en el PNIM: el tren de cercanías sigue al sur de Rancagua.", (1, 3),
          diferido=(30, "San Fernando y Chimbarongo quedan a un tren de Rancagua.", [("aprobacion", 2)])),
    carta("tren_teno_linares", "transportes", 2, "Cercanías Teno–Linares", PNIM, "maule",
          [("aprobacion", 4.4), ("fiscal", -2), ("riesgo_ejecucion", 1)],
          "Servicio de cercanías del Maule en la cartera ferroviaria del PNIM.", (1, 3),
          diferido=(30, "Curicó, Talca y Linares comparten horario de tren.", [("aprobacion", 2)])),
    carta("costanera_central", "obras", 3, "Autopista Costanera Central", CC, "metropolitana",
          [("aprobacion", 2.2), ("fiscal", -3.5), ("riesgo_ejecucion", 1.5), ("capital", 1)],
          "Unos 20 km por Isabel Riquelme, el Zanjón de la Aguada y avenida La Florida, con vía exclusiva para buses; postergada.", (1, 3),
          riesgo=(0.4, [("aprobacion", -2), ("cohesion", -1)]),
          diferido=(52, "La autopista abre y los buses del sur oriente ganan su corredor.", [("aprobacion", 3), ("fiscal", 1)])),
    # Política Nacional Ferroviaria de Chile (presentación de Fabián Figueroa, mayo de 2026; sin institución: sin verificar)
    carta("ley_ferrocarriles", "transportes", 2, "Nueva Ley General de Ferrocarriles", FFCC, None,
          [("capital", -1.5), ("riesgo_ejecucion", -1), ("cohesion", 1), ("aprobacion", 1)],
          "La ley vigente es de 1931; la propuesta pide cambiar el marco en un máximo de 3 años.", (1, 3), ley=LS, camara="camara",
          diferido=(26, "Los proyectos ferroviarios dejan de tramitarse caso a caso.", [("fiscal", 1), ("riesgo_ejecucion", -1)])),
    carta("autoridad_ferroviaria", "transportes", 2, "Autoridad Nacional Ferroviaria", FFCC, None,
          [("capital", -1), ("riesgo_ejecucion", -1.5), ("fiscal", -0.5)],
          "Un regulador para los trenes públicos y privados, con contratos de servicio y horarios publicados.", (1, 3), ley=LS, camara="senado"),
    carta("ministerio_movilidad", "politica", 3, "Ministerio de Movilidad, Infraestructura y Territorio", FFCC, None,
          [("capital", -3), ("cohesion", -2), ("riesgo_ejecucion", -1.5)],
          "Juntar la planificación de obras y transportes en una sola cartera: nadie suelta su repartición sin pelea.", (1, 2), ley=LS, camara="camara",
          riesgo=(0.4, [("cohesion", -2), ("capital", -1)]),
          diferido=(52, "Un solo plan para caminos, trenes y puertos.", [("riesgo_ejecucion", -2), ("fiscal", 1)])),
    carta("tren_santiago_concepcion", "transportes", 3, "Tren de pasajeros Santiago–Concepción", FFCC, "biobio",
          [("aprobacion", 2.2), ("fiscal", -4), ("riesgo_ejecucion", 2), ("capital", 1)],
          "Suspendido desde 2007; la prefactibilidad de 2016 dio una rentabilidad social de 16,5 %.", (1, 2),
          riesgo=(0.4, [("fiscal", -2), ("aprobacion", -2)]),
          diferido=(78, "El tren vuelve a llegar a Concepción.", [("aprobacion", 3), ("fiscal", 1)])),
    carta("estudio_alta_velocidad", "transportes", 1, "Estudio de tren rápido Valparaíso–Concepción", FFCC, None,
          [("fiscal", -0.5), ("capital", 1), ("aprobacion", 1)],
          "600 km donde vive el 75 % de la población: primero el estudio, después la promesa.", (1, 4)),
    carta("tren_antofagasta_calama", "transportes", 3, "Tren de pasajeros Antofagasta–Calama", FFCC, "antofagasta",
          [("aprobacion", 4.4), ("fiscal", -3.5), ("riesgo_ejecucion", 1.5), ("capital", 0.5)],
          "Idea con posible cofinanciamiento privado en el norte; la vía ya existe para la carga.", (1, 2),
          riesgo=(0.4, [("fiscal", -2), ("aprobacion", -1)]),
          diferido=(52, "Los turnos mineros viajan en tren.", [("aprobacion", 2)])),
    carta("ascensores_valparaiso", "transportes", 1, "Ascensores de Valparaíso como transporte público", FFCC, "valparaiso",
          [("aprobacion", 4.4), ("fiscal", -1), ("cohesion", 1)],
          "Funiculares tratados como atracción turística cuando son parte del transporte de los cerros.", (1, 4)),
    # Plan Metropolitano de Movilidad Santiago 2030 (MTT, taller de diagnóstico, dic-2020)
    carta("plan_movilidad_santiago", "transportes", 1, "Plan Metropolitano de Movilidad Santiago 2030", PMMS, "metropolitana",
          [("capital", 1), ("cohesion", 1), ("riesgo_ejecucion", -1), ("aprobacion", 1.1)],
          "Mesa de MTT, Minvu, MOP, Dipres, EFE, Metro y el gobierno regional para una sola cartera.", (1, 2)),
    carta("zonas_calmas", "transportes", 1, "Zonas calmas y áreas peatonales prioritarias", PMMS, "metropolitana",
          [("aprobacion", 2.2), ("fiscal", -0.5), ("capital", -0.5), ("cohesion", 1)],
          "Medida de gestión del plan: calles a 30 km/h y prioridad al peatón cerca de estaciones.", (1, 4)),
    # Energía 2050: Política Energética de Chile (Ministerio de Energía)
    carta("meta_renovable", "energia", 2, "Meta de 60 % de electricidad renovable al 2035", E2050, None,
          [("capital", -1), ("cohesion", 1.5), ("aprobacion", 1), ("riesgo_ejecucion", 0.5)],
          "Energía 2050 fija 60 % al 2035 y al menos 70 % al 2050.", (1, 3),
          diferido=(52, "Las licitaciones bajan el precio de la energía.", [("fiscal", 1.5), ("aprobacion", 1)])),
    carta("interconexion_vecinos", "energia", 2, "Interconexión eléctrica con países vecinos", E2050, None,
          [("fiscal", -2), ("capital", 1), ("riesgo_ejecucion", 1), ("aprobacion", 0.5)],
          "Energía 2050 aspira a interconectar el sistema con los países de la región al 2035.", (1, 3),
          riesgo=(0.3, [("capital", -1), ("aprobacion", -1)]),
          diferido=(52, "Chile exporta excedente solar en las horas de sol.", [("fiscal", 2), ("riesgo_ejecucion", -1)])),
    # Estrategia Climática de Largo Plazo (MMA, 2021)
    carta("presupuestos_carbono", "medioambiente", 2, "Presupuestos de carbono por sector", ECLP, None,
          [("capital", -1.5), ("cohesion", 1.5), ("fiscal", -0.5), ("aprobacion", 0.5)],
          "La estrategia reparte un presupuesto de 1.100 millones de toneladas para 2020-2030.", (1, 3),
          diferido=(26, "Cada ministerio rinde cuentas de sus emisiones.", [("aprobacion", 1), ("riesgo_ejecucion", -0.5)])),
    carta("planes_adaptacion", "medioambiente", 1, "Planes regionales de adaptación al clima", ECLP, None,
          [("cohesion", 1), ("fiscal", -0.5), ("riesgo_ejecucion", -0.5), ("aprobacion", 1)],
          "Sequía, marejadas e incendios: cada región prepara su propio plan.", (1, 4)),
    # Política Nacional de Desarrollo Urbano (2014)
    carta("zonas_interes_social", "vivienda", 2, "Zonas de interés social en los planes reguladores", PNDU, None,
          [("aprobacion", 2.2), ("viviendas_anio", 3000), ("capital", -1), ("cohesion", 1)],
          "Objetivo 1.5 de la PNDU: suelo reservado para vivienda social dentro de la ciudad.", (1, 3), ley=LS, camara="camara",
          riesgo=(0.3, [("capital", -1), ("aprobacion", -1)])),
    carta("captura_plusvalias", "vivienda", 2, "Captura de plusvalías de la inversión pública", PNDU, None,
          [("fiscal", 1.5), ("capital", -1.5), ("aprobacion", -1.1), ("cohesion", 1)],
          "Si el metro sube el valor del terreno, una parte vuelve a la ciudad.", (1, 3), ley=LS, camara="senado",
          diferido=(26, "Lo recaudado financia vivienda y espacio público.", [("viviendas_anio", 2000), ("aprobacion", 1)])),
    carta("planificacion_integrada", "descentralizacion", 2, "Sistema integrado de planificación urbana y territorial", PNDU, None,
          [("capital", -1.5), ("riesgo_ejecucion", -1), ("cohesion", 1.5), ("aprobacion", 1)],
          "Eje 5 de la PNDU: planes de ciudad, transporte e inversión que se conversan entre sí.", (1, 3), ley=LS, camara="camara"),
]

# Las vialidades regionales llevan aprobación regional; las políticas sin región, nacional.
for _c in CARTAS:
    if _c.get("meta", {}).get("region_id") is None:
        for _e in _c["efectos"]:
            if _e["ind"] == "aprobacion":
                _e["alcance"], _e["campana"] = "nacional", _e["delta"]


def main():
    cartas = json.loads(RUTA.read_text(encoding="utf-8"))
    cartas = [c for c in cartas if not c["id"].startswith("pnac_")] + CARTAS
    RUTA.write_text(json.dumps(cartas, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{len(CARTAS)} cartas pnac_* en {RUTA.name} (total {len(cartas)})")


if __name__ == "__main__":
    main()
