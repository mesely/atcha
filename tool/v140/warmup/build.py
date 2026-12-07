#!/usr/bin/env python3
"""Atcha 1.4 warm-up bank: items.py → migration + warmup.json, with checks.

  python3 tool/v140/warmup/build.py            check, dup scan, write the migration and warmup.json
  python3 tool/v140/warmup/build.py --check    check and dup scan only (--strict: a wider dup net)

The dup scan compares every new or rewritten prompt with every prompt active on prod (prod_active.json, a
SELECT-only snapshot: `select id, pack_id, game_type_id, format, prompt->>'tr' p from public.questions where
is_active`), with the rows the other 202612* migrations add, and with the cards before it, by the stems/Jaccard
rule of tool/v120/build_bar.py --dups. prod_warmups.json is the SELECT-only snapshot of the Hızlı Tur, Hangimiz
and Bayrak cards on prod (id, pack, game, thread, tone, prompt, options, follow_up) that keep()/upd() refer to.
"""
import collections
import difflib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(HERE))
import items  # noqa: E402

MIGRATION = ROOT / 'supabase/migrations/20261208000400_v140_warmup_bank.sql'
OUT_JSON = HERE / 'warmup.json'
PROD = HERE / 'prod_active.json'
OLD = HERE / 'prod_warmups.json'
OLD_GAMES = ('hizli_tur', 'who_more', 'red_green')
ROUND1 = HERE / 'round1.json'                   # the new cards as the judges first saw them
JUDGE = HERE / 'judge_cal.json'                 # the calibrated panel: {id, score, note, dup_of?}
SHIP_SCORE = 85                                 # the panel's bar; a dup_of never ships
PASSED_BEFORE = {'w140_md_dr_06', 'w140_hg_il_05', 'w140_bb_eg_02'}   # 90+ in the first panel, untouched since
# per topic, what a game needs on the shelf (daily_round_size, and four ladders and hearts on every topic)
MIN_SCORE = 90

PACKS = {
    'gunluk': 'gn', 'eglenceli': 'eg', 'romantik': 'ro', 'dokunus': 'dk', 'anilar': 'an', 'derin': 'dr',
    'iletisim': 'il', 'birlikte_yasam': 'by', 'sosyal_hayat': 'sh', 'uzak_mesafe': 'um', 'gelecek': 'gl',
    'para': 'pa', 'aile': 'ai', 'kariyer': 'kr', 'evlilik': 'ev', 'kiskanclik': 'ks', 'flortoz': 'fl',
    'kayin_aile': 'ka', 'yakinlik': 'yk', 'arzu': 'ar', 'cesur_gece': 'cg', 'yanimda': 'ym', 'sinirlar': 'si',
    'onarim_baglanma': 'ob', 'takdir_minnet': 'tm', 'iyi_haber': 'ih', 'bizim_evde': 'be', 'dugun_nisan': 'dn',
    'gelenek_degerler': 'gd', 'para_hayat': 'ph',
}
# Bugün's topics (public.today_packs) and their threads (tool/v120/q4/threads/<pack>.tsv, as on prod).
THREADS = {
    'arzu': 'ozlem_bekleyis arzuyu_konusmak opucuk bas_basa_gece cekicilik',
    'dokunus': 'sarilma kanepe_uyku oyunbaz_dokunus dokunusun_dili bizim_dokunusumuz el_ele',
    'iyi_haber': 'kutlamak mujde_vermek kucuk_sevincler sevince_ortak_olmak sevinc_anilari beklenti_heyecan',
    'romantik': 'bas_basa_zaman hayranlik bizim_hikayemiz kucuk_rituellerimiz jest_surpriz sevildigini_hissetmek',
    'yanimda': 'yorgunluk_ve_mola icini_acmak moral_bozukken zor_anda_cesaret yalniz_degilim iyi_gelen_teselli',
    'anilar': 'zamanla_biz ilk_zamanlar unutulmaz_gunler bize_hatirlatanlar beklenmedik_anlar',
    'cesur_gece': 'istek_fisilti oyun_rol yakinken yeni_denemek guven macera_kacamak',
    'derin': 'seni_sekillendirenler icimizden_gecenler dunden_bugune zor_gunler_ve_cesaret huzur_ve_ev_hissi',
    'eglenceli': 'birlikte_macera sakalar_ve_iddialar gulme_halleri tuhafliklarimiz ic_cocuk',
    'flortoz': 'bakislar_ve_isaretler cekicilik_ve_iltifat mesajlasma romantik_jestler oyunbaz_kur ilk_kivilcim',
    'gelecek': 'bizim_adetlerimiz hayallerimiz onumuzdeki_yil yeni_bir_ugras cesaret_ve_destek',
    'iletisim': 'anlatirken_dinlerken gun_icinden_paylasmak satir_aralari anlasmazlik_ve_yumusama uzun_sohbetler bizim_dilimiz',
    'sosyal_hayat': 'davetler grup_keyfi sosyal_enerji dostluklar kalabalikta_biz arkadas_cevremiz',
    'takdir_minnet': 'gorulen_emek hediye_jest tesekkur_etmek kucuk_iyilikler sende_sevdigim senden_bana_gecen iyi_ki',
    'uzak_mesafe': 'kavusma aramalarimiz iki_sehir uzaktan_ozen ozlem_ve_veda gunun_icinden bu_donem_ve_sonrasi',
    'yakinlik': 'yan_yana tatli_sozler gece_uyku ilk_adim acilmak bakislar',
}
THREADS = {k: set(v.split()) for k, v in THREADS.items()}
FLIRTY_PACKS = {'arzu', 'cesur_gece'}           # every card flirty (low); flortoz/yakinlik mark theirs one by one
DEEP_PACKS = {'derin', 'iletisim', 'yanimda', 'gelecek', 'para', 'aile', 'kariyer', 'evlilik', 'kiskanclik',
              'kayin_aile', 'sinirlar', 'onarim_baglanma', 'para_hayat'}
PACK_CONSTRUCT = {
    'gunluk': 'self_disclosure', 'eglenceli': 'play', 'romantik': 'shared_meaning', 'dokunus': 'responsiveness',
    'anilar': 'shared_meaning', 'derin': 'self_disclosure', 'iletisim': 'responsiveness',
    'birlikte_yasam': 'shared_meaning', 'sosyal_hayat': 'play', 'uzak_mesafe': 'responsiveness',
    'gelecek': 'self_expansion', 'para': 'shared_meaning', 'aile': 'family_boundaries', 'kariyer': 'support',
    'evlilik': 'shared_meaning', 'kiskanclik': 'responsiveness', 'flortoz': 'play', 'kayin_aile': 'family_boundaries',
    'yakinlik': 'self_disclosure', 'arzu': 'sexual_communication', 'cesur_gece': 'sexual_communication',
    'yanimda': 'support', 'sinirlar': 'autonomy', 'onarim_baglanma': 'repair', 'takdir_minnet': 'appreciation',
    'iyi_haber': 'capitalization', 'bizim_evde': 'play', 'dugun_nisan': 'shared_meaning',
    'gelenek_degerler': 'shared_meaning', 'para_hayat': 'shared_meaning',
}
# construct → (target_effect, followup_type, evidence_ids), as the existing warm-up rows pair them
CONSTRUCT_META = {
    'play': ('neşe', 'curiosity', []),
    'appreciation': ('takdir', 'validate', ['algoe_2016']),
    'self_disclosure': ('yakınlık', 'curiosity', ['collins_miller_1994', 'laurenceau_1998']),
    'shared_meaning': ('yakınlık', 'curiosity', ['fiese_2002']),
    'support': ('destek', 'curiosity', ['laurenceau_1998']),
    'repair': ('onarım', 'curiosity', ['gottman_1998']),
    'responsiveness': ('duyarlılık', 'curiosity', ['laurenceau_1998']),
    'autonomy': ('merak', 'curiosity', ['deci_2006']),
    'sexual_communication': ('flört', 'curiosity', []),
    'self_expansion': ('hayal', 'curiosity', ['aron_2000']),
    'capitalization': ('neşe', 'capitalize', ['gable_2004']),
    'family_boundaries': ('merak', 'curiosity', ['bryant_2001']),
    'curiosity': ('merak', 'curiosity', ['aron_1997']),
    'empathic_accuracy': ('duyarlılık', 'curiosity', []),
}
GAME = {'merdiven': 'md', 'fark_ettim': 'fe', 'hizli_tur': 'ht', 'who_more': 'hg', 'red_green': 'bb'}
FORMAT = {'merdiven': 'rank', 'fark_ettim': 'scale', 'hizli_tur': 'binary', 'who_more': 'who', 'red_green': 'choice'}
FLAGS = [{'id': 'red', 'label': {'tr': 'Kırmızı bayrak'}}, {'id': 'grey', 'label': {'tr': 'Gri bayrak'}},
         {'id': 'green', 'label': {'tr': 'Yeşil bayrak'}}]
BANNED = [r'\bpartner', r'acele yok', r'mühürlen', r'bekleniyor', r'\d', r'\bdakika']


def judged():
    return {x['id']: x for x in json.loads(JUDGE.read_text())} if JUDGE.exists() else {}


def passes(rid, panel):
    x = panel.get(rid)
    return x is None or (x['score'] >= SHIP_SCORE and not x.get('dup_of'))


def rows(cut=None, pending=None):
    """New cards; with `cut` (a list), the ones the panel turned down go there instead of into the bank."""
    out, n = [], collections.Counter()
    panel = judged() if cut is not None else {}
    pinned = {it['id'] for src in (items.M, items.F, items.H, items.W, items.B) for it in src if it.get('id')}
    for pid in pinned:                            # later cards number on after the last pinned one
        g, p, k = re.fullmatch(r'w140_([a-z]+)_([a-z]+)_(\d+)', pid).groups()
        key = (next(x for x, y in GAME.items() if y == g), next(x for x, y in PACKS.items() if y == p))
        n[key] = max(n[key], int(k))
    for game, src in (('merdiven', items.M), ('fark_ettim', items.F), ('hizli_tur', items.H),
                      ('who_more', items.W), ('red_green', items.B)):
        for it in src:
            if it['score'] < MIN_SCORE:
                continue
            pack = it['pack']
            if it.get('id'):
                rid, status = it['id'], 'new'
            else:
                n[(game, pack)] += 1
                while f"w140_{GAME[game]}_{PACKS[pack]}_{n[(game, pack)]:02d}" in pinned:
                    n[(game, pack)] += 1
                rid, status = f"w140_{GAME[game]}_{PACKS[pack]}_{n[(game, pack)]:02d}", 'new'
            con = it.get('con') or ('appreciation' if game == 'fark_ettim'
                                    else 'play' if game in ('hizli_tur', 'who_more') and PACK_CONSTRUCT[pack] not in (
                                        'sexual_communication', 'appreciation', 'support', 'repair')
                                    else PACK_CONSTRUCT[pack])
            tone = it.get('tone') or ('flirty' if pack in FLIRTY_PACKS
                                      else 'deep' if (game == 'merdiven' and it['depth'] == 3)
                                      or (game == 'red_green' and pack in DEEP_PACKS | {'derin'})
                                      else 'light')
            effect, fu_type, ev = CONSTRUCT_META[con]
            if con == 'play' and tone == 'flirty':
                effect = 'flört'
            depth = it.get('depth') or (2 if game == 'red_green' else 1)
            r = dict(id=rid, src=it, status=status, pack=pack, game=game,
                     format=FORMAT[game], prompt=it['prompt'], thread=it['thread'], depth=depth, tone=tone,
                     construct=con, target_effect=effect, followup_type=fu_type, evidence_ids=ev,
                     intensity='low' if tone == 'flirty' else None, score=it['score'],
                     options=None, scale_labels=None, follow_up=None, round=it.get('round'),
                     judge=panel.get(rid, {}).get('score'))
            if game in ('merdiven', 'hizli_tur'):
                r['options'] = [{'id': 'abcd'[i], 'label': {'tr': o}} for i, o in enumerate(it['options'])]
            elif game == 'red_green':
                r['options'] = FLAGS
                r['follow_up'] = {'tr': it['follow_up']}
            if game == 'fark_ettim':
                r['scale_labels'] = {'kind': 'hearts', 'min': {'tr': it['lo']}, 'max': {'tr': it['hi']}}
            if cut is not None and it.get('round') == 'r4' and rid not in panel:
                if pending is not None:
                    pending.append(r)             # written for the panel; ships only once it has passed
                continue
            (out if passes(rid, panel) else cut).append(r)
    return out


def old_cards():
    """keep() and upd() as rows, plus the ids of every other old card of those games (they retire).
    A rewrite the panel turned down retires too: neither its old nor its new words ship."""
    old = {q['id']: q for q in json.loads(OLD.read_text())}
    panel = judged()
    out, probs = [], []
    for oid in items.KEEP:
        q = old.get(oid)
        if not q:
            probs.append(f'keep {oid}: not an active warm-up on prod')
            continue
        out.append(dict(id=oid, status='unchanged', pack=q['pack_id'], game=q['game_type_id'], format=q['format'],
                        prompt=q['p'], options=q['options'], scale_labels=None,
                        follow_up={'tr': q['fu']} if q['fu'] else None, thread=q['thread'], depth=None,
                        tone=q['tone'], score=None))
    for u in items.UPD:
        q = old.get(u['id'])
        if not q:
            probs.append(f"upd {u['id']}: not an active warm-up on prod")
            continue
        if u['score'] < MIN_SCORE or not passes(u['id'], panel):
            continue
        g = q['game_type_id']
        if (u['options'] is not None) != (g == 'hizli_tur') or (u['follow_up'] is not None) != (g == 'red_green'):
            probs.append(f"upd {u['id']}: options only for Hızlı Tur, follow_up only for Bayrak ({g})")
            continue
        opts = ([{'id': 'ab'[i], 'label': {'tr': o}} for i, o in enumerate(u['options'])] if u['options']
                else q['options'])
        out.append(dict(id=u['id'], status='rewritten', pack=q['pack_id'], game=g, format=q['format'],
                        prompt=u['prompt'], options=opts, scale_labels=None,
                        follow_up={'tr': u['follow_up']} if u['follow_up'] else None, thread=q['thread'],
                        depth=None, tone=q['tone'], score=u['score'], judge=panel.get(u['id'], {}).get('score'),
                        old_prompt=q['p'],
                        old_options=q['options'] if u['options'] else None,
                        old_follow_up=q['fu'] if u['follow_up'] else None))
    touched = {r['id'] for r in out}
    if len(touched) != len(items.KEEP) + sum(1 for u in items.UPD if u['score'] >= MIN_SCORE and passes(u['id'], panel)):
        probs.append('an old card is kept or rewritten twice')
    retired = [q for q in old.values() if q['game_type_id'] in OLD_GAMES and q['id'] not in touched]
    return out, retired, probs


ROUND = {'merdiven': 2, 'fark_ettim': 3, 'hizli_tur': 4, 'who_more': 3, 'red_green': 3}   # daily_round_size
CLOSENESS = {'flortoz', 'dokunus', 'yakinlik', 'arzu', 'cesur_gece'}    # Bugün deals them to flirty-on couples only


def coverage(rs):
    """Which (topic, game) pairs cannot fill a round (topic_game_ok never deals them), for a flirty-on couple and,
    outside the flirty topics, for one without. Quality over coverage: such a pair is allowed, but each of
    Bugün's topics must keep three playable games for every couple it is dealt to."""
    probs, unplayable = [], []
    for p in PACKS:
        ok = 0
        for g, need in ROUND.items():
            mine = [r for r in rs if r['pack'] == p and r['game'] == g]
            light = [r for r in mine if r['tone'] != 'flirty']
            if len(mine) < need:
                unplayable.append((p, g, len(mine), need, 'every couple'))
            elif p not in FLIRTY_PACKS and len(light) < need:
                unplayable.append((p, g, len(light), need, 'couples without flirty cards'))
            if len(light if p in THREADS and p not in CLOSENESS else mine) >= need:
                ok += 1
        if p in THREADS and ok < 3:
            (print if '--accept-thin-today' in sys.argv else probs.append)(
                f'Bugün topic {p}: only {ok} playable games (needs 3)')
    return probs, unplayable


def check(rs):
    probs = []
    for r in rs:
        if r['status'] == 'unchanged' and not r['id'].startswith('w140_'):
            continue                      # the judges' 90+ cards on prod stay word for word
        texts = [r['prompt']] + [o['label']['tr'] for o in (r['options'] or [])]
        if r['scale_labels']:
            texts += [r['scale_labels']['min']['tr'], r['scale_labels']['max']['tr']]
        if r['follow_up']:
            texts.append(r['follow_up']['tr'])
        for t in texts:
            for pat in BANNED:
                if re.search(pat, t, flags=re.I):
                    probs.append(f"{r['id']}: banned {pat!r} in {t!r}")
            if t != t.strip() or '  ' in t or "'" in t or '"' in t:
                probs.append(f"{r['id']}: spacing or straight quote in {t!r}")
        if not r['prompt'].rstrip('”').endswith(('?', '.')):
            probs.append(f"{r['id']}: prompt does not end with ? or .")
        if r['game'] == 'merdiven':
            labels = [o['label']['tr'] for o in r['options']]
            if len(labels) != 4 or len(set(labels)) != 4:
                probs.append(f"{r['id']}: merdiven needs four different rungs")
            for l in labels:
                if len(l) > 22:
                    probs.append(f"{r['id']}: rung over 22 chars ({len(l)}): {l}")
            if r['depth'] not in (1, 2, 3):
                probs.append(f"{r['id']}: merdiven depth {r['depth']}")
        if r['game'] == 'fark_ettim':
            if 'ne kadar' not in r['prompt']:
                probs.append(f"{r['id']}: hearts prompt without “ne kadar”")
            for l in (r['scale_labels']['min']['tr'], r['scale_labels']['max']['tr']):
                if len(l) > 22:
                    probs.append(f"{r['id']}: heart label over 22 chars: {l}")
        if r['game'] == 'hizli_tur':
            for o in r['options']:
                if len(o['label']['tr']) > 24:
                    probs.append(f"{r['id']}: binary label long: {o['label']['tr']}")
        if r['game'] == 'who_more' and not r['prompt'].startswith('Hangimiz '):
            probs.append(f"{r['id']}: who prompt must start with Hangimiz")
        if r['game'] == 'red_green' and not r['prompt'].startswith('Biri, '):
            probs.append(f"{r['id']}: flag prompt must start with “Biri,”")
        if r['status'] == 'rewritten':
            pass                          # keeps the thread it has on prod
        elif r['pack'] in THREADS:
            if r['thread'] not in THREADS[r['pack']]:
                probs.append(f"{r['id']}: thread {r['thread']} not a thread of {r['pack']}")
        elif r['thread'] is not None:
            probs.append(f"{r['id']}: {r['pack']} has no threads")
        if r['status'] == 'new' and not r['id'].startswith('w140_'):
            probs.append(f"{r['id']}: new cards are w140_")
        if len(r['id']) > 60 or not re.fullmatch(r'[a-z0-9_]+', r['id']):
            probs.append(f"{r['id']}: bad id")
    panel = judged()
    for r in rs:
        if r['id'].startswith('w140_') and r['id'] not in panel and r['id'] not in PASSED_BEFORE and r.get('round') != 'r4':
            probs.append(f"{r['id']}: would ship without the panel")
    ids = [r['id'] for r in rs]
    if len(ids) != len(set(ids)):
        probs.append('duplicate ids')
    for p in PACKS:
        if p in THREADS:
            depths = {r['depth'] for r in rs if r['game'] == 'merdiven' and r['pack'] == p}
            if len(depths) < 2:
                print(f'note merdiven/{p}: one depth only {sorted(depths)}')
    return probs


# ─── near-duplicates (tool/v120/build_bar.py --dups) ────────────────────────────────────────────────────
def norm(s):
    return re.sub(r'\s+', ' ', re.sub(r'[^\w\s]', ' ', s.lower(), flags=re.U)).strip()


STOP = {'bir', 'bu', 'mi', 'mı', 'mu', 'mü', 've', 'da', 'de', 'ne', 'en', 'çok', 'daha', 'ile', 'için', 'gibi', 'her',
        'o', 'ben', 'sen', 'biz', 'sana', 'bana', 'beni', 'seni', 'bize', 'hangisi', 'hangimiz', 'sırala', 'partnerin',
        'partnerine', 'partnerini', 'partnerinin'}
if '--strict' not in sys.argv:
    STOP |= {'kadar', 'biri', 'üste', 'çıkar', 'hangi'}


def core(s):
    return ' '.join(w for w in norm(s).split() if w not in STOP)


def stems(s):
    return {w[:5] for w in norm(s).split() if w not in STOP and len(w) > 2}


def dups(rs, retired, cut=()):
    prod = json.loads(PROD.read_text())
    rewritten = {r['id'] for r in rs if r['status'] == 'rewritten'}
    retiring = {q['id'] for q in prod if q['game_type_id'] in ('fark_ettim', 'merdiven') and q['format'] == 'text'}
    retiring |= {q['id'] for q in retired}
    pool = [(q['id'], q['game_type_id'] or 'daily', q['p']) for q in prod if q['id'] not in rewritten]
    # rows other 1.4 migrations add next to this one (the day bank, …)
    row = re.compile(r"^  \('([a-z0-9_]+)', '[a-z_]+', (?:'([a-z_]+)'|null), '[a-z]+', \$j\$(\{.*?\})\$j\$::jsonb", re.M)
    for f in sorted(MIGRATION.parent.glob('202612*.sql')):
        if f != MIGRATION:
            pool += [(i, g or 'daily', json.loads(js)['tr']) for i, g, js in row.findall(f.read_text())]
    bad, soft = [], []
    seen = []
    for r in rs:
        if r['status'] == 'unchanged' and not r['id'].startswith('w140_'):
            continue
        nc, ns = core(r['prompt']), stems(r['prompt'])
        extra = [(c['id'], c['game'], c['prompt']) for c in cut] if r.get('round') in ('r3', 'r4') else []
        for oid, og, op in pool + seen + extra:
            if oid == r['id']:
                continue
            oc, os_ = core(op), stems(op)
            jac = len(ns & os_) / max(1, len(ns | os_))
            if jac < 0.34 and nc != oc:
                continue
            ratio = difflib.SequenceMatcher(None, nc, oc).ratio()
            if nc == oc or ratio >= 0.78 or (jac >= 0.6 and len(ns) >= 4):
                line = f"{r['id']} ({r['game']}) ~ {oid} ({og}) r={ratio:.2f} j={jac:.2f}: {r['prompt'][:70]} | {op[:70]}"
                (soft if oid in retiring else bad).append(line)
                break
        seen.append((r['id'], r['game'], r['prompt']))
    return bad, soft


# ─── SQL ────────────────────────────────────────────────────────────────────────────────────────────────
def lit(obj):
    s = json.dumps(obj, ensure_ascii=False)
    assert '$j$' not in s
    return f'$j${s}$j$::jsonb'


def s_(v):
    return 'null' if v is None else "'" + str(v).replace("'", "''") + "'"


def arr(xs):
    return "'{}'::text[]" if not xs else 'array[' + ', '.join(s_(x) for x in xs) + ']::text[]'


def sql(rs, retired):
    ins = [r for r in rs if r['id'].startswith('w140_')]
    upd = [r for r in rs if r['status'] == 'rewritten']
    keep = [r for r in rs if r['status'] == 'unchanged' and not r['id'].startswith('w140_')]
    cnt = collections.Counter(r['game'] for r in ins)
    vals = []
    for r in ins:
        vals.append(
            f"  ({s_(r['id'])}, {s_(r['pack'])}, {s_(r['game'])}, {s_(r['format'])}, {lit({'tr': r['prompt']})}, "
            f"{lit(r['options']) if r['options'] else 'null'}, {lit(r['scale_labels']) if r['scale_labels'] else 'null'}, "
            f"{s_(r['tone'])}, null, true, null, {s_(r['construct'])}, {r['depth']}, 'R0', {s_(r['target_effect'])}, "
            f"'{{}}'::text[], {s_(r['followup_type'])}, {arr(r['evidence_ids'])}, "
            f"{lit(r['follow_up']) if r['follow_up'] else 'null'}, array['tr'], {s_(r['intensity'])}, {s_(r['thread'])})")
    upds = []
    for r in upd:
        sets = [f"prompt = {lit({'tr': r['prompt']})}"]
        if r['game'] == 'hizli_tur':
            sets.append(f"options = {lit(r['options'])}")
        if r['game'] == 'red_green':
            sets.append(f"follow_up = {lit(r['follow_up'])}")
        upds.append(f"update public.questions set {', '.join(sets)}, content_version = content_version + 1\n"
                    f"where id = {s_(r['id'])} and is_active;")
    gone = sorted(q['id'] for q in retired)
    gone_sql = ',\n  '.join(', '.join(s_(x) for x in gone[i:i + 6]) for i in range(0, len(gone), 6))
    ucnt = collections.Counter(r['game'] for r in upd)
    r3 = sum(1 for r in ins if r.get('round') == 'r3')
    head = f"""-- Atcha 1.4 — warm-ups without writing (Isınma). Generated by tool/v140/warmup/build.py from items.py.
--
-- Every warm-up is now a tap: nobody types in the warm-up any more.
--   * Merdiven: a ladder of four short, comparable rungs; each of you orders them top to bottom and the two
--     ladders are compared (format `rank`). Depths 1–3 stay spread per topic so a round can climb.
--   * Fark Ettim: what you noticed in the other one, one to five hearts (format `scale`,
--     scale_labels {{"kind": "hearts", "min", "max"}}, the shape Kaç Kalp uses). Warm, often funny, never a test.
--   * Hızlı Tur, Hangimiz Daha…? and Hangi Bayrak? keep only cards a calibrated editors' panel passed:
--     {len(keep)} stay as they are, {len(upd)} are rewritten in place (same id; content_version moves on), the other
--     {len(gone)} leave the catalogue, and new cards fill every topic back up.
--   * New cards are only the ones the panel passed ({SHIP_SCORE}+, no near-duplicate; {r3} of them from the third
--     round). Quality over coverage: a topic left without a full round of a game is simply never dealt that
--     game (topic_game_ok); build.py and verify.mjs list those pairs.
-- Nothing is deleted: retired cards stay in answers, history and the no-repeat memory (activity_items carry their
-- own copy of the text).
-- New: merdiven {cnt['merdiven']}, fark_ettim {cnt['fark_ettim']}, hizli_tur {cnt['hizli_tur']}, who_more {cnt['who_more']}, red_green {cnt['red_green']}.
-- Rewritten: hizli_tur {ucnt['hizli_tur']}, who_more {ucnt['who_more']}, red_green {ucnt['red_green']}.
begin;

-- the written warm-ups retire
update public.questions set is_active = false, content_version = content_version + 1
where game_type_id in ('fark_ettim', 'merdiven') and format = 'text' and is_active;

-- Hızlı Tur, Hangimiz and Bayrak cards under the bar retire
update public.questions set is_active = false, content_version = content_version + 1
where is_active and id in (
  {gone_sql});

-- the ones worth keeping, rewritten in place
"""
    ins_head = """
insert into public.questions (id, pack_id, game_type_id, format, prompt, options, scale_labels, tone, daily_rank, is_active, presentation, construct, depth, risk, target_effect, cultural_tags, followup_type, evidence_ids, follow_up, locales, intensity, thread) values
"""
    return head + '\n'.join(upds) + '\n' + ins_head + ',\n'.join(vals) + '\non conflict (id) do nothing;\n\ncommit;\n'


def labels(r):
    if r['game'] in ('merdiven', 'hizli_tur'):
        return [o['label']['tr'] for o in r['options']]
    if r['scale_labels']:
        return [r['scale_labels']['min']['tr'], r['scale_labels']['max']['tr']]
    return [r['follow_up']['tr']] if r['follow_up'] else []


def since_judging(r, first):
    """A new card against the judged first draft: unchanged, rewritten (same idea, new words) or new."""
    mine = [o for o in first if o['pack'] == r['pack'] and o['game'] == r['game']]
    if any(o['prompt'] == r['prompt'] and o['labels'] == labels(r) for o in mine):
        return 'unchanged', None
    best = max(mine, default=None, key=lambda o: difflib.SequenceMatcher(None, norm(o['prompt']), norm(r['prompt'])).ratio()
               + (1 if o['labels'] == labels(r) or o['prompt'] == r['prompt'] else 0))
    if best and (best['prompt'] == r['prompt'] or best['labels'] == labels(r)
                 or difflib.SequenceMatcher(None, norm(best['prompt']), norm(r['prompt'])).ratio() >= 0.55):
        return 'rewritten', best['id']
    return 'new', None


def main():
    cut, pending = [], []
    rs = rows(cut, pending)
    old, retired, probs = old_cards()
    rs += old
    cov, unplayable = coverage(rs)
    probs += check(rs + pending) + cov
    for p, g, n, need, who in unplayable:
        print(f'unplayable {p}/{g}: {n} of {need} ({who})')
    bad, soft = dups(rs + pending, retired, cut)
    for p in probs:
        print('PROBLEM', p)
    for d in bad:
        print('DUP', d)
    for d in soft:
        print('near a retiring card (ok)', d)
    cnt = collections.Counter((r['status'], r['game']) for r in rs)
    for st in ('new', 'rewritten', 'unchanged'):
        print(st, {g: cnt[(st, g)] for g in FORMAT if cnt[(st, g)]})
    dropped = sum(1 for src in (items.M, items.F, items.H, items.W, items.B, items.UPD) for it in src
                  if it['score'] < MIN_SCORE)
    print('retired old cards', len(retired), '| drafts under', MIN_SCORE, 'not built:', dropped,
          '| new cards the panel turned down:', len(cut))
    print('r4 candidates waiting for the panel (not in the migration)',
          dict(collections.Counter(r['game'] for r in pending)))
    print('r3 candidates', dict(collections.Counter(r['game'] for r in rs if r.get('round') == 'r3')))
    if probs or bad:
        sys.exit(1)
    if '--check' in sys.argv:
        return
    MIGRATION.write_text(sql(rs, retired))
    first = json.loads(ROUND1.read_text())
    for r in rs:
        if r['id'].startswith('w140_'):
            r['since_judging'], r['round1_id'] = since_judging(r, first)
    print('new cards since judging', dict(collections.Counter(r['since_judging'] for r in rs if r.get('since_judging'))))
    keys = ('id', 'status', 'round', 'judge', 'since_judging', 'round1_id', 'pack', 'game', 'format', 'prompt', 'options', 'scale_labels', 'follow_up', 'thread',
            'depth', 'tone', 'score')
    order = {'new': 0, 'rewritten': 1, 'unchanged': 2}
    rs = [dict(r, round=r.get('round') or ('r2' if r['id'].startswith('w140_') else None)) for r in rs]
    out = [dict({k: r.get(k) for k in keys if r.get(k) is not None or k in ('thread', 'depth')}, **({k: r[k] for k in ('old_prompt', 'old_options', 'old_follow_up')
                                                 if r.get(k)} if r['status'] == 'rewritten' else {}))
           for r in sorted(rs, key=lambda r: (order[r['status']], list(FORMAT).index(r['game']), r['pack'], r['id']))]
    out += [{'id': q['id'], 'status': 'retired', 'pack': q['pack_id'], 'game': q['game_type_id'], 'prompt': q['p']}
            for q in sorted(retired, key=lambda q: q['id'])]
    out += [{k: r.get(k) for k in ('id', 'round', 'pack', 'game', 'format', 'prompt', 'options', 'scale_labels',
                                    'follow_up', 'thread', 'depth', 'tone')} | {'status': 'pending'}
            for r in pending]
    out += [{'id': c['id'], 'status': 'cut', 'pack': c['pack'], 'game': c['game'], 'prompt': c['prompt'],
             'judge': c['judge']} for c in sorted(cut, key=lambda c: c['id'])]
    OUT_JSON.write_text(json.dumps(out, ensure_ascii=False, indent=1) + '\n')
    print('wrote', MIGRATION.relative_to(ROOT), 'and', OUT_JSON.relative_to(ROOT))


if __name__ == '__main__':
    main()
