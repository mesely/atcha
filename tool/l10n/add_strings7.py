"""Add or update UI strings in all seven app languages at once.

Usage: python3 tool/l10n/add_strings7.py strings.json
strings.json: {"key": {"tr": "...", "en": "...", "es": "...", "pt": "...",
               "de": "...", "fr": "...", "uk": "...",
               "placeholders": {"name": "String", "count": "int"}}}

Turkish (the template) carries the placeholder metadata. pt is Brazilian
Portuguese (app_pt_BR.arb stays an empty override). Then: flutter gen-l10n.
"""
import collections
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
LANGS = ('tr', 'en', 'es', 'pt', 'de', 'fr', 'uk')
new = json.loads(pathlib.Path(sys.argv[1]).read_text())
for key, v in new.items():
    missing = [l for l in LANGS if not v.get(l)]
    if missing:
        sys.exit(f'{key}: missing {missing}')
for lang in LANGS:
    p = ROOT / f'lib/l10n/app_{lang}.arb'
    data = json.loads(p.read_text(), object_pairs_hook=collections.OrderedDict)
    for key, v in new.items():
        data[key] = v[lang]
        if lang == 'tr':
            if v.get('placeholders'):
                data['@' + key] = {'placeholders': {n: {'type': t} for n, t in v['placeholders'].items()}}
            else:
                data.pop('@' + key, None)
    p.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n')
print(f'{len(new)} strings written in {len(LANGS)} languages')
