# ATCHA 1.1 — Değişecek ve eklenecek her şeyin listesi (1.1.0 build 42: uygulandı, durum aşağıda)

**Durum:** Bu belge planlama aşamasında yazıldı; aşağıdaki bölüm **uygulama durumunu** (DONE / PARTIAL / DEFERRED / REJECTED) gösterir, geri kalan metin planın aslıdır. Ayrıntı: [`ATCHA_1.1_IMPLEMENTATION_REPORT.md`](ATCHA_1.1_IMPLEMENTATION_REPORT.md).
**Kaynak:** [`design-v2/ATCHA_1.1_DESIGN_BOARD.html`](design-v2/ATCHA_1.1_DESIGN_BOARD.html) (tahta) · [`ATCHA_1.1_ASSET_SYSTEM.md`](ATCHA_1.1_ASSET_SYSTEM.md) (varlık sistemi ve üretim tarifi) · [`ATCHA_1.1_DEEP_RESEARCH.md`](ATCHA_1.1_DEEP_RESEARCH.md) §0 (sahip kararları).
**Okuma notu:** Dosya yolları 26 Ekim 2026'daki `claude/atcha-1.0.8` dalından okunarak yazıldı (salt-okunur). Efor etiketleri S ≈ 1–2 gün, M ≈ 3–6 gün, L ≈ 1–2 hafta, XL ≈ 2+ hafta, tek geliştirici varsayımıyla ve kaba tahmindir.

---

## Uygulama durumu (1.1.0, build 42)

DONE = uygulandı ve test edildi · PARTIAL = bir kısmı uygulandı · DEFERRED = bilinçli olarak sonraya · REJECTED = ürün kararıyla çıkarıldı.

| Madde | Durum | Not |
|---|---|---|
| §1.1 KADES | REJECTED (kaldırıldı) | Metin, anahtarlar ve test kaldırıldı. |
| §1.2 Kriz kaynak kartları | REJECTED (kaldırıldı) | `helplines.dart` silindi; Destek ve güvenlik: rapor, yasal onay, bağlantıyı kaldır kaldı. |
| §1.3 A4 · §1.4 A5 | REJECTED | Hiç yapılmadı. |
| §1.5 Emir kipi yok | DONE | Yeni metinler davet dilinde; Tahmin Et'e ait metinler çıktı. |
| §1.6 "Hızlı çık" | REJECTED (kaldırıldı) | Settings'ten de çıktı. |
| §2 Atölye tasarım sistemi | PARTIAL | Hue'lu nav rafı + kâğıt sekme, `BalancedGrid`, `IllustratedPanel`, `ProgressRail`, `EditorialTile`, hareket sınıfları. `AtTape`/`AtFelt`/`AtStage`/`AtPeek` bileşenleri ayrı sınıflar olarak yapılmadı; kâğıt, hue ve sahne işlevleri mevcut `PaperCard`/`LoveScene`/`PairBust` üzerinden karşılandı. |
| §2 Hareket | DONE (tasarım + çekirdek anlar) | `docs/design/ATCHA_MOTION.md`; süre/eğri sınıfları, azaltılmış hareket, ilerleme çizgisi, mühür, tepki, gönderim, okundu, sekme geçişi. |
| §3 İkonlar | DEFERRED | Phosphor/Material hâlâ aktif; tam özgün set yapılmadı. |
| §4 Nesneler | DEFERRED | Fluent nesne PNG'leri hâlâ aktif (lisans girdisi duruyor). |
| §5 Karakter varlıkları | DONE | 34 sahne, 12 mimik, 4 büst, 39 madalyon, 4 avatar; hepsi uygulamaya bağlı; `dokunus` konusu şimdilik `yakinlik` madalyonunu paylaşıyor (PARTIAL ayrıntı). |
| §6 Bugün | DONE | Üç etkinlik ilerleme rayı, günün yakınlık etkinliği, ruh hâli UI'dan çıktı, konu etiketleri, "Bu Ay Biz" satırı. |
| §6 Cevap yazma / sonuç | DONE | Sonuçta yüz çifti, sohbet doğrudan sonuçta, bağlama bağlı mesaj. |
| §6 Keşfet / Konu / Yolculuklar | DONE | Şekil sistemi (madalyon / editoryal dikdörtgen / sahne kartı), sabit süre+adım alanları, "Neden bu?". Süre çipleri DEFERRED. |
| §6 Oyun sonucu | PARTIAL | Haftalık ve düello sonuçlarında sohbet yok. |
| §6 Konuş / sohbet | DONE | Zaman sağ üstte, konu-öncelikli konuşma, sohbet balonları, tepkiler, en yeniye açılış, "en yeniye git". |
| §6 Geçmiş | DONE | Düzen onaylı olduğu için değişmedi. |
| §6 Biz | DONE | Aylık kart, Hatıralarımız, haftalık sayılar (yüzde yok). |
| §6 Ayarlar | DONE | Dil satırı kaldırıldı (yalnız Türkçe), güvenlik ekranı sadeleşti. |
| §6 Başlangıç | PARTIAL | Yeni çift sanatı geldi; ekran düzenleri yeniden çizilmedi. |
| §8 A1 Bu Ay Biz | DONE | 37 maddelik havuz, 5 RPC-only tablo, kapalı zarf, karşılıklı açılım, "Yaptık" bağımsız. Rakip ilerlemesi 20 sn'lik yoklama (gerçek zamanlı değil). |
| §8 A2 Kartpostal / Kartpostallarımız | DONE | Hatıralarımız ekranı, yıl ekranında kartlar. Yıl kitabı baskı/dışa aktarma DEFERRED. |
| §8 A3 Küçük jest | DEFERRED | Yönetici kararı: körü körüne uygulanmayacak. |
| §8 Neden bu? | DONE | Seçici (Keşfet "Sıradaki adım" kartı). |
| Tahmin Et (ortağın cevabını tahmin) | REJECTED (kaldırıldı) | Geçmiş okunur kalır; sunucu yeni tahmin kaydetmez. |
| Dil | DONE | Yalnız Türkçe görünür; diğer diller diskte, mimari korundu. |

---

## 0. Özet

| Alan | Ne olur | Efor |
|---|---|---|
| **Plandan çıkanlar** | KADES, kriz kaynak kartları, A4 güvenlik yüzeyi/özel yol, A5 ekran kilidi, "telefonları çevirin" | S (kod tarafı: yalnızca KADES metni) |
| **Tasarım sistemi "Atölye"** | Yeni token'lar, kâğıt/bant/keçe/dikiş bileşenleri, renk kodlu sekme çubuğu, 5 yerleşim kalıbı | L |
| **İkonlar** | Phosphor (`AtchaIcons`, 155 sabit) ve Material `Icons.*` (112 dosyada 263 farklı kullanım) → ~130 özgün iplik-çizgi ikon | L–XL |
| **Nesneler** | 99 Fluent Emoji PNG → ~100 özgün kâğıt-kesim nesne | L |
| **Karakterler** | Eski kil çift (24 sahne + 32 madalyon + 2 portre) → gerçek çifte benzeyen kukla set (34 sahne, 12 mimik, 39 madalyon, 4 büst, 2 ayakta figür hazır) | L (üretim tamamlama) + M (entegrasyon) |
| **Ekranlar** | 40+ ekran/durum yeniden çizilir (tahtada 41 çerçeve, 3'ü açık tema) | XL |
| **Yeni özellikler (tasarımı tahtada)** | A1 Bu Ay Biz, A2 Kartpostal + Kartpostallarımız + Yıl kitabı, A3 Küçük jest, "Neden bu?" kartı | XL (arka uç dahil, bkz. master §21, §34) |

**En büyük risk:** Kapsam. Önerilen sıra §9'da: önce sistem + ikon/nesne/karakter altyapısı, sonra ekran ekran geçiş; Bu Ay Biz en sona, yasal/klinik kapıdan (G1) sonra.

---

## 1. Plandan çıkarılanlar (sahip kararı, 26 Ekim)

| # | Çıkan | Kodda durumu | Yapılacak |
|---|---|---|---|
| 1.1 | **KADES** | `lib/l10n/app_{tr,en,de,es,fr,pt,uk}.arb` içinde `safetyKades`, `safetyKadesDetail` (+ üretilmiş `lib/l10n/generated/app_localizations*.dart`) ve `lib/features/settings/presentation/safety_screen.dart` | Satırı ve iki anahtarı kaldır, `flutter gen-l10n`; test `test/features/settings/safety_screen_test.dart` güncellenir. **S** |
| 1.2 | **Kriz kaynak kartları** (112, ALO 183, ŞÖNİM) | Aynı ekran "Destek ve güvenlik" | **Karar gerekli:** yalnızca KADES mi çıkacak, bölgeye göre kaynak kartlarının hepsi mi? Rapor (`lib/features/safety/report_screen.dart`) ve yasal onay (`legal_acceptance.dart`) mağaza ve hukuk gereği **kalmalı**. |
| 1.3 | **A4 güvenlik yüzeyi + özel not yolu** | Henüz yok (plan öğesiydi) | Yapılmaz. Bu Ay Biz akışından "özel not" adımı çıkarıldı (tahtada 9 adım yerine 6 adım + açılış). |
| 1.4 | **A5 ekran kilidi** | Kodda yok (`local_auth` yok) | Yapılmaz. Kaldırılacak bir şey yok. |
| 1.5 | **"Telefonları ters çevirin" ve her türlü emir** | `lib/l10n` içinde yok (yalnızca planda vardı) | Yeni metinlerde kural: davet cümlesi, emir yok, sayaç/zaman kutusu yok (§7). |
| 1.6 | "Hızlı çık" aylık akışta | Settings'te var | **Karar gerekli:** Settings'te kalsın mı? Aylık akışa eklenmeyecek. |

---

## 2. Tasarım sistemi "Atölye" (`lib/design/`)

Mevcut: `tokens.dart`, `theme.dart`, `typography.dart` (Fraunces + Inter), `components/`, `art/`, `icons.dart`, `motion.dart`, `textures.dart`.

| Ekle / değiştir | Ayrıntı | Efor |
|---|---|---|
| Renk token'ları | `wine-0…2`, `felt`, `ivory`, `paper`, `ink` + 8 ton × 3 (mürekkep / kâğıt / keçe): saffron, coral, lav, kraft, sage, rose, çini, nar. Mevcut `AtchaHue` / `AtchaHueTone` genişler | S |
| Tipografi | Ölçek majör üçlü (1.25), 4-pt ızgara, 24 px kenar; mevcut Fraunces Light / Light Italic + Inter korunur, Kiril için Inter Cyrillic yedeği zaten var | S |
| `AtPaper` | Kâğıt kart: grenli doku, iç ışık, sert alt gölge, isteğe bağlı kesik çizgi "dikiş" | M |
| `AtTape` | Washi bant (tırtıklı uç, ton, eğim) | S |
| `AtFelt` | Keçe yüzey (düz ve dolu) | S |
| `AtStage` | Kemer/pencere sahne (duvar + zemin + karakter) | M |
| `AtPeek` | Kart kenarından bakan büst çifti | M |
| `AtOnBar` | Sekme çubuğunun raf olarak figür taşıması | M |
| `AtTile` | Renkli keçe zeminli ikon/nesne karosu | S |
| `AtTabBar` | Renk kodlu aktif kâğıt sekmesi (saffron/çini/gül/kraft/nar) | M |
| Düğmeler, çipler, balonlar | Tahtadaki 3 düğme tipi, çip, mesaj balonu | M |
| Hareket | Henüz tasarlanmadı (kapalı zarf açılışı, kartpostal düşüşü, bant yapışması) | M–L (ayrı tasarım turu) |

Not: Tahtadaki "dalga" filtresi (SVG `feTurbulence`) Flutter'da yoktur; el çizgisi etkisi **yolların önceden bozulmasıyla** (jitter) üretilir (§3).

---

## 3. İkonlar

* Bugün: `lib/design/icons.dart` → `AtchaIcons` (155 sabit, Phosphor, `tool/design/gen_icons.py` ile üretiliyor) + 112 dosyada 263 farklı `Icons.*` kullanımı.
* Hedef: Hiç Material/Phosphor kalmaz. Tahtada **57** özgün ikon çizildi (tek kalınlık, hafif dalga, aktif durumda keçe leke). Tüm uygulama için eşleme tablosuyla **≈ 130** gerekir (155 + 263 kullanımın tekilleştirilmiş karşılığı).
* Üretim: SVG kaynak → yol jitter'ı önceden uygulanmış `vector_graphics` / `CustomPainter`; `tool/design/gen_icons.py` yeni kaynağa bağlanır. Arayüz ikonları 2 renk durumu (pasif/aktif) ve 3 boyut.
* Efor: çizim L, geçiş (112 dosya) M–L.

## 4. Nesneler

* Bugün: `assets/art/objects` altında **99** Fluent Emoji 3D PNG (MIT lisanslı; `lib/design/licenses.dart`, `art/art_licenses.dart`).
* Hedef: Hiçbiri kalmaz. Tahtada **19** kâğıt-kesim nesne çizildi: mug, key, camera, headphones, letter, piggy, tree, mend, balloons, bell, ring, cards, flags, sprout, sunset, clapper, cake, moon, star. Uygulama için ≈ **100** gerekir (konular, oyun türleri, buluşma fikirleri, boş durumlar).
* Çizim sistemi hazır: dış çizgi yok, sert kâğıt gölgesi, iki ton, küçük dikiş ayrıntısı. Efor L; lisans dosyalarından Fluent girdisi silinir.

## 5. Karakter varlıkları (Hilo & Selo)

Ayrıntı ve üretim tarifi: [`ATCHA_1.1_ASSET_SYSTEM.md`](ATCHA_1.1_ASSET_SYSTEM.md).

| Varlık | 1.0.9 | 1.1 hedef | Tahtada hazır |
|---|---|---|---|
| Çift sahneleri (saydam kesim) | 24 (`assets/atcha/cast/love_*.webp`) | **≥ 36** (şimdiki 34'ün 14'ü sarılma/öpüşme/saç/fısıltı) | 34 |
| Mimik büstleri | yok | 12 (6 Hilo + 6 Selo) | 12 |
| Büst (peek) | 2 portre | 2 + 2 alternatif kıyafet | 4 |
| Yuvarlak avatar | 2 (`avatars/hilo.jpg`, `selo.jpg`) | 2 × (açık/koyu zemin) + mimikten türeyen durum avatarları | 4 |
| Konu madalyonları | 32 (`medal_*.webp`) | 32+ (her biri farklı poz/kıyafet, ikili büst + nesne) | 39 (kariyer logosuz yenilendi) |
| Ayakta figür (sekme rafı) | yok | 2 ayrı + ikili sahneler | 2 ayrı + 34 ikili sahne |

Entegrasyon: `lib/design/art/pair.dart`, `love.dart`, `atcha_scene.dart`, `catalog_art.dart`, `content_artwork.dart` yeni adlandırmaya taşınır; karakterler saydam olduğu için **koyu/açık tema için çift dosya gerekmez** (`_red` / `_sun` ikilileri yalnızca zemin plaklarında kalır). Efor: üretim L, kod M.

## 6. Ekran ekran değişiklikler

Tahtadaki çerçeve adı → ilgili özellik klasörü (`lib/features/…`, dosya sayısı parantezde).

| Ekran (tahta) | Özellik | Değişen |
|---|---|---|
| Bugün: davet, bekleme, sıra sende, tamam | `today` (11) | Tek kâğıt odak, büstler kart kenarında, tamamlanınca figür sekme rafında, "Bu Ay Biz hazır" satırı |
| Cevap yazma, cevaplar açıldı | `question` (26) | Çizgili yazı kâğıdı, iki kâğıt (bant renkleri), tepki ikonları, sohbet çipleri |
| Keşfet: üst, konular, birlikte | `dates`, `together`, `guides` | "Sıradaki adım" kemer sahne, konu karoları (nesne + yıldız), tek odaklı akış, "Neden bu?" |
| Konu sayfası | `play`, `question` | Kemer sahne, yıldızlı bağ evreleri (not değil), oyun satırları |
| Oyun sonucu | `play` (30) | "Beş sorunun dördünde aynı yerdeydiniz" cümlesi (puan yok), farklı yanıtlar sohbet başlatıcı |
| Konuş: gelen kutusu, sohbet, boş | `discuss` (13), `inbox` | Satır nesne karoları + çift çip, fısıltı sahnesi, boş durum sahnesi |
| Geçmiş | `memories` (23) | Fotoğraf plakaları, boş sayfa daveti, kartpostal girişi |
| Biz | `us` (22) | Gün sayısı + sahne + "bu ay" kartı (hikâye), yaklaşan tarihler |
| Ayarlar | `settings` (14) | Kâğıt profil kartı, renkli keçe satırlar; Destek ve güvenlik (§1.2 kararı) |
| Başlangıç: karşılama, davet | `onboarding`, `couple` (13), `auth` | Kemer sahne, davet kâğıdı + gözetleme |
| **Bu Ay Biz** (9 çerçeve) | **yeni** | Bkz. §8 |
| Kartpostal, Kartpostallarımız, Yıl kitabı | **yeni** (`us`, `memories` içinde) | Bkz. §8 |
| Küçük jest | **yeni** (`today`) | Bkz. §8 |

## 7. Metin kuralları (emir yok)

* Her kullanıcı cümlesi **davet**: "… ister misiniz?", "isterseniz", "bir an bulabilirsiniz". Zamanlayıcı, zorunlu sıra, "yapın" kipi yok.
* Düğme etiketleri eylem adı olabilir ("Cevapla", "Gönder"); yönlendirici tek cümleler davet dilinde: "Birlikte oturup konuşmak ister misiniz?"
* Yasak: ceza/suçluluk ("bugün yapmadınız"), seri kaybı, kaçırdığınız uyarısı, ikisini karşılaştıran puan.
* İnceleme: tüm `lib/l10n/app_tr.arb` anahtarlarını bu kurala göre geçmek **M**; diğer 6 dil çevirisi ayrıca.

## 8. Yeni özellikler (tasarımı tahtada olanlar)

| Madde | Kapsam | Efor | Bağımlılık |
|---|---|---|---|
| **A1 Bu Ay Biz** | 6 adım (yakınlık, teşekkür, tek kelime, kapalı zarf, açılış, konu seçimi) + konuşma daveti + "Konuştuk" | XL | G1 (yasal/klinik kapı), olay modeli (master §34), 37 maddelik havuz |
| **A2 Kartpostal** | Ayın iki kelimesi + bir sahne; Kartpostallarımız deste; Yıl kitabı | L | A1, yeni sahne seti |
| **A3 Küçük jest** | Açıkça yazılmış isteklerden, karşı tarafa yapılabilir küçük bir iş; "Gönderdim" | M | A1 sonrası istekler |
| **Neden bu?** | Keşfet önerisinin sebebi (son beş gün, yarım konu, yeni tür) | S | Öneri sistemi (RECOMMENDATION_SYSTEM) |

Çıkarılanlar: A4, A5 (§1). Master'daki puanlar yeniden hesaplanmadı (§0 notu).

## 9. Önerilen uygulama sırası

1. **Karar toplantısı** (bu belge §1.2, §1.6; ürün sahibi).
2. **Atölye sistemi** (§2) + jest/yol-jitter ikon altyapısı + varlık yükleme/adlandırma (§5) — ekran değiştirmeden, bir "tema anahtarı" arkasında.
3. **Ekran geçişi**, en çok görülenden: Bugün → Keşfet → Konu/Sonuç → Konuş → Geçmiş/Biz → Ayarlar → Başlangıç.
4. **İkon/nesne temizliği** ekranla birlikte (her ekranda Material/Phosphor/Fluent'i kaldır); son sayımda `grep Icons\.` = 0.
5. **Bu Ay Biz + Kartpostal + Jest** (G1 sonrası).
6. **Hareket turu** (ayrı tasarım).

## 10. Açık sorular (sahibe)

1. "Destek ve güvenlik": yalnızca KADES mi çıkıyor, tüm kaynak kartları mı? (§1.2)
2. "Hızlı çık" Settings'te kalsın mı? (§1.6)
3. Selo'ın kıyafet seti (old money) ve Hilo'in seti (tayt, şort, kısa etek, date elbisesi, spor) tüm sahnelerde onaylandı mı? Hangi kıyafetler "ana" olsun (avatar çipi ve büstler için)?
4. Karakter görselleri yapay zekâ ile üretildi ve elle kesildi; mağaza/telif ve "yapay zekâ hissi" açısından kabul edilebilir mi, yoksa bir illüstratöre elle yeniden çizdirilsin mi? (ASSET_SYSTEM §6)
5. Hareket tasarımı bu turda yok; 1.1 kapsamında mı?
6. Açık tema tahtada 3 çerçeveyle kanıtlandı; geri kalan ekranların açık sürümü ayrıca çizilecek mi, yoksa yalnızca koyu tema mı?
