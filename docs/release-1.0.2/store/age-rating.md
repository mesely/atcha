# Yaş derecesi — App Store ve Google Play (IARC) anketleri

Kaynak: R4 "Flörtöz içerik için yaş derecesini … manuel olarak 'daha düşük' seçmeye çalışmamalı;
questionnaire dürüst doldurulmalı" ve "Flirty content age rating yanlış → Questionnaire doğru cevapla +
18+ product gate"; PROGRESS WS2.4 ve WS12.

> Bu belge anket cevaplarının **içerikten çıkarılmış önerisidir**. Nihai derece mağazanın anketine göre
> mağaza tarafından verilir; aşağıdaki "beklenen derece" bir tahmindir. Cevaplar içerik değiştikçe
> (ör. orta/yüksek yoğunluklu flörtöz içerik açılırsa) yeniden doldurulur.

## 1. İçerik gerçekleri (9 Ekim 2026, taze yerel veritabanı: bütün migration'lar + seed)

| Konu | Durum | Dayanak |
|---|---|---|
| Flörtöz sorular | **37 aktif, hepsi `intensity = 'low'`**: iltifat, buluşma hazırlığı, bakış, dans; çıplaklık, cinsel eylem, cinsel tercih veya geçmiş deneyim sorusu yok | Veritabanı kısıtı `questions_flirty_low_only` (orta/yüksek yoğunluk aktif olamaz) |
| Flörtöz varsayılanı | Hafif flört varsayılan açık; biri kapatırsa çift için kapanır; günlük turlardan en fazla biri | `20261008000500`, `20261008000700` |
| Hassas ilişki konuları | Kıskançlık, kayın aile, para, sınırlar gibi R2 konular (114 aktif) günlük havuzda yok, yalnız seçilen paket/turda; R3 (şiddet, ihanet ayrıntısı, kendine zarar) **0 aktif** | `questions_no_active_r3`, `content-safety-audit.json` |
| Şiddet, korku, uyuşturucu, alkol/tütün teşviki, kumar, küfür | İçerikte yok | Katalog denetimi (`tool/content/validate.py`, kültür paketi critic geçişleri) |
| Kriz kaynakları | Ayarlar > Destek ve güvenlik: 112, ALO 183, KADES bilgisi (yardım yönlendirmesi; şiddet tasviri değil) | `safety_screen.dart` |
| Kullanıcı içeriği | Metin cevaplar, mesajlar, anı fotoğrafları — **yalnız eşleşmiş iki kişi arasında**; herkese açık profil, keşif, yabancıyla eşleşme, herkese açık paylaşım yok | RLS: çiftin aktif üyeleri |
| Konum | Paylaşılmaz; anılarda yalnız elle yazılan yer adı | `kvkk-veri-envanteri.md` §2.2 |
| Web erişimi | Kısıtsız tarayıcı yok; yalnız gizlilik/koşullar bağlantıları dış tarayıcıda açılır | `legal_links.dart` |
| Satın alma | Otomatik yenilenen abonelik (Atcha+) | `billing-test-plan.md` |
| Reklam | Yok | `pubspec.yaml` |

## 2. App Store Connect yaş derecesi anketi (öneri)

| Soru | Cevap | Gerekçe |
|---|---|---|
| Cartoon or Fantasy Violence / Realistic Violence / Prolonged Graphic Violence | None | |
| Profanity or Crude Humor | None | |
| **Mature or Suggestive Themes** | **Infrequent/Mild** | İlişki temaları (kıskançlık, aile çatışması) ve hafif flört; günlük havuzdan çıkarılmış R2 konuları |
| **Sexual Content or Nudity** | None | Düşük yoğunluklu flört cinsel içerik değil; orta/yüksek yoğunluk açılırsa bu cevap **Infrequent/Mild** olarak yeniden değerlendirilir |
| Graphic Sexual Content and Nudity | None | |
| Horror/Fear Themes | None | |
| Medical/Treatment Information | None | Uygulama terapi/danışmanlık değildir; yalnız yardım hatları yönlendirmesi |
| Alcohol, Tobacco, or Drug Use or References | None | 9 Ekim 2026 taraması (aktif sorular, rehberler, buluşma fikirleri): alkol/tütün/uyuşturucu sözcüğü yok; tek "kokteyl" `k_dn_d_09`'da düğün kokteyli (resepsiyon) anlamında. "wine" yalnız simge (`art`) adı, kullanıcıya metin olarak görünmez |
| Simulated Gambling / Contests | None | Tahmin oyunları puan/ödül/para içermez |
| Unrestricted Web Access | No | |
| **User-Generated Content / messaging** | **Yes** (yalnız eşleşmiş iki kullanıcı arasında özel mesaj ve fotoğraf) | Apple bu durumda bildir/engelle ve içerik politikası bekler — §4 |
| Age Assurance / 18+ declaration | Hedef kitle yetişkin çiftler (18+). Ürün içinde yaş kapısı **yok** (§4) | |

**Beklenen derece:** "Infrequent/Mild Mature or Suggestive Themes" ile Apple'ın güncel sisteminde büyük
olasılıkla **13+** (eski sistemde 12+). Ürün 18+ hedefliyorsa derece, uygulama içi 18+ beyanı ile birlikte
ayrıca **18+ seçilebilir**; daha düşük göstermek için cevap yumuşatılmaz.

## 3. Google Play — IARC anketi (öneri)

| Bölüm | Cevap |
|---|---|
| Kategori | Uygulama (oyun değil); Yaşam Tarzı |
| Şiddet, korku, uyuşturucu, kumar, küfür | Hayır |
| Cinsellik | Cinsel içerik yok; **ima / hafif romantik-flörtöz tema var** (müstehcenlik yok) |
| Kullanıcılar arası etkileşim | **Evet** — kullanıcılar mesaj ve fotoğraf paylaşır (yalnız eşleşmiş partnerle) |
| Konum paylaşımı | Hayır |
| Dijital satın alma | Evet (abonelik) |
| Hedef kitle ve içerik (Target audience) | **18 yaş ve üzeri**; çocuklara yönelik değil; Aileler politikası kapsamında değil |

**Beklenen derece:** IARC bölgesel dereceleri ankete göre belirler; hafif ima + kullanıcı etkileşimi ile
genellikle PEGI 12 / USK 12 / "Teen" aralığı beklenir (tahmin). "Kullanıcılar etkileşime geçer" ve "Dijital
satın alma" ek bilgi etiketleri görünür.

## 4. Derece için açık konular (yayından önce)

1. **Bildir / Engelle (WS12, kod işi, henüz yok):** Apple 1.2 ve Google UGC politikası, kullanıcı içeriği
   olan uygulamalardan içerik bildirme ve kullanıcı engelleme ister. Bugün yalnız "bağlantıyı kaldır"
   (`leave_couple`) ve hesap silme var. Mesaj/anı/fotoğraf **Bildir**, **Engelle** (bağlantıyı kaldır + aynı
   kişiyle yeniden eşleşmeyi engelle) ve moderasyon kuyruğu eklenmeden mağaza incelemesinde ret riski
   yüksektir. Bu bir **yayın engelidir** (`review-notes.md` "Kullanıcı içeriği" bölümüne de yazılmalı).
2. **18+ beyanı:** Onboarding'de "18 yaşından büyüğüm" + Kullanım Koşulları kabulü (KVKK açık rızasından
   ayrı tek onay) henüz yok. Hedef kitle 18+ beyan ediliyorsa bu onay eklenmeli (R4 "18+ product gate").
3. **Mağaza görselleri:** Ekran görüntüleri ve App Preview'da flörtöz içerik gösterilmez (`screenshots.md`);
   görseller genel kitleye uygun olmalı (Apple: preview'lar her yaşa uygun olmalı).
4. Orta/yüksek yoğunluklu flörtöz içerik (WS2.4, iki tarafın ayrı onayı) eklenirse bu anket **yeniden**
   doldurulur ve "Sexual Content or Nudity" en az **Infrequent/Mild** olur.
