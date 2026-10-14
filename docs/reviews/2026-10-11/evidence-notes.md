# Atcha 1.0.14+15 — karşılaştırma kanıt notları

İnceleme tarihi: 11 Ekim 2026. Kullanıcı, ilk brief'teki 1.0.4 yerine son
teslim edilen 1.0.14 APK'nın değerlendirilmesini açıkça seçti.

İnceleme sonrası kullanıcı, sevgilisiyle iki telefonda soru → cevap → bildirim
→ doğru ekran zincirinin düzgün çalıştığını bildirdi. Bu, sahibin gerçek kullanım
beyanıdır; bu zincir artık yalnız kod mevcutluğu olarak değerlendirilmemeli.
Bu beyan haftalık Pazartesi kapanışı, yeni BERT, widget veya mağaza ödeme
akışlarının da doğrulandığı anlamına gelmez. Aşağıdaki puan tablosu bu yeni
beyandan önce tamamlanan değerlendirmedir; yeniden puanlandırılmadı.

İnceleme sonrası ikinci güncelleme: 11 Ekim'de 1.0.14+15 iOS Release derlemesi,
imza ve gömülü model kontrolü geçti; bağlı iPhone 12'ye güncelleme kuruldu ve
açıldı, cihaz sürümü ve çalışan uygulama işlemi doğrulandı. Aşağıdaki
"yeni iPhone kurulumu doğrulanmadı" sınırı inceleme anına aittir ve artık
kurulum/açılış için geçerli değildir; model çıkarımı ve diğer native akışlar
ayrıca denenmedi. Puan tablosu yeni kurulum sonrası yeniden hesaplanmadı.

Bu çalışma repository, teslim dosyası, sağlanan ekran görüntüleri ve güncel
kamusal kaynaklara dayalı masa başı değerlendirmedir. Beş ürünün gerçek çift
hesaplarıyla cihaz üzerinde tamamlanan karşılaştırmalı kullanılabilirlik testi
değildir. Puanlar geçici uzman yargılarıdır; küçük toplam farkları üstünlük
kanıtı olarak okunmamalıdır.

## Kanıt sınırları

- A: gerçek production akışı doğrulanmış; B: uygulanmış, cihaz/production
  uçtan uca doğrulanmamış; C: kısmi; D: plan. D ürün puanı almaz.
- Mağaza listesinde özellik bulunması rakipler için A değildir. Resmî
  listeler özellik sunulduğunu destekler, performans/güvenilirliği kanıtlamaz.
- İlk bağımsız ekran yakalama denemesi disk alanı nedeniyle tamamlanamadı.
  Dört rakibin App Store sayfası bu turda tarayıcıdan yakalandı. Bunlar
  pazarlama görselleridir, uygulama içindeki canlı görev akışları değildir.
- Atcha'nın mevcut haftalık/konu/yolculuk/tercih ekran görüntüleri incelendi;
  bunlar sentetik verilerle Flutter renderlarıdır. Özellikle 24 cevap, 4 oyun,
  1 yolculuk sayıları ve BERT sonuçları gerçek çift kullanım kanıtı değildir.
- Isınmış derleyiciyle yalnız iki güncel haftalık tema renderı tekrar
  kontrol edildi: `/tmp/atcha-review-weekly.log`, 2/2 geçti ve mevcut görsellerle
  eşleşti. İlk geniş yakalama denemesi iptal edildi; tam akış/audit diye sunulmadı.
  Bu incelemede oluşan, yeniden üretilebilir test önbellekleri temizlendi.
- Telefonda kurulu iOS sürümü 1.0.4+14; son 1.0.14 native iOS model akışı ve
  Android cihaz akışı doğrulanmadı. iOS widget yok; mevcut Personal Team
  USB kurulumunda dış push kapalı.

## Doğrudan kontrol edilen yerel kanıtlar

- Teslim: `/Users/selmanyilmaz/Desktop/son/Atcha-HS-1.0.14.apk`.
  SHA256 bu turda tekrar hesaplandı:
  `935dbe5559aab5b31df713a68dcb06b637d793d0e765db4e8c71c4985f5ef604`.
- APK'dan model çıkarılmadan okunup hash karşılaştırıldı: 136892899 byte,
  SHA256 `09ffd04deb2dae9d1c8a031e79818566e50a8e368a5d0cad22e1e06e25ebc60d`.
  Paketleme kanıtı, native inference başarısı değildir.
- `lib/features/us/weekly/weekly_bert.dart`: cihaz CPU'sunda Sentence-BERT,
  128 token sınırı, kısa/olumsuz/belirsiz ifadelerde çekimserlik,
  cosine eşikleri 0.80/0.35. Kalibre edilmiş Türkçe mantıksal çıkarım testi yok.
- `assets/models/weekly_bert/README.md`: yerel çalışır, iki kişinin izni,
  uygulama açıkken güncel haftada analiz; metin benzerliği fikir birliği değildir.
- `lib/features/us/weekly/weekly_data.dart`: 20 saniye RPC zaman aşımı.
- `supabase/migrations/20261010002700_weekly_reports.sql`: hafta/arşiv/bildirim.
- `supabase/migrations/20261010002800_local_bert.sql`: üyelik, güncel/açılmış
  cevap, karşılıklı izin, yazma sınırları; dış model kuyruğu kaldırılmış.
- `/tmp/atcha-v1014-final-check.log`: sekiz odaklı kontrol geçti.
- `/tmp/atcha-v1014-sql.log`: izole SQL üyelik/izin/mühür/arşiv kontrolleri geçti.
- `supabase/migrations/20261010000800_personalization.sql` ve
  `20261010001600_balanced_selection.sql`: ilişki aşaması/ilgi alanı iki
  partnerin ortalama tercih ağırlığıyla seçimi etkiliyor; davranıştan öğrenen
  model olduğuna dair kanıt yok.
- `supabase/migrations/20261010002600_inbox_completion.sql`: sadece tıklamak
  soruyu tamamlamıyor; mesajın okunması hedef ekran tarafından kaydedilmeli.
- `lib/features/memories/presentation/memory_providers.dart`: 45 dakika URL
  önbelleği; preload/batch kodu mevcut. Gerçek cihaz hız ölçümü yok.
- `docs/content/uzman-inceleme-protokolu.md`: gerçek uzman incelemesi henüz yok.
  Makale referansları klinik inceleme yerine sayılmadı.
- `supabase/migrations/20261008000500_flirty_builtin.sql`: hafif flörtöz
  içerik varsayılan açık, iki taraftan biri kapatabilir. Bu durum açık uçlu
  BERT analizi için gereken karşılıklı opt-in ile karıştırılmamalı.
- `lib/features/settings/presentation/settings_screen.dart`: hesap silme,
  dışa aktarma, bağlantı kaldırma; kalıcı partner engellemesi yok.
- `docs/1.0.3_REGRESSION_RECOVERY.md`: geçmiş production smoke/realtime
  kayıtları var; yeni APK'da native cihaz akışının tamamını kanıtlamaz.
- `docs/release-candidate.md` eski sürüme ait: güncel build/deploy durumunda
  tek başına otorite sayılmadı. Gerçek satın alma/restore kanıtı bulunamadı.
- atcha.app/privacy ve /terms web aracında erişilemedi; bu bulgu kesin
  sunucu kesintisi veya tüm kullanıcılar için bozuk bağlantı iddiası değildir.

## Görsel bulgular

1. Konular: iki tema, anlamlı Günlük/Para/Aile görselleri, ortalı filtreler;
   ikon/dil tutarlılığı iyileşmiş. Sınırlı örnek katalog.
2. Yolculuk: kapak liste kartında görünür; 2x yazıda kart büyüyebiliyor.
3. Size göre: 320px/2x görüntüde uzun seçeneklerin kelimeleri harf düzeyinde
   bölünüyor. Taşma assertion'ı geçmesi iyi okunabilirlik anlamına gelmiyor.
4. Haftalık Biz: grafik/yüzde yerine kısa özet ve kapalı ayrıntılar; iki tema
   tutarlı. Arşiv ve Pazartesi bildiriminin gerçek cihaz teslimi gözlenmedi.

## Güncel rakip kaynakları

- Paired: https://apps.apple.com/us/app/paired-couples-relationship/id1469609343
  ve https://www.paired.com/ ve https://www.paired.com/privacy-policy.html .
  Günlük karşılıklı cevap, oyun/quiz, yolculuklar, uzman katkısı, özel günler.
  Güncel tarayıcı sayfası 26.40.1 gösterdi; arama önbelleği daha eski sürüm
  gösterdiğinden sürüm bilgisinde tarayıcı esas alındı. TR dil listesinde yok.
- Agapé: https://apps.apple.com/us/app/agap%C3%A9-feel-close-when-apart/id1507907556 .
  Günlük karşılıklı açılma, ilişki/kategori tercihleri, ücretsiz sorular;
  release notlarında anılar, yorumlar, fotoğraflı cevaplar, mesaj thread'leri.
  Anılar/mesajlaşma yok varsayımı reddedildi. TR dil listesinde yok.
  Politika Notion'a yönlendi, web aracı içeriği açamadı: belirsiz kabul edildi.
- Between: https://apps.apple.com/us/app/between-couples-love-tracker/id458035189
  ve https://between.us/policy/privacy . Mesaj, fotoğraf/not, takvim,
  ses/video, arama/PC, iki kişilik Plus. TR dil listesinde yok. Mağaza metni
  ile yıllık IAP fiyatı farklı; tek bir kesin güncel yıllık fiyat yazılmadı.
  Farklı uygulama ID'sine sahip yeni 'Between: Couples Quiz' ürünü dahil edilmedi.
- Widgetable: https://apps.apple.com/us/app/widgetable-besties-couples/id1641107226
  ve https://play.google.com/store/apps/details?id=com.widgetable.theme.android
  ve https://widgetable.net/privacy . iOS/Android widget, mood, fotoğraf/metin,
  ortak pet, mesafe; TR dil listesinde var. Reklam/IAP ve konum kullanımını
  store doğruluyor. 2026 Play yorumları reklam kaynaklı sürtünme bildiriyor;
  tüm kullanıcıların deneyimi veya hata oranı olarak genellenmedi.
- Dört App Store listesi erişilebilirlik desteğini beyan etmiyor. Bu,
  erişilebilirliğin bulunmadığı kanıtı değildir. Hiçbirinde cihazda okuyucu testi,
  satın alma veya hız ölçümü yapılmadı. Privacy etiketleri geliştirici beyanı.

## Sabitlenen kategori puanları

Kategori sırası brief'tekiyle aynıdır. Önce her kategori belirlendi, sonra
toplam hesaplandı. 0.5 hassasiyet ölçüm doğruluğu iddiası değildir.

| Ürün | 13 kategori puanı | Toplam |
|---|---|---:|
| Atcha | 11.5,9,9,7.5,6,5,5.5,2,5,2,2,2,1 | 67.5 |
| Paired | 11.5,10,10,7,4,5,6,3,5.5,2,1.5,2,2 | 69.5 |
| Agapé | 11,10,8.5,7,5,6,5.5,2.5,5.5,2,1.5,1.5,2.5 | 68.5 |
| Between | 10.5,4,3,8,7,4.5,5,4,5,2,1.5,1.5,2.5 | 58.5 |
| Widgetable | 9.5,6,4,5,3,6,4.5,6,4.5,2,1.5,1,1.5 | 54.5 |

Rakiplerin çalışma amacı farklıdır: bu ağırlıklar yönlendirilmiş çift
ritüelini ödüllendirir, genel kalite/marka liderliği sıralaması değildir.
Atcha'nın geçmiş 71 puanıyla fark yalnız sürümün nedensel etkisi değil,
özellikle native doğrulama, satın alma, erişilebilirlik ve güven için önceki
iyimser kredilerin bu turda azaltılmasını da içerir.

Son karşı denetimde beş ürünün performansına da aynı 2/4 geçici puan
uygulandı: hiçbirinde karşılaştırılabilir cihaz ölçümü yapılmadı. Rakiplerin
yerleşik marka olması hız/güvenilirlik kredisi üretmedi. Widgetable'a yüksek
etkileşim sıklığı için 7.5/8 bağlılık verilmedi; sağlıklı geri dönüş değerlendirilir.
