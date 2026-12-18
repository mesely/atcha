# Changelog

## Yayında olmayan — Atchapoly yalnızca iki hesapta, depo düzeni (2026-12-18)

### Değişti
- **Atchapoly** artık yalnızca sunucudaki `board_players` listesindeki iki hesaba açık. Diğer çiftlerde Biz'deki satır, davet ve bağlantı görünmez; sunucu da oyun açmayı ve okumayı reddeder.
- Atchapoly'nin içeriği ve görselleri depoda tutulmuyor (`.gitignore`); depo bunlar olmadan da derlenir ve testleri geçer (`test/features/board/sample_content.json`).

### Geliştirme
- Yeni README; görselleri uygulamanın kendi ekranlarından üretilir (`tool/readme`).
- CI: 1.4 ile değişen kurallara göre güncellenen doğrulayıcılar, 1.4 doğrulayıcıları eklendi, artık derlenmeyen `screens_test` analizden çıkarıldı.
- Bilinen sınır: ısınma kartları 45 gün boyunca tekrar etmez; sonrasında en eski kartlar geri gelir.

## 1.4.0+60 — Sesli yolculuklar, yeni ısınmalar, anı serisi (2026-12-07)

### Değişti
- **Yolculuklar:** hepsi artık birlikte, sesli yapılan etkinlikler: taklit, canlandırma, rol değişimi, kadeh konuşması, haber bülteni… Ekipman gerekmez; sonra ikiniz de birbirinizin anlattığı hakkında kısa bir şey yazarsınız, cevaplar yan yana açılır. 162 yolculuk (142 kısa, 20 uzun), her konuda en az dört.
  - Akış: giriş → hazırlık → konuşma sahnesi (sıra değiştirme) → yansıma → yan yana açılış.
  - "Yolculuklara dön" artık Birlikte'deki yolculuklara gider; eski yolculuk sayfaları kaldırıldı.
- **Isınmalar:** açık uçlu kart kalmadı.
  - Merdiven: dört seçeneği basamaklara dizersiniz, sıralamalar yan yana açılır.
  - Fark Ettim: birbirinize 1–5 kalp verirsiniz ("Hilal bu hafta seni ne kadar dinledi?").
  - 323 yeni kart, 87 eski kart yeniden yazıldı, 331 eski kart kaldırıldı.
- **Günün sorusu:** 255 soru, bağ kurmaya odaklı; 104 eski soru kaldırıldı, 51'i yeniden yazıldı.
- **Bugün:** tek ekrana sığıyor. Konu satırı tek satırlık tarif ("Bugünün konusu: Bir gün yapacaklarımız").
- **Geçmiş:** haftada en az bir anı ekleyince süren haftalık seri. Anı ekleme, detay ve düzenleme ekranları yenilendi.
- **Hatıralarımız:** hangi soruyu cevapladığınız ve iki cevap görünüyor.
- **Zaman kapsülü:** ikinizin hazırladığı kapsüller ve açılış tarihleri, açılmadan da listede.

### İçerik kalitesi
- Tüm yeni ve yeniden yazılan kartlar kalibre jüri panelinden geçti; 85'in altındakiler alınmadı. Oyunlar, günün soruları ve yolculuklar arasında aynı soru yok.

### Kaldırıldı
- Atcha+: ödeme ekranı ve tüm Atcha+ girişleri; her şey herkese açık.
- Eski yolculuk listesi (GuidesScreen) ve journey_meta.

## 1.3.0+59 — Sade Bugün, net Keşfet, rozetler (2026-12-07)

### Değişti
- **Bugün:** tek kart, tek akış. Isınma artık bir oyun (Hızlı Tur, Hangi Bayrak, Merdiven, Fark Ettim, Hangimiz Daha), ardından günün sorusu; cevaplar kartın içinde açılır.
  - Yolculuk aynı kartın altında: yalnızca konuşacağınız bir konu, uygulamaya bir şey yazmak gerekmez. İsteğe bağlı; gün onsuz da tamamlanır.
  - Gün tamamlanınca bir kez kutlama çıkar; ısınma ya da oyun sonrası kutlama yok.
- **Keşfet:** Atchapoly Biz'e taşındı. "Sıradaki adım" tek büyük düğme; oyunlar yalnızca adlarıyla, üç tane ve "Tüm oyunlar". Soru/dakika bilgileri kaldırıldı.
- **Biz:** "Bu ay" yalnızca ay sonunda üstte; diğer günlerde yerinde "Bu hafta biz". Konu seviyeleri "Rozetlerimiz" rafında, her konu için bir rozet (oyuna götürmez). Atchapoly satırı burada.
- **Konuş:** sohbet ikonları düzeldi (eksik konu madalyası, yeşil kenarlar); satır önizlemesi "{ad} cevapladı" / "Sen cevapladın".
- **Dil:** 170'i aşkın metin kısaldı ve doğallaştı; "mühürlendi", "acele yok", "bekleniyor", soru/adım/dakika sayıları gibi açıklamalar kaldırıldı.
- **Yüzler:** cevap satırlarında, oyunlarda, yolculuklarda ve Bildirimler'de harf yerine Hilo & Selo avatarları; tek kişilik hesapta aynı yüz iki kez görünmüyor.
- **Cevaplama ve oyunlar:** seçenekler büyümüyor, cevap uzunluğu yıldızı kaldırıldı, çevrimdışı cevap "Bağlantı gelince gönderilir" diyor, oyun sonuçları sayı saymadan konuşuyor ("Çoğunda aynı fikirdeydiniz").
- **Yolculuklar:** boşluklar toparlandı, adımlar kendi adıyla, açılan cevapların altında tepki ve sohbet başlatıcıları; Atcha+ etiketi bölüm başlığında.
- **Konuş:** soru üst çubukta sabit, iki cevap aynı biçimde, saatler ve noktalar her satırda aynı hizada, Kaydedilenler başlıkta.
- **Bildirimler:** Hilal'in hareketleri onun yüzüyle; saatler hizalı, sarı temada kontrast arttı.
- **Biz:** "Bizim için" bölümü (Hatıralar, Kapsül, Takvim, Atchapoly, Atcha+), hafta cümlesi sayısız, ayar simgesi dişli.

### Bildirimler
- Gönderim 26 Ekim'den beri 401 alıyordu (cron sırrı ile fonksiyon sırrı ayrışmıştı); iki taraf yenilendi, Android'de bildirimler yeniden geliyor. Birikmiş eski bildirimler gönderilmeden kapatıldı.
- Bildirim metinleri kısaldı ("Hilal bugünün sorusunu cevapladı." gibi).

### Düzeltildi
- Rozet gölgeleri, iç bükey şekil yüzünden Skia'yı sonsuz döngüye sokuyor ve ekranı donduruyordu; bulanık kopya gölgeye geçildi.
- Geri açılan taslakta yazı seçme tutamacı görünüyordu.

### Kaldırıldı
- Eski Bugün parçaları (satırlar, ray, kapanış kâğıdı, ayrı yolculuk kartı, davet kartı), seviye atlama kutlaması, Keşfet zaman çipleri, kullanılmayan Keşfet kartları (hub_cards), cevap uzunluğu ölçeri ve her dilde ~330 kullanılmayan metin.

### Veritabanı
- `20261207000200_v130_no_minutes`: "Bir dakikalık randevu" → "Kısacık bir randevu"; yolculuk alt başlıklarından "Beş günde", ilk adım notundan "iki dakika" kalktı.
- `20261207000100_v130_today_talk`: tam gün yalnızca ısınma + soru ile sayılır; yolculuk günün konusundan farklı bir başlık seçer; Konuş geçmişi son mesaja göre sıralanır.

## 1.2.0+58 — Atchapoly tek ya da iki telefonda (2026-11-11)

### Değişti
- **Tek telefon:** Oyunu açan telefon iki koltuğu da oynar; ekranda iki partnerin adları ve fotoğrafları görünür. Lobide "Bu telefonda başla" ile oyun hemen başlar, zar her zaman sırası gelen kişi için atılır.
- **İki telefon:** Partner aynı oyunu kendi telefonunda açıp "Kendi telefonumdan katıl" derse, lobide ya da oyunun ortasında, oyun iki telefona geçer. Bundan sonra her telefon yalnızca kendi koltuğunu oynar. Katılmazsa oyun tek telefonda sürer.
- **Yakınlık paketi gerekmiyor:** Atchapoly bağlı her çift için Keşfet'te açık; karta dokununca oyun açılır.

### Veritabanı
- `20261111000600_v120_board_local`:
  - `board_games.local` sütunu eklendi.
  - Oyunu açan, katılım olana kadar iki koltukta da oynayabilir.
  - Yeni `board_join` fonksiyonu eklendi.
  - Oyunu açmak için yakın içerik izni artık aranmıyor.

## 1.2.0+57 — Atchapoly (2026-11-11)

### Değişti
- Oyunun adı **Atchapoly** (Ateş Yolu yerine): Keşfet kartı, oyun başlığı, tahtanın ortası ve davet bildirimi.
- "İki yeni seçenek" kaldırıldı: karede çıkan iki seçenekten biri seçilir ya da Pas denir.
- **Keşfet:** Atchapoly kartı her zaman görünür.
  - İkiniz de Yakınlık paketini (18+) açtıysanız oyunu açar.
  - Değilse eksik tarafı söyler ("Senin tarafın açık; Hilal da açınca başlar" ya da "ikinizde de açık olunca başlar") ve dokununca açıklama ile "Ayarlara git" gelir.

### Kaldırıldı
- Test modu (iki koltuk tek telefonda) uygulamadan kaldırıldı; oyun yalnızca iki telefonla, gerçek oyun olarak oynanır.

## 1.2.0+56 — Ateş Yolu: klasik tahta, iki seçenek, pozisyon görselleri (2026-11-11)

### Değişti
- **Tahta**
  - Klasik çevre düzeni: 40 kare kare biçimli bir tahtanın kenarlarında, köşeler büyük (Başla sağ altta, Kafes sol altta, Mola sol üstte, Kafese sağ üstte). Tahta ekran genişliğine sığar.
  - Her karenin ortaya bakan bir renk bandı, dolu bir ikonu ve ne olduğunu söyleyen bir kelimesi var (ATEŞ, SORU, CESARET, POZ, GÖREV, İLERİ 2, GERİ 2, TEKRAR, DEĞİŞ).
  - Ortada oyunun adı ve dört deste kapalı duruyor; zar ortada atılıyor.
  - Taşlar artık basık görünmüyor: profil fotoğrafı yuvarlak ve oranı korunarak çiziliyor (zıplama sonrası kalan sıkıştırma kaldırıldı).
- **İki seçenek:** Soru soran her karede iki seçenek çıkar, biri seçilip yapılır:
  - Ateş ve Soru karelerinde iki ayrı kart;
  - Cesaret karelerinde cesaret ya da içkisiz hâli (istenirse yerine yudum);
  - Görev karelerinde karenin görevi ya da bir Ateş kartı;
  - Yakın Poz karelerinde iki pozisyon görseli, yazısız.
  - Seçilen seçeneğin puanı yazılır. Bir kez "İki yeni seçenek" istenebilir, Pas her zaman var. Sürpriz kart ve kart çevirme kaldırıldı.
- **Yakın Poz:** 421 pozisyon çizimi (yalnızca özel derleme), yazısız.
- **Metinler:** "alev" yerine "puan". Açılış ekranı ve kurallar kısaldı, deste açıklaması kaldırıldı. Test modunda "Oyuncu A/B" yerine iki partnerin adları ve fotoğrafları kullanılıyor.

### Veritabanı
- `20261111000400_v120_board_cards`: kartlar, 421 görsel pozisyon kartıyla (`tool/v120/board/build_board.py`).
- `20261111000500_v120_board_choice`: iki seçenekli kare olayı (`board_options`), `pick0` / `pick1`, iki yeni seçenek.

## 1.2.0+55 — Ateş Yolu yeniden tasarım (2026-11-11)

### Değişti
- **Tahta**
  - 40 kare artık ekrana sığan, kıvrılan bir yol üzerinde (5 sütun × 8 sıra). Tahtayı kaydırmak ya da yakınlaştırmak gerekmez.
  - Karelerin üzerinde metin yok, yalnızca numara ve tür ikonu var. Bir kareye dokununca kare kart olarak açılır.
  - Renkler karenin türünü gösterir:
    - Her destenin kendi rengi var ve deste kareleri küçük kartlar olarak çizilir (Ateş mercan, Soru lavanta, Cesaret çini mavisi, Yakın Poz gül).
    - Görev kareleri fildişi, hareket kareleri adaçayı yeşili.
    - Köşeler renklidir: Başlangıç altın, Kafes kırmızı, mola köşesi kraft.
  - Noktalı bir çizgi yolu ve Başlangıç'a dönüşü gösterir.
  - Taşlar kareden kareye zıplayarak ilerler; sırası gelenin taşı büyür ve altın bir halkayla çevrilir.
- **Kartlar**
  - Kart, tahtanın üstünde bir tepside açılır. "Tahtaya bak" ile kenara alınıp "Kartı aç" ile yeniden açılabilir; çevrilmiş kart açık kalır.
  - Deste kartları kapalı gelir: önce destenin kendi sırtı görünür, "Kartı çevir" ile kart açılır.
  - Kartın yüzü düzenlendi: üstte destenin renginde bir bant, sonra kartın adı, metni ve süresi; Cesaret kartlarında içkisiz alternatif ayrı bir kutuda.
  - Seçenekler önem sırasına göre dizildi: önce Yaptık, sonra Alternatif ya da yudum, en altta Sürpriz kart, Başka kart ve Pas.
- **Sürpriz kart (yeni):** Görev karelerinde kare görevinin yerine bir kez kapalı bir Ateş kartı çekilebilir (`20261111000300_v120_board_surprise`).
- **Animasyon**
  - Zar önce hafifçe çöker, sonra fırlar, döner ve her düşüşte sekerek durur.
  - Sıra geçince "Sıra sende" ya da "Sıra Hilal için" diye kısa bir şerit çıkar.
  - Oyun bitince kutlama gösterilir.
  - Hareketi azaltma ayarı açıksa animasyonlar oynatılmaz.
- **Görsel:**
  - Kart sırtı, deste kareleri, yol çizgisi ve zar kodla çizildi.
  - Atcha'nın kâğıt dokusu ve Hilo & Selo sahnesi kullanıldı.
  - Açılış ekranında destelerin anlamını gösteren bir açıklama var.

### Bilinen
- Yakın Poz kartlarında görsel yok. Pozisyonlar özgün; masaüstündeki PDF, isimsiz ve filigranlı üçüncü taraf çizimler içerdiği için kullanılmadı.

## 1.2.0+54 — Ateş Yolu (2026-11-11)

### Eklendi
- **Ateş Yolu:** iki partner için, yalnızca yetişkinlere yönelik özgün bir masa oyunu. Keşfet'te yalnızca ikisi de yakın içeriği açmış çiftlere görünür.
  - **Tahta:** 40 kare. Kafes, Tekrar at, Yer değiştir, İleri ve Geri kareleri var.
  - **Desteler:** Ateş (48), Soru (40), Cesaret (40, her birinde içkisiz bir alternatif), Yakın Poz (24) ve Final (8).
  - **Oynanış:** Kısa, orta ya da uzun bir hedef seçilir; Pas her an mümkündür ve bir kez "Başka kart" çekilebilir.
  - **Sunucu:** Zar, hamle, kare olayı, kart, puan ve oyunun sonu sunucuda belirlenir. Her istek kimlikli ve idempotenttir; sıra sahibi denetlenir, satır kilitlenir, desteler her oyunda karılır ve tekrar etmez, bir gündür dokunulmayan oyunlar kapanır.
  - **Canlı oyun ve görsel:** İki telefon Realtime ile birlikte oynar. Zar animasyonu sunucunun sonucunu gösterir. Taş kare kare ilerler ve kamera onu izler. Kartlar dönerek açılır, sıra geçişi ve final de animasyonludur. Tahta yakınlaştırılıp kaydırılabilir.
  - **Davet:** Uygulama içinde bekleme odası, "Hazırım" ve davet var.
  - **Test modu:** Yalnızca sunucuda tanımlı test hesabı için. İki koltuk tek telefonda oynanır; oyunun mantığı normal oyunla aynıdır.

### Veritabanı
- `20261111000100_v120_board`: oyun motoru, RLS ve test modu izin listesi.
- `20261111000200_v120_board_content`: kare ve kart kimlikleri (`tool/v120/board/build_board.py` ile üretilir).

## 1.2.0+53 — Neşter IV (2026-11-11)

Ayrıntılar: [docs/release-1.2/ATCHA_1.2_NESTER_4.md](docs/release-1.2/ATCHA_1.2_NESTER_4.md).

### Eklendi
- **Bugün:** her gün tek konu ve konu içinde tek ip; üçüncü adım olarak tek soruluk **yolculuk adımı**.
- **Haftanın Quizi:**
  - 16 seçenekli, canlı oynanan eleme turnuvası;
  - seçilen kartta oyuncunun yüzü belirir;
  - davet, bekleme odası, hızlı tepkiler ve yazı tura var;
  - Keşfet'in en üstünde durur, hafta sonu Bugün'de bir satır olarak görünür.
- **Zaman kapsülü:**
  - konu çipleri, "Kendi konum" ve 27 konu (döneme göre olanlar dahil);
  - öneri kartı quizden, Keşfet oyunlarından ve yolculuklardan sonra çıkar (quiz dışında haftada en fazla bir kez).
- **Ayarlar:** "Sahnelerde Hilo & Selo" kapatılabilir; kapalıyken kâğıt nesneler görünür.
- **CI/CD:**
  - CI'a v120 doğrulamaları ve içerik kuralları denetimi eklendi;
  - elle başlatılan, `production` ortamının onayına bağlı `cd.yml` eklendi.

### Değişti
- Yazarken yıldız çubuğu iki kat hızlı dolar (15 / 45 / 90 karakter).
- Konu döngüsü:
  - gündelik konu 8 gün bekler, sıra karışıktır;
  - yakınlık konuları haftada en fazla 2 akşam gelir;
  - uzak mesafe konusu 5 günde bir gelir;
  - yazılı ısınma haftada en fazla 2 kez gelir, hafta sonu hiç gelmez.
- Romantik herkese açık. Bugün bütün konularıyla ücretsiz.
- Bekleme ekranında sıradaki adım butonu ilk ekranda görünür. Açılan cevapların altında "Sırada: yolculuktan bir adım" butonu vardır.

### Kaldırıldı
- Bugün'deki "Bu akşam birlikte" kartı.
- Haftanın Sıralama Oyunu ve bütün film/dizi listeleri.

### Veritabanı
- `20261110000100_v120_nester4`: konu, ip, yolculuk ve quiz mantığı.
- `20261110000200_v120_n4_bank`: soru bankası.
- `20261110000300_v120_n4_content`: quiz setleri ve yolculuk adımları.
