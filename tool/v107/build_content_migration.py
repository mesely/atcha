#!/usr/bin/env python3
"""Validates tool/v107/content/*.json against the source rows and writes the
additive content migration.

usage: build_content_migration.py [--check] [--wave 2]

Wave 1 (default, deployed as 4200): content/core_*.json + full_*.json.
Wave 2 (4400): content/core2_*.json (more of the core tier in de/fr/uk) and
content/new_questions.json (new questions, inserted with `on conflict do
nothing`; Turkey-bound ones carry locales = {tr}).

Each content file maps question id → {lang: {p, o, po, fu, sl}} (only the
fields the question has), or {"_tr": true} for culture-bound content.
Languages are merged into the existing maps (`||`): Turkish/English already
stored are never overwritten unless a file gives a new `en` explicitly, and
no id, option id or history row is touched.
"""
import glob
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'tool/v107/content/src/content_rows.json'
LANGS = ('en', 'es', 'pt-BR', 'de', 'fr', 'uk')
TR_PACKS = ('bizim_evde', 'dugun_nisan', 'gelenek_degerler')
TR_TAGS = ('bayram', 'kiz_isteme', 'memleket', 'nikah')

WAVE = 2 if '--wave' in sys.argv and sys.argv[sys.argv.index('--wave') + 1] == '2' else 1
C = ROOT / 'tool/v107/content'
rows = {r['id']: r for r in json.loads(SRC.read_text())}
content = {}
if WAVE == 1:
    files = sorted(glob.glob(str(C / 'core_*.json'))) + sorted(glob.glob(str(C / 'full_*.json')))
else:
    files = sorted(glob.glob(str(C / 'core2_*.json')))
for f in files:
    for qid, v in json.loads(Path(f).read_text()).items():
        if qid in content:
            print(f'duplicate {qid} in {f}')
        content[qid] = v

problems = []
for qid, langs in content.items():
    src = rows.get(qid)
    if src is None:
        problems.append(f'{qid}: unknown id')
        continue
    if langs.get('_tr'):
        continue
    n_opts = len(src['options'] or [])
    for lang, t in langs.items():
        if lang not in LANGS:
            problems.append(f'{qid}: unknown language {lang}')
            continue
        if not t.get('p'):
            problems.append(f'{qid}/{lang}: no prompt')
        if n_opts and len(t.get('o') or []) != n_opts:
            problems.append(f'{qid}/{lang}: {len(t.get("o") or [])} options, source has {n_opts}')
        if not n_opts and t.get('o'):
            problems.append(f'{qid}/{lang}: options on a question without options')
        sl = src['scale_labels']
        if sl and isinstance(sl, dict) and 'min' in sl and len(t.get('sl') or []) != 2:
            problems.append(f'{qid}/{lang}: scale labels missing')
        if src['follow_up'] and not t.get('fu'):
            problems.append(f'{qid}/{lang}: follow-up missing')
        if src['prompt_other'] and not t.get('po'):
            problems.append(f'{qid}/{lang}: prompt_other missing')
ALL_LANGS = ('tr',) + LANGS
HEARTS = {'tr': ('Hiç katılmıyorum', 'Tamamen katılıyorum'), 'en': ('Not at all', 'Completely'),
          'es': ('Para nada', 'Totalmente'), 'pt-BR': ('Nem um pouco', 'Totalmente'),
          'de': ('Gar nicht', 'Voll und ganz'), 'fr': ('Pas du tout', 'Tout à fait'), 'uk': ('Зовсім ні', 'Повністю')}
new_rows = json.loads((C / 'new_questions.json').read_text()) if WAVE == 2 else []
for q in new_rows:
    qid = q['id']
    if qid in rows or qid in content:
        problems.append(f'{qid}: new question id already exists')
    if not qid.startswith('v107_'):
        problems.append(f'{qid}: new ids start with v107_')
    want = ('tr', 'en') if q.get('locales') == ['tr'] else ALL_LANGS
    missing = [l for l in want if l not in q['t']]
    if missing:
        problems.append(f'{qid}: missing {missing}')
    n_opts = len(q['t']['tr'].get('o') or [])
    if q['format'] in ('choice', 'binary') and n_opts < 2:
        problems.append(f'{qid}: {q["format"]} needs options')
    if q['format'] == 'binary' and n_opts != 2:
        problems.append(f'{qid}: binary needs 2 options')
    for lang, t in q['t'].items():
        if lang not in ALL_LANGS:
            problems.append(f'{qid}: unknown language {lang}')
        if not t.get('p'):
            problems.append(f'{qid}/{lang}: no prompt')
        if len(t.get('o') or []) != n_opts:
            problems.append(f'{qid}/{lang}: option count differs from Turkish')
        if q['format'] == 'scale' and not q.get('hearts') and len(t.get('sl') or []) != 2:
            problems.append(f'{qid}/{lang}: scale labels missing')
        if bool(t.get('fu')) != bool(q['t']['tr'].get('fu')):
            problems.append(f'{qid}/{lang}: follow-up mismatch')
    pres, fmt = q.get('presentation'), q['format']
    if not (pres in (None, 'question') or (pres == 'prediction' and fmt in ('choice', 'scale', 'text'))
            or (pres == 'would_you_rather' and fmt == 'binary') or (pres == 'check_in' and fmt == 'scale')
            or (pres in ('memory_prompt', 'tiny_challenge', 'conversation') and fmt == 'text')):
        problems.append(f'{qid}: presentation {pres} does not fit format {fmt} (questions_presentation_format)')
    if q.get('game') is None and q.get('daily_rank') is None:
        problems.append(f'{qid}: daily question without daily_rank')
for p in problems:
    print(p)
print(f'{len(content)} translated, {len(new_rows)} new questions, {len(problems)} problems')
if '--check' in sys.argv or problems:
    sys.exit(1 if problems else 0)


def lit(obj):
    s = json.dumps(obj, ensure_ascii=False)
    assert '$j$' not in s
    return f'$j${s}$j$::jsonb'


WAVE2_HEAD = """-- Atcha HS 1.0.7 — content wave 2.
-- Generated by tool/v107/build_content_migration.py --wave 2 from
-- tool/v107/content/core2_*.json and new_questions.json.
-- Additive: German, French and Ukrainian are merged into the existing language
-- maps of 398 more questions (ids, option ids, Turkish text and history rows
-- untouched), and new questions are inserted with `on conflict do nothing`.
-- Turkey-bound new questions carry locales = {tr}.
"""
out = [WAVE2_HEAD] if WAVE == 2 else ["""-- Atcha HS 1.0.7 — localized and culturally adapted question content.
-- Generated by tool/v107/build_content_migration.py from tool/v107/content/*.json.
-- Additive: new languages are merged into the existing language maps; ids,
-- option ids, Turkish source text and every history row stay as they were.

-- Culture-bound content stays with the culture it belongs to.
update public.content_packs set locales = array['tr'] where id in ('bizim_evde', 'dugun_nisan', 'gelenek_degerler');
update public.questions set locales = array['tr']
  where locales is null and (pack_id in ('bizim_evde', 'dugun_nisan', 'gelenek_degerler')
    or cultural_tags && array['bayram', 'kiz_isteme', 'memleket', 'nikah']);
"""]
tr_only = [q for q, v in content.items() if v.get('_tr')] if WAVE == 1 else []
if tr_only:
    ids = ', '.join(f"'{q}'" for q in tr_only)
    out.append(f"update public.questions set locales = array['tr'] where id in ({ids});\n")

for qid, langs in content.items():
    if langs.get('_tr'):
        continue
    src = rows[qid]
    sets = []
    prompt = {l: t['p'] for l, t in langs.items()}
    sets.append(f'prompt = prompt || {lit(prompt)}')
    if src['options']:
        # Rebuild labels by position; ids and other keys stay.
        new_opts = []
        for i, o in enumerate(src['options']):
            label = {l: t['o'][i] for l, t in langs.items()}
            new_opts.append({'id': o['id'], 'add': label})
        expr = ("(select jsonb_agg(case when x.add is null then o else jsonb_set(o, '{label}', "
                "coalesce(o->'label', '{}'::jsonb) || x.add) end order by n) "
                "from jsonb_array_elements(options) with ordinality e(o, n) "
                f"left join jsonb_to_recordset({lit(new_opts)}) as x(id text, add jsonb) on x.id = e.o->>'id')")
        sets.append(f'options = {expr}')
    if src['prompt_other'] and any(t.get('po') for t in langs.values()):
        sets.append(f"prompt_other = coalesce(prompt_other, '{{}}'::jsonb) || {lit({l: t['po'] for l, t in langs.items() if t.get('po')})}")
    if src['follow_up'] and any(t.get('fu') for t in langs.values()):
        sets.append(f"follow_up = coalesce(follow_up, '{{}}'::jsonb) || {lit({l: t['fu'] for l, t in langs.items() if t.get('fu')})}")
    sl = src['scale_labels']
    if sl and isinstance(sl, dict) and 'min' in sl:
        mn = {l: t['sl'][0] for l, t in langs.items() if t.get('sl')}
        mx = {l: t['sl'][1] for l, t in langs.items() if t.get('sl')}
        sets.append("scale_labels = jsonb_set(jsonb_set(scale_labels, '{min}', coalesce(scale_labels->'min', '{}'::jsonb) || "
                    f"{lit(mn)}), '{{max}}', coalesce(scale_labels->'max', '{{}}'::jsonb) || {lit(mx)})")
    out.append(f"update public.questions set {', '.join(sets)} where id = '{qid}';")

if new_rows:
    cols = ('id, pack_id, game_type_id, format, prompt, options, scale_labels, tone, daily_rank, is_active, '
            'presentation, construct, depth, risk, target_effect, cultural_tags, followup_type, evidence_ids, '
            'follow_up, locales')
    vals = []
    for q in new_rows:
        t = q['t']
        langs = [l for l in ALL_LANGS if l in t]
        opts = None
        if t['tr'].get('o'):
            opts = [{'id': 'abcdefgh'[i], 'label': {l: t[l]['o'][i] for l in langs}}
                    for i in range(len(t['tr']['o']))]
        if q.get('hearts'):
            sl = {'kind': 'hearts', 'min': {l: HEARTS[l][0] for l in langs}, 'max': {l: HEARTS[l][1] for l in langs}}
        elif q['format'] == 'scale':
            sl = {'min': {l: t[l]['sl'][0] for l in langs}, 'max': {l: t[l]['sl'][1] for l in langs}}
        else:
            sl = None
        fu = {l: t[l]['fu'] for l in langs} if t['tr'].get('fu') else None

        def s_(v):
            return 'null' if v is None else "'" + str(v).replace("'", "''") + "'"
        tags = 'array[' + ', '.join(s_(x) for x in q['tags']) + ']::text[]' if q['tags'] else "'{}'::text[]"
        loc = "array['tr']" if q.get('locales') == ['tr'] else 'null'
        vals.append('  (' + ', '.join([
            s_(q['id']), s_(q['pack']), s_(q.get('game')), s_(q['format']),
            lit({l: t[l]['p'] for l in langs}), lit(opts) if opts else 'null', lit(sl) if sl else 'null',
            s_(q['tone']), str(q['daily_rank']) if q.get('daily_rank') else 'null', 'true',
            s_(q.get('presentation')) if q.get('presentation') else 'null', s_(q['construct']), str(q['depth']),
            s_(q['risk']), s_(q['target_effect']), tags, s_(q['followup_type']), "'{}'::text[]",
            lit(fu) if fu else 'null', loc]) + ')')
    out.append(f'\n-- New questions (modern everyday life; Turkey-bound ones stay with Turkish).\n'
               f'insert into public.questions ({cols}) values\n' + ',\n'.join(vals) + '\non conflict (id) do nothing;')

target = ROOT / ('supabase/migrations/20261015004200_v107_question_content.sql' if WAVE == 1
                 else 'supabase/migrations/20261016004400_v107_content_wave2.sql')
target.write_text('\n'.join(out) + '\n')
print('written', target.name, target.stat().st_size)
