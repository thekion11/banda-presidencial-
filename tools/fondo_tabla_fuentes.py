#!/usr/bin/env python3
"""Tabla de fuentes oficiales para la postulación al Fondo Audiovisual (ítem 292): escribe docs/fondo/FUENTES_OFICIALES.md."""
import json
from collections import Counter
from pathlib import Path
RAIZ = Path(__file__).resolve().parents[1]
BT = chr(96)
f = json.loads((RAIZ / 'data' / 'fuentes.json').read_text(encoding='utf-8'))
reales = [x for x in f if not x.get('es_ilustrativa')]
ilu = [x for x in f if x.get('es_ilustrativa')]
c = Counter(x.get('institucion', '') for x in reales)
L = ['# Fuentes oficiales usadas por el juego (ítem 292)', '', 'Generado desde ' + BT + 'data/fuentes.json' + BT + ' con ' + BT + 'python3 tools/fondo_tabla_fuentes.py' + BT + '.',
     'Total de fuentes: %d · con datos reales: %d · rotuladas como ilustrativas: %d.' % (len(f), len(reales), len(ilu)), '', '## Instituciones con más fuentes reales', '', '| Institución | Fuentes |', '|---|---|']
for k, v in c.most_common(20):
    L.append('| %s | %d |' % (k, v))
L += ['', '## Detalle de fuentes reales', '', '| Id | Institución | Título | Corte | Enlace |', '|---|---|---|---|---|']
for x in sorted(reales, key=lambda x: (x.get('institucion', ''), x['id'])):
    L.append('| %s | %s | %s | %s | %s |' % (x['id'], x.get('institucion', ''), str(x.get('titulo', '')).replace('|', '/'), x.get('fecha_corte', ''), x.get('url', '')))
(RAIZ / 'docs' / 'fondo').mkdir(parents=True, exist_ok=True)
(RAIZ / 'docs' / 'fondo' / 'FUENTES_OFICIALES.md').write_text('\n'.join(L) + '\n', encoding='utf-8')
print('fuentes reales %d, ilustrativas %d' % (len(reales), len(ilu)))
