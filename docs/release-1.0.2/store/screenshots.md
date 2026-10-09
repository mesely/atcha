# Mağaza ekran görüntüleri — sıra ve üretim

Kaynak: R4 "Altı screenshot sırası"; PROGRESS WS12 ("ekran görüntüleri screens_test ile üretilir"),
WS13 (çekim senaryolarının düzeltilmesi).

Kurallar (R4): psikometrik görünen sahte bir "uyum yüzdesi" yok ("%87 uyumlusunuz" asla); yalnız
gerçekten hesaplanan oyun sonucu. Flörtöz/yetişkin içerik görüntülerde ve App Preview'da yok (listeler
genel kitleye uygun olmalı). Görüntülerdeki çift, isim ve anılar `screens_test` dünyasındaki kurgusal
verilerdir (Showcase partneri "Emre"); gerçek kullanıcı verisi kullanılmaz. Paywall, canlı ödeme akışı
doğrulanmadan (bkz. `../billing-test-plan.md`) görüntülerde öne çıkarılmaz.

## Sıra

| # | Üst mesaj (TR) | Üst mesaj (EN) | Gösterilen arayüz | Kaynak çekim (`screens_test/…`) | Yedek çekim |
|---|---|---|---|---|---|
| 1 | Her gün birbirinizi biraz daha keşfedin | Discover each other a little more every day | Bugün: günün sorusu kahraman, quiz ve oyun ikincil | `quality_screens_test.dart` → `quality/today` | `today_screens_test.dart` → `today/neither_answered` |
| 2 | Önce ayrı cevaplayın. Sonra birlikte açın. | Answer apart. Then reveal together. | Mühürlü cevap → açılış anı (iki ses yan yana) | `answer_screens_test.dart` → `answer/reveal_ceremony_end` ("both voices, reactions waiting") | İki kare birleşimi: `today/you_answered_sealed` + `today/revealed` |
| 3 | Birbirinizi ne kadar tanıyorsunuz? | How well do you know each other? | Quiz / "Hangimiz daha…?" turu | `quality_screens_test.dart` → `quality/quiz` (Ne Kadar Benziyoruz? turu) | `rounds_screens_test.dart` → `rounds/who_more_results_reacted` |
| 4 | Cevabın içinden sohbete devam edin | Keep talking right inside the answer | Bağlamsal sohbet + emoji tepkisi | `quality_screens_test.dart` → `quality/thread` | `quality/question_conversation`; `answer/reacted_with_note` |
| 5 | Buluşmalar, rehberler ve anılar | Dates, guides and memories | Keşfet + Anılar | `quality_screens_test.dart` → `quality/explore` | `memories_screens_test.dart` → `memories/gallery`; `ideas_screens_test.dart` → `ideas/all` |
| 6 | Uzakta olsanız da aynı sorudasınız | Miles apart, same question | İki partnerin açılmış cevapları | `answer_screens_test.dart` → `answer/revealed_choice` ("different picks, both guessed right") | `answer/revealed_text` |

Notlar:
- 3. kare için seçilen tur sonucu, gerçek sayıyı gösteren ifadeyle ("{same}/{total} aynı seçim") sınırlı
  kalmalı; "uyum" kelimesi geçmemeli.
- 4. karedeki `quality/thread` ve `quality/question_conversation` çekimleri `fullPage: true`
  (sayfa yüksekliği kadar uzun) üretilir; mağaza için ekran boyuna kırpılmalı ya da `fullPage` olmayan
  bir varyant eklenmeli.
- 6. kare uzak mesafe mesajı taşır; `ScreenWorld` çiftine `long_distance = true` verilmiş bir varyant
  daha dürüst olur (bugünkü çekim bu bayrağı göstermez).
- Kültür paketi bir karede görünecekse (ör. 5. karede bir "Aileler & Kayınlar" kartı) migration üretime
  uygulandıktan sonra çekilmeli.

## Üretim komutu

PROGRESS §0.3'teki sarmalayıcıyla (Xcode lisansı nedeniyle CLT `xcrun`), iki tema için:

```sh
# $SCRATCH: oturumun geçici dizini; çıktı repoya yazılmaz (screenshots/ zaten gitignored)
for theme in red yellow; do
  SCREENS_THEME=$theme SCREENS_TEXT_SCALE=1 SCREENS_DEVICES=iphone15,pixel8 \
  SCREENS_OUT="$SCRATCH/store-shots/$theme" \
  PATH="$SCRATCH/bin:$PATH" flutter test \
    screens_test/quality_screens_test.dart \
    screens_test/answer_screens_test.dart \
    screens_test/rounds_screens_test.dart \
    screens_test/today_screens_test.dart \
    screens_test/memories_screens_test.dart \
    screens_test/ideas_screens_test.dart
done
```

Çıktı adı: `<SCREENS_OUT>/<surface>/<state>__<device>.png` (+ `.json` yan dosyası, ne gösterdiğini
anlatır). Mağaza için birincil tema: **BORDO** (`red`).

## Boyut uyumu (yükleme öncesi yapılacak iş)

Harness'ın bugünkü cihaz profilleri mağaza ölçülerini doğrudan karşılamıyor:

| Profil (`screens_test/support/devices.dart`) | Mantıksal | Çıktı | Sorun |
|---|---|---|---|
| `iphone15` | 393×852 | 2× → 786×1704 | App Store iPhone ekran görüntüsü boyutlarından biri değil |
| `pixel8` | 412×915 | 2× → 824×1830 | Google Play telefon görüntüsünde uzun kenar kısa kenarın en fazla 2 katı olmalı; 1830/824 ≈ 2,22 |

Yapılacaklar (kod işi; bu belgenin kapsamı dışında):
1. App Store için en büyük iPhone sınıfına uyan bir profil (ör. 6,9" sınıfı, 1320×2868 veya
   1290×2796 piksel) ya da `outputScale` ile ölçekleme; geçerli boyutlar yükleme anında App Store Connect
   yardım sayfasından teyit edilmeli.
2. Google Play için 9:16 bir profil (ör. 1080×1920).
3. Üst mesajlar (yukarıdaki tablo) harness'ta değil, ayrı bir yerleşim adımında eklenir; yazı dili
   uygulamanın Türkçe arayüzüyle aynı tonda, suçlama/aciliyet içermez.

## App Preview (video, isteğe bağlı)

R4: ilk kreatif, ürünün kendi açılış anı olmalı (mühürlü cevap → ikisi de cevapladı → açılış → tek
mesaj). Yalnız uygulamanın gerçek arayüzü; flörtöz içerik yok; her yaşa uygun.
