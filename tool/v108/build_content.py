#!/usr/bin/env python3
"""Builds supabase/migrations/20261018005000_v108_content.sql from
tool/v108/content/*.txt (new questions, seven languages) and fixes.json
(duplicates to retire, English text for Turkey-only rows).

usage: build_content.py [--check]

Line format of a content file:
  # <id> <pack> <game> [tone=light|deep|flirty] [risk=R0] [depth=2] [fmt=..] [loc=tr]
  tr: prompt // option // option
  en: ...        (es, pt-BR, de, fr, uk the same; all seven unless loc=tr)
Kaç Kalp statements and who_more have no options; red_green has fixed ones.
"""
import glob, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
C = ROOT / 'tool/v108/content'
LANGS = ('tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk')
HEARTS = {'tr': ('Hiç katılmıyorum', 'Tamamen katılıyorum'), 'en': ('Not at all', 'Completely'),
          'es': ('Para nada', 'Totalmente'), 'pt-BR': ('Nem um pouco', 'Totalmente'),
          'de': ('Gar nicht', 'Voll und ganz'), 'fr': ('Pas du tout', 'Tout à fait'), 'uk': ('Зовсім ні', 'Повністю')}
FLAGS = {'red': {'tr': 'Kırmızı bayrak', 'en': 'Red flag', 'es': 'Bandera roja', 'pt-BR': 'Red flag',
                 'de': 'Red Flag', 'fr': 'Red flag', 'uk': 'Червоний прапорець'},
         'green': {'tr': 'Yeşil bayrak', 'en': 'Green flag', 'es': 'Bandera verde', 'pt-BR': 'Green flag',
                   'de': 'Green Flag', 'fr': 'Green flag', 'uk': 'Зелений прапорець'}}
GAME = {  # game -> (format, construct, presentation)
    'kac_kalp': ('scale', 'shared_meaning'), 'sirala': ('rank', 'shared_meaning'),
    'this_or_that': ('binary', 'play'), 'red_green': ('binary', 'shared_meaning'),
    'who_more': ('who', 'play'), 'predict': ('choice', 'empathic_accuracy'),
    'what_would_you_do': ('choice', 'shared_meaning'), 'hizli_tur': ('binary', 'play'),
    'daily': ('text', 'sexual_communication')}

def parse():
    rows, cur = [], None
    for f in sorted(glob.glob(str(C / '*.txt'))):
        for n, line in enumerate(Path(f).read_text().split('\n'), 1):
            line = line.rstrip()
            if not line or line.startswith('//'):
                continue
            if line.startswith('# '):
                parts = line[2:].split()
                cur = {'id': parts[0], 'pack': parts[1], 'game': parts[2], 'meta': dict(p.split('=') for p in parts[3:]),
                       't': {}, 'src': f'{Path(f).name}:{n}'}
                rows.append(cur)
                continue
            m = re.match(r'^(tr|en|es|pt-BR|de|fr|uk): (.+)$', line)
            if not m or cur is None:
                sys.exit(f'{Path(f).name}:{n}: cannot read: {line[:60]}')
            segs = [s.strip() for s in m.group(2).split(' // ')]
            cur['t'][m.group(1)] = {'p': segs[0], 'o': segs[1:]}
    return rows

def lit(obj):
    s = json.dumps(obj, ensure_ascii=False)
    assert '$j$' not in s
    return f'$j${s}$j$::jsonb'

def s_(v):
    return 'null' if v is None else "'" + str(v).replace("'", "''") + "'"

def check(rows):
    problems, seen = [], set()
    for q in rows:
        i = q['id']
        if i in seen: problems.append(f'{i}: duplicate id')
        seen.add(i)
        if not re.match(r'^v108_[a-z0-9_]{2,50}$', i): problems.append(f'{i}: bad id')
        if q['game'] not in GAME: problems.append(f'{i}: unknown game {q["game"]}')
        tr_only = q['meta'].get('loc') == 'tr'
        want = ('tr', 'en') if tr_only else LANGS
        for l in want:
            if l not in q['t']: problems.append(f'{i}: missing {l}')
        n = len(q['t'].get('tr', {}).get('o', []))
        fmt = q['meta'].get('fmt') or GAME.get(q['game'], ('',))[0]
        for l, t in q['t'].items():
            if len(t['o']) != n: problems.append(f'{i}/{l}: {len(t["o"])} options, tr has {n}')
            if not t['p'] or len(t['p']) > 200: problems.append(f'{i}/{l}: prompt length {len(t["p"])}')
            if any(len(o) > 85 for o in t['o']): problems.append(f'{i}/{l}: option over 85 chars')
            if 'TODO' in t['p'] or '??' in t['p']: problems.append(f'{i}/{l}: leftover')
        if fmt == 'rank' and not 4 <= n <= 5: problems.append(f'{i}: rank needs 4-5 options, has {n}')
        if fmt == 'choice' and not 3 <= n <= 5: problems.append(f'{i}: choice needs 3-5 options, has {n}')
        if fmt == 'binary' and q['game'] != 'red_green' and n != 2: problems.append(f'{i}: binary needs 2 options')
        if fmt in ('scale', 'who') and n: problems.append(f'{i}: {fmt} takes no options')
        if fmt == 'text' and n and q['game'] != 'daily': problems.append(f'{i}: text takes no options')
        if q['game'] == 'red_green' and n: problems.append(f'{i}: red_green has fixed options')
        if q['game'] == 'daily' and fmt == 'choice' and not 3 <= n <= 5: problems.append(f'{i}: daily choice needs 3-5 options')
        if q['game'] == 'daily' and fmt == 'text' and n: problems.append(f'{i}: daily text takes no options')
    return problems

def main():
    rows = parse()
    fixes = json.loads((C / 'fixes.json').read_text()) if (C / 'fixes.json').exists() else {}
    problems = check(rows)
    for p in problems: print(p)
    print(f'{len(rows)} new questions, {len(problems)} problems')
    if problems or '--check' in sys.argv:
        sys.exit(1 if problems else 0)
    out = ['''-- Atcha HS 1.0.8 — content: new questions in seven languages for the thin packs
-- (Kaç Kalp?, Sırala, quizzes, games), duplicates retired, English text for
-- Turkey-only rows. Generated by tool/v108/build_content.py from
-- tool/v108/content/*.txt and fixes.json. Additive: ids and history stay.
begin;
''']
    for qid in fixes.get('retire', []):
        out.append(f"update public.questions set is_active = false where id = '{qid}';")
    for qid, en in fixes.get('en_prompt', {}).items():
        out.append(f"update public.questions set prompt = prompt || {lit({'en': en})} where id = '{qid}' and not prompt ? 'en';")
    for qid, labels in fixes.get('en_options', {}).items():
        new = [{'id': 'abcdefgh'[i], 'add': {'en': t}} for i, t in enumerate(labels)]
        out.append("update public.questions set options = (select jsonb_agg(jsonb_set(e.o, '{label}', coalesce(e.o->'label','{}'::jsonb) || "
                   "case when e.o->'label' ? 'en' then '{}'::jsonb else coalesce(x.add,'{}'::jsonb) end) order by e.n) "
                   f"from jsonb_array_elements(options) with ordinality e(o, n) left join jsonb_to_recordset({lit(new)}) as x(id text, add jsonb) "
                   f"on x.id = e.o->>'id') where id = '{qid}';")
    for pk in fixes.get('packs', []):
        out.append("insert into public.content_packs (id, title, description, tone, is_premium, sort_order, is_active, art, requires_intimate) values "
                   f"({s_(pk['id'])}, {lit(pk['title'])}, {lit(pk['description'])}, {s_(pk['tone'])}, {str(pk['premium']).lower()}, {pk['sort']}, true, {s_(pk['art'])}, {str(pk.get('requires_intimate', False)).lower()}) "
                   "on conflict (id) do nothing;")
    vals = []
    cols = ('id, pack_id, game_type_id, format, prompt, options, scale_labels, tone, daily_rank, is_active, presentation, construct, '
            'depth, risk, target_effect, cultural_tags, followup_type, evidence_ids, follow_up, locales')
    for q in rows:
        m, t = q['meta'], q['t']
        langs = [l for l in LANGS if l in t]
        fmt, construct = GAME[q['game']]
        fmt = m.get('fmt', fmt)
        opts, sl = None, None
        if q['game'] == 'red_green':
            opts = [{'id': k, 'label': {l: FLAGS[k][l] for l in langs}} for k in ('red', 'green')]
        elif t['tr']['o']:
            opts = [{'id': 'abcdefgh'[i], 'label': {l: t[l]['o'][i] for l in langs}} for i in range(len(t['tr']['o']))]
        if q['game'] == 'kac_kalp':
            sl = {'kind': 'hearts', 'min': {l: HEARTS[l][0] for l in langs}, 'max': {l: HEARTS[l][1] for l in langs}}
        loc = "array['tr']" if m.get('loc') == 'tr' else 'null'
        vals.append('  (' + ', '.join([
            s_(q['id']), s_(q['pack']), 'null' if q['game'] == 'daily' else s_(q['game']), s_(fmt), lit({l: t[l]['p'] for l in langs}),
            lit(opts) if opts else 'null', lit(sl) if sl else 'null', s_(m.get('tone', 'light')), (m['rank'] if q['game'] == 'daily' else 'null'), 'true', 'null',
            s_(m.get('construct', construct)), m.get('depth', '2'), s_(m.get('risk', 'R0')), s_(m.get('te', 'merak')),
            "'{}'::text[]", s_(m.get('fu', 'curiosity')), "'{}'::text[]", 'null', loc]) + ')')
    if vals:
        out.append(f'\ninsert into public.questions ({cols}) values\n' + ',\n'.join(vals) + '\non conflict (id) do nothing;')
    out.append('\ncommit;')
    target = ROOT / 'supabase/migrations/20261018005000_v108_content.sql'
    target.write_text('\n'.join(out) + '\n')
    print('written', target.name, target.stat().st_size)


def dups(catalog_path):
    """A new question must not repeat an existing one (any game) or another new one."""
    import difflib
    cat = json.load(open(catalog_path))
    def norm(t): return re.sub(r'\s+', ' ', re.sub(r'[^\w\s]', ' ', t.lower(), flags=re.U)).strip()
    old = [(q['id'], q['gt'], [norm(q['prompt'].get(l, '')) for l in ('en', 'tr')]) for q in cat]
    rows = parse()
    new = [(r['id'], r['game'], [norm(r['t'][l]['p']) for l in ('en', 'tr')]) for r in rows]
    bad = 0
    for i, (nid, ng, nt) in enumerate(new):
        for oid, og, ot in old + new[:i]:
            if oid == nid: continue
            if any(a and b and (a == b or difflib.SequenceMatcher(None, a, b).ratio() >= 0.82) for a, b in zip(nt, ot)):
                print(f'DUP {nid} ({ng}) ~ {oid} ({og}): {nt[0][:70]}')
                bad += 1
                break
    print(bad, 'duplicates')
    return bad


if __name__ == '__main__':
    if '--dups' in sys.argv:
        sys.exit(1 if dups(sys.argv[sys.argv.index('--dups') + 1]) else 0)
    main()
