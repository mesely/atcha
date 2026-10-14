#!/usr/bin/env python3
"""Writes supabase/migrations/20261018005200_v108_weekly_lists.sql: the
Haftanın Tahmin Oyunu lists (true order from public data) and Açık Artırma
lists (prices from how widely known an item is). Labels come from Wikidata
(CC0); Netflix titles from Netflix's open Top 10 data."""
import csv, io, json, pathlib

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
R = json.loads((HERE / 'data/resolved.json').read_text())
LANGS = ['tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk']
WD = {'name': 'Wikidata', 'url': 'https://www.wikidata.org', 'license': 'CC0 1.0'}
NF = {'name': 'Netflix Tudum Top 10', 'url': 'https://www.netflix.com/tudum/top10', 'license': 'Netflix public data (hours viewed in the first 91 days)', 'as_of': '2026-10'}

FIX = {'Q148': {'tr': 'Çin', 'en': 'China', 'es': 'China', 'pt-BR': 'China', 'de': 'China', 'fr': 'Chine', 'uk': 'Китай'}}

PART = {'Q635': {'tr': 'Kleopatra', 'de': 'Kleopatra', 'uk': 'Клеопатра'}}

def label(entity):
    if entity['qid'] in FIX:
        return dict(FIX[entity['qid']])
    lb = entity['labels']
    out = {}
    for l in LANGS:
        v = lb.get(l.lower()) or lb.get(l) or lb.get('en') or lb.get('mul') or next(iter(lb.values()))
        out[l] = v
    out.update(PART.get(entity['qid'], {}))
    return {k: v[:1].upper() + v[1:] for k, v in out.items()}

def pick(listname, names, fact=None):
    by = {}
    for e in R[listname]:
        by[e['search']] = e
    items = []
    for i, n in enumerate(names):
        e = by[n]
        item = {'id': f'i{i + 1:02d}', 'label': label(e), 'qid': e['qid'], 'links': e['links']}
        if fact:
            item['fact_n'], item['fact_u'] = fact[i], 'm'
        items.append(item)
    return items

def T(tr, en, es, pt, de, fr, uk):
    return {'tr': tr, 'en': en, 'es': es, 'pt-BR': pt, 'de': de, 'fr': fr, 'uk': uk}

lists = []

def predict(id_, title, subtitle, items, source, order):
    for rank, it in enumerate(items, 1):
        it['value'] = rank
    lists.append({'id': id_, 'kind': 'predict', 'title': title, 'subtitle': subtitle, 'items': items, 'budget': None,
                  'source': source, 'sort': order})

def years(listname, names):
    items = pick(listname, names)
    by = {e['search']: e for e in R[listname]}
    ys = [by[n]['year'] for n in names]
    assert ys == sorted(ys) and len(set(ys)) == len(ys), ys
    for it, y in zip(items, ys):
        it['fact_n'], it['fact_u'] = y, 'year'
    return items

predict('romantic_films',
        T('Aşk filmleri: hangisi ne zaman çıktı?', 'Love films: when did each come out?', 'Películas de amor: ¿cuándo salió cada una?',
          'Filmes de amor: quando cada um estreou?', 'Liebesfilme: wann kam welcher heraus?', 'Films d’amour : quand est sorti chacun ?',
          'Фільми про кохання: коли вийшов кожен?'),
        T('Çıkış yılına göre, en eskiden en yeniye sıralayın.', 'Order them by release year, oldest first.', 'Ordénalas por año de estreno, de la más antigua a la más reciente.',
          'Ordene pelo ano de estreia, do mais antigo ao mais recente.', 'Ordnet sie nach Erscheinungsjahr, den ältesten zuerst.', 'Classez-les par année de sortie, du plus ancien au plus récent.',
          'Розташуйте за роком виходу — від найстарішого.'),
        years('films_romantic', ['Casablanca', 'Roman Holiday', 'Dirty Dancing', 'Pretty Woman', 'Titanic', 'Notting Hill', 'Moulin Rouge!', 'The Notebook', 'Pride & Prejudice', 'La La Land']),
        WD, 10)

predict('series_years',
        T('Birlikte maraton yaptığınız diziler: hangisi ne zaman başladı?', 'Series you binge together: when did each start?', 'Series que maratonean juntos: ¿cuándo empezó cada una?',
          'Séries que vocês maratonam juntos: quando cada uma começou?', 'Serien, die ihr zusammen bingt: wann hat welche angefangen?', 'Séries que vous enchaînez à deux : quand a commencé chacune ?',
          'Серіали, які ви дивитеся разом: коли стартував кожен?'),
        T('İlk yayın yılına göre, en eskiden en yeniye sıralayın.', 'Order them by premiere year, oldest first.', 'Ordénalas por año de estreno, de la más antigua a la más reciente.',
          'Ordene pelo ano de estreia, do mais antigo ao mais recente.', 'Ordnet sie nach Premierenjahr, die älteste zuerst.', 'Classez-les par année de première diffusion, de la plus ancienne à la plus récente.',
          'Розташуйте за роком прем’єри — від найстарішого.'),
        years('series_year', ['Sex and the City', 'Gilmore Girls', 'Lost', 'The Big Bang Theory', 'Sherlock', 'Game of Thrones', 'Stranger Things', 'Bridgerton', 'Squid Game', 'Wednesday']),
        WD, 20)

# Netflix lists straight from the open TSV.
tsv = list(csv.DictReader(io.StringIO((HERE / 'data/netflix_most_popular.tsv').read_text()), delimiter='\t'))
def netflix(category, season=False):
    rows = sorted([r for r in tsv if r['category'] == category], key=lambda r: int(r['rank']))
    seen, out = set(), []
    for r in rows:
        t = r['season_title'] if season else r['show_title']
        if t in seen: continue
        seen.add(t)
        out.append(t)
    assert len(out) == 10, (category, out)
    return [{'id': f'i{i + 1:02d}', 'label': {l: t for l in LANGS}} for i, t in enumerate(out)]

predict('netflix_films_english',
        T('Netflix’te en çok izlenen 10 İngilizce film', 'The 10 most-watched English-language films on Netflix', 'Las 10 películas en inglés más vistas en Netflix',
          'Os 10 filmes em inglês mais assistidos na Netflix', 'Die 10 meistgesehenen englischsprachigen Filme auf Netflix', 'Les 10 films en anglais les plus regardés sur Netflix',
          '10 найпопулярніших англомовних фільмів Netflix'),
        T('İzlenme saatine göre, en çoktan aza doğru sıralayın.', 'Order them by hours viewed, most-watched first.', 'Ordénalas por horas vistas, de la más vista a la menos.',
          'Ordene por horas assistidas, da mais vista para a menos.', 'Ordnet sie nach Sehstunden, die meistgesehene zuerst.', 'Classez-les par heures visionnées, de la plus regardée à la moins regardée.',
          'Розташуйте за годинами перегляду — від найпопулярнішого.'),
        netflix('Films (English)'), NF, 60)

predict('netflix_films_world',
        T('Netflix’te en çok izlenen 10 yabancı dilli film', 'The 10 most-watched non-English films on Netflix', 'Las 10 películas en otros idiomas más vistas en Netflix',
          'Os 10 filmes em outros idiomas mais assistidos na Netflix', 'Die 10 meistgesehenen nicht-englischsprachigen Filme auf Netflix', 'Les 10 films non anglophones les plus regardés sur Netflix',
          '10 найпопулярніших неангломовних фільмів Netflix'),
        T('İzlenme saatine göre, en çoktan aza doğru sıralayın.', 'Order them by hours viewed, most-watched first.', 'Ordénalas por horas vistas, de la más vista a la menos.',
          'Ordene por horas assistidas, da mais vista para a menos.', 'Ordnet sie nach Sehstunden, die meistgesehene zuerst.', 'Classez-les par heures visionnées, de la plus regardée à la moins regardée.',
          'Розташуйте за годинами перегляду — від найпопулярнішого.'),
        netflix('Films (Non-English)'), NF, 70)


predict('netflix_series_english',
        T('Netflix’te en çok izlenen 10 İngilizce dizi sezonu', 'The 10 most-watched English-language series seasons on Netflix', 'Las 10 temporadas de series en inglés más vistas en Netflix',
          'As 10 temporadas de séries em inglês mais assistidas na Netflix', 'Die 10 meistgesehenen englischsprachigen Serienstaffeln auf Netflix', 'Les 10 saisons de séries en anglais les plus regardées sur Netflix',
          '10 найпопулярніших сезонів англомовних серіалів Netflix'),
        T('İzlenme saatine göre, en çoktan aza doğru sıralayın.', 'Order them by hours viewed, most-watched first.', 'Ordénalas por horas vistas, de la más vista a la menos.',
          'Ordene por horas assistidas, da mais vista para a menos.', 'Ordnet sie nach Sehstunden, die meistgesehene zuerst.', 'Classez-les par heures visionnées, de la plus regardée à la moins regardée.',
          'Розташуйте за годинами перегляду — від найпопулярнішого.'),
        netflix('TV (English)', True), NF, 80)

predict('netflix_series_world',
        T('Netflix’te en çok izlenen 10 yabancı dilli dizi sezonu', 'The 10 most-watched non-English series seasons on Netflix', 'Las 10 temporadas de series en otros idiomas más vistas en Netflix',
          'As 10 temporadas de séries em outros idiomas mais assistidas na Netflix', 'Die 10 meistgesehenen nicht-englischsprachigen Serienstaffeln auf Netflix', 'Les 10 saisons de séries non anglophones les plus regardées sur Netflix',
          '10 найпопулярніших сезонів неангломовних серіалів Netflix'),
        T('İzlenme saatine göre, en çoktan aza doğru sıralayın.', 'Order them by hours viewed, most-watched first.', 'Ordénalas por horas vistas, de la más vista a la menos.',
          'Ordene por horas assistidas, da mais vista para a menos.', 'Ordnet sie nach Sehstunden, die meistgesehene zuerst.', 'Classez-les par heures visionnées, de la plus regardée à la moins regardée.',
          'Розташуйте за годинами перегляду — від найпопулярнішого.'),
        netflix('TV (Non-English)', True), NF, 90)

# ── Açık Artırma ────────────────────────────────────────────────────────────
def auction(id_, title, subtitle, listname, names, order):
    items = pick(listname, names)
    lo, hi = min(i['links'] for i in items), max(i['links'] for i in items)
    for it in items:
        it['value'] = 10 + 5 * round((it['links'] - lo) / (hi - lo) * 5) if hi > lo else 20
    lists.append({'id': id_, 'kind': 'auction', 'title': title, 'subtitle': subtitle, 'items': items, 'budget': 100,
                  'source': {**WD, 'note': T('Fiyat, öğenin Vikipedi’de kaç dilde yer aldığına göre belirlenir.', 'Prices follow how many Wikipedia languages carry the item.',
                             'El precio depende de en cuántos idiomas de Wikipedia aparece.', 'O preço segue em quantos idiomas da Wikipédia o item aparece.',
                             'Der Preis richtet sich danach, in wie vielen Wikipedia-Sprachen es den Eintrag gibt.', 'Le prix suit le nombre de langues de Wikipédia où l’élément figure.',
                             'Ціна залежить від кількості мов Вікіпедії, де є стаття.')}, 'sort': order})

auction('dream_trip',
        T('Hayalinizdeki 5 duraklı gezi', 'Your dream five-stop trip', 'Vuestro viaje soñado de cinco paradas', 'A viagem dos sonhos de cinco paradas',
          'Eure Traumreise mit fünf Stopps', 'Votre voyage de rêve en cinq étapes', 'Подорож мрії з п’яти зупинок'),
        T('100 puanınız var. Her şehrin bir fiyatı var; 5 durak seçin.', 'You have 100 points. Every place has a price; choose five stops.', 'Tenéis 100 puntos. Cada lugar tiene un precio; elegid cinco paradas.',
          'Vocês têm 100 pontos. Cada lugar tem um preço; escolham cinco paradas.', 'Ihr habt 100 Punkte. Jeder Ort hat einen Preis; wählt fünf Stopps.', 'Vous avez 100 points. Chaque lieu a un prix ; choisissez cinq étapes.',
          'У вас 100 балів. Кожне місце має ціну; оберіть п’ять зупинок.'),
        'cities', ['Paris', 'Rome', 'Istanbul', 'Tokyo', 'New York City', 'Barcelona', 'Lisbon', 'Kyoto', 'Santorini', 'Cappadocia'], 10)

auction('date_night',
        T('Mükemmel randevu gecesi için 5 etkinlik', 'Five activities for the perfect date night', 'Cinco planes para la cita perfecta', 'Cinco programas para o encontro perfeito',
          'Fünf Ideen für das perfekte Date', 'Cinq idées pour le rendez-vous parfait', 'П’ять ідей для ідеального побачення'),
        T('100 puanınız var. Her etkinliğin bir fiyatı var; sevgilinizle yapacağınız 5 şeyi seçin.', 'You have 100 points. Every activity has a price; pick five things to do together.', 'Tenéis 100 puntos. Cada plan tiene un precio; elegid cinco para hacer juntos.',
          'Vocês têm 100 pontos. Cada programa tem um preço; escolham cinco para fazer juntos.', 'Ihr habt 100 Punkte. Jede Idee hat einen Preis; wählt fünf, die ihr zusammen macht.', 'Vous avez 100 points. Chaque idée a un prix ; choisissez-en cinq à faire ensemble.',
          'У вас 100 балів. Кожна ідея має ціну; оберіть п’ять, які зробите разом.'),
        'dates', ['Picnic', 'Karaoke', 'Bowling', 'Escape room', 'Hot air balloon', 'Camping', 'Road trip', 'Ice skating', 'Wine tasting', 'Amusement park'], 20)

auction('movie_night',
        T('Film maratonunuz için 5 film', 'Five films for your movie marathon', 'Cinco películas para su maratón', 'Cinco filmes para a maratona de vocês',
          'Fünf Filme für euren Filmmarathon', 'Cinq films pour votre marathon', 'П’ять фільмів для вашого марафону'),
        T('100 puanınız var. Her filmin bir fiyatı var; bu gece izleyeceğiniz 5 filmi seçin.', 'You have 100 points. Every film has a price; choose the five you will watch tonight.', 'Tenéis 100 puntos. Cada película tiene un precio; elegid las cinco que veréis esta noche.',
          'Vocês têm 100 pontos. Cada filme tem um preço; escolham os cinco que vão ver hoje à noite.', 'Ihr habt 100 Punkte. Jeder Film hat einen Preis; wählt fünf für heute Abend.', 'Vous avez 100 points. Chaque film a un prix ; choisissez les cinq que vous verrez ce soir.',
          'У вас 100 балів. Кожен фільм має ціну; оберіть п’ять на сьогоднішній вечір.'),
        'movies', ['Titanic', 'The Notebook', 'La La Land', 'Inception', 'Interstellar', 'Forrest Gump', 'Amélie', 'The Lion King', "Harry Potter and the Philosopher's Stone", 'Mamma Mia!'], 25)

auction('dream_festival',
        T('Festival sahneniz için 5 grup', 'Five bands for your festival stage', 'Cinco bandas para vuestro escenario', 'Cinco bandas para o seu palco',
          'Fünf Bands für eure Festivalbühne', 'Cinq groupes pour votre scène de festival', 'П’ять гуртів для вашої фестивальної сцени'),
        T('100 puanınız var. Her grubun bir fiyatı var; sahneniz için 5 grup seçin.', 'You have 100 points. Every band has a price; choose five for your stage.', 'Tenéis 100 puntos. Cada banda tiene un precio; elegid cinco.',
          'Vocês têm 100 pontos. Cada banda tem um preço; escolham cinco.', 'Ihr habt 100 Punkte. Jede Band hat einen Preis; wählt fünf.', 'Vous avez 100 points. Chaque groupe a un prix ; choisissez-en cinq.',
          'У вас 100 балів. Кожен гурт має ціну; оберіть п’ять.'),
        'bands', ['Queen', 'The Beatles', 'Pink Floyd', 'Coldplay', 'Nirvana', 'Led Zeppelin', 'Daft Punk', 'Metallica', 'ABBA', 'Radiohead'], 30)

def lit(o):
    s = json.dumps(o, ensure_ascii=False)
    assert '$j$' not in s
    return f"$j${s}$j$::jsonb"

out = ['''-- Atcha HS 1.0.8 — Haftanın oyunu lists. Generated by tool/v108/weekly/build_lists.py.
-- Tahmin lists: true order from public data (Wikidata CC0; Netflix Top 10 open data, Oct 2026).
-- Açık Artırma lists: 10 items priced 10–35 by how many Wikipedia languages carry them; budget 100, pick 5.
begin;
''']
for l in lists:
    items = [{k: v for k, v in it.items() if k not in ('qid', 'links')} for it in l['items']]
    out.append(f"insert into public.weekly_lists (id, kind, title, subtitle, items, budget, source, sort_order) values "
               f"('{l['id']}', '{l['kind']}', {lit(l['title'])}, {lit(l['subtitle'])}, {lit(items)}, "
               f"{l['budget'] if l['budget'] else 'null'}, {lit(l['source'])}, {l['sort']})\n"
               f"on conflict (id) do update set title = excluded.title, subtitle = excluded.subtitle, items = excluded.items, "
               f"budget = excluded.budget, source = excluded.source, sort_order = excluded.sort_order;")
out.append('\ncommit;')
target = ROOT / 'supabase/migrations/20261018005200_v108_weekly_lists.sql'
target.write_text('\n'.join(out) + '\n')
print(len(lists), 'lists', target.stat().st_size, 'bytes')
for l in lists:
    print(l['id'], [ (i['label']['en'], i['value']) for i in l['items']][:10] if l['kind']=='auction' else [i['label']['en'] for i in l['items']][:4])
