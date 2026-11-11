#!/usr/bin/env python3
"""ATCHA 1.2 "Neşter III": the whole question bank is replaced by the content the topic writers produced under
tool/v120/n3/BRIEF.md, minus everything the independent 8-persona jury did not pass (every criterion's panel
mean >= 90 and no persona below 80). Also writes the "Bu akşam birlikte" ideas.

Inputs
  tool/v120/n3/content/<pack>.txt   rows (ids v120_n3_...), line format of tool/v120/build_bar.py
  tool/v120/n3/scores/<pack>.tsv    the jury's last pass: id D M B K G min pass reason
  tool/v120/n3/together.txt         together ideas (# tg_<slug> minutes= setting= photo= construct= / title: / tr:)
  tool/v120/n3/scores/together.tsv  the jury's pass for them
  catalog.json                      `node tool/v112/dump_catalog.mjs <out>` (the bank this replaces)

usage
  build_n3.py <catalog.json> [--check] [--stats]
  build_n3.py <catalog.json>          validate and write supabase/migrations/20261109000300_v120_n3_bank.sql
"""
import csv, glob, json, re, sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_bar as B  # noqa: E402

ROOT = B.ROOT
N3 = ROOT / 'tool/v120/n3'
OUT = ROOT / 'supabase/migrations/20261109000300_v120_n3_bank.sql'
GAME = {'daily': ('text', 1), 'hizli_tur': ('binary', 4), 'who_more': ('who', 3), 'red_green': ('choice', 3),
        'fark_ettim': ('text', 2), 'merdiven': ('text', 3)}
# a topic keeps a family when it can fill at least one whole round of it (Neşter III keeps fewer, better cards)
MIN = {'hizli_tur': 4, 'who_more': 3, 'red_green': 3, 'fark_ettim': 2, 'merdiven': 3}
PASS = 90
FLOOR = 80


def parse_content():
    B.V, B.CONTENT = N3, 'content'
    return B.parse_content()


def scores_of(name):
    """The jury's rows for a topic (or together/memory): <name>.tsv, then top-up rounds <name>_add*.tsv,
    a later file overriding an earlier one for the same id."""
    out = {}
    paths = [N3 / 'scores' / f'{name}.tsv'] + sorted((N3 / 'scores').glob(f'{name}_add*.tsv'))
    for path in paths:
        if not path.exists():
            continue
        with open(path) as f:
            for row in csv.reader(f, delimiter='\t'):
                if not row or row[0] in ('id', '') or row[0].startswith('#'):
                    continue
                try:
                    d, m, b, k, g, mn = (int(float(x)) for x in row[1:7])
                    ok = row[7].strip() == '1'
                except (ValueError, IndexError):
                    continue
                out[row[0].strip()] = {'D': d, 'M': m, 'B': b, 'K': k, 'G': g, 'min': mn, 'pass': ok,
                                       'reason': row[8] if len(row) > 8 else ''}
    return out


def passes(s):
    return s and s['pass'] and min(s['D'], s['M'], s['B'], s['K'], s['G']) >= PASS and s['min'] >= FLOOR


def check(q):
    """Hard rules; a row that breaks one is a build error (not a silent drop)."""
    m, i = q['meta'], q['id']
    where = f'{i} [{q["src"]}]'
    probs = []
    if not re.match(r'^v120_n3_[a-z0-9_]{2,46}$', i):
        probs.append(f'{where}: bad id')
    if q['game'] not in GAME:
        return probs + [f'{where}: family {q["game"]} is not part of Neşter III']
    if q['pack'] not in B.PACKS:
        return probs + [f'{where}: unknown pack {q["pack"]}']
    if q['t'] is None:
        return probs + [f'{where}: no tr line']
    p, o = q['t']['p'], q['t']['o']
    fmt = GAME[q['game']][0]
    if m.get('construct') not in B.CONSTRUCTS:
        probs.append(f'{where}: construct {m.get("construct")}')
    if m.get('te', 'merak') not in B.TARGET_EFFECTS:
        probs.append(f'{where}: te {m.get("te")}')
    if m.get('fu', 'curiosity') not in B.FOLLOW:
        probs.append(f'{where}: fu {m.get("fu")}')
    for e in [x for x in m.get('ev', '').split(',') if x and x != 'none']:
        if e not in B.LEDGER:
            probs.append(f'{where}: evidence {e} not in the ledger')
    tier, _ = B.PACKS[q['pack']]
    tone = B.tone_of(q)
    if tone not in ('light', 'deep', 'flirty') or (tone == 'flirty') != (tier >= 2):
        probs.append(f'{where}: tone {tone} in a tier-{tier} topic')
    if not 1 <= int(m.get('depth', 2)) <= 3:
        probs.append(f'{where}: depth 1-3')
    limit = {'daily': 130, 'fark_ettim': 130, 'merdiven': 140, 'hizli_tur': 100, 'who_more': 110, 'red_green': 170}[q['game']]
    if not p or len(p) > limit:
        probs.append(f'{where}: prompt length {len(p)} > {limit}')
    if fmt == 'binary':
        if len(o) != 2 or any(not x or len(x) > 28 for x in o) or o[0] == o[1]:
            probs.append(f'{where}: Hızlı Tur needs two short, different options')
    elif o:
        probs.append(f'{where}: {q["game"]} takes no options')
    if q['game'] == 'who_more' and not p.startswith('Hangimiz'):
        probs.append(f'{where}: Hangimiz starts with "Hangimiz"')
    if q['game'] == 'red_green':
        f = q.get('fu') or ''
        if not f or len(f) > 120 or not f.endswith('?'):
            probs.append(f'{where}: a flag needs talk: (<= 120, ends with ?)')
    elif q.get('fu'):
        probs.append(f'{where}: only Hangi Bayrak? carries a talk: line')
    allt = ' | '.join([p] + o + ([q['fu']] if q.get('fu') else []))
    for b in B.BANNED:
        if b.lower() in allt.lower() and not (q['game'] == 'red_green' and 'bayrak' in b):
            probs.append(f'{where}: banned "{b}"')
    if len(B.PARTNER_ANY.findall(allt)) != len(B.PARTNER_OK.findall(allt)):
        probs.append(f'{where}: partner form')
    if '{' in allt or '  ' in allt or p != p.strip():
        probs.append(f'{where}: spacing or placeholder')
    if B.ASCII_FALLBACK.search(allt.lower()):
        probs.append(f'{where}: ASCII Turkish ({B.ASCII_FALLBACK.search(allt.lower()).group(0)})')
    if B.WRONG_I.search(allt):
        probs.append(f'{where}: I for İ')
    if not re.search(r'[?.!…”"_)]$', p):
        probs.append(f'{where}: no final punctuation')
    if B.IMPERATIVE_END.search(p):
        probs.append(f'{where}: ends in a command')
    return probs


def parse_together():
    rows, cur = [], None
    for path in [N3 / 'together.txt'] + sorted(N3.glob('together_add*.txt')):
        if not path.exists():
            continue
        for n, line in enumerate(path.read_text().split('\n'), 1):
            line = line.rstrip()
            if not line or line.startswith('//'):
                continue
            if line.startswith('# '):
                parts = line[2:].split()
                cur = {'id': parts[0], 'meta': dict(x.split('=', 1) for x in parts[1:] if '=' in x),
                       'n': f'{path.name}:{n}'}
                rows.append(cur)
            elif line.startswith('title: ') and cur:
                cur['title'] = line[7:].strip()
            elif line.startswith('tr: ') and cur:
                cur['body'] = line[4:].strip()
    return rows


def check_together(r):
    m, w = r['meta'], f'{r["id"]} [{r["n"]}]'
    probs = []
    if not re.match(r'^tg_[a-z0-9_]{3,40}$', r['id']):
        probs.append(f'{w}: bad id')
    if m.get('minutes') not in ('10', '20', '30', '45'):
        probs.append(f'{w}: minutes')
    if m.get('setting') not in ('evde', 'disarida', 'uzaktan', 'her_yerde'):
        probs.append(f'{w}: setting')
    if m.get('photo') not in ('yes', 'no'):
        probs.append(f'{w}: photo')
    if m.get('kind') not in ('konus', 'yap', 'foto', 'disari', 'flort'):
        probs.append(f'{w}: kind')
    if m.get('remote') not in ('yes', 'no'):
        probs.append(f'{w}: remote')
    t, b = r.get('title') or '', r.get('body') or ''
    if not t or len(t) > 44 or t.endswith('.'):
        probs.append(f'{w}: title')
    if not b or len(b) > 160:
        probs.append(f'{w}: body length {len(b)}')
    if B.IMPERATIVE_END.search(b):
        probs.append(f'{w}: body ends in a command')
    return probs


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    cat, _ = B.load_catalog(sys.argv[1])
    rows = parse_content()
    problems, kept, dropped = [], [], Counter()
    seen = set()
    by_pack = defaultdict(list)
    for q in rows:
        if q['id'] in seen:
            problems.append(f'{q["id"]}: duplicate id')
        seen.add(q['id'])
        by_pack[q['pack']].append(q)
    reasons = []
    # Neşter IV: day questions the repeat audit retired after a panel round (tool/v120/q4/drop_*.txt: id<TAB>pack<TAB>why)
    retired = {}
    for path in sorted((ROOT / 'tool/v120/q4').glob('drop_*.txt')):
        for line in path.read_text().splitlines():
            if line.strip() and not line.startswith('#'):
                retired[line.split('\t')[0].strip()] = line
    for pack, qs in sorted(by_pack.items()):
        sc = scores_of(pack)
        ok = []
        for q in qs:
            if q['id'] in retired:
                dropped[(pack, q['game'], 'retired (repeat audit)')] += 1
                continue
            s = sc.get(q['id'])
            if not passes(s):
                dropped[(pack, q['game'], 'jury' if s else 'unscored')] += 1
                if s:
                    reasons.append(f'{q["id"]}: {s["reason"][:90]}')
                continue
            probs = check(q)
            if probs:
                problems += probs
                continue
            q['score'] = s
            ok.append(q)
        fam = Counter(q['game'] for q in ok)
        for g, mn in MIN.items():
            if 0 < fam[g] < mn:
                dropped[(pack, g, f'below minimum ({fam[g]} < {mn})')] += fam[g]
                ok = [q for q in ok if q['game'] != g]
        md = [q for q in ok if q['game'] == 'merdiven']
        if md and min(Counter(int(q['meta'].get('depth', 2)) for q in md).get(d, 0) for d in (1, 2, 3)) < 1:
            dropped[(pack, 'merdiven', 'depth ladder short')] += len(md)
            ok = [q for q in ok if q['game'] != 'merdiven']
        kept += ok
    together = [r for r in parse_together()]
    tsc = scores_of('together')
    tg = []
    for r in together:
        if not passes(tsc.get(r['id'])):
            dropped[('together', '-', 'jury' if r['id'] in tsc else 'unscored')] += 1
            continue
        p = check_together(r)
        if p:
            problems += p
            continue
        tg.append(r)
    for p in problems:
        print(p)
    print(f'{len(rows)} rows written by the topics, {len(kept)} kept, {sum(dropped.values())} dropped; '
          f'together {len(tg)}/{len(together)}; {len(problems)} problems')
    if '--stats' in sys.argv:
        fams = ['daily', 'hizli_tur', 'who_more', 'red_green', 'fark_ettim', 'merdiven']
        cnt = Counter((q['pack'], q['game']) for q in kept)
        before = Counter(q['pack_id'] for q in cat['questions'] if q['is_active'])
        print('%-17s' % 'konu' + ''.join('%10s' % f[:9] for f in fams) + '%12s' % 'önce>sonra')
        for p in sorted(B.PACKS):
            print('%-17s' % p + ''.join('%10s' % (cnt[(p, f)] or '.') for f in fams)
                  + '%12s' % f'{before[p]}>{sum(cnt[(p, f)] for f in fams)}')
        print('toplam', sum(before.values()), '->', len(kept), '| aile', dict(Counter(q['game'] for q in kept)))
        for k, v in sorted(dropped.items()):
            print('  düştü', k, v)
        ms = [min(q['score'][c] for c in 'DMBKG') for q in kept]
        if ms:
            print('kalan maddelerin en düşük ölçüt ortalaması:', min(ms), '| en düşük persona:', min(q['score']['min'] for q in kept))
        if '--reasons' in sys.argv:
            print('\n'.join(reasons))
    if problems:
        sys.exit(1)
    if '--check' in sys.argv or '--stats' in sys.argv:
        return
    out = OUT
    if '--out' in sys.argv:
        out = ROOT / sys.argv[sys.argv.index('--out') + 1]
    out.write_text(build_sql(cat, kept, tg))
    print('written', out.relative_to(ROOT))


def build_sql(cat, kept, tg):
    out = ['''-- Atcha HS 1.2 — Neşter III: the bank is replaced by questions an independent 8-persona jury passed at
-- 90+/100 on naturalness, curiosity about the partner's answer, bond, ease and safety (tool/v120/n3/BRIEF.md,
-- docs/release-1.2/ATCHA_1.2_NESTER_3.md). Generated by tool/v120/build_n3.py.
-- Nothing is deleted: every question active before is set inactive (answers, history and the no-repeat memory
-- keep pointing at it; activity_items carry their own copy of the text).
begin;
''']
    # Against the catalogue as it stands (after earlier banks): what is active and not kept goes off; what is
    # kept is upserted below, so a later bank can also rewrite or bring back a question.
    kept_ids = {q['id'] for q in kept}
    off = sorted(q['id'] for q in cat['questions'] if q['is_active'] and q['id'] not in kept_ids)
    out.append(f'-- {len(off)} questions leave the active catalogue')
    for k in range(0, len(off), 200):
        chunk = off[k:k + 200]
        out.append('update public.questions set is_active = false, content_version = content_version + 1 where id in (\n  '
                   + ',\n  '.join(', '.join(B.s_(x) for x in chunk[j:j + 8]) for j in range(0, len(chunk), 8)) + ');')
    # The starter sequence (daily_rank 1-14, a new couple's first days): the jury's best light, open, everyday
    # questions from free topics.
    # Neşter III: two per weekday theme, so a new couple's first two weeks keep the theme the status line names.
    daily = [q for q in kept if q['game'] == 'daily']
    pool = sorted(
        [q for q in daily if B.PACKS[q['pack']][0] == 0 and int(q['meta'].get('depth', 2)) <= 2
         and q['pack'] not in ('kayin_aile', 'dugun_nisan', 'para', 'para_hayat', 'kariyer', 'evlilik', 'kiskanclik',
                               'sinirlar', 'onarim_baglanma', 'aile', 'gelenek_degerler', 'birlikte_yasam', 'uzak_mesafe')],
        key=lambda q: (-(q['score']['M'] + q['score']['K'] + q['score']['min']), q['id']))
    arc = [('support', 'responsiveness'), ('curiosity', 'self_disclosure'), ('play',), ('appreciation',),
           ('capitalization',), ('self_expansion', 'autonomy'), ('shared_meaning', 'repair')]
    starters = []
    for group in arc:
        starters += [q for q in pool if q['meta'].get('construct') in group and q not in starters][:2]
    starters += [q for q in pool if q not in starters][:14 - len(starters)]
    rank_of = {q['id']: i + 1 for i, q in enumerate(starters)}
    cols = ('id, pack_id, game_type_id, format, prompt, options, scale_labels, tone, daily_rank, is_active, presentation, '
            'construct, depth, risk, target_effect, cultural_tags, followup_type, evidence_ids, follow_up, locales, intensity, thread')
    # Neşter IV round 3: the thread of each Bugün item (tool/v120/q4/threads/<topic>.tsv)
    thread_of = {}
    for path in sorted((ROOT / 'tool/v120/q4/threads').glob('*.tsv')):
        for row in csv.reader(open(path), delimiter='\t'):
            if len(row) >= 2 and row[0] != 'id' and re.match(r'^[a-z0-9_]{2,40}$', row[1].strip()):
                thread_of[row[0].strip()] = row[1].strip()
    vals, rank = [], 9000
    for q in kept:
        m, tt = q['meta'], q['t']
        fmt = GAME[q['game']][0]
        d = q['game'] == 'daily'
        opts = None
        if q['game'] == 'red_green':
            opts = [{'id': k, 'label': {'tr': lab}} for k, lab in B.FLAGS]
        elif tt['o']:
            opts = [{'id': 'ab'[i], 'label': {'tr': tt['o'][i]}} for i in range(2)]
        tone = B.tone_of(q)
        if d:
            rank += 1
        dr = rank_of.get(q['id'], rank) if d else None
        depth = int(m.get('depth', 2))
        vals.append('  (' + ', '.join([
            B.s_(q['id']), B.s_(q['pack']), 'null' if d else B.s_(q['game']), B.s_(fmt), B.lit({'tr': tt['p']}),
            B.lit(opts) if opts else 'null', 'null', B.s_(tone), str(dr) if d else 'null', 'true',
            "'question'" if d else 'null', B.s_(m['construct']), str(depth), B.s_('R1' if depth >= 3 else 'R0'),
            B.s_(m.get('te', 'merak')), "'{}'::text[]", B.s_(m.get('fu', 'curiosity')), B.arr(B.item_ev(q)),
            B.lit({'tr': q['fu']}) if q.get('fu') else 'null', "array['tr']", "'low'" if tone == 'flirty' else 'null',
            B.s_(thread_of.get(q['id']) or m.get('thread'))]) + ')')
    out.append(f'\n-- {len(kept)} questions ({len(starters)} of them the starter sequence)')
    for k in range(0, len(vals), 300):
        out.append(f'insert into public.questions ({cols}) values\n' + ',\n'.join(vals[k:k + 300])
                   + '\non conflict (id) do update set pack_id = excluded.pack_id, game_type_id = excluded.game_type_id,\n'
                   '  format = excluded.format, prompt = excluded.prompt, options = excluded.options, tone = excluded.tone,\n'
                   '  daily_rank = excluded.daily_rank, is_active = true, construct = excluded.construct, depth = excluded.depth,\n'
                   '  follow_up = excluded.follow_up, thread = excluded.thread, content_version = public.questions.content_version + 1;')
    out.append(f'\n-- {len(tg)} things to do together tonight')
    tv = []
    for i, r in enumerate(tg):
        m = r['meta']
        tv.append('  (' + ', '.join([B.s_(r['id']), B.lit({'tr': r['title']}), B.lit({'tr': r['body']}), m['minutes'],
                                     B.s_(m['setting']), 'true' if m['photo'] == 'yes' else 'false',
                                     B.s_(m.get('construct')), B.s_(m.get('kind', 'konus')),
                                     'true' if m.get('remote') == 'yes' else 'false', B.s_(m.get('motif', 'diger')),
                                     str(i + 1)]) + ')')
    if tv:
        out.append('insert into public.together_ideas (id, title, body, minutes, setting, photo, construct, kind, remote, motif, sort_order) values\n'
                   + ',\n'.join(tv) + '\non conflict (id) do update set title = excluded.title, body = excluded.body,\n'
                   '  minutes = excluded.minutes, setting = excluded.setting, photo = excluded.photo, kind = excluded.kind,\n'
                   '  remote = excluded.remote, motif = excluded.motif, sort_order = excluded.sort_order, is_active = true;')
        out.append('update public.together_ideas set is_active = false where is_active and id not in ('
                   + ', '.join(B.s_(r['id']) for r in tg) + ');')
    out.append('\ncommit;\n')
    return '\n'.join(out)


if __name__ == '__main__':
    main()
