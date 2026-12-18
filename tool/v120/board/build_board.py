#!/usr/bin/env python3
"""Ateş Yolu content: validates tool/v120/board/content.json and writes
  supabase/migrations/20261111000400_v120_board_cards.sql     (square kinds, card ids/decks/points for the server;
                                                              20261111000200 was the first version, already applied)
  assets/board/board_content.json                             (the texts, for the app)
from the one source, so the server and the app always agree on ids.

The source and the pictures are private (.gitignore): a clone without them has nothing to build, and --check says so
and passes. --sample writes test/features/board/sample_content.json, the same board (kinds, decks, ids, points)
with placeholder lines, which the tests and tool/v120/verify_board.mjs use there.

usage: build_board.py [--check | --sample]
"""
import json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
SRC = ROOT / 'tool/v120/board/content.json'
SQL = ROOT / 'supabase/migrations/20261111000400_v120_board_cards.sql'
POZ = ROOT / 'assets/board/poz'
ASSET = ROOT / 'assets/board/board_content.json'
SAMPLE = ROOT / 'test/features/board/sample_content.json'

KINDS = {'start', 'rest', 'cage', 'gocage', 'deck', 'task', 'again', 'back', 'forward', 'swap'}
DECKS = {'ates': 48, 'soru': 40, 'cesaret': 40, 'poz': 400, 'final': 8}
ICONS = {'flame', 'heart', 'kiss', 'hand', 'eye', 'moon', 'star', 'wine', 'dice', 'swap', 'back', 'forward', 'again',
         'cards', 'rest', 'lock', 'gift', 'music', 'feather', 'crown'}
HUES = {'wine', 'rose', 'coral', 'saffron', 'lav', 'sage', 'sky', 'kraft'}
PLACE = re.compile(r"\{(active|partner)\}('?(in|e|i|nin|ye|yi|a|ı|ın|u|ün|un))?")
BANNED = ('tahmin', 'kocan', 'karın', 'kadın', 'erkek', 'alev')


def problems(c):
    out = []
    sq = c.get('squares', [])
    if len(sq) != 40 or [s.get('idx') for s in sq] != list(range(40)):
        out.append('squares: exactly 40, idx 0..39 in order')
    corners = {0: 'start', 10: 'cage', 20: 'rest', 30: 'gocage'}
    for s in sq:
        i, k = s.get('idx'), s.get('kind')
        if k not in KINDS:
            out.append(f'square {i}: kind {k}')
        if i in corners and k != corners[i]:
            out.append(f'square {i}: must be {corners[i]}')
        if i not in corners and k in ('start', 'cage', 'gocage', 'rest'):
            out.append(f'square {i}: {k} only on its corner')
        if not s.get('title') or len(s['title']) > 14:
            out.append(f'square {i}: title 1-14 chars')
        if not s.get('text'):
            out.append(f'square {i}: no text')
        if s.get('icon') not in ICONS:
            out.append(f'square {i}: icon {s.get("icon")}')
        if s.get('hue') not in HUES:
            out.append(f'square {i}: hue {s.get("hue")}')
        if (k == 'deck') != (s.get('deck') in ('ates', 'soru', 'cesaret', 'poz')):
            out.append(f'square {i}: deck')
        if k in ('back', 'forward') and not (1 <= int(s.get('steps') or 0) <= 4):
            out.append(f'square {i}: steps 1-4')
        if k == 'task' and (not (1 <= int(s.get('alev') or 0) <= 4) or s.get('target') not in ('active', 'partner', 'both')):
            out.append(f'square {i}: task needs alev 1-4 and target')
    ids = set()
    decks = c.get('decks', {})
    for d, n in DECKS.items():
        cards = decks.get(d, [])
        if len(cards) < n:
            out.append(f'deck {d}: {len(cards)} < {n}')
        for card in cards:
            cid = card.get('id', '')
            if not re.match(r'^[a-z][0-9]{2,3}$', cid) or cid in ids:
                out.append(f'card {cid}: bad or duplicate id')
            ids.add(cid)
            if d == 'cesaret' and (not card.get('alt') or not (1 <= int(card.get('sip') or 0) <= 3)):
                out.append(f'card {cid}: cesaret needs alt and sip 1-3')
            if d == 'poz' and (card.get('image') != f'{cid}.webp' or not (POZ / card['image']).is_file() or 'text' in card):
                out.append(f'card {cid}: poz is a picture only (assets/board/poz/{cid}.webp), no text')
            if d != 'final' and not (1 <= int(card.get('alev') or 0) <= 4):
                out.append(f'card {cid}: alev 1-4')
    texts = [s.get('text', '') for s in sq] + [x.get('text', '') + ' ' + x.get('alt', '') for d in decks.values() for x in d if d is not decks.get('poz')]
    for t in texts:
        low = t.lower()
        for b in BANNED:
            if b in low:
                out.append(f'banned "{b}": {t[:60]}')
        for m in re.finditer(r'\{[^}]*\}', t):
            if m.group(0) not in ('{active}', '{partner}'):
                out.append(f'placeholder {m.group(0)}: {t[:60]}')
    norm = [re.sub(r'\W+', ' ', t.lower()).strip() for t in texts if t.strip()]
    if len(norm) != len(set(norm)):
        out.append('duplicate texts')
    return out


def lit(v):
    return 'null' if v is None else "'" + str(v).replace("'", "''") + "'"


def sample(c):
    keep = ('idx', 'kind', 'deck', 'steps', 'alev', 'icon', 'hue', 'target')
    names = {'start': 'Başlangıç', 'cage': 'Kafes', 'rest': 'Mola', 'gocage': 'Kafese git'}
    n = iter(range(1, 10_000))
    out = {'squares': [{**{k: s[k] for k in keep if k in s}, 'title': names.get(s['kind'], f"Kare {s['idx']}"),
                        'text': f"Örnek kare {s['idx']}: {{active}} ve {{partner}} birlikte bir an seçer."} for s in c['squares']],
           'decks': {}}
    for d, cards in c['decks'].items():
        out['decks'][d] = [{**{k: x[k] for k in ('id', 'alev', 'sip', 'image') if k in x},
                            **({} if d == 'poz' else {'text': f"Örnek kart {next(n)}: {{active}}, {{partner}} için bir cümle kurar."}),
                            **({'alt': f"Örnek seçenek {next(n)}: {{active}} bir şarkı açar."} if 'alt' in x else {})}
                           for x in cards]
    return out


def main():
    if not SRC.is_file():
        print('board content is private and not in this clone: nothing to check')
        return
    c = json.loads(SRC.read_text())
    p = problems(c)
    print(f"squares {len(c['squares'])}; " + ', '.join(f'{d} {len(c["decks"].get(d, []))}' for d in DECKS))
    if p:
        print('\n'.join(p), file=sys.stderr)
        sys.exit(1)
    if '--check' in sys.argv:
        return
    if '--sample' in sys.argv:
        SAMPLE.write_text(json.dumps(sample(c), ensure_ascii=False, separators=(',', ':')) + '\n')
        print('wrote', SAMPLE.relative_to(ROOT))
        return
    rows = ',\n'.join(f"  ({s['idx']}, {lit(s['kind'])}, {lit(s.get('deck'))}, {s.get('steps') or 'null'}, {s.get('alev') or 0})"
                      for s in c['squares'])
    cards = ',\n'.join(f"  ({lit(x['id'])}, {lit(d)}, {x.get('alev') or 1})" for d in DECKS for x in c['decks'][d])
    SQL.write_text(f"""-- Ateş Yolu content ids, version 2: the position deck is pictures p001… (tool/v120/board/build_board.py from
-- tool/v120/board/content.json; do not edit).
insert into public.board_squares (idx, kind, deck, steps, alev) values
{rows}
on conflict (idx) do update set kind = excluded.kind, deck = excluded.deck, steps = excluded.steps, alev = excluded.alev;

update public.board_cards set is_active = false;
insert into public.board_cards (id, deck, alev, is_active) values
{cards.replace(')', ', true)')}
on conflict (id) do update set deck = excluded.deck, alev = excluded.alev, is_active = true;
""")
    ASSET.parent.mkdir(parents=True, exist_ok=True)
    ASSET.write_text(json.dumps(c, ensure_ascii=False, separators=(',', ':')))
    print('wrote', SQL.relative_to(ROOT), 'and', ASSET.relative_to(ROOT))


if __name__ == '__main__':
    main()
