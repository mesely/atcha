# Ödeme test planı — Atcha+ (1.0.2)

Kaynak: PROGRESS.md WS8; R5 (`docs/research/deep-research-2026-10/5-gelir-modeli-90-gun.txt`)
"Önerilen Atcha fiyat mimarisi", "Paywall yerleşimleri ve Türkçe metin", "Uçtan uca ödeme test planı".
Altyapı değişmez: `in_app_purchase` (istemci) + `verify-purchase` + `store-notifications` Edge
Function'ları; RevenueCat yok (PROGRESS §0.4).

> **Durum:** Sunucu tarafı yaşam döngüsü, sahte mağaza istemcileriyle (fake) Deno testlerinde ve yerel
> Postgres yığınında backend testleriyle sınanıyor. **Gerçek mağaza sandbox'ında hiçbir senaryo henüz
> koşulmadı** — mağaza ürünleri oluşturulmadı ve iOS derlenemiyor (PROGRESS §0.5-1 ve §0.5-3, dış engel).
> Canlı sandbox geçilmeden "ödemeler çalışıyor" denmez (R5 release gate).

---

## 1. Ürünler

| Ürün kimliği | Tür | Fiyat (TR) | Deneme | Mağaza yapılandırması |
|---|---|---|---|---|
| `atcha_plus_monthly` | Otomatik yenilenen abonelik, 1 ay | **₺119,99** | Yok | App Store: abonelik grubu "Atcha+" · Play: abonelik + aylık base plan |
| `atcha_plus_yearly` | Otomatik yenilenen abonelik, 1 yıl | **₺699,99** | **7 gün ücretsiz** (yalnız yeni aboneler) | App Store: aynı grupta, tanıtım teklifi "Ücretsiz deneme 7 gün" · Play: yıllık base plan + "free trial 7 days" teklifi, uygunluk "yeni müşteri" |

- Kodda yalnız kimlikler sabittir; fiyat ve para birimi daima mağazadan gelir (`StoreProduct.price`),
  uygulama fiyat yazmaz.
- "Biriniz alır, ikiniz kullanırsınız": hak satın alana bağlıdır, aktif çiftin iki üyesi de Atcha+ görür
  (`couple_is_premium`). Apple Family Sharing / Google aile kitaplığına **dayanmaz** (R5); App Store'da
  Family Sharing **kapalı** bırakılır.
- Lifetime ve haftalık plan **yok** (PROGRESS §0.4).

### 1.1 Kanonik ürün kimlikleri (tek kaynak)

| Yer | Değer |
|---|---|
| `lib/features/premium/domain/store.dart` (`PremiumProducts`) — uygulamanın mağazadan istediği | `atcha_plus_monthly`, `atcha_plus_yearly` |
| `supabase/functions/_shared/purchases.ts` (`DEFAULT_PRODUCT_IDS`) — sunucunun kabul ettiği | `atcha_plus_monthly`, `atcha_plus_yearly` + eski `atcha_premium_monthly`, `atcha_premium_yearly` |
| `supabase/functions/.env.example` (`ATCHA_PRODUCT_IDS`) | sunucu varsayılanıyla aynı dört kimlik |

- Eski `atcha_premium_*` kimlikleri **yalnız sunucuda, geri uyumluluk için** kabul edilir: 1.0.2'den önce
  bu kimliklerle bir satın alma yapılmışsa geri yükleme ve mağaza bildirimleri doğrulanmaya devam eder.
  Uygulama bu kimlikleri artık satışa sunmaz. Mağazada `atcha_premium_*` hiç oluşturulmadıysa zararsızdır.
- Üretimde `ATCHA_PRODUCT_IDS` secret'ı **tanımlı değil** (9 Ekim 2026), yani kod varsayılanı geçerlidir.
  Secret tanımlanacaksa dört kimliğin tamamı yazılmalı; yalnız `atcha_plus_*` yazmak eski satın almaları
  `unknown_product` ile reddettirir.
- Testler: Deno `purchases_test` "product ids: env list with default", `verify-purchase` "the default list is
  Atcha+ plus the pre-1.0.2 ids, nothing else", "a pre-1.0.2 atcha_premium_* subscription still verifies
  (restore)", "unknown product -> 400 unknown_product".
- Mağaza kimlikleri oluşturulduktan sonra **değiştirilemez**; Play Console / App Store Connect'te tam olarak
  yukarıdaki iki `atcha_plus_*` kimliği açılmalı.

## 2. Asla ücretli olmayacaklar (WS8)

Paywall bunların hiçbirinin önünde durmaz; testlerde her biri ücretsiz hesapla doğrulanır:

davet · eşleşme · ilk ortak açılış · günün sorusu · günün quiz'i + oyunu · bağlamsal sohbet ·
temel anılar · özel günler · temel widget · flörtöz tercih kontrolü (Premium onayı asla atlatmaz) ·
veri dışa aktarma.

Premium: tüm paketler istendiğinde, sınırsız tur, Mini Yolculuklar, gelişmiş içgörüler, widget
temaları, özel gün paketleri.

Paywall kuralları: yalnız **ilk ortak açılıştan sonra** ve içerik niyeti anında (yumuşak). Metin R5'teki
gibi ("Bugünkü bağınız ücretsiz. Hep öyle kalacak." · "Tek üyelik, ikiniz için." · yıllıkta toplam ücret ve
yenileme bilgisi aynı ekranda). Yasak: "İlişkinizi kaybetmeyin", "Partnerinize değer veriyorsanız…",
"Seriniz bitmek üzere…", "Çiftlerin %X'i Premium ile daha mutlu" ve her türlü suçluluk/aciliyet metni.

---

## 3. Test matrisi

Sütunlar: **Sunucu fake** = `supabase/functions/**/*_test.ts` (Deno, sahte Apple/Google istemcileri) ve
`backend_test/test/*.dart` (yerel Postgres) · **İstemci** = `test/` altındaki Flutter testleri ·
**Canlı** = mağaza sandbox'ında elle koşulması gereken adım (§4–5).

Durum: ✅ kapsandı · ◐ kısmen · ✗ test yok · 🔒 yalnız canlı mağazada doğrulanabilir (dış engel).

### 3.1 Mağaza yapılandırması

| # | Senaryo | Sunucu fake | İstemci | Canlı |
|---|---|---|---|---|
| K1 | Ürün kimlikleri, abonelik grubu / base plan, TR fiyatlar, 7 gün deneme, yerelleştirilmiş başlık | `purchases_test`: "product ids: env list with default"; `verify-purchase`: "unknown product -> 400 unknown_product", "wrong bundle or disallowed product -> 400" | `account_test`: "prices come from the store…", "no store: honest message, nothing to buy, no invented price" | 🔒 Gerekli |
| K2 | Mağaza kimlik bilgisi eksik | ✅ "missing store credentials -> 503 store_not_configured, nothing written"; store-notifications "not configured -> 503" | — | — |
| K3 | Abonelik yönetimi bağlantısı ("Aboneliği yönet") | — | ◐ paywall ekran çekimi `premium_screens_test` `active_mine` | 🔒 |

### 3.2 Satın alma yaşam döngüsü

| # | Senaryo | Beklenen | Sunucu fake | İstemci | Canlı |
|---|---|---|---|---|---|
| Y1 | Başarılı satın alma | Doğrulanır, hesaba bağlanır, Google'da acknowledge edilir, hak döner | ✅ apple "signed transaction JWS -> verified, bound, entitlement returned"; google "active purchase -> acknowledged, bound, entitlement" | ✅ "a purchase is verified by the server, then completed; premium is re-read" | 🔒 |
| Y2 | Kullanıcı mağaza sayfasında vazgeçer | Kayıt yok, hata gösterilmez | — (sunucuya gitmez) | ✅ "a cancelled purchase is recorded and closed; pending only reports" | 🔒 |
| Y3 | Bekleyen ödeme (Google ertelenmiş ödeme, Apple "Satın Almak İçin Sor") | Hak verilmez, acknowledge yok; ödeme tamamlanınca bildirimle güncellenir | ✅ google "pending payment -> 409 purchase_pending, nothing written or acked"; durum eşlemesi `SUBSCRIPTION_STATE_PENDING → pending` | ✅ aynı test; ekran `purchase_pending` | 🔒 (Apple Ask to Buy fake'te yok) |
| Y4 | Başarısız ödeme / sunucu reddi | Hak yok, işlem tamamlanmaz (mağaza yeniden teslim eder), açıklama gösterilir | ✅ "store outage -> 502, nothing granted"; "forged receipt JWS (wrong root) -> 400"; google "unknown/expired token (404/410) -> 400" | ✅ "a purchase the server refuses is never completed and never grants premium"; "a server refusal after purchase is explained" | 🔒 (Play "reddedilen kart" test aracı) |
| Y5 | Çift dokunma | Tek satın alma, tek satır | ✅ google "the same token sent twice by its owner is one purchase"; `unique (platform, store_ref)` + `purchases_test` "bindPurchase: losing an insert race re-applies the ownership rule" | ◐ ekran `purchase_in_progress` var; çift dokunma testi yok | 🔒 |
| Y6 | Geri arama sırasında ağ kopması / uygulama kapatılıp açılır | Bitmemiş işlem açılışta yeniden gelir, doğrulanır, sonra tamamlanır | ◐ doğrulama idempotent (aynı `store_ref`) | ◐ "never completed" kuralı; açılışta yeniden teslim testi yok | 🔒 Gerekli |
| Y7 | Yenileme | Bitiş tarihi ilerler, bildirim gitmez (`premium_shared` yalnız ilk aktivasyonda) | ✅ apple "DID_RENEW re-fetches state and updates the purchase"; google "valid OIDC + SUBSCRIPTION_RENEWED updates the purchase" | — | 🔒 (sandbox hızlandırılmış yenileme) |
| Y8 | Dönem sonunda iptal (otomatik yenileme kapalı) | `cancelled`; bitişe kadar Atcha+ sürer | ✅ apple "auto-renew off -> cancelled (still premium until expiry)"; durum tablosu Apple/Google `cancelled`; backend "cancelled stays premium until expiry" | — | 🔒 |
| Y9 | Ödeme yeniden deneme / ek süre (grace) | `grace` ek süre bitişine kadar erişim; `billing_retry` | ✅ `status_mapping_test` (Apple 3/4, Google IN_GRACE_PERIOD / ON_HOLD); store-notifications "EXPIRED, GRACE_PERIOD states" | — | 🔒 (Play Console'da grace/hesap askısı açık olmalı) |
| Y10 | Süre dolması | `expired`, erişim kapanır | ✅ durum tablosu; backend "expired purchase → not premium" | — | 🔒 |
| Y11 | İade / iptal (revoke) | `refunded` / `revoked`, erişim hemen kapanır | ✅ apple "REFUND -> refunded (from authoritative revocationDate)"; google "SUBSCRIPTION_REVOKED -> revoked; voided purchase -> refunded"; backend "refunded / revoked purchases are not premium" | — | 🔒 |
| Y12 | Geri yükleme | Aynı doğrulama yolu; bulunamazsa dürüst mesaj | ✅ verify-purchase aynı uç | ✅ "restored purchases go through the same verification"; ekran `restore_nothing_found` | 🔒 |
| Y13 | Plan değişimi (aylık → yıllık) | Tek aktif hak; Google'da eski token emekliye ayrılır | ✅ google "upgrade retires the linked token of the same user"; `applyStoreUpdate` "links Google upgrades" | — | 🔒 (Apple aynı grupta `originalTransactionId` korunur — canlıda doğrula) |
| Y14 | 7 gün deneme: başlangıç, denemede iptal, denemeden ücretliye geçiş | Deneme `active` sayılır; denemede iptal → `cancelled`, deneme sonuna kadar erişim; geçişte ücret | ✗ deneme fake'te ayrıca modellenmedi (durum eşlemesi `active` üzerinden) | ✗ `trial_started` olayı tanımlı, yazımı test edilmedi | 🔒 Gerekli |
| Y15 | Mağaza kesintisi | 5xx; Apple/Pub/Sub yeniden dener; hiçbir şey verilmez | ✅ store-notifications "store outage -> 503 so Apple retries"; verify-purchase "store outage -> 502" | — | — |

### 3.3 Çifte özgü senaryolar

| # | Senaryo | Beklenen | Sunucu fake | Canlı |
|---|---|---|---|---|
| Ç1 | A alır, B kullanır | B `is_premium` + `purchased_by_partner`; B'ye "{Ad} Atcha+'ı ikiniz için açtı" bildirimi (bir kez) | ✅ backend "purchase by A → B sees is_premium + purchased_by_partner; premium rows readable"; bildirim tetikleyicisi `on_purchase_activated` için ayrı test yok (◐) | 🔒 |
| Ç2 | B uygulamayı silip yeniden kurar | Hak sunucuda; girişten sonra hemen görünür | ◐ sunucu otoriter (`my_entitlement`), özel test yok | 🔒 |
| Ç3 | A cihaz değiştirir, aynı Atcha hesabıyla geri yükler | Hak korunur | ✅ geri yükleme yolu (Y12) | 🔒 |
| Ç4 | A'nın mağaza hesabı başka bir Atcha hesabında kullanılır | 409 `receipt_in_use`; ikinci hesap hak almaz, Google acknowledge etmez | ✅ apple "receipt already bound to another account -> 409"; google "token bound to another user -> 409 and not acknowledged for them"; `purchases_test` "first caller owns the receipt" | 🔒 |
| Ç5 | Çapraz platform (A iOS'ta alır, B Android'de kullanır ve tersi) | Hak platformdan bağımsız | ◐ `couple_is_premium` platforma bakmaz; iki platformlu test yok | 🔒 (iOS derlemesi dış engel) |
| Ç6 | Çift ayrılır | Satın alan tutar; diğeri hemen ücretsize iner; kimsenin verisi ayrılık anında silinmez | ✅ backend "premium follows the purchaser: leaving removes premium from the old couple". Not: ortak alan 30 gün sonra silinir (`purge_ended_couples`, bkz. `kvkk-veri-envanteri.md` §4) | 🔒 |
| Ç7 | Satın alan yeni partnerle yeni çift kurar | Kalan süre yeni çifte geçer | ✅ backend `entitlement_test` "the purchaser carries Atcha+ into a new couple; an expired one carries nothing" | 🔒 |
| Ç8 | Abonelik bitmişken eşleşme değişir | Hiçbir çift Atcha+ almaz | ✅ aynı test (süresi dolmuş satın alma) | 🔒 |
| Ç9 | Satın alan hesabını siler | `purchases` cascade ile silinir, partner ücretsize iner; mağaza aboneliği sürer — kullanıcıya iptal etmesi söylenir | ◐ silme testleri var (`lifecycle_test`), Premium'a özgü değil | 🔒 |
| Ç10 | Webhook istemciden önce gelir | Bilinmeyen abonelik onaylanır (2xx), yazılmaz; istemci doğrulaması geldiğinde bağlanır | ✅ store-notifications "TEST, other bundle and unknown subscriptions are acknowledged" | 🔒 |
| Ç11 | Webhook geç gelir / eski webhook | Durum her seferinde mağaza API'sinden yeniden çekilir; eski bildirim yeni durumu ezemez | ◐ tasarım gereği (`store-notifications/handler.ts` başlığı; "DID_RENEW re-fetches state"); açık "eski bildirim" testi yok | 🔒 |
| Ç12 | Tekrarlanan webhook / tekrarlanan doğrulama | Çift hak yok (idempotent) | ◐ doğrulama tarafı ✅ ("the same token sent twice…"); webhook tarafı `unique (platform, store_ref)` + yeniden çekme ile tasarımda, ayrı tekrar-webhook testi yok | 🔒 |

### 3.4 Güvenlik

| # | Senaryo | Sunucu fake |
|---|---|---|
| G1 | İstemci `purchases`'a yazamaz / "premium" bayrağı yok | ✅ backend "clients cannot write purchases (entitlement spoofing)" |
| G2 | Başka çiftin Premium'u sızmaz | ✅ `adversarial_test` "A's premium does not leak" |
| G3 | Sahte Apple imzası / sahte Google OIDC | ✅ "forged signedPayload -> 401"; "missing / invalid / wrong-audience OIDC token -> 401"; `x5c_test`, `jwt_test`, `google_oidc_test` |
| G4 | Yanlış bundle / paket / ürün | ✅ apple "wrong bundle or disallowed product -> 400"; google "other package … acked" (yazılmaz) |
| G5 | Loglarda makbuz/token yok | ✅ "logs never contain receipts or tokens" |
| G6 | Sandbox satın alma üretimde | ✅ "production 404 falls back to sandbox"; "sandbox disabled -> … invalid"; google "test purchase stored as sandbox". Not: `environment='sandbox'` satırları da hak verir (App Review sandbox'ta satın alır); bu bilinçli — `APPLE_ALLOW_SANDBOX` |

### 3.5 Paywall ve metin

| # | Senaryo | Durum |
|---|---|---|
| P1 | İlk ortak açılıştan önce paywall yok | ◐ `paywall_placement_test` "every way into the paywall is an explicit intent": paywall yalnız açık bir niyetten (kilitli paket/rehber/fikir, oyun sınırı, Ayarlar/Biz) açılır; onboarding ve Bugün'de çağrı yok. İlk ortak açılış koşulu ayrıca kodlanmadı |
| P2 | §2'deki ücretsiz özelliklerin hiçbiri paywall'a takılmaz | ◐ mevcut testler tek tek; toplu kontrol yok |
| P3 | Fiyat ve yenileme sıklığı seçili planda görünür (360 px, 2× yazı) | ✅ "selected price and recurrence stay visible at 360px and 2× text" |
| P4 | Yıllıkta toplam ücret + deneme sonrası ücret + iptal yolu aynı ekranda | ✅ `account_test`: seçili planın altında "Toplam … yılda bir kez. Bugün başlarsan {tarih} tarihinde yenilenir; deneme süresi varsa ilk ödeme deneme bitince alınır."; "Hep ücretsiz kalanlar" listesi; iptal yolu `premiumTerms` |
| P5 | Yasak metin denetimi | ✅ `paywall_placement_test` "paywall copy has no guilt, urgency or science claims (report 5)" (tr + en, premium*/paywall* anahtarları) |

**Özet:** Sunucu tarafında Y1–Y5, Y7–Y13, Y15, Ç1 (hak), Ç4, Ç6–Ç8, Ç10, G1–G6 fake'lerle kapsandı;
P3–P5 istemci testleriyle. Y14 (deneme) için test yok, P1 kısmen. **Canlı mağaza sandbox'ında hiçbir senaryo
koşulmadı** (🔒 olanların tamamı dış engel).

### 3.6 Yayın kapıları (R5, Atcha mühendislik hedefleri)

| Metrik | Kapı |
|---|---|
| Mağaza satın alma başarısı (kullanıcı iptali hariç) | ≥ %98 |
| Ödeme → hak yayılımı | P95 < 30 sn |
| Geri yükleme başarısı | Test vakalarının %100'ü |
| Tekrarlanan webhook idempotentliği | %100 |
| İptal/süre sonu sonrası erişim doğruluğu | Test vakalarının %100'ü |
| Çapraz platform partner hakkı | Test matrisinin %100'ü |
| Yakalanmamış satın alma durumu istisnası | 0 |

---

## 4. Canlı sandbox protokolü — Google Play

**Ön koşullar (sahip):**
1. Play Console'da uygulama `app.atcha.atcha`; hesap türü kontrol edildi (kişisel hesapsa 12 test
   kullanıcısı × 14 gün kapalı test şartı, R4).
2. Abonelikler: `atcha_plus_monthly` (₺119,99, aylık base plan) ve `atcha_plus_yearly` (₺699,99, yıllık
   base plan + 7 günlük ücretsiz deneme teklifi, yeni müşteriler). Ek süre (grace) ve hesap askısı açık.
3. Ayarlar > Lisans testi: iki test Google hesabı (A ve B) eklendi ("RESPOND_NORMALLY").
4. RTDN: Pub/Sub konusu + **push** aboneliği → `https://<proje>.supabase.co/functions/v1/store-notifications`,
   kimlik doğrulama açık; audience değeri `GOOGLE_PUBSUB_AUDIENCE` secret'ıyla birebir aynı. Play
   Console'da konu bağlandı ve "Test bildirimi gönder" ile 2xx görüldü.
5. Servis hesabı Play Console'da "Finansal verileri görüntüle" + "Siparişleri ve abonelikleri yönet"
   yetkili; JSON'u yalnız `GOOGLE_SERVICE_ACCOUNT_JSON` Edge secret'ında (repoya asla yazılmaz).
6. Üretim Edge secret'ları: `GOOGLE_PACKAGE_NAME=app.atcha.atcha`; `ATCHA_PRODUCT_IDS` tanımsız
   bırakılır (kod varsayılanı, §1.1). 1.0.2 (build 6 veya üstü) imzalı derleme **dahili test**
   kanalına yüklendi; A ve B bu kanala katıldı ve uygulamayı Play'den kurdu (yan yükleme ile faturalama
   çalışmaz).

**Adımlar** (her adımda: uygulama ekranı, `select status, expires_at, environment, auto_renewing from
purchases where user_id = '<A>'` sorgusu, Edge Function logu — log makbuz içermez):

| Adım | Eylem | Beklenen |
|---|---|---|
| 1 | A ve B'yi eşleştir, ilk ortak açılışı yap | Bu ana kadar paywall görünmez (P1) |
| 2 | A paywall'da fiyatları görür | ₺119,99 ve ₺699,99 mağazadan gelir; yıllıkta 7 gün deneme ve sonrasındaki ücret yazar |
| 3 | A yıllığı başlatır (test kartı "her zaman onaylanır") | Satır `active`, `environment='sandbox'`, deneme; A ve B Atcha+; B'ye bir kez "premium_shared" bildirimi |
| 4 | Satın alma ekranında vazgeç (Y2) | Satır yok, hata yok |
| 5 | Test kartı "her zaman reddedilir" (Y4) | Satır yok, açıklayıcı mesaj |
| 6 | Ertelenmiş ödeme ("yavaş test kartı", Y3) | 409 `purchase_pending`, hak yok; onay gelince RTDN ile `active` |
| 7 | Satın alma sırasında uçak modu, sonra uygulamayı kapat/aç (Y6) | Açılışta işlem yeniden gelir, doğrulanır, sonra tamamlanır; tek satır |
| 8 | Hızlandırılmış yenilemeleri bekle (lisans testinde dönemler dakikalarla ölçülür) (Y7) | RTDN → `expires_at` ilerler, ek bildirim yok |
| 9 | Play Store > Abonelikler'den iptal (Y8) | `cancelled`, bitişe kadar Atcha+ sürer, sonra `expired` |
| 10 | Yeniden abone ol, ödeme yöntemini başarısız yap → grace / hesap askısı (Y9) | `grace` → `billing_retry` → `expired` |
| 11 | Play Console > Siparişler'den iade + iptal (Y11) | `revoked` / `refunded`, erişim hemen kapanır |
| 12 | Uygulamayı sil-kur, B ile giriş (Ç2); A ile "Geri yükle" (Y12) | B'de hak görünür; geri yükleme aynı satırı doğrular |
| 13 | Aylıktan yıllığa geçiş (Y13) | Eski token emekliye, tek aktif hak |
| 14 | B'nin cihazında A'nın Google hesabıyla, B'nin Atcha hesabında geri yükleme (Ç4) | 409 `receipt_in_use`, B hak almaz |
| 15 | A bağlantıyı kaldırır (Ç6), sonra yeni test hesabı C ile eşleşir (Ç7) | B ücretsize iner; A+C Atcha+ |
| 16 | A hesabını siler (Ç9) | `purchases` satırı silinir; C ücretsize iner; Play aboneliği sürer (uyarı metni görünür) |

Sonuçlar `docs/release-1.0.2/evidence/billing-sandbox-play.json` olarak kaydedilir (adım, beklenen,
gözlenen, zaman, ekran görüntüsü yolu; makbuz/token **yazılmaz**).

## 5. Canlı sandbox protokolü — App Store

**Ön koşullar (sahip):** Xcode lisansı + Apple Developer hesabı (dış engel); App Store Connect'te
`app.atcha.atcha`; abonelik grubu "Atcha+" içinde iki ürün, TR fiyatları, yıllıkta 7 günlük ücretsiz
deneme tanıtım teklifi; Family Sharing kapalı; Ücretli Uygulamalar Sözleşmesi aktif. App Store Server
Notifications **V2** URL'si (üretim + sandbox) → `.../functions/v1/store-notifications`. In-App Purchase
anahtarı (Issuer ID, Key ID, `.p8`) yalnız Edge secret'larında (`APPLE_ISSUER_ID`, `APPLE_KEY_ID`,
`APPLE_PRIVATE_KEY`, `APPLE_BUNDLE_ID=app.atcha.atcha`, `APPLE_ALLOW_SANDBOX=true`). Kullanıcılar ve
Erişim > Sandbox'ta iki **Sandbox Apple hesabı** (TR mağaza bölgesi). TestFlight dahili test derlemesi.

| Adım | Eylem | Beklenen |
|---|---|---|
| 1 | Cihazda Ayarlar > App Store > Sandbox Hesabı: A'nın sandbox hesabı | — |
| 2 | Eşleş, ilk ortak açılış, paywall | P1; fiyatlar mağazadan |
| 3 | Yıllık + deneme | `verify-purchase` üretimde 404 → sandbox'a düşer, satır `environment='sandbox'`; A ve B Atcha+ |
| 4 | "Satın Almak İçin Sor" (sandbox'ta etkinleştirilebiliyorsa) (Y3) | Bekleyen, hak yok |
| 5 | Sandbox'ta yenileme hızı (Ayarlar > Sandbox hesabı > yenileme oranı) ile yenileme (Y7) | `DID_RENEW` → bitiş ilerler |
| 6 | Sandbox hesabı ayarlarından aboneliği iptal (Y8) | `DID_CHANGE_RENEWAL_STATUS` → `cancelled` |
| 7 | Faturalama sorunu / grace simülasyonu (App Store Connect sandbox araçları) (Y9) | `billing_retry` / `grace` |
| 8 | Sandbox'ta iade talebi / StoreKit test iadesi (Y11) | `REFUND` → `refunded` |
| 9 | Uygulamayı sil-kur → "Geri yükle" (Y12) | Aynı `originalTransactionId`, tek satır |
| 10 | Aynı grupta aylık ↔ yıllık (Y13) | Tek satır, ürün güncellenir |
| 11 | B Android'de (Play adımlarındaki B) aynı çiftte (Ç5) | B Atcha+ görür; tersi: Android'de alınan hakkı iOS'taki partner görür |
| 12 | Ç4, Ç6, Ç7, Ç9 | Play protokolüyle aynı beklentiler |

Sonuçlar `docs/release-1.0.2/evidence/billing-sandbox-appstore.json`.

**Dikkat:** App Review satın almaları sandbox'ta yapar ve üretim sunucusuna gelir; bu yüzden
`APPLE_ALLOW_SANDBOX=true` kalır ve inceleme notlarında "biriniz alır, ikiniz kullanırsınız" modeli
açıkça anlatılır (`store/review-notes.md`).

## 6. Üretimde son kontrol (küçük kontrollü kohort)

Sandbox geçtikten sonra (R5): gerçek ürün kimliğiyle ekip içinden 1–2 gerçek satın alma → hak →
partner hakkı → iptal → iade. Bu adım yapılmadan paywall mağaza ekran görüntülerinde öne çıkarılmaz (R4).
