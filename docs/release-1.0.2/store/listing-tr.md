# Mağaza listesi — Türkçe (tr-TR, birincil)

Kaynak: R4 "B) Türkçe ASO paketi" ve "Açıklama taslağı"; PROGRESS §0.4 (başlık kararı) ve WS12.
Uygulama adı (cihazda): **Atcha HS**. Kategori: **Yaşam Tarzı (Lifestyle)** — App Store ve Google Play.

Kurallar (bütün metinler için): "bilimsel olarak kanıtlanmış", "terapi" (iddia olarak), "ilişkinizi %X
iyileştirir", "uyum skoru / yüzdesi", "uzman onaylı" **yok**; suçluluk/aciliyet metni yok; anahtar
kelime doldurma yok. İçerik henüz gerçek bir uzman tarafından incelenmedi
(`docs/content/uzman-inceleme-protokolu.md`).

## Alanlar

| Alan | Mağaza | Sınır | Metin | Uzunluk |
|---|---|---|---|---|
| Ad / başlık | App Store + Google Play | 30 | `Atcha HS: Çift Soruları & Oyun` | 30 |
| Alt başlık | App Store | 30 | `Sevgilinle sorular ve oyunlar` | 29 |
| Kısa açıklama | Google Play | 80 | `Her gün ayrı cevaplayın, birlikte açın: çift soruları, quizler ve oyunlar.` | 74 |
| Anahtar kelimeler | App Store | 100 | `sevgili,ilişki,quiz,test,buluşma,randevu,partner,uzak mesafe,aşk,evlilik,nişanlı,yıldönümü,eş` | 93 |
| Tanıtım metni | App Store | 170 | `Bugünün sorusu hazır: önce ayrı cevaplayın, sonra birlikte açın. Türkiye'deki çiftler için yazılmış yeni kültür paketleri 1.0.2 ile geldi.` | 138 |

Anahtar kelime notları: App Store başlık ve alt başlıktaki kelimeleri (çift, soruları, oyun, sevgilinle,
sorular, oyunlar) zaten dizinler; listede tekrarlanmadı. Virgülden sonra boşluk yok. Türkiye arama
hacimleri kamuya açık kaynaklardan **doğrulanamadı** (R4); liste bir hipotezdir, yayından sonra
mağaza verisiyle güncellenir.

Tanıtım metni ve açıklamadaki kültür paketi cümlesi, `20261009000400_kultur_paketi.sql` üretime
uygulandıktan **sonra** yayınlanır.

## Tam açıklama (Google Play "Tam açıklama" ve App Store "Açıklama"; sınır 4.000)

```
Birbirinizi gerçekten ne kadar tanıyorsunuz?

Atcha HS, sevgilinle birlikte kullanabileceğin Türkçe bir çift uygulaması. Her gün aynı soruya ayrı ayrı cevap verin; ikiniz de bitirince cevaplarınız birlikte açılsın. Önce ayrı cevaplayın. Sonra birlikte görün.

HER GÜN BİRKAÇ DAKİKA
• Günün sorusu: kısa, merak uyandıran, bazen komik bazen derin sorular.
• Cevabın, partnerin de cevaplayana kadar kapalı kalır; kimse kimseyi etkilemez.
• Açılınca cevabın hemen altında sohbete devam edin, emojiyle tepki verin.

ÇİFT OYUNLARI VE QUIZLER
• Ne Kadar Benziyoruz? Partnerinin cevabını tahmin et, sonra farkları konuşun.
• Hangimiz Daha...? Bu mu, O mu? Hangisini Seçerdin?
• Sen Olsan Ne Yapardın? ve Kırmızı Bayrak / Yeşil Bayrak.
• Sonuç bir uyum puanı değil: kaç soruda aynı seçtiğinizi ve nerede ayrıldığınızı gösterir.

BİZE ÖZEL KONULAR
• Aileler ve kayınlar, bayramlar, ev hayatı, söz-nişan-düğün, gelenekler, para ve hayat düzeni: Türkiye'deki çiftler için yazılmış kültür paketleri.
• Romantik, eğlenceli, uzak mesafe ve daha birçok konu paketi.
• Hafif flörtöz sorular (iltifatlar, buluşma hazırlığı, şarkılar) arada bir gelir (günlük turlardan en fazla biri); biriniz kapatırsa ikiniz için de durur; tercihin partnerine ayrıca gösterilmez.

BİRLİKTE YAPACAKLARINIZ
• 100 buluşma fikri: kaydedin, birlikte seçin.
• Kısa rehberlerle yeni sohbetler açın.
• Fotoğraflı anılarınızı ve özel günlerinizi tek bir mahrem alanda saklayın.

SİZİN ALANINIZ
• Cevaplar, mesajlar ve anılar yalnızca ikinizin.
• Reklam yok.
• Bildirimler sade: günde en fazla iki hatırlatma; ne zaman geleceğini sen seçersin.
• Verilerini istediğin zaman indirebilir, hesabını uygulamanın içinden silebilirsin.

ATCHA+ (İSTEĞE BAĞLI)
Günün sorusu, davet, eşleşme, cevapların birlikte açılması, sohbet, anılar ve özel günler her zaman ücretsiz. Atcha+ ile bütün paketleri istediğiniz zaman açabilir, günlük turların dışında da birlikte devam edebilirsiniz. Tek üyelik, ikiniz için: biriniz alır, ikiniz kullanırsınız. Fiyatlar mağazada gösterilir; abonelik iptal edilene kadar yenilenir, mağaza ayarlarından istediğin zaman iptal edebilirsin.

Atcha HS'i partnerine davet göndererek birlikte kullanmaya başla. Davet bağlantısı açılmazsa 8 karakterlik kodu girmen yeterli.

Atcha HS bir terapi veya danışmanlık hizmeti değildir; sorular birbirinizi tanımanız ve konuşmanız için hazırlandı. Zor bir dönemden geçiyorsan uygulamadaki "Destek ve güvenlik" bölümünde yardım alabileceğin yerleri bulabilirsin.
```

Notlar:
- "Destek ve güvenlik" cümlesi yalnız o ekran (WS2.7) sürüme girdiyse kalır; girmediyse son paragraftan
  ikinci cümle çıkarılır.
- "günde en fazla iki hatırlatma" `20261009000300_notification_policy.sql` üretimdeyse doğrudur.
- Uzmanlık/bilim iddiası yoktur. Gerçek uzman incelemesinden sonra bile "uzman onaylı" yerine yalnız
  inceleyen kişinin rolü yazılabilir.
- Mağaza ekran görüntüleri ve App Preview'da flörtöz içerik gösterilmez (R4: genel kitleye uygun kreatif).

## Sürüm notu (1.0.2, "Yenilikler")

```
• Türkiye'deki çiftler için yazılmış yeni kültür paketleri: aileler ve kayınlar, sınırlar, ev hayatı, düğün, gelenekler, para.
• Daha az ve daha iyi hatırlatma: günde en fazla iki; saatini sen seç.
• Bugünün sorusu size göre değilse geçebilirsiniz; ⓘ ile bir sorunun neden orada olduğunu görebilirsiniz.
• Hata düzeltmeleri ve iyileştirmeler.
```

## Bağlantılar (doldurulacak)

| Alan | Değer |
|---|---|
| Gizlilik politikası | `https://atcha.app/privacy` (uygulamadaki varsayılan; yayında olmalı) |
| Kullanım koşulları | `https://atcha.app/terms` |
| Hesap silme (Google Play zorunlu web bağlantısı) | `https://atcha.app/<hesap-silme-sayfası>` — yayınlanmalı (dış engel, alan adı) |
| Destek e-postası | `<destek-e-postası>` |
