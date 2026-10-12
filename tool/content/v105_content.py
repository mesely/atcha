#!/usr/bin/env python3
"""Atcha HS 1.0.5 game content → supabase/migrations/20261012003300_v105_content.sql

New families (no new categories; they join the existing quiz/game shelves):
  kac_kalp   Kaç Kalp?      statements rated 0–5 hearts (scale, kind=hearts)
  hizli_tur  Hızlı Tur      ten quick this-or-that picks
  sirala     Sırala         put four things in your order (rank)
  guess      Tahmin Et      revived: the person it is about answers, the other guesses
Plus "cümleyi tamamla" prompts (daily pool + Ne Kadar Benziyoruz), Turkish
family scenarios for "Sen Olsan Ne Yapardın?" and seasonal items (tags
mevsim:* / ozel:*), all in existing packs.

  python3 tool/content/v105_content.py
"""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'supabase/migrations/20261012003300_v105_content.sql'

HEARTS = {'kind': 'hearts', 'min': {'tr': 'Hiç katılmıyorum', 'en': 'Not at all'},
          'max': {'tr': 'Tamamen katılıyorum', 'en': 'Completely'}}

# ── Kaç Kalp? ─────────────────────────────────────────────────────────────────
# (pack, construct, risk, tr, en)
KAC_KALP = {
    'romantik': [
        ('appreciation', 'R0', 'Partnerim bana her gün değerli olduğumu hissettirir.', 'My partner makes me feel valued every day.'),
        ('responsiveness', 'R0', 'Küçük sürprizler ilişkimizde büyük fark yaratır.', 'Small surprises make a big difference for us.'),
        ('responsiveness', 'R0', 'Birlikteyken telefonlar ikinci planda kalır.', 'When we are together, phones come second.'),
        ('appreciation', 'R0', 'Sevgimi söylemekten çok yaparak gösteririm.', 'I show my love more by doing than by saying.'),
        ('self_expansion', 'R0', 'Romantizm ilişkinin ilk aylarına özgü değildir.', 'Romance is not just for the first months.'),
        ('responsiveness', 'R0', 'Partnerimin sarılması kötü bir günü bile toparlar.', 'A hug from my partner fixes even a bad day.'),
    ],
    'derin': [
        ('responsiveness', 'R0', 'Partnerim beni olduğu gibi kabul eder.', 'My partner accepts me as I am.'),
        ('shared_meaning', 'R0', 'Aramızdaki farklara saygı duyarız.', 'We respect our differences.'),
        ('self_disclosure', 'R1', 'En kırılgan hâlimi partnerime rahatça gösterebilirim.', 'I can show my partner my most fragile side.'),
        ('shared_meaning', 'R0', 'Hayattan beklentilerimiz büyük ölçüde örtüşür.', 'What we want from life mostly overlaps.'),
        ('repair', 'R1', 'Kırgınlıklarımızı uzun süre içimizde tutmayız.', 'We do not hold on to hurt for long.'),
        ('self_expansion', 'R0', 'Bu ilişkide daha iyi bir insan oluyorum.', 'I am becoming a better person in this relationship.'),
    ],
    'iletisim': [
        ('responsiveness', 'R0', 'Bir şey canımı sıktığında bunu hemen söylerim.', 'When something bothers me, I say it right away.'),
        ('responsiveness', 'R0', 'Tartışırken birbirimizin sözünü kesmeyiz.', 'We do not interrupt each other when we argue.'),
        ('repair', 'R0', 'Kavgadan sonra ilk adımı atmak benim için zor değildir.', 'Taking the first step after a fight is not hard for me.'),
        ('responsiveness', 'R0', 'Mesajla konuşulacak konular ile yüz yüze konuşulacaklar farklıdır.', 'Some talks belong in texts, others face to face.'),
        ('responsiveness', 'R0', 'Partnerim beni dinlerken gerçekten dinler.', 'When my partner listens, they really listen.'),
        ('repair', 'R1', 'Sessiz kalmak bazen en iyi cevaptır.', 'Sometimes silence is the best answer.'),
    ],
    'kayin_aile': [
        ('family_boundaries', 'R1', 'Ailelerin ilişkiye karışmasına tamamen karşıyımdır.', 'I am completely against families interfering in our relationship.'),
        ('family_boundaries', 'R0', 'Bayramlarda iki aileye de eşit zaman ayırmak önemlidir.', 'On holidays, both families deserve equal time.'),
        ('family_boundaries', 'R1', 'Ailemle aramızda geçenleri partnerime anlatırım.', 'I tell my partner what goes on with my family.'),
        ('family_boundaries', 'R0', 'Ailelerimizin görüşü kararlarımızda önemlidir.', 'Our families’ views matter in our decisions.'),
        ('family_boundaries', 'R1', 'Partnerimin ailesi beni kendi çocuğu gibi görür.', 'My partner’s family treats me like their own.'),
        ('family_boundaries', 'R0', 'Aile ziyaretlerinin sıklığını birlikte belirleriz.', 'We decide together how often we visit family.'),
    ],
    'sinirlar': [
        ('family_boundaries', 'R1', 'Partnerimin telefonuna bakmak doğru değildir.', 'Looking at my partner’s phone is not okay.'),
        ('family_boundaries', 'R0', 'İkimizin de yalnız kalmaya hakkı vardır.', 'We both have a right to time alone.'),
        ('family_boundaries', 'R1', 'Eski sevgililerle arkadaşlık sürdürülebilir.', 'Friendship with an ex can work.'),
        ('family_boundaries', 'R0', 'Biraz kıskançlık ilişkiye tuz biber katar.', 'A little jealousy adds some spice.'),
        ('family_boundaries', 'R0', 'Arkadaşlarımla yalnız tatile gidebilirim.', 'I can go on holiday with my friends alone.'),
        ('family_boundaries', 'R0', 'Sınırlarımı söylediğimde partnerim saygı duyar.', 'When I name a boundary, my partner respects it.'),
    ],
    'bizim_evde': [
        ('shared_meaning', 'R0', 'Ev işleri tam olarak eşit paylaşılmalıdır.', 'Chores should be shared exactly equally.'),
        ('shared_meaning', 'R0', 'Evde düzen benim için huzur demektir.', 'A tidy home means peace for me.'),
        ('play', 'R0', 'Evde geçen bir cumartesi gecesi dışarıdan iyidir.', 'A Saturday night in beats going out.'),
        ('shared_meaning', 'R0', 'Ev dekorasyonunda son söz ikimizindir.', 'We both get the last word on decor.'),
        ('shared_meaning', 'R0', 'Misafir ağırlamak evimize enerji katar.', 'Having guests over brings our home energy.'),
    ],
    'eglenceli': [
        ('play', 'R0', 'Aynı esprilere gülmek ilişkinin yarısıdır.', 'Laughing at the same jokes is half the relationship.'),
        ('play', 'R0', 'Plansız bir hafta sonu en güzel hafta sonudur.', 'An unplanned weekend is the best weekend.'),
        ('play', 'R0', 'Birbirimize takılmak sevgimizin bir parçasıdır.', 'Teasing each other is part of our love.'),
        ('play', 'R0', 'Kutu oyunlarında kaybetmeyi hiç sevmem.', 'I really hate losing at board games.'),
        ('play', 'R0', 'Birlikte saçmalayabildiğimiz için şanslıyız.', 'We are lucky we can be silly together.'),
    ],
    'gelenek_degerler': [
        ('shared_meaning', 'R1', 'Planları tamamıyla erkek yapmalıdır.', 'The man should make all the plans.'),
        ('shared_meaning', 'R0', 'Geleneklerimizi çocuklarımıza aktarmak isterim.', 'I want to pass our traditions on to our kids.'),
        ('shared_meaning', 'R0', 'Bayram sabahı el öpmek benim için önemlidir.', 'Kissing elders’ hands on holiday mornings matters to me.'),
        ('shared_meaning', 'R1', 'Hesabı her zaman erkek ödemelidir.', 'The man should always pay the bill.'),
        ('shared_meaning', 'R0', 'Komşuluk ilişkileri hâlâ önemlidir.', 'Being good neighbours still matters.'),
        ('shared_meaning', 'R0', 'Modern hayat ile gelenekler bir arada yaşayabilir.', 'Modern life and tradition can live together.'),
    ],
    'para_hayat': [
        ('shared_meaning', 'R1', 'Çiftlerin ortak bir banka hesabı olmalıdır.', 'Couples should have a joint account.'),
        ('shared_meaning', 'R0', 'Büyük bir harcamadan önce birbirimize danışırız.', 'We check with each other before a big purchase.'),
        ('shared_meaning', 'R0', 'Birikim yapmak bugünü yaşamaktan önemlidir.', 'Saving matters more than living for today.'),
        ('shared_meaning', 'R1', 'Kim daha çok kazanıyorsa daha çok ödemelidir.', 'Whoever earns more should pay more.'),
        ('shared_meaning', 'R0', 'Para konuşmak bizim için rahattır.', 'Talking about money is easy for us.'),
    ],
    'dugun_nisan': [
        ('shared_meaning', 'R0', 'Düğün sade ve küçük olmalıdır.', 'A wedding should be simple and small.'),
        ('family_boundaries', 'R1', 'Düğün kararlarında ailelerin sözü geçmelidir.', 'Families should have a say in wedding decisions.'),
        ('shared_meaning', 'R0', 'Nişan bohçası gibi gelenekler yaşatılmalıdır.', 'Traditions like the engagement bundle should live on.'),
        ('shared_meaning', 'R0', 'Düğün parası yerine balayına harcanmalıdır.', 'The wedding money is better spent on the honeymoon.'),
        ('shared_meaning', 'R0', 'Evlilik teklifi sürpriz olmalıdır.', 'A proposal should be a surprise.'),
    ],
}

# ── Hızlı Tur ─────────────────────────────────────────────────────────────────
# (pack, a, b, tags)
HIZLI = {
    'eglenceli': [
        ('Çay', 'Kahve', []), ('Deniz', 'Dağ', []), ('Kedi', 'Köpek', []), ('Sabah', 'Gece', []),
        ('Dizi', 'Film', []), ('Tatlı', 'Tuzlu', []), ('Yazın sıcağı', 'Kışın soğuğu', []),
        ('Pizza', 'Lahmacun', []), ('Kitap', 'Podcast', []), ('Plan', 'Sürpriz', []),
        ('Sesli mesaj', 'Yazılı mesaj', []), ('Erken yatmak', 'Geç kalkmak', []),
        ('Ayran', 'Kola', []), ('Kalabalık parti', 'İki kişilik akşam', []),
        ('Simit', 'Poğaça', []), ('Karaoke', 'Dans', []), ('Kayak', 'Sörf', []),
        ('Sahlep', 'Sıcak çikolata', ['mevsim:kis']), ('Kestane', 'Mısır', ['mevsim:kis', 'mevsim:sonbahar']),
        ('Karpuz', 'Kavun', ['mevsim:yaz']), ('Dondurma', 'Buzlu kahve', ['mevsim:yaz']),
    ],
    'romantik': [
        ('Mum ışığı', 'Yıldızlar', []), ('El ele yürümek', 'Sarılıp oturmak', []),
        ('Mektup', 'Sesli mesaj', []), ('Çiçek', 'Çikolata', []), ('Gün doğumu', 'Gün batımı', []),
        ('Slow dans', 'Hareketli dans', []), ('Sürpriz hediye', 'Birlikte seçilen hediye', []),
        ('Evde akşam yemeği', 'Restoran', []), ('Tatlı lakap', 'Gerçek isim', []),
        ('Alın öpücüğü', 'Burun sürtmek', []), ('Ortak şarkı', 'Ortak film', []),
        ('Yılbaşı evde', 'Yılbaşı dışarıda', ['ozel:yilbasi']),
        ('Sevgililer Günü kutlamak', 'Her gün kutlamak', ['ozel:sevgililer']),
        ('Kar tatili', 'Termal otel', ['mevsim:kis']),
        ('Sahilde akşam', 'Teras sefası', ['mevsim:yaz']),
    ],
    'bizim_evde': [
        ('Bulaşık', 'Çamaşır', []), ('Pazar kahvaltısı', 'Pazar brunch’ı', []),
        ('Battaniye', 'Klima', []), ('Bitki', 'Evcil hayvan', []), ('Minimal ev', 'Dolu dolu ev', []),
        ('Mumlar', 'Loş lambalar', []), ('Ev yemeği', 'Sipariş', []), ('Koltuk', 'Yatak', []),
        ('Müzik açık', 'Sessizlik', []), ('Erken temizlik', 'Son dakika temizlik', []),
        ('Misafir ağırlamak', 'Misafirliğe gitmek', []), ('Duş sabah', 'Duş akşam', []),
        ('Soba başı', 'Kombi', ['mevsim:kis']), ('Balkon sefası', 'Bahçe sefası', ['mevsim:ilkbahar', 'mevsim:yaz']),
        ('Bayram kahvaltısı evde', 'Bayram kahvaltısı ailede', ['ozel:bayram']),
    ],
    'uzak_mesafe': [
        ('Görüntülü arama', 'Sesli arama', []), ('Günaydın mesajı', 'İyi geceler mesajı', []),
        ('Sürpriz kargo', 'Sürpriz ziyaret', []), ('Aynı anda film', 'Aynı anda yemek', []),
        ('Uzun mektup', 'Kısa ama sık mesaj', []), ('Saat farkını sevmek', 'Saat farkından nefret etmek', []),
        ('Havaalanı kavuşması', 'Otogar kavuşması', []), ('Ortak çalma listesi', 'Ortak kitap', []),
        ('Hafta sonu ziyareti', 'Uzun tatil', []), ('Fotoğraf göndermek', 'Video göndermek', []),
    ],
    'sosyal_hayat': [
        ('Kalabalık arkadaş grubu', 'Birkaç yakın dost', []), ('Ev partisi', 'Dışarıda buluşma', []),
        ('Konser', 'Stand-up', []), ('Doğum günü sürprizi', 'Doğum günü planı', []),
        ('Çift arkadaşlar', 'Ayrı arkadaşlar', []), ('Festival', 'Müze', []),
        ('Erken gitmek', 'Son kalan olmak', []), ('Kutu oyunu akşamı', 'Mekân keşfi', []),
        ('Hafta içi buluşma', 'Hafta sonu buluşma', []), ('Fotoğraf çekmek', 'Anı yaşamak', []),
    ],
}

# ── Sırala ────────────────────────────────────────────────────────────────────
# (pack, prompt tr, prompt en, [four or five options])
SIRALA = {
    'eglenceli': [
        ('Tatilde en önemlisi?', 'On holiday, what matters most?', ['Deniz', 'Yemek', 'Huzur', 'Gezmek']),
        ('Cumartesi akşamı için sıralayın.', 'Rank these for a Saturday night.', ['Film gecesi', 'Dışarıda yemek', 'Arkadaşlarla buluşma', 'Kutu oyunu']),
        ('Bir sürpriz partide en çok hangisi?', 'At a surprise party, which matters most?', ['Pasta', 'Müzik', 'Misafirler', 'Süsleme']),
        ('Bir festivalde ilk nereye?', 'At a festival, where first?', ['Sahne önü', 'Yemek standları', 'Atölyeler', 'Gölgede çimen']),
        ('Bir yol tripinde olmazsa olmazlar.', 'Road trip must-haves.', ['Çalma listesi', 'Atıştırmalık', 'Manzara molası', 'Plan yapmamak']),
        ('Mutlu bir pazar günü için sıralayın.', 'Rank these for a happy Sunday.', ['Uzun kahvaltı', 'Yürüyüş', 'Uyku', 'Aile ziyareti']),
    ],
    'romantik': [
        ('Bir randevuda en çok etkileyen?', 'What impresses most on a date?', ['Mekân', 'Sohbet', 'Kıyafet', 'Sürpriz']),
        ('Sevgi dilleri: senin için sırala.', 'Love languages: your order.', ['Dokunmak', 'Söz', 'Hediye', 'Birlikte zaman', 'Yardım']),
        ('Yıldönümü için sıralayın.', 'Rank these for an anniversary.', ['Kaçamak tatil', 'Özel akşam yemeği', 'Anlamlı hediye', 'Ev keyfi']),
        ('Seni en çok mutlu eden jest?', 'The gesture that makes you happiest?', ['Not bırakmak', 'Kahve getirmek', 'Sarılmak', 'Plan yapmak']),
        ('Romantik bir akşamın sırrı?', 'The secret of a romantic evening?', ['Işık', 'Müzik', 'Yemek', 'Sohbet']),
        ('Bir aşk filminde en sevdiğin an?', 'Your favourite moment in a love film?', ['İlk karşılaşma', 'İlk öpücük', 'Ayrılık', 'Kavuşma']),
    ],
    'bizim_evde': [
        ('En sevmediğin ev işi hangisi? (en kötüden başla)', 'Least favourite chore (worst first)?', ['Bulaşık', 'Çamaşır', 'Ütü', 'Toz almak']),
        ('Evde huzur için en önemlisi?', 'Most important for peace at home?', ['Düzen', 'Sessizlik', 'Güzel koku', 'Işık']),
        ('Yeni evde ilk alınacaklar.', 'First buys for a new home.', ['Yatak', 'Koltuk', 'Kahve makinesi', 'Bitkiler']),
        ('Akşam rutini için sırala.', 'Rank the evening routine.', ['Yemek', 'Dizi', 'Sohbet', 'Erken uyku']),
        ('Misafir gelecek: önce hangisi?', 'Guests are coming: what first?', ['Temizlik', 'Yemek', 'Görünüş', 'Müzik']),
        ('Hafta sonu ev planı.', 'Weekend home plan.', ['Tadilat', 'Dinlenme', 'Yemek yapmak', 'Misafir']),
    ],
    'derin': [
        ('Bir ilişkide en önemlisi?', 'Most important in a relationship?', ['Güven', 'Saygı', 'Tutku', 'Eğlence']),
        ('Zor bir günde en çok neye ihtiyacın var?', 'What do you need most on a hard day?', ['Dinlenmek', 'Konuşmak', 'Sarılmak', 'Yalnız kalmak']),
        ('Hayatta öncelikler.', 'Priorities in life.', ['Aile', 'Kariyer', 'Sağlık', 'Özgürlük']),
        ('Bir kavgada seni en çok yaralayan?', 'What hurts most in a fight?', ['Ses yükseltmek', 'Susmak', 'Alay', 'Geçmişi açmak']),
        ('Mutluluğun kaynağı.', 'Where happiness comes from.', ['İnsanlar', 'Başarı', 'Huzur', 'Yeni deneyimler']),
        ('Gelecekte seni en çok heyecanlandıran?', 'What excites you most about the future?', ['Yeni bir şehir', 'Çocuklar', 'Bir hayali gerçekleştirmek', 'Sakin bir hayat']),
    ],
    'sosyal_hayat': [
        ('İdeal bir doğum günü.', 'An ideal birthday.', ['Sürpriz parti', 'İki kişilik yemek', 'Kaçamak', 'Ailede kutlama']),
        ('Bir davette en zor kısım?', 'Hardest part of a party?', ['Tanımadık insanlar', 'Erken kalkmak', 'Ne giyeceğim', 'Sohbet başlatmak']),
        ('Arkadaşlarla en iyi aktivite.', 'Best activity with friends.', ['Oyun gecesi', 'Konser', 'Piknik', 'Yemek']),
        ('Sosyal medyada en çok ne paylaşırsın?', 'What do you share most online?', ['Yemek', 'Manzara', 'Biz', 'Hiçbir şey']),
        ('Hafta içi akşam planı.', 'A weeknight plan.', ['Spor', 'Arkadaş buluşması', 'Ev keyfi', 'Kurs']),
    ],
    'gelecek': [
        ('Beş yıl içinde önce hangisi?', 'Which first within five years?', ['Ev almak', 'Dünya turu', 'Evlilik', 'Kariyer adımı']),
        ('Hayalindeki ev nerede?', 'Where is your dream home?', ['Şehir merkezi', 'Sahil kasabası', 'Köy evi', 'Yurt dışı']),
        ('Emeklilikte en çok yapmak istediğin?', 'In retirement, what do you want most?', ['Seyahat', 'Bahçe', 'Torunlar', 'Hobi']),
        ('Birlikte öğrenmek istediğimiz şey.', 'Something to learn together.', ['Bir dil', 'Bir enstrüman', 'Dans', 'Yemek']),
        ('Gelecek planlarında öncelik.', 'Priority in future plans.', ['Güven', 'Macera', 'Konfor', 'Aile']),
    ],
}

# ── Tahmin Et (revived) ───────────────────────────────────────────────────────
# (pack, self tr, other tr, [options], tags)
TAHMIN = {
    'eglenceli': [
        ('Bir partide genelde ne yaparsın?', 'Partnerin bir partide genelde ne yapar?', ['Dans', 'Mutfakta takılmak', 'Yeni insanlarla tanışmak', 'Erkenden kaçmak'], []),
        ('Piyangodan para çıksa ilk ne alırsın?', 'Partnerine piyangodan para çıksa ilk ne alır?', ['Ev', 'Araba', 'Tatil', 'Hiçbir şey, biriktirmek'], []),
        ('Bir dizide en çok hangi karakteri sen olursun?', 'Partnerin bir dizide hangi karakter olur?', ['Esprili olan', 'Akıllı olan', 'Dramatik olan', 'Sessiz olan'], []),
        ('Süper gücün olsa hangisi olurdu?', 'Partnerin hangi süper gücü seçer?', ['Görünmezlik', 'Işınlanma', 'Zihin okuma', 'Zamanı durdurmak'], []),
        ('Karaokede hangi tür şarkıyı söylersin?', 'Partnerin karaokede hangi tür şarkıyı söyler?', ['Arabesk', 'Pop', 'Rock', 'Asla söylemez'], []),
        ('Kutu oyununda nasıl birisin?', 'Partnerin kutu oyununda nasıldır?', ['Hırslı', 'Hileci', 'Kural bekçisi', 'Sadece eğlenen'], []),
        ('Bir gün hayvan olsan hangisi?', 'Partnerin bir gün hayvan olsa hangisi olur?', ['Kedi', 'Köpek', 'Kuş', 'Yunus'], []),
        ('Sabah alarm çalınca ne yaparsın?', 'Partnerin sabah alarm çalınca ne yapar?', ['Hemen kalkmak', 'Ertelemeye basmak', 'Kapatıp uyumak', 'Alarmdan önce uyanmak'], []),
        ('Kışın en sevdiğin keyif?', 'Partnerinin kışın en sevdiği keyif?', ['Battaniye ve dizi', 'Kar yürüyüşü', 'Sıcak içecek', 'Kayak'], ['mevsim:kis']),
        ('Yazın vazgeçemediğin şey?', 'Partnerinin yazın vazgeçemediği şey?', ['Deniz', 'Dondurma', 'Akşam yürüyüşü', 'Klima'], ['mevsim:yaz']),
        ('Yılbaşı gecesi seni nerede buluruz?', 'Yılbaşı gecesi partnerini nerede buluruz?', ['Evde', 'Partide', 'Ailede', 'Erkenden yatakta'], ['ozel:yilbasi']),
        ('Bayramda en sevdiğin an?', 'Partnerinin bayramda en sevdiği an?', ['Kahvaltı', 'Ziyaretler', 'Şeker/tatlı', 'Tatil'], ['ozel:bayram']),
    ],
    'bizim_evde': [
        ('Stresli bir günün sonunda ilk ne yaparsın?', 'Partnerin stresli bir günün sonunda ilk ne yapar?', ['Duş almak', 'Bir şey atıştırmak', 'Telefona gömülmek', 'Hemen anlatmak'], []),
        ('Evde en çok nerede vakit geçirirsin?', 'Partnerin evde en çok nerede vakit geçirir?', ['Koltuk', 'Mutfak', 'Yatak', 'Balkon'], []),
        ('Buzdolabını açınca ilk neye bakarsın?', 'Partnerin buzdolabını açınca ilk neye bakar?', ['Tatlıya', 'Peynire', 'Meyveye', 'Dünden kalan yemeğe'], []),
        ('Hasta olunca nasıl birisin?', 'Partnerin hasta olunca nasıldır?', ['Sessizce iyileşmek', 'Çok ilgi istemek', 'Hemen doktora gitmek', 'Hasta olduğunu kabul etmemek'], []),
        ('Pazar sabahı ilk ne yaparsın?', 'Partnerin pazar sabahı ilk ne yapar?', ['Kahvaltı hazırlamak', 'Uyumaya devam etmek', 'Spora gitmek', 'Telefona bakmak'], []),
        ('Evde en çok hangi işi seversin?', 'Partnerin evde en çok hangi işi sever?', ['Yemek yapmak', 'Düzenlemek', 'Bitkilerle ilgilenmek', 'Hiçbirini'], []),
        ('Gece acıkınca ne yersin?', 'Partnerin gece acıkınca ne yer?', ['Ekmek peynir', 'Tatlı', 'Cips', 'Hiçbir şey'], []),
        ('Bir film seçerken hangi türe gidersin?', 'Partnerin film seçerken hangi türe gider?', ['Komedi', 'Gerilim', 'Romantik', 'Belgesel'], []),
        ('Yeni bir eşya alırken nasılsın?', 'Partnerin yeni bir eşya alırken nasıldır?', ['Hemen almak', 'Günlerce araştırmak', 'Partnere sormak', 'İndirimi beklemek'], []),
        ('Evde en çok neyi kaybedersin?', 'Partnerin evde en çok neyi kaybeder?', ['Anahtar', 'Telefon', 'Kumanda', 'Gözlük'], []),
        ('Kışın evde olmazsa olmazın?', 'Partnerinin kışın evde olmazsa olmazı?', ['Kalın çorap', 'Çay', 'Battaniye', 'Mum'], ['mevsim:kis']),
        ('Bahar temizliğinde nasılsın?', 'Partnerin bahar temizliğinde nasıldır?', ['Liste yapmak', 'Kaçmak', 'Müzikle yapmak', 'Her şeyi atmak'], ['mevsim:ilkbahar']),
    ],
    'romantik': [
        ('Seni en çok hangi jest mutlu eder?', 'Partnerini en çok hangi jest mutlu eder?', ['Sarılmak', 'Küçük hediye', 'Övgü', 'Birlikte vakit'], []),
        ('İlk buluşmamızda en çok ne hissettin?', 'Partnerin ilk buluşmamızda en çok ne hissetti?', ['Çok heyecanlanmak', 'Hemen rahatlamak', 'Ne giysem derdi', '“Bu iş olur” demek'], []),
        ('Sevgini en çok nasıl gösterirsin?', 'Partnerin sevgisini en çok nasıl gösterir?', ['Söz', 'Dokunmak', 'Yardım etmek', 'Hediye'], []),
        ('Bir kavgadan sonra nasıl barışırsın?', 'Partnerin bir kavgadan sonra nasıl barışır?', ['Hemen konuşmak', 'Biraz beklemek', 'Espri yapmak', 'Sarılmak'], []),
        ('Romantik bir akşam için ilk tercihin?', 'Partnerinin romantik bir akşam için ilk tercihi?', ['Evde yemek', 'Şık restoran', 'Sahil yürüyüşü', 'Sinema'], []),
        ('Sana en çok yakışan lakap?', 'Partnerine en çok yakışan lakap?', ['Bebeğim', 'Aşkım', 'Canım', 'Komik bir lakap'], []),
        ('Hediye alırken nasılsın?', 'Partnerin hediye alırken nasıldır?', ['Aylar önce düşünmek', 'Son dakika', 'Fikir sormak', 'El yapımı'], []),
        ('Seni en çok ne güldürür?', 'Partnerini en çok ne güldürür?', ['Saçma şakalar', 'Taklitler', 'Komik videolar', 'Günlük sakarlıklar'], []),
        ('Sevgililer Günü için ne istersin?', 'Partnerin Sevgililer Günü için ne ister?', ['Sürpriz', 'Basit bir akşam', 'Hediye', 'Kutlamaya gerek yok'], ['ozel:sevgililer']),
        ('Kış akşamı romantizmi senin için?', 'Partnerine göre kış akşamı romantizmi?', ['Şömine', 'Kar yürüyüşü', 'Sıcak şarap', 'Film'], ['mevsim:kis']),
        ('Yaz aşkı senin için?', 'Partnerine göre yaz aşkı?', ['Gün batımı', 'Kumsal', 'Festival', 'Yol tripi'], ['mevsim:yaz']),
    ],
}

# ── Cümleyi tamamla ───────────────────────────────────────────────────────────
CUMLE_DAILY = [
    ('Bizim evde pazar sabahları ___', 'At ours, Sunday mornings are ___'),
    ('Seni en çok ___ yaparken seviyorum.', 'I love you most when you ___'),
    ('İlişkimizin şarkısı olsa adı ___ olurdu.', 'If our relationship were a song, it would be called ___'),
    ('Birlikte en çok ___ gülüyoruz.', 'We laugh most when ___'),
    ('Seninle tanıştığım gün ___', 'The day I met you ___'),
    ('Kötü bir günümde bana iyi gelen şey ___', 'On a bad day, what helps me is ___'),
    ('Bir gün mutlaka birlikte ___', 'One day we must ___ together'),
    ('Seninle ilgili kimsenin bilmediği bir şey ___', 'Something nobody knows about you ___'),
    ('Evimizin en sevdiğim köşesi ___', 'My favourite corner of our home is ___'),
    ('Bu yıl birlikte öğrendiğimiz şey ___', 'This year we learned ___'),
    ('Sana en çok teşekkür etmek istediğim şey ___', 'What I most want to thank you for is ___'),
    ('Seni ilk gördüğümde aklımdan geçen ___', 'When I first saw you, I thought ___'),
]
CUMLE_PREDICT = {
    'eglenceli': [
        ('Hayatımın filmi olsa adı ___ olurdu.', 'If my life were a film, it would be called ___'),
        ('En saçma korkum ___', 'My silliest fear is ___'),
        ('Bir gün tek başıma kalsam ilk ___ yapardım.', 'If I had a day alone, I would first ___'),
    ],
    'romantik': [
        ('Bana en çok ___ dediğinde eriyorum.', 'I melt when you say ___'),
        ('İdeal bir günümüz ___ ile başlar.', 'Our ideal day starts with ___'),
        ('Bizi en iyi anlatan kelime ___', 'The word that sums us up is ___'),
    ],
}

# ── Sen Olsan Ne Yapardın? — Türk aile senaryoları ───────────────────────────
SENARYO = {
    'kayin_aile': [
        ('Bayramın ilk günü iki aile de sizi aynı saatte kahvaltıya çağırdı. Ne yaparsın?',
         ['Sabah birine, öğlen diğerine gideriz', 'Yazı tura atarız', 'İki aileyi bir araya getiririz', 'Bu yıl birini, seneye ötekini seçeriz']),
        ('Kayınvalide yemeğinde sevmediğin bir yemek geldi. Ne yaparsın?',
         ['Tadına bakıp övgü yaparım', 'Kibarca az alırım', 'Partnerime gizlice veririm', 'Açıkça söylerim']),
        ('Ailen düğün listesine tanımadığın 80 kişi eklemek istiyor. Ne yaparsın?',
         ['Bütçeyi gösterip konuşurum', 'Kabul ederim, bir kere olacak', 'Partnerimle ortak sınır koyarız', 'Küçük bir düğünde ısrar ederim']),
        ('Partnerinin ailesi habersiz ziyarete geldi, ev dağınık. Ne yaparsın?',
         ['Gülerek içeri alırım', 'Beş dakika isterim', 'Partnerime durumu çözdürürüm', 'Dışarıda buluşmayı öneririm']),
        ('Ailen hafta sonu planınıza sürekli karışıyor. Ne yaparsın?',
         ['Kendi ailemle ben konuşurum', 'Partnerimle ortak cevap belirleriz', 'Bazen uyarım', 'Bir hafta sonunu sadece bize ayırırız']),
        ('Kayınpederin iş hayatın hakkında sürekli öğüt veriyor. Ne yaparsın?',
         ['Dinler, kendi bildiğimi yaparım', 'Teşekkür edip konuyu değiştiririm', 'Fikrini sorarım, hoşuna gider', 'Partnerimden destek isterim']),
    ],
    'gelenek_degerler': [
        ('Kız isteme günü geldi ama kahveye tuz koymak istemiyorsun. Ne yaparsın?',
         ['Gelenek gelenektir, koyarım', 'Az koyarım, şakasına', 'Şeker koyup sürpriz yaparım', 'Gelenekleri aile karar versin']),
        ('Bayramda yaşlılara el öpme sırası karıştı. Ne yaparsın?',
         ['En büyükten başlarım', 'Önce kendi ailem', 'Önce partnerimin ailesi', 'Herkese sarılırım']),
        ('Düğünde takı merasimi uzadıkça uzadı. Ne yaparsın?',
         ['Sabırla devam ederiz', 'Müziği açtırırım', 'Herkese teşekkür edip bitiririz', 'Takıları sonra toplu alırız']),
        ('Komşu Ramazan’da iftara davet etti, planınız vardı. Ne yaparsın?',
         ['Davete gideriz', 'Kısa bir uğrarız', 'Başka güne söz veririz', 'Komşuyu bize çağırırız']),
        ('Nişanda yüzükleri hangi büyük takacak tartışması çıktı. Ne yaparsın?',
         ['En yaşlı büyük taksın', 'İki aileden birer büyük', 'Kendimiz takalım', 'Kura çekelim']),
        ('Yeni evinize ilk gelen misafir ekmek ve tuz getirmedi diye ailen üzüldü. Ne yaparsın?',
         ['Gülümseyip geçerim', 'Geleneği anlatırım', 'Kendim ekmek tuz koyarım', 'Önemli değil derim']),
    ],
}


def esc(s):
    return s.replace("'", "''")


def j(o):
    return "'" + esc(json.dumps(o, ensure_ascii=False)) + "'::jsonb"


def arr(xs):
    if not xs:
        return "'{}'::text[]"
    return 'array[' + ', '.join("'" + esc(x) + "'" for x in xs) + ']::text[]'


COLS = ('id, pack_id, game_type_id, format, prompt, options, scale_labels, tone, daily_rank, is_active, '
        'presentation, construct, depth, risk, target_effect, cultural_tags, followup_type, evidence_ids, prompt_other')

TONE = {'derin': 'deep', 'iletisim': 'deep', 'kayin_aile': 'deep', 'sinirlar': 'deep', 'para_hayat': 'deep',
        'gelecek': 'deep'}


def row(qid, pack, game, fmt, prompt, options=None, labels=None, daily=None, presentation=None,
        construct='play', depth=1, risk='R0', tags=(), other=None):
    return ('  (' + ', '.join([
        f"'{qid}'", f"'{pack}'", 'null' if game is None else f"'{game}'", f"'{fmt}'",
        j(prompt), 'null' if options is None else j(options), 'null' if labels is None else j(labels),
        f"'{TONE.get(pack, 'light')}'", 'null' if daily is None else str(daily), 'true',
        'null' if presentation is None else f"'{presentation}'", f"'{construct}'", str(depth), f"'{risk}'",
        "'merak'", arr(list(tags)), "'curiosity'", "'{}'::text[]", 'null' if other is None else j(other),
    ]) + ')')


def opts(labels):
    return [{'id': chr(97 + i), 'label': {'tr': l}} for i, l in enumerate(labels)]


def main():
    rows = []
    for pack, items in KAC_KALP.items():
        for n, (construct, risk, tr, en) in enumerate(items, 1):
            rows.append(row(f'v105_kk_{pack}_{n:02d}', pack, 'kac_kalp', 'scale', {'tr': tr, 'en': en},
                            labels=HEARTS, construct=construct, depth=2, risk=risk))
    for pack, items in HIZLI.items():
        for n, (a, b, tags) in enumerate(items, 1):
            rows.append(row(f'v105_ht_{pack}_{n:02d}', pack, 'hizli_tur', 'binary',
                            {'tr': f'{a} ya da {b}?', 'en': f'{a} or {b}?'}, options=opts([a, b]), tags=tags))
    for pack, items in SIRALA.items():
        for n, (tr, en, labels) in enumerate(items, 1):
            rows.append(row(f'v105_sr_{pack}_{n:02d}', pack, 'sirala', 'rank', {'tr': tr, 'en': en},
                            options=opts(labels), construct='shared_meaning', depth=2))
    for pack, items in TAHMIN.items():
        for n, (me, other, labels, tags) in enumerate(items, 1):
            rows.append(row(f'v105_te_{pack}_{n:02d}', pack, 'guess', 'choice', {'tr': me},
                            options=opts(labels), construct='empathic_accuracy', tags=tags, other={'tr': other}))
    for n, (tr, en) in enumerate(CUMLE_DAILY, 1):
        rows.append(row(f'v105_ct_gunluk_{n:02d}', 'gunluk', None, 'text', {'tr': tr, 'en': en},
                        daily=1000 + n, presentation='question', construct='self_disclosure', depth=2))
    for pack, items in CUMLE_PREDICT.items():
        for n, (tr, en) in enumerate(items, 1):
            rows.append(row(f'v105_ct_{pack}_{n:02d}', pack, 'predict', 'text', {'tr': tr, 'en': en},
                            construct='self_disclosure', depth=2))
    for pack, items in SENARYO.items():
        for n, (tr, labels) in enumerate(items, 1):
            rows.append(row(f'v105_sy_{pack}_{n:02d}', pack, 'what_would_you_do', 'choice', {'tr': tr},
                            options=opts(labels), construct='family_boundaries', depth=2, risk='R1',
                            tags=['aile', 'gelenek']))

    sql = f'''-- Generated by tool/content/v105_content.py — do not edit by hand.
-- Atcha HS 1.0.5 game content: Kaç Kalp?, Hızlı Tur, Sırala, Tahmin Et
-- (revived), cümleyi tamamla, Türk aile senaryoları, seasonal items.
begin;

insert into public.game_types (id, title, subtitle, mode, round_size, sort_order, is_active, category) values
  ('kac_kalp', {j({'tr': 'Kaç Kalp?', 'en': 'How Many Hearts?'})}, {j({'tr': 'Beş net cümle. Her birine sıfır ile beş arasında kalp verin, sonra yan yana görün.', 'en': 'Five clear statements. Give each zero to five hearts, then compare.'})}, 'match', 5, 12, true, 'quiz'),
  ('hizli_tur', {j({'tr': 'Hızlı Tur', 'en': 'Quick Round'})}, {j({'tr': 'On hızlı seçim, bir dakika. Düşünmeden seç.', 'en': 'Ten quick picks, one minute. Do not overthink.'})}, 'match', 10, 14, true, 'quiz'),
  ('guess', {j({'tr': 'Tahmin Et', 'en': 'Guess'})}, {j({'tr': 'Sırayla biriniz kendini anlatır, öbürü tahmin eder. Ne kadar tanıyorsunuz?', 'en': 'One of you answers for yourself, the other guesses. How well do you know each other?'})}, 'match', 5, 16, true, 'quiz'),
  ('sirala', {j({'tr': 'Sırala', 'en': 'Rank It'})}, {j({'tr': 'Dört şeyi kendi önem sıranıza dizin. En çok nerede ayrıştınız?', 'en': 'Put four things in your order. Where do you differ most?'})}, 'match', 5, 45, true, 'game')
on conflict (id) do update set title = excluded.title, subtitle = excluded.subtitle, mode = excluded.mode,
  round_size = excluded.round_size, sort_order = excluded.sort_order, is_active = excluded.is_active,
  category = excluded.category;

insert into public.questions ({COLS}) values
{(','+chr(10)).join(rows)}
on conflict (id) do nothing;

commit;
'''
    OUT.write_text(sql)
    print(len(rows), 'questions →', OUT.relative_to(ROOT))


if __name__ == '__main__':
    main()
