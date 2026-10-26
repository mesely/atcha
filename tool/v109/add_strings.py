#!/usr/bin/env python3
"""Adds new UI strings to every ARB file and regenerates the localizations.

usage: add_strings.py strings.json
  strings.json: {"key": {"tr": "...", "en": "...", "es": "...", "pt": "...",
                          "de": "...", "fr": "...", "uk": "..."}, ...}
Placeholders ({n}) are declared from the Turkish string. pt_BR copies pt.
"""
import json
import re
import subprocess
import sys
from collections import OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
L10N = ROOT / 'lib/l10n'
FILES = {'tr': 'app_tr.arb', 'en': 'app_en.arb', 'es': 'app_es.arb',
         'pt': 'app_pt.arb', 'pt_BR': 'app_pt_BR.arb', 'de': 'app_de.arb',
         'fr': 'app_fr.arb', 'uk': 'app_uk.arb'}

new = json.load(open(sys.argv[1]), object_pairs_hook=OrderedDict)
for lang, name in FILES.items():
    path = L10N / name
    data = json.loads(path.read_text(), object_pairs_hook=OrderedDict)
    for key, tr in new.items():
        src = tr.get('pt' if lang == 'pt_BR' else lang) or tr['en']
        data[key] = src
        ph = sorted(set(re.findall(r'\{(\w+)[,}]', tr['tr'])))
        if lang == 'tr' and ph:
            data['@' + key] = {'placeholders': {p: {'type': 'int' if p in ('n', 'count', 'answers', 'same', 'games', 'journeys', 'days') else 'String'} for p in ph}}
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n')
subprocess.run(['flutter', 'gen-l10n'], cwd=ROOT, check=True)
print('added', ', '.join(new))
