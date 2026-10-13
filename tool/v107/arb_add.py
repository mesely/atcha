#!/usr/bin/env python3
"""Adds (or updates) interface strings in all seven ARB files at once.

usage: arb_add.py keys.json

keys.json maps key → {"tr": …, "en": …, "es": …, "pt-BR": …, "de": …, "fr": …,
"uk": …, "placeholders": {"name": "String", "count": "int"}}. Every language
is required; placeholder metadata goes to the template (app_tr.arb). Then run
`flutter gen-l10n`.
"""
import json
import re
import sys
from collections import OrderedDict
from pathlib import Path

FILES = {'tr': 'app_tr.arb', 'en': 'app_en.arb', 'es': 'app_es.arb', 'pt-BR': 'app_pt.arb',
         'de': 'app_de.arb', 'fr': 'app_fr.arb', 'uk': 'app_uk.arb'}
DIR = Path(__file__).resolve().parents[2] / 'lib/l10n'

new = json.loads(Path(sys.argv[1]).read_text(), object_pairs_hook=OrderedDict)
problems = []
for key, v in new.items():
    if not re.fullmatch(r'[a-z][A-Za-z0-9]*', key):
        problems.append(f'{key}: not a camelCase key')
    names = set(v.get('placeholders', {}))
    for lang in FILES:
        text = v.get(lang)
        if not text:
            problems.append(f'{key}/{lang}: missing')
            continue
        used = set(re.findall(r'\{(\w+)[,}]', text))
        if used != names:
            problems.append(f'{key}/{lang}: placeholders {sorted(used)} != {sorted(names)}')
if problems:
    print('\n'.join(problems))
    sys.exit(1)

for lang, name in FILES.items():
    path = DIR / name
    arb = json.loads(path.read_text(), object_pairs_hook=OrderedDict)
    for key, v in new.items():
        arb[key] = v[lang]
        if lang == 'tr' and v.get('placeholders'):
            arb['@' + key] = {'placeholders': {n: {'type': t} for n, t in v['placeholders'].items()}}
    path.write_text(json.dumps(arb, ensure_ascii=False, indent=2) + '\n')
print(len(new), 'keys in', len(FILES), 'languages')
