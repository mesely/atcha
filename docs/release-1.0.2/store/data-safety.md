# Google Play Veri Güvenliği + App Store Uygulama Gizliliği yanıtları

Dayanak: gerçek SDK listesi (`pubspec.yaml`, 1.0.2+5) ve veri envanteri
(`../kvkk-veri-envanteri.md`). Yanıtlar uygulamanın bugünkü davranışını anlatır; özellik değişirse
(ör. Bildir/Engelle, widget, yeni SDK) bu dosya ve mağaza formları birlikte güncellenir. Son karar
gizlilik politikasıyla ve KVKK hukukçusunun görüşüyle tutarlı olmalı.

## 0. SDK ve servis envanteri (veri toplayan / dışarı gönderenler)

| Paket | Ne yapar | Dışarı giden veri |
|---|---|---|
| `supabase_flutter` | Giriş, veritabanı, depolama, Edge Functions (Atcha'nın kendi arka ucu) | Hesap ve kullanıcı içeriği → Atcha'nın Supabase projesi |
| `firebase_core`, `firebase_messaging` | Push bildirimi (FCM; iOS'ta APNs üzerinden) | Push token, Firebase kurulum kimliği → Google |
| `in_app_purchase` | App Store / Google Play abonelik | Satın alma işlemi mağaza üzerinden; Atcha sunucusuna yalnız işlem kimliği / token |
| `image_picker`, `flutter_image_compress` | Fotoğraf seçme ve yüklemeden önce yeniden kodlama (metadata/konum silinir) | Yerel; sonuç Supabase Storage'a |
| `share_plus`, `url_launcher` | Davet/dışa aktarma paylaşımı, bağlantı açma | Kullanıcının seçtiği uygulamaya kullanıcı eylemiyle |
| `app_links` | Davet bağlantısı (`https://atcha.app/i/<kod>`) | Yok |
| `flutter_timezone` | Çiftin saat dilimi (günün sorusunun yerel güne göre seçilmesi) | IANA saat dilimi adı → Supabase (konum değildir) |
| `connectivity_plus`, `shared_preferences`, `flutter_secure_storage`, `path_provider` | Ağ durumu, yerel tercih, oturum saklama | Yok |
| Tasarım paketleri (`animations`, `confetti`, `flutter_animate`, `flutter_svg`, `forui_phosphor`, `lottie`, `photo_view`, `smooth_page_indicator`) | Arayüz | Yok |

**Yok:** reklam SDK'sı, reklam kimliği (AAID/IDFA), Firebase Analytics, Crashlytics, Sentry, PostHog
veya başka bir üçüncü taraf analitik/izleme SDK'sı. Ürün ölçümü birinci taraftır
(`analytics_events`, yalnız Atcha'nın veritabanında, metin içermez). Konum izni istenmez.

Android izinleri (yayın APK'sı, `aapt2 dump badging`): `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`,
`POST_NOTIFICATIONS`, `com.android.vending.BILLING`, `com.google.android.c2dm.permission.RECEIVE`
(+ uygulamaya özel dinamik alıcı izni).

---

## 1. Google Play — Veri güvenliği formu

### 1.1 Genel sorular

| Soru | Yanıt |
|---|---|
| Uygulamanız gerekli kullanıcı veri türlerinden herhangi birini topluyor veya paylaşıyor mu? | **Evet** |
| Toplanan tüm kullanıcı verileri aktarım sırasında şifreleniyor mu? | **Evet** (HTTPS/TLS; Supabase ve FCM) |
| Kullanıcıların verilerinin silinmesini istemesi için bir yol sağlıyor musunuz? | **Evet** — uygulama içinde Ayarlar > "Hesabımı sil"; ayrıca web bağlantısı `https://atcha.app/<hesap-silme-sayfası>` (Play zorunlu kılar; **yayınlanmalı**) |
| Veri "paylaşımı" (üçüncü tarafa aktarım) | **Hayır** — Supabase, Google FCM, Apple/Google mağazaları hizmet sağlayıcı (veri işleyen) olarak çalışır; Play tanımına göre bu paylaşım sayılmaz |
| Bağımsız güvenlik incelemesi | Hayır |
| Aile politikası / çocuklara yönelik | Hayır (hedef kitle 18+, bkz. `age-rating.md`) |

### 1.2 Toplanan veri türleri

| Play kategorisi → tür | Toplanıyor | Zorunlu / isteğe bağlı | Amaç (Play) | Atcha'daki karşılığı |
|---|---|---|---|---|
| Kişisel bilgiler → **Ad** | Evet | Zorunlu | Uygulama işlevi, Hesap yönetimi | Görünen ad (`profiles.display_name`) |
| Kişisel bilgiler → **E-posta adresi** | Evet | Zorunlu | Hesap yönetimi, Uygulama işlevi | Giriş kodu (`auth.users`) |
| Kişisel bilgiler → **Kullanıcı kimlikleri** | Evet | Zorunlu | Uygulama işlevi, Analiz, Hesap yönetimi, Dolandırıcılık önleme/güvenlik | Hesap UUID'si; davet denemesi sınırı |
| Kişisel bilgiler → Diğer bilgiler | Evet | İsteğe bağlı | Uygulama işlevi | İlişki başlangıç tarihi, özel günler (doğum günü vb.) |
| Finansal bilgiler → **Satın alma geçmişi** | Evet | İsteğe bağlı | Uygulama işlevi | `purchases` (ürün, durum, bitiş; kart bilgisi yok) |
| Fotoğraflar ve videolar → **Fotoğraflar** | Evet | İsteğe bağlı | Uygulama işlevi | Anı fotoğrafları, profil fotoğrafı |
| Mesajlar → **Diğer uygulama içi mesajlar** | Evet | İsteğe bağlı | Uygulama işlevi | Partnerler arası bağlamsal sohbet, tepki notları |
| Uygulama etkinliği → **Uygulama etkileşimleri** | Evet | Zorunlu | Analiz, Uygulama işlevi | `analytics_events` (olay adı + kimlik/kova; metin yok) |
| Uygulama etkinliği → **Kullanıcı tarafından oluşturulan diğer içerikler** | Evet | Zorunlu (çekirdek özellik) | Uygulama işlevi | Soru cevapları, anı metinleri, "Kendi sorunu sor" metni |
| Cihaz veya diğer kimlikler | Evet | İsteğe bağlı (bildirim izni) | Uygulama işlevi | FCM push token, Firebase kurulum kimliği |
| Konum (yaklaşık/kesin) | **Hayır** | — | — | Saat dilimi adı konum değildir; anıdaki yer adı kullanıcının yazdığı metindir (yukarıda "diğer içerik") |
| Uygulama bilgileri ve performans (kilitlenme, teşhis) | **Hayır** | — | — | Crash/teşhis SDK'sı yok |
| Sağlık, cinsel yönelim, din vb. hassas kişisel bilgiler | **Amaçlı olarak toplanmaz** | — | — | Kullanıcı serbest metin cevabında yazabilir; ayrı alan yok (`../kvkk-veri-envanteri.md` §0) |
| Web tarama geçmişi, kişiler, takvim, dosyalar, sesli kayıt | Hayır | — | — | — |

Hiçbir veri "geçici işleme" olarak işaretlenmez (sunucuda saklanır). Hiçbiri reklam veya pazarlama
amacıyla kullanılmaz.

---

## 2. App Store — Uygulama Gizliliği ("Gizlilik Besin Etiketi")

**İzleme (tracking):** **Hayır.** Veri başka şirketlerin uygulama/web siteleriyle birleştirilmez, reklam
için kullanılmaz, veri aracısıyla paylaşılmaz. App Tracking Transparency istemi gerekmez.

**Kullanıcıya bağlı toplanan veriler** (hepsi "Data Linked to You", hiçbiri "Used to Track You"):

| Apple kategorisi → tür | Amaç (Apple) | Not |
|---|---|---|
| Contact Info → **Name** | App Functionality | Görünen ad |
| Contact Info → **Email Address** | App Functionality | Giriş kodu |
| User Content → **Photos or Videos** | App Functionality | Anı ve profil fotoğrafları |
| User Content → **Other User Content** | App Functionality | Cevaplar, partnerler arası mesajlar, anı metinleri, özel günler |
| Identifiers → **User ID** | App Functionality, Analytics | Hesap UUID'si |
| Identifiers → **Device ID** | App Functionality | Push token / Firebase kurulum kimliği (reklam kimliği değil) |
| Purchases → **Purchase History** | App Functionality | Abonelik durumu |
| Usage Data → **Product Interaction** | Analytics, App Functionality | Birinci taraf `analytics_events` |

**Toplanmayanlar:** Health & Fitness, Financial Info (kart/ödeme bilgisi mağazada kalır), Location,
Sensitive Info (amaçlı toplanmaz; bkz. Play notu), Contacts, Browsing/Search History, Diagnostics
(crash/performans SDK'sı yok), Other Data.

Notlar:
- Partnerler arası mesajlar Apple'ın "Emails or Text Messages" türü yerine **"Other User Content"**
  altında beyan edildi (e-posta/SMS değil, uygulama içi çift sohbeti). Hukukçu/inceleme aksini isterse
  ikisi birlikte işaretlenebilir; fazladan beyan, eksik beyandan güvenlidir.
- Gizlilik politikası URL'si: `https://atcha.app/privacy` (veri toplama, üçüncü taraflar, saklama/silme
  ve onayın geri alınması anlatılmalı — Apple; içerik `../kvkk-veri-envanteri.md` ile tutarlı olmalı).
- Hesap silme uygulama içinde var (Apple 5.1.1(v)).

## 3. Değişince güncellenecekler

- Apple/Google ile giriş açılırsa: sağlayıcı kimliği → "User ID" / "Kullanıcı kimlikleri" amacı değişmez;
  gizlilik politikasına sağlayıcı eklenir.
- Ana ekran widget'ı (WS5): yeni veri toplamaz (cihazda durum gösterir); yine de yayın öncesi kontrol.
- Bildir/Engelle (WS12): bildirilen içeriğin kopyası saklanacaksa "Other User Content" amacına
  "App Functionality" + Play'de "Dolandırıcılık önleme, güvenlik ve uyumluluk" eklenir.
- Herhangi bir crash/analitik SDK'sı eklenirse: iki form ve KVKK envanteri aynı gün güncellenir.
