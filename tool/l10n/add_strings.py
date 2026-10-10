"""Append (or update) strings in lib/l10n/app_tr.arb and app_en.arb.
Usage: python3 tool/l10n/add_strings.py strings.json
strings.json: {"key": {"tr": "...", "en": "...", "placeholders": {"name": "String", "count": "int"}}}"""
import json, sys, pathlib, collections
ROOT = pathlib.Path(__file__).resolve().parents[2]
new = json.loads(pathlib.Path(sys.argv[1]).read_text())
for lang in ('tr', 'en'):
    p = ROOT / f'lib/l10n/app_{lang}.arb'
    data = json.loads(p.read_text(), object_pairs_hook=collections.OrderedDict)
    for key, v in new.items():
        data[key] = v[lang]
        if lang == 'tr' and v.get('placeholders'):
            data['@' + key] = {'placeholders': {n: {'type': t} for n, t in v['placeholders'].items()}}
    p.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n')
print(f'{len(new)} strings written')
