#!/usr/bin/env python3
"""Appends scratchpad/new_keys.json to app_tr.arb (template, with metadata)
and app_en.arb. Keys already present are updated in place."""
import json
from collections import OrderedDict
from pathlib import Path

S = Path(__file__).parent
new = json.loads((S / 'new_keys.json').read_text(), object_pairs_hook=OrderedDict)


def load(p):
    return json.loads(Path(p).read_text(), object_pairs_hook=OrderedDict)


tr = load('lib/l10n/app_tr.arb')
en = load('lib/l10n/app_en.arb')
for key, v in new.items():
    tr[key] = v['tr']
    en[key] = v['en']
    ph = v.get('placeholders') or {}
    if ph:
        tr['@' + key] = {'placeholders': {n: {'type': t} for n, t in ph.items()}}
    elif '@' + key in tr:
        del tr['@' + key]
for p, d in (('lib/l10n/app_tr.arb', tr), ('lib/l10n/app_en.arb', en)):
    Path(p).write_text(json.dumps(d, ensure_ascii=False, indent=2) + '\n')
print(len(new), 'keys merged')
