#!/usr/bin/env python3
"""Writes docs/release-1.0.8/store/*.json from the 1.0.7 listings plus the 1.0.8
changes (weekly game, Our year, Time capsule, the closeness pack for adults).
Then run: python3 tool/v107/store_check.py docs/release-1.0.8/store"""
import json, pathlib, re

ROOT = pathlib.Path(__file__).resolve().parents[3]
SRC, DST = ROOT / 'docs/release-1.0.7/store', ROOT / 'docs/release-1.0.8/store'
DST.mkdir(parents=True, exist_ok=True)

NEW = {
 'tr': dict(
  promo='Her hafta yeni bir oyun, yılsonunda “Bizim yılımız”, geleceğe bir Zaman kapsülü. Cevaplayın ayrı ayrı, açın birlikte.',
  head='HER HAFTA BİR YENİLİK', sec=['• Haftanın oyunu: bir hafta Düello, ertesi hafta Tahmin, sonra Açık Artırma; ikinizde aynı oyun.',
   '• Bizim yılımız: 20 Aralık – 15 Ocak arası yılınızın kartları; paylaşırsanız yalnızca seçtiğiniz kartın rakamları gider.',
   '• Zaman kapsülü: 1.000 karakter ve bir fotoğraf; mühürlenince kimse okuyamaz, günü gelince birlikte açarsınız.',
   '• Yakınlık paketi (18+): Atcha+ ile, yalnızca ikiniz de açarsanız görünür.'],
  new='• Haftanın oyunu: Düello, Tahmin ve Açık Artırma sırayla.\n• Bizim yılımız ve Zaman kapsülü.\n• Yakınlık paketi (18+, ikiniz de açarsanız).\n• Yüzlerce yeni soru; her soru yalnızca bir oyunda ve sizde tekrar etmez.\n• Düello için dokuz yeni konu: filmler, diziler, Netflix, çizgi filmler, konserler, şehirler, tatiller, etkinlikler, dünya mutfağı.\n• Atcha+ sayfası daha net.'),
 'en': dict(
  promo='A new game every week, "Our year" at year end, a Time capsule for later. Answer apart, open together.',
  head='SOMETHING NEW EVERY WEEK', sec=['• The weekly game: one week a Duel, the next a guessing game, then an Auction; the same game for both of you.',
   '• Our year: your year in cards from 20 December to 15 January; if you share, only the figures of the card you pick leave the app.',
   '• Time capsule: up to 1,000 characters and a photo; once sealed nobody can read it, and on the day you open it together.',
   '• Closeness pack (18+): with Atcha+, and only if you both turn it on.'],
  new='• The weekly game: Duel, guessing game and Auction in turn.\n• Our year and the Time capsule.\n• Closeness pack (18+, only if you both turn it on).\n• Hundreds of new questions; each one lives in a single game and does not repeat for you.\n• Nine new Duel topics: films, series, Netflix, animation, concerts, getaways, holidays, activities, world dishes.\n• A clearer Atcha+ page.'),
 'es': dict(
  promo='Un juego nuevo cada semana, «Nuestro año» al final del año y una Cápsula del tiempo para más adelante. Respondan por separado, abran juntos.',
  head='ALGO NUEVO CADA SEMANA', sec=['• El juego de la semana: una semana Duelo, la siguiente Adivinar y luego Subasta; el mismo juego para los dos.',
   '• Nuestro año: tu año en tarjetas del 20 de diciembre al 15 de enero; si compartes, solo salen las cifras de la tarjeta que elijas.',
   '• Cápsula del tiempo: hasta 1.000 caracteres y una foto; una vez sellada nadie puede leerla, y el día elegido la abren juntos.',
   '• Pack de cercanía (18+): con Atcha+, y solo si los dos lo activan.'],
  new='• El juego de la semana: Duelo, Adivinar y Subasta por turnos.\n• Nuestro año y la Cápsula del tiempo.\n• Pack de cercanía (18+, solo si los dos lo activan).\n• Cientos de preguntas nuevas; cada una está en un solo juego y no se repite.\n• Nueve temas nuevos de Duelo: películas, series, Netflix, animación, conciertos, escapadas, vacaciones, actividades y cocina del mundo.\n• Una página de Atcha+ más clara.'),
 'pt-BR': dict(
  promo='Um jogo novo toda semana, «Nosso ano» no fim do ano e uma Cápsula do tempo para depois. Respondam separados, abram juntos.',
  head='ALGO NOVO TODA SEMANA', sec=['• O jogo da semana: uma semana Duelo, na seguinte Adivinhação e depois Leilão; o mesmo jogo para os dois.',
   '• Nosso ano: o seu ano em cartões de 20 de dezembro a 15 de janeiro; se compartilhar, só sai o número do cartão que você escolher.',
   '• Cápsula do tempo: até 1.000 caracteres e uma foto; depois de selada ninguém lê, e no dia combinado vocês abrem juntos.',
   '• Pacote de intimidade (18+): com o Atcha+, e só se os dois ativarem.'],
  new='• O jogo da semana: Duelo, Adivinhação e Leilão em sequência.\n• Nosso ano e a Cápsula do tempo.\n• Pacote de intimidade (18+, só se os dois ativarem).\n• Centenas de perguntas novas; cada uma aparece em um só jogo e não se repete.\n• Nove temas novos de Duelo: filmes, séries, Netflix, animações, shows, escapadas, férias, atividades e pratos do mundo.\n• Uma página do Atcha+ mais clara.'),
 'de': dict(
  promo='Jede Woche ein neues Spiel, zum Jahresende „Unser Jahr“, eine Zeitkapsel für später. Getrennt antworten, gemeinsam öffnen.',
  head='JEDE WOCHE ETWAS NEUES', sec=['• Das Wochenspiel: eine Woche Duell, die nächste Raten, dann Auktion; für euch beide dasselbe Spiel.',
   '• Unser Jahr: euer Jahr in Karten vom 20. Dezember bis 15. Januar; wenn du teilst, verlassen nur die Zahlen der gewählten Karte die App.',
   '• Zeitkapsel: bis zu 1.000 Zeichen und ein Foto; versiegelt kann sie niemand lesen, am Tag öffnet ihr sie gemeinsam.',
   '• Nähe-Paket (18+): mit Atcha+, und nur wenn ihr beide es einschaltet.'],
  new='• Das Wochenspiel: Duell, Raten und Auktion im Wechsel.\n• Unser Jahr und die Zeitkapsel.\n• Nähe-Paket (18+, nur wenn ihr beide es einschaltet).\n• Hunderte neue Fragen; jede gibt es nur in einem Spiel und sie wiederholt sich nicht.\n• Neun neue Duell-Themen: Filme, Serien, Netflix, Animation, Konzerte, Kurztrips, Urlaub, Aktivitäten, Gerichte der Welt.\n• Eine klarere Atcha+-Seite.'),
 'fr': dict(
  promo='Un nouveau jeu chaque semaine, « Notre année » en fin d’année, une Capsule temporelle pour plus tard. Répondez séparément, ouvrez ensemble.',
  head='DU NOUVEAU CHAQUE SEMAINE', sec=['• Le jeu de la semaine : une semaine le Duel, la suivante les Devinettes, puis les Enchères ; le même jeu pour vous deux.',
   '• Notre année : votre année en cartes du 20 décembre au 15 janvier ; si tu partages, seuls les chiffres de la carte choisie sortent de l’app.',
   '• Capsule temporelle : jusqu’à 1 000 caractères et une photo ; une fois scellée, personne ne peut la lire, et le jour venu vous l’ouvrez ensemble.',
   '• Pack intimité (18+) : avec Atcha+, et seulement si vous l’activez tous les deux.'],
  new='• Le jeu de la semaine : Duel, Devinettes et Enchères tour à tour.\n• Notre année et la Capsule temporelle.\n• Pack intimité (18+, seulement si vous l’activez tous les deux).\n• Des centaines de nouvelles questions ; chacune n’existe que dans un jeu et ne se répète pas.\n• Neuf nouveaux thèmes de Duel : films, séries, Netflix, animation, concerts, escapades, vacances, activités, plats du monde.\n• Une page Atcha+ plus claire.'),
 'uk': dict(
  promo='Нова гра щотижня, «Наш рік» наприкінці року, Капсула часу на потім. Відповідайте окремо, відкривайте разом.',
  head='ЩОТИЖНЯ — ЩОСЬ НОВЕ', sec=['• Гра тижня: тиждень Дуель, наступного Вгадайка, потім Аукціон; у вас обох та сама гра.',
   '• Наш рік: ваш рік у картках з 20 грудня до 15 січня; якщо поділишся, з застосунку піде лише цифра з обраної картки.',
   '• Капсула часу: до 1000 символів і фото; після запечатування її не прочитає ніхто, а в обраний день ви відкриєте її разом.',
   '• Пакет «Близькість» (18+): з Atcha+ і лише якщо ви обоє це ввімкнули.'],
  new='• Гра тижня: Дуель, Вгадайка й Аукціон по черзі.\n• Наш рік і Капсула часу.\n• Пакет «Близькість» (18+, лише якщо ви обоє ввімкнули).\n• Сотні нових запитань; кожне є лише в одній грі й не повторюється.\n• Дев’ять нових тем Дуелі: фільми, серіали, Netflix, анімація, концерти, поїздки, відпустки, заняття, страви світу.\n• Зрозуміліша сторінка Atcha+.'),
}
for f in sorted(SRC.glob('*.json')):
    lang = f.stem
    d = json.loads(f.read_text())
    n = NEW[lang]
    d['promotional_text'] = n['promo']
    d['whats_new'] = n['new']
    block = n['head'] + '\n' + '\n'.join(n['sec']) + '\n\n'
    full = d['full_description']
    m = re.search(r'\n\n(ATCHA\+)[^\n]*\n', full)
    idx = m.start() + 2 if m else len(full)
    d['full_description'] = full[:idx] + block + full[idx:]
    (DST / f'{lang}.json').write_text(json.dumps(d, ensure_ascii=False, indent=1) + '\n')
print('written', len(list(DST.glob('*.json'))))
