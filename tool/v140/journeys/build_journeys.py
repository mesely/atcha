#!/usr/bin/env python3
"""ATCHA 1.4 Sesli Yolculuklar: every journey is something the couple does out loud together (an imitation, a
scenario, a role swap, a talk show, a toast...), then a short reflection in the app on what the other said.

Inputs
  tool/v140/journeys/src/*.txt     the items, one block each:

      == <pack_id>                          every block below belongs to this pack
      @bit gs_<pack>_<nn> thread=<slug> score=<0-100> [cat=<guide_category>]
      title: ...
      sub: ...                              subtitle; also the card's intro
      read: ...                             setup, at most two short sentences
      do: <title> | <body>                  a spoken round (together); a full journey has several
      ask text: <prompt>
      ask hearts: <prompt> | <min label> | <max label>
      ask choice: <prompt> | <a> / <b> / <c> ...
      ask binary: <prompt> | <a> / <b>
      @full gs_<pack>_y<nn> ...             a full journey (Keşfet): read, several do rounds, 1-2 asks

      @bit ... round=r3                     a fresh candidate after the calibrated judge round (new_r3 in the export)

  What ships: an item the calibrated judges scored (judge_r2.json) ships when it scored at least 85 and is not a
  dup_of another; a round=r3 candidate ships on the same rule with its r3 score (judge_r3.json). Everything else stays
  in src for the record but is not inserted, and every active journey outside the shipped set is retired,
  g_kesintisiz_dinleme included (it scored under 85).

usage
  build_journeys.py --check                     validate, counts per pack
  build_journeys.py --dups <questions.json>     near-duplicates against prod questions and within the set
  build_journeys.py                             validate and write the migration and journeys.json
"""
import difflib, glob, json, re, sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
HERE = ROOT / 'tool/v140/journeys'
OUT = ROOT / 'supabase/migrations/20261208000300_v140_spoken_journeys.sql'
JSON_OUT = HERE / 'journeys.json'
KEEP = 'g_kesintisiz_dinleme'
BAR = 90           # a new candidate's own score
SHIP = 85          # the calibrated judges' score
JUDGED = json.loads((HERE / 'judge_r2.json').read_text())
_r3 = json.loads((HERE / 'judge_r3.json').read_text())
JUDGED_R3 = {r['id']: r for r in _r3} if isinstance(_r3, list) else _r3
MIN_BITS = 4

# pack -> (tone, art, default category, premium for a full journey). Art reuses the pack's existing guides.
PACKS = {
    'gunluk': ('light', 'coffee', 'conversation', False),
    'eglenceli': ('light', 'palette', 'conversation', False),
    'romantik': ('light', 'letter', 'appreciation', False),
    'dokunus': ('light', 'sparkles', 'conversation', False),
    'anilar': ('light', 'camera', 'conversation', False),
    'derin': ('deep', 'candle', 'conversation', False),
    'iletisim': ('deep', 'coffee', 'communication', False),
    'birlikte_yasam': ('light', 'home', 'communication', True),
    'sosyal_hayat': ('light', 'music', 'conversation', True),
    'uzak_mesafe': ('light', 'videocall', 'ritual', True),
    'gelecek': ('deep', 'map', 'conversation', True),
    'para': ('deep', 'market', 'communication', True),
    'aile': ('deep', 'breakfast', 'communication', True),
    'kariyer': ('deep', 'book', 'conversation', True),
    'evlilik': ('deep', 'flower', 'conversation', True),
    'kiskanclik': ('deep', 'puzzle', 'trust', True),
    'flortoz': ('flirty', 'wine', 'conversation', False),
    'kayin_aile': ('deep', 'breakfast', 'communication', False),
    'yakinlik': ('flirty', 'candle', 'conversation', True),
    'arzu': ('flirty', 'candle', 'conversation', False),
    'cesur_gece': ('flirty', 'moon', 'conversation', True),
    'yanimda': ('deep', 'tea', 'trust', False),
    'sinirlar': ('deep', 'puzzle', 'trust', False),
    'onarim_baglanma': ('deep', 'letter', 'repair', False),
    'takdir_minnet': ('light', 'gift', 'appreciation', False),
    'iyi_haber': ('light', 'balloon', 'conversation', False),
    'bizim_evde': ('light', 'home', 'conversation', False),
    'dugun_nisan': ('light', 'flower', 'conversation', True),
    'gelenek_degerler': ('light', 'tea', 'conversation', True),
    'para_hayat': ('deep', 'market', 'communication', True),
}
MAX_FRAME = 2  # a device (reklam, mahkeme, talk show...) appears at most twice in the whole set
# every reflection is about what the other said or did
OTHER = r"\bo(nun|na|nu|nda|ndan|ndaki|nunla)?\b|\bsana (söyle|ver|yaz|öner|seç|anlat|fısılda|ithaf)|\bseni(n)? (için|hakkında|anlat)"
CATS = {'conversation', 'appreciation', 'communication', 'trust', 'repair', 'ritual'}
# The journey list draws a paper-cut object from the guide's art key (journeyObject in journey_bits.dart
# maps keys to objects), so the key is picked by the journey's device for variety; else the pack's.
FRAME_ART = {
    'coffee': ['restoran', 'sofra', 'tarif', 'cayci', 'kahve_makinesi', 'fal', 'sofra_taklidi', 'kiraathane'],
    'film': ['yonetmen', 'fragman', 'dizi_ozeti', 'sitcom', 'yesilcam', 'belgesel', 'reklam', 'karagoz',
             'meddah', 'balkon_sahnesi', 'misafir_sahnesi', 'agir_cekim'],
    'sport': ['mahkeme', 'hakem', 'munazara', 'meclis', 'duello', 'secim_mitingi', 'tezahurat', 'rovans'],
    'bath': ['kotu_iyi', 'doktor', 'veteriner', 'oto_tamirci', 'diplomasi', 'sikayet_dilek'],
    'home': ['hazine_haritasi', 'gizli_kod', 'soygun', 'ajan', 'dedektif', 'operasyon', 'tapu'],
    'gift': ['kadeh_konusmasi', 'kutlama_ritueli', 'odul', 'hediye_paketi', 'bayram_sabahi'],
    'forest': ['yaslilik', 'torunlar', 'zaman_mesaji', 'cocuk_hali', 'aileden_ses', 'buyuk_duasi'],
    'letter': ['kartpostal', 'gazete', 'kargo_takibi', 'tabela'],
    'music': ['haber_bulteni', 'spiker_mac', 'gece_radyosu', 'telesekreter', 'sesli_asistan', 'canli_baglanti',
              'dugun_dj', 'sesli_kitap', 'mirildanma', 'ses_arsivi', 'fisilti', 'sesli_yonlendirme'],
    'train': ['pilot_anonsu', 'kayip_anonsu', 'taki_anonsu', 'muavin', 'taksici', 'navigasyon'],
    'camera': ['fotografci', 'portre', 'heykel', 'muze', 'vitrin'],
    'dance': ['kiz_isteme', 'nikah_memuru', 'kavusma'],
    'market': ['banka_kredisi', 'pazarlik', 'veresiye', 'ihale', 'emlakci', 'zarf_sayimi', 'israrci_satici',
               'hesap_kavgasi', 'jeton'],
    'boardgame': ['tavla', 'oyun_karakteri', 'yarisma', 'sans_kurabiyesi', 'evet_belki'],
    'moon': ['ninni', 'yorgan', 'mars'],
}
FRAME_TO_ART = {f: a for a, fs in FRAME_ART.items() for f in fs}


def journey_art(it, pack_art):
    return FRAME_TO_ART.get(it['frame'], pack_art)


HEART_KIND = 'hearts'

# Copy rules (docs/release-1.4 voice): no counts or timing, no "partner", no banned phrases, no bossy plurals.
BANNED = [r'\bpartner', r'acele yok', r'mühürlen', r'bekleniyor', r'\bdakika', r'\bsaniye', r'\bsaat\b',
          r'\biki\b', r'\büç\b', r'\bdört\b', r'\bbeş\b', r'\bon\b', r'\d', r'kronometre', r'telefonunuz',
          r'kalem', r'kâğıt', r'\w+[ıiuü]n değil', r'\w+[ıiuü]n diye değil, ', r'kağıt', r'yapın\b', r'yapın!', r'\bmutlaka', r'zorunda']
BOSSY = [r'\banlatın\b', r'\bsöyleyin\b', r'\bdeneyin\b', r'\bseçin\b', r'\byazın\b', r'\bbakın\b', r'\bdüşünün\b',
         r'\bkapatın\b', r'\bbırakın\b', r'\bbaşlayın\b', r'\bedin\b', r'\bverin\b', r'\balın\b', r'\bgeçin\b',
         r'\bdinleyin\b', r'\bkonuşun\b', r'\bolun\b']


def tr2(s):
    return {'tr': s, 'en': s}


def parse():
    items, errs = [], []
    for f in sorted(glob.glob(str(HERE / 'src/*.txt'))):
        pack, cur = None, None
        for n, raw in enumerate(Path(f).read_text().split('\n'), 1):
            line = raw.strip()
            where = f'{Path(f).name}:{n}'
            if not line or line.startswith('#'):
                continue
            if line.startswith('== '):
                pack = line[3:].strip()
                if pack not in PACKS:
                    errs.append(f'{where}: unknown pack {pack}')
                continue
            m = re.match(r'@(bit|full) (\S+)(.*)$', line)
            if m:
                attrs = dict(a.split('=', 1) for a in m.group(3).split())
                cur = {'id': m.group(2), 'pack': pack, 'is_bit': m.group(1) == 'bit', 'thread': attrs.get('thread'),
                       'frame': attrs.get('frame'), 'r3': attrs.get('round') == 'r3',
                       'score': int(attrs.get('score', 0)), 'cat': attrs.get('cat', PACKS[pack][2]),
                       'title': None, 'sub': None, 'steps': [], 'where': where}
                items.append(cur)
                continue
            if cur is None:
                errs.append(f'{where}: text outside an item')
                continue
            key, _, val = line.partition(':')
            val = val.strip()
            if key == 'title':
                cur['title'] = val
            elif key == 'sub':
                cur['sub'] = val
            elif key == 'read':
                cur['steps'].append({'kind': 'read', 'body': tr2(val)})
            elif key == 'do':
                t, _, b = val.partition(' | ')
                if not b:
                    errs.append(f'{where}: do needs "title | body"')
                cur['steps'].append({'kind': 'together', 'title': tr2(t.strip()), 'body': tr2(b.strip())})
            elif key.startswith('ask '):
                fmt = key[4:].strip()
                parts = [p.strip() for p in val.split(' | ')]
                step = {'kind': 'answer', 'prompt': tr2(parts[0])}
                if fmt == 'text':
                    step['format'] = 'text'
                elif fmt == 'hearts':
                    step['format'] = 'scale'
                    step['scale_labels'] = {'kind': HEART_KIND, 'min': tr2(parts[1]), 'max': tr2(parts[2])}
                elif fmt in ('choice', 'binary'):
                    step['format'] = fmt
                    labels = [o.strip() for o in parts[1].split(' / ')]
                    step['options'] = [{'id': 'abcdef'[i], 'label': tr2(lb)} for i, lb in enumerate(labels)]
                else:
                    errs.append(f'{where}: unknown answer format {fmt}')
                cur['steps'].append(step)
            else:
                errs.append(f'{where}: unknown line {key}')
    return items, errs


def texts(it):
    out = [it['title'] or '', it['sub'] or '']
    for s in it['steps']:
        for k in ('title', 'body', 'prompt'):
            if k in s:
                out.append(s[k]['tr'])
        for o in s.get('options', []):
            out.append(o['label']['tr'])
        if 'scale_labels' in s:
            out += [s['scale_labels']['min']['tr'], s['scale_labels']['max']['tr']]
    return out


def check(items):
    errs = []
    seen = set()
    for it in items:
        w = f"{it['where']} {it['id']}"
        if it['id'] in seen:
            errs.append(f'{w}: duplicate id')
        seen.add(it['id'])
        if not re.fullmatch(r'gs_[a-z0-9_]{2,57}', it['id']) or not it['id'].startswith(f"gs_{it['pack']}_"):
            errs.append(f'{w}: id must be gs_<pack>_...')
        if not it['thread'] or not re.fullmatch(r'[a-z_]{3,40}', it['thread']):
            errs.append(f'{w}: thread')
        if not it['frame'] or not re.fullmatch(r'[a-z_]{3,40}', it['frame']):
            errs.append(f'{w}: frame=<slug> names the device (reklam, mahkeme, talk_show...)')
        if it['sub'] and len(it['sub']) > 95:
            errs.append(f'{w}: subtitle longer than 95 characters')
        for s in it['steps']:
            if s['kind'] == 'answer' and not re.search(OTHER, s['prompt']['tr'].replace('İ', 'i').lower()):
                errs.append(f"{w}: the reflection is not about the other: {s['prompt']['tr']}")
        if it['cat'] not in CATS:
            errs.append(f'{w}: category {it["cat"]}')
        if not it['title'] or not it['sub']:
            errs.append(f'{w}: title and sub')
        st = it['steps']
        kinds = [s['kind'] for s in st]
        answers = kinds.count('answer')
        rounds = kinds.count('together')
        if it['is_bit']:
            if not (3 <= len(st) <= 4 and kinds[0] == 'read' and rounds == 1 and kinds[1] == 'together'
                    and 1 <= answers <= 2 and all(k == 'answer' for k in kinds[2:])):
                errs.append(f'{w}: a bit is read, together, 1-2 answers ({kinds})')
        else:
            if not (4 <= len(st) <= 6 and kinds[0] == 'read' and rounds >= 2 and 1 <= answers <= 2):
                errs.append(f'{w}: a full journey is read, several together rounds, 1-2 answers ({kinds})')
        if st and st[0]['kind'] == 'read':
            body = st[0]['body']['tr']
            if len(re.findall(r'[.!?…](\s|$)', body)) > 2 or len(body) > 230:
                errs.append(f'{w}: read is longer than two short sentences')
        for s in st:
            if s['kind'] == 'together' and len(s['title']['tr']) > 28:
                errs.append(f'{w}: round title too long: {s["title"]["tr"]}')
            if s['kind'] == 'answer' and s['format'] in ('choice', 'binary'):
                n = len(s['options'])
                if not (2 <= n <= 6) or (s['format'] == 'binary' and n != 2):
                    errs.append(f'{w}: options')
        for t in texts(it):
            low = t.replace('İ', 'i').replace('I', 'ı').lower()
            for b in BANNED:
                if re.search(b, low):
                    errs.append(f'{w}: banned /{b}/ in: {t[:80]}')
            for b in BOSSY:
                if re.search(b, low):
                    errs.append(f'{w}: bossy /{b}/ in: {t[:80]}')
            if '  ' in t or t != t.strip():
                errs.append(f'{w}: spacing in: {t[:60]}')
    frames = Counter(it['frame'] for it in kept(items))
    for f, n in frames.items():
        if n > MAX_FRAME:
            errs.append(f'frame {f} used {n} times (at most {MAX_FRAME}): '
                        + ', '.join(it['id'] for it in kept(items) if it['frame'] == f))
    return errs


def ships(it):
    j = JUDGED.get(it['id'])
    if it['r3']:
        j3 = JUDGED_R3.get(it['id'])
        return j is None and j3 is not None and j3['score'] >= SHIP and not j3.get('dup_of')
    return j is not None and j['score'] >= SHIP and not j.get('dup_of')


def kept(items):
    return [it for it in items if ships(it)]


def keep_ships():
    return KEEP in JUDGED and JUDGED[KEEP]['score'] >= SHIP and not JUDGED[KEEP].get('dup_of')


def stats(items):
    k = kept(items)
    by = defaultdict(lambda: [0, 0, 0, 0])
    for it in items:
        by[it['pack']][0 if it['is_bit'] else 2] += 1
    for it in k:
        by[it['pack']][1 if it['is_bit'] else 3] += 1
    print(f'{"pack":18} bits written/kept  full written/kept')
    for p in PACKS:
        b = by[p]
        flag = '' if b[1] >= MIN_BITS else '  << fewer than four bits'
        print(f'{p:18} {b[0]:3}/{b[1]:<3}            {b[2]:3}/{b[3]:<3}{flag}')
    nb = sum(1 for it in k if it['is_bit'])
    nf = len(k) - nb
    print(f'written {len(items)}, kept {len(k)}: {nb} bits, {nf} full journeys')
    r3 = [it['id'] for it in k if it['r3']]
    print(f'new_r3 candidates shipping: {len(r3)}')
    return all(by[p][1] >= MIN_BITS for p in PACKS) and nf >= 20


# ── near-duplicates ────────────────────────────────────────────────────────────────────────────────
STOP = {'bir', 'bu', 'şu', 'mi', 'mı', 'mu', 'mü', 've', 'da', 'de', 'ne', 'en', 'çok', 'daha', 'ile', 'için',
        'gibi', 'her', 'o', 'ben', 'sen', 'biz', 'sana', 'bana', 'beni', 'seni', 'bize', 'onun', 'ona', 'onu',
        'biriniz', 'diğeri', 'diğeriniz', 'sonra', 'sıra', 'ikiniz', 'ikinizin', 'kadar', 'hangi', 'nasıl',
        'olan', 'olsa', 'olsun', 'diye', 'ama', 'ya', 'hem', 'hiç', 'sanki', 'şimdi', 'kendi', 'neyi', 'seni',
        'anlattığında', 'anlatırken', 'onunkinde', 'senin', 'benim', 'gelir', 'geldi'}


def norm(s):
    return re.sub(r'\s+', ' ', re.sub(r'[^\w\s]', ' ', s.lower(), flags=re.U)).strip()


def core(s):
    return ' '.join(w for w in norm(s).split() if w not in STOP)


def stems(s):
    return {w[:5] for w in norm(s).split() if w not in STOP and len(w) > 2}


def dup_pairs(a, b, same=False):
    """a, b: lists of (id, text). Yields (ida, idb, ratio, jaccard)."""
    pb = [(i, core(t), stems(t), t) for i, t in b]
    for k, (ia, ta) in enumerate(a):
        ca, sa = core(ta), stems(ta)
        for ib, cb, sb, tb in (pb[:k] if same else pb):
            if same and ia.split('#')[0] == ib.split('#')[0]:
                continue
            jac = len(sa & sb) / max(1, len(sa | sb))
            if jac < 0.34 and ca != cb:
                continue
            r = difflib.SequenceMatcher(None, ca, cb).ratio()
            if ca == cb or r >= 0.78 or (jac >= 0.6 and len(sa) >= 4):
                yield ia, ib, r, jac, ta, tb


def dups(items, qpath):
    k = kept(items)
    rows = json.loads(Path(qpath).read_text())
    rows = rows['rows'] if isinstance(rows, dict) else rows
    qs = [(r['id'], r['p']) for r in rows if r.get('p')]
    prompts = [(f"{it['id']}#{i}", s['prompt']['tr']) for it in k for i, s in enumerate(it['steps']) if s['kind'] == 'answer']
    bad = 0
    # 1. every reflection against every active question of the app
    for ia, ib, r, j, ta, tb in dup_pairs(prompts, qs):
        print(f'Q-DUP {ia} ~ {ib} r={r:.2f} j={j:.2f}: {ta[:60]} | {tb[:60]}')
        bad += 1
    # 2. the activity itself (setup + rounds) within the set
    acts = [(it['id'], ' '.join(s['body']['tr'] for s in it['steps'] if s['kind'] in ('read', 'together'))) for it in k]
    for ia, ib, r, j, ta, tb in dup_pairs(acts, acts, same=True):
        print(f'ACT-DUP {ia} ~ {ib} r={r:.2f} j={j:.2f}')
        bad += 1
    titles = [(it['id'], it['title']) for it in k]
    for ia, ib, r, j, ta, tb in dup_pairs(titles, titles, same=True):
        if core(ta) == core(tb) or r >= 0.85:
            print(f'TITLE-DUP {ia} ~ {ib}: {ta} | {tb}')
            bad += 1
    # 3. reflections within the set (the same question twice reads as a template)
    for ia, ib, r, j, ta, tb in dup_pairs(prompts, prompts, same=True):
        if r >= 0.9 or core(ta) == core(tb):
            print(f'ASK-DUP {ia} ~ {ib} r={r:.2f}: {ta[:60]} | {tb[:60]}')
            bad += 1
    print(bad, 'near-duplicates')
    return bad


# ── output ────────────────────────────────────────────────────────────────────────────────────────
def lit(obj):
    s = json.dumps(obj, ensure_ascii=False)
    assert '$j$' not in s
    return f'$j${s}$j$::jsonb'


def q(s):
    return "'" + s.replace("'", "''") + "'"


def polished_keep():
    return {
        'title': tr2('Sözün kesilmeden'),
        'sub': 'Biriniz anlatır, diğeri sözünü kesmeden dinler, sonra onu tekrar yayın gibi geri anlatır.',
        'steps': [
            {'kind': 'read', 'body': tr2('Büyük bir mesele gerekmiyor; bu hafta aklınızı kurcalayan bir iş, '
                                         'bir arkadaş ya da bir plan yeter.')},
            {'kind': 'together', 'title': tr2('Biri anlatır'),
             'body': tr2('Biriniz anlatsın; diğeri soruyu da tavsiyeyi de sonraya bırakıp yalnızca dinlesin. '
                         'Araya girmek istediği her an yalnızca başını sallayabilir.')},
            {'kind': 'together', 'title': tr2('Tekrar yayın'),
             'body': tr2('Şimdi dinleyen, duyduğunu anlatanın sesiyle ve el kol hareketleriyle bir tekrar yayın gibi '
                         'geri anlatsın. Kaçan yeri anlatan nazikçe tamamlasın; sonra roller değişsin.')},
            {'kind': 'answer', 'format': 'text',
             'prompt': tr2('Seni geri anlatırken onun en doğru yakaladığı şey neydi?')},
        ],
    }


def build_sql(items):
    k = kept(items)
    out = ['-- ATCHA 1.4 Sesli Yolculuklar (tool/v140/journeys/build_journeys.py; do not edit by hand).',
           '-- Every journey is now something the couple does out loud together (an imitation, a scenario, a role',
           '-- swap, a talk show, a toast...) and then a short reflection in the app on what the other said.',
           f'-- {sum(1 for i in k if i["is_bit"])} single steps (is_bit, at least four on every topic) and '
           f'{sum(1 for i in k if not i["is_bit"])} full journeys; every other journey retires'
           + ('.' if keep_ships() else f', {KEEP} included.'),
           '-- Copy is Turkish; "en" repeats it until translated (guide_steps_valid asks for both keys).', '']
    keep = [it['id'] for it in k] + ([KEEP] if keep_ships() else [])
    out.append('update public.guides set is_active = false where is_active and id not in (')
    out.append('  ' + ', '.join(q(i) for i in keep) + ');')
    p = polished_keep()
    if keep_ships():
        out.append(f"update public.guides set title = title || {lit({'tr': p['title']['tr']})}, "
                   f"subtitle = subtitle || {lit({'tr': p['sub']})}, intro = intro || {lit({'tr': p['sub']})}, "
                   f"steps = {lit(p['steps'])}, thread = 'sozun_kesilmeden', is_active = true where id = '{KEEP}';")
    out.append('')
    out.append('insert into public.guides (id, pack_id, category, title, subtitle, intro, minutes, tone, is_premium, art,')
    out.append('  sort_order, is_active, steps, is_bit, parent_guide, thread)')
    out.append('values')
    vals = []
    order = Counter()
    for it in k:
        tone, art, _, prem = PACKS[it['pack']]
        art = journey_art(it, art)
        order[it['pack']] += 1
        minutes = 5 if it['is_bit'] else 15
        premium = 'false' if it['is_bit'] else ('true' if prem else 'false')
        sort = order[it['pack']] + (0 if it['is_bit'] else 100)
        vals.append(f"  ({q(it['id'])}, {q(it['pack'])}, '{it['cat']}', {lit(tr2(it['title']))}, {lit(tr2(it['sub']))}, "
                    f"{lit(tr2(it['sub']))}, {minutes}, '{tone}', {premium}, '{art}', {sort}, true, {lit(it['steps'])}, "
                    f"{'true' if it['is_bit'] else 'false'}, null, {q(it['thread'])})")
    out.append(',\n'.join(vals))
    out.append('on conflict (id) do update set pack_id = excluded.pack_id, category = excluded.category,')
    out.append('  title = excluded.title, subtitle = excluded.subtitle, intro = excluded.intro, minutes = excluded.minutes,')
    out.append('  tone = excluded.tone, is_premium = excluded.is_premium, art = excluded.art, sort_order = excluded.sort_order,')
    out.append('  is_active = true, steps = excluded.steps, is_bit = excluded.is_bit, parent_guide = null,')
    out.append('  thread = excluded.thread;')
    out.append('')
    OUT.write_text('\n'.join(out))
    export = [{'id': it['id'], 'pack': it['pack'], 'is_bit': it['is_bit'], 'thread': it['thread'], 'frame': it['frame'],
               'self_score': it['score'], 'judge_score': (JUDGED.get(it['id']) or JUDGED_R3.get(it['id']) or {}).get('score'),
               **({'new_r3': True} if it['r3'] else {}), 'title': it['title'], 'subtitle': it['sub'],
               'steps': [strip_en(s) for s in it['steps']]} for it in k]
    if keep_ships():
      export.append({'id': KEEP, 'pack': 'iletisim', 'is_bit': False, 'thread': 'sozun_kesilmeden', 'frame': 'sozun_kesilmeden', 'self_score': None,
                   'title': p['title']['tr'], 'subtitle': p['sub'], 'steps': [strip_en(s) for s in p['steps']]})
    JSON_OUT.write_text(json.dumps(export, ensure_ascii=False, indent=1) + '\n')
    print(f'wrote {OUT.relative_to(ROOT)} and {JSON_OUT.relative_to(ROOT)} ({len(export)} items)')


def strip_en(s):
    def tr(v):
        return v['tr'] if isinstance(v, dict) and 'tr' in v else v
    o = {'kind': s['kind']}
    for k in ('title', 'body', 'prompt'):
        if k in s:
            o[k] = tr(s[k])
    if 'format' in s:
        o['format'] = 'hearts' if s['format'] == 'scale' else s['format']
    if 'options' in s:
        o['options'] = [tr(x['label']) for x in s['options']]
    if 'scale_labels' in s:
        o['scale'] = [tr(s['scale_labels']['min']), tr(s['scale_labels']['max'])]
    return o


def main():
    items, errs = parse()
    errs += check(items)
    for e in errs:
        print('ERR', e)
    ok = stats(items)
    if '--dups' in sys.argv:
        dups(items, sys.argv[sys.argv.index('--dups') + 1])
        return
    if errs:
        sys.exit(1)
    if '--check' in sys.argv:
        return
    if not ok:
        sys.exit('coverage not met')
    build_sql(items)


if __name__ == '__main__':
    main()
