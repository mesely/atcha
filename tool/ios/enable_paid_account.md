# iPhone: gerçek bildirim ve widget'ı açmak (ücretli Apple Developer hesabı)

iPhone uzaktan bildirimi ve ana ekran widget'ı kodda **hazır**; ücretsiz
(Personal Team) hesapla yapılan USB derlemesi bunları kapalı tutar (yalnız
yerel günlük hatırlatma çalışır). Hesap alındığında aşağıdaki bağlama
adımları ve iki derleme bayrağı kalır; uygulama kodu değişmez.

1.0.7 notları: widget'ın metinleri uygulamanın seçili dilinde `labels`
anahtarıyla App Group'a yazılır (7 dil, `widgetLabels`); Crashlytics iPhone'da
ücretli hesap gerektirmez ve iOS Firebase uygulamasıyla zaten çalışır.

## Neler hazır

- **Bildirim:** `IOS_REMOTE_PUSH=true` derlemesinde uygulama iOS'ta FCM token'ı alır ve `push_tokens`'a `ios`
  olarak yazar (`lib/features/notifications/data/push_service.dart`).
  Sunucudaki `push-dispatch` iOS'a APNs alanlarıyla gönderir
  (`supabase/functions/_shared/fcm.ts`: `apns-priority`, `thread-id`,
  `apns-collapse-id`). En önemli bildirim "Partnerin cevapladı, sıra sende".
- **Widget (1.0.7, 29+):** `ios/AtchaWidget/` tek paket, üç widget; Android'le
  aynı yüzler (uygulama çizer, App Group'a PNG yazar, aynı anahtarlar):
  *Bugün* (orta; cevaplanmamış soru/quiz/oyun, 20 dakikada bir sıradaki),
  *Bu hafta biz* (küçük `week_square`, orta `week_strip`, büyük `week_face`),
  *Anılar* (küçük fotoğraf, orta fotoğraf + başlık + yer + gün; 5 dakikada bir).
  Resim yoksa metin görünümü. `swiftc -parse-as-library -typecheck` ile iOS 17
  SDK'da denetlendi; hedef eklenince ayrıca kod değişikliği gerekmez.
- **Dart:** `IOS_WIDGET_ENABLED=true` derlemesinde uygulama veriyi App Group'a
  (`group.app.atcha.atcha`) yazar ve widget'ı yeniler.

## Bağlama adımları (bir kez)

1. **Apple Developer** (developer.apple.com): App ID `app.atcha.atcha` için
   *Push Notifications* ve *App Groups* yeteneklerini aç; App Group
   `group.app.atcha.atcha` oluştur. Widget için `app.atcha.atcha.AtchaWidget`
   App ID'sine de aynı App Group'u ekle.
2. **APNs anahtarı:** Keys → yeni anahtar (*Apple Push Notifications service*).
   `.p8` dosyasını Firebase Console → Project settings → Cloud Messaging →
   *Apple app configuration* bölümüne yükle (Key ID + Team ID).
3. **Xcode projesi:** `ruby tool/ios/add_widget_target.rb <TEAM_ID>`
   (widget hedefini ekler, Runner'ı push + App Group yetkilerine geçirir).
4. **Derleme ayarları:**
   - `tool/.stack/ios-client-defines.json` içinde `"PUSH_ENABLED": "true"`,
     `"IOS_REMOTE_PUSH": "true"` (FCM/APNs'e geçer; yoksa yalnız yerel
     hatırlatma) ve `"IOS_WIDGET_ENABLED": "true"`.
   - USB xcconfig'teki boş `CODE_SIGN_ENTITLEMENTS` satırını kaldır (Runner
     artık `Runner/RunnerPaid.entitlements` kullanır).
5. `flutter build ios --config-only --release --dart-define-from-file=tool/.stack/ios-client-defines.json`
   ve ardından her zamanki `xcodebuild` + `devicectl` kurulumu.

## Doğrulama

- Ayarlar → Bildirimler'de izin ver; partner bir soruyu cevaplayınca
  "Partnerin cevapladı, sıra sende" gelmeli.
- Ana ekranda widget ekle: "Atcha HS". Bugün'de bir şey cevaplayınca sıra
  işaretleri değişmeli; Size göre → Ana ekran widget'ı'ndan "Gün sayımız"
  seçince orta boy widget gün sayısını gösterir.
