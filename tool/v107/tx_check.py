#!/usr/bin/env python3
"""Validates translation batch files: tx/<lang>_<NN>.json against app_tr.arb."""
import glob
import json
import re
import sys

TR = json.load(open('lib/l10n/app_tr.arb'))
EN = json.load(open('lib/l10n/app_en.arb'))


def placeholders(key):
    meta = TR.get('@' + key, {})
    return set((meta.get('placeholders') or {}).keys())


def top_level_args(msg):
    """Names used as {name} or {name, plural|select, ...}."""
    out = set()
    for m in re.finditer(r'\{\s*([A-Za-z_]\w*)\s*(?:[,}])', msg):
        before = msg[:m.start()].rstrip()
        # A plural/select branch body ("=0{Hoy}", "other{...}") is text.
        if re.search(r'(=\d+|\b(?:zero|one|two|few|many|other))$', before):
            continue
        # A select branch key sits right against its brace: key{...}.
        if m.start() > 0 and re.match(r'\w', msg[m.start() - 1]):
            continue
        out.add(m.group(1))
    return out


def balanced(msg):
    depth = 0
    for c in msg:
        if c == '{':
            depth += 1
        elif c == '}':
            depth -= 1
            if depth < 0:
                return False
    return depth == 0


def plural_forms(msg):
    out = []
    for m in re.finditer(r'\{\s*(\w+)\s*,\s*plural\s*,', msg):
        i, depth, forms = m.end(), 1, []
        while i < len(msg) and depth:
            seg = re.match(r'\s*(=\d+|zero|one|two|few|many|other)\s*\{', msg[i:])
            if seg and depth == 1:
                forms.append(seg.group(1))
                i += seg.end()
                d = 1
                while d:
                    if msg[i] == '{':
                        d += 1
                    elif msg[i] == '}':
                        d -= 1
                    i += 1
                continue
            if msg[i] == '}':
                depth -= 1
            i += 1
        out.append((m.group(1), forms))
    return out


bad = 0
files = sorted(glob.glob(sys.argv[1] if len(sys.argv) > 1 else 'tx/*.json'))
for f in files:
    lang = f.split('/')[-1].split('_')[0]
    data = json.load(open(f))
    for k, v in data.items():
        if k not in TR:
            print(f'{f}: unknown key {k}')
            bad += 1
            continue
        if not balanced(v):
            print(f'{f}: {k}: unbalanced braces')
            bad += 1
        allowed = placeholders(k)
        used = top_level_args(v) - {'other', 'one', 'few', 'many', 'zero', 'two'}
        if used - allowed:
            print(f'{f}: {k}: unknown placeholders {used - allowed}')
            bad += 1
        en_used = top_level_args(EN[k]) & allowed
        missing = en_used - used
        # A placeholder only present for Turkish grammar may be dropped.
        if missing and not all(re.search(r'(Dative|Accusative|Genitive|Comitative|With)$', m) for m in missing):
            print(f'{f}: {k}: drops {missing}')
            bad += 1
        for name, forms in plural_forms(v):
            if 'other' not in forms:
                print(f'{f}: {k}: plural {name} has no other')
                bad += 1
            if lang == 'uk' and not {'one', 'few', 'many'} <= set(forms):
                print(f'{f}: {k}: Ukrainian plural {name} needs one/few/many ({forms})')
                bad += 1
        if lang != 'en' and v.strip() == EN[k].strip() and re.search(r'[a-z]{4,}', v) and len(v) > 12:
            print(f'{f}: {k}: identical to English: {v[:60]}')
print('problems:', bad)
sys.exit(1 if bad else 0)
