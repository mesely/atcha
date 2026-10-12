#!/usr/bin/env python3
"""Moves inline `_t(ctx, 'tr', 'en')` and `en ? 'en' : 'tr'` strings into ARB.

usage: l10n_extract.py <prefix> <file.dart> [--apply]
Writes/merges keys into scratchpad/new_keys.json; with --apply rewrites the file.
"""
import json
import re
import sys
from pathlib import Path

S = Path(__file__).parent
KEYS = S / 'new_keys.json'
prefix, path = sys.argv[1], Path(sys.argv[2])
apply = '--apply' in sys.argv
src = path.read_text()
store = json.loads(KEYS.read_text()) if KEYS.exists() else {}
existing_tr = json.loads(Path('lib/l10n/app_tr.arb').read_text())

IDENT = re.compile(r'[A-Za-z_][A-Za-z0-9_]*')


def read_literal(s, i):
    """Dart string literal at s[i] (' or "); returns (parts, end) where parts
    is a list of ('text', str) / ('expr', str)."""
    q = s[i]
    assert q in "'\""
    i += 1
    parts, buf = [], []
    while True:
        c = s[i]
        if c == '\\':
            nxt = s[i + 1]
            buf.append({'n': '\n', 't': '\t'}.get(nxt, nxt))
            i += 2
            continue
        if c == q:
            break
        if c == '$':
            if s[i + 1] == '{':
                depth, j = 1, i + 2
                while depth:
                    if s[j] == '{':
                        depth += 1
                    elif s[j] == '}':
                        depth -= 1
                    elif s[j] in "'\"":
                        _, j = read_literal(s, j)
                        continue
                    j += 1
                if buf:
                    parts.append(('text', ''.join(buf)))
                    buf = []
                parts.append(('expr', s[i + 2:j - 1]))
                i = j
                continue
            m = IDENT.match(s, i + 1)
            if buf:
                parts.append(('text', ''.join(buf)))
                buf = []
            parts.append(('expr', m.group(0)))
            i = m.end()
            continue
        buf.append(c)
        i += 1
    if buf:
        parts.append(('text', ''.join(buf)))
    return parts, i + 1


def read_group(s, i):
    """One or more adjacent literals."""
    parts = []
    while True:
        while s[i] in ' \n\t':
            i += 1
        if s[i] not in "'\"":
            break
        p, i = read_literal(s, i)
        parts += p
    return parts, i


def ph_name(expr, used):
    e = expr.strip()
    m = re.fullmatch(r'([A-Za-z_][\w]*)(\.[A-Za-z_]\w*)*!?', e)
    if m:
        base = e.rstrip('!').split('.')[-1]
        if base in ('length',):
            base = 'count'
    else:
        base = 'value'
    name, n = base, 2
    while name in used and used[name] != e:
        name = f'{base}{n}'
        n += 1
    used[name] = e
    return name


def to_icu(parts, used):
    out = []
    for kind, v in parts:
        if kind == 'text':
            out.append(v.replace('{', "'{'").replace('}', "'}'"))
        else:
            out.append('{' + ph_name(v, used) + '}')
    return ''.join(out)


def key_for(en_text):
    words = re.findall(r"[A-Za-z]+", re.sub(r'\{[^}]*\}', '', en_text))
    words = [w for w in words if w.lower() not in ('the', 'a', 'an', 'to', 'of', 'and', 'is', 'your', 'you')][:4] or ['text']
    base = prefix + ''.join(w[:1].upper() + w[1:].lower() for w in words)
    name, n = base, 2
    while (name in store and store[name]['en'] != en_text) or name in existing_tr:
        if name in store and store[name]['en'] == en_text:
            break
        name = f'{base}{n}'
        n += 1
    return name


replacements = []  # (start, end, text)


def emit(start, end, ctx, tr_parts, en_parts):
    used = {}
    en = to_icu(en_parts, used)
    tr = to_icu(tr_parts, used)
    key = key_for(en)
    store[key] = {'tr': tr, 'en': en, 'placeholders': {k: v for k, v in used.items()}, 'file': str(path)}
    args = ', '.join(used[k] if IDENT.fullmatch(used[k]) else used[k] for k in used)
    call = f'{ctx}.l10n.{key}' + (f'({", ".join(_arg(used[k]) for k in used)})' if used else '')
    replacements.append((start, end, call))


def _arg(expr):
    e = expr.strip()
    return e if IDENT.fullmatch(e) else e


# Form A: _t(ctx, 'tr', 'en')
for m in re.finditer(r'\b(?:_t|wt)\(\s*([A-Za-z_]\w*)\s*,', src):
    i = m.end()
    try:
        tr, i = read_group(src, i)
        while src[i] in ' \n\t':
            i += 1
        assert src[i] == ','
        en, i = read_group(src, i + 1)
        while src[i] in ' \n\t,':
            i += 1
        assert src[i] == ')'
    except (AssertionError, IndexError):
        print('skip _t at', src[:m.start()].count('\n') + 1)
        continue
    emit(m.start(), i + 1, m.group(1), tr, en)

# Form B: en ? 'en' : 'tr'  (context from the nearest `final en = Localizations.localeOf(X)`)
for m in re.finditer(r'\b(en|english)\s*\?\s*(?=[\'"])', src):
    try:
        en, i = read_group(src, m.end())
        while src[i] in ' \n\t':
            i += 1
        assert src[i] == ':'
        tr, i = read_group(src, i + 1)
        assert tr
    except (AssertionError, IndexError):
        print('skip ternary at', src[:m.start()].count('\n') + 1)
        continue
    before = src[:m.start()]
    ctxm = list(re.finditer(r'Localizations\.localeOf\((\w+)\)', before))
    if not ctxm:
        print('no context for ternary at', before.count('\n') + 1)
        continue
    emit(m.start(), i, ctxm[-1].group(1), tr, en)

# Form C: tr ? 'tr' : 'en'
for m in re.finditer(r'\btr\s*\?\s*(?=[\'"])', src):
    try:
        tr, i = read_group(src, m.end())
        while src[i] in ' \n\t':
            i += 1
        assert src[i] == ':'
        en, i = read_group(src, i + 1)
        assert en
    except (AssertionError, IndexError):
        print('skip tr-ternary at', src[:m.start()].count('\n') + 1)
        continue
    ctxm = list(re.finditer(r'Localizations\.localeOf\((\w+)\)', src[:m.start()]))
    if not ctxm:
        print('no context for tr-ternary at', src[:m.start()].count('\n') + 1)
        continue
    emit(m.start(), i, ctxm[-1].group(1), tr, en)

# Form D: Localizations.localeOf(c).languageCode == 'en' ? 'en' : 'tr'
for m in re.finditer(r"Localizations\.localeOf\((\w+)\)\.languageCode\s*==\s*'en'\s*\?\s*(?=['\"])", src):
    try:
        en, i = read_group(src, m.end())
        while src[i] in ' \n\t':
            i += 1
        assert src[i] == ':'
        tr, i = read_group(src, i + 1)
        assert tr
    except (AssertionError, IndexError):
        print('skip D at', src[:m.start()].count('\n') + 1)
        continue
    emit(m.start(), i, m.group(1), tr, en)

replacements.sort()
# drop overlaps (a _t inside a ternary etc.)
clean, last = [], -1
for r in replacements:
    if r[0] >= last:
        clean.append(r)
        last = r[1]
print(f'{len(clean)} strings in {path}')
for st, en_, call in clean:
    line = src[:st].count('\n') + 1
    print(f'  L{line}: {call}')
KEYS.write_text(json.dumps(store, ensure_ascii=False, indent=1))
if apply:
    out = src
    for st, en_, call in reversed(clean):
        out = out[:st] + call + out[en_:]
    if "l10n" in out and "context.l10n" not in src and 'design.dart' not in out:
        print('  NOTE: check l10n import')
    path.write_text(out)
