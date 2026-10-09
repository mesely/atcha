# KVKK veri envanteri — Atcha HS 1.0.2

> **Hukuki görüş değildir.** Bu envanter teknik olarak `supabase/migrations/*.sql` dosyalarından
> (9 Ekim 2026, `20261009000700_content_trust.sql` dahil) çıkarıldı. "Hukuki dayanak" sütunu bir
> **öneridir**; yayından önce KVKK alanında çalışan bir hukukçu tarafından onaylanmalıdır
> (PROGRESS §0.5-6, dış engel). Kaynak: R4 "D) KVKK kontrol listesi", PROGRESS WS7 / WS12.

## 0. Özet

- **Veri sorumlusu:** Atcha (unvan/adres hukukçu ile netleşecek). **Veri işleyenler:** §5.
- **Saklama yeri:** Tek Supabase projesi (Postgres + Auth + Storage + Edge Functions). Proje bölgesi
  **doğrulanmadı** (CLI `region: None` döndürüyor; dashboard'dan teyit edilmeli). Bölge AB olsa bile bu
  tek başına KVKK yurt dışı aktarım sorununu çözmez (R4).
- **Güvenlik sınırı çifttir:** çifte ait her satır `couple_id` taşır ve yalnız o çiftin **aktif**
  üyelerince okunur (RLS, `is_couple_member`). Partnerin cevabı, iki taraf da cevaplamadan okunamaz
  (`answers_read` + `is_item_revealed`).
- **Analitiğe metin gitmez:** `analytics_events` yalnız kapalı bir olay adı listesi ve kimlik/kova
  türünden izinli özellikler alır (§3). Cevap, mesaj, anı metni ve fotoğraf analitik, log, bildirim
  önizlemesi veya widget'a gitmez.
- **Üçüncü taraf analitik / reklam / crash SDK'sı yok** (`pubspec.yaml`: PostHog, Firebase Analytics,
  Crashlytics, Sentry, reklam SDK'sı bulunmuyor). Firebase yalnız push (FCM) için kullanılır.
- **Özel nitelikli veri riski:** Flörtöz sorulara verilen cevaplar veya serbest metin cevaplar kişinin
  cinsel hayatına ilişkin bilgi içerebilir (KVKK md. 6). Türk kültürü paketindeki inanç / Ramazan /
  kandil gibi etiketli sorular (`cultural_tags`: `inanc`, `ramazan`, `iftar`, `kandil`) **din ve inanç**
  bilgisini, ruh hâli/zor dönem soruları ise sağlıkla ilgili bilgiyi açığa çıkarabilir; ikisi de md. 6
  kapsamındadır. Bu nedenle `answers`, `discussion_messages`, `reactions.note`, `memories` "özel
  nitelikli veri içerebilir" olarak işaretlendi (§2). Atcha bu kategorileri **amaçlı olarak toplamaz**,
  ayrı bir alanda tutmaz ve analitiğe taşımaz; ama kullanıcının yazdığı metinde yer alabilir. Hafif
  flörtöz içerik varsayılan olarak açıktır; partnerlerden biri kapatırsa çift için kapanır; kişinin
  tercihi partnere ayrıca gösterilmez (`tone_consents`). Aktif flörtöz soruların hepsi düşük yoğunluktadır (veritabanı
  kısıtı `questions_flirty_low_only`); orta/yüksek yoğunluk ileride iki tarafın ayrı onayına bağlanacak (WS2.4).

## 1. Kısaltmalar

**Hukuki dayanak (öneri):** *Sözleşme* = KVKK md. 5/2(c) sözleşmenin kurulması/ifası (uygulama
hizmetinin sunulması) · *Meşru menfaat* = md. 5/2(f) · *Hukuki yükümlülük* = md. 5/2(ç) ·
*Açık rıza* = md. 5/1 ve özel nitelikli veri için md. 6 (ayrı, belirli, bilgilendirilmiş; aydınlatma
metnine gömülmez, tek onay kutusuna bağlanmaz — R4).

**Kim okur:** *Kendisi* = satırın sahibi kullanıcı · *Partner* = aynı çiftin diğer aktif üyesi ·
*Sunucu* = yalnız `service_role` ve `security definer` fonksiyonlar (Edge Functions, cron); istemci
doğrudan okuyamaz · *Ekip* = Supabase dashboard / SQL erişimi olan Atcha yöneticisi.

**Hesap silme / ayrılık:** davranış §4'te ayrıntılı.

## 2. Tablo envanteri

### 2.1 Hesap ve çift

| Tablo / kaynak | Veri kategorisi | Amaç | Hukuki dayanak (öneri) | Saklama (uygulanan) | Kim okur |
|---|---|---|---|---|---|
| `auth.users` (Supabase Auth) | Kimlik/iletişim: e-posta, oturum zaman damgaları, sağlayıcı kimlikleri (Apple/Google girişi yayın derlemesinde kapalı) | Giriş (6 haneli e-posta kodu) | Sözleşme | Hesap silinene kadar; `delete_my_account` satırı siler | Sunucu, Ekip. Supabase Auth'un kendi denetim kayıtları Supabase saklama politikasına tabi (doğrulanmadı) |
| `profiles` | Kimlik: görünen ad (≤40), dil, avatar dosya yolu, onboarding zamanı | Partnerin seni adınla görmesi, bildirim metnindeki ad | Sözleşme | `auth.users` silinince cascade | Kendisi, Partner (RLS `profiles_select`) |
| Storage `avatars` kovası | Fotoğraf (profil fotoğrafı; uygulamada yeniden kodlanır, EXIF/konum metadatası silinir, ≤2 MB) | Partnere profil fotoğrafı göstermek | Sözleşme (isteğe bağlı özellik) | Değiştirilince/kaldırılınca ve hesap silinince `media_deletion_queue` → `media-janitor` siler (10 dk'da bir) | Kendisi, Partner (imzalı URL) |
| `couples` | İlişki bilgisi: durum, ilişki başlangıç tarihi, uzak mesafe bayrağı, saat dilimi, bağlanma/bitiş zamanı | Ortak alanın işleyişi, günün sorusunun yerel güne göre seçilmesi | Sözleşme | Aktifken süresiz; ayrılıkta `ended` + **30 gün** sonra `purge_ended_couples` siler; hesap silmede hemen silinir | Çiftin aktif üyeleri |
| `couple_members` | Üyelik: kullanıcı ↔ çift, katılma/ayrılma zamanı | Erişim kontrolü | Sözleşme | Çiftle birlikte (cascade) | Çiftin aktif üyeleri |
| `invites` | 8 karakterlik davet kodu, oluşturan, kabul eden, durum, son kullanma (7 gün) | Partner davet etme | Sözleşme | Çiftle birlikte (cascade); kabul edenin hesabı silinirse `accepted_by` null | Yalnız oluşturan (RLS) |
| `invite_attempts` | Kullanıcı kimliği, başarılı/başarısız, zaman | Kod deneme sınırı (kaba kuvvet koruması, saatte 10) | Meşru menfaat (güvenlik) | **7 gün** (`purge_ended_couples` içinde) | Sunucu |
| `tone_consents` | Flörtöz içerik tercihi (çifte bağlı; varsayılan açık, kapatma kaydı) | Bir partner kapattıysa çifte flörtöz içerik göstermemek; tercihi partnerden gizlemek | Sözleşme (kullanıcı tercihi). Orta/yüksek yoğunluk eklenirse ayrı açık onay — hukukçu değerlendirmeli | Kullanıcı veya çift silinince cascade; yeni partnerde "hayır"dan başlar | Yalnız kendisi; partner yalnız ortak sonucu (`flirty_enabled`) görür |
| `experiment_arms` | Çift kimliği, deney adı, kol, atanma zamanı | Ürün deneyi; iki partner aynı varyantı görür | Meşru menfaat | Çift silinince cascade | Sunucu (`experiment_arm` RPC yalnız kendi kolunu döndürür) |

### 2.2 Ortak alan içeriği (kullanıcı içeriği)

| Tablo / kaynak | Veri kategorisi | Amaç | Hukuki dayanak (öneri) | Saklama (uygulanan) | Kim okur |
|---|---|---|---|---|---|
| `activities`, `activity_items` | Gün/tur kaydı; öğede soru metninin kopyası; **"Kendi sorunu sor" ile partnerin yazdığı soru metni** | Günün sorusu, quiz/oyun turları, rehberler | Sözleşme | Çiftle birlikte (cascade) | Çiftin aktif üyeleri |
| `answers` | **Kullanıcı içeriği; özel nitelikli veri içerebilir** (serbest metin, seçim, ölçek, tahmin) | Cevapların iki taraf da yazınca birlikte açılması | Sözleşme; cinsel hayata ilişkin içerik için **açık rıza** (md. 6) — hukukçu | Çiftle birlikte; kullanıcı silinince kendi cevapları cascade | Kendisi; Partner yalnız iki taraf da cevapladıktan sonra |
| `item_views` | Öğenin açıldığı zaman | "Gördü" durumu | Sözleşme | Çiftle birlikte | Çiftin aktif üyeleri |
| `reactions` | Tepki türü + not (≤280; eski notlar sohbet mesajına taşındı) | Cevaba tepki | Sözleşme | Çiftle birlikte | Çiftin aktif üyeleri |
| `activity_reactions` | Emoji tepkileri | Tur/soruya tepki | Sözleşme | Çiftle birlikte | Yalnız tamamlamış üye (`can_discuss`) |
| `discussion_messages` | **Kullanıcı içeriği; özel nitelikli veri içerebilir** (≤1000 karakter mesaj; cevap veya anı altında) | Bağlamsal sohbet | Sözleşme; md. 6 notu yukarıdaki gibi | Çiftle birlikte; anı silinince cascade | Çiftin aktif üyeleri, yalnız kendi cevabını verdikten sonra |
| `prediction_verdicts` | Tahmin değerlendirmesi (tam / yakın / ıska) | Tahmin oyunları | Sözleşme | Çiftle birlikte | Çiftin aktif üyeleri |
| `activity_skips` | Geçilen öğe + zaman | "Bu soruyu geç" (cevap uydurulmaz) | Sözleşme | Çiftle birlikte | Yalnız kendisi |
| `question_skips` | Çiftin geçtiği / "Bize uygun değil" dediği günün sorusu: soru kimliği, neden (`skip` / `not_for_us`), gün, işlemi yapan kullanıcı | Aynı sorunun o çifte bir daha gelmemesi; içerik ekibine hangi soruların uygun bulunmadığı (yalnız kimlik + neden, cevap yok) | Sözleşme | Çiftle birlikte (cascade); kullanıcı silinince `user_id` null | Kimse doğrudan okuyamaz (RLS açık, politika yok); yalnız `skip_daily_question` / `pick_daily_question` fonksiyonları |
| `saved_items`, `saved_date_ideas` | Kaydedilen açılmış öğe / buluşma fikri | Daha sonra dönmek | Sözleşme | Çiftle birlikte | Çiftin aktif üyeleri |
| `memories` | **Kullanıcı içeriği:** başlık, metin (≤2000), tarih, **elle yazılan yer adı** (GPS değil), kategori | Ortak anı arşivi | Sözleşme; md. 6 notu | Çiftle birlikte; üye anıyı silebilir | Çiftin aktif üyeleri |
| `memory_media` + Storage `couple-media` kovası (özel, herkese açık değil) | **Fotoğraf** (yol `<couple>/<memory>/<rastgele>`; boyut; sıra) | Anı fotoğrafları | Sözleşme | Satır silinince (anı silme, çift silme) tetikleyici dosyayı kuyruğa alır, `media-janitor` siler | Çiftin aktif üyeleri (imzalı URL; dışa aktarmadaki bağlantılar 7 gün geçerli) |
| `important_dates` | Özel günler (doğum günü, yıldönümü, özel) | Hatırlatma ve geri sayım | Sözleşme | Çiftle birlikte | Çiftin aktif üyeleri |
| `media_deletion_queue` | Silinecek dosya yolu, kova, deneme sayısı | Depolamadan kalıcı silme | Sözleşme / hukuki yükümlülük (silme) | Depolama silmeyi onaylayınca satır silinir | Sunucu |

İçerik katalogları (`questions`, `content_packs`, `game_types`, `guides`, `date_ideas`,
`evidence_sources`) kişisel veri içermez.

### 2.3 Bildirim ve cihaz

| Tablo | Veri kategorisi | Amaç | Hukuki dayanak (öneri) | Saklama (uygulanan) | Kim okur |
|---|---|---|---|---|---|
| `device_tokens` | **Cihaz tanımlayıcısı:** FCM/APNs push token, platform (ios/android/web), dil, güncellenme zamanı | Push bildirimi teslimi | Sözleşme (bildirimler kullanıcı ayarıyla kapatılabilir; OS izni ayrı) | Çıkışta `unregister_device` siler; geçersiz token'ları `push-dispatch` temizler; hesap silinince cascade | Kendisi (RLS), Sunucu |
| `notification_prefs` | Bildirim tercihleri ve hatırlatma saati | Kullanıcının seçtiği bildirimleri göndermek | Sözleşme | Hesap silinince cascade | Kendisi |
| `notification_outbox` | Alıcı, **tür** (`kind`), opak referans kimliği, dedupe anahtarı (çift kimliği/gün içerir), `couple_id`, `actor_id` (eylemi yapan partner), zamanlar (`created_at`, `deliver_after`, `expires_at`, `sent_at`, `opened_at`), teslim durumu | Bildirim kuyruğu, tekrar önleme, günlük üst sınır, teslim/açılma ölçümü | Sözleşme; teslim ölçümü için meşru menfaat | Alıcı hesabı silinince cascade; çift/aktör silinince ilgili sütun null. **Zamana bağlı otomatik silme yok** (§6) | Sunucu (istemciye tamamen kapalı) |

Bildirim metni satırda saklanmaz: `push-dispatch` metni yalnız `kind` + partnerin adından üretir;
cihaza giden veri `{kind, ref_id, nid}`'dir. Cevap/mesaj/anı metni bildirim önizlemesine girmez.

### 2.4 Ödeme

| Tablo | Veri kategorisi | Amaç | Hukuki dayanak (öneri) | Saklama (uygulanan) | Kim okur |
|---|---|---|---|---|---|
| `purchases` | Satın alma: platform (app_store / play_store / manual), ürün kimliği, mağaza referansı (Apple originalTransactionId / Google purchase token), durum, otomatik yenileme, bitiş, ortam (production/sandbox), doğrulanma zamanı, `store_payload` (mağaza yanıtı) | Atcha+ hakkını sunucuda doğrulamak; "biriniz alır, ikiniz kullanırsınız" | Sözleşme | Hesap silinince **cascade ile silinir**. Fatura/ödeme kaydını mağaza (Apple/Google) tutar; Atcha'nın ayrıca saklaması gerekip gerekmediği hukukçuya sorulmalı | Sunucu; istemci yalnız `my_entitlement()` özetini görür (mağaza yükü dönmez) |

Kart/ödeme bilgisi Atcha'ya hiç gelmez (mağaza işler). Edge Function logları makbuz/token içermez
(`verify-purchase: logs never contain receipts or tokens` testi).

## 3. `analytics_events` (birinci taraf ürün ölçümü)

| Alan | İçerik |
|---|---|
| Sütunlar | `id`, `user_id` (hesap silinince **cascade**), `couple_id` (çift silinince **null**), `name`, `props`, `created_at` |
| Amaç | Ürün hunisi (kayıt → ilk cevap → davet → eşleşme → ilk ortak açılış), W3C (son 7 günde ≥3 ortak gün), bildirim ve paywall hunileri, deney karşılaştırması |
| Hukuki dayanak (öneri) | Meşru menfaat (hizmetin iyileştirilmesi; metin içermeyen, birinci taraf). Hukukçu, açık rıza gerekip gerekmediğini ve aydınlatma metnindeki ifadeyi onaylamalı |
| Kim okur | İstemciye kapalı (`revoke all … from anon, authenticated`). Yazma yalnız `track()` RPC ile; okuma yalnız Sunucu/Ekip. `analytics.*` görünümleri REST API'ye açık değil |
| Saklama | Hesap silinene kadar. **Zamana bağlı otomatik silme yok** (§6) |
| Sınırlar | Olay adı kapalı listede (CHECK); bilinmeyen ad sessizce düşer. Kullanıcı başına saatte en fazla 300 olay |

**İzinli özellik anahtarları** (`track()` içinde; değer yalnız metin/sayı/mantıksal, en fazla 64
karakter; listede olmayan anahtar atılır):

`game_type`, `pack_id`, `source`, `platform`, `step`, `format`, `product_id`, `count`, `guide_id`,
`presentation`, `category`, `slot`, `question_id`, `channel`, `status`, `trigger`, `variant`,
`widget`, `kind`, `route`, `length_bucket`, `days_bucket`, `experiment`.

Hepsi katalog kimliği, kategori veya kovadır (ör. `length_bucket` mesajın uzunluk aralığıdır, metnin
kendisi değil). **Cevap, mesaj veya anı metni bu tabloda tutulmaz**; ad, e-posta, fotoğraf da
tutulmaz. Sunucunun kendisi yazdığı olaylar (`pair_completed`, `starter_answer_submitted`,
`joint_reveal`, `first_joint_reveal`) yalnız `category` / `days_bucket` taşır.

Not: `props` anahtarları metin taşımaz, ama `question_id` + `couple_id` birlikte "bu çift bu soruyu
cevapladı" bilgisini verir; flörtöz bir sorunun kimliği dolaylı olarak hassas sayılabilir. R4 bu
nedenle olayların `answered=true` düzeyinde tutulmasını önerir; hukukçu değerlendirmesine bırakıldı.

## 4. Hesap silme ve ayrılık — uygulanan davranış

### 4.1 Bağlantıyı kaldırma (`public.leave_couple()`, `20261001000100_core.sql`)

1. Partnere `partner_left` bildirimi kuyruğa alınır.
2. Çift **solo** ise (partner hiç bağlanmamış): solo alan hemen silinir.
3. Çift **aktif** ise: iki üyenin de `left_at` değeri doldurulur → ortak alana erişim **ikisi için de
   hemen** kapanır (RLS); çift `ended` olur, bekleyen davetler iptal edilir. **Veri silinmez.**
4. Aynı iki kişi **30 gün içinde** yeniden bağlanırsa (`accept_invite`) eski ortak alan her şeyiyle geri gelir.
5. 30 gün sonra günlük cron (`atcha-purge-ended-couples`, 03:17) `purge_ended_couples()` ile çifti ve ona
   bağlı her şeyi (cevaplar, mesajlar, tepkiler, anılar, fotoğraf satırları → dosyalar janitor ile,
   özel günler, kayıtlar, deney kolları, davetler) **kalıcı olarak siler**.
6. Atcha+ satın alan kişide kalır: eski çift Premium'u hemen kaybeder, satın alanın yeni çifti kazanır
   (`couple_is_premium` aktif üyelere bakar; `entitlement_test` "premium follows the purchaser").
7. Uygulama ayrılmadan önce "Önce verilerimi indir" seçeneği sunar. **Ayrıldıktan sonra eski ortak alanın
   dışa aktarımı mümkün değildir** (`export_my_data` yalnız mevcut çifte bakar) — §6.

Cron yalnız pg_cron + Vault sırları yapılandırılmış barındırılan projede çalışır (`20261001000900_jobs.sql`);
üretimde zamanlamanın etkin olduğu dashboard'dan doğrulanmalı.

### 4.2 Hesap silme (`public.delete_my_account()`, `20261001000800_account.sql`)

Uygulama içinden, yazılan onay kelimesiyle çalışır (Apple 5.1.1(v) gereği). Sırayla:

1. Partnere `partner_left` bildirimi kuyruğa alınır.
2. Profil fotoğrafı silme kuyruğuna alınır.
3. Kullanıcının üyesi olduğu **bütün çiftler hemen silinir** — aktif ortak alan dahil, 30 günlük
   bekleme yok. Bu, **partnerin de ortak alandaki cevap, mesaj, anı ve fotoğraflarını kaybetmesi**
   demektir (fotoğraflar janitor ile depolamadan silinir). Uygulamadaki onay metni bunu söyler:
   "Hesabın ve ortak alanınız kalıcı olarak silinir … Partnerin alanın kapatıldığını görür."
4. `auth.users` satırı silinir → cascade ile `profiles`, `device_tokens`, `notification_prefs`,
   `notification_outbox` (alıcı olarak), `tone_consents`, `purchases`, `analytics_events`,
   `invite_attempts` ve kullanıcının diğer satırları silinir.
5. Mağaza aboneliği **iptal edilmez**; onay metni kullanıcıya mağaza ayarlarından iptal etmesini söyler.

Partner kendi hesabını korur; bir sonraki açılışta yeni bir solo alan oluşur.

### 4.3 Dışa aktarma (`public.export_my_data()`, son tanım `20261002000800_saved_items.sql`)

Profil, bildirim tercihleri, çift bilgisi (başlangıç/bağlanma tarihi), görülebilir cevaplar (kendi
cevabı + açılmışsa partnerinki), anılar ve fotoğraf yolları (uygulama 7 gün geçerli imzalı bağlantı
üretir), özel günler, kaydedilen fikirler ve öğeler. Kapsam dışı: §6.

## 5. Veri işleyenler / alt işleyenler (gerçek SDK ve servisler)

| Taraf | Ne için | Hangi veri | Not |
|---|---|---|---|
| Supabase (Postgres, Auth, Storage, Edge Functions) ve altyapı sağlayıcısı | Tüm arka uç | §2'deki her şey | Bölge doğrulanmadı; Supabase DPA'sı + KVKK standart sözleşmesi/bildirim gerekliliği hukukçuda (R4) |
| E-posta gönderim sağlayıcısı (özel SMTP) | 6 haneli giriş kodu | E-posta adresi, kod | Üretimde hangi SMTP sağlayıcısının kullanıldığı repoda kayıtlı değil (`docs/production-deploy.md` özel SMTP'yi zorunlu tutuyor) — **belirlenip listeye yazılmalı** |
| Google Firebase Cloud Messaging (`firebase_core`, `firebase_messaging`) | Push teslimi (Android, iOS'ta APNs üzerinden) | Push token, Firebase kurulum kimliği, bildirim yükü (`kind`, opak kimlik, partner adı içeren başlık/metin) | Firebase Analytics/Crashlytics **yok** |
| Apple APNs | iOS push | Cihaz token'ı, bildirim yükü | |
| Apple App Store / Google Play Billing (`in_app_purchase`) | Abonelik | Satın alma kayıtları (mağazada); Atcha'ya yalnız işlem kimliği/token | Ödeme bilgisi Atcha'ya gelmez |
| Apple / Google Sign-In | — | — | Yayın derlemesinde kapalı (`AUTH_APPLE_ENABLED`, Google bayrağı); açılırsa listeye eklenir |

Cihazda yerel tutulan: oturum (`flutter_secure_storage`), küçük tercihler (`shared_preferences`),
çevrimdışı önbellek. `image_picker` ve `flutter_image_compress` yerel çalışır; fotoğraf yüklemeden önce
yeniden kodlanır ve metadatası silinir.

## 6. Açık konular (yayından önce)

1. **Hukukçu onayı** (dış engel): dayanaklar, aydınlatma metni, açık rıza metni (özel nitelikli veri
   ihtimali için ayrı onay), yurt dışı aktarım (standart sözleşme + 5 iş günü içinde bildirim, R4),
   VERBİS yükümlülüğü.
2. **Supabase bölgesi** dashboard'dan teyit edilip bu belgeye yazılmalı.
3. **Zamana bağlı saklama yok:** `analytics_events` ve `notification_outbox` hesap silinene kadar
   birikir. Öneri: `notification_outbox` için 90 gün, `analytics_events` için 13–25 ay (yıllık
   karşılaştırma) sonra silme/anonimleştirme; ileri migration + cron ile (kod işi, bu belgenin kapsamı
   dışında). Süreler hukukçuyla kararlaştırılmalı.
4. **Ayrılık sonrası veri erişimi:** ayrıldıktan sonra eski ortak alanın dışa aktarımı yok; 30 gün sonra
   silinir. R5 "ayrılık sonrası kendi verilerine erişim" önerir. Gizlilik politikasında açıkça
   yazılmalı veya ayrılık sonrası 30 günlük salt dışa aktarma eklenmeli.
5. **Hesap silmenin partnere etkisi:** bir kişinin hesabını silmesi partnerin ortak içeriğini de hemen
   siler. Bu tasarım kararı gizlilik politikasında açıkça anlatılmalı; alternatif (partnerin kendi
   payını dışa aktarabilmesi için süre) ürün kararıdır.
6. **Dışa aktarma kapsamı:** `discussion_messages` (bağlamsal sohbet; dışa aktarma fonksiyonundan sonra eklendi), emoji tepkileri,
   tepki notları ve `purchases` özeti dışa aktarmaya dahil değil → `export_my_data` ileri bir migration
   ile genişletilmeli (veri taşınabilirliği).
7. **UGC uyumu (WS12):** Bildir/Engelle ve moderasyon kuyruğu tabloları henüz yok; eklendiğinde bu
   envantere satır eklenmeli (bildirilen içeriğin kopyası, bildiren, karar, saklama süresi).
8. **Ticari ileti:** pazarlama amaçlı push/e-posta şu an yok. Eklenirse ayrı tercih ve İYS/ETK
   değerlendirmesi gerekir (R4).
9. **Supabase platform logları:** API istek logları IP adresi içerebilir; saklama süresi Supabase planına
   bağlı — doğrulanıp gizlilik politikasına yazılmalı.
