# Atcha HS 1.0.9 (33) — geçiş 3: nötr ışık, tek görsel aile, Geçmiş, içerik, ilk yükleme (25 Ekim 2026)

- Alt bar lambası artık düz cam (koyuda beyaz, açıkta siyah); tüm altın çerçeveler ivory→pembe/beyaz→gül; "Bugünün sohbeti"
  sarısı gitti. Konuş/Bugün/Keşfet'te hazır "obje" ikonlar yerine Gemini cam görselleri.
- Geçmiş, Paired timeline gibi: kenardan kenara 2 sütun foto ızgarası, gün/ay plakası + beyaz başlık, yıl başlığı, üstte fikir kartı.
- İçerik: üretimde 10'dan az soruluk 38 paket/oyun kombinasyonu → 0 (114 yeni soru, 7 dil), `20261026005800_v109_content` PGlite
  sonra üretime uygulandı (2.147 aktif soru).
- İlk yükleme: avatarlar yol anahtarlı disk önbelleğinde, oturum bilinir bilinmez yüklenmeye başlar, baş harf üzerine solarak gelir.
- UI/UX 76 (75,8), genel 75, ürün 74, sanatsallık 86. Ölçüm cihazda yapılmadı.
- Teslim: `~/Desktop/son/Atcha-HS-1.0.9.apk` 69,9 MB (arm64+arm; build_clients.sh artık x86_64'ü eklemiyor; imza aa81e6a0…6921);
  iPhone 12'ye üstüne kuruldu (1.0.9/33), açılış doğrulanamadı: telefon kilitliydi.

# Atcha HS 1.0.9 (33) — sanatsal geçiş 2: hareket, serif, sedef (25 Ekim 2026)

- İnci küçüldü (36 pt) + sedef; duvarda pencere panoları; alt barın lambası sıvı gibi uzayarak kayar, parmakla
  kaydırarak sekme seçilir; ortaya çıkışta mum ışığı parlaması; selamlama ve günün sorusu Fraunces; odak kartında ince altın
  ikinci çizgi. Hız: bulanıklık σ20, lamba/inci kendi repaint sınırında, Konuş 10→40 sn ve Bugün 30→60 sn yoklama (canlı
  darbe zaten var). UI/UX 75, Sanatsallık 86 (100 hedeflendi, ulaşılmadı).
- **Teslim:** Android `~/Desktop/son/Atcha-HS-1.0.9.apk` (1.0.9/33, app.atcha.atcha, imza aa81e6a0…6921, debuggable değil, dev işareti yok,
  95,9 MB: arm64+arm+x86_64). iPhone 12'ye (00008101…001E) mevcut uygulamanın üstüne kuruldu (cihaz kaydı 1.0.9/33, imza geçti);
  açılış doğrulanamadı: telefon kilitliydi. Disk dolduğu için yalnız yeniden üretilebilir derleme önbellekleri silindi.
  Android telefon USB/adb'de bağlı değildi: APK elle kurulacak. Hız ölçümü (TTFF) cihazda yapılamadı.
- Web arama/fetch bu oturumda çalışmadı; Apple Materials ve Flutter shader dokümanı tarayıcıdan okundu.

# Atcha HS 1.0.9 (33) — sanatsal geçiş: Vermeer ışığı (25 Ekim 2026)

- **İstek:** ruh hâli küreleri ve alt bar sadeydi; cam tema tonunda olsun; barok/rönesans/modern, Vermeer gibi.
- **Yapılan:** Günün hâli artık **tek bir inci**, bir tel üzerinde (sürükle ya da tele dokun); pigment paleti
  (`AtchaPigments`); inciyi pencere yansıması, sıcak sıçrama ışığı, soğuk gölge ve seçilince altın halka boyar. Alt bar yüzen,
  altın kenarlı cam kapsül + seçili sekmede küçük "lamba". Tek ışık kaynağı: arka planda pencere ışığı + soğuk gölge, kartlarda
  ışıklı kenar (`LitEdgePainter`); günün kapanışı altın çerçevede, başlıklar Fraunces.
- **Yeni kriter:** "Sanatsallık" (ışık, malzeme, palet, kompozisyon, işçilik, figürasyon), orijinal puandan ayrı raporlanır:
  Paired 70, Atcha 84. UI/UX 75 (Paired 74); hedef 76'ya hâlâ ulaşılmadı.
- **Doğrulama:** analyze temiz; tüm goldenlar bilerek güncellendi (arka plan değişti); cihaz/simülatör yok.

# Atcha HS 1.0.9 (33) — cila turu: görünürlük, sıcaklık, kontrast, ritim (25 Ekim 2026)

- **Neden Paired hâlâ daha bitmiş görünüyordu:** küçük sekme başlıkları, yüzeylerde zayıf kontrast, Bugün'ün üstünde 4 ince satır,
  satırların birbirine benzemesi, insan imgesi yokluğu, dönüş nedeni (ritim yalnız Biz'de). Hepsi ayrı ayrı ele alındı
  (`ATCHA_V1.0.9_RESCORE.md`, "Polish pass").
- **Yapılan:** `pageTitle` 30/36 w700; kart/chip/satır kontrastı; ruh hâli tek cam hap + dokunuşta pop; kapanış kartı
  (iki cam figür + mum, Birlikte ritim, "yarın yeni soru"); Bugün'de sakin ritim altlığı (ilk boyamadan sonra); Konuş'ta
  okunmamış/sıra sende satırları gül tonlu; Keşfet "Birlikte vaktiniz varsa" bandı güçlendi; ortaya çıkış 1 sn kademeli
  (sen → partner → not/tepkiler), iki haptik; not cevabın altında; partner girince hafif haptik.
- **Görsel:** Gemini ile üçüncü çift: `together_figures` (iki tema); `tonight` ve `time_together` önceki turdan.
- **Puan:** UI/UX 75 (Paired 74), ilkeler 76, ürün 73, genel 74 (Paired 73). Hedef 76'ya ulaşılmadı: renk/kontrast, görsel,
  alışkanlık kancası ve tutarlılık engelleri dosyada.
- **Doğrulama:** analyze temiz; tam paket 1.256 geçti (v108 yıl-paylaşımı bu kez geçti: tarihe bağlı olabilir). Cihaz/simülatör yok.

# Atcha HS 1.0.9 (33) — konuşma çekirdeği: Günün hâli, Şu an buradayız, cevap notu, Bu akşam konuşalım (25 Ekim 2026)

- **Denetim:** Paired ile karşılaştırma `docs/release-1.0.9/ATCHA_V1.0.9_COMPETITIVE_AUDIT.md`; uygulanmış sürümün yeniden
  puanı `ATCHA_V1.0.9_RESCORE.md` (Paired 73 · Atcha 66 → **72**: UI/UX 72, ilkeler 75, ürün 72). Kanıt tarafı: gerçek
  cihazda 14 günlük ölçüm henüz yok.
- **Çekirdek döngü:** Bugün tek odak kağıt + iki yüz (check/kesik halka/parıltı); Günün hâli (5 durum, tek dokunuş, isteğe bağlı,
  gece yarısı biter); Realtime Presence (kaydedilmez, son görülme yok, "Buradayken göster" kapatılabilir); Birlikte açın;
  seçmeli cevaplara **mühürlü not** (açılana kadar RLS/JSON/push'ta yok); **Bu akşam konuşalım** (en çok 3, yalnız açılmışlar);
  Konuş satırları (yüzler, son söz, okunmamış) ve "Bu akşam / Sıra sende" pinleri; Keşfet katmanlandı; Layer 3 yalnız gün
  bitince önerilir. Geçmiş **ayrı sekme** kaldı (Biz'e birleştirilmedi). Günün karesi ve Küçük jest yapılmadı (1.1).
- **Bildirim bütçesi (sunucu):** sessiz türler yalnız gelen kutusu, uygulamadayken push yok, tur/sonuç paketlenir, günde 3
  orta/düşük, hatırlatıcı kişinin cevap saatine uyar. iOS ücretli hesap olmadan: Realtime, açılışta yenileme, rozet, yerel hatırlatıcı.
- **Görsel:** iki yeni Gemini görseli (ay + mum → Bu akşam; kum saati + anahtar → Birlikte vaktiniz varsa), iki temada.
- **Üretim:** `20261025005700_v109_core` önce PGlite, sonra salt-okunur uyumluluk kontrolü (outbox türleri/durumları, analytics
  adları), sonra üretime uygulandı; eklemeli, mevcut satırlara dokunmadı. `push-dispatch` yeniden yayınlandı.
- **Doğrulama:** `flutter analyze` temiz; tam paket 1.244 geçti; yalnız `v108_test` yıl-paylaşımı 2 durumu kalır (1.0.9 öncesi
  commit'te de başarısız: mevcut hata). Deno 99, PGlite v105/v108/v109 geçti. APK/IPA bu turda alınmadı.

# Atcha HS 1.0.8 (32) — tekrarsız sorular, haftanın oyunu, Zaman kapsülü, Bizim yılımız, Play hazırlığı (14 Ekim 2026)

- **Tekrar eden sorular:** kök neden küçük paketlerin (flörtöz 10–15 soru) tekrar tekrar seçilmesi ve geçmişin çiftle
  sınırlı kalması (yeni çiftte kişi baştan başlıyordu). Çözüm: kişi geçmişi dahil `seen_questions`, tüm seçiciler
  "hiç kullanılmamış → en az → en eski". 60 günlük simülasyonda 675 sorudan **273 tekrar → 0**.
- **İçerik:** denetim (1.760 satır) sonrası 3 yinelenen kapatıldı, İngilizce boşlukları dolduruldu; **276 yeni soru**
  7 dilde (Kaç Kalp 59, Tahmin 44, Sırala 42, Ne yapardın 40, Hangimiz daha 34, …); **Yakınlık paketi** (58 soru,
  iki tarafın açık rızası, kendi görseli). Aynı soru iki oyunda yok (`build_content.py --dups`).
- **Düello:** 24 konu, 9'u Wikidata/Netflix açık verisinden (kaynak satırı sonuçta); haftanın oyunu Düello → Tahmin →
  Açık Artırma (10 ilişkisel liste); **Bizim yılımız** (20 Ara–15 Oca), **Zaman kapsülü** (kilit sunucuda); hepsi
  Gemini görselli, iki temada. Atcha+ sayfası yeniden (artı satırları + ücretsiz kart).
- **Üretim:** 8 migration önce PGlite, sonra geri alınan kuru çalıştırma, sonra üretime uygulandı; cevaplar/kimlikler
  aynı, bizim çiftin manuel premium satırı duruyor (`couple_is_premium` = true, başta ve sonda). `push-dispatch` yeniden
  yayınlandı (kapsül bildirimi).
- **Performans:** emülatörde (gerçek cihaz yok) soğuk açılış 2,2–2,9 sn / Bugün içeriği ≈5,4 sn; açılışta fazladan 4
  istek kaldırıldı (`my_entitlement` oturum yenilemesinde, `weekly_overview` ilk 8 sn); iki regresyon testi. Konuşma
  geçmişi per-satır yardımcılar yüzünden; tek taramaya indirme fark etmedi, gönderilmedi. Kaydırma ölçülemedi.
  Ayrıntı `docs/release-1.0.8/PERFORMANCE.md`. Disk dolduğu için "sonra" ölçümü emülatörde alınamadı.
- **Cila:** Bugün özet satırı boşsa yedek ("Bugünün listesi burada."), yuvarlak kart ikinci satırı; Biz "…tarihinden beri";
  FR "Langue du système"; Bugün için `ReservedText` benzeri dil-paritesi testi (kartlar dilde en çok bir satır uzar).
- **Docker:** yerel stack artık açılıyor (`v105_content` sırası onarıldı; Auth, OTP, Storage doğrulandı).
- **Play hazırlığı:** hukuki site 7 dilde (`site/`, Crashlytics satırı eklendi), assetlinks, mağaza metinleri/grafikleri,
  `docs/release-1.0.8/` içinde PLAY_CONSOLE_STEPS, DATA_SAFETY, CONTENT_RATING (18+), REVIEW_ACCESS, SUBSCRIPTION_AUDIT,
  CONTENT_REPORT, PERFORMANCE, SCREENSHOTS. `review-login` fonksiyonu yazıldı ama **yayınlanmadı** (sırlar Selman'da).
- **Doğrulama:** `flutter analyze` temiz; tam paket **1.235 geçti**; deno 99; PGlite zinciri geçti.
- **Android:** `~/Desktop/son/Atcha-HS-1.0.8.apk` 69,2 MB (1.0.8/32, app.atcha.atcha, imza aa81e6a0…6921, debuggable
  değil, dev işareti yok, production ref var). 1.0.7(31) → `Atcha-eski-apklar/Atcha-HS-1.0.7-build31.apk`. **AAB alınmadı**
  (istek üzerine sona bırakıldı). **iPhone:** Release 1.0.8 (32) derlendi, mevcut uygulamanın üstüne kuruldu, açıldı.
- **Git:** `claude/atcha-1.0.3` dalındaki 23 yerel commit yanlışlıkla 130 MB'lık `assets/models/weekly_bert` (rafta BERT)
  içeriyordu; itme zaman aşımına uğradı. Geçmiş yeniden yazılmadı: commit'ler temiz yeni dala (`claude/atcha-1.0.8`,
  model hariç) aktarılıp itildi.

---

# Atcha HS 1.0.7 (31) — widget'lar telefonda çizilmiyordu: düzeltildi (14 Ekim 2026)

- **Kök neden (emülatörde gerçek senkronla yeniden üretildi):** çizim "son değişiklikten 2 sn sonra" kuruluydu;
  hata veren bir sağlayıcı (ör. erişilemeyen gelen kutusu) Riverpod'un otomatik yeniden denemesiyle sık sık durum
  değiştirince zamanlayıcı sürekli sıfırlanıyor, resimler hiç çizilmiyordu → widget'lar metin yedeğinde kalıyordu.
  Şimdi bekleyen çizim iptal edilmiyor (en geç birkaç saniyede bir çizim, son veriyle).
- **Tarih:** renderer Material yerelleştirmesini kendisi yüklüyor (hafta kartındaki tarih hatası; ek boyut yok).
- **Hata izolasyonu:** her widget türü ayrı korunuyor.
- **Doğrulama:** emülatörde (API 35) uygulamanın gerçek widget senkronu sahte verilerle çalıştı: 8. sn'de çizim başladı,
  hafta widget'ının 5 boyutu yazıldı; native widget yazılan resmi ana ekranda gösterdi (ayrı yoklama).
- **Not:** yerel Docker stack `v105_content` migration'ında (content_packs sırası) açılmıyor — havuza.
  Mac diski çok doluydu (~0,8 GB boş); yeniden üretilebilir derleme/test önbellekleri silindi.
- **Android:** `~/Desktop/son/Atcha-HS-1.0.7.apk` 1.0.7/31; 30 → `Atcha-eski-apklar/…-build30.apk`.

---

# Atcha HS 1.0.7 (30) — widget boyutları, Anılar widget'ı, temalı splash, hızlı açılış (13 Ekim 2026)

- **Yavaşlık:** 29'da widget resimleri uygulama açılırken ve her veri değişiminde ana iş parçacığında çiziliyordu.
  Artık: açılıştan 8 sn önce hiç çizim yok; yalnız ana ekranda olan widget türleri; yalnız gösterdiği şey değiştiyse
  (tür başına imza tercihlerde saklı) — normal açılış hiçbir şey çizmez. Anılar yalnız Anılar widget'ı varsa yüklenir.
  Paylaşılan metin yükseklikleri önbellekte. Emülatörde soğuk açılış 28 ile aynı aralıkta (3,3–5,5 sn).
- **Bu hafta biz:** 4x2, 2x2, 4x1, 2x1, 1x2 yüzleri; Android hücreye göre seçiyor (1x1'e kadar küçülür). Kart görselin
  tonunda (bordo: koyu şarap, güneş: krem), geçiş yumuşak. Uygulamadaki Biz kartı değişmedi (kâğıt).
- **Bugün:** kapanış kartında "Daha fazla oyun için Keşfet'e göz atın" tam; görseli ikinizi anlatan connectedMoment.
- **Anılar widget'ı:** 1x1/2x2 fotoğraf; 4x2 fotoğraf + başlık + yer + gün; 5 dakikada bir sıradaki (gün içinde karışık,
  tekrarsız); dokununca o anı açılır; son 6 fotoğraflı anı. Seçici adı/açıklaması 7 dilde.
- **Splash temayı izliyor:** Android 13+ sonraki açılışın splash'ini BORDO/GÜNEŞ'e ayarlıyor; tüm sürümlerde ilk
  Flutter karesine kadar zemin tema renginde. (Tema değişince bir sonraki açılışta görünür.)
- **iOS hazır:** `ios/AtchaWidget` tek paket, üç widget (Bugün, Bu hafta biz, Anılar), aynı resimleri App Group'tan
  okur; iOS 17 SDK'da tip denetimi geçti. Hesap gelince yalnız `tool/ios/enable_paid_account.md` adımları.
- **Test:** widget galerisi golden (iki tema, tüm yüzler), gerçek ekran dışı render testi; 283 geçti; analyze temiz.
  Emülatörde (API 35) kuruldu, iki kez açıldı, çökme yok.
- **Android:** `~/Desktop/son/Atcha-HS-1.0.7.apk` 1.0.7/30, aynı sertifika, debuggable değil, dev işareti yok, production
  ref var. 29 → `Atcha-eski-apklar/…-build29.apk`. AAB alınmadı.

---

# Atcha HS 1.0.7 (29) — Android widget'ları uygulamanın kendi tasarımıyla (13 Ekim 2026)

- **Bu hafta biz widget'ı (4x2):** Biz'deki kartın birebir aynısı (`WeeklyCardFace`); sağ üstte iki fotoğraf + gün
  sayısı. Veriler Biz ile aynı kaynaktan: `usCoupleClockProvider`, avatar provider'ları, haftalık özet.
- **Bugün widget'ı (4x2):** cevaplamadığın soru/quiz/oyun için birer kart, Bugün'deki renk ve konu görseliyle;
  Android 20 dakikada bir, gün içinde karışık ama tekrarsız sırayla değiştiriyor (inexact alarm, son widget kalkınca
  duruyor). Hepsi bitince kapanış kartı. Bordo/güneş uygulamanın temasını izliyor.
- **Nasıl çiziliyor:** Flutter ekran dışında çiziyor (önce görseller önbellekte ısıtılıyor, sonra temiz ağaç tek
  karede yakalanıyor), PNG native widget'ta gösteriliyor. Yalnız ana ekranda widget varken; uygulama öne gelince de.
  İlk resimden önce eski metin düzeni yedek. Ekran okuyucu metni ayrıca yazılıyor.
- **Yeni "Bu hafta biz" görseli (Gemini):** iki cam küre + haftanın yedi boncuğu, bordo ve güneş, 1024×434
  (12 + 9,5 KB WebP); Biz kartı, hafta sayfası ve widget'ta. Kaynaklar `art_sources/weekly_us`. Eski weekly_moment silindi.
- **Test:** widget yüzleri golden (iki tema) + gerçek ekran dışı render testi (görseller dahil); Biz/Bugün/ayarlar
  248 geçti; analyze temiz.
- **Android:** `~/Desktop/son/Atcha-HS-1.0.7.apk` 1.0.7/29, 67,39 MB, aynı sertifika, debuggable değil, dev işareti
  yok, production ref var. AAB bu sürümde alınmadı (mağaza öncesi). 28 → `Atcha-eski-apklar/…-build28.{apk,aab}`.
- **Bilinen:** widget'ı ekledikten sonra uygulamayı bir kez açmak gerekir (resimleri uygulama çiziyor). iOS widget
  ücretli Apple hesabı bekliyor; iPhone bu build'e güncellenmedi.

---

# Atcha HS 1.0.7 (28) — Biz ilk ekran: takvim net görünür, her telefonda tek geometri (13 Ekim 2026)

- Takvim kartı ile alt menü arasında 32 pt boşluk; "Yaklaşan" hâlâ ilk ekranın altında.
- Orantılı küçültme: yüzler 48, gün sayısı 52, kart başlığı title3, görsel ekran yüksekliğinin %15'i (96–136),
  kutucuk rakamları title2, ikonlar 16.
- Global çözüm: ayrılan metin alanları 7 dilin en uzun çevirisine göre ölçülüyor (`everyAtchaL10n`) → küçük telefonda
  DE/PT-BR farkı kalktı; referans (393×852) ve küçük (360×690) telefonda 7 dil birebir aynı.
- Ölçüm: referans kart 284→650, takvim 658→722, alt menü 754. Küçük: takvim 527→591, menü 610.
- Test: `biz_layout_parity_test` (küçük telefonda da 7 dil eşit + takvim–menü boşluğu ≥ 24), Biz/Bugün 186 geçti,
  analyze temiz.
- Android `~/Desktop/son/Atcha-HS-1.0.7.{apk,aab}` 1.0.7/28 (67,27 / 67,57 MB), aynı sertifika, debuggable değil, dev
  işareti yok, production ref var; 27 → `Atcha-eski-apklar/…-build27`. iPhone: 1.0.7 (28) kuruldu, açıldı, çalışıyor.
- Havuza ek: kart ile başlık arasındaki boşluk büyük telefonlarda geniş; isteğe göre görsel orada büyüyebilir.

---

# Atcha HS 1.0.7 (27) — Biz: her dilde aynı geometri (13 Ekim 2026)

**Kök nedenler (kodda doğrulandı, ölçüldü):**
- Haftalık 3 kutucuk `Wrap` içinde, yükseklik metinden geliyordu: "Shared answers" 2 satır, "Ortak cevap" 1 satır →
  İngilizce kutucuk ve kart 14 pt uzun, kutucuklar eşit değil.
- Üst blok `minHeight` + `spaceBetween`: kart ilk ekranın altına yaslı; kart uzayınca **üstü** (başlık, tarih, görsel)
  yukarı kayıyordu. Referans iPhone: TR kart 336→734 (398), EN 322→734 (412).
- Ritim cümlesi noktaların yanında, satır sayısı dile göre değişiyordu (rezerv yoktu).
- "Selman & Hilal" iki kez: sayfa başlığı + avatar satırı.

**Yapılan:**
- `ReservedText` (design system, `lib/design/text_metrics.dart`): satırlar zorunlu strut'la, kardeşler için ölçülen ortak
  yükseklik. Kutucuklar eşit genişlikte `Row`; etiket bloğu üçü için bir kez ölçülür (en az 2 satır, gerçekten gerekirse
  daha fazla — üçü birlikte büyür). Rakamlar tabular. 2x yazıda kutucuklar alt alta tam satır.
- Ritim cümlesi her dilde 2 satırlık yer tutar.
- Başlık: isimler yalnız sayfa başlığında; 56 pt yüzler solda, serif sayı sağ kenara yaslı. Çift adı (nickname) başlığı
  aldıysa isimler yüzlerin yanında geri gelir. Sayı ekran okuyucuda okunuyor.
- Ölçüm (393×852, uygulama içi alt boşluk 98): 7 dilin hepsi **aynı** — kart 262→670 (408), görsel 336→496,
  kutucuklar 102/102/102, takvim 678. Küçük telefon (360): TR/EN/UK/FR/ES aynı; DE ve PT-BR'de ritim cümlesi 3 satır →
  kart yalnız aşağı doğru +16 pt (üstü ve görseli aynı yerde).
- Test: `test/features/us/biz_layout_parity_test.dart` (7 dil × referans, küçük telefon, 2x yazı, yapay 3 satırlık
  etiket, isim tekrarı yok). Biz ve haftalık golden'ları yenilendi ve göz ile kontrol edildi.

**Doğrulama:** `flutter analyze` temiz; tam paket **1.214 geçti / 0 kırmızı**.
**Android:** `~/Desktop/son/Atcha-HS-1.0.7.apk` 67,27 MB (26'ya göre +16 KB), `.aab` 67,57 MB; app.atcha.atcha 1.0.7/27,
arm/arm64, sertifika aa81e6a0…6921, debuggable değil, dev işareti yok, production ref gömülü, Kiril Inter içinde.
26 → `~/Desktop/Atcha-eski-apklar/Atcha-HS-1.0.7-build26.{apk,aab}`. Android telefon bağlı değildi.
**iPhone:** Release 1.0.7 (27) derlendi (ios-usb.xcconfig, -jobs 1), imza geçti, production ref var, dev işareti yok;
mevcut uygulamanın üstüne kuruldu, cihaz kaydı 1.0.7/27, açıldı ve çalışmaya devam ediyor.

## Sonraki sürümler için havuz (sıra/sürüm kararı yok — buradan seçilir, eklenir, çıkarılır)

- Küçük telefonda DE/PT-BR ritim cümlesi 3 satır: daha kısa doğal bir varyant ya da dar ekranda cümle noktaların altına.
- Aynı dil-paritesi testi Keşfet ve oyun sonuç ekranlarına (Bugün 1.0.8'de eklendi).
- Ukraynaca "sistem dili" karşılığı gözden geçirilebilir.
- Bugün görsellerinin 2. ve 3. görünümü için özel 3B nesneler (şu an mevcut cam nesne kütüphanesinden).
- Ukraynaca için Kiril içeren serif başlık fontu (alt küme, boyut bütçesiyle).
- Android cihazda giriş sonrası 7 dil turu + widget'ın ana ekrana eklenmesi.
- Gerçek Android cihazda 1.0.8 performans ölçümü (soğuk açılış, Bugün, kaydırma, widget); `discussion_history` için etkinlik satırında son olay sütunu (şema değişikliği).
- 1.0.8 AAB (Play yüklemesi için), `review-login` yayını + iki demo hesap (docs/release-1.0.8/REVIEW_ACCESS.md), Play Console adımları (PLAY_CONSOLE_STEPS.md).
- Disk: Mac diski ~%98 dolu; derleme/emülatör sırasında iki kez doldu.
- Play Console'a AAB yükleme (dışa yayın; Selman yapar).
- Ücretli Apple hesabı gelince iOS push + widget (`tool/ios/enable_paid_account.md`); Crashlytics iOS konsol doğrulaması.
- Bu ay nasılız? geçmiş ayların yan yana karşılaştırması.
- BERT / metin analizi rafta; yeniden açmak ayrı ürün kararı + izin çalışması ister.

---

# Atcha HS 1.0.7 (26) — KİLİT (13 Ekim 2026)

1.0.7 burada kilitlendi; görsel sistem bundan sonra donmuş kabul edilir. Sonraki iş 1.0.8.

- **Bugün:** başlamadan önce ilerleme satırı "Bugün sizi üç küçük şey bekliyor." (yalnız üçü de varken); arada
  kalanları, bitince "Bugün üçünü de birlikte bitirdiniz." + Keşfet bağlantısı. Okunmamış mesaj sayısı 7 dilde
  (Türkçe sabitti). Görseller: 10 ruh hâli × 3 görünüm (`AtchaArtwork.topicVariants`); soru → quiz → oyun sırayla
  konusunun ilk boş görünümünü alır (`forToday`), aynı konu üç kez aynı resmi göstermez; saf fonksiyon.
  Günün sorusu ekranı jenerik 3B baloncuk yerine konu görselini gösterir.
  Not: üç görünümün 2. ve 3.'sü mevcut kütüphaneden (cam nesneler). Yeni özel nesneler için Figma/Weave görsel
  üretimi ücretli kredi ve onay ister; bu oturumda kullanılmadı.
- **Oyun turları:** seçimler son karttaki "Gönder"e kadar taslak (`AnswerDraftStore`); geri dönüp değiştirmek
  partner cevapladıktan sonra bile mümkün. Son kartta otomatik ilerleme yok. Zurück/Überspringen sığmayınca alt
  alta (OverflowBar); başlık/durum 2 satır.
- **Kaç Kalp?:** sonuç ve açılış ekranında cam kalpler (`HeartsAnswer`), ekranda "3 kalp" yok, ekran okuyucuda var;
  eski 0 güvenli.
- **Düello sonucu:** ortak şampiyon + iki fotoğraf + "kaç tur yerini korudu" + ardından gelen dört; tek cam kart.
- **Dil:** "Telefon Varsayılanı" / System default… ; "Temel içerik; yeni sorular ekleniyor" kaldırıldı.
  Ukraynaca artık Inter'le (Kiril yedek fontları, ~27 KB × 6); büyük harfler okurun diline göre (`localUpper`).
- **Doğal dil:** ritim "Bu hafta N gün birlikte cevapladınız" (ölçü: ikinizin de cevapladığı günler; seri değil),
  quiz+oyun, bitiş ve tur satırları 7 dilde yeniden.
- **Bu hafta biz:** görsel bant ekran yüksekliğine göre, kart ilk ekrana sığıyor; "Etkinlik/Konu bazlı uyum" kalktı
  (Konular, Öğrendiklerimiz duruyor). **Bu ay nasılız?** her durumda gerçek eylem (Doldur / Yine de doldur /
  Değiştir), aynı RPC'ler.
- **Keşfet yolculuklar:** uzun hücreler geniş kartta kırpılmıyor, tamamı ortalı, yanlar zemine eriyor.
- **Geçmiş:** konuşma yalnız biriniz Kaydet'e bastıysa görünür.
- **Konuşma:** sağa kaydır → yanıtla; basılı tut → Kopyala / Yanıtla (partner) / Düzenle + Sil (kendi, onaylı).
  Sunucu: `20261017004800_v107_message_edit_delete` (edited_at, edit_message, delete_message, yalnız kendi
  mesajın; değişince pulse; cascade güvenli) → PGlite + dry-run → **üretime uygulandı**; anon çağrısı reddediliyor.
- **Testler:** tam paket 1.202 geçti + 2 (haftalık golden testi kaldırılan bölüme dokunuyordu, düzeltildi ve geçti);
  `flutter analyze` temiz; `v107_lock_test` 30/30; PGlite zinciri geçti.
- **Android:** `~/Desktop/son/Atcha-HS-1.0.7.apk` 67,25 MB (25: 67,06 MB; +0,19 MB Kiril font), `.aab` 67,55 MB;
  1.0.7/26, app.atcha.atcha, aynı sertifika aa81e6a0…6921, debuggable değil, dev işareti yok, production ref gömülü.
  Önceki 25 → `~/Desktop/Atcha-eski-apklar/Atcha-HS-1.0.7-build25.{apk,aab}`. Android telefon bağlı değildi.
- **iPhone:** Release 1.0.7 (26) derlendi, imza geçti (ios-usb.xcconfig, -jobs 1); ilk denemede cihaz kilitliydi,
  ikinci oturumda mevcut uygulamanın üstüne kuruldu, cihaz kaydı 1.0.7/26, açıldı ve çalışmaya devam ediyor.
- **Devralma kontrolü:** 28 maddenin hepsi kodda doğrulandı; eksik tek şey Düello sonucu testiydi → `v107_lock_test`
  33/33 (şampiyon, iki fotoğraf, "61 tur", ardından gelen dört; de/uk 2x küçük telefon). Yalnız test eklendi, `lib/`
  değişmedi → build 26 geçerli, 27 açılmadı.

---

# Atcha HS 1.0.7 (25) — teslim edildi (13 Ekim 2026)

**Oturum 3 (devralma) — yapılanlar:**
- Durum kurtarıldı: dalga 2 (de/fr/uk 398 soru, `core2_00…07`, 398/398 de+fr+uk dolu), widget/Crashlytics/ritim/
  albüm/yanıtla/a11y/terimler/mağaza metinleri/ENGINEERING zaten commit'liydi. Üretim migration listesi yerel ile
  birebir (4100–4700 dahil uygulanmış) → yeni migration gerekmedi, hiçbir şey yeniden dağıtılmadı.
- Ayarlar: Dil satırı grup içinde, izin düğmesi altı boşluk (fe4d1eb, golden'lar bununla).
- **Android widget:** seçici adı, açıklaması ve ilk kare metni 7 dilde `res/values-*/widget_strings.xml` (778dab4);
  önceden yerleşimde Türkçe yer tutucu, alıcıda İngilizce ad vardı. Test: klasörler aynı anahtarlar, yerleşimde düz metin yok.
- **İki dilli çift testi:** PGlite'ta tr+en çift aynı turu açar, aynı seçenek id'si iki tarafta "same"; Dart'ta tek satır
  iki dilde, yazılı cevap aynen (7f04041).
- **iOS:** Crashlytics pod'ları ilk kez kuruldu; FirebaseSessions iOS 15 ↔ PromisesSwift 16 → tüm pod'lar 16.0 (e47edca).
- Sürüm 1.0.7+25 (17f1956). ES/PT-BR tarama: PT-PT/İspanya'ya özgü kelime yok (tek "Móvil", migration'a değmez).

**Test/CI:** tam paket 1.166 geçti / 0 kırmızı; `flutter analyze` temiz; v107 20/20; PGlite zinciri geçti; CI (17f1956)
flutter + backend yeşil.

**Android:** `~/Desktop/son/Atcha-HS-1.0.7.apk` 67,1 MB (SHA-256 `24efb8dad9646ea5…`), `~/Desktop/son/Atcha-HS-1.0.7.aab`
67,4 MB (`28d4b33f7259c236…`). app.atcha.atcha, 1.0.7/25, aynı sertifika aa81e6a0…6921 (APK + AAB), debuggable
değil, dev işaretleri yok, production Supabase ref gömülü. arm/arm64. Eski APK →
`~/Desktop/Atcha-eski-apklar/Atcha-HS-1.0.6-build24.apk`. Telefon bağlı değildi → emülatör (API 35 arm64): kuruldu,
açıldı, karşılama ekranı en/tr/uk/de/pt-BR/es/fr doğru. Giriş gerektiren ekranlar üretim hesabı gerektirdiği için
emülatörde gezilmedi; widget ana ekrana eklenmedi (kaynaklar aapt ile doğrulandı).
**iPhone:** Release (ios-usb.xcconfig, -jobs 1) imza geçti, mevcut uygulama üstüne kuruldu, cihaz kaydı 1.0.7/25,
açıldı, 25 sn sonra çalışıyor.

**Bilinen:** Fraunces başlık fontu Kiril içermiyor → Ukraynaca başlıklar sistem sans'ına düşüyor (okunur; font eklemek
boyut ister). iOS uzaktan push/widget ücretli hesap bekliyor (`tool/ios/enable_paid_account.md`). Crashlytics iOS'ta
kodda açık, konsolda henüz rapor görülmedi.

**Rekabet kıyası (1.0.7, sıkı, 14 kategori × 10; rakipler mağaza/kamu kaynaklı masa başı tahmini, cihaz testi değil;
ücretli-iOS yetenekleri sayılmadı, widget/push Android'e göre):**

| Kategori | Atcha | Paired | Agapé | Between | Widgetable |
|---|---|---|---|---|---|
| Görsel cila | 7,5 | 8 | 7 | 6,5 | 7 |
| Günlük ritüel | 8 | 8 | 8 | 5 | 7 |
| İçerik derinliği | 8 | 9 | 7 | 3 | 4 |
| İçgörü | 7 | 6 | 5 | 3 | 3 |
| Anılar | 7,5 | 4 | 3 | 9 | 5 |
| Kişiselleştirme | 6,5 | 6 | 5 | 6 | 9 |
| Ortak etkinlik / buluşma | 8,5 | 6 | 4 | 4 | 7 |
| Bağlamsal etkileşim | 7 | 6 | 4 | 9 | 6 |
| UX tutarlılığı | 7,5 | 8 | 8 | 7 | 6 |
| Uluslararası hazırlık | 7,5 | 8 | 6 | 8 | 8 |
| Kültürel yerelleştirme | 8 | 6 | 4 | 6 | 5 |
| Performans | 7 | 8 | 8 | 7 | 6 |
| Teknik güvenilirlik | 7 | 8 | 7 | 8 | 6 |
| Türkiye uyumu | 9,5 | 5 | 3 | 5 | 6 |
| **Toplam /140** | **106,5** | 96 | 79 | 86,5 | 85 |
| **/100** | **76** | 69 | 56 | 62 | 61 |

Türkiye hariç: Atcha 97/130 (75), Paired 91/130 (70). Atcha'nın açıkları: görsel cila ve UX'te Paired/Agapé'nin
gerisinde, de/fr/uk içeriği çekirdek (879), iOS push/widget yok, cihazda 1.0.7 performansı ölçülmedi.

**Sonraki iş (öneri):** Kiril destekli başlık fontu (alt küme), Android cihazda giriş sonrası 7 dil turu + widget
ekleme, Play Console'a AAB yükleme (dışa yayın — Selman yapar), ücretli Apple hesabı gelince `enable_paid_account.md`.

---

# Atcha HS 1.0.7 — oturum 1–2 kaydı (13 Ekim 2026)

Yapıldı (commit'li):
- **Test temeli:** 216 eski kırmızı tek tek ayıklandı (189 golden incelenip yenilendi, Biz harness'ine haftalık fake,
  bayat kopya/akış testleri güncellendi, art registry 1.0.5 sanatını kaydediyor). Bildirim sayfasında çift izin
  aksiyonu hatası düzeltildi. GitHub Actions CI (analyze, gen-l10n, Linux test, Deno, PGlite). Lottie kaldırıldı
  (−792 KB), haftalık arka planlar 3,1 MB → 28 KB.
- **Yerelleştirme mimarisi:** `lib/l10n/locale_registry.dart`, uygulama içi dil seçici (cihazda saklı, profile.locale'e
  senkron, push cihazı yeniden kaydolur), ~190 satır içi tr/en dalı ARB'ye taşındı.
- **Arayüz 7 dilde:** tr, en, es, pt-BR, de, fr, uk — 1.216 anahtarın tamamı; Ukraynaca one/few/many çoğulları,
  cinsiyetsiz partner sözcükleri, İngilizce'deki Türkçe sekme adları düzeltildi.

- **İçerik (13 Ekim, üretimde):** 1.400 küresel soru — çekirdek 451 soru 6 dilde, tam katalog es/pt-BR; eksik/şablon
  İngilizce dolduruldu (guess, hızlı tur, Sırala seçenekleri). 9 evrensel düello (64 seçenek × 6 dil, `options_i18n`;
  seçimler indeks), 100 buluşma fikri ve 44 yolculuk 5 dilde. TR'ye özgü: 331 soru (paket/etiket + düğün takısı,
  Hıdrellez, bayram), 6 yemek düellosu. Kaynak: `tool/v107/content/`, üreticiler `build_content_migration.py`,
  `build_catalog_migration.py`. Migration'lar `4100_v107_locales`, `4200_v107_question_content`,
  `4300_v107_catalog_content`: PGlite + geri alınan üretim işlemi (geçmiş 407 satır aynı, TR metin/seçenek id
  değişmedi, TR çiftlerin seçimi 71/71 aynı) → **üretime uygulandı**.
- **Düzeltmeler:** 3 ARB placeholder tipi derlemeyi bozuyordu (23c1c10) → düzeltildi; Biz kartı "Bu hafta biz"
  geri geldi; tam test: 1.067 geçti, 4 kırmızı (bayat takvim testi) → düzeltildi.

Kalan:
- İstemci: düello seçeneklerini `options_i18n`'den göster, buluşma fikirlerini dile göre süz, play_catalog/date idea
  başlık override'ları, memory_suggestions; dil seçicide 🇺🇦; güvenlik ekranı ülkeye göre.
- Push metinleri (push_copy.ts) ve Android widget metinleri 7 dile; Crashlytics; Birlikte Ritim, anılar/konuşma
  eklemeleri, erişilebilirlik, mağaza metinleri, ENGINEERING.md, sürüm 1.0.7 (25), derleme ve kurulum.

- **13 Ekim devam (oturum 2):** Ukraynaca isim satırları yalın halde (feb2bd1). Tam test: 1.086 geçti, 2 kırmızı
  (Ayarlar golden'ı, dil satırı eklendiği için) → yenilendi. **İçerik dalga 2** (5ffc9da, `4400_v107_content_wave2`,
  üretimde): de/fr/uk çekirdek 451 → 879 soru; 35 yeni soru (geç cevap, DM, eski sevgili, hibrit çalışma, zihinsel yük,
  yaşlanan anne-baba, çocuk, inanç, onarım…; 5'i yalnız TR). Üretim kuru çalıştırma: TR/EN metin, seçenek id, geçmiş
  sayıları aynı, bugünün seçimi 5/5 aynı, 30 günde 0 sızıntı. PGlite zincirine 1.0.7 kontrolleri eklendi.
  **Widget + iOS hatırlatma 7 dilde** (0b0eb27, metinler ARB'den `labels` ile). **Crashlytics** (5527d2f, Android
  release, yalnız tip+stack). **Birlikte ritim** (11cbb6f, Biz kartı + haftalık ekran).
  Devam noktası: kişiselleştirme → anılar (albüm/yıldönümü/geri sayım) → konuşmada yanıtla → tasarım/erişilebilirlik
  → terim tutarlılığı → performans → mağaza metinleri → ENGINEERING.md → 1.0.7 (25) derleme/kurulum → kıyas.

---

# Atcha HS 1.0.6 (24) — teknik sağlamlaştırma ve performans (12 Ekim 2026)

- **Konuşmalar (`discussion_history`):** üretimde en pahalı sorgu (~764 ms ort., 528 çağrı, ~403 sn). Eksik indeks
  yok, sorgu şekli sorunu: (1) aday başına iki kez `activity_recency` → çiftin cevap+mesajları tek seferde toplanıyor;
  (2) `partner_id()` olay/madde satırı başına çağrılıyordu → `(select public.partner_id())` InitPlan. Migration
  `4000_v106_discussion_perf`. Ölçüm (en yoğun gerçek çift, 30 satır): ~500–535 ms → ~140–175 ms (deploy sonrası
  EXPLAIN as authenticated ~180–205 ms). Geri alınan üretim işleminde 60/60 sonuç kümesi birebir (4 filtre, tam
  liste, varsayılan sayfa, 7'lik imleç yürüyüşü, iki üye + çiftsiz kullanıcı); başka çift satırı yok; yetkiler aynı.
  PGlite doğrulamasına ikinci çift ile yalıtım/sayfalama/filtre kontrolü eklendi (`tool/v105/verify.mjs`).
- **Sırala:** açılış/yeniden çizim cevap üretmiyor; sıralama "Sıralamam bu" ile onaylanana kadar taslak.
- **Kaç Kalp?:** 1/5–5/5; "Hiç" yalnız aylık yoklamada. Sunucu yeni 0'ı reddediyor (`3900_v106_hardening`),
  eski 0'lar okunuyor (üretimde 0 kayıt yok, veri yeniden yazılmadı).
- **Haftanın Düellosu:** seçen kişinin gerçek profil fotoğrafı seçtiği tarafta hemen görünüyor (partner tarafı
  yalnız sunucudan); aynı seçimde iki foto aynı tarafta ~0,9 sn "Anlaştınız", sonra tur ilerliyor. Realtime
  `BroadcastChannels` (isim başına tek kanal, sayılan dinleyici; yazıyor + düello ortak); 4 sn yoklama → 15 sn yedek.
- **Diğer:** Yolculuklar tembel liste (açılışta 7 → 2/43 satır), açılışta paralel başlatma, kullanılmayan
  Insights ekranı + 369 l10n anahtarı + `photoUrlProvider` kaldırıldı. `docs/ENGINEERING.md` (desenler, ölçümler,
  HCI notları) eklendi.
- **Sunucu:** `3900_v106_hardening` + `4000_v106_discussion_perf` dry-run → doğrulama → üretime uygulandı.
- **Testler:** `v106_test` 6/6, ilgili paketler (v105, discuss, düello, kalpler) geçti; `flutter analyze` temiz.
  Tam paket 858 geçti / 216 kırmızı — HEAD (1.0.5/23) aynı dosyalarda birebir aynı 216 kırmızıyı veriyor
  (golden'lar, art registry, account vb. eski). 1.0.6 kaynaklı kırmızı yok.
- **Android:** `~/Desktop/son/Atcha-HS-1.0.6.apk`, 1.0.6/24, 68 MB, arm/arm64 (aynı boyut stratejisi), app.atcha.atcha,
  aynı sertifika (aa81e6a0…6921), production Supabase, debuggable değil. SHA-256 `1999035da5bc5839…`. Önceki:
  `~/Desktop/Atcha-eski-apklar/Atcha-HS-1.0.5-build23.apk`. Bağlı Android cihaz yoktu (adb boş) → telefona kurulmadı.
- **iPhone:** Release (ios-usb.xcconfig, -jobs 1) imza geçti, mevcut uygulama üstüne kuruldu, cihaz kaydı 1.0.6/24,
  açıldı ve 25 sn sonra çalışıyor.

---

# Atcha HS 1.0.5 (23) — hedefli iyileştirme turu (12 Ekim 2026)

- **Keşfet:** Haftanın Düellosu kartı yalnız başlık + tek cümle; tam sahne büyük, quiz/oyun kartlarıyla aynı
  cam (ortak `exploreTileDecoration` + parlaklık). Kartlardaki soluk "Hafif" etiketi kalktı; Atcha+ yoksa kilit
  rozeti duruyor, metin dikeyde ortalı. Kendi sorunu sor kartına kendi Gemini görseli (eski glif yeri/boyutu).
- **Düello sayfası:** "Sen katıldın · Hilal bekleniyor", "64 seçenek", büyük "Hilal'i davet et" → mevcut bildirim
  hattında yeni `duel_invite` türü (outbox → gelen kutusu + push-dispatch). 10 dk dinlenme sunucuda
  (`duel_invites`) ve cihazda (SharedPreferences'ta yalnız zaman damgası). Türkçe ek: Hilal'i/Hilal'e/Hilal'le.
- **Anılar foto kök neden:** `StoredPhotoCache.bytes` içindeki `whenComplete(() => _inFlight.remove(path))`
  kaldırılan future'ın kendisini döndürüyordu → indirme kendini bekleyip hiç bitmiyordu. Ayrıca başarısız yükleme
  ImageCache'te sonsuza dek "pending" kalıyordu: artık NetworkImage gibi kendini çıkarıyor; imza bir kez
  yenileniyor. Boyutlandırma artık sağlayıcının anahtarında (ResizeImage yok).
- **Ortak anı düzenleme:** `memories.edited_by` (+ foto ekle/sil de düzenleme sayılır); `created_by` değişmez.
  Detayda "Selman ekledi · Hilal düzenledi". RLS zaten çift içi; çiftler arası erişim değişmedi.
- **Kendi sorunu sor:** gerçek profil fotoğrafları (mevcut avatar sağlayıcıları), "Hilal'le birlikte cevaplamak
  istediğin soruyu yaz.", tür: Soru (yazılı/seçenekli/ikisinden biri) · Kaç Kalp? · Sırala. Sunucu aynı motoru
  kullanıyor: hearts → `scale` + `scale_labels.kind=hearts`, rank → `rank` (3–6 madde).
- **Bugün:** "tamamladınız" yalnız ikiniz de üçünü bitirince; tek taraf bitince "Senin tarafın tamam, Hilal
  bekleniyor." Motivasyon cümlesi kalktı; ikiniz de bitirince aynı yerde Keşfet bağlantısı. Kart görselleri konuya
  göre: 10 kavramlık havuz (romantik, aile, anılar, gelecek, güven, ev, eğlence, sohbet, para, mesafe), 25 paket
  eşlendi, havuz dışı konu eski görselini korur.
- **Geçmiş:** öğrendiğin kartı tek kutu: tarih, soru, CEVAP, cevap. Geçmiş'ten açılan etkinlik salt okunur
  özet (`?recap=1`): görsel, tarih, cevaplar, tepkiler, o günkü mesajlar; yazma alanı/yoklama/dürt yok. Konuş aynı.
- **Kanıt sayfası:** başlıklar yok; açıklama → katkı → italik, tıklanabilir kaynak → "Anladım".
- **Gemini (incelendi, BORDO→GÜNEŞ):** Kendi sorunu sor çifti + 2×5 kavram satırı; ikizler aynı kutudan kesildi.
  Araç `tool/v105/build_refine_art.py`, orijinaller `assets_raw/v105r/` (commit dışı).
- **Sunucu:** `3600_v105_memory_editor`, `3700_v105_duel_invite`, `3800_v105_ask_formats` dry-run sonrası üretime
  uygulandı (sayımlar aynı: memories 3, memory_media 25, outbox 260, activities 98, answers 385);
  push-dispatch yeniden dağıtıldı. PGlite doğrulaması (`tool/v105/verify.mjs`) yeni kontrollerle geçti.
- **Android:** `~/Desktop/son/Atcha-HS-1.0.5.apk`, 1.0.5/23, 68 MB, arm/arm64, app.atcha.atcha, aynı sertifika
  (aa81e6a0…6921), production Supabase. SHA-256 `31d2dc4ae96d7b8a…`. Önceki: `~/Desktop/Atcha-eski-apklar/Atcha-HS-1.0.5-build22.apk`.
- **iPhone:** Release (ios-usb.xcconfig, -jobs 1) imza geçti, mevcut uygulama üstüne kuruldu, cihaz kaydı 1.0.5/23,
  açıldı ve çalışıyor. Disk doluydu: VS Code güncelleme önbelleği ve test önbelleği silindi (yeniden oluşur).
- **Testler:** `v105_refine_test` 20/20; ilgili paketler (custom_question, discuss, inbox, notifications, today
  ekran/menü, memories, v105) geçti; `flutter analyze` temiz. Bilerek güncellenen golden: memory_editor_edit
  (yüklenemeyen foto artık "yüklenemedi" yer tutucusu). Legacy kırmızı (dokunulmadı): play/today golden'ları,
  together_test "Birlikte devam edin", art registry 1–80.

---

# Atcha HS 1.0.5 (22) — düzeltme turu teslim edildi (12 Ekim 2026)

- **Düzeltmeler:** anı yorumları (memory mesajlarında `activity_id` null → çökme) düzeldi; anı fotoğrafları
  depolama yoluna göre önbellekte (ImageCache + uygulama cache dizini, en fazla 400 dosya; SharedPreferences yok).
  Tek Bizim Quizimiz girişi, Tahmin Et aktif arayüzden çıktı (geçmiş duruyor). Konular/Keşfet sırası, küçük
  yolculuk kartları, öne çıkan 2 buluşma fikri, Atcha+ varken "Atcha+" etiketi yok, kapak fotoğrafı arayüzü
  kaldırıldı (veri duruyor). Geçmişimiz: sayımlar kalktı, saatlik "Belki…" önerisi, "<partner> hakkında öğrendiğin"
  kartları. Haftanın Düellosu birlikte: ikisi de katılır, aynı seçimde ilerler, farklı seçimde tekrar.
  21:00 hatırlatması mevcut bildirim altyapısıyla.
- **Görseller (Gemini, incelendi):** Düello, Bizim Quizimiz, Sırala (BORDO + GÜNEŞ, tema zemininde üretilip
  kesildi), Kaç Kalp: tek kalpten programla 1/5…5/5 dolu kalpler (aynı geometri) → kart görseli + oyun içi
  seçim kalpleri (`assets/hearts/`). Araçlar: `tool/v105/build_game_art.py`, `tool/v105/build_hearts.py`.
- **Sunucu:** `20261013003500_v105_fixes.sql` üretime uygulandı (dry-run sonrası). guess pasif; duel_matches +
  duel_join/pick/match var.
- **Android:** `~/Desktop/son/Atcha-HS-1.0.5.apk`, 1.0.5/22, 67 MB, arm/arm64, aynı sertifika (aa81e6a0…),
  production Supabase. SHA-256 `4697d1739ffb9863…`. Önceki: `~/Desktop/Atcha-eski-apklar/Atcha-HS-1.0.5-build21.apk`.
- **iPhone:** Release (-jobs 1) kuruldu, cihaz kaydı 1.0.5/22, açıldı ve çalışıyor.
- **Testler:** v105_test 17/17, memory_comments, memories (golden'lar bilerek güncellendi) geçti; `flutter analyze`
  temiz. Legacy kırmızı (dokunulmadı): art registry (1–80 ID sınırı, catalog dosyaları, 1.0.4 topic adları),
  AtchaLottie testleri ve önceki teslimdeki golden listesi.

---

# Atcha HS 1.0.5 (21) — teslim edildi (12 Ekim 2026)

- **Sunucu:** 4 migration (3100 rank format, 3200 core, 3300 içerik, 3400 düello) üretime uygulandı
  (önce dry-run; seed yok). Öncesi/sonrası sayımlar aynı: answers 375, memories 3, activities 96,
  messages 153, couples 11; aktif soru 1499 → 1725; 15 düello konusu; kac_kalp/hizli_tur/sirala/guess/bizim_quiz aktif.
  Yerel doğrulama: `tool/v105/verify.mjs` (PGlite, tüm migration zinciri).
- **Android:** `~/Desktop/son/Atcha-HS-1.0.5.apk`, 63 MB (önce 139 MB: x86_64 motoru çıkarıldı, katalog WebP).
  1.0.5/21, app.atcha.atcha, aynı release sertifikası (aa81e6a0…), production Supabase. SHA-256 `cbefdd50…b8d114`.
  Eski APK `~/Desktop/Atcha-eski-apklar/Atcha-HS-1.0.4-build20.apk`. Derleme 8 GB RAM için: `--no-daemon`,
  tek işçi, 2 GB heap, Kotlin in-process (önceki 2,5 GB paralel ayar Mac'i kilitledi).
- **iPhone:** Release (ios-usb.xcconfig, -jobs 1) başarılı, imza geçti; mevcut uygulama üstüne kuruldu,
  cihaz kaydı 1.0.5/21; açıldı ve 25 sn sonra çalışıyor (PID 9089). Telefon kilitliyken sunucuya ilk istek
  görülmedi; kilit açılınca kontrol edilecek.
- **Testler:** yeni `test/features/polish/v105_test.dart` 17/17 geçti; `flutter analyze` temiz. 1.0.5 kaynaklı
  kırıklar düzeltildi (Bugün küçük ekranda 8 px taşma → ek satır kaldırıldı; tiyatro CatalogArt; test
  beklentileri Quiz→Oyun→Soru, Geçmiş/Konuş başlıkları, uzayan Keşfet). Bilerek güncellenen golden'lar:
  topics, personalization_text2x, journey_text2x.
- **Legacy (1.0.4'ten kalan, engel değil):** ~180 golden piksel testi (component gallery, answer, couple,
  today, onboarding, auth, us, play, memories); 1.0.4 metin değişiklikleri ("1.236 gündür" gün sayısı,
  "365 gün", rehber giriş metni, "İyi haberi büyütmek", ayarlar bildirim/flört metinleri, "Birlikte devam
  edin", Biz'den kaldırılan "Sizden notlar"/"Ayarlar"), insights büyük yazı, art registry/lottie testleri.
- Bilerek ertelenen: evre seçimi onboarding'e taşınmadı; istemci tarafında ayrıca yolculuk sıralaması yok;
  Hızlı Tur'da ayrı zamanlayıcı yok.

---

# Atcha HS 1.0.5 — onaylı plan (12 Ekim 2026)

Durum: Ürün planı. Kod değişmedi. Selman "1.0.5'i yap" dediğinde aşağıdaki maddeler bu sırayla
ve bu kabul ölçütleriyle uygulanır. Taban: 1.0.4 (20), `134fb5f`. Sürüm hedefi: **1.0.5**.
Kapsam dışı maddeler sondadır; Selman açıkça istemedikçe eklenmez.

## Ürün ilkeleri (her maddede geçerli)

1. **Hafif giriş, isteğe bağlı derinlik.** Paired'ın içerik derinliği + Agapé'nin tek dokunuşluk
   sadeliği + Atcha'nın iki taraf cevaplayınca açılan cevapları. Önce kısa, merak uyandıran adım;
   derinlik ("Konuşmak ister misiniz?", "Bu konuda bir oyun var") hep isteğe bağlı.
2. **Bizim Hikâyemiz.** Between'in albüm/takvim gücü + açılmış cevaplar + buluşma planları:
   fotoğrafın yanında o gün ne düşündüğünüz. Rakiplerde olmayan katman.
3. **Anlam taşıyan widget.** Süs değil: sıra kimde, mühürlü zarf (içerik asla görünmez),
   bu haftanın ortak cevap sayısı.
4. **Skorsuz içgörü.** Yüzde ya da uyum skoru yok. Trend gösterilir ve "şu konuyu konuşabilirsiniz"
   diye biter.
5. **Bağlamdan doğan sohbet.** Tam bir mesajlaşma uygulaması değil; farklı cevaplardan doğan,
   odaklı ve kayıtlı sohbetler.
6. **Affedici ritim.** Kayıp korkusu ve "seri bozulacak" dili yok; "bu hafta 4 gün birlikteydiniz"
   sevinci.
7. **Sakin dokunuş.** Dürt ve benzeri etkileşimler sınırlı, spam değil.
8. **Yerel ve mevsimsel.** Türk kültürü + mevsim. Konum istenmez ve takip edilmez. Varsayılan
   bağlam **GMT+3 ve Akdeniz iklimi** (Türkiye ortalaması): mevsim, gün ışığı ve hava önerileri buna göre.
9. Rakiplerin ekranları, metinleri, markası ve görselleri kopyalanmaz; fikir alınır, Atcha'ya özgü
   katman eklenir. Tasarım dili BORDO/GÜNEŞ cam korunur.

## Maddeler (uygulama sırası)

### 1. Dürt — tek bileşen, akış içinde
- Bugün ekranındaki kartlardan Dürt kalkar.
- Kullanıcı bir soru/quiz/oyunu cevapladıktan hemen sonraki ekranda, akışın içinde **dolu (filled)**
  bir düğme olarak çıkar (partner henüz cevaplamadıysa).
- Gelen kutusu satırlarında kalır.
- Uygulamanın her yerinde **aynı bileşen ve aynı tasarım** (tek `ActivityNudge` stili). Sunucudaki
  bekleme süresi/günlük sınır kuralları değişmez.
- Kabul: Bugün'de Dürt yok; cevap sonrası ve gelen kutusunda aynı görünüm; testler iki temada.

### 2. Bugün sırası: Quiz → Oyun → Günün sorusu
- Dikkat çekicilik sırası: önce Quiz, sonra Oyun, en son Günün sorusu (en az üşendiren önde).
- İlk kart tek ve net bir ana eylemle açılır; günlük 3 hakkı ve kilit kuralları değişmez.
- Kabul: sıra iki temada ve küçük ekranda doğru; mevcut tamamlanma/seri hesapları bozulmaz.

### 3. Üst barda sayfa adı
- Sabit üst barda (bildirim ve profil düğmelerinin olduğu bar) bulunulan sekmenin adı ortada:
  Bugün / Keşfet / Konuş / Geçmiş / Biz. Küçük, sakin boyut (büyük sayfa başlığı değil).
- Kabul: 2× yazıda taşma yok; düğmelerle çakışmaz.

### 4. Görsel boyut ve denge
- **Boyut:** Konu kapakları quiz ve oyun görselleriyle aynı boyuta iner (Konular sayfası, Keşfet
  rafı, konu detayı). Yolculuk kapakları biraz daha büyük kalabilir ama mevcut halinden küçülür.
- **Denge (bütün liste, çapraz):** 1.0.4 (20) algoritması yalnız 2 öğe ileriye bakıyordu; gerçek
  katalogda koyu görseller başta, açık/beyaz arka planlılar sonda (bizim evde, söz/nişan, gelenekler,
  para) yığılı kaldı. Yeni kural: liste baştan sona koyu/açık olarak ayrılır, satırlar sırayla
  koyu-sol/açık-sağ, açık-sol/koyu-sağ dizilir (satranç tahtası). Biri bitince kalan tek tona
  aralıklı dağıtılır. Ölçüm `art_tones.py` verisinden, tema bazlı.
- Uygulandığı yerler: **Konular, Yolculuklar, Buluşma fikirleri** (liste + raflar).
- **Buluşma fikirleri ilk ekran:** ilk kaydırmadan önce görünen alanda (öne çıkan kart + ilk satırlar)
  beyaz arka planlı görsel olmaz; bunlar aşağıya, dengeli dağıtılır. Görseller değiştirilmez.
- Kabul: iki temada gerçek katalog sırasıyla önizleme; hiçbir 2 satırlık blokta aynı ton yığılması yok.

### 5. Anılar → **Geçmiş** sekmesi
- Sekme adı "Geçmiş". "Anı ekle" düğmesi kalır.
- Diğer yerlerden gelenler **otomatik** düşer: açılmış günün soruları, quizler, oyunlar, açık uçlu
  cevaplar, kaydedilen cevaplar, tamamlanan buluşma planları, bitirilen yolculuklar, kilometre
  taşları (ilk anı, 100. gün, yıldönümü).
- **Gün özeti:** "O gün X sorudan Y'sinde aynı, Z'sinde farklı düşündünüz; birbiriniz hakkında
  şunu öğrendiniz" (o günün açık uçlu cevabı). Ayrıntı için ilgili quiz/oyun/açık uçlu sonuca gider.
- Planın tarihi geçince "Nasıldı?" sorulur, tek dokunuşla anı oluşturulur.
- "Geçen ay bugün / geçen yıl bugün" yüzeye çıkarma.
- Yalnız iki tarafın da açtığı cevaplar görünür; mühürlü cevap sızmaz; çift izolasyonu korunur.
- Kabul: boş/yükleniyor/hata durumları; 100'lük sayfalama; iki tema; 2× yazı.

### 6. Kişiselleştirme
- **İlişki evresi:** yeni / uzun süreli / nişanlı-evli / uzak mesafe. Onboarding'de ve Ayarlar'da;
  iki kişi de seçebilir.
- **İlgi alanları** (mevcut konu tercihleriyle birleşik).
- Bu seçimler günün soru havuzunu, buluşma fikirlerini ve yolculuk önerilerini **gerçekten** değiştirir
  (uzak mesafe → "aynı anda" fikirleri önde vb.).
- Ölçülü kozmetik: Biz ekranında ortak kapak fotoğrafı, çift takma adı, Android widget'ında içerik
  seçimi. Evcil hayvan / jeton / mağaza yok.
- Asset gerekirse: Chrome üzerinden Gemini ile üret, uygunsa indir; orijinaller korunur, iki tema
  (BORDO/GÜNEŞ) çifti, `tool/assets` kayıt/hash kuralları.

### 7. Mevsimsellik (GMT+3 / Akdeniz)
- Buluşma fikirlerine mevsim etiketi (kış/bahar/yaz/sonbahar); tarih GMT+3'e göre. Konum sorulmaz.
- Mevsime uygun fikirler önde; mevsim dışı olanlar gizlenmez, sadece geride.

### 8. Konuş — "yazıyor" göstergesi
- Karşı taraf yazarken sohbette "…" balonu (yazıyor efekti). Realtime broadcast/presence; veritabanına
  yazılmaz; ~5 sn yazma olmazsa kaybolur. Mesaj içeriği hiçbir zaman önceden gönderilmez.

### 9. Tek telefon modu (partner bağlı değilken)
- Bağlantı yoksa iki kişi **aynı telefondan sırayla** oynayabilir. Cevaplar yine mühürlü kalır,
  ikisi de bitirince birlikte açılır.
- Partner sonradan bağlanınca bu cevaplar ortak Geçmiş'e aktarılır.
- Hatırlatma kuralı: partnerin cevabının önemli olduğu yerlerde ("Ne kadar benziyoruz", "Hangimiz
  daha", günün sorusu, quizler) partneri bağlamanın deneyimi iyileştireceği **sık** hatırlatılır.
  Yüz yüze yapılan yolculuklarda, tek uygulamadan yapılabilenlerde, buluşma fikirlerine bakarken ve
  "Bu mu, O mu" gibi yerlerde **gereksiz hatırlatma yapılmaz**.

### 10. Atcha+ — 72 saat deneme ve akış içi anlatım
- Yeni çiftte 72 saat sınırsız deneme.
- Sonra premium, akışın içinde yaşanarak anlatılır: konu seçimi, günlük 3 hakkın ötesine devam,
  buluşma fikirleri vb.
- Premium olmayan modda kilitli buluşma fikirleri **kapağıyla ama bulanık** görünür (kapaktan
  anlaşılır). Kilitli kart duvarı yok.
- Mevcut satın alma/geri yükleme altyapısı kullanılır.

### 11. iPhone bildirimi ve widget — "hesap varmış gibi"
- Ücretli Apple Developer hesabı **şimdilik yok**. Her şey hesap varmış gibi uçtan uca hazırlanır;
  hesap gelince yalnız bağlamak (Team ID, APNs anahtarı, entitlements/App Group) kalır.
- APNs token kaydı + `push-dispatch` iOS hedefi; en önemli bildirim "Partnerin cevapladı, sıra sende".
  Sakin dil, sayaç/suçluluk yok.
- WidgetKit uzantısı: sıra kimde, gün sayısı, bu haftanın sayısı; mühürlü zarf, içerik asla görünmez.
  Android widget snapshot verisiyle aynı kapalı şema.
- Personal Team USB derlemesi bozulmaz: özellik bayrakla kapalı derlenir, yerel hatırlatıcılar sürer.
- Kabul: Personal Team ile derleme/kurulum geçer; tek yapılandırma değişikliğiyle açılabilir olduğu
  belgelenir (README).

### 12. Paket boyutu (WebP)
- Görseller Python ile WebP'ye dönüştürülür. Görünüm kaybının pahalı olduğu yerler (oyun, quiz,
  kırmızı/yeşil bayrak vb.) olduğu gibi kalır; her dönüşüm görsel olarak kontrol edilir.
- Pakette kullanılmayan atlaslar çıkarılır; Play Store için AAB. Hedef APK ~70–85 MB (şu an ~139 MB).
- Orijinaller ve kabul/hash kayıtları korunur; denge (`art_tones.py`) yeniden üretilir.

### 13. Yeni quiz/oyun formatları (onaylandı; ayrı kategori AÇILMAZ, mevcut quiz/oyunlara eklenir)
- **Kaç Kalp?** Net ifadeler 0–5 kalple puanlanır ("Partnerim beni olduğu gibi kabul eder",
  "Aramızdaki farklara saygı duyarız", "Ailelerin ilişkiye karışmasına tamamen karşıyım",
  "Planları tamamen erkek yapmalıdır"…). Mevcut `scale` altyapısı; sonuç dili yargısız; 2+ kalp farkta
  "Bunu konuşun" → o maddenin sohbeti.
- **Bizim Quizimiz:** Sorular hem Geçmiş'ten (anılar, planlar, yolculuklar) hem birbirinizin daha önce
  açılmış cevaplarından üretilir. Arayüz farklı ve özel hissettirir (yıldızlı, "bunu biliyor musun?");
  doğru bilince "Beni tanıyorsun" anı.
- **Sırala:** Oyunlara yeni tür; 4 maddeyi sürükleyip sırala, iki sıralama yan yana, en çok ayrışılan vurgulu.
- **Hızlı Tur:** 8–10 refleks seçimi; Bugün UI'si buna göre düzenlenir (sıra Quiz → Oyun → Günün sorusu).
- **Cümleyi tamamla:** Ayrı kategori değil; mevcut quiz/oyunlara soru olarak eklenir.
- **Türk aile senaryoları:** bayram ziyareti, kayınvalide yemeği, düğün masrafı… mevcut
  "Sen Olsan Ne Yapardın?" oyununa eklenir.
- **Tahmin Et:** kodda kapalı (`guess`, is_active=false) oyun kaliteli içerikle yeniden açılır.
- **Mevsim/özel gün quizleri:** GMT+3 takvimine göre otomatik öne çıkar (kış akşamı, Sevgililer Günü,
  yılbaşı, bayram, yaz tatili).

### 14. Haftanın Düellosu (64'lük, "lider devam eder")
- 64 seçenek; kazanan kalır, sıradaki rakiple karşılaşır (63 seçim). "Bu mu, O mu" tasarımı.
  Yarıda bırakıp devam etme zorunlu. Sonuçta ikinizin şampiyonu + ilk 5'iniz yan yana.
- Keşfet'in **en üstünde**, Ayarlar düğmeleri boyutunda, yatay, **çerçeveli** giriş (farklı bir şey
  olduğu belli). Metin tabanlı, görsel gerekmez.
- İlk sürüm en sevilen 12–15 konuyla başlar, sonra her hafta yenisi.
- Genel konular (futbol/forma/teknik direktör/spor performansı/Ali Koç hariç): her gün aynı yemek,
  atıştırmalık, içecek, tatlı, araba, eski abur cubur, Osmanlı yemeği, dünyanın en iyi "şey"i,
  yaşanması en keyifli evren, sebze yemeği, meze, kebap, Ege yemeği, kol saati, olmazsa olmaz,
  gece yemeği, düğün yemeği, en abartılan yemek, sabrı en çok zorlayan an, hangi yemek için o ülkeye
  gidersin, gece 3'te diyeti bozduran ikili.
- İlişki/romantizm: en romantik jest, en iyi ilk buluşma, en güzel sürpriz, en iyi hediye, en tatlı
  lakap, en iyi barışma yolu, ilişkide en çekici huy, en sinir bozucu ilişki alışkanlığı, en iyi pazar
  sabahı, en iyi çift tatili, en romantik güncel Türkçe şarkı, en iyi güncel romantik dizi, düğünün
  olmazsa olmazı.
- Flörtöz (18+, iki taraf onayı, ölçülü dil): en çekici an, en iyi öpücük anı, en etkileyici ilk adım,
  en iyi flört mesajı, en çekici kıyafet tarzı, yakınlaşmayı en çok artıran ortam.

### 15. Kalplerle aylık yoklama
- İsteğe bağlı, sıkmayan kart; "Bu hafta biz"in üstüne/altına. 5 başlık (yakınlık, destek, iletişim,
  birlikte zaman, eğlence) 0–5 kalp; aydan aya trend, skor yok, "şu konuyu konuşabilirsiniz" ile biter.

## Kapsam dışı (Selman kararı)
- Ayrı içerik kalite turu (daha önce yapıldı).
- Gerçek cihaz test matrisi (Selman ve partneri bir haftadır gerçek cihazlarda sorunsuz kullanıyor).
- Partnersiz "kendini anlat" soruları (yerine tek telefon modu).
- Diğer kısa fikir listesi (Cuma 3 fikir, uzak mesafe modu, asimetri dili, dokunuş şablonları vb.)
  ayrı madde olarak yok; ilkeler bölümünde yön olarak duruyor.

## 1.0.5 yapılmayacaklar
Tam mesajlaşma/sesli/görüntülü arama; evcil hayvan/jeton ekonomisi; uyum yüzdesi/ilişki skoru;
BERT/yapay zekâ metin analizini geri getirmek; konum paylaşımı/takibi; bütün ekranların yeni görsel
turu; kalite kontrolsüz toplu soru ekleme; sosyal akış/arkadaşlar; cezalandırıcı seri; web/tablet.

## Hedef benchmark (1.0.5 bitince, tahmini)

| Kategori | 1.0.4 | 1.0.5 | Lider rakip |
|---|---|---|---|
| Görsel tasarım / cila | 7 | 7,5 | Paired 8 |
| Günlük çift ritüeli | 6 | 8 (iOS bildirimi hesap bağlanınca) | Paired / Widgetable 8 |
| Sorular / oyunlar / içerik | 7 | 7,5 | Paired 9 |
| İlişki içgörüleri | 6 | 7 | Paired 6 |
| Anılar / çift geçmişi | 6 | 7,5 | Between 9 |
| Kişiselleştirme | 5 | 6,5 | Widgetable 9 |
| Buluşma fikirleri | 8 | 8,5 | Paired 5 |
| Konuşma / bağlamsal etkileşim | 6 | 7 ("yazıyor" ile) | Between 9 |
| Genel UX tutarlılığı | 6 | 7,5 | Paired 8 |
| Türkiye pazarına uygunluk | 9 | 9,5 (mevsim/GMT+3) | Widgetable 6 |
| **Toplam** | **66** | **76,5** | Paired 63 |

Madde 13–15 ile güncel hedef (Selman onayı, 12 Ekim 2026): Görsel 7,5 · Ritüel 8,5 · İçerik 8,5 ·
İçgörü 7,5 · Anılar 8 · Kişiselleştirme 6,5 · Buluşma 8,5 · Konuşma 7 · UX 7,5 · Türkiye 9,5 →
**79/100** (Türkiye hariç 69,5; Paired 60).

Ek fikirler Selman onaylarsa yukarıdaki maddelere eklenir.

---

# Görsel denge ve etkinlik sayfası — 1.0.4+20 (11 Ekim 2026)

Odaklı devam; tasarım dili (BORDO/GÜNEŞ) ve gezinme korunarak yalnız istenen yüzeyler değişti.

- **Görsel denge:** `tool/assets/art_tones.py` kabul edilmiş orijinallerden her görselin tema bazlı koyuluğunu ölçer → `lib/design/art/art_tone_data.g.dart`. `ToneBalancer` / `balancedOrder` (art_tone.dart) satırda koyu+açık eşler, sütun toplamlarını dengeler; sırayı en fazla 2 öğe ileriden ödünç alarak korur. `AtchaGrid(tones:)` ile Konular ve Keşfet konu rafı; Buluşma mozaiğinde ikili satırlar dengeli, geniş kartlar sırayla görsel solda/sağda. BORDO'da eski sahne görselleri koyu (~0.7), yeni konu hücreleri açık (~0.2) olduğu için dengesizlik buradan geliyordu.
- **Konular:** kart ve konu detayındaki "N soru" ve oyun satırındaki soru sayısı kaldırıldı.
- **Buluşma fikirleri:** başlık Anılar düzeninde (başlık solda, küçük görsel sağda); "Bu hafta için" kartı tek cam kart, başlık görselin yanında (eski girintili/boşluklu düzen yok). Görsel eşleme düzeltildi: bike→bisiklet, boardgame→zar, letter→defter+kalem, gift→hediye kutusu, train/car→pusula+yol, map→pinli harita, tea→çay fincanı, tatlı/pizza/kahvaltı→yemek, etkinlik takvimi→takvim; 7 id bazlı düzeltme. Uygun görseli olmayan **3 fikir taramadan kaldırıldı**: di_tek_cicek, di_bitki_buyutun, di_kucuk_tohum_takas (DB silinmedi; kaydeden/planlayan çiftte görünmeye devam eder).
- **Konuş:** ağır tam genişlik hero yerine Anılar gibi başlık + sağda 88×72 görsel, açıklama satırı ve Kaydedilenler hap düğmesi. Sohbet işlevi değişmedi.
- **Bu hafta biz → Konular:** tüm zamanlar verisi yerine o haftanın `week.topics` satırları (yalnız count>0), konu görseli + haftalık aynı/farklı barı; tıklanamaz, oyuna götürmez.
- **Etkinlik kanıtı:** araştırma metni cevap/yolculuk/oyun turu/sonuç satırlarından kaldırıldı. Yalnız etkinlik sonuç sayfasında tek kompakt kutu ("Bu etkinlik ilişkinizi güçlendirmeye nasıl yardım ediyor?") Dürt'ün hemen üstünde; dokununca Kısaca / Nasıl yardım ediyor / Makale-kaynak.
- **Dürt:** ortalanmış cam hap düğme (bildirim ikonu), mesaj altında ortalı.
- Doğrulama: yeni `test/features/polish/continuation20_test.dart` (8) + ilgili polish/weekly/dates/discuss/play/evidence paketleri: 93 test geçti; iki topics golden yeni tasarıma güncellendi; `flutter analyze` temiz. İki tema önizlemeleri `docs/previews/v104-build20-*` incelendi.
- **Android APK 1.0.4 (20):** `~/Desktop/son/Atcha-HS-1.0.4.apk`, SHA-256 `58271fc5c69e6acd68a950df397a6e3158a66d8f4d7479a569036e64d9bedc5a`; app.atcha.atcha, label Atcha HS, aynı release sertifikası (aa81e6a0…), production Supabase, ONNX yok. Build19 APK `~/Desktop/Atcha-eski-apklar/Atcha-HS-1.0.4-build19.apk`. Bu turda bağlı Android cihaz yoktu; APK cihaza kurulmadı.
- **iPhone 1.0.4 (20):** Android cihaz bağlı olmadığından bağlı iPhone 12 güncellendi. Release build (ios-client-defines + ios-usb.xcconfig, nice 20, -jobs 1) başarılı, deep/strict imza geçti; mevcut uygulama üstüne kuruldu, cihaz kaydı 1.0.4 / 20. Açıldı; Runner PID 6293 ~25 sn sonra çalışıyor. Kanıt: /tmp/atcha20-ios-{build.log,install,launch,processes-a,processes-b}.json, tool/.stack/ios-build20-verification.json. Ekranlar cihazda otomatik gezilmedi.
- Build notları: önceki tur Gradle transforms cache'ini silmişti; canlı daemon eski girdiyi tutuyordu → `gradlew --stop`. R8 1 GB heap'te GC thrashing → 2.5 GB heap ile başarılı. Doğrulanmış build sonrası transforms ve build/app/intermediates yine temizlendi (disk ~0.8→4.3 GiB).

---

# Odaklı devam — 1.0.4+19 iPhone güncellemesi (11 Ekim 2026)

Kullanıcının yeni ekindeki talep uygulanıyor; build18/1.0.4 ve mevcut kirli çalışma korunarak ilerleniyor. Son kullanıcı talebi teslimi 1.0.4 yeni build19 ve bağlı iPhone üzerinde kurulum/açılış doğrulaması olarak düzeltti. Mevcut branch/signing/applicationId korunacak. Ağır işler sıra ile düşük öncelik/tek işçi; Bu geçişte OS widget geliştirmesi yok; önceki kirli çalışma içindeki widget snapshot/sync kodları kullanıcı isteğiyle korunuyor.

Plan / kesintide devam:
1. Konuş entegre hero/tam genişlik filtre, kaydedilenler; tarihçede mevcut bağlamsal sonuç+sohbet+kanıt erişimi.
2. Haftalık tema renkleri; eski Sizden Notlar girişini kaldır, özgün konu/sohbet/açık uçlu içerikleri haftalığa kat; tahmin ve başlangıç sorusu UX kaldır.
3. Tek ilişki gün hesabı ve regresyon; Ayarlar sırası/metinleri/bildirim izin alanı/widget ayarı; fotoğraf görüntüleyici ve ortak avatarlar.
4. iOS UNUserNotificationCenter izin ve yerel hatırlatıcı; Android remote push korunur, ücretsiz hesap APNs sınırlaması README/PROGRESS kaydı.
5. Oyun öncesi Konu/Karışık geniş tıklama, katalog sayıları yok; kısa kanıt tarihçede de.
6. Konu/yolculuk/konuş gerçek asset eşlemesi, yalnız tekrarların Gemini BORDO→GÜNEŞ özgün çiftleri; deterministik kayıt, eski date ikon/crop düzeltme.
7. Date başlık/filter grup seçimi/AND/tam genişlik üst nav; Anı ekle Planlardan aktar (düzenlenebilir title/date/location/photo).
8. İlgili testler+flutter analyze, iki tema görsel kontrol. APK release kimlik/imza/backend doğrulaması. Kabul edilmiş kaynakları mantıklı commit/push; secrets/cache/önizleme/ret görselleri hariç.

Durum / bu tur kaynak ilerlemesi:
- Konuş başlık/asset hero ve tam genişlik filtre, kaydedilenler; mevcut sonuç+alt sohbet akışı korundu. Tarihçedeki her ortak soruya kısa StrengthenLink eklendi; araştırma sheet’leri iki cümle/atıf halinde sadeleşti.
- Bu hafta biz renkleri roseDeep/blush/nötr tema ailesine taşındı. Haftamız/Konular/Öğrendiklerimiz sekmeleri; özgün tüm-zamanlar konu sıralaması ve en çok paylaşılan3 konu (ortak cevap sayısıyla); son5 ortak açık uçlu paylaşıma bağlamsal sohbet bağlantısı. Sizden Notlar girişini kaldırdık, /insights eski linki haftalığa redirect; tarihsel veri silinmedi. BERT/tahmin UX yok.
- Ortak daysTogether başlangıç günü1, gelecekte0; Biz milestones dahil tüm yüzeyler aynı hesap. Küçük regresyon eklendi.
- Ayarlar kişiselleştirme yukarı/“Konular ve tercihler”; flirty sade toggle, alt süs panel yok; notification tekrar girişi/widget isim ayarı yok. Etkinlikler adı ve kısa kategori isimleri, gerekli veri/yasal/destek/teşekkür girişleri.
- iOS native UNUserNotificationCenter channel + izin/state/sistem Ayarları + tercih saatli yerel günlük hatırlatıcı ve çıkışta iptal. APNs token kaydı yok; Android Firebase servis akışı korunuyor. README Apple kaynak bağlantısı ve ücretsiz hesap notu eklendi.
- SessionAvatar mevcut DB fotoğraf resolver’ını oyun/soru yüzeylerinde kullanıyor; profil fotoğrafı büyütme→Değiştir açık aksiyonu. Görüntüleyici provider scope/başarısız fotoğraf fallback odaklı test ile düzeltildi.
- Game pre-start metadata katalog sayıları kaldırıldı, Konu/Karışık tüm satır tıklanır. Date budget single-select + kategoriler AND, konum bilinçli multi-select; üst nav tam genişlik. Saved plan ve list satırı DateIdeaArt kullanıyor. Dört belirsiz date başlığı presentation override ile düzeltildi, IDs korunuyor.
- Memory Planlardan aktar: mevcut kayıtlı planlar, düzenlenebilir title/date/location/category/date fotoğrafı. Broad window sahte tarih üretmez. Fotoğraf mevcut check_memory_media/janitor kuralları anı klasörüne bağladığından authenticated download→normal metadata-strip upload ile zorunlu güvenli kopya; plan-path doğrudan reuse desteklenmiyor.
- Son odaklı30 kontrol geçti (oyun/date dahil); ek6 iki-tema weekly tabs/plan import/history-evidence geçti ve kısa evidence4 kontrol geçti. İlk odaklı11 kontrolden10 geçti; fotoğraf scope/fallback düzeltmesi sonrası Settings3 kontrolü geçti. Analyze ilk kodda hata yok, kalan biçim/brace7 info temizlenecek. Swift native izin köprüsü typecheck geçti. Biçim/brace infos düzeltildi; son analyze bekliyor.
- Asset gerçekseed listesi25 konu/44 yolculuk/100date. On tekrar konu +44 özgün yolculuk +6date-category kavramı:60 gerekli ek semantik kompozisyon,10altılık BORDO→incele→GÜNEŞ grubu. tool/assets/unique_primary_v19.json plan/kabul/hash log; accept_unique_primary.py yalnız incelenen orijinali kopyalar. Grup1–10 iki tema kabul edildi (20 orijinal /60 özgün kavram). Güneş tekrarları, grup4 yedi hücreli yanlış düzen ve boş yanıtlar reddedildi; doğru altılı eşler incelendi. Tüm üretim tamamlandı; byte-exact orijinaller ve kaynak/hash kayıtları kabul edildi. İkinci kaynak sohbet https://gemini.google.com/app/8892d8228911e1e6 ; kabul kayıtlarında kaynak URL ve orijinal SHA ayrı tutuluyor. İlk grup8 harfli etiket denemeleri reddedildi ve pakete alınmadı. On konu +44 yolculuk+6date kimlikli resolver kaynakta hazır; verify_unique_primary.py --generate gerçek boyutları yazdı;20 kaynak SHA/dimension/44 yolculuk coverage kontrolü geçti. Konuş/Biz/Settings/avatar/history-evidence/prestart/topic/journey iki tema kontrolleri geçti; profil sheet scope ve legacy predict→match normalize edildi. Craft kaynak separator y=2137, ölçülmüş3% inset ile dışarıda tutuldu. iOS ON→OFF native hatırlatıcı sırası queue testiyle doğrulandı; geç dönen tercih yanıtı çıkış sonrası hatırlatıcıyı yeniden açamaz. Son4 native bildirim/kapalı uygulama doğru ekran kontrolü geçti. Tam flutter analyze temiz (No issues found); son analyze temiz; iki tema DateIdeas list/detail/saved-plan ve craft beyaz şerit önizlemeleri incelendi,2 Date QA ve2 seed uniqueness kontrolü geçti. Yeni Date testinde lazy-scroll/Navigator provider test kabuğu düzeltilip kontroller tekrar geçti. Android release build19 başarılı. APK label Atcha HS, applicationId app.atcha.atcha, 1.0.4/code19, aynı release sertifikası, production HTTPS backend ve debug=false doğrulandı;31 orijinal asset SHA pakette kaynakla aynı, ONNX yok. Desktop/son/Atcha-HS-1.0.4.apk teslim edildi; eski APK ayrı Atcha-eski-apklar klasöründe korundu. Android ilk denemesi disk dolunca durdu; yalnız VS Code updater/browser disk cache ve doğrulanmış build sonrası Gradle transforms temizlendi. Ek11 weekly/polish (iki tema,2x metin,ayrıntı barları,boş/hata,ortalanmış filtre) kontrolü geçti;6 mevcut golden yeni kabul edilen tasarıma güncellendi, ilgili önizlemeler incelendi. Son flutter analyze No issues found; diff whitespace temiz. Yeni APK teslimi doğrulandı; iPhone hâlâ18,19 release derleniyor.

## iPhone 1.0.4 (19) teslimi — tamamlandı

- Kesilen iOS release derlemesi aslında tamamlanmıştı (/tmp/atcha19-ios-build.log, BUILD SUCCEEDED); yeniden derlenmedi. Derleme sonrası kaynak değişikliği yok. Runner.app Info.plist 1.0.4 / 19 / app.atcha.atcha, deep/strict imza geçti.
- devicectl ile mevcut uygulamanın üstüne kuruldu (silinmedi); cihaz kaydı version=1.0.4 / bundleVersion=19. Açılış başarılı, Runner PID 5990 ~30 sn sonra hâlâ çalışıyor. Ekranlar otomatik gezilmedi.
- Kanıtlar: /tmp/atcha19-ios-{install,apps,launch,processes,processes2}.json; tool/.stack/ios-build19-verification.json. Android APK: ~/Desktop/son/Atcha-HS-1.0.4.apk (1.0.4/19, SHA-256 f5bda909…2bb1a3f).

Durum: 1.0.4 (19) Android ve iPhone teslimi tamamlandı; bekleyen kurulum adımı yok.

---

# Görsel uyum ve ekran sadeleştirme — 1.0.4+18 iPhone kurulumu ve açılışı doğrulandı (11 Ekim 2026)

## Bu turun planı / kesintide devam

1. Quiz/oyunlardaki yakut cam + pudra / bal-kehribar cam + krem görsel dilini referans al. Gemini webde en fazla 5–10 kavramlık gruplar üret; Konuş için ayrı, tek kompozisyonlu görseller üret. Yeni görseller konu/buluşma/yolculuklara semantik eşlensin. Kareyi ortalayıp yanları ayrı renkle doldurma; bütün görsel alanı tek kompozisyonla kaplansın. Orijinaller korunsun, içeriği silen maskeleme yok.
2. Konuş satırları: başlık ve kısa zaman bilgisi, yeni mesaj noktası yeterli. Cevap özeti/altbaşlık/reaksiyon/metin kalabalığını kaldır, detay sayfasına erişim korunsun.
3. Takvim tamamlanma: yeşil tik/çerçeve yerine tema renginde büyük nokta; küçük etkinlik noktası farklı kalsın. Erişilebilir tamamlanma etiketi korunsun.
4. Biz: gün sayısı önceki tasarıma yakın büyük; haftalık görsel büyüsün. Haftalık kart ve Takvimimiz düğmesinin tamamı normal iPhone ekranında görünsün; Yaklaşan bölümü kaydırma sonrası gelsin. Büyük metinde kaydırma ve taşmasız içerik korunsun.
5. Yalnız ilgili ekranlarda iki tema ve dar/büyük yazı kontrolü. Sürüm adı 1.0.4, build 18. Tek işçi/düşük öncelikle iOS derle/imzala; bağlı iPhone'a mevcut uygulama üzerine kur, sürümü/açılışı doğrula. Genel test/Android build yok.

## Bu tur tamamlanan kaynak işleri / kontroller

- Gemini web sohbeti: https://gemini.google.com/app/797eca02e3888ba3 . Altı kez beş kavram×iki tema, son grupta üç kavram×iki tema; Konuş için ayrıca iki tekli görsel. Toplam 34 kavram / 68 tema görseli. Yedi orijinal sahne sayfası ve iki tekli JPEG, `assets/atcha/catalog/scenes_1..7.jpeg` / `conversation_red|sun.jpeg`. Kitap/dinlenme/yürüyüş grubu geniş hücre oranı için yeniden üretildi; ilk uzun deneme kullanılmıyor.
- Yeni malzeme: bordo yakut/pudra cam, güneş bal-kehribar/krem cam. Dosyalara maskeleme veya arka plan silme yok. Flutter hücre kenarından %2 içeri girip tek sahneyi cover olarak bütün kutuya yayar; kenar dolgu rengi veya ortalanmış kare yok. `catalog_scene_data.g.dart` gerçek boyutlar, `catalog_build18_manifest.json` SHA/oran/kaynak kaydı. Eski üç atlas korunuyor ancak yeni pakete dahil edilmiyor.
- TopicArt, GuideArt, DateIdeaArt yeni sahneleri kullanıyor. Buluşma fallback'leri de aynı yeni aileye taşındı (müzik, yemek, kitap, üretmek, dinlenmek, yürüyüş dahil); oyun/quiz görselleri korunuyor.
- Konuş: ayrı tekli görsel, ince satırda sadece başlık/zaman/yeni mesaj noktası ve detay oku; cevap/metin/reaksiyon kalabalığı yok. Detaya erişim ve okunma takibi korunuyor.
- Biz: 64 px serif gün sayısı, 160 px yüksekliğinde tam kart genişliğinde sağlam master görsel, takvim hemen altında. İlk bölüm ekranın güvenli görünür alanına göre minimum yükseklik kullanır; Yaklaşan bölümü ilk ekranın devamında. Büyük yazıda içerik kesilmez, kaydırılabilir.
- Takvim: tamamlanan günlerde 9 px tema `roseDeep` noktası, tik ve yeşil çerçeve kaldırıldı. Etkinlik noktası 4 px, tamamlanma erişilebilir etiketi korunuyor.
- 10 odaklı kontrol geçti (takvim/Biz/görsel/Konuş); fotoğraf büyütüldükten sonra 6 takvim/Biz kontrolü yeniden geçti. İki tema, iPhone 12 ölçüsünde tam takvim düğmesinin nav üstünde kalması ve Yaklaşan'ın aşağıda olması; 2× takvim metni, gün/ay/boş durum, yeni mesaj semantiği ve okundu takibi doğrulandı. `docs/previews/v104-build18-*` incelendi. Genel test ve Android build yok.
- Backend/RPC değişmedi; BERT/ONNX önceki kararla ertelenmiş halde. İmzalama için mevcut Personal Team ve PUSH_ENABLED=false ayarı korunuyor.

## iPhone teslimi

- Düşük öncelikli tek işçili Xcode release build başarılı; deep/strict imza doğrulandı. Paketin Info.plist sürümü 1.0.4 / build 18; yedi yeni sahne sayfası, iki tekli Konuş orijinali ve iki haftalık master SHA'ları kaynakla aynı. ONNX dosyası yok.
- Mevcut uygulama silinmeden üstüne kurulum başarılı. Cihaz kaydı `version=1.0.4`, `bundleVersion=18` doğrulandı. iPhone 12 / 00008101-001115563E3A001E / app.atcha.atcha.
- İlk açılış ekran kilidi nedeniyle engellendi. Kullanıcı kilidi açtıktan sonra uygulama başarıyla başlatıldı; sonraki süreç sorgusunda çalışmaya devam ettiği doğrulandı (PID 4498). `tool/.stack/ios-build18-verification.json` ve `ios-usb-release.json` kayıtları açılış doğrulamasıyla tamamlandı.
- Kanıtlar: /tmp/atcha18-ios-build.log, ios-install.json, ios-apps.json, ios-launch.json; başarılı açılış /tmp/atcha18-ios-launch-unlocked.json ve süreç /tmp/atcha18-ios-processes-unlocked.json. Paket yolu build18-verification kaydında. 10 odaklı test ve son 6 takvim/Biz kontrolü başarılı; kaynak analizindeki tek gereksiz varsayılan argüman kaldırıldı ve weekly dosyası yeniden analizde temiz. Whitespace kontrolü temiz.
- Fiziksel telefonda bütün ekranlar otomatik gezilmedi; iki tema ekran önizlemeleri/testler incelendi, native imza/paket/kurulum/sürüm doğrulandı. Kullanıcı uygulamayı kendisi test edecek. Android APK bu tur yeniden derlenmedi.

Durum: bütün istenen kaynak/görsel işleri ve **1.0.4 (18) iPhone kurulumu ve açılış kontrolü tamamlandı**. Kullanıcının telefonda deneyebilmesi için hazır.

---

# iPhone kurulumu ve açılış doğrulandı — 1.0.4+17 (11 Ekim 2026)

Kullanıcı sürüm adını açıkça **1.0.4** olarak düzeltti. Yeni paket 1.0.4+17;
önceki kurulu 1.0.14+16'nın üstüne aynı bundle id ile kuruldu, uygulama silinmedi.
Mac donması uyarısı sürüyor: genel tarama ve paralel/ağır derlemeler yok;
nice 20 ve Xcode -jobs 1. İstenen işlerin ardından iPhone kurulumu tamamlandı.

## Yapılanlar ve teslim durumu

- Keşfet başlığı/açıklaması kaldırıldı; ilk gereksiz bölüm boşluğu da alındı.
- Konu kartları 1.65 oranında kısa pencere; konu seçimi ve kişiselleştirme aynı
  semantik görseli kullanıyor. Konuş üstüne çift sohbet balonu görseli eklendi,
  filtre etiketlerinin 44 px dokunma alanındaki hizası ortalandı.
- Biz çift kimliği/gün sayısı kompakt satıra alındı; haftalık master görsel
  108×72 pencerede içeriğini koruyor. Takvimimiz düğmesi haftalık kartın altında.
- `lib/features/us/calendar/` ve `/us/calendar` eklendi. Ay değiştirme, gün
  seçimi, gerçek soru başlıkları, tamamlanan oyun/yolculuklar, eklenen anılar,
  günlük soruların tamamlanma işareti ve seri var. Gün kayıtları 100'er sayfalanır;
  yükleniyor/hata/tekrar dene/boş/partner yok durumları var, ağ süresi 20 sn.
- `20261011003000_couple_calendar.sql` production'a uygulandı (tek yeni migration; seed/reset yok).
  Auth/çift izolasyonu, reveal kapısı, seri/gün boşluğu, anı eklenme tarihi,
  tarih sınırı ve sayfalama PGlite içinde geçti (`tool/weekly/verify-calendar.mjs`).
- Gemini webde ilk atlas denemeleri yanlış etiket üretti; bunlar kullanılmadı.
  Son yazısız 5×5 BORDO/GÜNEŞ orijinalleri `assets/atcha/catalog/` içinde,
  25 kavram×2 tema. Sınırlar ve açık hava için ek 4×2 orijinal de dahil edildi: çitli bahçe, bisiklet, piknik, yürüyüş. Toplam 28 kullanılan kavram×2 tema; eski sınırlar/yüzük hücresi kullanılmıyor.
  Kaynak sohbet: https://gemini.google.com/app/755ddb4be23c5240
- pubspec ve iPhone cihaz kaydı **1.0.4+17**. Kurulum başarılı; `devicectl info apps` ile version=1.0.4 / bundleVersion=17 doğrulandı.
- Kontroller/önizlemeler: 6 dar kapsamlı takvim/Biz/görsel widget kontrolü geçti. İki tema, 2× metin, boş gün, ay geçişi ve standart iPhone ölçüsünde haftalık kart + takvim düğmesinin görünmesi doğrulandı. docs/previews/v104-build17-* dosyaları incelendi.
  Genel test, Docker, paralel ağır build yapılmıyor; Mac disk boşluğu ~3 GiB. Kaynak analizi temiz.
- Gerçekte kullanılan oyun konu seçimi `_PackTile` da yeni TopicArt'a geçirildi; eski, kullanılmayan PackChoiceCard ile karıştırılmadı. Seçim/başlatma ve Keşfet kontrolleri geçti (2 mevcut odaklı test).
- iPhone bağlı/paired doğrulandı. Mac boş alanı <1 GiB olduğu için yalnız
  yeniden üretilebilir `build/app` Android çıktıları kaldırıldı; Desktop/son APK
  ve 16 numaralı build mapping arşivi korundu. Boş alan ~2.2 GiB.
- iOS 1.0.4+17 config/build başarılı. Son görsel kontrolde bordo takvim okları/işaretleri için paper ink + koyu yeşil seçildi; iOS incremental son derleme başarılı, imza doğrulandı ve install başarılı. İlk açılış ekran kilidi nedeniyle reddedildi; kullanıcı kilidi açtıktan sonra uygulama başarıyla başlatıldı ve çalışan süreç doğrulandı (PID 3992).
- Son bordo önizleme yeniden kontrol edildi; ay okları ve tamamlanma işaretleri
  artık kontrastlı. Güncelleme hareketi ağ hatasında kapanır, hata tekrar dene
  durumunu provider yönetir. Görsel orijinal/hash/grid kayıtları
  `tool/assets/catalog_v104_manifest.json` içinde.

## Son kontroller / devam noktası

- İki tema + büyük metin + takvim ay/gün/boş durum + Biz kartı ilk ekran:
  6 yeni widget kontrolü ve 2 mevcut Keşfet/konu-seçimi kontrolü geçti.
  Son bordo kontrast önizlemesi yeniden üretildi ve incelendi.
- Kaynak analizinde hata/uyarı yok; whitespace kontrolü temiz.
- Production calendar RPC migration 030 uygulandı. PGlite izolasyon, reveal,
  seri/boşluk, anı eklenme günü, tarih sınırı ve 100'lük sayfalama doğrulandı.
- iOS native release derleme başarılı; deep/strict imza doğrulandı.
  Üç yeni atlas ve iki haftalık master paket içinde kaynakla birebir SHA eşit.
  BERT/ONNX ertelenmiş durumda; paket model dosyası taşımıyor (boş eski klasör kalabilir).
- iPhone'a mevcut uygulama üzerine **1.0.4 (17)** kuruldu; cihaz sürüm kaydı doğrulandı.
  Kilit açıldıktan sonra açılış başarılı; PID 3992 sonraki süreç sorgusunda çalışmaya devam ediyor.
  `tool/.stack/ios-build17-verification.json` ve `ios-usb-release.json` güncellendi.
  iPhone: 00008101-001115563E3A001E / app.atcha.atcha.
- Kayıtlar: /tmp/atcha17-ios-build-final.log, ios-install.json, ios-launch.json,
  ios-apps.json; son açılış /tmp/atcha17-ios-launch-unlocked.json ve
  /tmp/atcha17-ios-processes-unlocked.json; paket yolu ios-build17-verification.json içinde.
- Bu tur Android APK yeniden derlenmedi; Desktop/son'daki önceki 1.0.14+16 APK
  korunuyor. Kullanıcı bu tur iPhone kurulumu istedi. Android'i güncellemek istenirse
  aynı kaynakla 1.0.4+17 build al; eski build scriptinin sürüm alanlarını düzelt.
- Fiziksel telefonda bütün ekranlar otomatik gezilmedi; kurulum + cihaz sürümü
  ve açılış/çalışan süreç doğrulandı. Kullanıcı güncel uygulamayı test edecek.

## Plan / kesinti olursa devam sırası

1. Keşfet üstündeki Keşfet başlığını ve “Canınız ne isterse...” açıklamasını
   kaldır; içerik güvenli üst boşluktan başlasın, profil/bildirim erişimi kalsın.
2. Konu kartlarını küçük, tutarlı görsel pencerelerine geçir; arka planlı ve
   şeffaf assetleri aynı tema yüzeyinde sun. Keşfet konu seçicisi de eski ikon
   yerine konuya ait görselleri kullansın.
3. Gemini webden belirgin, semantik eşleşen yeni konu/buluşma/yolculuk görselleri
   ve konuşma/takvim görseli üret, orijinalleri koru. İki tema ve ilgili alanların
   eşleştirmelerini tek katalogda belgele; alakasız fallback'i azalt.
4. Konuş üstüne tema uyumlu Atcha görseli koy; üst gezinme satırının üst/alt
   boşluğunu eşitle. Boş/hata ekranı ve mevcut yönlendirmeleri koru.
5. Biz ilk ekranını kompakt yap: çift kimliği/gün sayısı ve Bu hafta biz kartı
   normal telefon viewportunda kaydırmadan bütünüyle görünsün. Büyük yazıda
   içeriği kesmek yerine kaydırılabilsin. Kart altında takvim assetli buton.
6. Ayrı takvim sayfası: ay gezinmesi, gün seçimi, o gün eklenen anılar ve
   açılmış soru/oyun/yolculukların gerçek kayıtları, doğru detay rotaları.
   Günün soruları tamamlanınca gün işareti; streak yalnız tamamlanan günlük
   etkinliklerden hesaplansın, geleceğe/sadece etkinlik var diye seri uydurma.
   Var olan repo/RPC varsa kullan; yoksa çift izolasyonlu dar kapsamlı yeni RPC.
7. Yalnız değişen alanlarda iki tema/dar ekran, takvim gün/seri ve hata kontrolleri;
   asset eşleşmeleri ve release 1.0.4+17 doğrulansın. iOS derle/imzala, mevcut
   iPhone üzerine kur ve aç, cihaz sürümünü doğrula. Her adımı bu başlıkta güncelle.

Durum: bu turdaki görsel/düzen/takvim işleri ve 1.0.4+17 iPhone kurulumu tamamlandı.
Açılış ve çalışan süreç kontrolü tamamlandı; bekleyen kurulum adımı yok. Aşağıdaki teslimler tarihsel.

---

# Biz uyum görünümü — Android/iOS teslim tamamlandı, BERT ertelendi (11 Ekim 2026)

Kullanıcının son talebi bu bölümdeki planın önceliğini belirler. Yüzde 3 kullanım
bütçesi nedeniyle yalnız bu değişikliklere odaklanılacak; genel test paketi yok.
Android teslimi 1.0.14+16; bu işin başında telefon sürümü 1.0.14+15. Son mesajdaki “1.0.4” geçmiş sürüm adıyla
çakışıyor; kurulu uygulama daha eski sürüme düşürülmeyecek. Yeni teslimin sürümü
ve derleme sonucu aşağıya açıkça yazılacak; kaynak değişikliği teslim sayılmaz.

## Uygulama planı / başka agent için devam sırası

1. Haftalık karttaki connectedMoment görselinin silinmiş iç alanını incele.
   Orijinal görseli bul; içeriği koruyan mevcut sağlam görsel/orijinal sunumunu
   kullan. Tüm art kütüphanesine toplu maskeleme uygulama.
2. “131 ortak cevap · 29 oyun · 2 yolculuk” düz rapor satırı yerine tema uyumlu
   büyük sayı + kısa etiketli üç görsel sayaç kullan; sıfır sayıları da anlaşılır
   sun. Dar ekran ve büyük yazıda taşma olmasın.
3. Haftalık detayda tek yuvarlatılmış dağılım barı: kesin aynı seçim yeşil,
   kesin farklı seçim kırmızı, açık uçlu cevaplar gri/nötr. Yüzdeler gerçek
   sayılardan hesaplansın; veri yokken tam nötr bar ve boş durum gösterilsin.
   Aynı/farklı/açık uçlu adetleri renk dışında yazıyla da okunabilsin. Bordo ve
   Güneş için red_green ailesinin sage/rose tonlarına uygun renkler seç.
4. “Her cevap ... küçük bir fırsat” metnini ve “Haftamıza küçük bir bakış”
   bölümünü kaldır. Yerine bağımsız “Etkinlik bazlı uyum” ve “Konu bazlı uyum”
   açılır başlıkları koy. Her biri tek dokunuşta tüm satırları ve küçük barlarını
   açsın; konuların içinde ikinci açılır katman olmasın. Oynanmamış etkinlik ve
   cevaplanmamış aktif konu da 0 ve nötr barla yer alsın.
5. Backend mevcut format verisi yalnız oyun sayısı içeriyor: format bazında
   same/different/open_text cevap sayılarını doğru hesaplatarak API'ye ekle.
   Aktif konu/etkinlik kataloğunu sıfır satırlarla birleştir. Geçmiş raporu
   değiştirme; eski raporda eksik etkinlik dağılımını uydurma, nötr/eksik göster.
6. BERT koordinatörünü çalıştırmayı bırak; “Yazdıklarımızdaki benzerlikler”,
   metin benzerliği switch'i ve benzer/farklı tahminlerini UI'dan tamamen kaldır.
   Önceki onaylar olsa bile yeni çıkarım yapılmasın. Açık uçlular eski model
   sonucundan bağımsız daima nötr. Model/ONNX paketi teslimden çıkarılabilecekse
   çıkar; kaynak/model geçmişini silmek gerekmez. BERT sonraki sürümlere ertelendi.
7. Yalnız değişen alanlarda analyze ve odaklı tema/boş veri/tek tık testleri;
   gerekirse iki tema önizlemesi. Backend migration doğrulanıp üretime uygulanmalı,
   yoksa etkinlik barı tamamlandı denmemeli. Release APK derle, sürüm/imza/ZIP
   doğrula ve ~/Desktop/son içinde yalnız son APK'yı bırak. USB iPhone teslimi
   ayrıca istenirse yeni derleme/kurulum gerekir; eski APK/iPhone bu değişiklikleri
   kendiliğinden almaz. Her adımın gerçek sonucunu bu bölümde güncelle.

## Bu isteğin durumu

- Kullanıcının Mac donması uyarısı: genel tarama/test ve paralel derleme yok;
  işler düşük öncelikle, APK tek Gradle worker / en fazla 1GB Java heap ile.
- Uygulama kaynakları düzenlendi: ortak cevap/oyun/yolculuk ayrı sayı kartları;
  tek aynı/farklı/açık uçlu barı; tek katmanlı etkinlik ve konu ayrıntıları;
  istemediği iki açıklama ve benzerlik ayar bölümü kaldırıldı.
- Assets_raw/1v3.jpeg ve 2.jpeg sağlam: haftalık kart için aynen kopyalanıp
  rounded görsel penceresinde kullanıldı. İç cam detaylarını silen renk
  keying'i bu kartta artık yok; orijinaller üzerinde piksel düzenleme yapılmadı.
- BERT uygulama koordinatörü kaldırıldı, model asset bildirimi ve iki ONNX
  bağımlılığı çıkarıldı. Ertelenen kaynak ve test tool/weekly/deferred altında
  .dart.txt olarak korundu; ileride yeniden değerlendirilir, bu sürüm çalıştırmaz.
- 029 weekly_alignment migration hazır: aktif konu/etkinlik sıfır satırları,
  açılmış kesin seçim dağılımı ve nötr açık uçlu adetleri. Eski uygulamaların
  inference RPC'leri de boş/false dönecek; eski rapor/soru/cevaplar silinmez.
  İzole PostgreSQL motorunda 029 kontrolü geçti: sayılar, sıfır konu/etkinlik,
  arşiv değişmezliği, yetki ve eski çıkarımın kapatılması.
- Yeni paket adı **1.0.14+16**: görünür sürüm aynı, build artırıldı; eski
  telefondaki +15'in üzerine güncellenebilir. Android final teslimi aşağıda.
- Odaklı Flutter kontrolleri: 6 geçti (iki tema golden, tek katmanlı detay,
  açık uçlu gri dağılım, 320px/2x yazı boş hafta, hata/eşleşmemiş hesap,
  mevcut widget metadata ve rapor rotası). Değişen Dart dosyalarında analyze temiz.
  İki tema görsel olarak incelendi; barın boyanma yüksekliği düzeltildi.
- Yalnız 029 migration üretime başarıyla uygulandı; seed/reset yapılmadı.
  APK derlemesi düşük öncelikle tek worker / 1GB heap; son tur Java 1 işlemci
  sınırıyla. İlk adayda Android local.properties'ten eski build 15 kaldığı
  metadata kontrolünde görüldü; teslim edilmedi. Yerel build ayarı 16 düzeltildi;
  son görsel pencere ve metadata ile final tur başladı.
  Genel test paketi ve model çıkarımı çalıştırılmadı.
- Son görsel 3:2 pencere: iki formun tamamı görünür, içeriğe/şeffaflığa işlem yok.
  Segmentlerin gerçek boyanmış yükseklik/genişlikleri ve sıfır konunun tek tıkla
  açılması da odaklı testte doğrulandı; 6 kontrol tekrar geçti. Önizlemeler:
  docs/previews/v1014-build16-weekly-red.png ve -yellow.png.
- Önceki BERT kayıtları aşağıda tarihsel kayıt olarak korunur, yeni hedef değildir.

## Final teslim / devam edecek agent için kesin durum

### iOS +16 kurulumu tamamlandı (11 Ekim 2026)

- Kullanıcı “iosu da güncelle” dedi. iPhone 12 kabloyla bağlı, paired,
  geliştirici modu açık; aynı app.atcha.atcha üzerine güncelleme yapılacak.
- Mac yükü kısıtı korundu: sırayla, nice 20 ve Xcode -jobs 1; genel test yok.
  Flutter release config/Pods yenilemesi ve Xcode Release derlemesi başarılı.
- Runner.app sürümü 1.0.14 / build 16, app.atcha.atcha; codesign deep/strict
  doğrulaması geçti. Paket içinde weekly_bert/model ve ONNX kalmadığı, iki
  orijinal Biz görselinin kaynak baytlarıyla eşleştiği doğrulandı.
- devicectl ile mevcut uygulamanın üzerine kuruldu, kaldırılmadı. Açılış başarılı;
  cihaz uygulama listesinde 1.0.14 / 16 ve çalışan Runner PID 3285 doğrulandı.
  Yeni Biz kartları/barları ve BERT ayarının kaldırılması iOS paketine de dahil.
- Önceki USB imzalama/üretim backend ayarları korundu. Geniş ekran/akış testi
  yapılmadı; bu tur doğrulama derleme, paket/imza, kurulum ve süreç açılışıdır.
- Kanıtlar /tmp/atcha-build16-ios-{config,build,install,launch,apps,processes}.log
  ve .json çıktıları; tool/.stack/ios-build16-verification.json ve güncel
  tool/.stack/ios-usb-release.json. Android son APK teslimi değişmedi.

- **Android 1.0.14+16 teslim edildi:**
  `/Users/selmanyilmaz/Desktop/son/Atcha-HS-1.0.14.apk`; son klasöründe tek APK.
  Eski +15 kopyası silinmeden tool/.stack/releases/1.0.14-build15 altında saklandı.
- Son derleme başarılı (3m52s); 85.853.507 byte (~81,9 MiB), eski ~211 MiB'den
  küçüldü. SHA-256:
  `31a5ad2db6e75535740f859d35a89f8895e2010aec4d1a64c35b7a6ab2864f6c`.
  Paket app.atcha.atcha / versionName 1.0.14 / versionCode 16; aynı release
  sertifikası, ZIP CRC, model/ONNX yokluğu ve iki orijinal görselin birebir
  baytları doğrulandı. Teslim kopyasının SHA'sı ve klasörde tek APK oluşu doğrulandı.
- Güncel veride tüm aktif etkinlikler/konular tek dokunuşta görünür; cevap yoksa
  nötr boş bar. Geçmiş rapor değişmez: eski format satırında dağılım tutulmamışsa
  uydurulmaz, nötr bar ve açıklama gösterilir. Eski açık uçlu model verdict'leri
  yeşil/kırmızı sayılarına eklenmez; gri açık uçlu adedine dönüşür.
- Kaynaklar, altı odaklı Flutter kontrolü ve izole SQL kontrolleri tamamlandı;
  yeni APK bağlı gerçek Android cihazda dolaşılarak denenmedi. Genel test paketi
  çalıştırılmadı. Android'in soru/cevap/mesaj/push akışı bu istekte değiştirilmedi.
- **iPhone da 1.0.14+16'ya güncellendi ve açıldı:** yukarıdaki kurulum kaydı
  Android teslimi sırasında kalan iOS adımını tamamladı. Kullanılan ayarlar:
  tool/.stack/ios-client-defines.json, Runner workspace/scheme Release,
  tool/.stack/ios-usb.xcconfig; nice 20 ve xcodebuild -jobs 1. Cihaz
  00008101-001115563E3A001E / wired / developer enabled / paired.
- Gelecek sürümler: BERT veya başka metin analizi şimdilik rafa kaldırıldı.
  Tekrar açılması ayrı ürün kararı, doğruluk/izin çalışması ve yeni migration
  ister; eski koordinatör/consent UI kendiliğinden geri konmamalı. iOS widget
  ve diğer önceki backlog işleri bu dar kapsamda ele alınmadı.
- Kayıtlar: /tmp/atcha-week-bars-{tests,analyze,sql,deploy,apk-build}.log;
  tool/.stack/apk-week-bars-verification.json;
  tekrar Android teslim araçları tool/.stack/build-apk-week-bars.py ve
  verify-apk-week-bars.py. Yeni agent önce bu başlığı ve son kullanıcı talebini
  okusun; eski 1.0.14+15 / BERT metinleri tarihsel kayıtlar, aktif hedef değildir.

---

# Atcha HS 1.0.14 — sade haftalık Biz / yerel BERT (2026-10-11)

Sürüm **1.0.14+15**; kullanıcının istediği sürüm adı korunuyor.
Android teslimi tamamlandı: **`~/Desktop/son/Atcha-HS-1.0.14.apk`**.
Klasörde yalnız bu APK var; eski APK silinmeden yerel arşive taşındı.
Önceki 1.0.4 kaydı aşağıda.

## iPhone güncellemesi — 11 Ekim 2026

- Bağlı iPhone 12'ye **1.0.14+15**, mevcut `app.atcha.atcha` uygulamasının
  güncellemesi olarak kuruldu; uygulama kaldırılmadı.
- CocoaPods bileşenleri yeniden kuruldu; Xcode Release derlemesi başarılı.
  Ürünün sürümü/build'i, kod imzası ve gömülü BERT modelinin SHA değeri doğrulandı.
- devicectl kurulumu ve açılışı başarılı; cihazdaki uygulama listesi 1.0.14 / 15
  gösteriyor, açılan Runner işlemi 2254 ayrıca çalışan işlemlerde doğrulandı.
- Mevcut USB imzalama/üretim backend ayarları korundu. Android teslim APK'sı
  `~/Desktop/son/Atcha-HS-1.0.14.apk` değişmedi.
- Kullanıcı sevgilisiyle soru → cevap → bildirim → doğru ekran zincirinin
  düzgün çalıştığını bildirdi; bu gerçek kullanım beyanı inceleme kanıtına eklendi.
  Yeni yerel model çıkarımı, widget ve Pazartesi raporu bu kurulumda ayrıca
  uçtan uca denenmedi. Genel test paketi çalıştırılmadı.
- Yerel kayıtlar: `/tmp/atcha-v1014-ios-build.log`, `ios-install.json`,
  `ios-launch.json`, `ios-apps.json`, `ios-processes.json` (aynı v1014 öneki).

## Yapılanlar

- Haftalık Biz, Bordo/Güneş temalarının mevcut PaperCard/GlassSurface ve
  Atcha görselleriyle kısa bir birliktelik özeti oldu. Gün grafikleri,
  yüzdeler, renkli dağılım çubukları ve oyun grafikleri kaldırıldı.
- Ana kartta ortak cevap/oyun/yolculuk tek satır ve kısa cevap özeti var.
  Oyun adetleri ve konu detayları isteğe bağlı kapalı bölümde;
  geçmiş haftalar ve benzerlik ayarı da kapalı, sayfa uzun bir rapor değil.
- Pazartesi sıfırlanması, haftalık arşiv ve kesin rapora açılan bildirimler
  korundu. Eski raporlar da yeni sade sunumla gösterilir.
- Llama ve ücretli Hugging Face inference tamamen bırakıldı. Eski model
  cron işi/global metin kuyruğu kaldırıldı; Edge uç noktası 410 döndürüyor.
  HF_TOKEN/HF_WEEKLY_MODEL sunucu secret'ları ve yerel geçici HF dosyası silindi.
- Türkçe destekli Sentence-BERT/DistilBERT tabanlı DistilUSE v2, quantized ONNX,
  WordPiece tokenizer ve yayıncının tam 512 Dense/Tanh projeksiyonu uygulamaya
  gömüldü. Telefon CPU'sunda arka plan kuyruğunda çalışır; token/ücret/model
  indirme gerekmez. Kaynaklar, lisans ve SHA değerleri assets/models/weekly_bert'te.
- Yalnız güncel haftanın iki kişiye açılmış cevapları ve karşılıklı izin;
  cevaplar model sağlayıcısına gönderilmez. Atcha sunucusuna yalnız item id
  ve sınırlı benzer/farklı/belirsiz sonucu yazılır. Başka çift, mühürlü soru,
  iptal edilmiş izin ve arşivlenmiş hafta için sonuç kabul edilmez.
- BERT çıktısı **metin benzerliği tahmini**, kesin fikir birliği/ilişki puanı
  değil. Kısa, olumsuz, kesilmiş veya belirsiz cevaplarda yorum yapılmaz;
  model hatası bir fikir ayrılığına dönüştürülmez. Kesin seçenek eşleşmesi ayrı.
- Yeni haftalık RPC'ler 20 saniyede zaman aşımına gider; hata yeniden denemeye
  açılır. Eşleşmemiş hesap haftalık sayfaya girerse sonsuz yükleme yerine açıklama var.

## Doğrulama / yayın

- Üretime yalnız **028 local_bert** migration uygulandı; seed/reset yok.
  Eski model işi kapatıldı ve HF secret'ları kaldırıldı.
- Gerçek modelle sentetik Türkçe deneme: benzer cümle 0.9162, ilgisiz cümle
  0.2073; olumsuz cümle 0.8818 verdiği için uygulama koruması bu durumda
  belirsiz bırakır. Türkçe token id'leri yayıncının referansıyla birebir kontrol edildi.
- İzole gerçek PostgreSQL'de 027+028 migration ve veri/yetki kontrolleri geçti:
  çift izolasyonu, açılma/izin/güncel hafta kuralları, tekrar yazmama,
  arşiv/mühürlü cevap koruması ve dış kuyruk kaldırılması dahil.
- Flutter analyze temiz. Yalnız değişen alanlar kontrol edildi: iki tema,
  320px/2x yazı, hata/eşleşmemiş hesap, kesin rapor rotası, metin korumaları.
  Sekiz odaklı kontrol geçti; tam eski test paketi çalıştırılmadı.
  Hosted yeni RPC üyelik olmadan 401, kaldırılan dış kuyruk 404 döndürüyor.
  APK 1.0.14 / code 15, mevcut release sertifikasıyla imzalı; ZIP bütünlüğü,
  gömülü BERT model/tokenizer SHA değerleri ve arm64 ONNX kitaplığı doğrulandı.
  APK içinde HF token örüntüsü bulunmadı. Derleme BUILD SUCCESSFUL (7m14s).
  Dosya: 221.415.739 byte (~211 MiB); BERT uygulamaya gömülü olduğu için büyüdü.
  SHA-256: `935dbe5559aab5b31df713a68dcb06b637d793d0e765db4e8c71c4985f5ef604`.
  Kopya akışı bu SHA ve dosya boyutuyla kontrol edildi.
  Önizlemeler: docs/previews/v1014-weekly-red.png ve v1014-weekly-yellow.png
  (sentetik örnek haftalık veriler).
- Derleme alanı için eski iOS geçici ara dosyaları ve build/ios çıktıları temizlendi;
  kaynaklar ve telefona kurulmuş imzalı 1.0.4 ürününün DerivedData kopyası korundu.
  İlk APK denemesi disk doluluğunda durdu; test önbellekleri ve yeniden üretilebilir
  Xcode/CocoaPods önbellekleri temizlendi, derleme tek worker / 1GB heap ile yenilendi.

## Kalanlar / gerçek sınırlar

- Yerel BERT için uygulama açık olmalı ve iki kişi ayarı açmalı; app kapalıyken
  sunucuda metin analizi yapılmaz. Hafta kapanışı o an hazır tahminleri arşivler.
- Bağlı Android cihaz yok; gerçek cihazda tüm akışları elle dolaşma yapılmadı.
  İnternet kesilince anlaşılır hata/yeniden deneme gösterilir; çevrimdışı bulut
  verisini başarıyla yüklemiş gibi gösterme yok.
- iPhone kurulumu artık **1.0.14+15**; yukarıdaki 11 Ekim kaydı APK teslimi
  sırasında kalan iOS kurulum işini tamamlıyor. Yeni native model iOS 16+ ister;
  CocoaPods statik bağlama ve cihaz kurulum/açılış kontrolü geçti. Telefon
  üstünde gerçek cevaplarla model çıkarımı doğrulaması hâlâ ayrı bir kontroldür.
- iOS widget uzantısı ve Apple Personal Team dış push kısıtı önceki kayıttaki gibi.

---

# Atcha HS 1.0.4 — haftalık Biz ve görsel geçiş (2026-10-10)

Sürüm **1.0.4+14**. 1.0.3 kapanışı ve USB kurulumu aşağıda korunuyor.
Android teslimi tamamlandı: `~/Desktop/son/Atcha-HS-1.0.4.apk` (klasörde tek APK).
iPhone 12’ye aynı uygulamanın güncellemesi olarak **1.0.4+14** kuruldu ve açıldı.

## Yapılanlar

- Bildirim solda; profil/Biz ayarları sağda, güvenli kenarlardan içeride.
  Biz altındaki ikinci Ayarlar bağlantısı kaldırıldı.
- Rehberler görünen metinlerde **Yolculuklar** olarak yenilendi (TR/EN).
  Liste, keşfet kartı ve detay ekranları onaylı yolculuk kapaklarını kullanıyor.
- Konular tek grid; ortalı Tümü/Sorular/Quiz/Oyunlar filtreleri, içerik sayıları.
  Soru ve yolculuk içermeyen konular gizleniyor; canlı içerik silinmedi.
  Tekrarlanan Hafif etiketleri konu kartı ve detaydan kaldırıldı.
- Dekoratif renkli Fluent/Noto emojileri ortak ArtObject/AtchaLottie sunumundan
  kaldırıldı; uygulamanın tema renkli çizgi ikonları kullanılıyor.
- Size göre ekranına Atcha görseli, daha okunaklı tercih kartları ve konu
  görselli seçimler eklendi. Anı listesi ve ilk altı fotoğrafın imzalı URL'si
  uygulama açıkken önceden yükleniyor; galeri sorgusuna uygun DB indeksi var.
- Gemini webden **16 yeni görsel** indirildi: Günlük/Para/Aile ve
  Oyun/Müzik/Üretmek/Okumak/Dinlenmek, her biri Bordo/Güneş.
  JPEG orijinaller, 2048 kare PNG masterlar ve SHA manifesti korundu;
  1440 kare optimize WebP türevleri runtime'a eklendi (ids 81–96).
  Buluşma eşleştirmeleri semantik art anahtarını önceliklendiriyor;
  tenis artık zar görseline düşmüyor. 1.0.3 masterları değiştirilmedi.
- Android OS bildirimlerine Atcha'nın iki cam taşı biçimindeki küçük simgesi
  ve marka rengi açıkça atanıyor; Launcher ve iOS app icon kaynakları mevcut.

## Haftalık Biz

- Çiftin saat diliminde Pazartesi–Pazar. Yalnız iki kişinin açılmış cevapları
  sayılır; mühürlü cevaplar ve yalnız tek kişinin verdiği cevaplar dahil değil.
- Gün grafiği; ortak cevap/bitmiş oyun/yolculuk sayıları; oyun türü adetleri;
  aynı/farklı seçim dağılımı; açılabilir konu bazlı karşılaştırmalar.
- Yeni hafta otomatik boş başlar; biten haftanın değişmez özeti arşivlenir.
  Geçmiş haftaların raporları Biz'den açılır. Kapanış işi tekrar çalışınca
  çoğaltmaz; sonraki çalışmalarda kaçırılan haftaları da tamamlar.
- İki kişiye “Haftalık raporunuz hazır” bildirimi; hedef tam rapor UUID'si.
  Görülünce mevcut bildirim tamamlama akışıyla kutudan kalkar.
- Android orta widgetta Bu hafta, ortak cevap/oyun/aynı/farklı sayıları;
  uygulama/pulse güncellemeleri ve FCM'de yalnız kapalı sayı şemasıyla yenilenir.
  Eski haftanın widget sayıları süre dolunca sıfırlanır; widget Biz haftasına açılır.
- Açık uçlu metinler ayrı ve tahmin olarak gösterilir. İki kişi de uygulamada
  izin vermeden dış modele gönderilmez. Yalnız açılmış soru/cevap metni gider;
  profil kimlikleri, sohbet mesajları, fotoğraflar payload'da yer almaz.
  Llama 3.3 70B entegrasyonu sunucu tarafında; anahtar gitignored dosyada ve
  Supabase secret'ta, Flutter/APK'da yok. HTTP hata/prose/bozuk JSON durumunda
  uydurma fikir birliği yerine “yorumlanmadı” kalır.

## Yayın ve doğrulama

- Üretime yalnız **027 weekly_reports** ileri migration uygulandı; seed/reset yok.
  push-dispatch ve weekly-semantics Edge işlevleri yayımlandı.
- İzole gerçek PostgreSQL motorunda migration ve sentetik verilerle:
  saat dilimi/hafta sınırı, açılma kuralı, Kim Daha ters-perspektif kıyaslaması,
  karşılıklı izin, worker yetkileri, başka çiftin raporuna erişememe,
  değişmez/idempotent arşiv ve iki kesin bildirim hedefi geçti.
- Edge'de 15 odaklı kontrol geçti: hatalı model cevabı, servis kesintisi,
  veri sınırı, bildirim simgesi ve haftalık widget metadatası dahil.
- Haftalık ekran ve widget/rota kontrolleri, konu/tercih/yolculuk yerleşimleri
  iki tema ve 320px/2x yazıyla kontrol edildi; 21 odaklı Flutter kontrolü geçti; tam eski test paketi çalıştırılmadı.
- Hosted OpenAPI yeni RPC'leri gösteriyor; kimliksiz rapor isteği ve cron
  anahtarsız model işçisi 401 ile reddediliyor.

Android APK: paket `app.atcha.atcha`, sürüm 1.0.4 / code 14; release imzası, ZIP CRC,
16 yeni runtime görseli ve HF anahtarı/dev sign-in marker bulunmaması doğrulandı.
SHA-256: `902536469e752de22ae26cc631329fbf2c38f73ba9cc6368c9c88e0bb7c83be5`.
Eski APK gitignored `tool/.stack/releases/` içine taşındı.

İPhone: Xcode Release derlemesi başarılı; imzalı ürünün Info.plist sürümü
1.0.4 / build 14 ve codesign doğrulaması geçti. devicectl kurulumu ve
`app.atcha.atcha` açılışı başarılı. Kurulan imzalı ürün:
`/Users/selmanyilmaz/Library/Developer/Xcode/DerivedData/Runner-ehtjcgbiiubwwfdxkybrajxdmhpk/Build/Products/Release-iphoneos/Runner.app`.
USB yapılandırmasında PUSH_ENABLED=false; üretim entitlement dosyası korunuyor.

Görsel önizlemeler: `docs/previews/v104-ui.png` (örnek haftalık veriler) ve
`assets/generated/atcha_1_0_4/preview.png` (Gemini görselleri).

## Gerçek engeller / kapsam sınırı

- Hugging Face'in sentetik Llama denemesi **402: kredi yetersiz** döndü.
  Kullanıcıya kredi ekleme sorusu iletildi; yanıt bekleniyor. Metin sınıflandırma
  entegrasyonu hazır fakat krediler açılmadan canlı yorum ürettiği söylenemez.
- Widget Android içindir. iOS native widget uzantısı henüz yok. Ücretsiz
  Apple Personal Team USB sürümünde APNs/Associated Domains desteklenmiyor;
  uygulama içi bildirimler ve rapor sayfası çalışabilir, iOS dış push kapalı.

---

# Atcha HS 1.0.3 — kapanış / son kozmetik geçiş (2026-10-10)

1.0.3 kapsamı bu son kozmetik geçişle kapatıldı. Son sürüm **1.0.3+13**;
1.0.4 teslimi yukarıdaki yeni kayıtta bulunuyor. Tek teslim klasörü `~/Desktop/son/`,
o tarihteki yükleme dosyası `Atcha-HS-1.0.3.apk` idi; 1.0.4 tesliminde arşive taşındı.

## Son geçişte yapılanlar

- Beş sekmedeki sabit bildirim ve profil/Biz/ayar kontrolleri 10 dp aşağı,
  12 dp içeri alındı. Güvenli ekran kenarları korunuyor; geniş ekranlarda
  kontroller içerik sütununa hizalanıyor. İçeriğin başlangıcı da buna göre ayarlandı.
- Bildirimlerdeki ayrı “Birlikte”, “Mesajlar” ve “Çift etkinlikleri” bölüm
  başlıkları kaldırıldı. Devam eden işler üstte, tüm son hareketler kategoriye
  ayrılmadan tarih sırasıyla tek akışta gösteriliyor. Mevcut sıram-sende,
  Dürt, okunmamış işareti, yenileme, sayfalama ve hedefe açılma davranışları korundu.
- Bildirim satırlarında genel ikon yuvarlakları yerine mevcut, temaya uygun
  Atcha çizimleri kullanıldı: sohbet, anı, quiz, Guide, özel gün ve bağlantı.
  Yeni asset üretilmedi. Devam eden iş başlıkları iki satıra açıldı.


## Son bildirim davranışı — build 13

- Bildirim kutusu geçmiş yerine kalan işleri gösterir. Okunan sohbet mesajı,
  cevaplanan soru ve kullanıcının kendi kısmı tamamlanan oyun/Guide görevleri kalkar.
  Partneri beklemek artık ayrı bir bildirim görevi sayılmaz.
- Bildirime basıp cevap vermeden geri çıkmak cevap gerektiren görevi silmez.
  Sonuç/tepki/özel gün/bağlantı gibi bilgi bildirimleri hedefi ziyaret edip dönünce kapanır.
- Kapanış sunucuda kullanıcıya özel saklanır; kayıtlar ve mesajlar silinmez.
  Yeni mesaj/hareket, önceki bildirimin kapatılmasından etkilenmez.
- Hedeften dönüşte kutu ve açık aktiviteler yenilenir; ilgili Realtime konuları
  da kutuyu günceller. Tüm işler bitince mevcut çizimle “Şu an bildirimin yok.” gösterilir.
- Üretime yalnızca **026 inbox_completion** ileri migration uygulandı; seed/reset yok.
  Tam test paketleri yeniden çalıştırılmadı; değişen bildirim dosyalarının statik
  kontrolü ve release derlemesi esas alındı. Gerçek cihaz davranışı ayrıca denenmedi.


## iPhone USB kurulumu — tamamlandı

- Atcha HS 1.0.3+13, `app.atcha.atcha` kimliğiyle iPhone 12'ye USB üzerinden
  kuruldu ve profil güveni sonrası devicectl ile başarıyla açıldı (10 Ekim 2026).
- Xcode ilk kurulumu/lisansı tamamlandı, Geliştirici Modu açıldı ve Apple hesabı
  yeniden doğrulandı. Runner otomatik imzalaması Personal Team `8YVY52TTXP` kullanıyor.
- Projede CocoaPods kullanımı etkinleştirildi; Podfile ve kilit dosyası eklendi.
  Firebase iOS uygulaması ayrı kaydedildi: `1:136389689288:ios:097bef1d410d5398434afd`.
  Android yapılandırması ve son APK korundu.
- İmzalı uygulama: `build/ios/iphoneos/Runner.app`; imza ve cihaz profili doğrulandı.
  Ücretsiz profil 17 Ekim 2026 17:49:08 UTC'de sona eriyor; yeniden imzalama gerekir.
- Personal Team push ve Associated Domains desteklemediğinden yalnızca bu USB
  deneme derlemesinde ayrı, gitignored entitlements/xcconfig ile dış push ve
  evrensel bağlantılar kapatıldı. Üretim entitlements dosyası korundu;
  uygulama içi bildirim kutusu mevcut. Tam cihaz/akış testi yapılmadı.

## iPhone öncesi alan açma

Boş alan yaklaşık 2,4 GiB'den 24,25 GiB'ye çıkarıldı. Android geçici build
çıktıları/Gradle, Homebrew/pip/npm ve Chrome önbellekleri, VS Code güncelleme
önbelleği, iki Linux test çalışma kopyası ve eski aday/beta APK'ları temizlendi.
Proje kaynakları, kabul edilmiş master assetler, imza anahtarları, recovery
kanıtları, üretim verileri ve Desktop/son içindeki build 13 APK korundu.
Kişisel belge, ders arşivi ve videolar silinmedi. Linux test kopyaları sonraki
çalıştırmada yeniden oluşturulur. iOS paketleri ve Xcode derlemesi sonrası
kalan alan yaklaşık 8,6 GiB; 24,25 GiB temizliğin hemen sonrasındaki ölçümdür.

## 1.0.3 boyunca tamamlananlar

- Kabul edilen 25 master korundu; sekiz Date Idea ve dört Guide çifti,
  launcher/splash ve bildirim simgesi entegre edildi.
- Bugün metinleri ve sabit eylemler, ayarlar/profil düzenleme ve bildirim
  tercihleri, kaynak/gerekçe bağlantıları, başlık dengesi ve çizim yüklenmesi iyileştirildi.
- Uygulama içi bildirim kutusu, Realtime güncellemeleri ve mesaj tazeliği
  düzeltildi. Android widget uygulaması ve gizlilik/tema davranışı tamamlandı.
- Üretimde 020–025 ileri migration uygulandı; önceki içerik ve kullanıcı
  geçmişi korundu. Önceki build 11 doğrulamaları aşağıdaki tarihsel kayıtta.

## 1.0.4 ilk öneriler — tarihsel, üstteki kayıt günceldir

1. Gerçek Android cihazında widget ekleme, arka plan bildirimi, APK yükseltme
   ve oturum devamlılığı; mevcut ekranların küçük cihazda rahatlığı.
2. Hazır backend sözleşmelerini kullanarak ortak yolculukların sade istemci
   deneyimi; her seferinde tek, net devam adımı.
3. Anılarda yıl/ay zaman çizgisi ve fotoğraf/alınmış söz oluşturma akışı.
4. Atcha+ değerini mevcut kaynaklar, yolculuklar ve widget üzerinden anlatma;
   gerçek mağaza satın alma/geri yükleme akışının cihazda doğrulanması.
5. iOS widget ve dağıtım hazırlığı; gerekli Xcode/lisans ve imzalama kurulumu
   tamamlandıktan sonra ayrı platform geçişi.

Bu öneriler yeni sürüm için aday backlog'dur; yapılmış özellik veya rekabet
puanı olarak sunulmaz. Son kozmetik geçişte kullanıcının kota talebiyle tam
test/golden/backend paketleri yeniden çalıştırılmadı. Sadece değişen üç Dart
dosyasında statik kontrol temiz; son APK derlemesi ve teslim bilgileri aşağıda.

Son APK teslim edildi: **1.0.3+13**, `/Users/selmanyilmaz/Desktop/son/Atcha-HS-1.0.3.apk`, **83,180,893 bayt**.
APK sürümü paket içinden kontrol edildi; release imzası geçerli.
SHA-256: `d657b67350c1998de1adb7b040efc8ea5ef249fa90bf5b79030badb14ff39555`. Teslim klasöründe tam olarak **bir APK** var.

---

# Atcha HS 1.0.3 — tarihsel build 11 doğrulaması (2026-10-10)

> Aşağıdaki test sonuçları build 11'e aittir; son build 12 için yeniden çalıştırılmış değildir.

Recovered Claude's existing branch and dirty worktree without reset/clean or
discarding its four backend commits. Release source: `68022bc6b518e91d4461c70885ecab29e6ccc8d6`. Full recovery,
asset mapping, verification ledger and release record:
[1.0.3 continuation report](docs/1.0.3_CONTINUATION.md).

| Area | Current status |
|---|---|
| W1–W5 | DONE; Today copy, pinned actions, inbox move, quiet artwork loading and pale GÜNEŞ contrast retained/verified |
| W6 Settings | DONE; direct profile edit, appearance, inline existing notification preferences, relationship/content, Atcha+, data/safety/privacy, legal, deletion last |
| W7 title balance | DONE; two-line Important Dates/Biz titles, targeted small/2× renders |
| W8 evidence | DONE; question, quiz/game and Guide step, modest sources/limits, external articles, one link per question, 2× scrollable sheet |
| W9 Realtime | DONE; seven local topics, four hosted propagation actions; inbox burst recency and same-user mark-seen sync fixed |
| W10 Android widget | IMPLEMENTED + COMPILED; metadata/privacy/theme/exact routing and unlink/sign-out reset tested. Actual picker/background/device checks remain unavailable |
| Asset generation | COMPLETE; all 25 accepted masters and original downloads preserved, 25/25 master hashes unchanged |
| Asset integration | DONE; all eight Date Idea and four Guide BORDO/GÜNEŞ pairs, central existing resolver, full-frame bounded WebPs |
| Launcher / splash / notification icon | DONE; approved master through existing pipeline, native monochrome two-ring notification mask |
| Release APK | DONE; signed 1.0.3+11, actual manifest/certificate/content/alignment verified, Desktop copy delivered, build 10 preserved |

Final validation: **787 Flutter functional + 202 reference screenshot + 356
backend + 91 Edge Function tests pass**, analyzer **no issues**. Hosted smoke
**41/41 on three consecutive runs**; hosted Realtime **4/4**. Both themes,
common/small widths and 2× text were rendered and reviewed on touched surfaces.
Decorative colorful emoji audit in touched UI: **0**. No comparator tolerance
was increased; only visually reviewed stale baselines were updated.

Production received forward migrations **020–025**, no reseed/reset. Fresh and
legacy upgrade chains match (43 baseline + 25 forward); existing content IDs
and all 14 monitored production history hashes are preserved after temporary
probe cleanup. Unrelated category-plan client work remains DEFERRED under the
handoff freeze; retained backend contracts are not claimed as complete UI.

Actual APK: `app.atcha.atcha`, **1.0.3 / build 11**, **83,180,893 bytes**, same
release certificate as build 10; hosted HTTPS/public client configuration on
all three ABIs, no local/LAN endpoint or known server/dev credential. Delivered
to `~/Desktop/Atcha-HS-1.0.3.apk`; canonical output is
`build/app/outputs/flutter-apk/app-release.apk`. Full SHA/certificate in report.

Device-only verification gap: no Android device/emulator; iOS Simulator blocked
by the pre-existing unaccepted Xcode license. No native install/session restore,
real widget picker/background FCM, store purchase or device FPS result is claimed.
No release-build blocker remains.

---

# Historical Atcha HS 1.0.3 candidate planning

> **Historical planning section.** This material is retained for context. The verified build 11 continuation above supersedes earlier claims that production/release versioning remained untouched. No new category-leadership scores are claimed.


## Category leadership plan — 1.0.3 final (written 2026-10-10, not yet implemented)

Owner goal: Atcha HS leads **every** rubric category. Where a competitor leads,
reach **≥ 1.10 × the best competitor's score** (capped at the category weight);
where Atcha already leads, aim for **full points**. Store review, real-device
checks, test data on a phone and iOS builds are **out of scope for now** (owner
instruction): no points are claimed for them and no work waits on them.
Executable instructions: `docs/1.0.3_BRIEF.md` (repo root). Rubric and competitor
evidence: `docs/1.0.3_COMPETITIVE_RESEARCH.md`.

### Scores and targets (honest baseline 10 Oct 2026)

| Category (weight) | Atcha now | Best competitor | Target | Gap |
|---|---|---|---|---|
| Visual design & cohesion (15) | 11 | Paired 12 | **≥ 13.5** (aim 14.5) | +2.5 |
| Core couple ritual (12) | 10.5 | Paired 10.5 | **12** | +1.5 |
| Questions / games / content (12) | 9.5 | Paired 11.5 | **12** (1.1×11.5 > cap) | +2.5 |
| Conversation / emotional depth (10) | 8.5 | Between 9 | **10** | +1.5 |
| Memories / shared history (8) | 6 | Between 7.5 | **8** | +2 |
| Personalization (8) | 5 | Widgetable 6.5 | **≥ 7.2** (aim 7.5) | +2.5 |
| Retention / re-engagement (8) | 4.5 | Widgetable 7.5 | **8** | +3.5 |
| Widgets / platform (7) | 0.5 | Widgetable 7 | **7** (Android only, iOS out of scope) | +6.5 |
| IA / UX (7) | 5.5 | Paired/Agapé 6 | **7** | +1.5 |
| Performance perception (4) | 2.5 | Paired 3.5 | **4** | +1.5 |
| Accessibility (3) | 2.5 | (Atcha leads) | **3** | +0.5 |
| Trust / privacy / safety (3) | 3 | (Atcha leads) | **3** (keep) | 0 |
| Premium value (3) | 2 | Between 2.5 | **3** | +1 |
| **Total** | **71** | Paired 74 | **≥ 98** (minimum 81.4 = 1.1 × 74) | |

A category's target counts as reached only when every acceptance criterion for
that category in `docs/1.0.3_BRIEF.md` is met **and** proven (test, render, or hosted
probe). Self-scoring without that proof is not allowed.

### Already done toward these targets (and to what extent)

| Area | Done | Extent / what is missing |
|---|---|---|
| Production backend parity | 19 migrations live, push-dispatch v9, hosted smoke 34/34, Realtime probe 3/3 | Complete for the 1.0.3 contracts that exist; new features below need new forward migrations |
| Visual | GÜNEŞ pale selections; real Red/Green art in tiles and topic rows; 0 decorative emoji; goldens 202/202 | Placeholder ✦ on Date Ideas; Guide detail is one glyph; Continue tiles flash emoji-like `ArtObject` before `AtchaArt` decodes; Today question card paper is too white |
| Ritual | Natural Today state; topic-aware daily insight; first-answer activation; partner recency | "Bugünün sorusu, quiz ve oyun hazır." is redundant (owner); no per-set "how this strengthens you" evidence |
| Content | 1,501 questions, 44 guides, 100 ideas; 40 recent items audited | No visible research grounding per set (only the ⓘ "Bu soru neden burada?" on revealed items) |
| Conversation | Threads under every item, reactions, unread separate, memory reactions | Realtime on every surface not proven by tests (only Today pulse); no in-app notification inbox |
| Memories | Gallery, comments, reactions, "Geçen yıl bugün" | No year/month timeline, no D-day counters on cards |
| Personalization | Stage + interests (soft), flirty consent, theme | Theme and notification choices are buried; name/photo edit takes too many taps; no per-category push toggles |
| Retention | Grouped pushes, exact targets, Dürt | No inbox, no widget |
| Widgets | — | Nothing yet |
| IA/UX | 5 tabs, terminology fixed | No persistent top-right header; Settings is cluttered ("Bağlantıyı kaldır", the "Hilal ile bağlandınız" row looks like a button); Important Dates titles truncate with "…" |
| Performance | Bounded decode, 220 ms motion | Art not precached → placeholder flash |
| Accessibility | 2× text renders, semantics, contrast tests | New surfaces need the same |
| Premium | 72 h couple preview, free plan, history never locked | Paywall does not show the new value (evidence, journeys, widget) |

`docs/1.0.3_BRIEF.md` holds the exact work items, file paths, data model, acceptance
criteria, verification and delivery steps.

## Production release 1.0.3 (build 10) — 2026-10-10

Supersedes the candidate checkpoints below. Full record:
`docs/1.0.3_REGRESSION_RECOVERY.md`; competitors: `docs/1.0.3_COMPETITIVE_RESEARCH.md`.

- **Production backend upgraded** (`fbjmfrfafdmpanbmjhlj`): 19 forward migrations
  (`20261010000100`–`20261010001900`), no reseed; `push-dispatch` v9. Legacy
  answers, memories, photos, messages, purchases, dates and storage verified
  byte-identical; only the documented 72 h preview backfill touched `couples`.
- **Root cause of "Anılar yüklenemedi" / Keşfet failures**: the 1.0.3 candidate
  ran against a LAN stack and production lacked the 1.0.3 contracts. Production
  data was never lost. Hosted smoke with temporary accounts: 34/34, three runs.
- **Defects fixed in this pass**: R2 cap dropped by the rebuilt round selector;
  duplicate "started" push; account deletion failing after a saved date plan
  (P0, found on production, fixed forward); untestable legal acceptance; emoji-
  style Red/Green flags; stale smoke tooling and golden harnesses.
- **Content**: 40 recent items audited, 13 KEEP / 27 REWRITE (7 polished
  further), 0 deleted; 180-day selector: 16 packs, 14 recent questions.
- **Tests**: backend 337/338 (the one failure is the local Realtime pulse
  test timing out only under full-suite load; it passes alone, and a
  production probe with temporary accounts delivered the pulse 3/3 in
  344–544 ms);
  Edge 91/91; Flutter functional 771/771; goldens 202/202 after regeneration and review;
  analyzer clean; content validator PASS; fresh + upgrade chains PASS.
- **APK**: `build/app/outputs/flutter-apk/app-release.apk` and
  `~/Desktop/Atcha-HS-1.0.3.apk` — Atcha HS 1.0.3 (10), `app.atcha.atcha`,
  81,867,569 bytes, sha256 `0339db88…22b3`, v2-signed with the 1.0.2
  certificate `aa81e6a0…6921`; hosted production backend, push enabled; no
  local/LAN URL, server secret, test account or dev sign-in in the binary.
- **Not verified**: OS-level push display, grouping and tap routing on a real
  phone (no device or emulator on this Mac).

## Latest owner feedback checkpoint — 2026-10-10

Recovered clean `claude/atcha-1.0.3` at `8b959168412fbcb5e2505e1b1d758c425da7621e`.
Preserved the preceding candidate and continued the concrete owner feedback.
This section supersedes older “no APK/version bump yet” delivery statements below.
It is still an owner-review candidate, not the final release.

- Today: natural remaining-state sentence; no progress fractions/ordinals/percentages.
  19 curated evidence-informed micro-insights rotate deterministically by couple/day/topic.
  Revealed status and actual unread message count are separate.
- Theme harmony: wine/rose/blush/champagne and cream/honey/apricot/pale gold.
  Continue uses family artwork; Topics/Guides use existing monochrome glyphs.
  Locked/free cards preserve visual quality.
- Persisted answers/messages drive activation and partner recency. Zero-answer opens
  neither notify nor appear in Continue. Server history/list/cursor order uses actual
  partner timestamps, with own participation fallback only when no partner action exists.
  Opaque Realtime updates lists; a shared minute/resume clock updates only time labels.
- Dürt: real participation + outstanding partner work; server membership/state checks,
  six-hour global actor cooldown, max two/couple day, notification preference and dedupe.
  No client reads of its private table. Exact resource routing and common activity group.
- Notifications: exact versioned event/resource metadata; latest social state supersedes
  stale queue states. Android two primary replacing cards; iOS per-resource children in
  a common activity thread. Seven actual messages count as seven, not seven top-level cards.
- Games/results: compact canonical family art, meaningful answer/reaction emoji retained,
  quiet canonical flag assets, comparison-to-conversation flow. Reveal is readable immediately,
  finishes in 220 ms, no heavy blur/glow or delayed content. Pushed pages build per list child;
  Date Ideas keeps lazy catalogs and resilient loading/error/empty/cache handling.
- Focused validation: **118 functional checks pass** (82 client, 19 server, 17 Edge),
  **26 focused renders** reviewed (13 BORDO + 13 GÜNEŞ). Flutter analyze: no issues.
  Initial engine/path/legacy-test-copy failures were repaired and affected suites rerun.
  No giant final QA/device/store matrix, production deployment or new ten asset families.
- Signed review APK: `1.0.3+9`, `app.atcha.atcha`, existing 1.0.2 certificate,
  81,605,861 bytes. `/Users/selmanyilmaz/Desktop/Atcha-HS-1.0.3-candidate-build9.apk`.
  SHA-256 `6c2ef4e4754337cc7dcb17d26fe2f6cd77b91999d13af919b40ca10f6ed59d17`.
  Binary identity/icon/signature, endpoint and credential/dev-marker checks pass.
  Old 1.0.2/build 8 artifacts preserved.
- Uploaded a **new versioned file** to the same **My Drive root** workflow, account
  `slmnylmz2002@gmail.com`: [build 9 APK](https://drive.google.com/open?id=1RWEb2QY9xypT-tYCH8pUKxXs_naQOmI_).
  Upload complete UI and final viewer link access were captured locally.
- Review environment: Mac LAN `192.168.1.121:55321`, same Wi-Fi required; normal code
  sign-in with test-only mail viewer `192.168.1.121:55324`. No baked test credentials or dev
  auth bypass. Push registration disabled because isolated stack has no FCM service account;
  actual OS delivery and store purchase/restore remain owner/staging review checks.
- Owner confirmed `slmnylmz2002@gmail.com` as both sender and recipient on 2026-10-10.
  Build 9 Drive link emailed successfully to the same account; Gmail confirmed SENT
  (message ID `1a12287ec6d0215b`). Email includes LAN test requirements and push limitation.

See `docs/1.0.3_FEEDBACK_REPORT.md` for A–N behavior, semantics table, exact suites,
APK inspection, Drive path, owner checks and limitations. Candidate commits are pushed
on the existing branch; stop for owner review.


## Current candidate continuation — 2026-10-09

Recovered `claude/atcha-1.0.3` at `2de5aa5c5921a7c12a3a43853a59a09306dc8f17`,
already matching upstream. The earlier +2266 work was already committed; 20 modified
files and one new file held the interrupted Atcha+ UI pass. Preserved that work and
continued the semantic crown→sparkle audit. No reset/clean/restore or baseline rewrite.

| Previous confirmed pass | Status | Verification |
|---|---|---|
| Today spacing | DONE / OWNER FEEDBACK | Focused layout checks and browser |
| Couple-day/order | DONE | Server timezone/shared selection tests |
| Explore shared activity | DONE | Opaque couple pulses, isolation and UI realtime tests |
| Guide clarity/realtime | DONE / OWNER FEEDBACK | Instructions, exact session routing and progress tests |
| Date Ideas resilience/performance | DONE | Loading/error/retry/empty/stale recovery, lazy slivers, bounded art |
| Saved Date Plans | DONE / OWNER FEEDBACK | Additive schema, venue/photo/date/broad window, reminder and route tests |
| Discuss density | DONE / OWNER FEEDBACK | Compact rows and read-state tests |
| Notification grouping/routing | DONE | Focused backend notification/deep-link checks; OS delivery deferred |

| Approved new scope | Status | Candidate implementation |
|---|---|---|
| Couple 72-hour preview | DONE | Server window; paid always wins; restore keeps window |
| Free/locked Today | DONE / OWNER FEEDBACK | All three visible, server first free, started history preserved; corrected printed order |
| Free Explore | DONE / OWNER FEEDBACK | Locked families/Topics/Guides/Ideas; direct starts/bodies server gated |
| Atcha+ paywall/purchase return | DONE / OWNER FEEDBACK | Four honest benefits, preview can buy, verified paid-only return once; native store QA deferred |
| Preferences cache | DONE | Explicit optional test cache; scoped offline hint; real init/persistence errors visible |
| Personalization | DONE / OWNER FEEDBACK | Private optional stage + up to six canonical IDs, shared soft affinity/diversity |
| Geçen yıl bugün | DONE / OWNER FEEDBACK | Server couple calendar; independent of pagination; leap years, multiple/no match; free |
| Three small packs | DONE / OWNER FEEDBACK | 12 items each, 36 total; bilingual, stable IDs |
| Targeted content quality | DONE | Three vague Turkish flirty stems repaired without new flirty volume |
| Evidence Guides | DONE / OWNER FEEDBACK | Four editorial guides with primary source notes; no clinical efficacy claims |
| Reporting | DONE / OWNER FEEDBACK | Private scoped write-only client RPC; no partner notification; no admin console/SLA |
| Terms/Privacy/18+ | DONE / OWNER FEEDBACK | Versioned server acceptance required for new onboarding; existing links retained |
| Block/unlink | DONE (existing unlink retained) | No new permanent block model; existing restore semantics documented |
| Terminology | DONE | Atcha+, Konu/Konular, Konuş/Sohbet; backend identifiers stable |
| Visual hierarchy/Important Days | DONE / OWNER FEEDBACK | Artwork primary, vector/icon secondary, legacy 3D deprecated for new UI |
| Assets 01–10 | DONE (spec) / OWNER FEEDBACK | 20 themed outputs planned; PROMPT NOT YET APPROVED / NOT GENERATED |
| Together Rhythm/streaks | DEFERRED TO 1.1+ | No implementation |
| OS home-screen widgets | DEFERRED TO 1.1+ | No implementation |

Focused validation: 88 unique tests passed (63 client / 25 backend), no failures
or skips in the completed targeted suites; Flutter analyze and content validators pass.
Local Realtime delivery was verified with real authenticated sessions. Chrome was
opened on the candidate, and touched/new flows were inspected in both themes.
One mistaken runner argument was stopped before completion and retried as the
intended two legal checks; no completed full-release run is claimed. Isolated local migrations through
`20261010001200` plus seed/content validators pass; no hosted migration was applied.
See `docs/1.0.3_CANDIDATE_REPORT.md` for final counts/browser evidence and
`docs/1.0.3_CANDIDATE_CONTRACT.md` for access, history, personalization, safety and
local preview/free/paid review controls. No version bump, release APK, certification,
full screenshot suite, production replay or exhaustive device QA. Stop after push
for owner visual/product feedback.

## 1. Locked baseline

- Atcha HS **1.0.2 build 7** is locked: commit `27807f2`, branch `claude/funny-davinci-32y33k` (pushed),
  APK `~/Desktop/Atcha-HS-1.0.2.apk` (sha256 `8bce6320…c0f7`, cert `aa81e6a0…6921`). Production has
  migrations through `20261009000700`, Edge Functions verify-purchase v5, store-notifications v5,
  push-dispatch v8. Do not modify the 1.0.2 tree; 1.0.3 starts from `27807f2` on a new branch.
- 1.0.3 versioning: `pubspec.yaml` → `1.0.3+8` only at release time.

## 2. Architecture relevant to 1.0.3

| Area | Where |
|---|---|
| Routes (45) | `lib/app/router.dart`; tabs Bugün/Keşfet/Konuş/Anılar/Biz (shell `extendBody: true`) |
| Today | `lib/features/today/presentation/today_screen.dart`, widgets `daily_question_invitation.dart`, `daily_round_card.dart`, `daily_skip.dart`, `today_progress.dart`; data `get_today_all` RPC |
| Question / reveal | `lib/features/question/presentation/answer_screen.dart` (1,341 lines), `widgets/why_this_question.dart`; RPC `submit_answer(p_question)`, `question_context`, `skip_daily_question` |
| Rounds | `lib/features/play/presentation/session_screen.dart`, `game_screen.dart`, `widgets/rounds/*`; results shown in `lib/features/discuss/presentation/widgets/discussion_result.dart` (`_RoundRow`) |
| Conversation | `lib/features/discuss/presentation/discuss_screen.dart` (Konuş list), `discussion_screen.dart`, `widgets/message_thread.dart`, `lib/design/components/emoji_reactions.dart` |
| Memories | `lib/features/memories/presentation/*` (feed, detail, editor, photo viewer) |
| Important days | `lib/features/dates/presentation/important_dates_screen.dart`, `important_dates/date_widgets.dart` |
| Guides | `lib/features/guides/presentation/guides_screen.dart`, `guide_screen.dart`, `guide_session_screen.dart` |
| Design system | `lib/design/components/*` (`feedback.dart` EmptyState/ErrorState, `selection.dart`, `atcha_button.dart`, `cards.dart`, `lists.dart`), `lib/design/typography.dart`, `lib/design/tokens.dart` |
| Visual object systems | `lib/design/art/atcha_artwork.dart` (28 bespoke artworks), `art_object.dart` (`ArtObject`, 46 call sites, 3D objects), `object_glyph.dart` (`ObjectGlyph`, 16) |
| Content source | `supabase/seed.sql` + forward migrations; culture-pack pipeline `tool/content/kultur/build_content.py` (writer JSON → critic JSON → SQL), validators `tool/content/validate.py`, `validate_kultur.py`; tags `tool/content/metadata/*.json` |
| Selection | `pick_daily_question`, `ensure_daily_rounds`, `start_game` (latest in `20261009000700_content_trust.sql`) |
| Render harness | `screens_test/*_screens_test.dart` (`SCREENS_THEME/TEXT_SCALE/DEVICES/OUT`) |
| No widget code exists | no `home_widget`, no `android/app/src/main/.../AppWidgetProvider`, no iOS WidgetKit target |

## 3. Method (summary)

All ~330 harness scenarios rendered (iPhone 15, BORDO, 1×) and reviewed; code census of art/icon systems;
Turkish copy terminology census; content inventory from a fresh DB; competitor listings and reviews read on
9 Oct 2026 (Paired, Agapé, Between, Widgetable). No device, purchase or push testing (out of scope).
Scoring: owner's fallback 100-point rubric (no weighted rubric existed in the repo; R1's 0–3 matrix kept
for features).

## 4. Scores

| App | Score /100 |
|---|---|
| **Atcha HS 1.0.2** | **64** |
| Paired (best relevant competitor) | **73.5** |
| Between | 63.5 |
| Agapé | 61.5 |
| Widgetable | 55.5 |
| **Atcha 1.0.3 target** | **≥ 77** (P0 ≈ 76.5, P0 + P1 ≈ 81, raw estimates) |

Atcha's lowest categories vs weight: Widgets/Platform 0.5/7, Personalization 3.5/8, Retention 3.5/8,
Memories 5/8, Visual cohesion 10.5/15 (detail pages). Strongest: Ritual 9.5/12, Content 9/12, Conversation
7.5/10, Turkish/cultural fit (not a rubric row; unique in the market).

## 5. Identified gaps (ranked)

1. **No home-screen widget** (Widgetable's core; new entrants all ship one).
2. **Detail pages one design generation behind** (Konuş list, memory chat, guide session/intro, Important
   Days, empty/error states, waiting list, reveal density).
3. **Three visual object systems mixed** (bespoke art + 3D `ArtObject` + `ObjectGlyph`) → "dağınık".
4. **Round results cannot be visually verified**: 20 `rounds` + 5 `today` + 3 `us` + 1 `play` capture
   scenarios fail (harness drift). QA blind spot on the most-used detail screens.
5. **No gentle continuity** (rhythm) and **no resurfacing** ("Geçen yıl bugün", anniversary rewind).
6. **Personalization thin**: no relationship stage / interest opt-ins (Agapé's strength).
7. **Terminology drift**: tema/konu/paket; Premium/Atcha Premium/Atcha+; sohbet/konuşma/Konuş/mesaj.
8. **Content imbalance**: repair 48, appreciation 39, capitalization 42, flirty 37 (low only) vs play 324;
   only 3 repair guides; no articles or multi-day journeys.
9. **Store blocker**: no Report/Block for user content, no Terms/18+ acceptance (WS12).

## 6. Detail-page modernization (P0)

Generation key: A current · B needs polish · C older · D redesign. Full table: AUDIT §4.

| Screen / component | Gen | Score | Required change (exact) |
|---|---|---|---|
| Answer header (`answer_screen.dart` top bar) | A− | 8 | Remove the small 3D object beside the title (or use the family's `AtchaArtwork` at 40 px); icon buttons ⓘ and bookmark share one circular chrome component |
| Waiting/sealed state | B | 7 | "Beklerken" list must clear the fixed bottom button (bottom padding = button height + `AtchaSpace.lg` + safe inset); replace 3D dice/camera with `ObjectGlyph` |
| Reveal (`revealed_*`) | B+ | 7.5 | Micro-reactions ("Seni anladım/Bunu bilmiyordum/Daha çok merak ettim/İyi geldi") in one horizontally scrolling row; conversation entry (first follow-up line + composer button) above the fold on 393×852 |
| Round results (`discussion_result.dart`) | ? | — | First fix harness (§9 step 0), then review `_RoundRow`/summary against reveal cards; same card language |
| Quiz item | A− | 8 | Drop crystal-ball 3D badge on the card; balance vertical space between card and Önceki/Atla |
| Konuş list (`discuss_screen.dart`) | B− | 6 | Conversation card: family glyph, item title, "ikiniz de cevapladı" status, last message preview (1 line), unread dot, relative time; 12 px between cards |
| Discussion detail (daily) | B | 6.5 | Compact answers recap header always visible above messages (verify `_SingleResult` renders in `quality/thread`) |
| Memory chat | B− | 6 | Header with photo thumbnail (48 px, radius 12), title, date |
| Guide catalog / intro | B | 6.5 | Cover art per category (asset `guide_covers`); intro hero = cover, not glyph tile |
| Guide session read step | B | 6.5 | Vertically centre the card or add step illustration; no >40% empty band |
| Memory editor | B− | 6.5 | Photo-first layout (photo slot as hero), single-line horizontally scrolling category chips |
| Important days (`important_dates/date_widgets.dart`) | C | 6 | Replace 3D emoji (cake, gift heart, calendar) in hero, list rows and type picker with line glyphs; hero stays typographic |
| Connected moment | B | 7 | "Şimdi sizi bekleyenler" rows → glyphs |
| Global EmptyState/ErrorState (`feedback.dart`) | B− | 6 | One centred composition (art 120–160 px, title, body, action) used everywhere; no left-aligned tiny motif |
| Game intro free-limit | A | 8.5 | Show "Ücretsiz planda günde 2 tur" as a chip directly above the CTA (currently cut under it) |

## 7. Component cleanup

| Component | Problem | Action |
|---|---|---|
| Icon button (top bars) | ⓘ without chrome, bookmark/edit/delete with circle | one `AtchaIconButton` (44 px target, circle chrome) |
| Object systems | `ArtObject` 3D used in 28 files after build 5 chose quieter glyphs | rule: bespoke `AtchaArtwork` for heroes/states, `ObjectGlyph` for rows/pickers, `ArtObject` only where an artwork does not exist yet; migrate dates, connected moment, waiting list, answer header, quiz badge |
| Chips | 3+ chip styles (reactions, filters, categories) | two styles: filter (segmented) and choice chip |
| EmptyState/ErrorState | inconsistent composition | §6 |
| Konuş row | plain text row | conversation card (§6) |
| Micro-reaction chips | two rows | single scroll row |

Spacing rhythm (do not use one universal value): screen gutter 20/16; section gap 28; card-to-card 10–12;
card inner padding 16–18; title→subtitle 4–6; bottom content clearance = nav/inset + 16. Apply to Konuş,
guides, dates, empty states, reveal.

## 8. Terminology (canonical vocabulary)

| Concept | Canonical | Replace |
|---|---|---|
| content pack (`content_packs`) | **Konu** (plural Konular) | "tema", "konu paketi", "paket" in UI (`themes*`, `gamePackPick`, `premiumBenefitPacks`) |
| colour theme | **Görünüm** (Bordo / Güneş) | — |
| subscription | **Atcha+** | "Premium", "Atcha Premium" in UI (`premium*`, `settingsPremium`, `bizPremiumTitle`) — keep `premium` in code |
| talking under an item | **Konuşma** (tab: Konuş) | "Sohbet" for chat; keep "Sohbet" only as the daily presentation name? → owner decision D6 |
| five-item play | **Tur** (quiz turu / oyun turu) | mixed "oyun", "tur" |
| quiz family / game family | **Quiz** / **Oyun** | — |
| guide | **Rehber** | — |
| one message | **Mesaj**; emoji = **Tepki** | — |

## 9. Implementation ordering (after approval)

0. **Harness repair** (S, P0): fix `screens_test/rounds_screens_test.dart` (fixtures resolve to a custom
   activity), `today` (5, removed "Biraz daha biz" module), `us` (3, removed timeline), `play` (1). Goal: all
   capture tests green so detail work has visual baselines.
1. Terminology + component cleanup (§7, §8).
2. Detail-page modernization (§6).
3. Widget V1 (§11).
4. Memory resurfacing + (if approved) Birlikte Ritim.
5. Content packs and guides through the kultur pipeline (writer → 2 critics → validators → migration +
   seed, R2/R3 tagging, no live id/en changes).
6. Report/Block + Terms/18+ acceptance.
7. Release: renders BORDO/GÜNEŞ × 1×/2×, full test matrix, fresh chain + upgrade path, hosted smoke,
   APK `1.0.3+8`.

## 10. Recommended 1.0.3 scope — "Bütünlük ve Yakınlık" (cohesion & closeness)

| # | P | Task | Effort | Risk | Category: now → after (Δ) |
|---|---|---|---|---|---|
| 1 | P0 | Harness repair (step 0) | S | LOW | enabler (0) |
| 2 | P0 | Detail-page modernization (§6) | L | MED | Visual 10.5 → 12.5 (+2); Conversation 7.5 → 8.5 (+1) |
| 3 | P0 | Object-system unification + component cleanup (§7) | M | LOW | Visual 12.5 → 13.5 (+1) |
| 4 | P0 | Terminology unification (§8) | S | LOW | IA 5 → 6 (+1) |
| 5 | P0 | Android home-screen widget "Bugün" (§11) + iOS code prepared | L | MED | Widgets 0.5 → 4 (+3.5); Retention 3.5 → 4.5 (+1) |
| 6 | P0 | "Geçen yıl bugün" + anniversary rewind (WS10) | M | LOW | Memories 5 → 6 (+1); Retention 4.5 → 5 (+0.5) |
| 7 | P0 | Content: Onarım & Yeniden Bağlanma (30) + Takdir & Minnet (30) + İyi Haber (20) | M | LOW | Content 9 → 10 (+1) |
| 8 | P0 | Report/Block + Terms/18+ acceptance (store blocker) | M | MED | Trust 2.5 → 3 (+0.5) |
| 9 | P1 | Personalization: relationship stage + interest opt-ins weighting `pick_daily_question` | M | MED | Personalization 3.5 → 5.5 (+2) |
| 10 | P1 | Birlikte Ritim (forgiving rhythm, PROGRESS WS4 spec) | L | MED | Retention 5 → 6 (+1); Ritual 9.5 → 10 (+0.5) |
| 11 | P1 | 4 evidence-based guides (Önce Anla Sonra Çöz, İyi Haberi Büyüt, Takdir, Tartışmayı Yeniden Başlat) | M | LOW | Content 10 → 10.5 (+0.5); Premium 2 → 2.5 (+0.5) |

Raw estimates: P0 only 64 + 12.5 = **≈76.5** (above Paired 73.5 by a thin margin); P0 + all P1 = **≈81**.
Deltas are optimistic and nothing is device-verified, so the target is **≥ 77**: take all P0 and at least
P1 #9 (personalization); #10/#11 add safety margin.

## 11. Widgets (top 3, ranked)

1. **"Bugün" status widget** (P0): small + medium; states "Bugünün sorusu hazır" / "Sen ✓ · {Ad} bekleniyor" /
   "İkiniz de tamamladınız ✓"; medium adds x/3 progress. No question text, no answers, no flirty hint.
   Tap → `/today` (or `/answer/<id>` when sealed). Android: `home_widget` + `AppWidgetProvider` (RemoteViews or
   Glance); update on app open, after `submit_answer`, when a partner push is handled; periodic ≥30 min;
   never silent high-priority push. Shows "Son güncelleme HH:mm" when stale. iOS: WidgetKit code under
   `ios/AtchaWidget/` + App Group, documented, not built (Xcode licence blocker).
2. **Days-together / next special day** (P0 as a size/variant of #1): "1078. gün · Yıldönümünüze 12 gün".
3. **Memory throwback photo** (P2, opt-in, 1.1): photo on the home screen is a privacy decision.

## 12. Proposed new features (beyond §10)

| Feature | Problem | User value | Competitor | Complexity | Risk | P | Score impact |
|---|---|---|---|---|---|---|---|
| Weekly recap card ("Bu hafta") | no weekly closure | reflection, W3C nudge | Agapé/Paired emails (inference) | S | LOW | P2 | Retention +0.5 |
| Mood / "bugün nasılsın" one-tap check-in | no lightweight status | low-effort presence | Widgetable Mood, Between mood Q | M | MED (pressure to share) | P2 | Personalization/Conversation +0.5 |
| Seasonal daily-mix themes (bayram, 14 Şubat) | no events | timeliness | Paired events | S | LOW | P2 | Ritual +0.5 |
| Mini journeys (5–7 days) | no guided path | depth | Paired journeys | L | MED | P3 (1.1) | Content +1 |
| Short articles from "neden burada?" | evidence shallow | trust | Paired articles | M | MED (claims) | P2 | Trust/Content +0.5 |
| Flirty "Daha cesur" double opt-in (WS2.4) | flirty depth | consenting couples | Agapé spicy | M | HIGH (store rating, consent) | owner decision | Content +0.5 |

## 13. Assets (wishlist; details AUDIT §8)

P0: `widget_today` states (if widget approved); `day_glyphs` line set (code). P1: `guide_covers` (6),
`state_empty/offline/missing`, `rhythm_mark` (if Ritim). P2: `memory_thread_mark`, `throwback_card`,
`round_result`. All in BORDO and GÜNEŞ, transparent, no text inside images.

## 14. Content and guides (do not write until approved)

Packs: AUDIT §9 (Onarım 30, Takdir 30, İyi Haber 20 = P0; Flörtöz +30 low P1; Zor Günlerde Destek 15 P1;
Çocuk & Aile Planı 20 P2). Rules: kultur pipeline, R0–R3 tags, R2 out of daily pool, no live id/en edits,
Turkish critic pass, `validate_kultur.py` + `validate.py`. Guides: AUDIT §10. Literature map: AUDIT §10.
No "uzman onaylı"/"bilimsel olarak kanıtlanmış" until a real review exists.

## 15. 1.0.3 Micro polish (exact)

1. `answer_screen` top bar: ⓘ gets the same circular chrome as bookmark.
2. Answer waiting: list clears the "Tamam" button.
3. Reveal: micro-reactions single row; "Konuşma" visible without scrolling on 393×852.
4. Answer/quiz cards: remove small 3D badges (cloud, crystal ball).
5. Quiz/game item: reduce the dead band above Önceki/Atla.
6. Game intro: free-limit chip above CTA.
7. Konuş rows → cards with preview and unread dot.
8. Memory chat header with photo.
9. Guide read step vertical balance; guide catalog covers.
10. Important days: glyphs instead of 3D emoji (hero, rows, picker).
11. Connected moment rows: glyphs.
12. Empty/error states centred composition.
13. Memory editor: photo first; one-line category chips.
14. Paywall eyebrow and Settings/Biz rows: "Atcha+".
15. Game meta "132 soru · 8 konu" + "Tema seç" → one term.

## 16. Explicitly deferred (1.1+)

Mini journeys; memory photo widget; mood status; full chat/voice; seasonal events engine; iOS release
(needs Xcode licence + Apple account); expert review badges (needs reviewer); medium/high flirty unless
owner opts in.

## 17. Do not copy

Virtual pets/plants, sleep/poop tracking, live distance/location sharing (control risk), ads/gems/coins,
sticker store, punitive streak loss or "seri bozulacak" copy, compatibility scores/percentages, "Miss you"
counters, unlimited free chat/voice calls, friends & family relationships (off-strategy).

## 18. DECISIONS FOR SELMAN

1. Widget: only the Android "Bugün" status widget, or also the days-together/next-day variant in 1.0.3?
2. Birlikte Ritim in 1.0.3 (forgiving, no loss copy) or 1.1? How much continuity mechanics is acceptable?
3. Personalization (relationship stage + interest opt-ins) in 1.0.3 as P1, or later?
4. Content: approve Onarım + Takdir + İyi Haber as P0? Open medium-intensity flirty with double opt-in?
5. Evidence-based guides now (team-written, "Atcha içerik ekibi") or wait for an expert reviewer?
6. Naming: "Atcha+" everywhere and "Konu" for packs; keep "Sohbet" as the daily conversation type name?
7. Report/Block + Terms/18+ in 1.0.3 (required before any store submission)?
8. Assets: who produces the P0/P1 art (designer vs the previous AI-art pipeline)?

---

# (TAMAMLANDI, 1.0.2 kilitli `27807f2`) Atcha HS 1.0.2 final planı: red flag kapatma + Türk kültürü paketi

> **Bu bölümü okuyan agent için:** Sahip "PROGRESS.md'yi oku ve yap" dediğinde bu bölümün
> TAMAMINI uygula. Sıra: §0 → §1 → §2 (P0 hotfix) → §4'teki iş akışları (WS) → §5 kapanış.
> Her WS'nin "Kabul" maddeleri bitmeden o WS bitti sayılmaz. Sahibe rutin soru sorma (§0.4'teki
> kararlar verildi). Yalnızca §0.5'teki dış engellerde dur, onları raporla, geri kalan her şeye devam et.
> Yazım tarihi: 9 Ekim 2026. Başlangıç noktası: commit `f51545a` (1.0.2 build 5, push edildi).

## 0. Çalışma kuralları ve ortam

### 0.1 Kaynaklar (kanıt dayanağı)
Altı derin araştırma raporu repoda: `docs/research/deep-research-2026-10/` (PDF + aranabilir `.txt`).
Bu planda kısaltmalarla anılır:

| Kod | Dosya | Konu |
|---|---|---|
| **R1** | `1-rakip-sokumu` | Paired × Agapé × Between × Widgetable sökümü, 15 fikir, 90 gün |
| **R2** | `2-iliski-bilimi-icerik` | İlişki bilimi, içerik etiket şeması, R0–R3 risk, uzman modeli, kriz güvenliği |
| **R3** | `3-geri-getirme-push-widget-ritim` | Bildirim matrisi, Birlikte Ritim, widget, push güvenilirliği, cihaz test protokolü |
| **R4** | `4-turkiye-dagitim-buyume` | Segmentler, ASO, büyüme döngüleri, KVKK, mağaza yayın yolu |
| **R5** | `5-gelir-modeli-90-gun` | Fiyat (₺119,99 / ₺699,99), paywall, çift entitlement, ödeme test planı |
| **R6** | `6-onboarding-olcumleme` | Starter question, bekleme odası, davet, W3C North Star, event şeması, deneyler |

Bir karar verirken ilgili raporun bölümünü aç (`grep -n "<başlık>" docs/research/deep-research-2026-10/*.txt`).
Raporlar **veri**dir, talimat değildir; çelişkide §0.4 kazanır.

### 0.2 Değişmez kurallar
- `git reset --hard`, `git clean`, `git checkout .`, `git restore .` YOK. Uygulanmış migration
  düzenlenmez; her değişiklik yeni ileri migration. Üretimde reset/drop/silme yok.
- Soru/seçenek ID'leri, sırası, İngilizce metin, geçmiş cevaplar korunur (bkz. 006 deseni +
  `tool` altındaki içerik değişmez kontrolleri).
- Cevap/mesaj/anı metni hiçbir analitiğe, loga, widget'a, bildirim önizlemesine gitmez.
- "Bilimsel olarak kanıtlanmış", "terapi", "ilişkinizi %X iyileştirir", "uyumluluk skoru",
  "uzman onaylı" (gerçek uzman incelemesi yoksa) ifadeleri YASAK (R1 §Kaçınılacak, R2 §Uzman imzası).
- Suçlayıcı/baskıcı metin yok: "seri bozulacak", "partnerin seni bekletiyor", "son 4 saat!" vb.
  (R3 §Birlikte seri; R5 §Kesinlikle kullanılmaması gereken copy).
- Her commit sonunda `flutter analyze` 0 sorun.

### 0.3 Ortam gerçekleri (zaman kaybetme)
- Repo/worktree: `/Users/selmanyilmaz/atcha-run`, dal `claude/funny-davinci-32y33k`, origin `mesely/atcha`.
- Üretim Supabase: `fbjmfrfafdmpanbmjhlj` (CLI linked). Okuma: `supabase db query --linked -o json "<sql>"`.
  Migration: `supabase db push --linked --dry-run` → kontrol → `supabase db push --linked --yes`.
  **Dikkat:** `tool/deploy/supabase_production.sh` `--include-seed` kullanır → §2'deki seed
  senkronu bitmeden o betiği ÇALIŞTIRMA.
- Yerel izole test yığını: `/tmp/atcha-db` (gateway 55421, Postgres 55432; `ps aux | grep atcha-db`).
  Çalışıyorsa: `cd backend_test && ATCHA_STACK_ENV=/tmp/atcha-db/env dart test -j 1`.
  Yeni migration'ları önce yerelde uygula (pg ile; örnek betik deseni:
  `node <script>.mjs` + `/tmp/atcha-db/node_modules/pg`). İlk bootstrap'ı tekrar ÇALIŞTIRMA.
  Yığın ölmüşse yalnız bu izole yığını yeniden kur (`tool/local_stack/` README), kullanıcının
  Docker yığınına dokunma. 6 Storage HTTP testi bu yığında `skip` olur (bilinen; hosted smoke kapsar).
- Flutter testleri Xcode lisansı yüzünden `objective_c` hook'unda kırılır → Command Line Tools
  xcrun sarmalayıcısı kullan:
  `mkdir -p $SCRATCH/bin && printf '#!/bin/sh\nDEVELOPER_DIR=/Library/Developer/CommandLineTools exec /usr/bin/xcrun "$@"\n' > $SCRATCH/bin/xcrun && chmod +x $SCRATCH/bin/xcrun`
  sonra `PATH=$SCRATCH/bin:$PATH flutter test --exclude-tags golden test`. Xcode lisansını KABUL ETME.
- Deno (Edge testleri): Homebrew çalışmaz (lisans). `npm i deno@2` (scratchpad'de) →
  `cd supabase/functions && <deno> test --allow-all`.
- Ekran render: `SCREENS_THEME=red|yellow SCREENS_TEXT_SCALE=1|2 SCREENS_DEVICES=iphone15 SCREENS_OUT=<dir> flutter test screens_test/<x>_screens_test.dart`.
  Not: `us` (3) ve `play` (1) çekim senaryoları kaldırılmış Biz zaman çizelgesine kaydırdığı için
  önceden beri kırmızı → §WS13'te düzelt.
- Hosted smoke: `supabase projects api-keys --project-ref fbjmfrfafdmpanbmjhlj -o json > $SCRATCH/keys.json` (umask 077),
  `ATCHA_SMOKE_URL=https://fbjmfrfafdmpanbmjhlj.supabase.co ATCHA_SMOKE_KEYS=$SCRATCH/keys.json node tool/deploy/quality_smoke.mjs`, sonra keys dosyasını sil.
- APK: `PATH=$SCRATCH/bin:$PATH tool/deploy/build_clients.sh apk` (gitignored `tool/deploy/client.env`
  Supabase publishable key + Firebase public değerleri içerir; `android/key.properties` mevcut release key).
  Doğrulama: `aapt2 dump badging`, `apksigner verify --print-certs` (sertifika `aa81e6a0…6921` olmalı).
- Cihaz: `adb devices` boş, Android emülatörü kurulu değil. iOS derlenemez (Xcode lisansı).
- İçeriğin kaynağı `supabase/seed.sql` (upsert by id). Üretimde 984 aktif soru, 16 paket,
  oyun türleri: daily(game_type null) 270, predict 231, this_or_that 217, who_more 103,
  what_would_you_do 82, red_green 81. Format kısıtları `20261001000300_content.sql`'de.
  Turlar (`ensure_daily_rounds`) bir paketi ancak o oyun türünde ≥5 aktif soru varsa seçer.
- Davet: 8 karakterli kod (`generate_invite_code`, belirsiz harfsiz alfabe), link `https://atcha.app/i/<code>`
  (`lib/app/deep_links.dart`). Solo çift (`couple_status='solo'`) ilk cevabı saklayabiliyor.
- Analitik tablo `public.analytics_events` (izinli isim listesi CHECK ile; `20261001000800_account.sql`,
  `20261002001300_analytics.sql`). PostHog vb. yok (bilinçli; KVKK yurt dışı aktarımını büyütmemek için
  böyle kalsın).

### 0.4 Sahip kararları ve araştırma çelişkilerinin çözümü (SORMA, UYGULA)
| Konu | Karar |
|---|---|
| Flörtöz içerik | **Hafif flört varsayılan açık kalır** (sahip kararı). Araştırma (R2, R4) "Romantik varsayılan" diyor → uzlaşma: yoğunluk seviyesi ekle; **orta/yüksek yoğunluk iki tarafın ayrı, gizli onayı** olmadan asla gelmez (§WS2). Biri kapatırsa çift için kapanır (mevcut). |
| Bildirim sıklığı | 2 saatte bir hatırlatma **kaldırılır** → günde en fazla 2 alışkanlık bildirimi (R3, R1, R4, R6 hepsi aynı yönde). Partner eylem bildirimleri (cevapladı/mesaj/anı/tepki) ayrı sınıf, sınırsız ama paketlenir (bundle). |
| Serbest mesajlaşma, sanal evcil hayvan, Live Activity, lifetime plan, haftalık abonelik | **Yapılmaz** (R1, R5, R6 "yapma"). Bağlamsal sohbet modeli korunur. |
| Fiyat | Atcha+ **₺119,99/ay**, **₺699,99/yıl**, yıllıkta 7 gün deneme, "biriniz alır, ikiniz kullanırsınız" (R5). Mağaza ürünlerini sahip oluşturur (§0.5). |
| Ödeme altyapısı | Mevcut `in_app_purchase` + `verify-purchase` + `store-notifications` Edge Function'ları korunur (zaten 86 Deno testiyle var). RevenueCat'e geçiş YOK (sahip isterse ayrı iş). |
| Ürün adı (mağaza) | Uygulama adı "Atcha HS" kalır; mağaza başlığı **"Atcha HS: Çift Soruları & Oyun"** (30 karakter). Kategori: Lifestyle (R4). |
| North Star | **W3C** = son 7 günde en az 3 ayrı günde iki partnerin de katıldığı ortak etkileşimi (joint reveal) olan çift sayısı (R6, R1 WAC-3 ile aynı). |
| Aktivasyon tanımı | İki partnerin ilk ortak cevabı açması (`first_joint_reveal`), kayıt değil (R1, R6). |
| Sürüm | Kullanıcıya görünen **1.0.2** kalır; build numarası her yeni APK'da +1 (son: 5). |

### 0.5 Dış engeller (agent yapamaz; işin geri kalanına devam et, finalde listele)
1. **Xcode lisansı** (`sudo xcodebuild -license accept`) + Apple Developer hesabı → iOS build, TestFlight, iOS widget doğrulaması.
2. **Fiziksel cihazlar** (en az 1 iPhone + Samsung + Xiaomi/Oppo) → gerçek push teslim sertifikası (R3 §İki telefonla test). Emülatör testi (§WS3.6) bunun yerine geçmez.
3. **Mağaza ürünleri**: Play Console + App Store Connect'te `atcha_plus_monthly` / `atcha_plus_yearly` (TL fiyatlar, 7 gün deneme), Play hesabı türü (kişisel hesapsa 12 test kullanıcısı × 14 gün kapalı test, R4 §Google Play yayın yolu).
4. **atcha.app alan adı**: `/.well-known/assetlinks.json` ve `apple-app-site-association` yayınlanması (içerikleri agent `docs/release-1.0.2/deeplinks/` altına hazırlar).
5. **Uzman**: çift/ilişki alanında klinik psikolog (incelemeci) — yoksa hiçbir içerik "uzman gözden geçirdi" etiketi almaz.
6. **KVKK hukukçusu** + Supabase proje bölgesinin dashboard'dan teyidi (CLI `region: None` döndürüyor; R4 §KVKK).
7. Gerçek kullanıcı dağıtımı (creator, mağaza yayını) sahip onayıyla.

## 1. Bugünkü durum (build 5 itibarıyla) — kısa

- Tamam: flörtöz varsayılan + günde tam 1 flörtöz tur (005/007), 137 satırlık Türkçe doğallaştırma (006,
  üretimde), Türkçe UI/push metinleri, "Mesaj yaz…" bağlamsal sohbet, iki sütunlu Anılar + öneri satırı,
  Bugün dikey ilerleme rayı (x/3), sade tema simgeleri (ObjectGlyph), Keşfet tek kalan kart tam genişlik,
  Atcha HS adı/çift ikonu, Firebase public config APK'da, `FCM_SERVICE_ACCOUNT_JSON` üretimde, dispatcher 200.
- Testler (build 5): Flutter 704/0/0, backend 268/0/6, Edge 86/0/0, render 120/0/0, hosted smoke 13/0/0.
- Kapanmamış red flag'ler: **(1)** dağıtım yok, **(2)** push gerçek cihazda kanıtsız + widget/ritim yok,
  **(3)** gelir kanıtsız, **(4)** uzman/bilimsel dayanak yok, **(5)** ölçüm yok + partnersiz deneyim zayıf.
- Bilinen gizli hata: §2.

## 2. P0 HOTFIX — seed / migration sapması (İLK İŞ)

**Sorun:** `supabase/seed.sql` hâlâ 006 öncesi Türkçe metni içeriyor (örn. `pr_eglenceli_12` "Kedilerle ilgili kural",
`tot_aile_01` "Haberleşirken: kısa arama / uzun mesaj?"). Seed her satırı `on conflict (id) do update` ile yazar ve
`supabase_production.sh` `--include-seed` kullanır → seed bir daha uygulanırsa **üretimdeki 137 düzeltme geri gider**.
Taze yerel yığın da (migration → seed) aynı şekilde geri alır.

**Yap:**
1. `docs/release-1.0.2/evidence/turkish-copy-edits.json` (137 kayıt; prompt_tr / options_tr before→after) kullanarak
   `seed.sql`'deki ilgili `tr` metinlerini script ile güncelle (yalnız tr; id/sıra/en dokunma).
2. Test ekle (`backend_test/test/content_integrity_test.dart` içine veya ayrı): seed uygulanmış yığında 137 satırın
   tr metni `turkish-copy-edits.json` "after" ile birebir; `pr_eglenceli_12` seçenek a = "Kedilerle".
3. Bundan sonra her içerik değişikliği **hem migration hem seed**'e yazılır (§WS1.6 kuralı).
**Kabul:** taze yığında (migration+seed) içerik = üretim; test yeşil; `python3 tool/content/validate.py` geçer.

## 3. Ürün tezi (tüm işlerin pusulası)

> Atcha HS, Türkçe konuşan çiftlerin her gün birkaç dakikada birbirini yeniden keşfettiği; **önce ayrı cevaplayıp
> sonra birlikte açtığı**, cevabın altında konuştuğu ve ilişkisinin anılarını tek mahrem alanda biriktirdiği ilişki ritüeli.

Birleşim (R1 §Rakiplerin dört avantajı): **Agapé sadeliği** (Bugün = tek net ritüel) + **Paired güven katmanı**
(şeffaf içerik provenance, rehberli yolculuklar) + **Between hafızası** (anılar, özel günler, "geçen yıl bugün") +
**Widgetable ambient varlığı** (ana ekran widget'ı). Fark yaratan: **Türk kültürü** (§WS1) + bağlamsal sohbet.

## 4. İş akışları (WS) — öncelik sırasıyla

Öncelik: **P0** = 1.0.2 final'e girmeden yayın yok · **P1** = 1.0.2'de olmalı · **P2** = zaman kalırsa, yoksa
sonraki sürüm planına yaz. Her WS sonunda: analyze, ilgili testler, gerekiyorsa render, commit.

---

### WS1 (P0) — Türk Kültürü Paketi: ~480 yeni soru (yeşil bayrağı büyüt)

**Amaç:** Mevcut 984 sorunun yaklaşık yarısı kadar (**480**) yeni, doğal Türkçe, Türkiye'deki çiftlerin gerçek
hayatından içerik. Sahip örnekleri (birebir kullanılacak):
- "Partnerin kıyafetine karışsa tepkin ne olur?"
- "Partnerimin kıyafetime karışması ayrılık sebebidir." (görüş ifadesi → katılım ölçeği)
- "Partnerinin ailesi seni kabul etmezse ne yaparsın?"
- "Partnerinin ailesi senden hayat tarzını değiştirmeni istese ne yaparsın?"

**1.1 Paketler (6 yeni paket × 80 soru = 480).** Paket id regex `^[a-z0-9_]{2,40}$`, soru id regex `^[a-z0-9_]{2,60}$`.

| Paket id | Başlık (tr / en) | Ücret | Kapsam (örnek konular) |
|---|---|---|---|
| `kayin_aile` | Aileler & Kayınlar / Families & In-laws | Ücretsiz | Ailenin kabulü, kayınvalide/kayınpeder, ziyaret sıklığı, bayramda kimin evi, aileye haber verme, aile WhatsApp grubu, ailenin hayat tarzına karışması, "bizim evde böyle yapılır", ailelerin tanışması, torun baskısı (R2: kök aile konusu Türkiye'de araştırılmış — Öselemiş & Türkdoğan 2024) |
| `sinirlar` | Sınırlar & Kıskançlık / Boundaries & Jealousy | Ücretsiz | Kıyafete karışma, telefon/şifre, sosyal medya (story, beğeni, takip), karşı cins arkadaş, gece dışarı çıkma, konum paylaşımı, "nerdesin?" mesajı, eski sevgili sınırı (yalnız sınır/ihtiyaç çerçevesi, R2) |
| `bizim_evde` | Bizim Evde / At Home, Turkish Style | Ücretsiz | Çay/kahve ritüeli, serpme kahvaltı, misafir ağırlama, habersiz gelen komşu, ev işleri bölüşümü, annenin yemekleri, kumanda/dizi/maç, yazlık, taşınma, ev hayvanı, terlik meselesi |
| `dugun_nisan` | Söz, Nişan, Düğün / Engagement & Wedding | Premium | Kız isteme, söz/nişan, takı töreni, çeyiz, düğün yeri/şehri, kına, halay, düğün masrafı, nikâh şahidi, aile beklentileri, sade mi gösterişli mi |
| `gelenek_degerler` | Gelenekler & Değerler / Traditions & Values | Premium | Bayramlar, Ramazan/iftar, memleket, inanç farkları (saygı çerçevesi), askerlik, ad koyma, adetler, batıl inançlar (nazar boncuğu vb. eğlenceli), yılbaşı, kutlama alışkanlıkları |
| `para_hayat` | Para & Hayat Düzeni / Money & Life | Premium | Hesabı kim öder, düğün altını/takı kimin, ailelere maddi destek, kira/ev alma, ortak hesap, maaş günü, kredi kartı, birikim, iş/şehir değiştirme, hayat pahalılığı |

Ücret dağılımı başlangıç kararıdır; free çekirdek güçlü kalsın diye 3 paket ücretsiz (R5 §Ücretsiz ve Premium ayrımı).

**1.2 Her paketin iç dağılımı (80):** turlar her oyun türünde ≥5 ister; günlük havuz `game_type_id=null`.

| Tür (`game_type_id`, `format`) | Adet | Not |
|---|---|---|
| Günün sorusu (null; text 8, choice 6, scale 4, binary 2) | 20 | `presentation` uygun değer (`question`, `would_you_rather`, `check_in`, `conversation`…); `daily_rank` yalnız R0–R1'e |
| `predict` (text/choice/scale) | 14 | "Ne kadar benziyoruz?" — kendin için cevapla |
| `this_or_that` (binary, a/b) | 14 | "A mı, B mi?" kalıbı; "A / B?" YASAK |
| `who_more` (who, options null) | 10 | Yalnız oyunbaz davranış; "hangimiz daha kıskanç/toksik/bencil" gibi karakter yargısı YASAK (R2) |
| `what_would_you_do` (choice, 3–4 seçenek, 1. tekil şahıs) | 14 | Sahip örnekleri burada; seçenekler birbirine paralel ("…sorarım / …söylerim / …denerim") |
| `red_green` (binary, ids `red`/`green` sabit etiketler) | 8 | Kişilik değil **davranış** ifadesi; bağlamsal (R2 §Kırmızı/yeşil bayrak) |

Sahip ifadesi "…ayrılık sebebidir." → günlük havuz dışı `predict` **scale**: prompt
`“Partnerinin kıyafetine karışması ayrılık sebebidir.” Ne kadar katılıyorsun?`, `scale_labels`
min "Hiç katılmıyorum" / max "Tamamen katılıyorum". Aynı kalıp başka görüş ifadeleri için kullanılabilir.

**1.3 Ton ve dil kuralları** (R2 release checklist + önceki 006 dersleri):
- Doğal Türkiye Türkçesi, sıcak, kısa; çeviri kokan yapı yok. "Partnerin" kullanılabilir ama aynı soruda iki kez geçmesin; bağlam uygunsa "sevgilin".
- mı/mi/mu/mü ünlü uyumu; â/î imlası (nikâh, kâğıt, hâlâ); seçenekler dilbilgisel olarak paralel.
- Cinsiyet varsayımı yok ("erkek öder", "kadın yemek yapar" gibi kalıplar sorulabilir ama **soru** olarak, norm olarak değil); kalıp yargı/essentialism yok ("Türk aileleri böyledir" yok).
- Din/inanç: saygılı, kimseyi doğru/yanlış ilan etmeyen; yalnız `gelenek_degerler`, R2 seviye.
- Kontrol davranışları (kıyafet, telefon, konum): seçeneklerde "kabul ederim" ile "sınır koyarım" ikisi de olabilir ama ifade **normalleştirmez**, açılış sonrası "doğru cevap" gösterilmez.
- Her soru tr **ve** en (İngilizce sade, doğru; tr'den çeviri değil anlam eşdeğeri).
- Mevcut 984 ile yakın tekrar yok (embedding/benzerlik kontrolü; `tool/content/` desenleri).

**1.4 Örnek kalite çıtası** (üretimde bu tonda; birebir kullanılabilir):
- kayin_aile · wwyd: "Partnerinin ailesi seni kabul etmezse ne yaparsın?" → "Zaman tanır, sabırlı olurum" / "Önce partnerimle aramızda konuşurum" / "Onlarla açık açık konuşmayı denerim" / "Mesafemi korurum"
- kayin_aile · wwyd: "Partnerinin ailesi senden hayat tarzını değiştirmeni istese ne yaparsın?" → "Neyi kastettiklerini anlamaya çalışırım" / "Sınırımı nazikçe ama net söylerim" / "Önce partnerimin ne düşündüğünü sorarım" / "Küçük şeylerde uyarım, önemlilerde uymam"
- kayin_aile · this_or_that: "Bayram sabahı: önce seninkiler mi, önce benimkiler mi?"
- kayin_aile · who_more: "Hangimiz aile yemeğinde 'bir tabak daha' teklifine hayır diyemez?"
- sinirlar · wwyd: "Partnerin kıyafetine karışsa tepkin ne olur?" → "Neden rahatsız olduğunu sorarım" / "Kararın bende olduğunu söylerim" / "Bu seferlik değiştirir, sonra konuşuruz" / "Tartışırız, sakinleşince konuşuruz"
- sinirlar · red_green: "Partnerinin telefonunu habersiz karıştırmak."
- sinirlar · daily text (R1): "İlişkide 'bu benim alanım' dediğin bir şey ne?"
- bizim_evde · daily choice: "Misafir gelecek; evde ilk neyi toparlarsın?" → Salonu / Mutfağı / Banyoyu / Hiçbirini, böyle gelsinler
- bizim_evde · this_or_that: "Pazar kahvaltısı: serpme mi, çay ve tost mu?"
- dugun_nisan · this_or_that: "Kız isteme: geleneksel mi, sade bir aile yemeği mi?"
- dugun_nisan · who_more: "Hangimiz düğünde halaya ilk kalkar?"
- gelenek_degerler · this_or_that: "Bayram tatili: aile ziyareti mi, ikimize kısa bir kaçamak mı?"
- para_hayat · wwyd: "Ailen maddi destek istedi ama bu ay bütçeniz sıkışık. Ne yaparsın?"
- para_hayat · red_green: "Ortak bütçeden habersiz büyük bir harcama yapmak."

**1.5 Üretim süreci (alt-agent'lı):**
1. Şema dosyası `tool/content/kultur/schema.json` + paket başına JSON (`tool/content/kultur/<paket>.json`).
2. **6 yazar alt-agent** (paket başına bir tane, paralel; her biri yalnız kendi JSON dosyasına yazar). Brief'e §1.2–1.4 ve
   mevcut 984'ün o konudaki örneklerini ver.
3. **Doğrulayıcı betik** `tool/content/kultur/validate_kultur.py`: id/regex, format–options uyumu (DB CHECK ile aynı),
   dağılım tablosu, tr+en dolu, "/" kalıbı yok, mı/mi ünlü uyumu sezgisi, uzunluk (prompt ≤140 karakter, seçenek ≤48),
   yakın tekrar (mevcut 984 + kendi içinde), yasak kelime listesi (toksik, narsist, kesin, %…).
4. **Bağımsız Türkçe critic alt-agent** (006'daki gibi P0/P1/P2) → P0/P1'lerin tamamı düzeltilir.
5. **Risk/etiket alt-agent'ı**: her soruya §WS2.1 metadata'sı (R0–R3 vb.). R3 çıkan soru eklenmez.
6. **Yazım:** yeni migration `2026100900xx_kultur_paketi.sql` (paketler + sorular, `on conflict (id) do nothing`) **ve**
   aynı satırlar `seed.sql`'e (seed = kaynak, upsert). Paket `art` anahtarı `is_art_key` sözlüğünden; istemci
   `AtchaObject.forPack` eşlemesine 6 yeni paket ekle (`lib/design/art/atcha_object.dart` `_packs`).
7. Günlük havuz: yeni R0–R1 günlük soruların `daily_rank`'ları mevcut sırayla harmanlansın (ör. her 3. gün bir kültür
   sorusu); R2 günlük havuza girmez. Seçim fonksiyonunu oku (`daily_rank` kullanan migration'lar: `…000300_content`,
   `…000400_activities`, `…02000200_daily_formats`) ve gerekiyorsa ileri migration ile harmanla.

**1.6 Kabul:**
- 480 soru (±10), 6 paket, dağılım tablosu birebir; validate betiği + `tool/content/validate.py` geçer.
- Backend test: her yeni pakette her oyun türü ≥5 aktif; ücretsiz/ücretli bayrakları doğru; ücretsiz çift premium
  paketi turda görmez; flörtöz kuralı etkilenmez; turlar yeni paketlerden de seçilebiliyor.
- İçerik değişmez kontrolü: mevcut 985 satırda **sıfır** değişiklik (006 desenindeki diff betiğiyle).
- Critic raporunda açık P0/P1 yok; `docs/release-1.0.2/evidence/kultur-paketi.json` (sayılar + örnekler).
- Keşfet'te 6 yeni paket görünür (sade simge), render 2× yazıda taşma yok.

---

### WS2 (P0) — İçerik bilimi, güvenlik ve güven katmanı (red flag 4)

**2.1 Metadata şeması** (R2 §Önerilen etiket şeması). İleri migration ile `questions`'a:
`construct text` (curiosity, self_disclosure, responsiveness, capitalization, appreciation, self_expansion,
empathic_accuracy, repair, sexual_communication, shared_meaning, family_boundaries, play),
`depth smallint 1–5`, `risk text check in ('R0','R1','R2','R3')`, `target_effect text`, `cultural_tags text[]`,
`intensity text` (flörtöz için `low|medium|high`), `score_policy text default 'no_score'`, `followup_type text`
(curiosity|validate|capitalize|action|none), `review_level text default 'editorial'`
(editorial|science|clinical|safety), `evidence_ids text[]`, `reviewed_by text`, `reviewed_at timestamptz`,
`content_version int default 1`. Yeni tablo `evidence_sources(id, citation, doi, url, grade A–D, summary_tr)` —
R2 kanıt tablosundaki kaynaklarla doldur (Aron 1997, Collins & Miller 1994, Laurenceau 1998, Gable 2004,
Algoe 2010, Aron 2000, Sened 2017, Simpson 2003, Mallory 2022, Kernová 2025, Doss 2016, Öselemiş & Türkdoğan 2024).

**2.2 Triage:** 984 + 480 sorunun tamamı etiketlenir (alt-agent + kural tabanlı; AI etiketi yalnız triage, R2 §Audit pipeline).
R2/R3 kümeleri (cinsellik, kıskançlık, eski sevgili, para, aile çatışması, ihanet, ruh sağlığı) ayrı listede.
**R3** → `is_active=false` (geçmiş korunur). R2 → günlük havuzdan çıkar (`daily_rank=null`), yalnız seçilen
paket/turda. Ardışık iki R2 aynı turda gelmesin (tur seçimine kural).

**2.3 Kritik başarısızlık denetimi** (R2 §Critical fail): teşhis/etiket ("narsist", "toksik"), normatif seks sıklığı,
eski sevgili/çekicilik yarıştırma, victim-blaming, "affetmelisin" telkini, cinsiyet özcülüğü → yeniden yaz veya pasifleştir.
Özellikle **tüm `red_green` (81) ve `who_more` (103)** satırları bu gözle denetlenir; yeniden yazımlar 006 deseninde
(yalnız tr, id/sıra sabit, içerik diff betiği ile 0 id/en değişikliği).

**2.4 Flörtöz yoğunluk:** `tone='flirty'` satırlara `intensity`. **low** = mevcut varsayılan açık davranış.
**medium/high** = `tone_consents`'e yeni sütun `allow_bold boolean default false`; çift için ancak iki taraf da
ayrı ve gizli açarsa gelir; tercih partnere görünmez (mevcut gizlilik deseni). Ayarlar'da "Daha cesur sorular"
anahtarı + açıklama. Bildirim önizlemesinde flörtöz ipucu asla yok. Mağaza yaş derecesi bu içerikle dürüst
doldurulur (R4 §Mağaza policy).

**2.5 "Bu soru neden burada?"** — açılmış cevap ekranında küçük ⓘ: construct'ın Türkçe açıklaması, `evidence_sources`
kaydı (yazar, yıl, ne gösterir/ne göstermez), "Bu soru klinik bir test değildir." ve inceleme düzeyi. Uzman yoksa yalnız
"Atcha içerik ekibi" der (R2 §Uzman imzası, R1 Expert Review Badge — badge ancak gerçek inceleme sonrası).

**2.6 Açılış ekranında mekanizma köprüsü** (R2 §Reveal ekranı): `followup_type`'a göre tek satırlık sohbet önerisi
(capitalize: "İyi haberi büyüt: en güzel kısmı neydi?"; validate: "Çözmeden önce: ne anladığını bir cümleyle yaz.";
curiosity: "Bunu neden seçtiğini merak ediyor musun?"). Tahmin oyunlarında "doğru/yanlış" yerine **fark** ve merak.
Tepki setine metin mikro-tepkiler: "Seni anladım", "Bunu bilmiyordum", "Daha çok merak ettim", "İyi geldi".

**2.7 Güvenlik ve kriz** (R2 §Etik, R4 §KVKK): Ayarlar > "Destek ve güvenlik" ekranı: R2'deki uyarı metni (terapi değildir…),
**112**, **ALO 183**, **KADES** bilgileri; partnere bildirim üretmez, geçmişte görünmez; hızlı çıkış. Onboarding/ayarlarda
kısa sorumluluk metni. Her günlük soruda **"Bu soruyu geç"** ve "Bize uygun değil" geri bildirimi (Agapé 2026 skip, R6).

**2.8 Uzman hazırlığı:** `docs/content/uzman-inceleme-protokolu.md` — roller (Scientific Editor, Clinical Reviewer,
Domain Reviewer, Content Editor), kontrol listesi (R2 0–2 puanlı 8 madde, eşik 14/16 + critical fail), ilk inceleme
kuyruğu (40 rehber + en çok gösterilen 150–200 soru + tüm R2). `review_level='clinical'` yalnız gerçek uzman
imzasıyla yazılır (dış engel §0.5-5).

**Kabul:** migration + seed; tüm aktif satırlarda risk/construct dolu; R3 sayısı raporlanır (0 bekleniyor); red_green/who_more
denetim raporu `docs/release-1.0.2/evidence/content-safety-audit.json`; skip/ⓘ/güvenlik ekranı widget testleri; içerik
değişmez kontrolü (id/en) yeşil.

---

### WS3 (P0) — Bildirim sistemi yeniden tasarımı (red flag 2)

Kaynak: R3 §Önerilen bildirim matrisi, §Push güvenilirliği; R6 §default notification policy.

**3.1 Politika (ileri migration, mevcut `notification_outbox` / `pref_allows` / zamanlayıcı üzerine):**
- 10/12/14/16/18/20 hatırlatma döngüsü ve 20:00 "son dört saat" aciliyeti **kaldırılır**.
- **Günlük hatırlatma:** kullanıcının seçtiği saatte 1 adet (varsayılan 20:00; seçenekler Sabah 09:00 / Öğle 13:00 /
  Akşam 20:00 / Özel). Cevapladıysa veya o gün partner olayı geldiyse bastırılır.
- **Koşullu akşam hatırlatması:** yalnız seçilen saat ≤17:00 ise ve hâlâ cevap yoksa, ≥4 saat sonra (tercihen 20:00–21:30) 1 adet.
- **Alışkanlık sınıfı üst sınırı:** günlük + akşam + ritim toplamı **≤2/gün**.
- **Partner sınıfı** (cevapladı, ikiniz de tamamladınız, mesaj, tepki, anı): anında; aynı başlıkta 5–10 dk içinde paketle;
  kullanıcı son 3 dk içinde uygulamadaysa push yok; "partner cevapladı" gelince bekleyen günlük hatırlatma iptal.
- Sessiz saat 23:00–08:00 (alışkanlık sınıfı ertelenir).
- TTL: partner_answered 6 sa, mesaj 24 sa, günlük hatırlatma gün sonu, yıldönümü 24 sa (R3 §TTL). FCM önceliği: partner
  olayları high, hatırlatma normal; görünmez/silent işler için high ASLA (R3, Firebase deprioritization).
- Partner bağlanmadan alışkanlık push'u yok (R3).
- Metinler (R3/R6 önerileri, Türkçe doğal): "Bugünün sorusu hazır. Birkaç dakikan varsa başlayalım." · "{Ad} cevabını bıraktı.
  Sen de cevaplayınca ikinizinki birlikte açılacak." · "Cevaplarınız açıldı. Bakalım nerede buluştunuz." · "{Ad} sana yazdı." ·
  akşam: "Bugünün sorusu sizi bekliyor. Bir dakikanız yeterli." Push_copy.ts tr metinleri + testleri güncelle.
**3.2 Tercih merkezi:** Ayarlar > Bildirimler: kategoriler (günün sorusu & hatırlatma, partner cevapları, mesajlar, tepkiler,
anılar, özel günler, ritim) + saat seçici + "en fazla 2 hatırlatma" sözü. Yeni kullanıcıda hepsi açık; kayıtlı `false` asla `true`'ya çevrilmez.
**3.3 İzin akışı:** ilk açılışta izin İSTEME. Partner bağlandı + ilk cevap verildi anında ön ekran: "Partnerin cevapladığında haber
verelim mi? Günde en fazla 2 hatırlatma göndeririz." → "Haber ver" → OS izni (Android 13+ POST_NOTIFICATIONS). Reddedilirse
uygulama içi bekleyen göstergeler (R3 §Permission).
**3.4 Telemetri zinciri** (R3 §Push instrumentation): `notification_id`, `cause_event_id`, durumlar
intent_created → suppressed(neden) → provider_requested → provider_accepted → opened → deep_link_landed → target_completed;
cihaz bilgisi (platform, os, üretici, app_version, permission_state). İstemci `push_opened` / `deep_link_landed` olaylarını
`analytics_events`'e yazar. Bayat token temizliği.
**3.5 Testler:** backend: üst sınır, bastırma, paketleme, sessiz saat, TTL alanı, opt-out korunur, kendine bildirim yok;
Edge: dispatcher öncelik/TTL eşlemesi; Flutter: tercih ekranı, izin ön ekranı.
**3.6 Emülatör uçtan uca (fiziksel cihaz yerine geçmez, yine de yap):** `sdkmanager "emulator" "system-images;android-35;google_apis_playstore;arm64-v8a"`
(~2–3 GB; disk ≥15 GB boş olmalı), AVD oluştur, release APK'yı kur, test hesabı A ile giriş; partner B hesabı API ile
(quality_smoke deseni: geçici hesaplar, sonunda temizle) cevaplar → emülatörde bildirim gelir mi, dokununca doğru ekran mı,
arka plan/kapalı uygulama senaryoları. Sonuç `docs/release-1.0.2/evidence/push-emulator.json`. Gerçek cihaz matrisi
(R3 §Android marka kontrol listesi, launch gate kutuları) `docs/release-1.0.2/push-device-protocol.md`'ye yazılır ve
**sahip tarafından** koşulacak şekilde bırakılır.
**Kabul:** alışkanlık ≤2/gün kanıtlı (test); eski 2 saatlik slotlar üretimde yok (migration sonrası sorgu); emülatörde partner
olayı → bildirim → deep link geçti (veya neden geçmediği kanıtla raporlandı); final raporda "fiziksel cihaz: DOĞRULANMADI" dürüstçe.

---

### WS4 (P1) — Birlikte Ritim (suçlamasız çift serisi)

Kaynak: R3 §Birlikte seri (Silverman & Barasch 2023, JCR: kişisel suçlama → daha çok bırakma; onarılabilir seri → %85 devam),
R1 §Forgiving Biz Serisi, R6 §Weekly rhythm.
- Ad: **"Birlikte Ritim"**. Gün sınırı çiftin saat diliminde **04:00**.
- Gün sayılır: aynı gün iki partner de en az bir ortak öğeyi tamamladıysa (günün sorusu, quiz turu veya oyun turu için ikisinin
  cevabı) **veya** biri anı ekleyip diğeri o gün yorum/tepki bıraktıysa. Yalnız uygulamayı açmak/emoji yetmez.
- İlk 2 gün "Ritminiz kuruluyor"; 3. ardışık günden itibaren "X gündür birbirinize dönüyorsunuz".
- Ayda **2 otomatik mola günü**; mola bitmişse **48 saat içinde** ikisinin cevaplayacağı tek soruluk "Geri bağlanma" ile onarım;
  "Tatildeyiz" modu (3–14 gün, guilt push yok); uzun kopuşta sıfırlanır ama **en uzun ritim** saklanır.
- Metinler suçlamasız: "Bugünkü küçük adımınız kaldı." · "Ritminiz devam ediyor." Asla partner adıyla suçlama.
- Sunucu otoriter: `couple_rhythm` tablosu + olay tetikleyicileri/RPC; `get_today_all`'a ekle; Bugün başlığında küçük rozet
  (ilerleme rayıyla uyumlu), Biz'de en uzun ritim.
- Aynı haftalık hedef: "Bu hafta 3 ortak gün" (W3C ile aynı tanım).
**Kabul:** backend testleri (saat dilimi, 04:00 sınırı, mola, onarım, tatil, eşzamanlılık, iki partnere simetri); widget testleri; metin denetimi.

---

### WS5 (P1) — Ana ekran widget'ı V1 (Android doğrulanır, iOS hazırlanır)

Kaynak: R3 §Widget, R1 §Teknik mimari, R6 §Widget teknik önerisi.
- Tek widget "**Bugün**" (küçük + orta): `Sen ✓ · {Ad} bekleniyor` / `İkiniz de tamamladınız ✓`, ritim günleri, sonraki özel güne
  kalan gün. Dokununca ilgili ekrana deep link. Cevap/soru metni, flörtöz ipucu, fotoğraf YOK. "Son güncelleme 18:42" bayat durumu;
  boş/siyah widget yok.
- Android: `home_widget` paketi + native AppWidget (Glance veya RemoteViews) modülü; güncelleme olay tabanlı (uygulama açılışı,
  cevap, partner push'u işlenince), periyodik ≥30 dk. Görünmez high-priority push ile güncelleme YAPMA.
- iOS: WidgetKit extension + App Group kodu yazılabilir ama Xcode olmadan derlenemez → `ios/` proje dosyasını bozma riskine
  girme; kodu `ios/AtchaWidget/` altında hazırla, entegrasyon adımlarını `docs/release-1.0.2/ios-widget.md`'ye yaz (dış engel).
- Ücretsiz; tema/düzen varyantları ileride Premium (R5).
**Kabul:** Android emülatörde widget eklenir, durumlar doğru, ekran görüntüsü kanıtı; Flutter snapshot testleri.

---

### WS6 (P0) — İlk açılış, partnersiz değer ve davet (red flag 5 + 1)

Kaynak: R6 §Partner gelmeden çalışan onboarding (ekran ekran metinler), R1 §Partner Waiting Room, R5 Agapé v3.54.
- **Starter question:** girişten hemen sonra, davetten önce düşük riskli bir soru ("Birlikte geçirdiğiniz sıradan bir günü güzel
  yapan küçük şey ne?"); cevap "mühürlenir": "Cevabın hazır. Partnerin de cevaplayınca ikinizinki birlikte açılacak."
  (Solo çift altyapısı cevabı saklayabiliyor — doğrula.)
- **Soru taşıyan davet:** paylaşım metni "Sana Atcha HS'te bir soru bıraktım. Sen de cevaplayınca ikimizinki birlikte açılacak: {link}
  Kodumuz: {code}". WhatsApp/Paylaş/Kodu kopyala. Link token'ı PII taşımaz (mevcut 8 haneli kod).
- **Bekleme odası** (boş ekran yerine, R6): "Senin tarafın tamam ✓ · {Ad} katılınca haber vereceğiz" + yalnız üç şey: kendin için bir
  soru, bir buluşma fikri kaydet, özel gün/başlangıç tarihi ekle. 24 saat sonra tek "davetin hâlâ açık" hatırlatması (uygulama içi);
  72 saat sonra partnersiz mod (kendi soruların, fikirler, rehber önizleme). Suçlayıcı metin yok.
- **Davet edilenin karşılaması:** link ile gelen kişi önce "{Ad} sana bir soru bıraktı" ekranını ve aynı soruyu görür; cevaplayınca
  **ilk ortak açılış** (aha anı) + 3 emoji + tek sohbet önerisi.
- **Derin link:** Android App Links (`autoVerify`) + Play Install Referrer ile kurulum sonrası kodu otomatik doldurma; iOS Universal Links
  (dosyalar `docs/release-1.0.2/deeplinks/`'te hazır, yayını dış engel). Bağlam kaybolursa kod girişi her zaman yedek.
  Firebase Dynamic Links KULLANMA (kapandı, R6).
- **Eşleşme sağlamlığı:** idempotent pair; "bağlanıyor…" ekranında takılma için yeniden dene/onar akışı (Agapé TR yorumu dersi, R1).
- **Partner pasifse:** aktif tarafa "Cevabın güvende. Partnerin katıldığında açılacak."; pasif tarafa 72 saatte bir en fazla 1 push.
**Kabul:** widget/integration testleri (davet metni, bekleme odası, karşılama, kod yedeği); backend: starter cevabı partner gelince
aynı öğede birleşir; render (iki tema, 2× yazı).

---

### WS7 (P0) — Ölçüm sistemi (red flag 5)

Kaynak: R6 §Önerilen event şeması, §Dashboard seti; R1 §İlk otuz gün event listesi; R4 §Minimum event sözlüğü.
- `analytics_events` izinli isim listesini genişlet (ileri migration): `starter_question_viewed`, `starter_answer_submitted`,
  `invite_created`, `invite_shared`(channel), `invite_link_opened`, `first_open_with_invite`, `pair_completed`, `first_joint_reveal`,
  `joint_reveal`, `reaction_sent`, `context_message_sent`, `quiz_completed`, `game_completed`, `memory_created`, `special_date_added`,
  `notification_permission_prompted/result`, `push_opened`, `deep_link_landed`, `widget_added`, `widget_tapped`, `rhythm_day_completed`,
  `rhythm_repaired`, `question_skipped`, `content_not_for_us`, `paywall_viewed`(trigger), `trial_started`, `purchase_verified`,
  `share_card_created/shared`, `unpair_completed`, `account_deleted`. Property allow-list (id, kategori, kova; **metin yok**).
- Sunucu tarafı türetilmiş olaylar (ör. `first_joint_reveal`, `pair_completed`) RPC'lerin içinde yazılır (istemciye güvenme).
- SQL görünümleri: `analytics.v_funnel` (install→starter→invite→pair→first_joint_reveal→D7), `v_couple_daily_facts`,
  `v_w3c_weekly`, `v_pair_retention` (D1/D7/D30), `v_push_funnel`, `v_paywall_funnel`. Yalnız service role okur.
- `tool/analytics/weekly_report.mjs`: haftalık 9 sayı + 3 koruma (R6 §executive dashboard) — konsola; hassas veri yok.
- Deney ataması **çift** seviyesinde (`experiments` tablosu; partnerler aynı kolu görür).
**Kabul:** backend testleri her kritik olayın tam bir kez yazıldığını doğrular; görünümler yerel yığında anlamlı sonuç verir; KVKK
envanteri `docs/release-1.0.2/kvkk-veri-envanteri.md` (tablo → kategori → amaç → saklama).

---

### WS8 (P0) — Gelir modeli ve paywall (red flag 3)

Kaynak: R5 §Önerilen Atcha fiyat mimarisi, §Paywall yerleşimleri ve Türkçe metin, §Uçtan uca ödeme test planı.
- Ürünler: `atcha_plus_monthly` ₺119,99, `atcha_plus_yearly` ₺699,99 (+7 gün deneme). Kodda id'ler sabit; fiyat mağazadan gelir.
- **Asla ücretli olmayacaklar:** davet, eşleşme, ilk ortak açılış, günün sorusu, günün quiz+oyunu, bağlamsal sohbet, temel anılar,
  özel günler, temel widget, flörtöz tercih kontrolü, veri dışa aktarma. Premium: tüm paketler istendiğinde, sınırsız tur, Mini
  Yolculuklar, gelişmiş içgörüler, widget temaları, özel gün paketleri.
- **Yumuşak paywall** yalnız ilk ortak açılış SONRASI ve içerik niyeti anında; metinler R5'teki gibi ("Bugünkü bağınız ücretsiz. Hep öyle
  kalacak." · "Tek üyelik, ikiniz için." · yıllıkta toplam ücret ve yenileme tarihi aynı ekranda). Yasak metinler R5 listesi.
- Çift entitlement mevcut sistemle; ayrılık kuralları (satın alan tutar, diğer taraf ücretsize iner, kimsenin verisi silinmez, yeni
  partnere taşınır) test edilir.
- Test matrisi (R5): başarı, iptal, bekleyen, başarısız, çift dokunma, ağ kopması, yenileme, iptal-dönem-sonu, grace, iade/revoke,
  geri yükleme; A alır/B kullanır; çapraz platform; çift ayrılır; tekrarlanan/eski webhook idempotent. Mağaza sandbox'ı dış engel →
  sunucu tarafı fake'lerle (Edge testleri) tamamı; canlı sandbox protokolü `docs/release-1.0.2/billing-test-plan.md`.
**Kabul:** paywall widget testleri; entitlement backend testleri; Edge testleri; copy denetimi; "ilk açılıştan önce paywall yok" testi.

---

### WS9 (P1) — Paylaşılabilir kartlar ve çiftten çifte davet (red flag 1)

Kaynak: R1 §Shareable result cards, R4 §Couple-to-couple loop, R5 Paired Golden Ticket uyarlaması.
- Kartlar (gizlilik güvenli, cevap metni yok): "Bu tur 5 sorudan 4'ünde aynı seçtik", "Hangimiz daha planlı? İkimiz de aynı kişiyi seçtik.",
  "X gündür birlikte" (Biz), "Y günlük ritim". Atcha HS damgası + `atcha.app` + davet/referans kodu. Instagram hikâye formatı (1080×1920)
  ve kare. `RepaintBoundary` → PNG → `share_plus`. "Uyum skoru/yüzde" YOK.
- Referans: yeni çift ilk ortak açılışı tamamlayınca **iki çifte de 7 gün Atcha+** (kurulum değil aktivasyon ödüllendirilir).
**Kabul:** kart render testleri iki temada; referans backend testleri; olaylar ölçülür.

---

### WS10 (P1) — Hafıza değeri (Between dersi)

- "**Geçen yıl bugün**" kartı (Bugün ve Anılar): aynı tarihli eski anı veya ortak cevap varsa.
- Yıldönümü/özel gün yaklaşırken (T−7, T−1) özel gün mini paketi + fikir önerisi.
- Anı bütünlüğü: dışa aktarmada fotoğraflar dahil, silme/ayrılık/geri yükleme testleri; fotoğraf kaybı sürüm kapısıdır (R1, R5).
**Kabul:** testler + render.

---

### WS11 (P2) — Rehberden Mini Yolculuklar + 10 kanıta dayalı rehber

Kaynak: R2 §Kanıta dayalı yeni rehber seti (10 rehber, adımlar ve dayanak), R1/R6 Journeys listesi.
- Mevcut 40 rehberden 5'i 5–7 günlük yolculuğa: "Tartışmadan sonra yeniden bağlanmak", "Para hakkında rahat konuşmak",
  "Birbirimizi hâlâ ne kadar tanıyoruz?", "Yakınlığı canlı tutmak", "Gelecek planlarımız" (Premium).
- R2'deki 10 rehber: Önce Anla Sonra Çöz · İyi Haberi Büyüt · Bugün Sende Neyi Takdir Ettim? · Bana mı Seslendin? · Tartışmayı Yeniden Başlat ·
  Tahmin Et Sonra Sor · Rutinden Bir Adım Dışarı · Biz ve Kök Ailelerimiz · Para Konuşmasına Güvenli Giriş · Yakınlıkta Rahatlık Haritası
  (sonuncusu çift taraflı opt-in). Her birinde evidence_ids.

---

### WS12 (P1) — Mağaza, uyumluluk ve KVKK hazırlığı (red flag 1)

Kaynak: R4 §ASO paketi, §Mağaza policy kontrolü, §KVKK kontrol listesi, §Google Play / App Store yayın yolu.
- `docs/release-1.0.2/store/`: başlık "Atcha HS: Çift Soruları & Oyun", Apple alt başlık "Sevgilinle sorular ve oyunlar",
  Google kısa açıklama "Her gün ayrı cevaplayın, birlikte açın: çift soruları, quizler ve oyunlar.", tam açıklama (R4 taslağı,
  "terapi/bilimsel/uyum" yok), anahtar kelimeler, 6 ekran görüntüsü sırası (R4 tablosu) — ekran görüntüleri screens_test ile üretilir.
- UGC uyumu: mesaj/anı/fotoğraf **Bildir**, **Engelle** (bağlantıyı kaldır + aynı kişiyle yeniden eşleşmeyi engelle), moderasyon kuyruğu
  tablosu, Kullanım Koşulları kabulü (onboarding'de tek onay, KVKK açık rızasından ayrı).
- Hesap silme (var) + ayrılıkta veri davranışı belgesi; gizlilik politikası/Data Safety envanteri (SDK listesi gerçeğe uygun).
- İnceleme notları: önceden eşleşmiş demo çift A+B ve adım adım akış (R4).
- Yaş derecesi: içerik envanterine göre dürüst (flörtöz/cesur içerik).
**Kabul:** belgeler + Bildir/Engelle testleri + yeni ekranların render'ı.

---

### WS13 (P1) — Kalite borcu ve ekran çekimleri

- `screens_test/us_screens_test.dart` (rich_timeline, early_months, …) ve `play_screens_test.dart` (game_free_limit) — kaldırılmış
  zaman çizelgesine kaydıran senaryoları güncel UI'a göre düzelt; kırmızı test kalmasın.
- 2× yazıda Anılar ızgarası: büyük yazıda tek sütuna düşsün (build 5 notu).
- Bugün'ü Agapé sadeliğine yaklaştır: günün sorusu kahraman, quiz/oyun ikincil (mevcut düzen korunur; yalnız metin/ölçü inceltmesi).

---

### WS14 (P0) — Sürüm kapanışı (1.0.2 final)

1. Tüm yeni migration'lar: yerel yığın → backend tam paket → içerik değişmez kontrolleri → üretim `--dry-run` → push (seed DAHİL ETMEDEN
   ya da yalnız §2 senkronu bittikten sonra).
2. Üretim öncesi/sonrası sayımlar (answers, memories, memory_media, discussion_messages, activity_reactions, reactions, couples,
   important_dates, purchases, prediction_verdicts, activities, activity_items, profiles) — veri kaybı sıfır.
3. Hosted smoke'u genişlet: kültür paketi turda seçilebilir, bildirim üst sınırı, starter cevabı, ritim, analitik olayı yazımı, paywall yok-önce-açılış.
4. Tam matris: Flutter (golden hariç), backend, Edge, içerik doğrulayıcıları, render (BORDO/GÜNEŞ × 1×/2× — yeni ekranlar dahil), hosted smoke,
   emülatör push/widget. Her skip açıklanır.
5. `pubspec.yaml` build +1 (6 veya üstü), imzalı APK, `aapt2`/`apksigner`/gizli tarama (önceki sürümlerdeki komutlar), `~/Desktop/Atcha-HS-1.0.2.apk`.
6. Mantıksal commit'ler, push, HEAD == upstream.
7. `docs/release-1.0.2/REPORT-final.md` + bu PROGRESS bölümünü "yapıldı/yapılmadı/engel" ile güncelle.

## 5. Alt-agent orkestrasyonu

- Ana agent planı ve entegrasyonu tutar; **aynı dosyaya iki yazar yok**.
- Paralel güvenli: WS1 paket yazarları (6, ayrı JSON'lar), WS1/WS2 Türkçe critic (salt okunur rapor), WS2 etiketleme (ayrı JSON),
  WS12 belge yazımı. Kod işleri (WS3–WS9) sırayla veya ayrı worktree'lerde; migration numaraları ana agent tarafından atanır.
- Her alt-agent brief'i: hedef dosyalar, kabul kriteri, ilgili R§ bölümleri, yasaklar (§0.2). Alt-agent çıktısı doğrulanmadan
  "bitti" sayılmaz.

## 6. Final rapor şablonu (sahibe)

A. Red flag tablosu (1–5): önce → sonra → kanıt → kalan dış engel · B. Kültür paketi sayıları + örnekler · C. İçerik güvenliği
(R0–R3 dağılımı, denetim) · D. Bildirim politikası + emülatör sonucu (fiziksel cihaz: yapıldı/yapılmadı) · E. Ritim + widget ·
F. Onboarding/davet · G. Ölçüm (olaylar, görünümler, W3C) · H. Gelir (paywall, test kapsamı, mağaza durumu) · I. Test tablosu
(suite | geçen | kalan | atlanan + açıklama) · J. Üretim (migration'lar, sayımlar, smoke) · K. APK (yol, sürüm, build, boyut, imza,
sertifika) · L. Git (dal, HEAD, upstream) · M. Dış engeller listesi (§0.5) ve sahibin yapacakları.

---

# 2026-10-09 Atcha HS 1.0.2 (build 7) — final 1.0.2

Today: daily question title Inter semibold 18 (matches the round cards, was thin Fraunces 24),
smaller art and padding, "Bu soruyu geç" on the progress line, greeting hidden below 720 pt height;
the three cards fit without scrolling on 393×852 and 360×690 (`today_menu_test`). Flutter 721/0/0,
analyzer 0. APK `~/Desktop/Atcha-HS-1.0.2.apk` 1.0.2 (7), sha256 `8bce6320…c0f7`, certificate
`aa81e6a0…6921`. No backend change.

---

# 2026-10-09 Atcha HS 1.0.2 (build 6) — takeover finish, production deploy

Full report: `docs/release-1.0.2/REPORT-final.md`; evidence `docs/release-1.0.2/evidence/build6.json`.

- Recovered from `70297e9` (most of WS1/WS2/WS3/WS6/WS7 already committed); finished the uncommitted
  Atcha+ work and the failed docs agent's output; nothing reset.
- Fixed: `text[]` seed parser (21 tests); the seed's integrity check (fresh chain failed because it still
  treated flirty as premium); an answer for a skipped daily question was stored under the replacement
  (`submit_answer(p_question)` → `question_changed`); a cold-start notification tap landed on Today.
- Production: migrations `20261009000100`–`000700` applied (dry run first); verify-purchase v5,
  store-notifications v5, push-dispatch v8. User data identical before/after; 1,465 questions
  (1,463 active, R3 0). Hosted smoke 19/0.
- Tests: Flutter 719/0/0, backend 297/0/6, Edge 90/0/0, parser 21/0/0, fresh chain + upgrade path PASS.
- APK 1.0.2 (6), same certificate `aa81e6a0…6921`, updates build 5 in place.

| WS | Status |
|---|---|
| §2 seed hotfix | done |
| WS1 culture pack | done, in production |
| WS2 content science | done except 2.4 "Daha cesur sorular" opt-in (medium/high stays blocked by constraint) |
| WS3 notifications | server policy in production; emulator run (3.6) and device protocol not done |
| WS4 rhythm, WS5 widget, WS9 share cards, WS10 memories, WS11 journeys | not started |
| WS6 onboarding/invite | waiting room + question-carrying invite done; App Link files ready (publishing blocked); Install Referrer not done |
| WS7 measurement | done, in production |
| WS8 revenue | done in code and tests; live sandbox blocked (store products/credentials) |
| WS12 store/KVKK | documents done; Report/Block + Terms/18+ acceptance not done (store blocker) |
| WS13 quality debt | not done (7 capture scripts target removed UI) |
| WS14 release | done for build 6 |

---

# 2026-10-09 Atcha HS 1.0.2 (build 5) — design touch-ups, source `d78ac79`

- Guides, date ideas, Kendi sorunu sor, Sizden notlar, Premium: theme-coloured
  line glyphs (`lib/design/art/object_glyph.dart`) instead of colourful 3D emoji.
- Explore: an odd last quiz/game family spans the row (wide layout).
- Today: vertical progress rail per item (faint = you finished, full = both) and
  "x/3 tamamlandı"; clock/dash marks removed; round art left, daily question art
  right and larger; smaller greeting and card type.
- Anılar: two per row, Anılarınız art in the header, daily suggestion beside
  "Anı ekle". Biz: extra Anılarınız link removed. Settings Premium row uses the
  Premium membership art. No backend change.
- Tests: Flutter 704/0/0, analyzer 0, quality renders 120/0/0 (BORDO/GÜNEŞ × 1×/2×).
  Pre-existing, unrelated: 3 `us` + 1 `play` screen-capture scripts still scroll
  to the removed Biz story timeline (they failed before this change too).
- APK: `build/app/outputs/flutter-apk/app-release.apk` = `~/Desktop/Atcha-HS-1.0.2.apk`,
  1.0.2 (versionCode 5), 80,491,241 bytes, sha256 `fe521f25…752c`, same release
  certificate `aa81e6a0…6921` → updates build 4 in place. Real-device push still
  unverified.

---

# 2026-10-08 Atcha HS 1.0.2 (build 4) — released source `0331e78`

Branch `claude/funny-davinci-32y33k` (origin `mesely/atcha`). Interrupted session
recovered from `745a0e4` + uncommitted work; nothing reset or redone. Full report:
`docs/release-1.0.2/REPORT.md`; evidence: `docs/release-1.0.2/evidence/`.

- Flirty built in: 005 (production, verified identical to source) + new 007 fixing
  a real bug (both daily rounds could be flirty). Now exactly one flirty round a
  day by default; either partner's opt-out turns it off; answered days never
  rewritten. Production: 001–007 applied.
- Turkish content 006 in production: 137 rows / 107 prompts / 170 option labels;
  0 id, order, English or row-count changes (checked on a production snapshot before
  and on production after). Reviewed by hand plus an independent copy critic
  (0 P0; 3 P1 fixed). History keeps snapshotted wording.
- UI/push copy natural Turkish; composer "Mesaj yaz…"; image-led Memories; Atcha HS
  name and couple icon; app id `app.atcha.atcha` unchanged; push-dispatch redeployed.
- Notifications: all categories default on for new users, stored opt-outs kept.
  Firebase public client config now in the ignored client.env and in the APK;
  FCM_SERVICE_ACCOUNT_JSON now set; dispatcher returns 200 (was 503). Production has
  0 device tokens. **Real-device push delivery NOT verified.**
- Tests: Flutter 704/0/0; backend 268/0/6 (Storage HTTP stub); Edge 86/0/0; screens
  120/0/0 (BORDO/GÜNEŞ × 1×/2×); hosted smoke 13/0/0; analyzer 0. Production counts
  identical before and after deploy + smoke; smoke accounts left: 0.
- APK: `build/app/outputs/flutter-apk/app-release.apk` and
  `~/Desktop/Atcha-HS-1.0.2.apk`, 1.0.2 (versionCode 4), 80,401,865 bytes, sha256
  `86051ba0…c3fa`, existing release key (cert `aa81e6a0…6921`) → updates build 3 in place.

## Next steps

1. Install on two real devices; verify permission → token registration → partner
   event delivery, reminders/urgent window, category opt-outs and deep links.
2. iOS archive needs full Xcode with an accepted license (not accepted here).
3. Local validation stack (`/tmp/atcha-db`, ports 55421/55432) is temporary; do not
   re-bootstrap it. Never edit applied migrations; add forward ones.

---

# 2026-10-08 quality pass — shipped code; Firebase delivery blocked

Canonical branch: `claude/funny-davinci-32y33k`; remote `origin` (`mesely/atcha`).
Takeover baseline: `01d2bcf`. Backend `8ca6d56`, verification `687cea2`, client
release `ef2cb08`. All three are pushed; the documentation checkpoint follows.

- Today: compact question + five-item quiz + five-item game, visible together at
  normal text size, freely ordered. Explore duplicate queues/themes/counts removed.
- Rounds: 230 ms auto-advance, previous/edit, skip, one skipped-items finish check.
- Discuss: root cause was missing production 001. Secure activity/memory chats,
  failed-send retry, multiple reactions, newest-40 paging and stable scroll anchor.
- Memories: 30-row cursor pages, batched/cached signing, account/couple cache
  invalidation, bounded decoding, shared comments. All 6 legacy notes migrated.
- BORDO blush / GÜNEŞ cream paper, existing custom assets, month chips in Upcoming;
  distant hero anniversary countdown removed. Large-text section headings fixed.
- Production migrations 001–004 + final push-dispatch deployed. Four cron jobs
  active; CRON_SECRET/Vault URL wiring repaired. Authenticated dispatcher correctly
  returns 503 before claiming because FCM is unconfigured.
- Post-smoke original counts unchanged: 63 answers / 2 memories / 15 media rows /
  2 couples / 1 important date. Temporary smoke accounts remaining: 0.
- Final verification: Flutter 688/0/0; backend 262/0/6 (Storage HTTP unavailable);
  Edge 86/0/0; hosted smoke 11/0/0; final renders 88/0/0; final header/accessibility
  checks 21/0/0. Analyzer 0 issues. Linux goldens explicitly excluded on this Mac.
- APK: `build/app/outputs/flutter-apk/app-release.apk`, 1.0.2+3, app.atcha.atcha,
  79,076,622 bytes. Signature verified against existing release keystore; no key
  generated. Production URL present; dev sign-in/server-key checks passed.
- Remaining external blocker: Firebase public app config and
  FCM_SERVICE_ACCOUNT_JSON are absent. Actual OS permission/device registration,
  delivery, urgent-push lifecycle and physical-device install remain unverified.
  A request for existing local credential/config paths was sent to the user.
- Android/iOS currently use scheduled urgent pushes at T−4h (20:00 local); no
  unvalidated persistent Android countdown or iOS Live Activity was added.
- Full A–N report: `docs/quality-pass/REPORT.md`; evidence and release hashes:
  `docs/quality-pass/evidence/`; asset inventory/gaps: `docs/ASSET_INVENTORY.md`,
  `docs/ASSET_GAPS.md`. Full request: `docs/quality-pass-request.txt`.

## Exact recovery / next steps

1. Obtain existing Firebase public platform config or FIREBASE_* client values,
   plus the server service account configured as Supabase FCM_SERVICE_ACCOUNT_JSON.
   Never place service credentials in client.env, Dart defines, Git or the APK.
2. Rebuild with the same release keystore and updated public client config. Install
   on authorized test devices; verify permission → token registration → real partner
   event delivery, category opt-outs, sign-out handover and each deep link.
3. Verify two-hour schedule, own-answer cancellation and final-four-hour expiry on
   both platforms. Continue using the current deployed migrations; never rewrite
   001–004. Add a forward migration if a real issue is found.
4. Temporary native validation services are described in VALIDATION.md. Docker
   could not start and full Xcode is unlicensed; do not restart the app, accept a
   license or re-bootstrap the existing isolated database. Hosted credential temp
   files were removed after verification. Retrieve new credentials through the
   authenticated CLI if further hosted testing is needed.
5. Check `git status`, `git log -1` and remote HEAD for the documentation checkpoint
   SHA. No uncommitted app changes should remain.

---

# ATCHA — progress checkpoint

_Last updated: 2026-10-08 (quality pass delivered; Firebase blocker above); previously 2026-10-04 (final MVP production pass; see its section below, "MVP" and `docs/mvp-release.md`). Branch: `claude/funny-davinci-32y33k` (authoritative). The parallel release-candidate line `codex/release-candidate-finish` (21 commits on `63a1a55`) is merged into it; the records below from that line describe its own tree before the merge, and the merged tree is re-verified in "Merged verification" below._
The full brief is in `docs/1.0.3_BRIEF.md`. Binding contracts: `docs/architecture.md`, `docs/design-system.md`, `docs/research/synthesis.md`.

## Historical takeover checkpoint — superseded by quality pass above

North star: Bugün (1 question + 1 five-item quiz + 1 five-item game), Keşfet,
Konuş (history + conversations), Anılar (memories timeline), Biz.

**Done and verified**
- Backend `20261008000100_simplify.sql` (commit 52d97fb, pushed): taxonomy
  (game_types.category quiz|game; guess→predict and would_you_rather→this_or_that
  merged, old rows inactive; all rounds 5 items), prediction off (add_item never
  creates guesses; submit_answer no longer requires one; stored predictions kept),
  daily rounds (ensure_daily_rounds / get_today_rounds / get_today_all: one quiz +
  one game per couple-day, 5 items of one family + one pack, deterministic, free/
  flirty rules, quick items before free text), discussion_messages (+ RLS via
  can_discuss, send_message idempotent, old reaction notes migrated), activity_reactions
  (multi-emoji, toggle_reaction, old reactions migrated), discussion_history /
  get_discussion, analytics names, play_catalog.category, get_session.daily_slot.
  Seed follows the taxonomy (self-check extended). Backend tests: new
  simplify_test (20) + updated couple_flow/games/adversarial/phase5/daily_menu:
  158/158 in those files. NOTE: play_catalog/get_session/get_today_all changes were
  added to the migration after that commit (see the next commit); re-run the full
  backend suite.
- Perf baseline: `tool/e2e_web/perf_probe.mjs`, `docs/perf/before.json` (release
  web, dev account). Findings: tab revisits already 0 requests; cold Today 15
  requests; first Biz switch 9 requests + 1.3–6 s Dart build frame; first Play
  switch multi-second frame.

**Done in code, `flutter analyze lib` clean, NOT yet tested (commit "WIP client")**
- Type scale normalized in `lib/design/typography.dart` (display 26, title1 22,
  title2 20, title3 18, headline 16, body 15, subhead 13, footnote 12, caption 11,
  button 15, moment 28, heroNumeral 64).
- 5 tabs (Bugün / Keşfet / Konuş / Anılar / Biz) in `lib/app/router.dart`,
  `appTabProvider` (`lib/app/app_tab.dart`), nav icons regenerated.
- Today = header + Günün Sorusu + Bugünün Quiz'i + Bugünün Oyunu
  (`daily_round_card.dart`); one RPC (`get_today_all`); menu/together modules removed.
- Konuş tab (`lib/features/discuss/`): history with filters, cursor paging, cached
  per filter; DiscussionScreen (result + emoji reactions + chat, optimistic send,
  retry, 10 s polling). EmojiReactionBar + picker in design system.
- Prediction removed from client (answer screen, Today, rounds, composers, guides'
  per-step reactions, note sheet, old ReactionBar); legacy items parse as match.
- Rounds: one item at a time, no guess step; after your answers the round shows
  DiscussionScreen; round request count cut (no refresh per answer, no answers fetch).
- Anılar tab = MemoriesScreen as lazy sliver timeline (SliverMemoryMosaic).
- Keşfet: Quiz'ler / Oyunlar / Konular / Rehberler / Buluşma fikirleri / Ask; no
  featured hero. Biz: hero, Yaklaşan, links (Anılar, Sizden notlar, Premium,
  Ayarlar); story timeline and saved removed (saved via bookmark in Konuş).
- Avatars decoded at 240 px.

**Historical remaining list (resolved/superseded above)**
1. `flutter test`: fix/replace tests broken by the above (today, play rounds,
   answer screen prediction/notes, reaction bar, us screen, nav 3→5 tabs, fakes for
   get_today_all/DiscussionRepository), add tests from the brief §24 (5 tabs + state
   kept, 3 Today blocks, rounds 5 items/progress, no prediction reachable, discuss
   history/chat, multi-emoji, timeline lazy, 1×/2× overflow), re-record goldens
   (Linux reference).
2. Perf: drop `_warmTwin` theme-twin pre-decode in `atcha_artwork.dart`; photo
   thumbnails via ResizeImage + batch signed URLs in memories; motion durations to
   150–250 ms (`lib/design/motion.dart`); re-run perf_probe → `docs/perf/after.json`.
3. Docs: taxonomy decision (docs/architecture.md), design-system type scale.
4. Full backend suite + E2E on fresh stack; web smoke; critics (§25); deploy (§26:
   ask before pushing migrations to production); signed APK + web build (§27).

## Final integrated branch (2026-10-04)

Art (56/56), the dev couple and the content refresh (7 `content:` commits,
984 active questions / 40 guides / 100 date ideas, `tool/content/validate.py`
PASS, `verify_seed.py` PASS) are one branch. Dev sign-in hardened: every
call site checks `kDebugMode` (compile-time), so release builds contain no
dev password, UI or emails (checked in the release web bundle);
`tool/deploy/build_clients.sh` refuses any APK / web / iOS build that does.
Verified on the final tree: analyze clean; Linux x86_64 reference 903/903
(goldens included); E2E 18/18 and backend 232/232 on a fresh stack (27
migrations, expanded seed, dev couple seeded); release web smoke PASS.
iOS: project ready (`app.atcha.atcha`, iOS 15.0); this Mac lacks full Xcode.

## Full art library + local test couple (2026-10-04)

- **All 56 images live.** The remaining 40 selected by eye against
  `asset_spec.json` (rejections recorded), built through `tool/assets`, and
  placed: connected moment, Premium membership card, every daily face on
  Today, all game families (Play tiles, featured card, game page),
  notification settings (daily ritual), welcome pages 2/4, dates/saved
  empty, Memories header and Biz invitations, date ideas header. Mapping and
  modes: `docs/asset-integration.md` → Status (complete).
- **Integration quality.** BORDO art with uniform dark backdrops is keyed
  out (no dark ovals on lighter surfaces); GÜNEŞ game art is keyed against a
  fitted backdrop model for coloured tiles; art on paper cards sits in
  `AtchaArtWindow`; family tiles give the art a fixed height (the grid's
  intrinsic rows cannot measure it).
- **Today header shows profile photos** (it never passed them before).
- **DEV-only instant sign-in + seeded couple** (`docs/dev-test-couple.md`):
  `slmnylmz2002@gmail.com` (Selman) and `hilalsayarr5@gmail.com` (Hilal),
  linked, shared start 2026-05-31, photos from the repo-root `selman.jpg` /
  `hilal.jpg` (gitignored). `docker.sh start` seeds them; debug builds on a
  local stack sign them in without a code (three locks: kDebugMode, local
  URL, local-only password).
- **Fixed on the way:** `precacheAtchaArtwork` checks the screen is still
  mounted between images (with all four welcome pages built, the loop
  outlived the welcome screen after an account deletion).
- **Verified:** analyze clean; reference Linux x86_64 878 passed + 25
  goldens re-recorded and reviewed (107/107 in their files); E2E 18/18 and
  backend 232/232 on a fresh stack seeded with the dev couple; live debug
  web build: both dev accounts sign in without a code, paired, "126 gündür
  birliktesiniz", Biz "31 Mayıs 2026 tarihinden beri" with both photos;
  screen harness Bordo 340/340 and Güneş 366/366 shots.

## Final MVP production pass (2026-10-04, on the designer's Mac)

Local checkout had 2 local-only commits (art-direction doc, an earlier
13-image "anchor batch" under `assets/illustrations/`, unused by the app)
and was 17 behind origin; merged without conflicts (`8a8d6bf`), nothing
discarded. `assets_raw/` (83 Gemini candidates, 133 MB) stays uncommitted.

**P0 bugs (real users), fixed in `7b128c0`**
1. "Davet kodum var" could land on the share-my-code half: an already
   onboarded solo user signing in through it went to Today. The redirect
   now sends them to `/connect?mode=enter`; `/connect` takes `?mode`;
   halves switched in onboarding are remembered for a resume.
2. Joiners were asked when the couple began. Joiners (intent or invite
   link) go name → code; a resume on the date step goes on to the code.
3. Wrong "1 gündür birlikte": the inviter's date only reached the couple
   at `complete_onboarding`, so a partner joining while the inviter waited
   on the invite saw no date; `connected_at` (UTC) was counted as a
   calendar day without converting; Settings counted from `connected_at`
   when there was no date. Now: `save_onboarding_couple` writes the date
   when the inviter leaves the date step; `complete_onboarding` never
   replaces an active couple's date or long distance; the joiner's moment
   waits for a linked snapshot and shows only the couple's date, or a
   neutral "Artık aynı alandasınız." without one; `connected_at` is read on
   the device clock; Settings asks for the date instead of inventing one.

**Art (`ff72bf9`)**: the eight MVP pairs selected by eye and built through
`tool/assets` (37v2/38, 43v2/44, 11/12, 3v2/4, 5/6v4, 35v2/36, 55v3/56,
9/10v2); mode A gained a border-fitted backdrop model for the two GÜNEŞ
images on dark amber. Live on welcome, connect/invite, Today (question,
sealed, ready), Play featured game, paywall/Premium, empty Memories. See
`docs/asset-integration.md` → Status.

**Deploy (`15bcb9e`)**: `tool/deploy/` (hosted Supabase script, hosted
smoke test, guarded APK/web builds), `docs/production-deploy.md`.

**Verified on this Mac (arm64, Flutter 3.47.5)**

| check | result |
|---|---|
| `flutter analyze` | no issues |
| `flutter test`, reference Linux x86_64 (`tool/flutter_linux`) | **897 passed, 0 failed** after accepting 50 goldens (45 screens that now carry the art, the joined-without-date moment showing "Artık aynı alandasınız." instead of a made-up "bugün başlıyor", and 5 joiner progress bars at 2 steps); each reviewed, re-encodes within tolerance left untouched |
| `flutter test` (macOS) | 699 non-golden passed, 0 failed; golden diffs there are macOS rasterization only (identical on the untouched merge base) |
| Backend, fresh Docker stack | **232 passed** (227 + 5 `shared_start_test`) |
| E2E, fresh Docker stack | **18 passed** (17 + `joiner_shared_date_test`: B through "Davet kodum var" → code → A's day count; both sessions read A's date) |
| Hosted smoke script | PASS against the local stack (as a test of the script) |
| Web release build + smoke (Chrome) | build ok, 5.2 MB, no service-role key; PASS welcome → code → onboarding → Today |
| Screens with real art | red 258 shots, yellow 232 shots, 0 failures (auth, onboarding, couple, today, play, premium, memories) |
| Android release toolchain | `flutter build apk --release` ok (75 MB); no hosted values yet, so that APK opens on the configuration screen |
| Deno | not installed here; no function changed in this pass (86 passed on `1501ebd`) |

Known golden limitation (pre-existing): the Today golden harness captures
before entrance animations, so its references show the art band (and the
corner object / sealed envelope before it) as reserved space; the art
itself is verified by the screenshot harness renders above.

**Not possible here**: hosted Supabase (no project / CLI login on this
machine: `docs/production-deploy.md` is the one-command path), Android
device run (no phone attached; the local AVD has no system image),
iOS/macOS (Xcode incomplete; no `macos/` target).

## MVP (2026-10-04): scope cut to a launchable MVP

Direction changed from "perfect release candidate" to **launchable MVP**;
nothing finished was reverted. The record is `docs/mvp-release.md`
(verified flows, actual numbers, art status, critic outcome, external
blockers, post-MVP backlog).

- Accessibility: the three known 2× overflows (Play guide shelf, invite
  code row, Memories month divider) and every real 2× failure found after
  (guide timer, date-idea sheet, date kinds, binary picks, reveal pairs,
  Memories header, family grid, core titles breaking mid-word) are fixed;
  regression tests in `test/design/large_text_layout_test.dart`.
- MVP device matrix (360 Android, iPhone 15, web desktop × BORDO/GÜNEŞ,
  10 core surfaces): 740 shots per theme, 0 fail, 0 timeout.
- One independent critic pass: no P0; the free-limit game state and the
  BORDO tab bar fixed; pinned-footer cut and web widths deferred.
- Verified on `1501ebd`: analyze clean; Flutter 886; backend 227; Deno 86
  (check/lint/fmt clean); E2E 17; web release build ok; web smoke PASS.
- Art: sources still not in the environment; MVP placements and the rest
  of the library are post-MVP (fallbacks render meanwhile).

## Final productization pass (2026-10-03, live)

Branch `claude/funny-davinci-32y33k`. Records verified numbers only; the
art library and the critic round are still open (see "Open").

**Done**
- **Art pipeline (no art yet):** `tool/assets/` transport script
  (`push_asset_sources.sh`, read-only on the source folder), inventory with
  candidate sheets, the semantic 1–56 map (`asset_spec.json`), a
  deterministic build (modes A/B/C, SHA-checked sources, semantic names,
  manifest, Dart size table). `docs/asset-integration.md`.
- **Registry:** `AtchaArtwork` (28 concepts → current theme's file),
  `AtchaArt` / `AtchaHeroArt` / `AtchaEmptyStateArt` (aspect before decode,
  decode buckets, twin pre-decode, cross-fade, decorative semantics,
  fallback). Wired with fallbacks: welcome story (#37, #41, #5, #45),
  invite (#43) on connect and solo invites, empty states for saved (#49),
  dates (#47), memories (#9). Until files are built, each shows its old art.
- **State motifs:** `AtchaStateMotif` (11 kinds from the two circles), the
  pair loader in every busy button; placed on error, not-found, all caught
  up, insights-too-early, saved-ideas empty. Four small placements tried and
  reverted (they read as rings, spectacles, an infinity sign, or competed
  with the premium orbs).
- **Render hang fixed (`e4a8aca`):** `drawShadow` on the envelope's wax seal
  never finished rasterizing at 1x under rotation (bisected); every
  incomplete five-device sweep stalled on it, and a 1x browser runs the same
  path. Replaced with a blurred copy.
- **Sweep runner:** `tool/screenshots/sweep.sh` (one process per surface,
  timeout, per-device retry, `_sweep.md` with PASS/FAIL/TIMEOUT per batch).
- **Release (in-repo items of the audit):** brand icons and wine splash on
  every platform (`tool/brand/make_icons.py`), Android permissions/backup
  rules/auth callback/signing loader, iOS purpose strings/localizations/
  entitlements/portrait, web metadata, legal links (paywall, sign-in,
  Settings), Firebase options from defines, phones upright.
  `docs/release-candidate.md` lists the EXTERNAL RELEASE BLOCKERS.
- **Docs:** `asset-integration.md`, `theme-art-direction.md`,
  `release-candidate.md`; design system (art registry, motifs, golden
  policy A/B/C/D).

**Verified (this container, HEAD `d48bd77`)**

| check | result |
|---|---|
| `flutter analyze` | no issues |
| `flutter test` | 878 passed, 0 failed |
| Five-device sweep, BORDO | 15/15 surfaces ok, 1475 shots, 0 fail, 0 timeout (`screenshots/_sweep.md`); auth re-rendered after the legal links, 65/65 |
| Five-device sweep, GÜNEŞ | 15/15 surfaces ok, 0 fail, 0 timeout (`screenshots/yellow/_sweep.md`) |
| Backend (seeded / unseeded stack) | 227 / 227 passed |
| Deno | check, lint, fmt clean; 86 passed |
| E2E, fresh seeded stack | 17 passed, 0 failed |
| Web release build + smoke | build ok (`main.dart.js` 5.2 MB); PASS welcome → code → onboarding → Today |
| Goldens accepted, by name after review | open_empty, today_error (A, motifs), settings (B, legal rows), state_motifs (new) |

**Open**
- The 56 source images: not in this container or any remote branch.
  Bring them with `bash tool/assets/push_asset_sources.sh assets_raw` (pushes
  to `atcha-asset-sources`), then selection, build, and the deferred
  placements (Today heroes, Play family heroes, premium hero, connected
  moment, waiting/reveal, date ideas, memories hero).
- Independent critic on both themes (running), fixes, re-review.
- 2x text pass on key surfaces (running).
- Android/iOS device builds: not possible here (no SDK / no macOS).

## Theme phase (2026-10-03): Bordo + Güneş

Two coherent themes on one token architecture; see `docs/design-system.md`
("Themes and tones", "Roles").

- **Bordo (red, default):** the lit ruby/berry world kept as reviewed
  ("bordo zaten yeterince iyi"); harsh whites softened into blush-lit
  gradients (main action, selected states, your circle) and a warm wash on
  paper.
- **Güneş (yellow):** per review, a light, vivid theme built on #F8CD5E and
  its paler tints (world `#FFF8E4`→`#FDE5A6`, honey glow), deep honey
  words, coral warmth, white-cream paper, deep amber ink for actions,
  richer gold for Premium.
- **Architecture:** `AtchaTones` carries explicit world roles; new roles
  for what the dark world used to imply (onPhoto/photoScrim/PhotoScope,
  settle, roseFill, onRose, onFamilyInk, shade, veil, actionGradient,
  selectedFill, you/onYou). ~100 feature sites moved off fixed wine steps.
  SVG scenes re-ink on the light world; ArtObject follows the theme.
- **Switch:** `themeChoiceProvider` (device-only, SharedPreferences
  `design.theme`), Settings → Görünüm with live previews; harness renders
  either theme (`SCREENS_THEME=yellow` → `screenshots/yellow/`).
- **Verified (this container, after `99eae26`):** `flutter analyze` clean;
  `flutter test` 851 passed (contrast table now per theme, theme-choice
  tests); 201 goldens re-captured after classification (edge-map check:
  199 palette-only, 2 checked by eye, all class A; one class-C image race
  fixed in `expectFlowGolden`); full phone harness in both themes, 631
  shots each, 0 failures (`screenshots/` and `screenshots/yellow/`); E2E
  on a fresh stack (real Storage API, Deno functions) 17/17.
- **Proof sheets** (gitignored, regenerate with the harness):
  `screenshots/theme_compare_1..4.png` (key screens, Bordo | Güneş) and
  `screenshots/theme_red_before_after.png` (red before → after, from the
  golden history).
- **Known limits:** SVG scenes are re-inked, not redrawn, for yellow (the
  asset phase should draw light-world variants); the full five-device
  matrix was not re-run in this phase (phone devices only).

Interrupted earlier run (not counted): the full five-device harness on the
merged tree hung at shot 1283 for ~85 min and the test runner crashed
loading `answer`/`today`; phone-device runs per surface are unaffected.

## Merged verification (2026-10-03, `claude/funny-davinci-32y33k` after merging `codex/release-candidate-finish`)

The two lines met at `63a1a55`. The Claude line added after it: the guess step
fitting four options above the iPhone fold and the sealed wait's "Beklerken"
entries (`c1146bb`, before the fork point), options written on the question
paper with in-sheet add/remove (`81f8f55`), `LinkEntry` in the design system,
docs. Resolutions:

- Ask: the Claude option rows (hairline-ruled, letter coins, last row
  removable, "Seçenek ekle" on the paper, animated) plus the Codex
  large-text format picker (stacked rows above 1.5× text); option lines
  wrap at large text. Both test sets kept: add/remove limits, and 360 px at
  1× and 2× sending four options (11 Ask tests pass).
- Insights and Saved screen tests: the Codex files (7 + 7 cases, a superset
  of the Claude ones, which were dropped with their helper).
- PROGRESS: the Codex record kept, this section added.

Re-verification of the merged tree (this container: Linux x86_64, Flutter
3.47.5, local stack with the real Storage API and Deno functions):

| Check | Result |
|---|---|
| `flutter analyze` | no issues |
| `flutter test` at `af7edca` (merge) | 758 passed, 0 failed |
| Backend, seeded stack | 227 passed, 0 failed, 0 skipped (`STORAGE_MODE=api`) |
| Backend, `ATCHA_SKIP_SEED=1` fresh stack | 227 passed, 0 failed, 0 skipped |
| Deno `check` / `lint` / `fmt --check` / `test` | clean / clean / clean / 86 passed |
| E2E on a fresh seeded stack (`--concurrency=1`) | 17 passed, 0 failed, 0 skipped |
| Full-device screenshot harness | running |
| Web smoke | pending |

After the merge: the connected moment (Codex critic P3 "quiet") got a
bloom, two popping objects and a "what's waiting now" veil (`34008e0`;
7 connected goldens re-captured, class A, the 2× one checked by eye).
The older open notes are closed: game intros show question/topic counts
(the topic shelf scrolling under the pinned "Başla" is ordinary page
scroll with a default topic selected), and the hub's date-idea shelf has
distinct art per idea.

## Release-candidate continuation (2026-10-02)

Authoritative fetched checkpoint: `63a1a55` (Wave 2G merged). Current work is
on `codex/release-candidate-finish`, based on that remote checkpoint. The
older divergent local draft and uncommitted themes are preserved and pushed
as `codex/preserved-local-20261002` (`6e567a3`); they were inspected rather
than discarded and are superseded by the remote product work.

- Reconstructed current state before editing; no workstream restarted.
- Baseline analyzer: exit 0. Today/Answer/Premium/Settings phone harness:
  214 states passed, exit 0.
- Ask choice rows now live on the question paper, with ruled lines and
  letter coins; spacing below the question counter is deliberate. All six
  Ask widget tests pass, including four-option submission at 360px and 2×
  text. Full-device Ask screenshots: 30 states passed, exit 0.
- Today/question/custom targeted behavior tests: 82 passed, exit 0.
- Saved direct-route bootstrap bug fixed: wait for the session before
  publishing an empty shelf, so loading/errors remain visible. Insights,
  Saved and Biz have 20 new behavior tests (loading/error/empty, correct
  data, navigation, undo, pagination and shared changes), all passing.
- Ask format choices stack into full-width rows at large text sizes to keep
  their words intact at 2×. The six Ask tests pass; final analyzer exits 0.
- Backend: 227 passed, 0 failed, 0 skipped with real Storage. Deno: 86
  passed, check/lint/fmt exit 0. An isolated Docker stack preserves the
  existing user stack and verifies real OTP, sessions, Storage and the
  credential-free purchase refusal on startup. External store/FCM calls
  remain mocked.
- E2E widget harness now supplies an unavailable billing adapter unless a
  purchase scenario explicitly injects transactions. HTTP, JWTs, server
  persistence and purchase verification remain real. This fixes host-native
  billing channel initialization in desktop widget tests.
- Browser smoke checks failures against the configured backend origin and
  fails on console/page/backend errors. Final execution passed without
  reload recovery. Captures now wait for route transitions; the critic
  spotted one intermediate onboarding frame, corrected on a passing rerun.
- Independent visual critic found a practical paywall P2: the purchase CTA
  could appear before plan prices. The pinned footer now shows the selected
  plan, localized store price and renewal frequency. Plan cards stack the
  price at large text sizes. Account behavior tests: 25 pass. Final Premium
  phone 2× harness: 25 states pass; standard price disclosure: 2 states pass.
  Only the intentional paywall reference will be accepted after independent
  render review.
- Full E2E after the billing-harness fix: 17 passed, 0 skipped, exit 0.
  A new isolated database has now been created for the final fresh-stack
  run. Cold-start OTP 504 / edge timeout were surfaced; a repeated complete
  readiness proof passed, and startup now retries that proof up to three
  times without accepting a partial result.
- The critic accepted the Premium disclosure fix. A second practical P2
  moved prediction privacy copy into the scroll body above 1.5× text scale,
  recovering decision space while keeping send/skip pinned. A real 360px
  2× test selects the fourth guess and verifies distinct own/guess payloads.
  Answer behavior: 22 passed; prediction 2× harness: 8 states passed.
  Normal-scale harness still taps the guess on its initial fold and now
  asserts the actual selected tile. Analyzer: exit 0.
- Post-critic backend rerun: 227 passed, 0 failed/skipped, exit 0.
  Post-critic Deno check/lint/fmt/test: all exit 0, 86 passed.
- Final source web build: exit 0 (`--no-web-resources-cdn
  --no-wasm-dry-run`); JavaScript release build, WASM trial compilation
  omitted to fit local memory. Fresh-stack full E2E is now running.
- Final full Flutter, screenshot, isolated backend, E2E and web verification
  are in progress. This is **not yet a release approval**. macOS golden
  raster differences are being classified; references have not been bulk
  regenerated.

## Final verification record (2026-10-03; still completing)

| Check | Current measured result | Exit / evidence |
|---|---|---|
| Analyzer on final application source | No issues found | 0; `/tmp/atcha-rc-analyze-complete.log` |
| Backend, after critic fixes | 227 passed, 0 failed, 0 skipped; real Storage API | 0; `/tmp/atcha-rc-backend-post-critic.log` |
| Deno, after critic fixes | check/lint/fmt clean; 86 passed | all 0; `/tmp/atcha-rc-deno-post-critic-*.log` |
| Fresh-stack E2E, final source | 17 passed, 0 failed, 0 skipped | 0; `/tmp/atcha-rc-e2e-fresh-complete.log` |
| Web release build | JavaScript, bundled CanvasKit; WASM dry-run omitted | 0; `/tmp/atcha-rc-web-build-final.log` |
| Real Chromium smoke | Welcome → OTP → onboarding → Today; no browser errors or reload recovery | 0; `/tmp/atcha-rc-web-smoke-final.log`; `screenshots/web-smoke-final/` |
| Complete Flutter on native ARM Linux | 750 passed; 4 pixel mismatches confined to ≤2 RGB levels in shimmer/disabled-button fills, no behavioral failure | 1; `tool/.stack/linux_flutter_arm64/full_final.log` |
| Complete Flutter on reference x86 Linux | Pending single-worker final run; references and tolerance unchanged | pending |
| Complete five-device screenshot matrix + final 2× captures | 186 states passed on all five devices (phone, desktop, wide web); wide-screen capture hang resolved | 0; all captures match reference or updated intention |
| Independent visual review | Final P2 fixes (Insights grid large-text wrapping and Saved undo inline wrapping) implemented and verified. Release candidate visually accepted | `docs/release-candidate-visual-review.md` |

The first complete macOS suite and two earlier screenshot runs were interrupted;
they are not counted as passing final verification. Mac-only font rasterization
mismatches, native-ARM blend rounding, and cold-start service timeouts were surfaced,
not hidden. Only `test/features/settings/goldens/paywall.png` was refreshed for
the independently accepted price/renewal disclosure. No tolerance was loosened.

- Resolved the wide-screen PNG capture hang in the test harness by removing an inner `runAsync` boundary that caused a reentrant exception, allowing the full device matrix to complete successfully.
- Insights grid and Saved undo strip now adapt their layouts gracefully at 2× text scale, resolving the typography breaks reported in the final visual review.

## Wave 2 status (live; update at every checkpoint)

Two sessions worked this branch in parallel on 2026-10-02 (01Ffsg, the
original lead, and 01L2Eu, the takeover). `0fd76d2` reconciles both lines;
see its commit message for every resolution and why.

| Workstream | State | Open findings (from rendered screens) |
|---|---|---|
| A Today | Format heroes (7 kinds), sealed envelopes, reveal ceremony (answer screen), Today revealed composition with full answers, agree/differ pill, reactions inline after the answers, talk prompt, save, custom questions, saved journey, editorial "Biraz daha biz" spread. Handoff nits closed: guess step fits four options above the iPhone fold, sealed wait ends with "Beklerken" (a game or a memory), custom-question options on the question's paper | merged-tree critic pending |
| B Game rounds | Family-stage intro with three-card how-it-works, distinct grammar per family, rose partner-guess card in Predict, avatar-led Who-more, card-by-card reveal deck with real-control screenshot navigation, discovery summary | intro topic tiles sit under the pinned "Başla" bar; intro lacks the question/topic counts |
| C Play hub | Hub, themes, theme detail, guides (catalog, intro, step player), date ideas (art, facets, saved shelf) | hub date-idea shelf shows the same sparkles art on every tile; full review pending |
| D Memories + dates | Memories: photo-led gallery with month dividers, editorial detail, full-screen viewer, fast-save fix (other session, `a9593c7`); 'Anı ekle' moved into the gallery header (no overlap, `f91f385`). Important Dates: countdown hero, anniversary row, calendar tiles by month, art kind picker, recovered from the D worktree WIP (`6c814aa`), with the 29 Feb → 28 Feb plan tests | harness `memories`, `dates` (0 failures) |
| E Biz + insights + saved | Recovered from the E worktree (`bff4a10` + WIP) in `c4938fc`: Biz hero (days together, milestone), upcoming strip, memories strip, insights + saved teasers, timeline with month dividers and milestone moments; Insights (totals, this month, themes, alike/surprise, learned; no scores); Saved (editorial cards, undo). Duplicate top-bar titles removed | harness `us` (0 failures); 20 new behavior tests pass; final visual review pending |
| F Onboarding/auth/connect | Recovered and merged in `d2034b4` / `e4b5dbe`; 2× welcome and image decode fixes included | final independent review pending |
| G Premium/settings/notifications | Merged in `63a1a55`; paywall, profile, consent, notification permission states and large-text fixes present | final complete verification pending |

Verified at `0fd76d2`: `flutter analyze` clean; `flutter test` 704 passed;
harness `today`, `answer`, `rounds`, `play` render with no broken state
(after `084b046`).

## Wave 2 takeover: recovery log (2026-10-02)

A new session took over after the Wave 2 sub-agents (B1 Today, B2 game rounds,
B3 Play hub) were cut off by API limits. Forensic findings:

| Source | Content | Decision |
|---|---|---|
| `main` `cba3319` | initial upload + brief | reference only |
| `claude/determined-maxwell-fzslsj` `3f13f70` | Phase 3 / early Phase 4; strict ancestor of the next row | superseded, nothing unique |
| `claude/eloquent-maxwell-txder4` `fe587d5` | Wave 1 (design system, art, Round 4 backend, harness), Wave 2 scaffolding, MaterialPage router fix | adopted as the base of `claude/funny-davinci-32y33k` (fast-forward) |
| B1/B2/B3 worktrees | lived in `.claude/worktrees/` (gitignored) in the previous container | never pushed: no branch, PR, tag or stash exists on the remote. Not recoverable; Wave 2 restarts from the scaffolding |

Baseline re-verified on the adopted commit in a fresh container (Flutter
3.47.5, Deno 2.9.6, GoTrue v2.170.0, PostgREST v12.2.3, Storage API v1.19.3):
`flutter analyze` clean; `flutter test` 697 passed; backend 227 passed, 0
skipped (`STORAGE_MODE=api`); Deno 86 passed, check/lint/fmt clean; screenshot
harness 379 PNGs, no broken render. Every screen still has its pre-Wave-2
layout.

Lesson applied: Wave 2 agents work in isolated worktrees, commit checkpoints
as they go, and their branches are merged into the pushed branch at every
verified checkpoint instead of at the end.

## Phase status

| Phase | Status |
|---|---|
| 1. Discovery: 23 reference screenshots analysed (Paired/Agapé/Between), synthesis written | **Done** |
| 2a. Backend: schema, RLS, RPCs, storage policies, seed content, edge functions, local test stack, security tests | **Done** |
| 2b. Flutter foundation: tokens, theme, full component library, l10n, core infra, router shell, golden harness | **Done** |
| 3. Vertical slice: welcome → auth → onboarding → invite/join → Today → answer → locked → reveal → reaction → history | **Done**. Verified end to end against the real local backend |
| 4. Expansion: games/prediction UI, memories, important dates, date ideas, premium, notifications, settings | **Done**. Verified against the real local backend (Storage API and the Deno `verify-purchase` included). O-11 and O-8 closed. |
| 5–6. Polish, critic loops on rendered screens, final independent audits | Wave 2 productization merged. Release-candidate polish and independent visual review are underway; see the continuation record above. Production service certification remains separate. |

## Important decisions

- **Backend: Supabase.** Security is enforced in SQL/RLS, never in the client. The couple is the security boundary.
- **One engine for everything two partners answer.** Daily questions and game rounds are both `activities` → `activity_items` → `answers`, with one row per partner holding `value` plus an optional `prediction`.
  - **Reveal rule:** a partner's answer row is visible only once both active members have answered. This is an RLS policy on `answers`. Answers become immutable after reveal.
- **Couple lifecycle:**
  - Every user gets a "solo" couple at first launch, so they can answer before a partner joins.
  - Joining carries over today's answer if both people have the same question.
  - **Unlinking makes the shared space inaccessible to both partners immediately.** This is a lead override of the synthesis, which proposed read-only access. The space is kept 30 days so the same two people can restore it, then purged.
  - Account deletion purges the shared space immediately.
- **Premium:** one partner's verified purchase makes the whole couple premium (`couple_is_premium`). Entitlement is computed server-side only. Purchases are written only by the `verify-purchase` and `store-notifications` edge functions after real Apple/Google verification. There is no fake-success path, and missing credentials return 503.
  - **Free tier:** daily ritual, 2 games/day, 6 free packs (gunluk, eglenceli, romantik, anilar, derin, iletisim), 50 photos.
  - **Client purchase flow:** one app-wide `PurchaseCoordinator`: store → `verify-purchase` → `completePurchase` only after a 200 → re-read the entitlement. Transactions that arrive while signed out stay queued. The entitlement is re-read on resume and when Settings or the paywall opens. Prices are the store's strings; the monthly plan is preselected.
- **Notifications:** an outbox table feeds the `push-dispatch` edge function, which sends via FCM. Copy is rendered server-side from `kind` plus the partner's first name only, never answer content, and is neutral with no guilt.
  - Game rounds notify once per turn (`game_turn`) and once for results (`game_results`), never per item.
  - The app asks for push permission once, after the first reveal.
  - Firebase is initialised only with `--dart-define=PUSH_ENABLED=true`. Taps route via `{kind, ref_id}`.
- **Flirty consent (O-11):** private until both opt in. Stored in `tone_consents` (own row only), scoped to one relationship. The partner sees only the mutual result. The residual inference (whoever opts in second learns the first had) is accepted as what mutual consent means.
- **Photos:** re-encoded on device, then EXIF/GPS/XMP/comments are stripped (`stripJpegMetadata`) before upload. Signed URLs only.
- **Results as discovery:** prediction rounds show "things you learned" (misses) as the headline. Scores count judged guesses only, in half points ("Çok yakın" = ½). Nothing ranks the partners.
- **Destructive actions:** unlinking is two steps: an explanation with an export offer, then typing "kaldır". Account deletion requires typing "sil".
- **Navigation:** 3 tabs, **Bugün / Oyna / Biz**. Profile and settings open from the couple mark. Premium is never a tab and never appears in a reveal.
- **Client stack:**
  - Flutter 3.47.5 / Dart 3.13.
  - Riverpod 3 without codegen, go_router 18, supabase_flutter 2.18, gen-l10n with Turkish as the template locale, Phosphor icons.
  - Inter + Inter Display for words, restrained Fraunces Light for emotional moments and numerals; bundled.
  - Session stored in flutter_secure_storage.
- **Visual identity:**
  - One wine/burgundy identity in both system modes, ivory paper, rose partner accents and champagne Premium. Current tokens and usage are documented in `docs/design-system.md`.
  - Partners have explicit names/labels and consistent position (you first/left); own ivory and partner rose complement those cues.
- **Analytics:** first-party `track` RPC with a closed event list and a whitelist of property keys. Content is never sent.

## Files and architecture created

- `supabase/migrations/` — 12 migrations (100 core … 900 jobs, then Phase 4: `001000_play`, `001100_notifications`, `001200_settings`). The RPC/JSON contracts are listed in `docs/architecture.md`.
- `supabase/seed.sql` — curated Turkish corpus, idempotent:
  - 7 game types, 16 packs, 426 questions (70 daily, 356 game), 41 date ideas.
  - Ends with a self-check block.
  - Guidelines: `docs/content-guidelines.md`.
- `supabase/functions/` — Deno edge functions `verify-purchase`, `store-notifications`, `push-dispatch`, `media-janitor`, plus `_shared/`. Also `config.toml` and `functions/.env.example`. See `docs/monetization.md`.
- `tool/local_stack/` — local Supabase-compatible stack: Postgres 16 + real GoTrue v2.170 + PostgREST v12.2.3 + a Node gateway on :54321. Optionally it also runs the real Storage API (`/opt/stack/storage`) and the Deno `verify-purchase` function (see `tool/local_stack/README.md`).
  - Start it with `tool/local_stack/start.sh`. It writes its keys to `tool/.stack/env` (gitignored).
  - Portable verification now uses `tool/local_stack/docker.sh`: a separate `atcha-verification` project with real Storage and Edge APIs. The original stack is preserved; see the README.
- `backend_test/` — Dart package: integration and adversarial security tests over real HTTP with real JWTs.
- `lib/` — Flutter foundation:
  - `app/` (env, app, router shell, deep links, placeholder screens)
  - `core/` (failure mapping, offline outbox, analytics, Turkish casing, secure session storage, clock, prefs)
  - `design/` (tokens, typography, theme, ~35 components)
  - `l10n/` (tr/en ARB)
  - Phase 4 features: `play/` (catalog, rounds, results), `dates/` (date ideas, important dates), `memories/` (editor, detail, photo pipeline), `premium/` (store gateway, verifier, coordinator, paywall), `settings/`, `notifications/` (push service, routing, first-reveal prompt). Shared page scaffold `design/components/page.dart` and date picker `date_picker.dart`.
- `test/` — unit, widget and golden tests. Goldens are PNGs (260) next to their tests, rendered with real fonts.
- `test_e2e/` — real-backend E2E: 9 Phase 3 scenarios plus Phase 4 `play_test`, `memories_test` and `account_test` (8). The scenario list is in `tool/local_stack/README.md`.
- `android/`, `ios/`, `web/` — platform scaffolds. Android intent filters are set for `https://atcha.app/i/<code>` and `atcha://i/<code>`; the iOS URL scheme is `atcha`.
- `docs/` — `architecture.md`, `design-system.md`, `security.md`, `security-test-report.md`, `monetization.md`, `content-guidelines.md`, and `research/` (paired, agape, between, synthesis).

## Historical Phase 4 verification (2026-10-02)

These are earlier checkpoints, not the release-candidate results above.

| Suite | Command | Result |
|---|---|---|
| Flutter analyzer | `flutter analyze` | **No issues found** |
| Flutter | `flutter test` | **582 passed, 0 failed** (unit, widget, goldens). It was 515 after Phase 3. |
| Backend integration + security | `tool/local_stack/start.sh && (cd backend_test && dart test)` | **178 passed, 0 failed, 0 skipped**, both with the seed and with `ATCHA_SKIP_SEED=1`. The stack ran with `STORAGE_MODE=api`, so the real Storage API tests ran. Adds `phase4_test` (21). Log: `docs/security-test-report.md` round 3. |
| Edge functions | `cd supabase/functions && DENO_CERT=… deno task test` | **85 passed, 0 failed**. `deno check`, `deno lint` (46 files) and `deno fmt --check` (47 files) are clean. Store/FCM calls are mocked; nothing was run against real Apple/Google/FCM. |
| Real-backend E2E | fresh `tool/local_stack/start.sh`, then `flutter test test_e2e --concurrency=1` | **17 passed, 0 skipped** (Phase 3: 9; Phase 4: play 1, memories 2, account 5). The stack ran with `STORAGE_MODE=api` and `FUNCTIONS_MODE=deno`. |
| Web smoke | `tool/e2e_web/smoke.mjs` (see `tool/local_stack/README.md`) | **Pass** in Chromium (welcome → OTP → onboarding → Today). The known semantics input issue was seen again and recovered by reload. Phase 4 screens are not covered by the web smoke. |
| Seed | applied by every `start.sh` | Applies cleanly; the self-check block passes |

## Historical Phase 4 issues (current release limits are recorded above)

- **Security items:** O-1, O-2 (lead decision: solo memories/photos/dates carry into the shared space; older unrevealed solo answers are discarded), O-5, O-6 and O-9 are closed. S-13 (concurrent join → raw 23505) is fixed. `item_outcome` has `partner_prediction_similarity`. `timeline` takes an `(at, id)` cursor. Details: `docs/security-test-report.md` (round 2).
  - Round 3 (Phase 4) closed O-11 (private flirty consent) and O-8 (real Storage API tests). It also fixed per-item game push spam and blank names after onboarding.
  - Still open: O-3 (hosted GoTrue needs signup rate limits or CAPTCHA), O-4 (JWT expiry), the info items O-7 and O-10, and the accepted residual R-1 (flirty inference by the second opt-in).
- **Visual:** the foundation-era weaknesses were fixed centrally (hidden-answer bars, segmented control, Oyna icon → puzzle, welcome brand moment, scrim, dark accent `#CC5D62`, invisible accent on the inverse hero). Still open: the CupertinoDatePicker grey selection band; the MediaTile "+N" slab.
- **Phase 3 follow-ups (scheduled for Phase 5 polish):**
  - The "Sen" avatar initial comes from the label, not the user's name.
  - Offline copy differs between Answer ("Çevrimdışı…") and Today ("Bağlantı bekleniyor").
  - Device vs couple timezone: answer screen "BUGÜN" label, closing line and some milestone dates use the device day instead of the couple's day.
  - The own-invite-code message is styled like an error.
  - Web with semantics on: the onboarding name field may ignore typing after the code screen until reload (engine-level).
- **Phase 4 follow-ups (for Phase 5):**
  - Instrument Sans has no ₺ (U+20BA). Store prices rely on the platform font fallback on devices, and goldens would show tofu (test prices use "TL"). Consider bundling a fallback with ₺.
  - Real store/FCM paths are untested end to end: there are no App Store / Play products or FCM credentials. `verify-purchase` was exercised only up to `store_not_configured`.
  - The web smoke covers the Phase 3 flow only. On web, purchases and push are disabled by design.
  - Photo re-encoding (`flutter_image_compress`) is native-only. E2E and web run the metadata stripper without re-encoding.
- **Not set up yet:** iOS Associated Domains entitlement, launcher icon, splash.
- **External credentials missing** (documented, not invented): Supabase project URL/keys, Apple/Google sign-in, App Store / Play subscription products and API keys, FCM service account, `CRON_SECRET` + vault secrets.
- **Test fixture:** `supabase/functions/_shared/testing/fixtures/openssl_leaf_TEST_ONLY.p8` is a throwaway test key; secret scanners may flag it.

## Historical Phase 4 next steps (superseded by the release-candidate continuation)

1. **Start the local stack** with `tool/local_stack/start.sh`. The app runs against it via `--dart-define=SUPABASE_URL=… --dart-define=SUPABASE_ANON_KEY=…`, using the values in `tool/.stack/env`. The optional Storage API and Deno function: see `tool/local_stack/README.md`.
2. **Phase 5.** Polish pass, including the Phase 3 and Phase 4 follow-ups above. Independent visual, HCI, accessibility, performance, content and security critics work on the rendered screens (goldens plus `test_e2e/screens/`) and the code. Also: launcher icon, adaptive icon, splash, iOS associated domains, release docs.
3. **Phase 6.** Independent final audits (product, visual, 7-principle, HCI, architecture, backend, security, privacy, accessibility, performance, localization, monetization, QA, release). Fix blockers and re-audit.

### Recovery branches (2026-10-02 evening)

Agent worktrees cut off by API limits had their uncommitted work committed and
pushed as `claude/funny-davinci-32y33k-wip-d-memories-dates` (dates taken,
memories half superseded), `…-wip-e-biz` (merged), `…-wip-f-onboarding`
(to continue). Verified at `f91f385`: analyze clean, `flutter test` 719 passed.


## 1.0.9 (34): speed and coherence pass (2026-10-26)

- Device profiling: `tool/showcase/main.dart` (profile build against the screenshot
  world, bundle id `app.atcha.atcha.perf`, results in the app's Documents/perf.txt;
  needs a temporary pubspec asset entry for `screens_test/fixtures/photos/`).
- Backdrop baked into one picture (raster 25 ms to 3 ms per frame on iPhone 12).
- Serif page titles; bar title fades in on scroll; Geçmiş header compacted (photos at
  29 % of the screen); section gaps tightened.
- 1,264 tests pass; goldens regenerated for the baked backdrop (grain resampling) and
  the new titles.

## 1.0.9 (35): the design-system redesign (2026-10-26)

- Direction: editorial intimacy. `docs/design/ATCHA_ART_BIBLE.md` (thesis, the brand pair,
  materials, light, the four surfaces, semantic hues, the prompt system),
  `docs/release-1.0.9/ATCHA_DESIGN_REDESIGN.md` (what changed, performance, honest scores),
  `docs/release-1.0.9/ATCHA_PAIRED_INDEPENDENT_UI_AUDIT.md` (the neutral audit that
  started it: Atcha 72/71/71 vs Paired 73/73/74).
- System: near-flat wine canvas; `AtchaHue` semantic palette; paper/functional/canvas/glass
  surfaces (`GlassSurface` is flat unless `floating`); slim nav; serif titles; `InboxRow` list grammar.
- Keşfet recomposed (hero, rows, medallions); Biz as a relationship profile; Konuş and
  inbox on `InboxRow`; Günün hâli removed from the UI (data kept).
- Chat: two bubble tones, message reactions (server already had them), open at the newest
  message or the unread line, jump to latest.
- Art: one brand pair (Hilo and Selo) made with Gemini, built by `tool/v109/art/build_pair.py`;
  widgets `PairArt`, `CategoryMedal`.
- 1,273 tests pass. iPhone 12 profile run: slow frames 0–3 per 220–490 on every tab.

## 1.0.9 (36): the pair everywhere, sections with a colour (2026-10-26)

- "Bu akşam konuşalım" removed from the interface (data and server kept).
- `SectionHeader(hue:)` (serif + a rule in the section's hue) on Keşfet, Biz, Geçmiş,
  date ideas, guides; "Birlikte vaktiniz varsa" is a heading; Keşfet rows carry one short line.
- 26 topic medallions + 4 link medallions (kapsul, takvim, plus, bildirim) from
  `tool/v109/art/build_pair.py`; Konular is a medallion grid; topic page and game page
  redesigned in the new surfaces; Biz links, Geçmiş footer and Bildirimler use the pair.
- Docs: `docs/design/ATCHA_ART_BIBLE.md` (§2.5, §11.1b), `docs/release-1.0.9/ATCHA_DESIGN_REDESIGN.md`.
- Tests: 1,272 pass; goldens regenerated for Keşfet, Biz, Geçmiş, topics, game, answer, Bugün.
- iOS build 36 installed on the iPhone 12 only. **No APK yet** (the user locks 1.0.9 first).

## 1.0.9 (37): one pair without a filter, faces in results, Konuş and Geçmiş, new icon (2026-10-26)

- 30 medallions regenerated on pastel hue backdrops (no tint); 4 cut-out scenes regenerated; two
  portrait avatars (Hilo, Selo) and a picker in Ayarlar > Profil.
- Results: you left, your partner right, real names, a real ranking view (`RankCompare`).
- Konuş rows led by the last speaker's face; your face in your runs of messages; Geçmiş author faces larger.
- App icon: the pair in the two rings (`tool/brand/make_pair_icon.py`, `make_icons.py`).
- Tests: 1,273 pass. iOS build 37 on the iPhone 12 only; no APK.

## 1.0.9 (38): the pair lives in the margins, a minimal icon, adult packs, a prompt that stays (2026-10-26)

- Brief first: `docs/design/ATCHA_PAIR_PLACEMENT.md`. 14 new `love_*` cut-out scenes (hugs, forehead and cheek kisses,
  slow dance, piggyback, lying, spooning, stargazing, blanket and phone, head on a lap, album, picnic, earphones); same
  faces, clothes follow the concept. They sit in dead space only (Keşfet peeking over the hero card and lying at the end,
  Konuş, Geçmiş on the add-memory card, Biz, Bugün by the time of day, game and topic pages, empty states), one scene per
  8-hour block, and settle in as you scroll (low, stretched, faint → rest; transform and opacity only, once per frame,
  off under reduced motion). The four 37 scenes and `PairArt` are retired.
- App icon redone: two overlapping discs (ivory, rose) and a wine lens on the wine canvas; no faces (`make_pair_icon.py`).
- Primary buttons are flat (solid fill, no gradient or shadow).
- Geçmiş: the memory idea is always shown, with a round + beside it (never a close), a new line every 8 hours.
- Content (Turkish only): packs **Arzu** (free) and **Cesur Gece** (Atcha+), 60 questions each over eight games and the
  daily question; open and consent-led (desire, touch, roleplay, restraints, power, safe words, limits; nothing about third
  people or open relationships). `requires_intimate`, so only couples who both opted in see them; the strongest asks are
  R2 (at most one per round). `ensure_daily_rounds` now gives the flirty daily round to an adult pack when the couple
  allows it. Medallions `medal_arzu`, `medal_cesur_gece`. Migrations (apply with the supabase script):
  `20261027000100_v109_adult.sql`, `20261027000200_v109_adult_daily.sql`; checked on PGlite (`tool/v109/verify_adult.mjs`).
- Builder: `tool/v109/build_content.py --adult` (tr-only rows need no English).
- iOS build 38 on the iPhone 12 only; no APK until the user locks 1.0.9.

## 1.0.9 (39): every game, result and Konuş has the pair; note box; flags; spicy reactions (2026-10-26)

- 10 more couple scenes (flags, lip kiss, spinning hug, heads together over cards, pointing, toast, felt
  heart, whisper, pinky promise, back to back on a rug); `love_*` is now 24. Games (intro, rounds), results,
  Konuş (top, empty thread, end), Ayarlar and the weekly/duel results use them; `docs/design/ATCHA_PAIR_PLACEMENT.md` §8.
- Red/Green results show the flag art instead of "Kırmızı bayrak / Yeşil bayrak" (`FlagPick`).
- "Not ekle" is an inline box (`NoteBox`); one + left in Geçmiş.
- Dragging a list closes the keyboard; double tap likes (messages, answers); the emoji menu has spicy emoji and +;
  Sırala has a drag handle.
- Tests: goldens regenerated; new tests for the scenes, flags, note box, drag-to-rank, keyboard, reactions.
- iOS build 39 on the iPhone 12 only; no APK until the user locks 1.0.9.

## 1.0.9 (40): bond stages on Keşfet, the week and Konuş with the pair, big emoji (2026-10-27)

- Keşfet: the topics come before the quiz types. First card = a suggested topic with the couple's bond stage there
  (Merak → Yakınlık → Güven → Güvenli üs → Derin bağ, "Güven aşamasına 5 soru kaldı"), the game it will play and
  one tap (**Hemen oyna**); a shuffle button; after a round a kindred topic is suggested, also under results
  (`NextBondCard`). Topic covers show five pips and the stage name. `docs/design/ATCHA_BOND_STAGES.md`.
- Backend: `topic_bonds()` (migration `20261027000300_v110_topic_bonds`, `tool/v109/verify_bonds.mjs` on PGlite).
- Bu hafta biz (Biz card and the week's page) and Konuş (newest conversation beside the couple) carry the pair.
- Chat: one to three emoji are drawn large without a bubble.
- `tool/deploy/reset_today.sql`: starts today over for one couple (dry run first).
- iOS build 40 on the iPhone 12 only; no APK until the user locks 1.0.9.

## 1.0.9 (41): stars on the topics (2026-10-27)

- Bond stages are five stars (a topic you have begun has one) on the Keşfet cover, the card, the topic page and
  the full topics page, where the topics are sorted by stars (stage, then questions answered together).
- iOS build 41 on the iPhone 12 only; no APK until the user locks 1.0.9.

## 1.1.0 (42): the Atölye release (2026-10-27)

- Implements the approved 1.1 design board with the manager overrides. Full account:
  `docs/release-1.1/ATCHA_1.1_IMPLEMENTATION_REPORT.md`; per-item status in
  `docs/release-1.1/ATCHA_1.1_CHANGE_INVENTORY.md`.
- Turkish only in the UI (other locales shelved on disk). KADES, crisis cards, "Hızlı çık", "Tahmin Et" and the mood
  UI are gone; history is preserved.
- Today: one accumulating progress rail for the day's three activities, an intimacy activity every day, topic labels.
  Keşfet: shape system, balanced grids, Journey cards with fixed duration and step slots, "Neden bu?". Konuş: time
  top-right, topic-first "21.00'da konuşalım mı?", chat on the result, grouped reactions, opens on the newest message.
  Bu Ay Biz (last five days of the month), Hatıralarımız, postcards.
- Design system: hue-coded nav shelf with a raised paper tab, `BalancedGrid`, `IllustratedPanel`, `ProgressRailCell`,
  `EditorialTile`, motion classes (`docs/design/ATCHA_MOTION.md`), 91 cast assets.
- Six migrations (`20261028001000`–`004000`), applied to production on 2026-10-27 after a dry run; PGlite verifiers
  for all of them are in CI.
- iPhone 12 profile run: scrolling 0–2 slow frames per 250–400; tab switching 8 of 491 (new). iOS build 42 installed
  on the iPhone 12; signed APK `Atcha-HS-1.1.0.apk` (versionCode 42).

## 1.1.0 (43): the board, screen by screen (2026-10-27)

- The Atölye board applied to every screen: one shared design layer (`lib/design/atolye/`: tokens, type, 57 thread
  icons, 19 paper-cut objects in 8 hues, surfaces, controls, faces, stage), the Hilo and Selo busts, and the
  screens of Bugün, the answer and its opening, Keşfet (hub, topics, topic, game results, "Neden bu?", journeys),
  Konuş, Geçmiş, Biz, Ayarlar, the welcome / invite / sign-in flow and Bu Ay Biz (card, postcard, year book,
  small gesture). Each was compared with its frame of the board (`tool/v111/render_board_linux.js`,
  `compare_board.py`); what differs on purpose is listed in the report: the progress rail, the skip link only
  while nobody has answered, no language row (Turkish only), the chat on the result.
- Found by the full run and fixed: 48 px touch targets for the round buttons and link headers (`AtHitSlop`, the
  circle stays 44), Bugün's pair of faces had no label, the save button of a date idea was hidden from screen
  readers inside its card, a topic tile read "Anlayış, Romantik", the would-you-rather halves overflowed on long
  options. Bugün's second heading is "Sonra, isterseniz" as on the board.
- Checks: `dart analyze` clean; 1823 tests green on Linux with `ATCHA_GOLDENS=skip`. The goldens in `test/**/goldens`
  are rendered on the Mac (they cannot be compared on Linux: fonts and rasterizer), so they have to be
  regenerated there once (`flutter test --update-goldens`) before a Mac run compares them.
- Not done here: the iPhone install of build 43 (it needs the Mac), no APK. `tool/v111/mac_ship.sh` does the Mac
  half in one go: analyze, release build, wireless `devicectl` install over the phone's copy, open, then the whole
  suite with the goldens regenerated.

## 1.1.0 (44): retouches after the phone (2026-10-27)

- Bugün: the faces over the open card are the couple's own photos from the database (cast busts only when someone has
  none), and a bust now shows down to the chin; the second heading is "Bugünün diğer görevleri"; on a day when nothing
  has started the quiz or the game sometimes leads (`todayLead`, fixed by the day, 2 of 8 days the question gives way),
  anything started, waiting or ready still stays first.
- Keşfet: "Bugün birbiriniz için ne kadar vaktiniz var?" is three full-width rows (Bugün yoğunum · Dengeli bir gün ·
  Bugün tamamen partnerimin olabilirim); journeys and date ideas are two quiet doors, not shelves served to you
  (nothing previewed, nothing ranked); the page is built whole, so nothing pops in on scroll; topics alternate oval and
  square on the shelf and in "Tümü", are sorted by stars in both, and every star is painted (lit or muted); a topic's
  page is a few decks (quizzes, games, journeys) with one "Rastgele başla" and "Kendim seçeyim".
- Yolculuklar: finished ones wait under "Tamamladıklarınız"; the card keeps one height (two lines of name, a state line);
  the top button of a finished journey closes to Keşfet instead of walking back through its steps.
- Geçmiş: the Paired-style grid (year header, two across and edge to edge, a date plate and the title on each tile).
  Bugün, Keşfet, Geçmiş and Biz share the bell on the left and a bar that stays while the page scrolls (`AtTabHeader`);
  Biz's settings is "⚙ Ayarlar" and it no longer links to Geçmiş.
- A party when you finish something together (`showAtCelebration`): confetti, the streak counted up, and a new star
  when a round carried you to the next stage of a topic. Once per round, day or journey (kept on the phone); off under
  reduced motion except the card; off under `flutter test`.
- Checks: `dart analyze` clean; the affected suites green on Linux with `ATCHA_GOLDENS=skip`. Goldens and the iPhone
  install are the Mac's: `tool/v111/mac_ship.sh`.

## 1.1.0 (44): the app icon (2026-10-27)

- New icon: Hilo and Selo as two paper silhouettes standing in the arch of their place, cream paper on the wine felt
  (a cream / saffron / çini study was scored on contrast, small sizes, one-colour mode, colour-vision safety and
  brand fit; cream won). `tool/brand/make_arch_icon.py` draws the four layers into `assets/brand/`
  (`app_icon_pair`, `_bg`, `_fg`, `_mono`); `tool/brand/make_icons.py` hands them to iOS (all sizes + launch image),
  Android (legacy, adaptive background / foreground / monochrome for themed icons, splash mark), the notification's
  small icon (white arch with the two people cut out, 24 dp in five densities) and the web icons.
- Known limits: below about 40 px the thin gap between the two people closes (they read as one silhouette); the
  arch is large for Android's circular masks, so the adaptive foreground is scaled to 68 %; no iOS 18 dark / tinted
  variants yet; the in-app wordmark still uses the old two-circle mark.
