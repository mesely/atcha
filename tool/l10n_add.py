#!/usr/bin/env python3
"""Add or update UI strings in lib/l10n/app_tr.arb (template) and app_en.arb.

Usage:  python3 tool/l10n_add.py spec.json [--remove key1,key2]
Spec:   {"key": ["Türkçe {name}", "English {name}", {"name": "String"}]}
        Placeholders found in the Turkish text default to String.

Run from the repository root (or any worktree root). Then: flutter gen-l10n.
Turkish copy rule: never attach a suffix to a {placeholder} (vowel harmony).
"""
import fcntl, json, os, re, sys

root = os.path.join(os.getcwd(), 'lib', 'l10n')
lock = open(os.path.join(root, '.l10n.lock'), 'w')
fcntl.flock(lock, fcntl.LOCK_EX)
tr_path, en_path = os.path.join(root, 'app_tr.arb'), os.path.join(root, 'app_en.arb')
tr, en = json.load(open(tr_path)), json.load(open(en_path))
args = sys.argv[1:]
if '--remove' in args:
    i = args.index('--remove')
    for k in args[i + 1].split(','):
        for d in (tr, en):
            d.pop(k, None)
            d.pop('@' + k, None)
    args = args[:i] + args[i + 2:]
spec = json.load(open(args[0])) if args else {}
for key, entry in spec.items():
    t, e = entry[0], entry[1]
    ph = dict(entry[2]) if len(entry) > 2 else {}
    for n in re.findall(r'\{(\w+)[,}]', t):
        ph.setdefault(n, 'String')
    extra = set(re.findall(r'\{(\w+)[,}]', e)) - set(re.findall(r'\{(\w+)[,}]', t))
    if extra:
        sys.exit(f'{key}: English uses placeholders missing in Turkish: {extra}')
    tr[key] = t
    if ph:
        tr['@' + key] = {'placeholders': {n: {'type': ty} for n, ty in ph.items()}}
    else:
        tr.pop('@' + key, None)
    en[key] = e
for path, d in ((tr_path, tr), (en_path, en)):
    tmp = path + '.tmp'
    open(tmp, 'w').write(json.dumps(d, ensure_ascii=False, indent=2) + '\n')
    os.replace(tmp, path)
print(f'merged {len(spec)} keys')
