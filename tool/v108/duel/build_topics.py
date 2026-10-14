#!/usr/bin/env python3
"""Writes supabase/migrations/20261018005600_v108_duel_topics.sql: nine new
duel topics (64 options each, seven languages) built from Wikidata labels
(CC0) and Netflix's open Top 10 data. Hand-picked names (names.json, names2.json)
were resolved to Wikidata items by tool/v108/weekly/resolve.py; this script
cleans, dedupes, fills to 64 and writes SQL. No posters or photos."""
import csv, io, json, pathlib, re

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
LANGS = ['tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk']
R = json.loads((HERE / 'data/resolved.json').read_text())
R2 = json.loads((HERE / 'data/resolved2.json').read_text())
R3 = json.loads((HERE / 'data/resolved3.json').read_text())
BAD_QID = {'Q25352057', 'Q3567446'}
WD = {'name': 'Wikidata', 'url': 'https://www.wikidata.org', 'license': 'CC0 1.0'}
NF = {'name': 'Wikidata + Netflix Tudum Top 10', 'url': 'https://www.netflix.com/tudum/top10', 'license': 'CC0 1.0 / Netflix public data'}

def lab(e):
    lb = e['labels']
    out = {}
    for l in LANGS:
        v = lb.get(l.lower()) or lb.get(l) or lb.get('en') or lb.get('mul') or next(iter(lb.values()), None)
        out[l] = v
    return out

def T(tr, en, es, pt, de, fr, uk):
    return {'tr': tr, 'en': en, 'es': es, 'pt-BR': pt, 'de': de, 'fr': fr, 'uk': uk}

BAD = {  # wrong matches found on review: search text -> skip
    'yemekler': {'Hummus', 'Phở', 'Pho', 'Ratatouille', 'Pizza?'},
    'filmler': {'The Godfather', 'Ghost', 'Shrek', 'Joker', 'Toy Story', 'Frozen', 'Up', 'Finding Nemo', 'WALL-E', 'Ratatouille', 'Inside Out', 'The Lion King', 'Spirited Away'},
    'sporlar': {'Dance', 'Bowling', 'Paragliding', 'Marathon', 'Zumba', 'Ultimate', 'CrossFit', 'Kayaking', 'Chess', 'Cooking'},
    'animasyon': {'Cinderella', 'Pinocchio', 'The Jungle Book', 'Cars', 'Shrek'},
    'muzik': {'Sezen Aksu', 'Tarkan', 'Barış Manço', 'Ajda Pekkan', 'Zeki Müren', 'Müslüm Gürses', 'Mor ve Ötesi', 'Yüzyüzeyken Konuşuruz', 'Coez', 'Duman'},
    'diziler': {'Shogun', 'Chernobyl'},
    'sehirler': set(), 'ulkeler': set(),
}

def collect(topic, extra=()):
    items, seen = [], set()
    for src in (R.get(topic, []), R2.get(topic, []), R3.get(topic, []), *extra):
        for e in src:
            if e['search'] in BAD.get(topic, set()) or e['qid'] in seen or e['qid'] in BAD_QID:
                continue
            seen.add(e['qid'])
            items.append(lab(e))
    return items

def upper(o): return {k: (v[:1].upper() + v[1:]) if v else v for k, v in o.items()}

topics = []
def add(id_, sort, title, items, source, tone='light'):
    items = [upper(i) for i in items]
    # drop label duplicates (same Turkish and English text)
    seen, uniq = set(), []
    for it in items:
        k = (it['en'] or '').lower()
        if k in seen: continue
        seen.add(k); uniq.append(it)
    import os
    if os.environ.get('SHORT'):
        print(id_, len(uniq)); return
    assert len(uniq) >= 64, (id_, len(uniq))
    topics.append({'id': id_, 'sort': sort, 'title': title, 'items': uniq[:64], 'source': source, 'tone': tone})

# Netflix: the open Top 10 table + Netflix originals from Wikidata
tsv = list(csv.DictReader(io.StringIO((HERE.parent / 'weekly/data/netflix_most_popular.tsv').read_text()), delimiter='\t'))
nf_titles = []
for r in sorted(tsv, key=lambda r: (r['category'], int(r['rank']))):
    if r['show_title'] not in nf_titles and r['show_title'].upper() != 'DAHMER':
        nf_titles.append(r['show_title'])
nf = [{l: t for l in LANGS} for t in nf_titles]
orig = json.loads((HERE / 'data/netflix_dizi.json').read_text())
for e in orig:
    if all(l.lower() in e or l in e for l in ('tr', 'en')) and e['en'] not in nf_titles:
        nf.append({l: e.get(l.lower()) or e.get(l) or e['en'] for l in LANGS})
        nf_titles.append(e['en'])

anim_extra = [{'qid': r['qid'], 'search': r.get('en', ''), 'labels': {l.lower(): r.get(l.lower()) for l in LANGS if r.get(l.lower())} | {'en': r.get('en')}}
              for r in json.loads((HERE / 'data/animasyon.json').read_text()) if r.get('en') and 'Bad Cat' not in r['en'] and 'Cocoracto' not in r['en']]

add('film_gecesi', 160, T('Bu akşam hangi filmi izleyelim?', 'Which film shall we watch tonight?', '¿Qué película vemos esta noche?', 'Qual filme vamos ver hoje à noite?', 'Welchen Film schauen wir heute Abend?', 'Quel film regarde-t-on ce soir ?', 'Який фільм подивимося сьогодні ввечері?'), collect('filmler'), WD)
add('dizi_maratonu', 170, T('Hangi diziyi maraton yapalım?', 'Which series shall we binge?', '¿Qué serie maratoneamos?', 'Qual série vamos maratonar?', 'Welche Serie bingen wir?', 'Quelle série enchaîne-t-on ?', 'Який серіал передивимося запоєм?'), collect('diziler'), WD)
add('netflix_gecesi', 180, T('Netflix’te hangisini açalım?', 'What shall we put on Netflix?', '¿Qué ponemos en Netflix?', 'O que vamos colocar na Netflix?', 'Was schauen wir auf Netflix?', 'Qu’est-ce qu’on lance sur Netflix ?', 'Що ввімкнемо на Netflix?'), nf, NF)
add('cizgi_film', 190, T('Hangi çizgi filmi izleyelim?', 'Which animated film shall we watch?', '¿Qué película de animación vemos?', 'Qual animação vamos assistir?', 'Welchen Animationsfilm schauen wir?', 'Quel film d’animation regarde-t-on ?', 'Яку анімацію подивимося?'), collect('animasyon', (anim_extra,)), WD)
add('konser', 200, T('Hangi konsere gidelim?', 'Whose concert shall we go to?', '¿A qué concierto vamos?', 'A qual show vamos?', 'Zu welchem Konzert gehen wir?', 'À quel concert va-t-on ?', 'На чий концерт підемо?'), collect('muzik'), WD)
add('hafta_sonu_sehri', 210, T('Hafta sonu kaçamağı için hangi şehir?', 'Which city for a weekend getaway?', '¿Qué ciudad para una escapada de fin de semana?', 'Qual cidade para uma escapada de fim de semana?', 'Welche Stadt für einen Wochenendtrip?', 'Quelle ville pour une escapade de week-end ?', 'Яке місто для втечі на вихідні?'), collect('sehirler'), WD)
add('hayal_tatil', 220, T('Hayalimizdeki tatil için hangi ülke?', 'Which country for our dream holiday?', '¿Qué país para nuestras vacaciones soñadas?', 'Qual país para as nossas férias dos sonhos?', 'Welches Land für unseren Traumurlaub?', 'Quel pays pour nos vacances de rêve ?', 'Яка країна для відпустки мрії?'), collect('ulkeler'), WD)
add('birlikte_etkinlik', 230, T('Birlikte hangi etkinliği yapalım?', 'Which activity shall we do together?', '¿Qué actividad hacemos juntos?', 'Qual atividade vamos fazer juntos?', 'Welche Aktivität machen wir zusammen?', 'Quelle activité fait-on ensemble ?', 'Яке заняття оберемо разом?'), collect('sporlar'), WD)
add('dunya_yemegi', 240, T('Bu akşam dünya mutfağından hangisi?', 'Which dish from around the world tonight?', '¿Qué plato del mundo esta noche?', 'Qual prato do mundo hoje à noite?', 'Welches Gericht aus aller Welt heute Abend?', 'Quel plat du monde ce soir ?', 'Яка страва світової кухні сьогодні ввечері?'), collect('yemekler'), WD)

if os.environ.get('SHORT') if (os := __import__('os')) else 0:
    raise SystemExit

def lit(o):
    s = json.dumps(o, ensure_ascii=False)
    assert '$j$' not in s
    return f"$j${s}$j$::jsonb"

def arr(xs):
    return 'array[' + ', '.join("'" + x.replace("'", "''") + "'" for x in xs) + ']::text[]'

out = ['''-- Atcha HS 1.0.8 — nine new Haftanın Düellosu topics about things couples choose
-- together (films, series, Netflix, animation, concerts, getaways, holidays,
-- activities, world dishes). 64 options each in seven languages, same order,
-- from Wikidata labels (CC0) and Netflix's open Top 10 data. No posters or
-- photos; each topic has its own art in both themes. Generated by
-- tool/v108/duel/build_topics.py.
begin;

alter table public.duel_topics add column if not exists source jsonb;

create or replace function public.duel_match_json(p_match duel_matches) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'week', p_match.week,
    'topic', (select jsonb_build_object('id', t.id, 'title', t.title, 'tone', t.tone, 'options', to_jsonb(t.options),
                                        'options_i18n', t.options_i18n, 'source', t.source)
              from duel_topics t where t.id = p_match.topic_id),
    'state', p_match.state,
    'joined_me', auth.uid() = any(p_match.joined),
    'joined_partner', exists (select 1 from unnest(p_match.joined) j where j <> auth.uid()),
    'my_pick', p_match.picks ->> auth.uid()::text,
    'partner_picked', exists (select 1 from jsonb_object_keys(p_match.picks) k where k <> auth.uid()::text),
    'partner_pick', (select p_match.picks ->> k from jsonb_object_keys(p_match.picks) k
                     where k <> auth.uid()::text limit 1),
    'conflict', p_match.conflict,
    'finished', p_match.finished_at is not null)
$$;
revoke all on function public.duel_match_json(public.duel_matches) from public, anon, authenticated;
''']
for t in topics:
    i18n = {l: [it[l] for it in t['items']] for l in LANGS}
    out.append(f"insert into public.duel_topics (id, title, options, tone, sort_order, is_active, options_i18n, source) values "
               f"('{t['id']}', {lit(t['title'])}, {arr(i18n['tr'])}, '{t['tone']}', {t['sort']}, true, {lit(i18n)}, {lit(t['source'])}) "
               f"on conflict (id) do nothing;")
out.append('\ncommit;')
target = ROOT / 'supabase/migrations/20261018005600_v108_duel_topics.sql'
target.write_text('\n'.join(out) + '\n')
print(len(topics), 'topics', target.stat().st_size, 'bytes')
for t in topics: print(t['id'], [i['en'] for i in t['items']][:5])
