# Derin bağlantılar — Atcha HS 1.0.2

Kaynak kod: `lib/app/deep_links.dart` (davet bağlantısı), `lib/app/router.dart` (`sessionRedirect`, rotalar),
`lib/features/notifications/domain/push_route.dart` (bildirim → ekran),
`lib/features/notifications/presentation/push_coordinator.dart` (dokunulan bildirimi açma),
`android/app/src/main/AndroidManifest.xml`, `ios/Runner/Runner.entitlements`. PROGRESS WS6 / §0.5-4.

## 1. Dışarıdan açılan bağlantılar

Uygulama dışarıdan **yalnız iki tür** bağlantı kabul eder. Bir soruya, anıya, sohbete veya satın almaya
giden herkese açık bir URL **yoktur**; bunlara yalnız uygulama içinden ve bildirimlerden gidilir. Böylece
dışarıda paylaşılan bir bağlantı hiçbir öğe kimliği taşımaz.

| Bağlantı | Nereye | Platform yapılandırması |
|---|---|---|
| `https://atcha.app/i/<kod>` | `/join/<kod>` (partner daveti) | Android: `autoVerify` App Link (`/i/` önekli); iOS: `applinks:atcha.app` |
| `atcha://i/<kod>` | `/join/<kod>` | Android ve iOS özel şema |
| `atcha://auth/callback?code=…` | Giriş dönüşü; `supabase_flutter` kodu tüketir, yönlendirici splash'e döner | Android ve iOS özel şema |

- Kod 4–32 karakter `[A-Za-z0-9-]`; başka host, yol veya bozuk kod reddedilir (`inviteCodeFromUri`).
  Davet kodu kişisel veri taşımaz (8 karakter, belirsiz harfsiz alfabe, 7 gün geçerli, saatte 10 deneme sınırı).
- Firebase Dynamic Links **kullanılmaz** (kapandı). Play Install Referrer ile kurulum sonrası kodun otomatik
  dolması **yapılmadı**: bağlantı uygulama kurulu değilken açılırsa kişi mağazaya gider ve kodu elle girer
  (davet metni kodu her zaman ayrıca içerir).

### Oturuma göre davranış (`sessionRedirect`)

| Durum | Davet bağlantısı açılınca |
|---|---|
| Uygulama kapalı (soğuk başlangıç), oturum yükleniyor | `/join/<kod>` yerinde bekler; katılma ekranı oturumu kendisi bekler |
| Oturum kapalı | Katılma ekranı açılır; kod saklanır (`pendingInviteCodeProvider`), girişten sonra davete dönülür |
| Giriş yapılmış, onboarding bitmemiş | Katılma ekranı açılır (onboarding'e zorlanmaz) |
| Onboarding bitmiş, uygulama açık veya arka planda | `/join/<kod>`; zaten bağlıysa ekran bunu söyler (`already_connected`) |

## 2. Bildirimden açılan ekranlar

Bildirim yükü yalnız `{kind, ref_id, nid}` taşır; metin sunucuda üretilir, cevap/mesaj/anı metni
bildirime girmez. `pushRoute` hedefi seçer:

| `kind` | Hedef |
|---|---|
| `partner_answered`, `reveal_ready`, `partner_reacted`, `question_asked`, `question_answered` | `/answer/<öğe>` (günün sorusu / sorulan soru / açılan cevap) |
| `discussion_message` | `/discussion/<etkinlik>` (bağlamsal sohbet) |
| `memory_added` | `/memories/<anı>` |
| `memory_message` | `/memories/<anı>/discussion` |
| `game_started`, `game_turn`, `game_results` | `/play/session/<etkinlik>` (quiz/oyun sonucu); kimliksizse `/play` |
| `guide_started`, `guide_turn`, `guide_results` | `/guides/session/<etkinlik>` |
| `anniversary`, `milestone` | `/us` (özel günler Biz sekmesinde) |
| `premium_shared` | `/premium?source=push` |
| hatırlatmalar ve bilinmeyen tür | `/today` |

**Yetki:** kimlik UUID değilse hiç kullanılmaz (Bugün açılır). Açılan ekran veriyi sunucudan yeniden ister;
RLS yalnız çiftin aktif üyelerine gösterir, "yok" ile "senin değil" aynı `not_found` hatasını verir
(kimlik yoklaması yok). Eski veya sahte bir bildirim, gösterilmemesi gereken bir şeyi açamaz.

### Uygulama durumlarına göre

| Durum | Davranış | Kanıt |
|---|---|---|
| Uygulama açık (ön planda) | Ön planda sistem bildirimi gösterilmez (uygulamada `onMessage` işleyicisi ve iOS ön plan sunum seçeneği yok, FCM varsayılanı); ekranlar veriyi kendisi yeniler | `push_service.dart` |
| Arka planda (sıcak) | `onMessageOpenedApp` → `open`: sekme hedefleri `go`, diğerleri mevcut ekranın üstüne `push` | `push_route_round4_test.dart` |
| Kapalı (soğuk başlangıç) | `getInitialMessage` → oturum (oturum açmış kullanıcının) yüklenene ve yönlendirici giriş ekranlarından çıkıp Bugün'e varana kadar beklenir, sonra hedef Bugün'ün üstüne açılır; geri tuşu Bugün'e döner | `push_cold_start_test.dart` |
| Oturum kapalı / onboarding bitmemiş | Hiçbir hedef açılmaz (çıkışta cihaz token'ı da silinir) | `push_cold_start_test.dart` "opens nothing…" |

Düzeltme (bu sürüm): önceden soğuk başlangıçta dokunulan bildirim, oturum daha yüklenirken açılıyor;
yönlendirici bunu splash'e çevirdiği için kullanıcı hedef yerine Bugün'e düşüyordu.

## 3. Yayınlanacak dosyalar (sahip — alan adı dış engel, PROGRESS §0.5-4)

Bu klasördeki `.well-known/` içeriği `https://atcha.app/.well-known/` altına **olduğu gibi** konur:

| Dosya | Gereken |
|---|---|
| `.well-known/assetlinks.json` | `Content-Type: application/json`, yönlendirme yok, HTTPS. Parmak izi mevcut yükleme anahtarının (`AA:81:E6:…:69:21`, `apksigner` ile 1.0.2 build 5 APK'sından okundu). **Play App Signing kullanılıyorsa** Play Console > Uygulama bütünlüğü > Uygulama imzalama anahtarı sertifikasının SHA-256'sı da diziye eklenmeli; yoksa Play'den kurulan uygulamada doğrulama başarısız olur. |
| `.well-known/apple-app-site-association` | Uzantısız, `Content-Type: application/json`, yönlendirme yok. `<TEAM_ID>` Apple Developer hesabının Takım Kimliği ile değiştirilmeli (dış engel: Apple hesabı). |

Doğrulama:

```bash
curl -sI https://atcha.app/.well-known/assetlinks.json
```

```bash
adb shell pm verify-app-links --re-verify app.atcha.atcha
```

```bash
adb shell pm get-app-links app.atcha.atcha
```

Beklenen: `atcha.app: verified`. iOS'ta Apple CDN'i dosyayı önbelleğe alır
(`https://app-site-association.cdn-apple.com/a/v1/atcha.app`).

## 4. Testler

| Test | Kapsam |
|---|---|
| `test/app/deep_links_test.dart` | Evrensel bağlantı, özel şema, host'u atılmış konum, başka host/yol/bozuk kod reddi |
| `test/features/notifications/push_route_round4_test.dart` ve diğer `push_route` testleri | Her `kind` → doğru rota, bozuk kimlik → Bugün |
| `test/features/notifications/push_cold_start_test.dart` | Soğuk başlangıçta bekleme, hedefin Bugün'ün üstüne açılması, onboarding bitmemişse açılmaması |
| `test/features/onboarding/joiner_flow_test.dart`, `test/features/couple/join_flow_screen_test.dart` | Davet bağlantısı ile gelen kişinin oturum kapalı / onboarding / bağlı durumları |

**Doğrulanmadı:** gerçek cihazda bildirim teslimi ve dokunma (fiziksel cihaz yok, PROGRESS §0.5-2) ve
`atcha.app` üzerinden App Link / Universal Link doğrulaması (dosyalar henüz yayında değil).
