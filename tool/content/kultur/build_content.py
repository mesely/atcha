#!/usr/bin/env python3
"""Builds the culture pack and the content metadata into SQL.

Inputs
  tool/content/kultur/<pack>.json      480 new questions (validate_kultur.py)
  tool/content/kultur/critic_*.json    editor fixes applied on top (P0/P1/P2)
  tool/content/metadata/g1..g4.json    construct/risk/... for the 985 live rows
Outputs (regenerated; never hand-edit)
  supabase/migrations/20261009000400_kultur_paketi.sql   packs + questions
  supabase/migrations/20261009000500_content_tags.sql    metadata for live rows
  supabase/seed.sql                                      the same, between markers

Rules: no live id, option id, option order or English text changes except the
named safety fixes below; daily items of risk R2 leave the daily pool
(daily_rank null); culture daily items interleave from rank 15 so about one
day in three is cultural without renumbering existing rows.
"""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
KULTUR = ROOT / 'tool/content/kultur'
META = ROOT / 'tool/content/metadata'
SEED = ROOT / 'supabase/seed.sql'
MIG_PACK = ROOT / 'supabase/migrations/20261009000400_kultur_paketi.sql'
MIG_TAGS = ROOT / 'supabase/migrations/20261009000500_content_tags.sql'

PACKS = [  # id, title tr/en, description tr/en, tone, premium, sort, art
    ('kayin_aile', ('Aileler & Kayınlar', 'Families & In-laws'),
     ('İki aile, bir çift: ziyaretler, bayramlar, sınırlar ve sevdiğimiz gelenekler.',
      'Two families, one couple: visits, holidays, boundaries and the traditions we love.'),
     'deep', False, 160, 'tea'),
    ('sinirlar', ('Sınırlar & Kıskançlık', 'Boundaries & Jealousy'),
     ('Telefon, sosyal medya, arkadaşlar ve kendi alanın: neyin bize iyi geldiğini konuşun.',
      'Phones, social media, friends and your own space: talk about what works for you.'),
     'deep', False, 170, 'book'),
    ('bizim_evde', ('Bizim Evde', 'At Home, Turkish Style'),
     ('Çay, kahvaltı, misafir, ev işleri ve kumanda: ev hayatının küçük meseleleri.',
      'Tea, breakfast, guests, chores and the remote: the small matters of home life.'),
     'light', False, 180, 'cooking'),
    ('dugun_nisan', ('Söz, Nişan, Düğün', 'Engagement & Wedding'),
     ('Kız istemeden halaya, hayalinizdeki ya da yaşadığınız düğün üzerine.',
      'From the proposal visit to the halay: the wedding you dream of or remember.'),
     'light', True, 190, 'dance'),
    ('gelenek_degerler', ('Gelenekler & Değerler', 'Traditions & Values'),
     ('Bayramlar, memleket, inançlar ve çocuklarımıza aktarmak istediklerimiz.',
      'Holidays, hometowns, beliefs and what we want to pass on.'),
     'light', True, 200, 'dessert'),
    ('para_hayat', ('Para & Hayat Düzeni', 'Money & Life'),
     ('Hesap, birikim, ev, iş ve aile: suçlamadan, birlikte konuşmak için.',
      'Bills, savings, home, work and family: to talk it through together, without blame.'),
     'deep', True, 210, 'gift'),
]
FREE_ORDER = ['kayin_aile', 'sinirlar', 'bizim_evde']
PREMIUM_ORDER = ['dugun_nisan', 'gelenek_degerler', 'para_hayat']

EVIDENCE = {
    'curiosity': ['aron_1997'], 'self_disclosure': ['collins_miller_1994', 'laurenceau_1998'],
    'responsiveness': ['laurenceau_1998'], 'capitalization': ['gable_2004'], 'appreciation': ['algoe_2010'],
    'self_expansion': ['aron_2000'], 'empathic_accuracy': ['sened_2017', 'simpson_2003'],
    'sexual_communication': ['mallory_2022'], 'family_boundaries': ['oselemis_2024'],
    'repair': ['kernova_2025'], 'shared_meaning': [], 'play': [],
}
FOLLOWUP = {'capitalization': 'capitalize', 'responsiveness': 'validate', 'repair': 'validate',
            'family_boundaries': 'validate', 'play': 'none', 'self_expansion': 'action'}
EFFECT = {'curiosity': 'merak', 'self_disclosure': 'yakınlık', 'responsiveness': 'duyarlılık',
          'capitalization': 'neşe', 'appreciation': 'takdir', 'self_expansion': 'hayal',
          'empathic_accuracy': 'merak', 'sexual_communication': 'flört', 'family_boundaries': 'duyarlılık',
          'repair': 'onarım', 'shared_meaning': 'hayal', 'play': 'neşe'}

# Safety fixes from the metadata audit (tool/content/metadata, report 2 critical fails).
LIVE_FIXES = {
    'who_flortoz_01': {'prompt': {'tr': 'Hangimiz öbürüne daha çok kur yapar?',
                                  'en': 'Which of us flirts with the other more?'}},
}
# Editor risk calls after the critic fixes (critic_*.json give the reasons).
RISK_OVERRIDES = {
    'k_sn_tot_03': 'R0',   # now a light personal-space preference
    'k_be_rg_05': 'R1',    # spare key, rewritten without the family-intrusion edge
    'k_dn_tot_07': 'R0',   # wedding favours instead of wedding-vs-registry
    'k_ph_wwyd_06': 'R2',  # shared savings into a partner's business
}
LIVE_DEACTIVATE = {
    'rg_kiskanclik_03',  # Asking for a partner's location at all times: control, not a preference.
    'rg_aile_04',        # Report 2's own bad example: a red/green verdict on closeness to family.
}

SEED_BEGIN = '-- >>> generated: Türk kültürü paketi + içerik etiketleri (tool/content/kultur/build_content.py)'
SEED_END = '-- <<< generated'


def q(s):
    return "'" + s.replace("'", "''") + "'"


def j(v):
    return 'null' if v is None else q(json.dumps(v, ensure_ascii=False)) + '::jsonb'


def arr(v):
    return "'{}'::text[]" if not v else 'array[' + ', '.join(q(x) for x in v) + ']::text[]'


def load_culture():
    items = {}
    for pack, *_ in PACKS:
        for r in json.load(open(KULTUR / f'{pack}.json')):
            r['pack_id'] = pack
            items[r['id']] = r
    dropped = set()
    for path in sorted(KULTUR.glob('critic_*.json')):
        for c in json.load(open(path)):
            if c['id'] not in items:
                raise SystemExit(f"{path.name}: unknown id {c['id']}")
            if c.get('drop'):
                dropped.add(c['id'])
                continue
            fix = c.get('fix') or {}
            r = items[c['id']]
            for key in ('prompt', 'options', 'scale_labels'):
                if fix.get(key) is not None:
                    if key == 'options' and [o['id'] for o in fix['options']] != [o['id'] for o in r['options']]:
                        raise SystemExit(f"{c['id']}: critic changed option ids/order")
                    r[key] = fix[key]
    for d in dropped:
        del items[d]
    for rid, risk in RISK_OVERRIDES.items():
        if rid in items:
            items[rid]['risk'] = risk
    return items, dropped


def culture_rows(items):
    # Interleave daily ranks: free packs on odd ranks from 15, premium on even
    # ranks from 16; ties with older items break by id ('k_' sorts after 'd_').
    rank = {}
    for order, start in ((FREE_ORDER, 15), (PREMIUM_ORDER, 16)):
        lanes = [[r for r in items.values() if r['pack_id'] == p and r['game_type_id'] is None] for p in order]
        seq, i = [], 0
        while any(lanes):
            lane = lanes[i % len(lanes)]
            if lane:
                seq.append(lane.pop(0))
            i += 1
        for n, r in enumerate(seq):
            rank[r['id']] = start + 2 * n
    out = []
    for r in items.values():
        c = r['construct']
        out.append('  (' + ', '.join([
            q(r['id']), q(r['pack_id']), q(r['game_type_id']) if r['game_type_id'] else 'null', q(r['format']),
            j(r['prompt']), j(r.get('options')), j(r.get('scale_labels')), q(r['tone']),
            str(rank[r['id']]) if r['id'] in rank else 'null', 'true',
            q(r['presentation']) if r.get('presentation') else 'null',
            q(c), str(r['depth']), q(r['risk']), q(EFFECT[c]), arr(r.get('cultural_tags')),
            q(FOLLOWUP.get(c, 'curiosity')), arr(EVIDENCE[c]),
        ]) + ')')
    return out


def pack_sql():
    rows = []
    for pid, title, desc, tone, premium, sort, art in PACKS:
        rows.append(f"  ({q(pid)}, {j({'tr': title[0], 'en': title[1]})}, {j({'tr': desc[0], 'en': desc[1]})}, "
                    f"{q(tone)}, {'true' if premium else 'false'}, {sort}, true, {q(art)})")
    return ('insert into public.content_packs (id, title, description, tone, is_premium, sort_order, is_active, art) values\n'
            + ',\n'.join(rows))


QCOLS = ('id, pack_id, game_type_id, format, prompt, options, scale_labels, tone, daily_rank, is_active, '
         'presentation, construct, depth, risk, target_effect, cultural_tags, followup_type, evidence_ids')


def live_tags():
    meta = {}
    for g in ('g1', 'g2', 'g3', 'g4'):
        meta.update(json.load(open(META / f'{g}.json')))
    rows = []
    for qid, m in sorted(meta.items()):
        c = m['construct']
        risk = 'R0' if qid in LIVE_FIXES else m['risk']  # the fix removes the reason for R1
        rows.append('  (' + ', '.join([
            q(qid), q(c), str(m['depth']), q(risk), q(m.get('target_effect') or EFFECT[c]),
            arr(m.get('cultural_tags')), q(m['intensity']) if m.get('intensity') else 'null',
            q(m.get('followup_type') or FOLLOWUP.get(c, 'curiosity')), arr(EVIDENCE[c]),
        ]) + ')')
    return meta, rows


def tags_sql(rows):
    fixes = []
    for qid, f in LIVE_FIXES.items():
        fixes.append(f"update public.questions set prompt = {j(f['prompt'])}, content_version = 2 where id = {q(qid)};")
    for qid in sorted(LIVE_DEACTIVATE):
        fixes.append(f"update public.questions set is_active = false where id = {q(qid)};")
    return '\n'.join([
        'update public.questions q set construct = v.construct, depth = v.depth, risk = v.risk,',
        '  target_effect = v.target_effect, cultural_tags = v.cultural_tags, intensity = v.intensity,',
        '  followup_type = v.followup_type, evidence_ids = v.evidence_ids',
        'from (values',
        ',\n'.join(rows),
        ') as v(id, construct, depth, risk, target_effect, cultural_tags, intensity, followup_type, evidence_ids)',
        'where q.id = v.id;',
        '-- R2 items leave the daily pool; they stay in their packs and rounds.',
        "update public.questions set daily_rank = null where game_type_id is null and risk = 'R2' and daily_rank is not null;",
        *fixes,
    ])


def main():
    items, dropped = load_culture()
    rows = culture_rows(items)
    meta, tag_rows = live_tags()
    packs = pack_sql()
    questions = (f'insert into public.questions ({QCOLS}) values\n' + ',\n'.join(rows))
    MIG_PACK.write_text('\n'.join([
        '-- Türk kültürü paketi: six packs, ' + str(len(rows)) + ' questions written for couples in Türkiye',
        '-- (families and in-laws, boundaries, home life, weddings, traditions, money).',
        '-- Generated by tool/content/kultur/build_content.py from tool/content/kultur/*.json;',
        '-- the same rows live in supabase/seed.sql. New ids only; nothing existing changes.',
        '-- Culture daily questions interleave from rank 15 (about one day in three).',
        '',
        packs + '\non conflict (id) do nothing;',
        '',
        questions + '\non conflict (id) do nothing;',
        '',
    ]))
    MIG_TAGS.write_text('\n'.join([
        '-- Science and safety metadata for the live catalog (columns: 20261009000200).',
        '-- Generated by tool/content/kultur/build_content.py from tool/content/metadata/*.json',
        '-- (risk R0–R3, construct, depth, follow-up, evidence; report 2 of',
        '-- docs/research/deep-research-2026-10). Two safety fixes from the audit:',
        '-- who_flortoz_01 now asks about flirting with each other; rg_kiskanclik_03 (asking for a',
        '-- partner\'s location at all times) and rg_aile_04 (a red/green verdict on calling your',
        '-- family) are retired: a binary flag on those is control or judgement, not a preference.',
        '',
        tags_sql(tag_rows),
        '',
    ]))
    seed = SEED.read_text()
    block = '\n'.join([
        SEED_BEGIN,
        packs + '\non conflict (id) do update set\n  title = excluded.title, description = excluded.description, tone = excluded.tone,\n'
        '  is_premium = excluded.is_premium, sort_order = excluded.sort_order, is_active = excluded.is_active, art = excluded.art;',
        '',
        questions + '\non conflict (id) do update set\n  pack_id = excluded.pack_id, game_type_id = excluded.game_type_id, format = excluded.format,\n'
        '  prompt = excluded.prompt, options = excluded.options, scale_labels = excluded.scale_labels, tone = excluded.tone,\n'
        '  daily_rank = excluded.daily_rank, is_active = excluded.is_active, presentation = excluded.presentation,\n'
        '  construct = excluded.construct, depth = excluded.depth, risk = excluded.risk, target_effect = excluded.target_effect,\n'
        '  cultural_tags = excluded.cultural_tags, followup_type = excluded.followup_type, evidence_ids = excluded.evidence_ids;',
        '',
        tags_sql(tag_rows),
        SEED_END,
        '',
    ])
    if SEED_BEGIN in seed:
        a = seed.index(SEED_BEGIN)
        b = seed.index(SEED_END, a) + len(SEED_END) + 1
        seed = seed[:a] + block + seed[b:]
    else:
        anchor = '-- Content integrity checks'
        a = seed.index(anchor)
        seed = seed[:a] + block + '\n' + seed[a:]
    # Integrity checks cover the new packs too.
    seed = re.sub(r"v_packs text\[\] := array\[([^\]]*)\]",
                  lambda m: 'v_packs text[] := array[' + ', '.join(
                      dict.fromkeys([x.strip() for x in m.group(1).split(',')] + [q(p[0]) for p in PACKS])) + ']',
                  seed, count=1)
    SEED.write_text(seed)
    print(json.dumps({'culture_questions': len(rows), 'dropped': sorted(dropped), 'tagged_live': len(meta)}))


if __name__ == '__main__':
    main()
