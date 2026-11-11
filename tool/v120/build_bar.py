#!/usr/bin/env python3
"""ATCHA 1.2 "Neşter II — Altın Çıta": the bank left by the first Neşter is read again against a much higher bar
(docs/release-1.2/ATCHA_1.2_NESTER.md §10). Only questions that make a couple say "ooo, güzel soru" stay.
Retired families: this_or_that, kac_kalp, bize_gore (and guess). red_green comes back as "Hangi Bayrak?":
three fixed flags (red / grey / green), a round of three weighty situations, each with a conversation line
(`talk:` in the content files, questions.follow_up) shown after the reveal.

Inputs
  tool/v120/bar/<pack>.tsv        one verdict per active question of that pack (catalogue after 20261108000600):
                                  id <TAB> verdict <TAB> codes <TAB> set <TAB> note
                                  verdict: keep | retag | rewrite | cut   (codes carry the bar score, e.g. M2 H2 Y1 O2 G2)
                                  codes:   rubric codes (C1..C10, R1..R7, K) — docs/release-1.2/ATCHA_1.2_NESTER.md §5
                                  set:     for retag only: `construct=<c> depth=<n>` (either or both)
  tool/v120/content2/*.txt        new rows (ids v120_n2_...), line format of tool/v112/build_content.py plus:
                                  `replaces=<old id>` on a rewrite (the old id must have verdict rewrite)
                                  games bize_gore (fixed 3 options), fark_ettim (text), merdiven (text)
  catalog.json                    `node tool/v112/dump_catalog.mjs <out>` before this wave

usage
  build_bar.py <catalog.json> --check        validate only
  build_bar.py <catalog.json> --stats        before/after tables
  build_bar.py <catalog.json> --dups         near-duplicates of the new rows against what stays active
  build_bar.py <catalog.json>                validate and write supabase/migrations/20261108000800_v120_bar.sql
"""
import csv, difflib, glob, json, re, sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
V = ROOT / 'tool/v120'
OUT = ROOT / 'supabase/migrations/20261108000800_v120_bar.sql'
VERDICTS, CONTENT = 'bar', 'content2'

PACKS = {  # pack -> (intimacy tier, pack tone)
    'gunluk': (0, 'light'), 'eglenceli': (0, 'light'), 'romantik': (1, 'light'), 'dokunus': (1, 'light'),
    'anilar': (0, 'light'), 'derin': (0, 'deep'), 'iletisim': (0, 'deep'), 'birlikte_yasam': (0, 'light'),
    'sosyal_hayat': (0, 'light'), 'uzak_mesafe': (0, 'light'), 'gelecek': (0, 'deep'), 'para': (0, 'deep'),
    'aile': (0, 'deep'), 'kariyer': (0, 'deep'), 'evlilik': (0, 'deep'), 'kiskanclik': (0, 'deep'),
    'flortoz': (2, 'flirty'), 'kayin_aile': (0, 'deep'), 'yakinlik': (3, 'flirty'), 'arzu': (3, 'flirty'),
    'cesur_gece': (3, 'flirty'), 'onarim_baglanma': (0, 'deep'), 'sinirlar': (0, 'deep'),
    'takdir_minnet': (0, 'light'), 'iyi_haber': (0, 'light'), 'bizim_evde': (0, 'light'),
    'dugun_nisan': (0, 'light'), 'gelenek_degerler': (0, 'light'), 'para_hayat': (0, 'deep'),
    'yanimda': (0, 'deep'),
}
HEARTS = {'min': 'Hiç katılmıyorum', 'max': 'Tamamen katılıyorum'}
FLAGS = [('red', 'Kırmızı bayrak'), ('grey', 'Gri bayrak'), ('green', 'Yeşil bayrak')]
GAME = {  # game -> (format, round size)
    'sirala': ('rank', 5), 'who_more': ('who', 5), 'predict': ('choice', 5), 'what_would_you_do': ('choice', 5),
    'hizli_tur': ('binary', 10), 'red_green': ('choice', 3), 'fark_ettim': ('text', 3), 'merdiven': ('text', 5),
    'daily': ('text', 1)}
RETIRED_GAMES = {'guess', 'this_or_that', 'kac_kalp', 'bize_gore'}
CONSTRUCTS = {'curiosity', 'self_disclosure', 'responsiveness', 'capitalization', 'appreciation', 'self_expansion',
              'empathic_accuracy', 'repair', 'sexual_communication', 'shared_meaning', 'family_boundaries', 'play',
              'support', 'autonomy'}
TARGET_EFFECTS = {'merak', 'neşe', 'duyarlılık', 'yakınlık', 'hayal', 'onarım', 'flört', 'takdir', 'destek'}
FOLLOW = {'curiosity', 'validate', 'capitalize', 'action', 'none'}
DAILY_PRES = {'question', 'check_in', 'would_you_rather', 'tiny_challenge', 'memory_prompt', 'conversation'}
EVIDENCE = {
    'appreciation': ['algoe_2010', 'algoe_2012'], 'capitalization': ['gable_2004', 'reis_2010'],
    'self_disclosure': ['collins_miller_1994', 'laurenceau_1998'], 'responsiveness': ['laurenceau_1998'],
    'curiosity': ['aron_1997', 'kashdan_2004'], 'self_expansion': ['aron_2000'], 'repair': ['gottman_1998'],
    'sexual_communication': ['mallory_2022', 'montesi_2011'], 'family_boundaries': ['bryant_2001'],
    'support': ['falconier_2015', 'feeney_2004', 'maisel_2009'], 'autonomy': ['deci_2006'],
    'shared_meaning': ['fiese_2002'], 'play': [], 'empathic_accuracy': [],
}
# Ledger ids that exist in public.evidence_sources, plus the ones 20261108000100_v120_formats.sql adds.
LEDGER = {'aron_1997', 'collins_miller_1994', 'laurenceau_1998', 'gable_2004', 'algoe_2010', 'aron_2000', 'sened_2017',
          'simpson_2003', 'mallory_2022', 'kernova_2025', 'doss_2016', 'oselemis_2024', 'reis_2010', 'algoe_2012',
          'gordon_2012', 'driver_2004', 'gottman_1998', 'fincham_2004', 'hazan_1987', 'feeney_2004', 'maisel_2009',
          'sprecher_2004', 'kashdan_2004', 'slatcher_2010', 'bryant_2001', 'fiese_2002', 'crespo_2008', 'dew_2012',
          'papp_2009', 'jiang_2013', 'montesi_2011', 'byers_2005', 'aune_2002', 'proyer_2019', 'acevedo_2009',
          'rusbult_2009', 'kumashiro_2008', 'dandurand_2014', 'alea_2007', 'karney_1995', 'stanley_2006', 'gaunt_2006',
          'agnew_1998', 'carlson_2016',
          # new in 1.2
          'falconier_2015', 'algoe_2016', 'kardas_2022', 'sprecher_2013', 'girme_2015', 'park_2019', 'coulter_2013',
          'drigotas_1999', 'deci_2006', 'neff_2009', 'lambert_2011'}
NO_CLAIM = ('who_more', 'this_or_that', 'hizli_tur')
BANNED = ('TODO', '??', 'tahmin et', 'tahmin edersin', 'tahmin eder misin', 'mutlaka', 'zorunda', 'toksik', 'gaslight', 'red flag', 'kırmızı bayrak',
          'yeşil bayrak', 'sevgi dili', 'sevgi dilin', 'duygusal emek', 'burcun', 'erkekler ', 'kadınlar ')
# "partnerin" is fine: the app swaps it for the partner's name in the right case (play_format.dart personalizePrompt).
PARTNER_OK = re.compile(r'\b[Pp]artner(in|ine|ini|inin)\b')
PARTNER_ANY = re.compile(r'\b[Pp]artner\w*')
ASCII_FALLBACK = re.compile(r'\b(guzel|gunun|gunu|icin|degil|soyle|boyle|cok|sey|ask|dusun|yuzun|gulus|gozum|ozel|sarki|'
                            r'tatli|kahvalti|oyle|ogren|yurume|hic)\b')
WRONG_I = re.compile(r'\bI(stanbul|zmir|yi|ki|şte|şi|lk|çin|nsan|çi|lişki|mkân)')
IMPERATIVE_END = re.compile(
    r'(?:^|[.!?…]\s+|\s)(anlat|yaz|söyle|paylaş|düşün|hatırla|seç|sırala|bak|yap|git|gel|ver|al|dene|bul|ara|gönder|'
    r'anlatın|yazın|söyleyin|paylaşın|düşünün|hatırlayın|seçin|sıralayın|bakın|yapın|edin|deneyin|bulun|arayın|'
    r'gönderin|konuşun|konuş|çiz|çizin|sor|sorun|öner|önerin|say|sayın|tamamla|tamamlayın)\s*[.!]?$', re.I)


def t(v):
    return (v or {}).get('tr', '') if isinstance(v, dict) else (v or '')


def load_catalog(path):
    cat = json.load(open(path))
    return cat, {q['id']: q for q in cat['questions']}


def parse_verdicts():
    out, problems = {}, []
    for f in sorted(glob.glob(str(V / VERDICTS / '*.tsv'))):
        for n, row in enumerate(csv.reader(open(f), delimiter='\t'), 1):
            if not row or row[0].startswith('#') or row[0] == 'id':
                continue
            row += [''] * (5 - len(row))
            qid, verdict, codes, setv, note = [c.strip() for c in row[:5]]
            where = f'{Path(f).name}:{n}'
            if qid in out:
                problems.append(f'{where}: {qid} has two verdicts')
            if verdict not in ('keep', 'retag', 'rewrite', 'cut'):
                problems.append(f'{where}: {qid} bad verdict {verdict!r}')
            sets = {}
            for kv in setv.split():
                if '=' in kv:
                    k, v = kv.split('=', 1)
                    sets[k] = v
            if verdict == 'retag' and not sets:
                problems.append(f'{where}: {qid} retag without set')
            if 'construct' in sets and sets['construct'] not in CONSTRUCTS:
                problems.append(f'{where}: {qid} unknown construct {sets["construct"]}')
            if 'depth' in sets and sets['depth'] not in ('1', '2', '3', '4', '5'):
                problems.append(f'{where}: {qid} bad depth {sets["depth"]}')
            out[qid] = {'verdict': verdict, 'codes': codes, 'set': sets, 'note': note, 'src': where}
    return out, problems


def parse_content():
    rows, cur = [], None
    for f in sorted(glob.glob(str(V / CONTENT / '*.txt'))):
        name = Path(f).name
        defaults = {}
        for n, line in enumerate(Path(f).read_text().split('\n'), 1):
            line = line.rstrip()
            if not line or line.startswith('//'):
                continue
            if line.startswith('@'):
                kv = dict(p.split('=', 1) for p in line[1:].split() if '=' in p)
                if 'pack' in kv:
                    defaults = {}
                defaults.update(kv)
                continue
            if line.startswith('# '):
                parts = line[2:].split()
                meta = dict(defaults)
                try:
                    own_kv = dict(p.split('=', 1) for p in parts[2:])
                except ValueError:
                    sys.exit(f'{name}:{n}: bad key=value in {line[:80]}')
                meta.update(own_kv)
                cur = {'id': parts[0], 'game': parts[1] if len(parts) > 1 else '?', 'pack': meta.pop('pack', None),
                       'meta': meta, 't': None, 'own': set(own_kv), 'src': f'{name}:{n}'}
                rows.append(cur)
                continue
            fu = re.match(r'^talk: (.+)$', line)
            if fu and cur is not None:
                cur['fu'] = fu.group(1).strip()
                continue
            m = re.match(r'^tr: (.+)$', line)
            if not m or cur is None:
                sys.exit(f'{name}:{n}: cannot read: {line[:70]}')
            segs = [s.strip() for s in m.group(1).split(' // ')]
            cur['t'] = {'p': segs[0], 'o': segs[1:]}
    return rows


def risk_of(m):
    return m.get('risk') or ('R1' if int(m.get('depth', 2)) >= 3 else 'R0')


def fmt_of(q):
    return q['meta'].get('fmt') or GAME[q['game']][0]


def tone_of(q):
    tier, ptone = PACKS[q['pack']]
    return q['meta'].get('tone', ptone)


def item_ev(q):
    m = q['meta']
    if q['game'] in NO_CLAIM and 'ev' not in q['own']:
        return []
    ev = [x for x in m['ev'].split(',') if x] if 'ev' in m else EVIDENCE[m['construct']]
    return [] if ev == ['none'] else ev


def check_rows(rows, verdicts, byid):
    problems, seen = [], set()
    replaced = Counter()
    for q in rows:
        i, m = q['id'], q['meta']
        where = f'{i} [{q["src"]}]'
        if i in seen or i in byid:
            problems.append(f'{where}: duplicate id')
        seen.add(i)
        if not re.match(r'^v120_n2_[a-z0-9_]{2,46}$', i):
            problems.append(f'{where}: bad id (v120_n2_...)')
        if q['game'] not in GAME:
            problems.append(f'{where}: unknown game {q["game"]}')
            continue
        if q['pack'] not in PACKS:
            problems.append(f'{where}: unknown pack {q["pack"]}')
            continue
        if q['t'] is None:
            problems.append(f'{where}: no tr line')
            continue
        rep = m.get('replaces')
        if rep:
            for r in rep.split(','):
                replaced[r] += 1
                v = verdicts.get(r)
                if not v or v['verdict'] != 'rewrite':
                    problems.append(f'{where}: replaces {r}, which has no rewrite verdict')
        tier, ptone = PACKS[q['pack']]
        daily = q['game'] == 'daily'
        fmt = fmt_of(q)
        construct = m.get('construct')
        if construct not in CONSTRUCTS:
            problems.append(f'{where}: construct must be one of {sorted(CONSTRUCTS)} (got {construct})')
        tone = tone_of(q)
        if tone not in ('light', 'deep', 'flirty'):
            problems.append(f'{where}: bad tone {tone}')
        if risk_of(m) not in ('R0', 'R1'):
            problems.append(f'{where}: new content is R0 or R1')
        if not 1 <= int(m.get('depth', 2)) <= 4:
            problems.append(f'{where}: depth 1-4')
        if m.get('te', 'merak') not in TARGET_EFFECTS:
            problems.append(f'{where}: unknown te {m.get("te")}')
        if m.get('fu', 'curiosity') not in FOLLOW:
            problems.append(f'{where}: unknown fu {m.get("fu")}')
        for e in [x for x in m.get('ev', '').split(',') if x and x != 'none']:
            if e not in LEDGER:
                problems.append(f'{where}: evidence id {e} is not in the ledger')
        if tone == 'flirty' and tier < 2:
            problems.append(f'{where}: flirty tone outside an intimate tier')
        if tier >= 2 and tone != 'flirty':
            problems.append(f'{where}: a tier-{tier} pack carries flirty items only')
        if construct == 'sexual_communication' and tier < 2:
            problems.append(f'{where}: sexual_communication belongs in tier 2 or 3')
        if daily:
            pres = m.get('pres', 'question')
            if pres not in DAILY_PRES:
                problems.append(f'{where}: bad pres {pres}')
            if pres == 'check_in' and fmt != 'scale':
                problems.append(f'{where}: check_in is a scale')
            if pres == 'would_you_rather' and fmt != 'binary':
                problems.append(f'{where}: would_you_rather is binary')
            if pres in ('tiny_challenge', 'memory_prompt', 'conversation') and fmt != 'text':
                problems.append(f'{where}: {pres} is text')
            if fmt not in ('text', 'choice', 'binary', 'scale'):
                problems.append(f'{where}: daily format {fmt}')
        tt = q['t']
        n, p = len(tt['o']), tt['p']
        if not p or (len(p) > 140 and q['game'] != 'red_green'):
            problems.append(f'{where}: prompt length {len(p)} (max 140)')
        if any(len(o) > 48 for o in tt['o']):
            problems.append(f'{where}: option over 48 chars')
        if any(not o for o in tt['o']) or len(set(tt['o'])) != len(tt['o']):
            problems.append(f'{where}: empty or repeated option')
        allt = ' | '.join([p] + tt['o'])
        for b in BANNED:
            if b.lower() in allt.lower():
                problems.append(f'{where}: banned word "{b}"')
        if len(PARTNER_ANY.findall(allt)) != len(PARTNER_OK.findall(allt)):
            problems.append(f'{where}: only partnerin/partnerine/partnerini/partnerinin are swapped for the name')
        if '{' in allt or '}' in allt or '  ' in allt or p != p.strip():
            problems.append(f'{where}: placeholders or spacing')
        if ASCII_FALLBACK.search(allt.lower()):
            problems.append(f'{where}: ASCII fallback ({ASCII_FALLBACK.search(allt.lower()).group(0)})')
        if WRONG_I.search(allt):
            problems.append(f'{where}: capital I where Turkish has İ')
        if not re.search(r'[?.!…”"_)]$', p):
            problems.append(f'{where}: prompt does not end in punctuation')
        if IMPERATIVE_END.search(p):
            problems.append(f'{where}: ends in a command ("{IMPERATIVE_END.search(p).group(1)}")')
        if re.search(r'\bsiz\b|\bsizin\b|\bsizi\b|\bsize\b', p) and not daily:
            problems.append(f'{where}: siz is for pair invitations in daily items only')
        if fmt == 'rank' and not 4 <= n <= 5:
            problems.append(f'{where}: rank needs 4-5 options')
        if fmt == 'choice' and q['game'] != 'red_green' and not 3 <= n <= 5:
            problems.append(f'{where}: choice needs 3-5 options')
        if q['game'] == 'red_green':
            if n:
                problems.append(f'{where}: red_green has fixed options (red, grey, green)')
            if len(p) > 170:
                problems.append(f'{where}: a flag situation is at most 170 characters')
            f = q.get('fu') or ''
            if not f:
                problems.append(f'{where}: a flag situation needs its conversation line (talk: ...)')
        f = q.get('fu')
        if f:
            if len(f) > 120 or not f.endswith('?'):
                problems.append(f'{where}: talk is a question of at most 120 characters')
            if len(PARTNER_ANY.findall(f)) != len(PARTNER_OK.findall(f)) or '  ' in f:
                problems.append(f'{where}: talk partner form or spacing')
            if any(b.lower() in f.lower() for b in BANNED if 'bayrak' not in b):
                problems.append(f'{where}: banned word in talk')
        if fmt == 'binary' and n != 2:
            problems.append(f'{where}: binary needs 2 options')
        if fmt in ('who', 'text') and n:
            problems.append(f'{where}: {fmt} takes no options')
        if q['game'] == 'kac_kalp' and n:
            problems.append(f'{where}: kac_kalp takes no options')
        if fmt == 'scale' and daily and n != 2:
            problems.append(f'{where}: daily check_in needs `prompt // min // max`')
        if q['game'] == 'kac_kalp' and p.endswith('?'):
            problems.append(f'{where}: a Kaç Kalp item is a statement')
        if q['game'] == 'who_more' and not p.startswith('Hangimiz'):
            problems.append(f'{where}: who_more starts with "Hangimiz"')
        if q['game'] == 'merdiven' and int(m.get('depth', 2)) > 3:
            problems.append(f'{where}: Merdiven climbs from 1 to 3')
    for qid, v in verdicts.items():
        if v['verdict'] == 'rewrite' and not replaced[qid]:
            problems.append(f'{v["src"]}: {qid} is rewrite but no new row replaces it')
    return problems


def check_verdicts(verdicts, byid, packs_covered):
    problems = []
    for qid, v in verdicts.items():
        q = byid.get(qid)
        if not q:
            problems.append(f'{v["src"]}: {qid} is not in the catalogue')
        elif not q['is_active']:
            problems.append(f'{v["src"]}: {qid} is already inactive')
        elif (q['gt'] in RETIRED_GAMES) and v['verdict'] in ('keep', 'retag'):
            problems.append(f'{v["src"]}: {qid} belongs to a retired game ({q["gt"]}): cut or rewrite')
    for q in byid.values():
        if q['is_active'] and q['pack_id'] in packs_covered and q['id'] not in verdicts:
            problems.append(f'missing verdict: {q["id"]} ({q["pack_id"]}/{q["gt"] or "daily"})')
    return problems


def after_counts(cat, verdicts, rows):
    cnt = Counter()
    for q in cat['questions']:
        if q['is_active'] and q['gt'] not in RETIRED_GAMES and verdicts.get(q['id'], {}).get('verdict') not in ('cut', 'rewrite'):
            cnt[(q['pack_id'], q['gt'] or 'daily')] += 1
    for r in rows:
        cnt[(r['pack'], r['game'])] += 1
    return cnt


def thin(cat, verdicts, rows):
    before = Counter((q['pack_id'], q['gt'] or 'daily') for q in cat['questions'] if q['is_active'])
    after = after_counts(cat, verdicts, rows)
    probs, warn = [], []
    for (p, g), n in sorted(after.items()):
        rs = GAME.get(g, (None, 5))[1]
        if g != 'daily' and 0 < n < rs:
            probs.append(f'{p}/{g}: {n}, fewer than one round ({rs})')
        elif g != 'daily' and n < 2 * rs:
            warn.append(f'{p}/{g}={n}')
    for (p, g), n in sorted(before.items()):
        if g not in RETIRED_GAMES and g != 'daily' and n >= GAME.get(g, (0, 5))[1] and after[(p, g)] == 0:
            warn.append(f'{p}/{g}: was {n}, now none')
    return probs, warn


def norm(s):
    return re.sub(r'\s+', ' ', re.sub(r'[^\w\s]', ' ', s.lower(), flags=re.U)).strip()


STOP = {'bir', 'bu', 'mi', 'mı', 'mu', 'mü', 've', 'da', 'de', 'ne', 'en', 'çok', 'daha', 'ile', 'için', 'gibi', 'her',
        'o', 'ben', 'sen', 'biz', 'sana', 'bana', 'beni', 'seni', 'bize', 'hangisi', 'hangimiz', 'sırala', 'partnerin',
        'partnerine', 'partnerini', 'partnerinin'}


def core(s):
    return ' '.join(w for w in norm(s).split() if w not in STOP)


def stems(s):
    return {w[:5] for w in norm(s).split() if w not in STOP and len(w) > 2}


def dups(cat, verdicts, rows):
    stay = [(q['id'], q['gt'] or 'daily', t(q['prompt'])) for q in cat['questions']
            if q['is_active'] and q['gt'] not in RETIRED_GAMES and verdicts.get(q['id'], {}).get('verdict') not in ('cut', 'rewrite')]
    new = [(r['id'], r['game'], r['t']['p']) for r in rows]
    ok = set()
    cfg = V / 'dups_reviewed.cfg'
    if cfg.exists():
        for line in cfg.read_text().split('\n'):
            if line.strip() and not line.startswith('#'):
                a, b = line.split()[:2]
                ok.add((a, b))
    bad = 0
    pool = [(i, g, core(p), stems(p), p) for i, g, p in stay]
    for k, (nid, ng, np_) in enumerate(new):
        nc, ns = core(np_), stems(np_)
        for oid, og, oc, os_, op in pool + [(i, g, core(p), stems(p), p) for i, g, p in new[:k]]:
            if (nid, oid) in ok or (nid, '*') in ok:
                continue
            jac = len(ns & os_) / max(1, len(ns | os_))
            if jac < 0.34 and nc != oc:
                continue
            r = difflib.SequenceMatcher(None, nc, oc).ratio()
            if nc == oc or r >= 0.78 or (jac >= 0.6 and len(ns) >= 4):
                print(f'DUP {nid} ({ng}) ~ {oid} ({og}) r={r:.2f} j={jac:.2f}: {np_[:70]}  |  {op[:70]}')
                bad += 1
                break
    print(bad, 'near-duplicates')
    return bad


def lit(obj):
    s = json.dumps(obj, ensure_ascii=False)
    assert '$j$' not in s
    return f'$j${s}$j$::jsonb'


def s_(v):
    return 'null' if v is None else "'" + str(v).replace("'", "''") + "'"


def arr(xs):
    return ("array[" + ", ".join(s_(x) for x in xs) + "]::text[]") if xs else "'{}'::text[]"


def build_sql(cat, byid, verdicts, rows):
    out = ['''-- Atcha HS 1.2 — Neşter II (Altın Çıta): every active question after the first Neşter was read again
-- against the bar of docs/release-1.2/ATCHA_1.2_NESTER.md §10 (keep · retag · rewrite · cut).
-- Generated by tool/v120/build_bar.py from tool/v120/bar/*.tsv and tool/v120/content2/*.txt.
-- Nothing is deleted: a cut or rewritten question is set inactive (answers, history and the
-- no-repeat memory keep pointing at it; activity_items carry their own copy of the text).
-- A rewrite is a new row with a new id, so a couple who saw the old wording can meet the new one.
begin;
''']
    off = sorted(q for q, v in verdicts.items() if v['verdict'] in ('cut', 'rewrite'))
    # every question of a retired game goes, verdict or not
    off_all = sorted(set(off) | {q['id'] for q in cat['questions'] if q['is_active'] and q['gt'] in RETIRED_GAMES})
    out.append(f'-- {len(off_all)} questions leave the active catalogue')
    for k in range(0, len(off_all), 200):
        chunk = off_all[k:k + 200]
        out.append('update public.questions set is_active = false, content_version = content_version + 1 where id in (\n  '
                   + ',\n  '.join(', '.join(s_(x) for x in chunk[j:j + 8]) for j in range(0, len(chunk), 8)) + ');')
    re_ = [(qid, v) for qid, v in sorted(verdicts.items()) if v['verdict'] == 'retag']
    out.append(f'\n-- {len(re_)} questions keep their words and get a construct/depth read from their content')
    for qid, v in re_:
        sets, q = v['set'], byid[qid]
        parts = []
        if 'construct' in sets:
            parts.append(f"construct = {s_(sets['construct'])}")
            ev = [] if q['gt'] in NO_CLAIM else EVIDENCE[sets['construct']]
            parts.append(f'evidence_ids = {arr(ev)}')
        if 'depth' in sets:
            parts.append(f"depth = {sets['depth']}")
            if int(sets['depth']) >= 3 and q['risk'] == 'R0':
                parts.append("risk = 'R1'")
        out.append(f"update public.questions set {', '.join(parts)}, content_version = content_version + 1 where id = {s_(qid)};")
    cols = ('id, pack_id, game_type_id, format, prompt, options, scale_labels, tone, daily_rank, is_active, presentation, '
            'construct, depth, risk, target_effect, cultural_tags, followup_type, evidence_ids, follow_up, locales, intensity')
    vals, rank = [], 7000
    for q in rows:
        m, tt = q['meta'], q['t']
        fmt, daily = fmt_of(q), q['game'] == 'daily'
        tier, _ = PACKS[q['pack']]
        opts, sl = None, None
        if q['game'] == 'red_green':
            opts = [{'id': k, 'label': {'tr': lab}} for k, lab in FLAGS]
        elif fmt == 'scale' and daily:
            sl = {'min': {'tr': tt['o'][0]}, 'max': {'tr': tt['o'][1]}}
        elif tt['o']:
            opts = [{'id': 'abcdefgh'[i], 'label': {'tr': tt['o'][i]}} for i in range(len(tt['o']))]
        if q['game'] == 'kac_kalp':
            sl = {'kind': 'hearts', 'min': {'tr': HEARTS['min']}, 'max': {'tr': HEARTS['max']}}
        tone = tone_of(q)
        if daily:
            rank += 1
        tags = [x for x in m.get('tags', '').split(',') if x]
        vals.append('  (' + ', '.join([
            s_(q['id']), s_(q['pack']), 'null' if daily else s_(q['game']), s_(fmt), lit({'tr': tt['p']}),
            lit(opts) if opts else 'null', lit(sl) if sl else 'null', s_(tone), str(rank) if daily else 'null', 'true',
            s_(m.get('pres', 'question')) if daily else 'null', s_(m['construct']), str(m.get('depth', '2')),
            s_(risk_of(m)), s_(m.get('te', 'merak')), arr(tags), s_(m.get('fu', 'curiosity')), arr(item_ev(q)),
            lit({'tr': q['fu']}) if q.get('fu') else 'null', "array['tr']", "'low'" if tone == 'flirty' else 'null']) + ')')
    out.append(f'\n-- {len(rows)} new questions (rewrites carry a new id; the old one is above)')
    for k in range(0, len(vals), 300):
        out.append(f'insert into public.questions ({cols}) values\n' + ',\n'.join(vals[k:k + 300]) + '\non conflict (id) do nothing;')
    out.append('\ncommit;\n')
    return '\n'.join(out)


def stats(cat, verdicts, rows):
    games = ['predict', 'kac_kalp', 'hizli_tur', 'who_more', 'this_or_that', 'bize_gore', 'red_green', 'sirala',
             'what_would_you_do', 'fark_ettim', 'merdiven', 'daily']
    before = Counter((q['pack_id'], q['gt'] or 'daily') for q in cat['questions'] if q['is_active'] and q['gt'] != 'guess')
    after = after_counts(cat, verdicts, rows)
    print('%-16s' % 'konu' + ''.join('%9s' % g[:8] for g in games) + '%11s' % 'toplam')
    tb = ta = 0
    for p in sorted(set(k[0] for k in before) | set(k[0] for k in after)):
        cells, b0, a0 = [], 0, 0
        for g in games:
            b, a = before[(p, g)], after[(p, g)]
            b0, a0 = b0 + b, a0 + a
            cells.append('%9s' % ('.' if not (a or b) else (str(a) if a == b else f'{b}>{a}')))
        tb, ta = tb + b0, ta + a0
        print('%-16s' % p + ''.join(cells) + '%11s' % f'{b0}>{a0}')
    print('toplam aktif', tb, '->', ta)
    vc = Counter(v['verdict'] for v in verdicts.values())
    print('kararlar', dict(vc), 'yeni satır', len(rows),
          '| yeniden yazım', sum(1 for r in rows if r['meta'].get('replaces')), '| tamamen yeni', sum(1 for r in rows if not r['meta'].get('replaces')))
    codes = Counter(c for v in verdicts.values() if v['verdict'] in ('cut', 'rewrite') for c in re.findall(r'[CR]\d+', v['codes']))
    print('gerekçe kodları', dict(sorted(codes.items(), key=lambda x: (x[0][0], int(x[0][1:])))))
    stay = [q for q in cat['questions'] if q['is_active'] and q['gt'] not in RETIRED_GAMES
            and verdicts.get(q['id'], {}).get('verdict') not in ('cut', 'rewrite')]
    def con(q):
        v = verdicts.get(q['id'])
        return (v and v['set'].get('construct')) or q['construct']
    def dep(q):
        v = verdicts.get(q['id'])
        return int((v and v['set'].get('depth')) or q['depth'] or 2)
    cb = Counter(q['construct'] for q in cat['questions'] if q['is_active'])
    ca = Counter(con(q) for q in stay) + Counter(r['meta']['construct'] for r in rows)
    print('yapı', {k: f'{cb[k]}>{ca[k]}' for k in sorted(set(cb) | set(ca), key=str)})
    db = Counter(int(q['depth'] or 2) for q in cat['questions'] if q['is_active'])
    da = Counter(dep(q) for q in stay) + Counter(int(r['meta'].get('depth', 2)) for r in rows)
    print('derinlik', {k: f'{db[k]}>{da[k]}' for k in sorted(set(db) | set(da))})
    rewritten = sum(1 for v in verdicts.values() if v['verdict'] in ('rewrite', 'cut'))
    total = sum(1 for q in cat['questions'] if q['is_active'])
    for pk in sorted({q['pack_id'] for q in cat['questions'] if q['is_active']}):
        tot = [q for q in cat['questions'] if q['is_active'] and q['pack_id'] == pk]
        kept = sum(1 for q in tot if verdicts.get(q['id'], {}).get('verdict') in ('keep', 'retag'))
        if tot and kept / len(tot) > .40:
            print(f'ÇITA {pk}: {kept}/{len(tot)} kaldı ({100 * kept // len(tot)}%), hedef ≤ %35')
    print(f'neşterin dokunduğu (kesilen + yeniden yazılan): {rewritten}/{total} = {100 * rewritten / max(1, total):.0f}%  '
          f'(+ yeniden etiket {vc["retag"]})')


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    cat, byid = load_catalog(sys.argv[1])
    verdicts, problems = parse_verdicts()
    rows = parse_content()
    packs_covered = {Path(f).stem for f in glob.glob(str(V / VERDICTS / '*.tsv'))}
    problems += check_verdicts(verdicts, byid, packs_covered)
    problems += check_rows(rows, verdicts, byid)
    tp, warn = thin(cat, verdicts, rows)
    problems += [f'THIN {x}' for x in tp]
    for p in problems:
        print(p)
    print(f'{len(verdicts)} verdicts, {len(rows)} new rows, {len(problems)} problems; packs covered: {len(packs_covered)}')
    if warn:
        print('under two rounds:', ', '.join(warn))
    args = sys.argv[2:]
    if '--stats' in args:
        stats(cat, verdicts, rows)
    if '--dups' in args:
        dups(cat, verdicts, rows)
    if problems:
        sys.exit(1)
    if any(a in args for a in ('--check', '--stats', '--dups')):
        return
    OUT.write_text(build_sql(cat, byid, verdicts, rows))
    print('written', OUT.relative_to(ROOT))


if __name__ == '__main__':
    main()
