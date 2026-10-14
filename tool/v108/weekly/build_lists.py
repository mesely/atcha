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
    return out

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

peaks = ['Mount Everest', 'K2', 'Kangchenjunga', 'Lhotse', 'Makalu', 'Cho Oyu', 'Dhaulagiri', 'Manaslu', 'Nanga Parbat', 'Annapurna I']
predict('highest_peaks',
        T('Dünyanın en yüksek 10 dağı', 'The 10 highest mountains in the world', 'Las 10 montañas más altas del mundo',
          'As 10 montanhas mais altas do mundo', 'Die 10 höchsten Berge der Welt', 'Les 10 plus hautes montagnes du monde',
          '10 найвищих гір світу'),
        T('Yüksekten alçağa doğru sıralayın.', 'Order them from highest to lowest.', 'Ordénalas de la más alta a la más baja.',
          'Ordene da mais alta para a mais baixa.', 'Ordnet sie vom höchsten zum niedrigsten.', 'Classez-les du plus haut au plus bas.',
          'Розташуйте від найвищої до найнижчої.'),
        pick('peaks', peaks, [8849, 8611, 8586, 8516, 8485, 8188, 8167, 8163, 8126, 8091]), WD, 10)

predict('largest_islands',
        T('Dünyanın en büyük 10 adası', 'The 10 largest islands in the world', 'Las 10 islas más grandes del mundo',
          'As 10 maiores ilhas do mundo', 'Die 10 größten Inseln der Welt', 'Les 10 plus grandes îles du monde', '10 найбільших островів світу'),
        T('Yüzölçümüne göre büyükten küçüğe sıralayın.', 'Order them by area, largest first.', 'Ordénalas por superficie, de mayor a menor.',
          'Ordene por área, da maior para a menor.', 'Ordnet sie nach Fläche, die größte zuerst.', 'Classez-les par superficie, de la plus grande à la plus petite.',
          'Розташуйте за площею — від найбільшого.'),
        pick('islands', ['Greenland', 'New Guinea', 'Borneo', 'Madagascar', 'Baffin Island', 'Sumatra', 'Honshu', 'Victoria Island', 'Great Britain', 'Ellesmere Island']),
        WD, 20)

predict('largest_lakes',
        T('Dünyanın en büyük 10 gölü', 'The 10 largest lakes in the world', 'Los 10 lagos más grandes del mundo',
          'Os 10 maiores lagos do mundo', 'Die 10 größten Seen der Welt', 'Les 10 plus grands lacs du monde', '10 найбільших озер світу'),
        T('Yüzölçümüne göre büyükten küçüğe sıralayın.', 'Order them by surface area, largest first.', 'Ordénalos por superficie, de mayor a menor.',
          'Ordene por área da superfície, do maior para o menor.', 'Ordnet sie nach Fläche, der größte zuerst.', 'Classez-les par superficie, du plus grand au plus petit.',
          'Розташуйте за площею поверхні — від найбільшого.'),
        pick('lakes', ['Caspian Sea', 'Lake Superior', 'Lake Victoria', 'Lake Huron', 'Lake Michigan', 'Lake Tanganyika', 'Lake Baikal', 'Great Bear Lake', 'Lake Malawi', 'Great Slave Lake']),
        WD, 30)

predict('largest_countries',
        T('Yüzölçümü en büyük 10 ülke', 'The 10 largest countries by area', 'Los 10 países más grandes por superficie',
          'Os 10 maiores países em área', 'Die 10 flächengrößten Länder', 'Les 10 plus grands pays par superficie', '10 найбільших країн за площею'),
        T('Toplam yüzölçümüne göre büyükten küçüğe sıralayın.', 'Order them by total area, largest first.', 'Ordénalos por superficie total, de mayor a menor.',
          'Ordene pela área total, do maior para o menor.', 'Ordnet sie nach Gesamtfläche, das größte zuerst.', 'Classez-les par superficie totale, du plus grand au plus petit.',
          'Розташуйте за загальною площею — від найбільшої.'),
        pick('area', ['Russia', 'Canada', 'United States of America', 'China', 'Brazil', 'Australia', 'India', 'Argentina', 'Kazakhstan', 'Algeria']),
        WD, 40)

predict('populous_countries',
        T('Nüfusu en kalabalık 10 ülke', 'The 10 most populous countries', 'Los 10 países más poblados',
          'Os 10 países mais populosos', 'Die 10 bevölkerungsreichsten Länder', 'Les 10 pays les plus peuplés', '10 найбільших країн за населенням'),
        T('Güncel tahminlere göre kalabalıktan seyreğe sıralayın.', 'Order them by current population estimates, most people first.', 'Ordénalos según las estimaciones actuales, de más a menos habitantes.',
          'Ordene pelas estimativas atuais, da maior população para a menor.', 'Ordnet sie nach aktuellen Schätzungen, die meisten Einwohner zuerst.', 'Classez-les selon les estimations actuelles, du plus peuplé au moins peuplé.',
          'Розташуйте за сучасними оцінками — від найбільшого населення.'),
        pick('population', ['India', 'China', 'United States of America', 'Indonesia', 'Pakistan', 'Nigeria', 'Brazil', 'Bangladesh', 'Russia', 'Mexico']),
        WD, 50)

# Netflix lists straight from the open TSV.
tsv = list(csv.DictReader(io.StringIO((HERE / 'data/netflix_most_popular.tsv').read_text()), delimiter='\t'))
def netflix(category):
    rows = sorted([r for r in tsv if r['category'] == category], key=lambda r: int(r['rank']))
    seen, out = set(), []
    for r in rows:
        if r['show_title'] in seen: continue
        seen.add(r['show_title'])
        out.append(r['show_title'])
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

auction('dream_dinner',
        T('Akşam yemeği masanıza 5 konuk', 'Five guests for your dinner table', 'Cinco invitados para vuestra mesa', 'Cinco convidados para a sua mesa',
          'Fünf Gäste für euren Tisch', 'Cinq invités à votre table', 'П’ятеро гостей за вашим столом'),
        T('100 puanınız var. Her konuğun bir fiyatı var; masanıza 5 kişi seçin.', 'You have 100 points. Every guest has a price; choose five for your table.', 'Tenéis 100 puntos. Cada invitado tiene un precio; elegid cinco.',
          'Vocês têm 100 pontos. Cada convidado tem um preço; escolham cinco.', 'Ihr habt 100 Punkte. Jeder Gast hat einen Preis; wählt fünf.', 'Vous avez 100 points. Chaque invité a un prix ; choisissez-en cinq.',
          'У вас 100 балів. Кожен гість має ціну; оберіть п’ятьох.'),
        'people', ['Albert Einstein', 'Leonardo da Vinci', 'Cleopatra', 'Wolfgang Amadeus Mozart', 'Marie Curie', 'Frida Kahlo', 'Charlie Chaplin', 'Mustafa Kemal Atatürk', 'Audrey Hepburn', 'Freddie Mercury'], 20)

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
