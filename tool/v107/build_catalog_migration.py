#!/usr/bin/env python3
"""Validates the 1.0.7 catalog translations and writes their additive migration.

usage: build_catalog_migration.py [--check]

  tool/v107/content/duel_options.txt   Weekly Duel options per language (64, same order)
  tool/v107/content/date_ideas.json    id → {lang: {t, b}}  (title, body) or {"_tr": true}
  tool/v107/content/guides.json        id → {lang: {title, subtitle, intro, steps: [...]}} or {"_tr": true}

Writes supabase/migrations/20261015004300_v107_catalog_content.sql. Every
statement merges languages into the existing maps; ids, the Turkish source
text, picks (stored as option indices) and history rows are untouched.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CONTENT = ROOT / 'tool/v107/content'
LANGS = ('en', 'es', 'pt-BR', 'de', 'fr', 'uk')
# Food duels are built from Turkish dishes, drinks and meze; they stay with Turkish.
TR_DUELS = ('her_gun_ayni_yemek', 'atistirmalik', 'icecek', 'tatli', 'meze', 'gece_yemegi')
DUEL_SIZE = 64

problems = []


def lit(obj):
    s = json.dumps(obj, ensure_ascii=False)
    assert '$j$' not in s
    return f'$j${s}$j$::jsonb'


def parse_duels():
    duels, cur = {}, None
    for n, line in enumerate((CONTENT / 'duel_options.txt').read_text().splitlines(), 1):
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        if line.startswith('@'):
            cur = line[1:]
            duels[cur] = {}
            continue
        lang, _, rest = line.partition(':')
        opts = [o.strip() for o in rest.split(' | ')]
        if lang not in LANGS:
            problems.append(f'duel {cur} line {n}: unknown language {lang}')
        if len(opts) != DUEL_SIZE:
            problems.append(f'duel {cur}/{lang}: {len(opts)} options, expected {DUEL_SIZE}')
        if any(not o for o in opts):
            problems.append(f'duel {cur}/{lang}: empty option')
        if len(set(opts)) != len(opts):
            dup = sorted({o for o in opts if opts.count(o) > 1})
            problems.append(f'duel {cur}/{lang}: duplicate options {dup}')
        duels[cur][lang] = opts
    for t, langs in duels.items():
        if t in TR_DUELS:
            problems.append(f'duel {t} is Turkey-only and should not be translated')
        missing = [l for l in LANGS if l not in langs]
        if missing:
            problems.append(f'duel {t}: missing {missing}')
    return duels


def load(name):
    p = CONTENT / name
    return json.loads(p.read_text()) if p.exists() else {}


def parse_guides():
    """guides_<lang>.txt: '## id', 'T:', 'S:', 'I:', then '  n field=… | field=…'
    (opts=a / b / …, sl=min / max) for each step, in source order."""
    out = {}
    for lang in LANGS:
        p = CONTENT / f'guides_{lang}.txt'
        if not p.exists():
            continue
        cur = None
        for line in p.read_text().splitlines():
            if line.startswith('## '):
                cur = out.setdefault(line[3:].strip(), {}).setdefault(lang, {'steps': []})
            elif line.startswith(('T: ', 'S: ', 'I: ')):
                cur[{'T': 'title', 'S': 'subtitle', 'I': 'intro'}[line[0]]] = line[3:].strip()
            elif line.strip():
                n, _, rest = line.strip().partition(' ')
                step = {}
                for part in rest.split(' | '):
                    k, _, v = part.partition('=')
                    if k == 'opts':
                        step['options'] = [o.strip() for o in v.split(' / ')]
                    elif k == 'sl':
                        step['scale_labels'] = [o.strip() for o in v.split(' / ')]
                    else:
                        step[k] = v.strip()
                if int(n) != len(cur['steps']):
                    problems.append(f'guide step out of order in {p.name}: {line[:60]}')
                cur['steps'].append(step)
    return out


duels = parse_duels()
date_ideas = load('date_ideas.json')
guides = parse_guides()
snapshot = CONTENT / 'src/guides_rows.json'
if snapshot.exists():
    src = {g['id']: g for g in json.loads(snapshot.read_text())}
    for g, langs in guides.items():
        if g not in src:
            problems.append(f'guide {g}: unknown id')
            continue
        for l, t in langs.items():
            if len(t['steps']) != len(src[g]['steps']):
                problems.append(f'guide {g}/{l}: {len(t["steps"])} steps, source has {len(src[g]["steps"])}')
                continue
            for k, (mine, theirs) in enumerate(zip(t['steps'], src[g]['steps'])):
                want = {f for f in ('title', 'body', 'prompt', 'options', 'scale_labels') if f in theirs}
                if set(mine) != want:
                    problems.append(f'guide {g}/{l} step {k}: fields {sorted(mine)} != {sorted(want)}')
                if 'options' in want and len(mine.get('options', [])) != len(theirs['options']):
                    problems.append(f'guide {g}/{l} step {k}: option count')
            for f in ('subtitle', 'intro'):
                if src[g].get(f) and not t.get(f):
                    problems.append(f'guide {g}/{l}: {f} missing')
    missing = sorted(set(src) - set(guides))
    if guides and missing:
        problems.append(f'guides not translated: {missing}')

for i, langs in date_ideas.items():
    if langs.get('_tr'):
        continue
    for l, t in langs.items():
        if l not in LANGS or not t.get('t') or not t.get('b'):
            problems.append(f'date idea {i}/{l}: needs t and b')

for g, langs in guides.items():
    if langs.get('_tr'):
        continue
    for l, t in langs.items():
        if l not in LANGS or not t.get('title') or not isinstance(t.get('steps'), list):
            problems.append(f'guide {g}/{l}: needs title and steps')

for p in problems:
    print(p)
print(f'{len(duels)} duels, {len(date_ideas)} date ideas, {len(guides)} guides, {len(problems)} problems')
if '--check' in sys.argv or problems:
    sys.exit(1 if problems else 0)

out = ["""-- Atcha HS 1.0.7 — localized Weekly Duel options, date ideas and guides.
-- Generated by tool/v107/build_catalog_migration.py from tool/v107/content/.
-- Additive: languages are merged into the existing maps; ids, Turkish source
-- text, duel picks (stored as option indices) and history stay as they were.
"""]
ids = ', '.join(f"'{t}'" for t in TR_DUELS)
out.append(f"update public.duel_topics set locales = array['tr'] where id in ({ids});")
for t, langs in duels.items():
    out.append(f"update public.duel_topics set options_i18n = coalesce(options_i18n, '{{}}'::jsonb) || {lit(langs)} where id = '{t}';")

tr_ideas = [i for i, v in date_ideas.items() if v.get('_tr')]
if tr_ideas:
    out.append(f"update public.date_ideas set locales = array['tr'] where id in ({', '.join(repr(i) for i in tr_ideas)});")
for i, langs in date_ideas.items():
    if langs.get('_tr'):
        continue
    title = {l: t['t'] for l, t in langs.items()}
    body = {l: t['b'] for l, t in langs.items()}
    out.append(f"update public.date_ideas set title = title || {lit(title)}, body = body || {lit(body)} where id = '{i}';")

out.append("""
-- Merges a step's translations: text fields by language, option labels and
-- scale labels by position. Dropped again at the end of this migration.
create or replace function public.v107_merge_step(s jsonb, p jsonb) returns jsonb
language sql immutable as $$
  select s
    || coalesce((select jsonb_object_agg(k, coalesce(s->k, '{}'::jsonb) || (p->k))
                 from unnest(array['title', 'body', 'prompt']) k where p ? k), '{}'::jsonb)
    || case when p ? 'options' and jsonb_typeof(s->'options') = 'array' then jsonb_build_object('options',
         (select jsonb_agg(case when l.v is null then o else jsonb_set(o, '{label}', coalesce(o->'label', '{}'::jsonb) || l.v) end order by n)
            from jsonb_array_elements(s->'options') with ordinality e(o, n)
            left join jsonb_array_elements(p->'options') with ordinality l(v, ln) on ln = n))
       else '{}'::jsonb end
    || case when p ? 'scale_labels' and s ? 'scale_labels' then jsonb_build_object('scale_labels', jsonb_build_object(
         'min', coalesce(s#>'{scale_labels,min}', '{}'::jsonb) || (p#>'{scale_labels,min}'),
         'max', coalesce(s#>'{scale_labels,max}', '{}'::jsonb) || (p#>'{scale_labels,max}')))
       else '{}'::jsonb end
$$;""")
for g, langs in guides.items():
    sets = [f"title = title || {lit({l: t['title'] for l, t in langs.items()})}"]
    for field in ('subtitle', 'intro'):
        m = {l: t[field] for l, t in langs.items() if t.get(field)}
        if m:
            sets.append(f"{field} = coalesce({field}, '{{}}'::jsonb) || {lit(m)}")
    patch = []
    for k in range(max(len(t['steps']) for t in langs.values())):
        step = {}
        for l, t in langs.items():
            if k >= len(t['steps']):
                continue
            for field, v in t['steps'][k].items():
                if field == 'options':
                    opts = step.setdefault('options', [{} for _ in v])
                    for i, label in enumerate(v):
                        opts[i][l] = label
                elif field == 'scale_labels':
                    sl = step.setdefault('scale_labels', {'min': {}, 'max': {}})
                    sl['min'][l], sl['max'][l] = v
                else:
                    step.setdefault(field, {})[l] = v
        patch.append(step)
    sets.append(
        "steps = (select jsonb_agg(case when p.patch is null then s else public.v107_merge_step(s, p.patch) end order by n) "
        "from jsonb_array_elements(steps) with ordinality e(s, n) "
        f"left join jsonb_array_elements({lit(patch)}) with ordinality p(patch, pn) on pn = n)")
    out.append(f"update public.guides set {', '.join(sets)} where id = '{g}';")
out.append("drop function public.v107_merge_step(jsonb, jsonb);")

target = ROOT / 'supabase/migrations/20261015004300_v107_catalog_content.sql'
target.write_text('\n'.join(out) + '\n')
print('written', target.name, target.stat().st_size)
