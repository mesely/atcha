#!/usr/bin/env python3
"""Haftanın Düellosu topics → supabase/migrations/20261012003400_v105_duels.sql

Each topic has exactly 64 distinct options ("lider devam eder": the leader
stays, the next challenger comes, 63 picks). One topic a week, in this order.
Football, jerseys, coaches and club politics are left out on purpose.

  python3 tool/content/v105_duels.py
"""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'supabase/migrations/20261012003400_v105_duels.sql'

TOPICS = [
    ('her_gun_ayni_yemek', 'Her gün aynı yemeği yemek zorunda olsan hangisi?',
     'If you had to eat one dish every day?', 'light', [
         'Mercimek çorbası', 'Kuru fasulye pilav', 'Lahmacun', 'Pide', 'İskender', 'Adana kebap',
         'Mantı', 'Karnıyarık', 'İmam bayıldı', 'Etli yaprak sarma', 'Zeytinyağlı yaprak sarma', 'Dolma biber',
         'Köfte ekmek', 'Döner dürüm', 'Tavuk döner', 'Çiğ köfte dürüm', 'Menemen', 'Sucuklu yumurta',
         'Tost', 'Simit peynir', 'Gözleme', 'Börek', 'Kumpir', 'Midye dolma',
         'Balık ekmek', 'Hamsi tava', 'Levrek ızgara', 'Tavuk sote', 'Tavuk şiş', 'Kuzu tandır',
         'Hünkâr beğendi', 'Ali Nazik', 'Etli nohut', 'Bulgur pilavı', 'Pirinç pilavı', 'Makarna',
         'Pizza', 'Hamburger', 'Sushi', 'Ramen', 'Burrito', 'Tavuk kanat',
         'Çorba ve ekmek', 'Kahvaltı tabağı', 'Kaşarlı pide', 'Kıymalı pide', 'Tantuni', 'Kokoreç',
         'Islak hamburger', 'Kumru', 'Çökertme kebabı', 'Testi kebabı', 'Hünkar pilavı', 'Fırın makarna',
         'Mücver', 'Kısır', 'Mercimek köftesi', 'İçli köfte', 'Su böreği', 'Kebap tabağı',
         'Et sote', 'Tas kebabı', 'Türlü', 'Ev yapımı mantı']),
    ('atistirmalik', 'En iyi atıştırmalık?', 'Best snack?', 'light', [
         'Çekirdek', 'Leblebi', 'Fıstık', 'Kaju', 'Badem', 'Fındık', 'Ceviz', 'Kuru üzüm',
         'Kuru kayısı', 'Kuru incir', 'Cips', 'Mısır cipsi', 'Patlamış mısır', 'Kraker', 'Galeta', 'Grissini',
         'Simit', 'Açma', 'Poğaça', 'Kurabiye', 'Bisküvi', 'Gofret', 'Çikolata', 'Bitter çikolata',
         'Lokum', 'Pestil', 'Cevizli sucuk', 'Helva', 'Pişmaniye', 'Pamuk şeker', 'Elma dilimi', 'Havuç çubuğu',
         'Salatalık', 'Zeytin', 'Peynir küpü', 'Humus', 'Yoğurt', 'Granola', 'Protein bar', 'Muz',
         'Çilek', 'Üzüm', 'Mandalina', 'Karpuz', 'Kestane', 'Közde mısır', 'Haşlanmış mısır', 'Midye',
         'Dondurma', 'Puding', 'Sütlaç', 'Kek', 'Muffin', 'Kruvasan', 'Brownie', 'Waffle',
         'Nachos', 'Soğan halkası', 'Patates kızartması', 'Tavuk nugget', 'Sigara böreği', 'Paçanga böreği',
         'Kumru', 'Islak kek']),
    ('icecek', 'En iyi içecek?', 'Best drink?', 'light', [
         'Demli çay', 'Türk kahvesi', 'Filtre kahve', 'Latte', 'Cappuccino', 'Espresso', 'Americano', 'Soğuk kahve',
         'Ayran', 'Şalgam', 'Boza', 'Salep', 'Limonata', 'Portakal suyu', 'Nar suyu', 'Vişne suyu',
         'Şeftali suyu', 'Kayısı suyu', 'Elma suyu', 'Kola', 'Gazoz', 'Maden suyu', 'Meyveli soda', 'Ice tea',
         'Ihlamur', 'Adaçayı', 'Kuşburnu çayı', 'Papatya çayı', 'Yeşil çay', 'Rize çayı', 'Bitki çayı', 'Sıcak çikolata',
         'Süt', 'Kakaolu süt', 'Milkshake', 'Smoothie', 'Kefir', 'Şerbet', 'Demirhindi', 'Sahlep',
         'Matcha latte', 'Chai latte', 'Bubble tea', 'Frappe', 'Mocha', 'Karamelli latte', 'Menengiç kahvesi', 'Dibek kahvesi',
         'Su', 'Hindistan cevizi suyu', 'Yeşil smoothie', 'Mango suyu', 'Ananas suyu', 'Domates suyu',
         'Ev yapımı limonata', 'Naneli limonata', 'Çilekli limonata', 'Soğuk demleme kahve', 'Oralet', 'Tarçınlı süt',
         'Sıcak elma şırası', 'Üzüm şırası', 'Kırmızı meyve çayı', 'Hibiskus çayı']),
    ('tatli', 'En iyi tatlı?', 'Best dessert?', 'light', [
         'Baklava', 'Künefe', 'Sütlaç', 'Kazandibi', 'Tavuk göğsü', 'Muhallebi', 'Kemalpaşa', 'Revani',
         'Şekerpare', 'Tulumba', 'Lokma', 'Kadayıf', 'Ekmek kadayıfı', 'Aşure', 'İrmik helvası', 'Un helvası',
         'Güllaç', 'Keşkül', 'Profiterol', 'Supangle', 'Trileçe', 'Magnolia', 'Tiramisu', 'Cheesecake',
         'San Sebastian', 'Brownie', 'Sufle', 'Çikolatalı pasta', 'Meyveli pasta', 'Ekler', 'Kruvasan', 'Waffle',
         'Krep', 'Pankek', 'Dondurma', 'Maraş dondurması', 'Kabak tatlısı', 'Ayva tatlısı', 'İncir tatlısı', 'Höşmerim',
         'Katmer', 'Fıstıklı sarma', 'Şöbiyet', 'Kaymaklı ekmek kadayıfı', 'Cevizli lokum', 'Pişmaniye', 'Sakızlı muhallebi', 'Fırın sütlaç',
         'Elmalı turta', 'Limonlu tart', 'Makaron', 'Donut', 'Churros', 'Pavlova', 'Panna cotta', 'Crème brûlée',
         'Mozaik pasta', 'Islak kek', 'Havuçlu kek', 'Muzlu kek', 'Çikolatalı kurabiye', 'Kurabiye', 'Lokum', 'Cevizli baklava']),
    ('meze', 'En iyi meze?', 'Best meze?', 'light', [
         'Haydari', 'Humus', 'Acılı ezme', 'Babagannuş', 'Şakşuka', 'Patlıcan salatası', 'Fava', 'Cacık',
         'Atom', 'Muhammara', 'Köpoğlu', 'Zeytinyağlı enginar', 'Barbunya pilaki', 'Deniz börülcesi', 'Semizotu', 'Kısır',
         'Rus salatası', 'Girit ezmesi', 'Tarama', 'Lakerda', 'Çiroz', 'Ahtapot salatası', 'Midye dolma', 'Kalamar tava',
         'Karides güveç', 'Levrek marin', 'Hamsi buğulama', 'Fasulye piyazı', 'Patates salatası', 'Közlenmiş biber', 'Yoğurtlu semizotu', 'Mantar sote',
         'Beyaz peynir', 'Kavun', 'Zeytin', 'Sigara böreği', 'Paçanga böreği', 'Arnavut ciğeri', 'İçli köfte', 'Çiğ köfte',
         'Zeytinyağlı yaprak sarma', 'Zeytinyağlı fasulye', 'Kereviz', 'Pancar salatası', 'Turşu', 'Antep ezmesi', 'Tahinli patlıcan', 'Yoğurtlu havuç',
         'Labne', 'Tulum peyniri', 'Hellim ızgara', 'Dolma biber', 'Mücver', 'Kabak çiçeği dolması', 'Topik', 'Humus kavurma',
         'Karides kokteyl', 'Midye tava', 'Balık köftesi', 'Gavurdağı salatası', 'Çoban salata', 'Roka salatası', 'Fındık lahanası', 'Yeşil zeytin kırması']),
    ('gece_yemegi', 'Gece 3’te diyeti bozan en iyi şey?', 'Best thing to break the diet at 3 am?', 'light', [
         'Islak hamburger', 'Kokoreç', 'Midye', 'Tantuni', 'Döner dürüm', 'Kumpir', 'Lahmacun', 'Çiğ köfte',
         'İşkembe çorbası', 'Kelle paça', 'Pizza', 'Hamburger', 'Tost', 'Kaşarlı simit', 'Sucuklu yumurta', 'Menemen',
         'Gözleme', 'Börek', 'Kumru', 'Patates kızartması', 'Tavuk kanat', 'Nugget', 'Hot dog', 'Ramen',
         'Hazır noodle', 'Makarna', 'Ekmek arası köfte', 'Balık ekmek', 'Kebap', 'Çorba', 'Kaşarlı pide', 'Mantı',
         'Dondurma', 'Çikolata', 'Nutellalı ekmek', 'Fıstık ezmeli ekmek', 'Cips', 'Kurabiye', 'Waffle', 'Profiterol',
         'Baklava', 'Künefe', 'Sütlaç', 'Puding', 'Soğuk pizza', 'Dünden kalan yemek', 'Peynir ekmek', 'Domates peynir',
         'Kaynamış yumurta', 'Mısır gevreği', 'Muz', 'Simit', 'Poğaça', 'Açma',
         'Patso', 'Islak burger ve ayran', 'Tavuk döner', 'Kokoreç ve şalgam', 'Midye ve limon', 'Lahmacun ve ayran',
         'Pizza ve kola', 'Cips ve kola', 'Çikolata ve süt', 'Sucuk ekmek']),
    ('dunyanin_en_iyi_seyi', 'Dünyanın en iyi “şey”i?', 'The best “thing” in the world?', 'light', [
         'Yağmur sesi', 'Sabahın ilk çayı', 'Temiz çarşaf', 'Taze ekmek kokusu', 'Deniz kokusu', 'Gün batımı', 'Kar yağışı', 'Bahar havası',
         'Hafta sonu sabahı', 'Erken biten iş günü', 'Uzun bir uyku', 'Öğle uykusu', 'Sıcak duş', 'Soğuk su', 'Battaniye', 'Şömine',
         'İyi bir kitap', 'İyi bir dizi', 'Yeni çıkan şarkı', 'Eski şarkı', 'Konser', 'Kahkaha', 'Sarılmak', 'El ele tutuşmak',
         'Sürpriz', 'Hediye almak', 'Hediye vermek', 'Doğum günü', 'Bayram sabahı', 'Yılbaşı gecesi', 'Tatile çıkmak', 'Eve dönmek',
         'Kedi mırlaması', 'Köpek sevinci', 'Bebek gülüşü', 'Yıldızlı gece', 'Dolunay', 'İlk kar', 'Deniz kenarında kahvaltı', 'Mangal',
         'Piknik', 'Yol tripi', 'Kamp ateşi', 'Uzun sohbet', 'Eski dostla buluşma', 'Telefonun şarjının dolu olması', 'Wi-Fi’ın hızlı olması', 'Trafiğin açık olması',
         'İndirim', 'Maaş günü', 'Temiz ev', 'Yeni ayakkabı', 'Ütülü gömlek', 'Kahve kokusu', 'Mis gibi çamaşır', 'Taze çiçek',
         'Sıcak simit', 'Bayram şekeri', 'Ev yemeği', 'Annemin yemeği', 'Masaj', 'Spa günü', 'Sessizlik', 'Müzik']),
    ('sabri_zorlayan', 'Günlük hayatta sabrı en çok zorlayan an?', 'The moment that tests your patience most?', 'light', [
         'Trafikte kornaya basanlar', 'Yavaş yürüyenler', 'Asansörü tutanlar', 'Sıraya kaynak yapanlar', 'Yüksek sesle telefon konuşanlar', 'Sesli mesaj dinleyenler', 'Kulaklıksız video izleyenler', 'Sinemada konuşanlar',
         'Şarjın yüzde birde bitmesi', 'İnternetin kesilmesi', 'Güncelleme bekletmesi', 'Şifreyi unutmak', 'Doğrulama kodunun gelmemesi', 'Kargonun gecikmesi', 'Siparişin eksik gelmesi', 'Soğuk gelen yemek',
         'Kulaklığın dolanması', 'Uykuda alarm', 'Pazartesi sabahı', 'Toplantının uzaması', 'Gereksiz toplantı', 'Mesaja geç cevap', 'Görüldü atılmak', 'Yazıyor… ve hiçbir şey',
         'Çorabın ıslanması', 'Şemsiyenin unutulması', 'Ayakkabıya taş girmesi', 'Anahtarın kaybolması', 'Kumandanın kaybolması', 'Masaya çarpan serçe parmak', 'Banyoda sıcak suyun bitmesi', 'Bulaşığın birikmesi',
         'Komşunun matkabı', 'Gece havlayan köpek', 'Sivrisinek', 'Kapıda bekleyen kurye', 'Otobüsün kaçması', 'Metronun kalabalığı', 'Park yeri bulamamak', 'Yanlış park eden araç',
         'Kasada bozuk para sayan', 'Self servis kasanın arıza vermesi', 'Bitmeyen reklam', 'Atlanamayan reklam', 'Spoiler vermek', 'Dizinin sezon finali', 'Oyunun kaydedilmemesi', 'Yanlış anlaşılan mesaj',
         'Uzun açıklama gerektiren form', 'Kuyrukta beklemek', 'Telefonda beklemeye alınmak', 'Hastanede sıra', 'Bürokrasi', 'Islak havlu', 'Kapağı açık bırakılan diş macunu', 'Tuvalet kâğıdının bitmesi',
         'Dağınık oda', 'Dağınık masa', 'Kırılan telefon ekranı', 'Unutulan doğum günü', 'Geç kalan arkadaş', 'İptal edilen plan', 'Son dakika değişiklik', 'Bitmeyen ödev']),
    ('ulke_yemek', 'Hangi yemek için o ülkeye gidersin?', 'Which dish would you fly abroad for?', 'light', [
         'Napoli’de pizza', 'Roma’da carbonara', 'Bologna’da ragù', 'Tokyo’da sushi', 'Osaka’da takoyaki', 'Sapporo’da ramen', 'Seul’de Kore barbekü', 'Busan’da balık pazarı',
         'Bangkok’ta pad thai', 'Hanoi’de pho', 'Pekin’de Pekin ördeği', 'Hong Kong’da dim sum', 'Delhi’de butter chicken', 'Mumbai’de sokak yemeği', 'Singapur’da hawker yemekleri', 'Bali’de nasi goreng',
         'Paris’te kruvasan', 'Lyon’da bistro yemekleri', 'Brüksel’de waffle', 'Amsterdam’da stroopwafel', 'Londra’da fish and chips', 'Edinburgh’da kahvaltı', 'Dublin’de güveç', 'Berlin’de currywurst',
         'Münih’te bretzel', 'Viyana’da şnitzel', 'Prag’da trdelník', 'Budapeşte’de gulaş', 'Lizbon’da pastel de nata', 'Madrid’de churros', 'Barselona’da paella', 'San Sebastián’da pintxos',
         'Atina’da gyros', 'Girit’te dakos', 'Saraybosna’da ćevapi', 'Belgrad’da pljeskavica', 'Tiflis’te haçapuri', 'Bakü’de plov', 'Beyrut’ta mezeler', 'Kudüs’te humus',
         'Kahire’de koşari', 'Marakeş’te tajin', 'Tunus’ta brik', 'İskandinav’da tarçınlı çörek', 'Stockholm’de köfte', 'Kopenhag’da smørrebrød', 'Oslo’da somon', 'Helsinki’de ringa',
         'New York’ta bagel', 'New York’ta pizza dilimi', 'Chicago’da derin pizza', 'Teksas’ta barbekü', 'Meksiko’da taco', 'Oaxaca’da mole', 'Lima’da ceviche', 'Buenos Aires’te asado',
         'São Paulo’da feijoada', 'Montreal’de poutine', 'Havana’da sandviç', 'Sidney’de brunch', 'Tayvan’da bubble tea', 'Vietnam’da banh mi', 'Kore’de bibimbap', 'Japonya’da wagyu']),
    ('olmazsa_olmaz', 'Hangisi olmazsa olmazın?', 'Which one can you not live without?', 'light', [
         'Sabah kahvesi', 'Demli çay', 'Telefon', 'Kulaklık', 'Powerbank', 'Güneş gözlüğü', 'Dudak kremi', 'El kremi',
         'Parfüm', 'Saat', 'Cüzdan', 'Anahtarlık', 'Su şişesi', 'Termos', 'Şemsiye', 'Hırka',
         'Rahat ayakkabı', 'Pijama', 'Yastık', 'Battaniye', 'Gece lambası', 'Uyku maskesi', 'Kulak tıkacı', 'Alarm',
         'Müzik', 'Podcast', 'Dizi', 'Kitap', 'Defter', 'Kalem', 'Ajanda', 'Yapılacaklar listesi',
         'Spor', 'Yürüyüş', 'Bisiklet', 'Yoga matı', 'Duş jeli', 'Şampuan', 'Diş ipi', 'Nemlendirici',
         'Güneş kremi', 'Islak mendil', 'Peçete', 'Sakız', 'Nane şekeri', 'Atıştırmalık', 'Çikolata', 'Meyve',
         'Ekmek', 'Peynir', 'Zeytin', 'Domates', 'Yumurta', 'Bal', 'Reçel', 'Tereyağı',
         'Kedi', 'Köpek', 'Bitkiler', 'Mum', 'Temiz çarşaf', 'Sıcak su', 'İnternet', 'Partnerim']),
    ('romantik_jest', 'En romantik jest?', 'The most romantic gesture?', 'romantic', [
         'Sabah yatağa kahvaltı', 'Not bırakmak', 'Habersiz çiçek', 'El yazısı mektup', 'Sürpriz akşam yemeği', 'Saçını okşamak', 'Alından öpmek', 'Elini sıkıca tutmak',
         'Ceketini omzuna koymak', 'Kapıyı açmak', 'Sevdiği yemeği yapmak', 'Sevdiği şarkıyı çalmak', 'Ona şarkı söylemek', 'Mutfakta dans', 'Yağmurda yürümek', 'Gün batımını birlikte izlemek',
         'Yıldızları izlemek', 'Sürpriz tatil', 'Hafta sonu kaçamağı', 'Eski fotoğraflarla albüm', 'Ortak çalma listesi', 'Anı kavanozu', 'Gizli mesaj', 'İlk buluşma yerine dönmek',
         'Kahvesini getirmek', 'Hasta olunca bakmak', 'Ayaklarını ovmak', 'Battaniyeye sarmak', 'Saçını örmek', 'Sevdiği filmi açmak', 'Telefonu bırakıp dinlemek', 'İltifat etmek',
         'Arkadaşlarına onu övmek', 'Ailesine iyi davranmak', 'Küçük bir hediye', 'Sevdiği çikolatayı almak', 'Gün içinde arayıp sormak', 'Uzun sarılma', 'Gözlerine bakmak', 'Elini cebine koymak',
         'Sürpriz piknik', 'Mumlu banyo', 'Yatağın kenarına not', 'Kar topu savaşı', 'Ona kitap okumak', 'Yolda ona yer açmak', 'Şemsiyeyi onun tarafına tutmak', 'Paltosunu ilikmek',
         'Kalbinin sesini dinlemek', 'Birlikte yemek yapmak', 'Fotoğrafını çekmek', 'Duvara fotoğrafını asmak', 'Tatlı lakap', 'Günaydın mesajı', 'İyi geceler mesajı', 'Sevdiği çiçeği hatırlamak',
         'Önemli günü unutmamak', 'Onun için plan yapmak', 'Sevdiği yeri rezerve etmek', 'Uzaktan sürpriz kargo', 'Sesli mesajla şiir', 'Birlikte gün doğumu', 'Yanağından makas almak', 'Sadece “iyi ki varsın” demek']),
    ('cekici_huy', 'İlişkide en çekici huy?', 'The most attractive trait in a partner?', 'romantic', [
         'Güldürmek', 'Dinlemek', 'Sadakat', 'Dürüstlük', 'Nezaket', 'Özgüven', 'Alçakgönüllülük', 'Cömertlik',
         'Sabır', 'Şefkat', 'Zekâ', 'Merak', 'Tutku', 'Kararlılık', 'Sorumluluk', 'Düzenlilik',
         'Spontanlık', 'Maceraperestlik', 'Sakinlik', 'Pozitiflik', 'Espri anlayışı', 'İyi yemek yapmak', 'İyi dans etmek', 'Güzel şarkı söylemek',
         'Hayvan sevgisi', 'Çocuklarla iyi olmak', 'Ailesine bağlılık', 'Arkadaşlarına değer vermek', 'Kitap okumak', 'Doğayı sevmek', 'Spor yapmak', 'Kendine bakmak',
         'Güzel kokmak', 'Şık giyinmek', 'Güzel gülüş', 'Göz teması', 'Sesinin tonu', 'Elinden her iş gelmesi', 'Tamir edebilmek', 'Plan yapabilmek',
         'Özür dileyebilmek', 'Affedebilmek', 'Kıskançlığı dengeli olmak', 'Destekleyici olmak', 'Hayallerine inanmak', 'Sözünü tutmak', 'Dakik olmak', 'Sürpriz yapmak',
         'Romantik olmak', 'Duygularını göstermek', 'İlgi göstermek', 'Ayrıntıları hatırlamak', 'Saygılı tartışmak', 'Kendiyle barışık olmak', 'Hırslı olmak', 'Yaratıcı olmak',
         'Müzik zevki', 'Film zevki', 'Yemek zevki', 'Seyahat sevgisi', 'Sabah insanı olmak', 'Gece kuşu olmak', 'Sakar ama tatlı olmak', 'Utangaç gülümseme']),
    ('sinir_bozucu_aliskanlik', 'İlişkide en sinir bozucu alışkanlık?', 'The most annoying habit in a relationship?', 'romantic', [
         'Geç kalmak', 'Telefona dalmak', 'Mesajlara geç dönmek', '“Bir şey yok” deyip surat asmak', 'Lafı ağzına tıkmak', 'Söz kesmek', 'Her şeyi unutmak', 'Planı son dakika değiştirmek',
         'Kararsızlık', '“Ne yiyelim?” krizi', 'Yemeğinden atıştırmak', 'Battaniyeyi çalmak', 'Horlamak', 'Alarmı ertelemek', 'Işığı açık bırakmak', 'Kapıyı çarpmak',
         'Islak havlu', 'Bulaşığı lavaboda bırakmak', 'Çorapları ortada bırakmak', 'Diş macunu kapağı', 'Tuvalet kapağı', 'Banyoda uzun kalmak', 'Sıcak suyu bitirmek', 'Dolabı karıştırmak',
         'Kumandayı saklamak', 'Diziyi onsuz izlemek', 'Spoiler vermek', 'Film sırasında konuşmak', 'Yüksek sesle video', 'Sesli mesaj yağmuru', 'Uzun sesli mesaj', 'Emojisiz cevap',
         'Tek kelimelik cevap', '“Tamam.”', '“Sen bilirsin”', 'Görüldü atmak', 'Telefonu sessizde unutmak', 'Konumu atmamak', 'Ani planla gelmek', 'Arkadaşlarla fazla dışarıda kalmak',
         'Eski konuları açmak', 'Kıyaslamak', 'Annesine her şeyi anlatmak', 'Alınganlık', 'Kıskançlık', 'Övgüyü esirgemek', 'Teşekkür etmemek', 'Özür dilememek',
         'Haklı çıkmaya çalışmak', 'Dinlemeden çözüm önermek', 'Dalgın olmak', 'Bitmeyen alışveriş', 'Paraya fazla takılmak', 'Savurganlık', 'Dağınıklık', 'Aşırı düzen takıntısı',
         'Sürekli fotoğraf çekmek', 'Hiç fotoğraf çekmemek', 'Erken uyumak', 'Geç uyumak', 'Kahvaltıyı atlamak', 'Aç olunca sinirlenmek', 'Hasta olunca abartmak', 'Kahkahayı bastırmamak']),
    ('cift_aktivitesi', 'Birlikte yapılan en iyi şey?', 'The best thing to do together?', 'romantic', [
         'Uzun kahvaltı', 'Sahil yürüyüşü', 'Film gecesi', 'Dizi maratonu', 'Birlikte yemek yapmak', 'Kutu oyunu', 'Bulmaca çözmek', 'Yapboz',
         'Kamp', 'Piknik', 'Bisiklet turu', 'Doğa yürüyüşü', 'Yol tripi', 'Hafta sonu kaçamağı', 'Müze gezmek', 'Sergi',
         'Konser', 'Tiyatro', 'Stand-up', 'Sinema', 'Festival', 'Dans dersi', 'Seramik atölyesi', 'Resim yapmak',
         'Fotoğraf yürüyüşü', 'Pazara gitmek', 'Yeni bir semt keşfetmek', 'Kahve dükkânı keşfi', 'Tatlıcı turu', 'Sokak lezzetleri turu', 'Şarap tadımı', 'Çay bahçesi',
         'Spor salonu', 'Yoga', 'Koşu', 'Yüzme', 'Kayak', 'Paten', 'Bowling', 'Kaçış oyunu',
         'Karaoke', 'Bilgi yarışması', 'Video oyunu', 'Bitki yetiştirmek', 'Evi yeniden düzenlemek', 'Mobilya boyamak', 'Eski fotoğraflara bakmak', 'Anı kutusu hazırlamak',
         'Gün batımı izlemek', 'Yıldız izlemek', 'Yağmurda yürümek', 'Kar yürüyüşü', 'Tekne turu', 'Feribot gezisi', 'Tren yolculuğu', 'Gönüllülük',
         'Kitap kulübü', 'Dil öğrenmek', 'Podcast dinlemek', 'Uzun sohbet', 'Öğle uykusu', 'Mangal', 'Kahvaltı sofrası kurmak', 'Hiçbir şey yapmamak']),
    ('yakinlasma_ani', 'Yakınlaşmayı en çok artıran an?', 'The moment that brings you closest?', 'flirty', [
         'Uzun bir bakış', 'Fısıltıyla konuşmak', 'Ensesine öpücük', 'Elini beline koymak', 'Yavaş dans', 'Mum ışığı', 'Yağmurlu akşam', 'Şömine başı',
         'Sıcak bir banyo', 'Masaj', 'Battaniye altında film', 'Gece yarısı sohbeti', 'Sabah tembelliği', 'Hafta sonu kaçamağı', 'Otel odası', 'Deniz kenarında gece',
         'Yıldızların altında', 'Arabada şarkı söylemek', 'Mutfakta dans', 'Birlikte duş', 'Saçlarıyla oynamak', 'Kulak memesine öpücük', 'Sarılarak uyumak', 'Kaşıklanmak',
         'Flörtöz bir mesaj', 'Sürpriz bir fotoğraf', 'Şık bir kıyafet', 'Yeni bir parfüm', 'Sevdiği iç çamaşırı', 'Gözlerini kapatıp öpmek', 'Kapıda karşılamak', 'Uzun bir öpücük',
         'Şakayla sataşmak', 'Gıdıklamak', 'Yastık kavgası', 'Elini tutup çekmek', 'Göz kırpmak', 'Gizli bir iltifat', 'Kalabalıkta el sıkmak', 'Masanın altında dokunuş',
         'Romantik müzik', 'Loş ışık', 'Güzel bir koku', 'Yeni çarşaflar', 'Kahvaltıyı yatakta yapmak', 'Pazar sabahı uyanmak', 'Öğle uykusu', 'Tatil sabahı',
         'Uzun ayrılık sonrası kavuşma', 'Barışma anı', 'Kıskançlık sonrası sarılma', 'Kahkaha sonrası öpücük', 'Dans sonrası nefes nefese', 'Spor sonrası', 'Karda yürüyüş', 'Sahilde gün batımı',
         'Onun gülüşü', 'Sesinin tonu', 'Ellerinin sıcaklığı', 'Kokusu', 'İltifat', 'Sürpriz bir dokunuş', 'Kulağa fısıltı', '“Seni özledim” demek']),
]


def esc(s):
    return s.replace("'", "''")


def main():
    seen_ids = set()
    rows = []
    for n, (tid, tr, en, tone, options) in enumerate(TOPICS, 1):
        assert tid not in seen_ids, tid
        seen_ids.add(tid)
        assert len(options) == 64, (tid, len(options))
        assert len(set(o.casefold() for o in options)) == 64, (tid, [o for o in options if options.count(o) > 1])
        title = '{"tr": "%s", "en": "%s"}' % (tr.replace('"', '\\"'), en.replace('"', '\\"'))
        opts = 'array[' + ', '.join("'" + esc(o) + "'" for o in options) + ']::text[]'
        rows.append(f"  ('{tid}', '{esc(title)}'::jsonb, {opts}, '{tone}', {n * 10}, true)")
    sql = ('-- Generated by tool/content/v105_duels.py — do not edit by hand.\n'
           '-- Haftanın Düellosu: 64 options per topic, one topic a week.\nbegin;\n'
           'insert into public.duel_topics (id, title, options, tone, sort_order, is_active) values\n'
           + ',\n'.join(rows) +
           '\non conflict (id) do update set title = excluded.title, options = excluded.options,\n'
           '  tone = excluded.tone, sort_order = excluded.sort_order, is_active = excluded.is_active;\n'
           'commit;\n')
    OUT.write_text(sql)
    print(len(rows), 'topics →', OUT.relative_to(ROOT))


if __name__ == '__main__':
    main()
