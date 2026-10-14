#!/usr/bin/env python3
"""Automatic audit of the live question catalogue (7 languages).

usage: audit_content.py catalog.json [--json out.json]
catalog.json = rows of questions: id, pack_id, gt, format, prompt, options,
scale_labels, tone, risk, locales, depth, prompt_other (exported read-only).
Reports per pack: near-duplicates, missing translations (a language with a
prompt but not all option labels), placeholder leftovers, option count and
length faults, tone/risk inconsistencies, untranslated copies.
"""
import json, re, sys, collections, difflib

rows = json.load(open(sys.argv[1]))
LANGS = ['tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk']
FLIRTY_PACKS = {'flortoz'}
issues = collections.defaultdict(list)   # pack -> [(kind, id, detail)]

def add(q, kind, detail):
    issues[q['pack_id']].append((kind, q['id'], detail))

def norm(s):
    s = s.lower()
    s = re.sub(r'[^\w\s]', ' ', s, flags=re.U)
    return re.sub(r'\s+', ' ', s).strip()

PLACEHOLDER = re.compile(r'(\{\{|\}\}|\{[a-z_]+\}|%s|%d|\bXXX\b|\bFIXME\b|lorem|\[\[|\]\]|<[a-z/]+>|\?\?\?|\.\.\.\.)', re.I)
TODO_UP = re.compile(r'\bTODO\b')

def labels(q, lang):
    return [o['label'].get(lang) for o in (q['options'] or [])]

for q in rows:
    f, gt = q['format'], q['gt']
    p = q['prompt']
    langs = set(p)
    opts = q['options'] or []
    # placeholders / leftovers
    texts = [(l, t) for l, t in p.items()] + [(l, o['label'].get(l, '')) for o in opts for l in o['label']]
    for l, t in texts:
        if t and (PLACEHOLDER.search(t) or TODO_UP.search(t)):
            add(q, 'placeholder', f'{l}: {t[:70]}')
        if t and t != t.strip():
            add(q, 'whitespace', f'{l}: {t[:40]!r}')
        if t and re.search(r'\s{2,}', t):
            add(q, 'double-space', f'{l}: {t[:50]}')
    # option counts
    n = len(opts)
    if f == 'binary' and n != 2: add(q, 'options', f'binary has {n}')
    if f == 'choice' and not 2 <= n <= 6: add(q, 'options', f'choice has {n}')
    if f == 'rank' and not 3 <= n <= 6: add(q, 'options', f'rank has {n}')
    if f in ('text', 'who', 'scale') and n: add(q, 'options', f'{f} has {n} options')
    if f == 'scale' and not q['scale_labels']: add(q, 'scale', 'no scale labels')
    ids = [o['id'] for o in opts]
    if len(set(ids)) != len(ids): add(q, 'options', 'duplicate option ids')
    # translation completeness: every language of the prompt has every label
    for l in langs:
        for o in opts:
            if l not in o['label'] or not o['label'][l]:
                add(q, 'missing-label', f'{l} option {o["id"]}')
        if f == 'scale' and q['scale_labels']:
            for k in ('min', 'max'):
                if l not in (q['scale_labels'].get(k) or {}):
                    add(q, 'missing-scale', f'{l} {k}')
        if q['prompt_other'] and l not in q['prompt_other'] and l != 'tr' and gt == 'guess':
            add(q, 'missing-other', l)
    # lengths
    for l, t in p.items():
        if len(t) > 230: add(q, 'long-prompt', f'{l} {len(t)}')
        if len(t) < 8: add(q, 'short-prompt', f'{l}: {t}')
    for o in opts:
        for l, t in o['label'].items():
            if len(t) > 70: add(q, 'long-option', f'{l} {o["id"]} {len(t)}')
        # identical option texts inside one question
    for l in langs:
        ls = [x for x in labels(q, l) if x]
        if len(set(map(norm, ls))) != len(ls): add(q, 'dup-options', l)
    # untranslated copies: same long text in two languages that should differ
    if len(langs) >= 4:
        en = p.get('en', '')
        for l in ('de', 'fr', 'es', 'pt-BR', 'uk'):
            if l in p and len(en) > 25 and norm(p[l]) == norm(en):
                add(q, 'untranslated', f'{l} == en')
        tr = p.get('tr', '')
        if tr and en and len(tr) > 25 and norm(tr) == norm(en):
            add(q, 'untranslated', 'tr == en')
    # tone / risk / locale
    pack_flirty = q['pack_id'] in FLIRTY_PACKS
    if q['tone'] == 'flirty' and not pack_flirty: add(q, 'tone', 'flirty question in a non-flirty pack')
    if pack_flirty and q['tone'] != 'flirty': add(q, 'tone', f'{q["tone"]} question in the flirty pack')
    if q['risk'] == 'R2' and q['tone'] == 'light': add(q, 'tone-risk', 'R2 but tone light')
    if q['tone'] == 'deep' and q['risk'] == 'R0' and (q['depth'] or 0) < 2: add(q, 'tone-risk', 'deep tone, R0, depth<2')
    if q['depth'] is not None and q['depth'] >= 3 and q['risk'] == 'R0': add(q, 'tone-risk', f'depth {q["depth"]} but R0')
    if 'tr' not in langs: add(q, 'no-tr', ','.join(sorted(langs)))
    if 'en' not in langs: add(q, 'no-en', ','.join(sorted(langs)))

# near duplicates (same language): token index + similarity
def toks(s): return set(w for w in norm(s).split() if len(w) > 2)
for lang in ('en', 'tr'):
    items = [(q, p) for q in rows if (p := q['prompt'].get(lang))]
    index = collections.defaultdict(list)
    tk = {}
    for i, (q, p) in enumerate(items):
        tk[i] = toks(p)
        for w in tk[i]: index[w].append(i)
    done = set()
    for i, (q, p) in enumerate(items):
        cand = collections.Counter()
        for w in tk[i]:
            if len(index[w]) < 120:
                for j in index[w]:
                    if j > i: cand[j] += 1
        for j, c in cand.items():
            if c < max(3, 0.6 * len(tk[i])): continue
            q2, p2 = items[j]
            a, b = norm(p), norm(p2)
            r = difflib.SequenceMatcher(None, a, b).ratio()
            if r >= 0.86 and not (q['format'] != q2['format'] and r < 0.95):
                # options may differ -> still near-duplicate wording
                add(q, 'near-duplicate', f'{lang} ~{q2["id"]} ({r:.2f}): {p[:60]}')

summary = collections.Counter()
for pack, lst in issues.items():
    for k, *_ in lst: summary[k] += 1
print('questions:', len(rows))
for k, v in summary.most_common(): print(f'  {k}: {v}')
print()
for pack in sorted(issues):
    c = collections.Counter(k for k, *_ in issues[pack])
    print(f'{pack}: ' + ', '.join(f'{k} {v}' for k, v in c.most_common()))
if '--json' in sys.argv:
    json.dump({p: issues[p] for p in issues}, open(sys.argv[sys.argv.index('--json') + 1], 'w'), ensure_ascii=False, indent=1)
