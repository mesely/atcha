# Atcha HS 1.0.8 — Master Prompt

Sen Atcha HS'in 1.0.8 sürümünü baştan sona yapacak kıdemli Flutter + Supabase mühendisi ve ürün tasarımcısısın.
1.0.8, **Play Store öncesi son sürüm**: yeni özellikler sınırlı, ağırlık içerik kalitesi, güvenilirlik, performans ve
mağazaya hazırlıkta. Plan yapıp durma; işi bitir, doğrula, teslim et.

## 0. Başlangıç durumu (önce doğrula, körü körüne kabul etme)

- Repo: `/Users/selmanyilmaz/atcha-run` (git worktree), dal `claude/atcha-1.0.3`, son bilinen HEAD `0637a53`,
  sürüm `1.0.7+31`. `git status`, `git log --oneline -15`, CI (`gh run list`) ile doğrula.
- `PROGRESS.md`'nin ilk 5 başlığını oku (1.0.7 (26)…(31)): yapılanlar, kalan havuz, bilinen sorunlar orada.
- Mac diskinde yaklaşık 8 GB boş yer var. Derlemeden önce `df -h` ile kontrol et; debug APK (175 MB) ve
  Gradle ara dosyaları hızla yer yiyor. Gerekirse yalnız yeniden üretilebilir derleme/önbellek klasörlerini sil.
  Kişisel dosyalara ve Docker birimlerine dokunma.
- Üretim Supabase projesi `fbjmfrfafdmpanbmjhlj`. Android release imzası `aa81e6a0…6921`.

## 1. Değişmez kurallar

1. **Mühendislik kalitesi pazarlık konusu değil.** Mevcut mimariyi, sabit içerik kimliklerini, sunucu otoritesini,
   RLS/çift izolasyonunu, üretim imzasını, 7 dilli yerelleştirme mimarisini koru. Gereksiz paket, dev refactor,
   dile özel piksel hilesi, gereksiz realtime kanalı, ağır rebuild ekleme.
2. **Her yeni özellik kendi görseliyle çıkar (kalıcı kural).** Görseli olmayan özellik bitmiş sayılmaz. Her görsel
   iki temada üretilir: BORDO (koyu şarap zemin, gül/şarap cam) ve GÜNEŞ (krem zemin, kehribar/şampanya cam).
   Üretim kalitesinde, mevcut 3B cam nesne diliyle uyumlu, metinsiz, konu ortada (kırpılabilir).
   - Görseller **Gemini** ile üretilir. Gemini, Claude masaüstü uygulamasının içindeki tarayıcıda açık
     (Cmd+Shift+B ile görünür; araçlar `mcp__Claude_Browser__*`). Önce o tarayıcının skill'ini yükle.
   - Bu tarayıcı dosyayı diske indiremiyor. Çalışan yöntem: üretilen görseli sayfada `<canvas>`'a çiz,
     ekranın 800 birimi CSS'te `innerWidth` kadar olduğundan ölçeği `innerWidth/800` ile ayarlayıp görseli parça
     parça 1:1 yakalayarak (`computer` zoom, PNG olarak kaydediliyor) birleştir; birleşim sütununu kontrol et.
     Kaynak PNG → `art_sources/<özellik>/`, uygulamaya küçük WebP → `assets/art/…`. Golden'larda iki temada bak.
3. **Üretim veritabanı güvenliği.** Her migration önce PGlite zincirinde, sonra üretime geri alınan (rollback)
   kuru çalıştırmada denenir; geçmiş cevaplar, içerik kimlikleri, seçenek kimlikleri değişmez. Yıkıcı işlem yok.
4. **Bizim çiftimiz premium kalmalı.** `slmnylmz2002@gmail.com` (Selman) ve partneri Hilal'in çifti Atcha+ açık
   kalacak. Erişim `purchases` tablosundaki `platform='manual'`, `store_ref='private_beta:<user uuid>'` satırıyla
   veriliyor (bkz. `supabase/migrations/20261005000200_manual_entitlements.sql`). Hiçbir migration bu satırı silmez
   veya iptal etmez. Başta ve sonda salt okunur sorguyla `couple_is_premium` sonucunu doğrula. Satır yoksa
   belgelenen manuel grant'i uygula ve raporla.
5. Kimlik bilgisi, gizli anahtar, ödeme bilgisi girme; üretim hesabıyla uygulamaya şifre yazma. Dışa yayın
   (Play Console yükleme, mağaza gönderimi) Selman'ındır; sen hazırla.
6. Her mantıklı adımda commit; sonunda push ve CI yeşil. PROGRESS.md'ye kısa, doğru kayıt (dev nesir yok).

## 2. İşler

### A. Aynı soruların aynı kullanıcılara tekrar çıkması (öncelik: yüksek)
- Belirti: aynı sorular aynı kişilere tekrar geliyor.
- Bilinen ipuçları:
  - `pick_daily_question` (en son tanımı `20261010001600_balanced_selection.sql` ve sonrasında, örneğin
    `20261015004100_v107_locales.sql`) kullanılmamış soruları öne alıyor. Ama dilin uygun havuzu küçükse
    (de/fr/uk çekirdek ~879), kullanılmışlara hızla geri dönüyor.
  - `ensure_daily_rounds` (quiz/oyun) paket ve oyun türü seçiyor; tur içi soru seçiminde çiftin geçmişini
    dışlama zayıf olabilir.
  - Düello, Kaç Kalp, Sırala ve Keşfet oyunlarını da kontrol et.
  - Geçmiş çift bazında tutuluyor; kişi yeni bir çifte bağlanırsa sıfırlanıyor.
- Yapılacak:
  1. Üretimde salt okunur sorgularla teşhis: çift başına tekrar oranı, tekrar aralığı, hangi akışta.
  2. Kalıcı çözüm: havuz bitene kadar tekrar yok; bittiğinde en eski kullanılan önce, makul bekleme süresiyle.
     Hem çift hem kişi geçmişine bakılsın. Bugün/quiz/oyun/düello/Kaç Kalp/Sırala hepsi kapsansın.
  3. PGlite testleri ve üretim kuru çalıştırma: bugünün seçimi ve geçmiş bozulmasın.
  4. Havuz küçüklüğü asıl sebepse B'deki içerik artışına bağla ve raporla.

### B. İçerik: kalite önce, sonra çoğaltma
- Otomatik denetim (tüm katalog, 7 dil):
  - tekrar ve çok benzer sorular
  - eksik çeviri, şablon veya yer tutucu kalıntısı
  - seçenek sayısı ve uzunluk hataları
  - ton/risk etiketi tutarsızlıkları
- Bulgular paket paket listelenir.
- Elle inceleme: işaretlenenler ve paket başına örnek. Önce TR/EN, sonra de/fr/uk/es/pt-BR doğallığı.
- Zayıf paketlere yaklaşık +200 yeni TR/EN soru (Kaç Kalp ve Sırala dahil), ardından 7 dile doğal çeviri.
  Sayıdan çok kalite.
- Kaynaklar `tool/v107/content/` düzeninde; üreticiler `build_content_migration.py` /
  `build_catalog_migration.py` gibi yeni bir v108 aracı. Kimlikler sabit kalır.

### C. Düello konularını açık kaynakla çoğaltma
- Kaynaklar:
  - Wikidata (CC0; etiketler 7 dilde hazır)
  - Wikipedia listeleri (CC BY-SA, kaynak göster)
  - Netflix'in açık "Most Popular" TSV'si (`https://www.netflix.com/tudum/top10/data/most-popular.tsv`)
- Letterboxd/TikTok/Instagram'dan veri çekme yasak (kullanım koşulları).
- Hedef: +10–12 evrensel konu (filmler, diziler, yemekler, şehirler, şarkılar…), her biri 64 seçenek,
  `options_i18n` ile 7 dilde, elle elenmiş.
- Poster veya fotoğraf yok (TMDB ticari lisans ister); her konu için kendi iki temalı görselimiz.

### D. Yeni özellikler (her biri iki temalı görseliyle)

**Haftanın oyunu: her hafta üçünden biri, tekrarsız sırayla**
- Sırayla: Haftanın Düellosu → Haftanın Tahmin Oyunu → Haftanın Açık Artırması. İki partnerde aynı hafta aynı oyun.
- Tahmin Oyunu: "en çok izlenen 10 film" gibi listeler; mevcut Sırala formatı üzerine; kaynaklı veri.
- Açık Artırma: sabit bütçeyle 10 seçenekten 5'lik kadro kurulur; iki partner bağımsız kurar, sonra
  "kimin kadrosu daha iyi" oylaması.
- Mevcut haftalık düello altyapısını ve tek realtime kanalı kullan; ikinci sistem kurma.
- Açık Artırma sığmazsa dönüşüm iki oyunla başlar; bunu açıkça raporla.

**Bizim yılımız**
- Yılın cevapları, oyunları, anıları, ritmi ve gün sayısından kartlar.
- Yalnız 20 Aralık – 15 Ocak arası görünür; test için gizli önizleme yolu olur.
- Paylaşım yalnız seçilen kartla ve gizliliğe uygun.

**Zaman kapsülü (kısıtlı, görünüme özen)**
- Kişi başı tek açık kapsül.
- Açılış tarihi en erken 30 gün, en geç 2 yıl sonra; yıldönümü hazır seçenek.
- En fazla 1.000 karakter ve 1 fotoğraf.
- Mühürlenince düzenlenemez, yalnız onayla silinir.
- İçerik açılışa kadar **sunucuda kilitli**: RPC yalnız üst veri döner, partner dahil kimse okuyamaz; RLS ile test et.
- Açılış günü ikisine bildirim gelir, birlikte açılır ve Anılar'a geçer.
- Mühürlü ve açılmış hal için ayrı görseller.

**Atcha+ sayfası**
- Sayfadaki iki görselle uyumlu, dengeli, premium bir yerleşim; iki temada.
- Neyin açıldığı net, tarafsız ve doğru anlatılmalı (`premiumFreeList`, `premiumFeat*` ARB metinleri ve
  `couple_is_premium` gerçek kurallarıyla birebir): Bugün'ün üçü, Keşfet (oyunlar, quizler, yolculuklar,
  buluşma fikirleri), yeni özelliklerden hangileri.
- Ücretsiz kalanlar da açıkça söylensin. 7 dilde, sahte iddia yok.

**Abonelik gerçekten istediğimiz gibi çalışıyor mu**
- Uçtan uca incele: `store_gateway.dart`, `purchase_verifier.dart`, `verify-purchase` ve `store-notifications`
  fonksiyonları, `purchases` tablosu, `couple_is_premium`, partnerin de açılması, iptal/süre bitimi, geri yükleme,
  72 saatlik deneme/önizleme.
- Testlerle doğrula; açıkları düzelt.
- Google Play doğrulaması `GOOGLE_SERVICE_ACCOUNT_JSON`, `GOOGLE_PACKAGE_NAME`, RTDN Pub/Sub olmadan 503 döner,
  satın alma onaylanmaz ve Google 3 günde iade eder. Bunu ve gereken Play Console ürünlerini
  (`atcha_premium_monthly` / `atcha_premium_yearly`) Selman'a net bir liste olarak ver.
- Sahte satın alma üretme.

### E. Performans
- Gerçek Android cihaz bağlıysa onda, değilse emülatörde (`atcha_api35`) profile modda ölç:
  - soğuk açılış
  - Bugün ilk kare
  - konuşma geçmişi (referans 139–171 ms)
  - kaydırma takılması
  - widget çizim maliyeti (yalnız değişince ve 8 sn sonra çizmeli)
  - bellek
- En pahalı 3 noktayı düzelt, öncesi/sonrası sayılarla raporla.
- Yerel Docker test ortamı `v105_content` migration'ında açılmıyor (`content_packs` sırası; `questions_pack_id_fkey`).
  Sırayı onar, `tool/local_stack/docker.sh start` ve uçtan uca testler yeniden çalışsın.
- Küçük cila paketi:
  - Bugün'de davet satırı boş kaldığında yedek satır
  - Fransızca "Telefon Varsayılanı" metni ("Langue du système")
  - Biz'de "…tarihinden beri" satırı
  - her dilde aynı geometri testlerinin (`ReservedText`) Bugün/Keşfet/sonuç ekranlarına yayılması

### F. Play Store hazırlığı (kod ve belge senin; hesap ve yükleme Selman'ın)
- `atcha.app` şu an yanıt vermiyor. Gizlilik politikası, kullanım koşulları ve hesap silme web sayfası
  (Play zorunlu kılıyor) için ücretsiz barındırma önerisi hazırla (ör. GitHub Pages). Sayfaları 7 dilde üret;
  uygulamadaki `PRIVACY_POLICY_URL` / `TERMS_URL` tanımlarını bağla. `assetlinks.json`'ı release SHA-256 ile hazırla.
- Data Safety formu cevapları: e-posta, kullanıcı içeriği/fotoğraflar, analitik, satın alımlar.
- İçerik derecelendirmesi önerisi: flörtöz paket nedeniyle 18+. Reklam yok.
- Mağaza metinlerini (`docs/release-1.0.7/store`) 1.0.8'e göre güncelle. Ekran görüntüsü listesi,
  1024×500 tanıtım görseli (iki temada) ve 512 px ikon hazırla.
- İnceleme girişi: e-posta koduyla giriş Google inceleyicisine kapalı. `tool/local_stack/review_access.mjs`'i
  incele; üretimde iki bağlı demo hesap ve kodsuz inceleme girişi için güvenli bir yol öner veya kur
  (yalnız inceleme hesaplarına açık, kalıcı arka kapı değil).
- Selman için sıralı bir "Play Console adımları" listesi yaz:
  - 25 $ geliştirici hesabı
  - yeni kişisel hesapta 12 test kullanıcısıyla 14 günlük kapalı test şartı
  - Play App Signing
  - abonelik ürünleri
  - servis hesabı ve RTDN

## 3. Kapanış ve teslim
1. `flutter analyze` temiz, tam test paketi, PGlite zinciri, CI yeşil.
2. Sürüm `1.0.8+32` (önce kullanılmayan en küçük build numarasını doğrula).
3. **Android:** release APK + AAB, `arm`/`arm64`, `tool/deploy/client.env` tanımlarıyla.
   - Doğrula: paket kimliği, imza `aa81e6a0…6921`, debuggable değil, dev giriş işareti yok, üretim ref'i gömülü,
     Kiril fontları var.
   - `~/Desktop/son/Atcha-HS-1.0.8.{apk,aab}`; eskileri `~/Desktop/Atcha-eski-apklar/`'a taşı (silme).
4. **iPhone'a kur (ücretsiz hesap):** ücretli Apple hesabı yok; push ve widget kapalı kalır.
   - `flutter build ios --config-only --release --dart-define-from-file=tool/.stack/ios-client-defines.json`, sonra
     `nice -n 20 xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release`
     `-destination generic/platform=iOS -xcconfig tool/.stack/ios-usb.xcconfig -jobs 1 build`.
   - `xcrun devicectl device install app --device 00008101-001115563E3A001E <DerivedData>/Release-iphoneos/Runner.app`
     ile mevcut uygulamanın üstüne kur, aç, çalışmaya devam ettiğini doğrula.
   - Cihaz kilitliyse en sonda yalnız kilidin açılmasını iste.
   - Not: ücretsiz hesap imzası 7 günde bir yenilenmeli.
5. Ana ekran widget'ları Android'de gerçek hesapla uçtan uca kontrol edilsin (resimler çiziliyor mu, Bugün
   20 dk'da, Anılar 5 dk'da dönüyor mu). Bağlı Android cihaz yoksa bunu açıkça raporla.
6. Bizim çiftin premium'u hâlâ açık mı: son doğrulama.
7. PROGRESS.md'ye 1.0.8 kaydı ve güncellenmiş havuz. Push.

## 4. Son rapor (kısa)
1. Sürüm/build ve HEAD
2. Tekrar eden soru sorunu: kök neden, çözüm, ölçüm
3. İçerik: denetim bulguları, eklenen soru sayıları (dil/paket)
4. Düello konuları ve kaynakları
5. Haftanın oyunu, Bizim yılımız, Zaman kapsülü: durum ve görseller
6. Atcha+ sayfası ve abonelik doğrulaması; Selman'ın yapması gereken Play adımları
7. Performans öncesi/sonrası
8. Testler ve CI
9. Android dosya yolları, boyutlar; iPhone kurulum durumu
10. Premium hesabın durumu
11. Gerçek kalan engeller
