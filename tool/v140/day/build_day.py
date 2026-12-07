#!/usr/bin/env python3
"""Atcha 1.4 — the day's question bank (Bugün'ün sorusu).

Every active day question on prod (questions with game_type_id null and daily_rank set) and every draft was read
by a strict judge panel (review_day.json); only what reaches 90 ships. tool/v140/day/bank.txt is the whole day bank
after this migration: each line is unchanged (judged 90+), rewritten (same id, new wording; old v120_* ids are
updated in place) or new. Old day questions not in the bank leave the active catalogue.

Inputs
  tool/v140/day/audit.tsv   id, pack, thread, depth, daily_rank, score, prompt, note (prod snapshot + our score)
  tool/v140/day/bank.txt    the day bank (format in the file header)
  <snapshot dir>/../review_day.json   the judge panel's scores of the previous round
  supabase/migrations/202612*.sql   the cards other 1.4 migrations add (joined to the near-duplicate pool)
  <snapshot dir>            prod_q.json and prod_g.json: every active question and guide on prod, dumped with
                              supabase db query --linked -o json "select id, pack_id, coalesce(game_type_id,'daily') g,
                                prompt->>'tr' p, follow_up->>'tr' fu from public.questions where is_active"
                              supabase db query --linked -o json "select id, pack_id, title->>'tr' t, steps
                                from public.guides where is_active"

usage
  build_day.py <snapshot dir> --check     validate and list near-duplicates, write nothing
  build_day.py <snapshot dir>             validate, then write the migration and tool/v140/day/day.json
"""
import difflib, json, re, sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
HERE = ROOT / 'tool/v140/day'
OUT = ROOT / 'supabase/migrations/20261208000500_v140_day_bank.sql'
BAR = 90
FINAL_BAR = 85   # the calibrated final panel (cday.json): what ships
MIN_PER_PACK = 5
# when a starter (daily_rank 1..14) is cut, its rank goes to the best kept light question of a free, non-flirty
# topic, one topic at a time, topics without a starter first
STARTER_PACKS = ['bizim_evde', 'eglenceli', 'romantik', 'anilar', 'takdir_minnet', 'iyi_haber', 'gunluk', 'derin']
FIRST_RANK = 9200

ABBR = {'aile': 'ai', 'anilar': 'an', 'arzu': 'ar', 'birlikte_yasam': 'bl', 'bizim_evde': 'be', 'cesur_gece': 'cg',
        'derin': 'dr', 'dokunus': 'dk', 'dugun_nisan': 'dn', 'eglenceli': 'eg', 'evlilik': 'ev', 'flortoz': 'fl',
        'gelecek': 'gl', 'gelenek_degerler': 'gd', 'gunluk': 'gn', 'iletisim': 'il', 'iyi_haber': 'ih', 'kariyer': 'kr',
        'kayin_aile': 'ka', 'kiskanclik': 'kk', 'onarim_baglanma': 'ob', 'para': 'pa', 'para_hayat': 'ph',
        'romantik': 'ro', 'sinirlar': 'si', 'sosyal_hayat': 'sh', 'takdir_minnet': 'tm', 'uzak_mesafe': 'um',
        'yakinlik': 'yk', 'yanimda': 'ym'}
FLIRTY = {'arzu', 'cesur_gece', 'flortoz', 'yakinlik'}
DEEP = {'derin', 'iletisim', 'yanimda'}
THREADS = {
    'anilar': 'beklenmedik_anlar bize_hatirlatanlar ilk_zamanlar unutulmaz_gunler zamanla_biz',
    'arzu': 'arzuyu_konusmak bas_basa_gece cekicilik opucuk ozlem_bekleyis',
    'cesur_gece': 'guven istek_fisilti macera_kacamak oyun_rol yakinken yeni_denemek',
    'derin': 'dunden_bugune huzur_ve_ev_hissi icimizden_gecenler seni_sekillendirenler zor_gunler_ve_cesaret',
    'dokunus': 'bizim_dokunusumuz dokunusun_dili el_ele kanepe_uyku oyunbaz_dokunus sarilma',
    'eglenceli': 'birlikte_macera gulme_halleri ic_cocuk sakalar_ve_iddialar tuhafliklarimiz',
    'flortoz': 'bakislar_ve_isaretler cekicilik_ve_iltifat ilk_kivilcim mesajlasma oyunbaz_kur romantik_jestler',
    'gelecek': 'bizim_adetlerimiz cesaret_ve_destek hayallerimiz onumuzdeki_yil yeni_bir_ugras yillar_sonra_biz',
    'iletisim': 'anlasmazlik_ve_yumusama anlatirken_dinlerken bizim_dilimiz gun_icinden_paylasmak satir_aralari '
                'uzun_sohbetler',
    'iyi_haber': 'beklenti_heyecan kucuk_sevincler kutlamak mujde_vermek sevinc_anilari sevince_ortak_olmak',
    'romantik': 'bas_basa_zaman bizim_hikayemiz hayranlik jest_surpriz kucuk_rituellerimiz sevildigini_hissetmek',
    'sosyal_hayat': 'arkadas_cevremiz davetler dostluklar grup_keyfi kalabalikta_biz sosyal_enerji',
    'takdir_minnet': 'gorulen_emek hediye_jest iyi_ki kucuk_iyilikler sende_sevdigim senden_bana_gecen tesekkur_etmek',
    'uzak_mesafe': 'aramalarimiz bu_donem_ve_sonrasi gunun_icinden iki_sehir kavusma ozlem_ve_veda uzaktan_ozen',
    'yakinlik': 'acilmak bakislar gece_uyku ilk_adim tatli_sozler yan_yana',
    'yanimda': 'icini_acmak iyi_gelen_teselli moral_bozukken yalniz_degilim yorgunluk_ve_mola zor_anda_cesaret',
}
THREADS = {k: set(v.split()) for k, v in THREADS.items()}
CONSTRUCTS = {'curiosity', 'self_disclosure', 'responsiveness', 'capitalization', 'appreciation', 'self_expansion',
              'empathic_accuracy', 'repair', 'sexual_communication', 'shared_meaning', 'family_boundaries', 'play',
              'support', 'autonomy'}
EFFECT = {  # construct -> (target_effect, followup_type)
    'play': ('neşe', 'curiosity'), 'shared_meaning': ('yakınlık', 'curiosity'), 'appreciation': ('takdir', 'validate'),
    'self_disclosure': ('yakınlık', 'curiosity'), 'self_expansion': ('hayal', 'curiosity'),
    'capitalization': ('neşe', 'capitalize'), 'curiosity': ('merak', 'curiosity'), 'support': ('destek', 'action'),
    'responsiveness': ('duyarlılık', 'validate'), 'repair': ('onarım', 'validate'),
    'empathic_accuracy': ('merak', 'curiosity'), 'sexual_communication': ('flört', 'curiosity'),
    'autonomy': ('merak', 'curiosity'), 'family_boundaries': ('merak', 'curiosity')}
EVIDENCE = {
    'appreciation': ['algoe_2010', 'algoe_2012'], 'capitalization': ['gable_2004', 'reis_2010'],
    'self_disclosure': ['collins_miller_1994', 'laurenceau_1998'], 'responsiveness': ['laurenceau_1998'],
    'curiosity': ['aron_1997', 'kashdan_2004'], 'self_expansion': ['aron_2000'], 'repair': ['gottman_1998'],
    'sexual_communication': ['mallory_2022', 'montesi_2011'], 'family_boundaries': ['bryant_2001'],
    'support': ['feeney_2004', 'maisel_2009'], 'autonomy': ['deci_2006'], 'shared_meaning': ['fiese_2002'],
    'play': [], 'empathic_accuracy': []}
HEARTS = {'min': 'Hiç katılmıyorum', 'max': 'Tamamen katılıyorum'}
FMT = {'t': 'text', 'c': 'choice', 'b': 'binary', 'r': 'rank', 'h': 'scale'}
BANNED = re.compile(r'partner|tahmin et|mutlaka|zorunda|acele yok|mühürlendi|bekleniyor|sevgi dili|toksik|'
                    r'\b\d+\s*(dakika|soru|adım)\b', re.I)
IMPERATIVE_END = re.compile(r'(?:^|[.!?…]\s+|\s)(anlat|yaz|söyle|paylaş|düşün|hatırla|seç|sırala|bak|yap|dene|'
                            r'anlatın|yazın|söyleyin|paylaşın|düşünün|seçin|sıralayın|yapın|konuşun)\s*[.!]?$', re.I)


SQL_ROW = re.compile(r"^\s*\('([^']+)', '[^']+', '?([a-z_]+|null)'?, '?[a-z]+'?, \$j\$(\{.*?\})\$j\$", re.M)


def rows_of(path):
    data = json.loads(Path(path).read_text())
    return data['rows'] if isinstance(data, dict) else data


def load_audit():
    lines = (HERE / 'audit.tsv').read_text().rstrip('\n').split('\n')
    keys = lines[0].split('\t')
    return [dict(zip(keys, l.split('\t'))) for l in lines[1:]]


def load_bank():
    items, pack, seen = [], None, set()
    for n, line in enumerate((HERE / 'bank.txt').read_text().split('\n'), 1):
        if line.startswith('## '):
            pack = line[3:].strip()
            assert pack in ABBR, f'line {n}: unknown pack {pack}'
            continue
        if not line.strip() or line.startswith('#'):
            continue
        parts = [p.strip() for p in line.split(' | ')]
        assert len(parts) == 7, f'line {n}: {len(parts)} fields'
        qid, status, thread, depth, construct, score, prompt = parts
        assert qid not in seen, f'line {n}: {qid} twice'
        seen.add(qid)
        rank = None
        if 'rank=' in score:
            score, r = score.split()
            rank = int(r.split('=')[1])
        items.append(dict(line=n, pack=pack, id=qid, status=status, fmt='text', old=qid.startswith('v120_'),
                          thread=None if thread == '-' else thread, depth=int(depth), construct=construct,
                          score=int(score), rank=rank, prompt=prompt, options=[], follow=None))
    return items


def check(items, audit, review, prev):
    probs = []
    for q in items:
        where = f"{q['id']} (line {q['line']})"
        if q['status'] not in ('unchanged', 'rewritten', 'new'):
            probs.append(f'{where}: status {q["status"]}')
        if q['score'] < BAR:
            probs.append(f'{where}: our own score {q["score"]} is under the bar')
        if q['old']:
            a = audit.get(q['id'])
            if a is None or a['pack'] != q['pack']:
                probs.append(f'{where}: not an old day question of {q["pack"]}')
            elif q['status'] == 'new' or (q['status'] == 'unchanged') != (a['prompt'] == q['prompt']):
                probs.append(f'{where}: status {q["status"]} does not match the prod text')
            if a is not None and int(a['daily_rank']) <= 14 and q['rank'] is not None:
                probs.append(f'{where}: an old starter keeps its own rank')
        elif not q['id'].startswith(f"d140_{ABBR[q['pack']]}_"):
            probs.append(f'{where}: id prefix')
        elif q['status'] == 'new' and q['id'] in prev:
            probs.append(f'{where}: a new idea needs an id the judges have not seen')
        elif q['status'] != 'new' and q['id'] not in prev:
            probs.append(f'{where}: {q["status"]} but the judges never saw this id')
        elif q['status'] != 'new' and (q['status'] == 'unchanged') != (prev[q['id']] == q['prompt']):
            probs.append(f'{where}: status {q["status"]} does not match the judged text')
        r = review.get(q['id'])
        if q['status'] == 'unchanged' and (r is None or r['score'] < BAR or r.get('dup_of')):
            probs.append(f'{where}: unchanged but the judges gave {r and r["score"]}')
        if q['construct'] not in CONSTRUCTS:
            probs.append(f'{where}: construct {q["construct"]}')
        if q['depth'] not in (1, 2, 3):
            probs.append(f'{where}: depth {q["depth"]}')
        if (q['pack'] in THREADS) != (q['thread'] is not None) or (q['thread'] and q['thread'] not in THREADS[q['pack']]):
            probs.append(f'{where}: thread {q["thread"]} for {q["pack"]}')
        if BANNED.search(q['prompt']):
            probs.append(f'{where}: banned wording')
        if IMPERATIVE_END.search(q['prompt']):
            probs.append(f'{where}: ends on a command')
        if q['rank'] is not None and (q['pack'] in FLIRTY or q['depth'] > 1):
            probs.append(f'{where}: a starter must be light')
    for rid, r in review.items():
        if r['score'] < BAR or r.get('dup_of'):
            if any(q['id'] == rid and q['status'] == 'unchanged' for q in items):
                probs.append(f'{rid}: judged {r["score"]} and still unchanged')
    return probs


def norm(s):
    return re.sub(r'\s+', ' ', re.sub(r'[^\w\s]', ' ', s.lower(), flags=re.U)).strip()


STOP = {'bir', 'bu', 'mi', 'mı', 'mu', 'mü', 've', 'da', 'de', 'ne', 'en', 'çok', 'daha', 'ile', 'için', 'gibi', 'her',
        'o', 'ben', 'sen', 'biz', 'sana', 'bana', 'beni', 'seni', 'bize', 'hangisi', 'hangimiz', 'sırala', 'partnerin',
        'partnerine', 'partnerini', 'partnerinin', 'var', 'olsa', 'olur', 'olurdu', 'sence', 'şey'}


def core(s):
    return ' '.join(w for w in norm(s).split() if w not in STOP)


def stems(s):
    return {w[:5] for w in norm(s).split() if w not in STOP and len(w) > 2}


def dups(pool, mine):
    """Near-duplicates (the Neşter II rule of tool/v120/build_bar.py: same core, difflib ≥ 0.78, or stem Jaccard
    ≥ 0.6 over at least four stems) of each of `mine` against `pool` and the ones before it."""
    seen = [(i, w, core(p), stems(p), p) for i, w, p in pool]
    hits = []
    for i, w, p in mine:
        nc, ns = core(p), stems(p)
        for oid, ow, oc, os_, op in seen:
            jac = len(ns & os_) / max(1, len(ns | os_))
            if jac < 0.34 and nc != oc:
                continue
            r = difflib.SequenceMatcher(None, nc, oc).ratio()
            if nc == oc or r >= 0.78 or (jac >= 0.6 and len(ns) >= 4):
                hits.append(f'DUP {i} ~ {oid} ({ow}) r={r:.2f} j={jac:.2f}: {p}  |  {op}')
                break
        seen.append((i, w, nc, ns, p))
    return hits


def lit(obj):
    s = json.dumps(obj, ensure_ascii=False)
    assert '$j$' not in s
    return f'$j${s}$j$::jsonb'


def q_(v):
    return 'null' if v is None else "'" + str(v).replace("'", "''") + "'"


def effect_of(q):
    eff, fu_type = EFFECT[q['construct']]
    if q['pack'] in FLIRTY:
        eff = 'flört' if q['construct'] in ('play', 'sexual_communication', 'appreciation') else eff
    return eff, fu_type


def row_sql(q):
    eff, fu_type = effect_of(q)
    tone = tone_of(q)
    opts = None
    if q['fmt'] in ('choice', 'binary', 'rank'):
        opts = [{'id': 'abcdef'[k], 'label': {'tr': o}} for k, o in enumerate(q['options'])]
    labels = None
    if q['fmt'] == 'scale':
        lo, hi = q['options'] if q['options'] else (HEARTS['min'], HEARTS['max'])
        labels = {'kind': 'hearts', 'min': {'tr': lo}, 'max': {'tr': hi}}
    ev = EVIDENCE[q['construct']]
    return '  (' + ', '.join([
        q_(q['id']), q_(q['pack']), 'null', q_(q['fmt']), lit({'tr': q['prompt']}),
        lit(opts) if opts else 'null', lit(labels) if labels else 'null', q_(tone), str(q['daily_rank']), 'true',
        "'question'", q_(q['construct']), str(q['depth']), "'R0'", q_(eff), "'{}'::text[]", q_(fu_type),
        ("array[" + ', '.join(q_(e) for e in ev) + "]::text[]") if ev else "'{}'::text[]",
        lit({'tr': q['follow']}) if q['follow'] else 'null', "array['tr']",
        "'low'" if q['pack'] in FLIRTY else 'null', q_(q['thread'])]) + ')'


def tone_of(q):
    return 'flirty' if q['pack'] in FLIRTY else 'deep' if (q['pack'] in DEEP or q['depth'] == 3) else 'light'


def build_sql(cut_old, rewritten, new):
    out = ['''-- Atcha 1.4 — the day's question: one strong question for every topic, every day.
-- Every day question was read by a panel of strict Turkish editors (bond, natural Turkish, clarity, feeling or
-- fun, originality, a real conversation afterwards, a fitting format); only what reaches 90/100 stays. The best
-- ones are a small, everyday moment about the two of them that invites a story or a laugh. Old questions that
-- missed get new wording under the same id (answers and history keep pointing at them); the rest leave the
-- active catalogue (nothing is deleted). New questions bring each of the thirty topics to ten or more.
-- Generated by tool/v140/day/build_day.py from tool/v140/day/bank.txt.
begin;
''']
    out.append(f'-- {len(cut_old)} day questions leave the active catalogue')
    ids = sorted(cut_old)
    out.append('update public.questions set is_active = false, content_version = content_version + 1 where id in (')
    out.append(',\n'.join('  ' + ', '.join(q_(i) for i in ids[k:k + 6]) for k in range(0, len(ids), 6)) + ');')
    out.append('')
    out.append(f'-- {len(rewritten)} day questions get new wording under the same id')
    out.append('update public.questions q set prompt = v.prompt, construct = v.construct, depth = v.depth,')
    out.append('  thread = v.thread, tone = v.tone::public.tone, target_effect = v.target_effect, followup_type = v.followup_type,')
    out.append('  evidence_ids = v.evidence_ids, follow_up = null, is_active = true,')
    out.append('  content_version = q.content_version + 1')
    out.append('from (values')
    vals = []
    for q in rewritten:
        eff, fu_type = effect_of(q)
        ev = EVIDENCE[q['construct']]
        vals.append('  (' + ', '.join([q_(q['id']), lit({'tr': q['prompt']}), q_(q['construct']), str(q['depth']),
                                       q_(q['thread']) + '::text', q_(tone_of(q)), q_(eff), q_(fu_type),
                                       ("array[" + ', '.join(q_(e) for e in ev) + "]::text[]") if ev
                                       else "'{}'::text[]"]) + ')')
    out.append(',\n'.join(vals))
    out.append(') as v (id, prompt, construct, depth, thread, tone, target_effect, followup_type, evidence_ids)')
    out.append('where q.id = v.id;')
    out.append('')
    cols = ('id, pack_id, game_type_id, format, prompt, options, scale_labels, tone, daily_rank, is_active, '
            'presentation, construct, depth, risk, target_effect, cultural_tags, followup_type, evidence_ids, '
            'follow_up, locales, intensity, thread')
    by_pack = defaultdict(list)
    for q in new:
        by_pack[q['pack']].append(q)
    out.append(f'-- {len(new)} new day questions')
    for pack in sorted(by_pack):
        out.append(f'-- {pack}')
        out.append(f'insert into public.questions ({cols}) values')
        out.append(',\n'.join(row_sql(q) for q in by_pack[pack]))
        out.append('''on conflict (id) do update set pack_id = excluded.pack_id, format = excluded.format,
  prompt = excluded.prompt, options = excluded.options, scale_labels = excluded.scale_labels, tone = excluded.tone,
  daily_rank = excluded.daily_rank, is_active = true, presentation = excluded.presentation,
  construct = excluded.construct, depth = excluded.depth, follow_up = excluded.follow_up, thread = excluded.thread,
  intensity = excluded.intensity, content_version = public.questions.content_version + 1;''')
    out.append('\ncommit;\n')
    return '\n'.join(out)


def main():
    args = sys.argv[1:]
    snap = Path(args[0])
    audit = {a['id']: a for a in load_audit()}
    review = {r['id']: r for r in json.loads((snap.parent / 'review_day.json').read_text())}
    prev = {i: r['prompt'] for i, r in review.items() if i.startswith('d140_')}
    bank = load_bank()
    probs = check(bank, audit, review, prev)
    final = {r['id']: r for r in json.loads((snap.parent / 'cday.json').read_text())}
    missing = [q['id'] for q in bank if q['id'] not in final]
    if missing:
        probs.append(f'no final score for {missing}')
    for q in bank:
        f = final.get(q['id'], {})
        q['final'], q['final_note'], q['dup_of'] = f.get('score', 0), f.get('note'), f.get('dup_of') or None
    dropped = [q for q in bank if q['final'] < FINAL_BAR or q['dup_of']]
    bank = [q for q in bank if q['final'] >= FINAL_BAR and not q['dup_of']]
    in_bank = {q['id'] for q in bank}
    cut_old = {i for i in audit if i not in in_bank}
    rewritten = [q for q in bank if q['old'] and q['status'] == 'rewritten']
    new = [q for q in bank if not q['old']]
    rank = FIRST_RANK
    for q in new:
        q['daily_rank'] = q['rank'] if q['rank'] is not None else rank
        rank += q['rank'] is None
    for q in bank:
        if q['old']:
            q['daily_rank'] = int(audit[q['id']]['daily_rank'])
    taken = {q['daily_rank'] for q in bank if q['daily_rank'] <= 14}
    holders = {q['pack'] for q in bank if q['daily_rank'] <= 14}
    order = sorted(STARTER_PACKS, key=lambda p: (p in holders, STARTER_PACKS.index(p)))
    for r in sorted(set(range(1, 15)) - taken):
        for pack in order:
            cand = sorted((q for q in new if q['pack'] == pack and q['daily_rank'] > 14 and q['depth'] == 1),
                          key=lambda q: (-q['final'], q['id']))
            if cand:
                cand[0]['daily_rank'], cand[0]['rank'] = r, r
                order.remove(pack)
                break
    starters = Counter(q['daily_rank'] for q in bank if q['daily_rank'] <= 14)
    if sorted(starters) != list(range(1, 15)) or max(starters.values()) > 1:
        probs.append(f'the starter run needs ranks 1..14 once each: {sorted(starters.items())}')
    if len({q['prompt'] for q in bank}) != len(bank):
        probs.append('a prompt is written twice')

    # Near-duplicates against everything that stays active in the app: every game and day question on prod
    # (minus every old day question, whose text either leaves or changes), every guide title and step, the cards
    # other 1.4 migrations add, and the bank itself.
    pool = [(r['id'], r['g'], r['p']) for r in rows_of(snap / 'prod_q.json') if r['id'] not in audit and r['p']]
    pool += [(r['id'], 'follow_up', r['fu']) for r in rows_of(snap / 'prod_q.json')
             if r['id'] not in audit and r.get('fu')]
    for g in rows_of(snap / 'prod_g.json'):
        pool.append((g['id'], 'guide', g['t']))
        for k, s in enumerate(g['steps']):
            for key in ('prompt', 'body'):
                if isinstance(s.get(key), dict) and s[key].get('tr'):
                    pool.append((f"{g['id']}#{k}", 'guide', s[key]['tr']))
    for f in sorted((ROOT / 'supabase/migrations').glob('202612*.sql')):
        if f != OUT:
            for m in SQL_ROW.finditer(f.read_text()):
                pool.append((m.group(1), f'{f.stem[15:]}:{m.group(2)}', json.loads(m.group(3))['tr']))
    hits = dups(pool, [(q['id'], 'day', q['prompt']) for q in bank])

    counts = Counter(q['pack'] for q in bank)
    packs = sorted(ABBR)
    thin = [f'{p}={counts[p]}' for p in packs if counts[p] < MIN_PER_PACK]
    st = Counter(q['status'] for q in bank)
    print(f'old: {len(audit)} · unchanged {sum(q["old"] and q["status"] == "unchanged" for q in bank)} · '
          f'rewritten {len(rewritten)} · cut {len(cut_old)}')
    print(f'final cut (score < {FINAL_BAR} or a dup_of): {len(dropped)} dropped')
    print(f'bank: {len(bank)} · ' + ' · '.join(f'{k} {v}' for k, v in sorted(st.items())))
    print('starters:', ' '.join(f"{q['daily_rank']}={q['id']}" for q in sorted(bank, key=lambda q: q['daily_rank'])
                                 if q['daily_rank'] <= 14))
    print('per topic:', ' '.join(f'{p}={counts[p]}' for p in packs))
    for line in probs + hits:
        print(line)
    if thin:
        print('THIN:', ' '.join(thin))
    if probs or hits or thin:
        sys.exit(1)
    if '--check' in args:
        return
    OUT.write_text(build_sql(cut_old, rewritten, new))
    keys = ('id', 'status', 'pack', 'thread', 'fmt', 'depth', 'construct', 'daily_rank', 'prompt', 'score', 'final',
            'final_note')
    judge = {
        'bar': BAR,
        'final_bar': FINAL_BAR,
        'note': 'Every active day question after the migration. status: unchanged (judged 90+ last round, same '
                'text), rewritten (same id, new wording; a v120_* id is updated in place), new (a fresh idea). '
                'score is our own 0-100; judged is the panel score of the previous text, if any; final is the '
                'calibrated final panel (cday.json): only final >= 85 without a dup_of ships. dropped lists the bank '
                'items that missed it (none of them is active; an old prod id among them is switched off).',
        'items': [dict({k: q[k] for k in keys}, judged=review.get(q['id'], {}).get('score'),
                       was=(audit[q['id']]['prompt'] if q['old'] else prev.get(q['id']))
                       if q['status'] == 'rewritten' else None) for q in bank],
        'dropped': [{'id': q['id'], 'status': q['status'], 'pack': q['pack'], 'prompt': q['prompt'],
                     'final': q['final'], 'final_note': q['final_note'], 'dup_of': q['dup_of']} for q in dropped],
        'cut_old': [{'id': i, 'pack': audit[i]['pack'], 'prompt': audit[i]['prompt'],
                     'judged': review.get(i, {}).get('score')} for i in sorted(cut_old)],
        'per_topic': {p: counts[p] for p in packs},
    }
    (HERE / 'day.json').write_text(json.dumps(judge, ensure_ascii=False, indent=1) + '\n')
    print('wrote', OUT.relative_to(ROOT), 'and tool/v140/day/day.json')


if __name__ == '__main__':
    main()
