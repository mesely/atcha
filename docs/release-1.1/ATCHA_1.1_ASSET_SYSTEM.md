# ATCHA 1.1 — Varlık sistemi ve üretim tarifi (CONCEPT — NOT IMPLEMENTED)

Karakter, ikon ve nesne varlıklarının **ne olduğu, nasıl üretildiği, nasıl kontrol edildiği**. Tahta: [`design-v2/ATCHA_1.1_DESIGN_BOARD.html`](design-v2/ATCHA_1.1_DESIGN_BOARD.html). Değişiklik listesi: [`ATCHA_1.1_CHANGE_INVENTORY.md`](ATCHA_1.1_CHANGE_INVENTORY.md).

## 1. Prensipler

1. **Özgün.** Material/Phosphor ikonu, Microsoft Fluent Emoji nesnesi, stok görsel, hazır Flutter varlık paketi yok.
2. **Gerçek çifte benzer.** Hilo ve Selo, iki sahibin yüzlerini taşır: Hilo — altın-bakır dalgalı saç, ince yuvarlak altın gözlük, çil; Selo — koyu kahve bukleli saç, ince bıyık, hafif sakal, **gözlük yok**. Stil: el yapımı ahşap-yün kukla (oyulmuş boyalı ahşap yüz, yün saç, keçe ve pamuk kıyafet, görünür dikiş). Fotoğraf gibi değil, aşırı çizgi film gibi de değil.
3. **Kıyafet değişir, yüz değişmez.** Hilo: tayt, şort, kısa etek (çorapsız), tek parça date elbisesi, sırt/göğüs dekolteli üstler, spor seti; Converse klasik, Samba benzeri mavi-beyaz retro, New Balance 730 benzeri ve kahverengi Dunk Low benzeri (logosuz) ayakkabılar. Selo: old money (beyaz/açık gömlek, polo, kumaş/pilili pantolon, blazer, loafer) ve spor için bol basket şortu + kalın taban ayakkabı. **Selo'ın gömleği asla pantolona sokulu değil.** Uzun pembe/bordo etek yok.
4. **Pozlar çok çeşitli.** Aynı poz iki kez kullanılmaz; yakınlık sahneleri çeşitlidir (§3).
5. **Saydam kesim.** Her sahne düz `#00FF00` üzerinde üretilir, anahtarlanır, saydam webp olarak teslim edilir; koyu ve açık temada aynı dosya kullanılır.
6. **Dürüst anlatım.** Varlıklar yapay zekâ ile üretilir, elle denetlenip kesilir. Bu bir illüstratör işi değildir (§6).

## 2. Üretim hattı

```
referans paketi (10 görsel)  →  yeni sohbet (Gemini Pro "Görüntü oluştur", 1:1; günlük kota dolunca ChatGPT)
   →  tek satırlık komut (§4)  →  2048² JPEG, düz yeşil zemin
   →  anahtarlama (key_green): yeşil → saydam, kenar yeşili temizliği (finish.clean)
   →  ayırma (split_chars): iki sahne arasından bağlı bileşen analizi, en büyük 2 şekil
   →  kırp + 1000 px kenar + webp (kalite 90) → design-v2/avatars/
   →  kontrol listesi (§5) → tahtada kullan
```

Araçlar [`design-v2/tools/`](design-v2/tools/) içinde (`key_green.py`, `finish.py`, `split_chars.py`, `export_all.py`, `make_avatars.py`); dosya yolları yazarın makinesine göre sabit, çalıştırmadan önce başlıktaki yol sabitleri düzenlenir.

**Gemini günlük kotası** 27 Ekim'de ~12 görselden sonra doldu (02:49'da sıfırlanıyor); kalan 9 görsel (madalyon sayfaları, büstler, ayakta figürler, fısıltı/kulaklık, düşme/şemsiye) ChatGPT ile aynı 10 referansla üretildi (görsel başına ~3 dk, 1254²).

**Tutarlılık için kurallar**
* Her ~30 görselde **yeni sohbet** + aynı 10 referans (uzun sohbette yüzler ve gözler kayıyor; ilk madalyon denemesinde Hilo'in gözü seyirmiş gibi çıktı).
* Referans paketi: onaylı portre, ikili büst, iki sahip mimikleri, randevu/spor, bayrak/düşünme, mutfak, işaret etme, yürüyüş/çimen, battaniye/albüm.
* Her komutta: "yüzler özdeş; Hilo'in gözleri açık, sakin ve simetrik", "referans kıyafetlerini kopyalama", "logo yok", "düz #00FF00, gölge yok, etrafta yeşil boşluk".
* Aynı görselde **iki sahne** üretilir (arada geniş boşluk); bu, görsel başına maliyeti yarıya indirir.

## 3. Poz ve sahne envanteri

| Durum | Sahneler (dosya: `scene_<ad>.webp`) |
|---|---|
| **Hazır (34)** | embrace (ön sarılma), backhug (arkadan sarılma), forehead (alından öpme), lipkiss (dudaktan öpme), kiss (yanaktan öpme), hairstroke (saç okşama), hairtug (saç çekiştirme), gaze (alın alına bakışma), chase (kovalama), tickle (gıdıklama), lift (kaldırıp döndürme), piggy (sırtta taşıma), dance (yavaş dans), kitchen, pinky, whisper, earwhisper (kulağa fısıltı), earbuds (ortak kulaklık), umbrella (ortak şemsiye), point, cheers, heart, flags, think, blanket, album, lap, phones, picnic, stars, spoon, backrest, lying, walk |
| **Elenen / yenilenecek** | fall (üstüne düşme): havada süzülen, abartılı poz, atıldı; yeniden üretilecek (zeminli, daha sade). `kariyer` madalyonunda marka logosu görüldüğü için yenilendi (logosuz sürüm kullanılıyor). |
| **Hedef ek (≥ 36 toplam)** | oyun kazanma sevinci, uyuyakalma omuzda, el ele merdiven, ayna karşısı, valiz/seyahat |

**Kıyafet matrisi (örnek, sahne başına bir hücre):** Hilo {siyah tek parça mini, zümrüt tek parça, krem sundress, sage halter + şort, denim şort + beyaz sırt açık üst, gri tayt + beyaz kroplu, gri pilili etek, siyah tayt + kroplu kazak, bej tulum} × ayakkabı {Converse klasik, mavi-beyaz retro, gri New Balance benzeri, kahverengi Dunk benzeri, sandalet}. Selo {beyaz gömlek dışarıda + krem pantolon, açık mavi oxford + haki, beyaz keten, krem polo, lacivert polo + gri pilili, blazer + beyaz tişört, gri tişört + siyah basket şortu} × {loafer, süet spor, kalın taban gri-beyaz spor}.

## 4. Komut şablonları

**Çift sahne (iki sahne bir görselde)**
> Same two characters and same puppet style as the references, identical faces; Hilo's eyes open, calm and symmetric. Make ONE image with TWO separate scenes side by side with a wide empty green gap. LEFT scene: <poz>; Hilo wears <kıyafet>, Selo wears <kıyafet>. RIGHT scene: <poz>; Hilo wears <kıyafet>, Selo wears <kıyafet>. Full bodies visible, nothing cropped, no brand logos. Flat solid pure green #00FF00 background, no ground shadow, a green margin around everything.

**Mimik ızgarası (3×2, tek karakter)**
> Same character and same hand-made puppet style as before. Make ONE image with a 3 by 2 grid of six completely separate chest-up busts of <Hilo|Selo> only (<kimlik özellikleri>), each with a different clear expression: laughing out loud with closed eyes, wide-eyed surprise with open mouth, a playful wink, dreamy in love, sleepy yawn, curious thinking. Wide empty green gaps between busts. Flat solid pure green #00FF00 background, no shadows.

**Madalyon sayfası (3×3)**
> Create ONE square image: a 3 by 3 grid of nine completely separate round medallion badges with wide empty gaps. Same two characters and puppet style as the references. Each medallion is a circle with a solid soft pastel background and a thin cream border, showing Hilo and Selo from the shoulders up in a DIFFERENT affectionate pose each time and a different top. Hilo's eyes open, calm and symmetric. One small topic prop per medallion: <1…9>. No text or letters. Flat solid pure green #00FF00 outside the circles, no shadows.

Konu → nesne eşlemesi (32): aile (çerçeveli aile fotoğrafı), anılar (anlık kamera), arzu (kayan yıldız), bildirim (çan), birlikte yaşam (anahtar), bizim evde (lamba + bitki), cesur gece (iki kadeh + mum), derin (iki konuşma balonu + kalp), düğün/nişan (iki yüzük), eğlenceli (balonlar), evlilik (düğün pastası), flört (mühürlü mektup), gelecek (teleskop), gelenek (çay bardağı), günlük (kahve kupası), iletişim (iki fincan), iyi haber (konfeti), kapsül (mektuplu şişe), kariyer (evrak çantası + dizüstü), kayın aile (çaydanlıklı sofra), kıskançlık (yeşil kalp), onarım (yara bantlı kalp), para (kumbara), para ve hayat (cüzdan + hesap makinesi), plus (altın yıldız), romantik (gül + mum), sınırlar (bahçe kapısı), sosyal hayat (parti şapkaları), takdir (teşekkür kartı + çiçek), takvim (masa takvimi), uzak mesafe (uçak + dünya), yakınlık (kalp yapan eller).

## 5. Kalite kontrol listesi (her görsel)

- [ ] Yüz Hilo/Selo'a benziyor; Selo'da gözlük yok, Hilo'de var.
- [ ] Gözler açık, simetrik ve sakin (seyirme/şaşılık yok).
- [ ] Eller 5 parmak, ayaklar doğru; ayakkabıda marka logosu/çizgi markası yok (Samba benzeri şerit tasarımı yeterince genel mi? Gerekirse şerit sayısı/biçimi değiştirilir).
- [ ] Selo'ın gömleği dışarıda.
- [ ] Kıyafet bu sahnede tekrar değil; uzun pembe/bordo etek yok.
- [ ] Pozlar tekrar etmiyor (listeye karşı).
- [ ] Hayalet (artık) parçalar, yüzen baş, ikiye bölünmüş ayak yok (ör. ilk "fall" denemesi bozuktu, atıldı).
- [ ] Anahtarlama sonrası kenarda yeşil halka yok; saç uçları doğal.
- [ ] Görsel kenara taşmıyor (kırpılmamış kanepe/zemin yok).
- [ ] Koyu keçe ve açık kâğıt zeminde okunuyor.

## 6. Yapay zekâ üretimi ve haklar (açık nokta)

* Üretim: Gemini (Nano Banana, Pro) ve gerektiğinde ChatGPT görsel modeli; girdi olarak sahiplerin **onayladığı kukla portre** ve ondan üretilen referanslar kullanıldı (gerçek fotoğraflar yalnızca ilk benzerlik turunda, sahip tarafından sohbete yüklendi; repoya konmadı).
* Sahipler kendi yüzlerini kullanıyor; üçüncü taraf karakter benzerliği hedeflenmedi (ChatGPT bir denemede "üçüncü taraf benzerliği" gerekçesiyle reddetti; komutlar stil adı vermeden genel tanımla yazıldı).
* **Karar gerekir (G1 kapsamında):** ticari kullanım ve mağaza politikaları açısından model sağlayıcı koşulları, çıktının sahipliği, "yapay zekâ ile üretilmiştir" bildirimi gereği. Yedek plan: aynı poz/kıyafet listesi bir illüstratöre brief olarak verilir; kesim ve sistem aynen kalır.
* Kullanıcı verisi karakter üretimine girmez; sahne seti cihazda paketlenir.

## 7. Teknik teslim

| Konu | Karar |
|---|---|
| Biçim | webp (kayıpsız alfa değil, kalite 90 + alfa), büyük kenar ≤ 1000 px |
| Boyut bütçesi | sahne ≈ 80–180 KB, mimik ≈ 40 KB, madalyon ≈ 60 KB; ≈ 6 MB toplam hedef (≥ 36 sahne + 12 mimik + 32 madalyon) |
| Adlandırma | `scene_<ad>.webp`, `face_<kişi>_<ifade>.webp`, `medal_<konu>.webp`, `<kişi>_bust[_b].webp`, `<kişi>_avatar[_wine].webp` |
| Temalar | Karakterler saydam: tek dosya; yalnızca zemin plakaları (kemer duvarı, madalyon zemini) temaya göre değişir |
| Erişilebilirlik | Her karakter görseli dekoratiftir (boş semantik etiket); anlam taşıyan bilgi metindedir |
| Eski varlıklar | `assets/atcha/cast/*` (56), `assets/atcha/avatars/*` (2), `assets/art/objects/*` (99 Fluent) geçiş bitince silinir; lisans dosyalarından Fluent çıkarılır |

## 8. İkon ve nesne sistemi (kısa)

* **İkonlar:** tek kalınlık iplik çizgi, uçlar yuvarlak, hafif dalga; aktif durumda sekme tonunda keçe leke. Çizimler `design-v2/src/icons.py` (57 adet). Flutter'a geçerken jitter önceden yola işlenir.
* **Nesneler:** kâğıt-kesim; dış çizgi yok; sert alt gölge; iki ton + bir dikiş ayrıntısı. Çizimler `design-v2/src/objects.py` (19 adet; `puzzle` taslağı atılacak).
