# İnceleme notları (App Review / Google Play "Uygulama erişimi")

Kaynak: R4 "App Store yayın yolu" ("App Review'a tek kullanıcı hesabı bırakmak gereksiz risk") ve
"En olası teknik/policy red flags"; PROGRESS WS12.

> Bu dosyada **gerçek e-posta, şifre veya kod yoktur**. `<demo-a-email>`, `<demo-b-email>` ve benzeri yer
> tutucular yalnız App Store Connect / Play Console'un ilgili alanına, gönderim anında yazılır.

## 1. Neden iki hesap

Atcha HS iki kişiliktir: günün sorusunun cevapları **ancak iki partner de cevapladığında** açılır; sohbet,
açılmış cevabın altında başlar. Tek hesapla inceleyici çekirdek akışı göremez. Bu yüzden **önceden
eşleştirilmiş iki demo hesap (A + B)** verilir.

## 2. Açık konu — giriş yöntemi (yayın engeli, karar gerekli)

Yayın derlemesinde tek giriş yolu **e-postaya gelen 6 haneli koddur** (Supabase e-posta OTP; Apple /
Google girişi derlemede kapalı, şifre yok). İnceleyici `<demo-a-email>` kutusuna erişemezse kodu alamaz
ve giriş yapamaz. Seçenekler (biri seçilip uygulanmadan inceleme gönderilmemeli):

| Seçenek | Ne gerekir | Not |
|---|---|---|
| a) İnceleme için ayrılmış posta kutusu | İki adet yalnız inceleme için açılmış posta kutusu; erişim bilgisi yalnız mağaza panelindeki gizli alana yazılır | Kod işi yok; kutuya başka hiçbir hesap bağlanmaz, inceleme bitince şifre değiştirilir |
| b) Yalnız demo hesaplarda sabit kodla giriş | Sunucu tarafında, yalnız belirli iki demo adresi için çalışan ve kayıt altına alınan bir giriş yolu | Kod + güvenlik incelemesi gerekir; yanlış yapılırsa hesap ele geçirme riski |
| c) Sign in with Apple'ı açmak | `AUTH_APPLE_ENABLED=true` + Supabase Apple sağlayıcısı | İnceleyici kendi Apple hesabıyla yeni bir hesap açar ama **eşleşmiş partner olmaz**; iki hesap sorunu çözülmez |

Öneri: (a). Bu belge (a)'yı varsayar.

## 3. Hazırlık (gönderimden önce, ekip)

1. Üretimde, uygulamanın normal akışıyla iki hesap aç: A = `<demo-a-email>`, B = `<demo-b-email>`.
   Görünen adlar: A = "Deniz", B = "Ece" (kurgusal).
2. A davet oluşturur, B 8 karakterlik kodla katılır → çift **aktif**. İlişki başlangıç tarihi girilir.
3. Örnek veri: iki-üç açılmış eski soru ve kısa bir sohbet, bir anı (stok değil, ekibin çektiği,
   kişi içermeyen bir fotoğraf), bir özel gün. Gerçek kişisel veri veya gerçek kişi fotoğrafı yok.
4. Flörtöz ayarı **varsayılanında (açık)** bırakılır: inceleyici gerçek kullanıcının göreceği içeriği
   görmeli; içeriği gizleyip yaş derecesini düşük göstermek yanıltıcı olur. Aktif flörtöz soruların
   hepsi düşük yoğunluktadır (`age-rating.md`).
5. Günün sorusu çiftin yerel gününe göre her gün yenilenir. İnceleme sürerken A'nın bugünkü soruyu
   cevaplamış olması garanti edilemeyeceği için akış aşağıda "önce A, sonra B" olarak yazıldı; inceleyici
   ikisini de kendisi cevaplar.
6. Atcha+ demo çiftte **açık değildir**; inceleyici sandbox ile satın alabilir. (İsteğe bağlı: B'ye
   `manual` platformlu geçici bir hak verilebilir — `20261005000200_manual_entitlements.sql`; inceleme
   bitince geri alınır.)
7. Bildirim izni istenmeden önce uygulama açıklama ekranı gösterir; reddetmek akışı bozmaz.

## 4. App Store "Review Notes" (İngilizce, yapıştırılacak metin)

```
Atcha HS is an app for two partners. Each day both partners answer the same question separately; the answers open only after BOTH have answered, and a short conversation can continue under the opened answer. To see the core flow you need two accounts that are already paired. We provide them below.

SIGN-IN
The app signs in with a 6-digit code sent by email (no password).
Account A: <demo-a-email>   Account B: <demo-b-email>
Mailbox access for both: see "Sign-in information" (username/password fields of this submission).
Open the mailbox, copy the 6-digit code from the email "ATCHA giriş kodun" (first sign-in: "ATCHA doğrulama kodun"), paste it into the app.

WALKTHROUGH (about 3 minutes)
1. Sign in as Account A. You land on Today ("Bugün" if the device is in Turkish).
2. Tap today's question and answer it. Your answer is now sealed: Account B cannot see it yet.
3. Us tab > Settings > Sign out.
4. Sign in as Account B. Today shows that the partner has answered. Answer the same question.
5. Both answers now open side by side (the reveal). Tap an emoji or write a message under the answer.
6. Play tab: start "How Alike Are We?" or "This or That?" (five quick questions).
7. Atcha+ subscription: Us tab > Settings > the Atcha+ row (or tap a locked pack in Play). Prices come from the App Store. You can buy with a Sandbox account.

SUBSCRIPTION MODEL
One partner subscribes; the subscription unlocks Atcha+ for the couple (both paired accounts). It is not based on Family Sharing. The purchase is verified on our server with the App Store Server API; the partner's access ends immediately if the couple unpairs, and the purchaser keeps the subscription. Today's question, inviting and pairing, opening answers together, conversations, memories and special dates are always free.

ACCOUNT DELETION
Us tab > Settings > "Delete my account" (type the confirmation word). This deletes the account and the shared space immediately. The partner is told the space was closed.

SAFETY AND PRIVACY
- Content between partners is private to the couple; there is no public feed and no contact with strangers.
- Unpair: Us tab > Settings > "Unlink".
- Report / block: <path once WS12 ships, e.g. long-press a message > Report>.
- Light flirty questions are on by default; they show up now and then (at most one of the two daily rounds, and occasionally as the daily question); all of them are mild (compliments, date outfits, music; no sexual content). Either partner can turn them off in Settings > "Flirty questions", which stops them for both; the setting itself is not shown to the partner. They are left on for this demo couple so you see what users see.
- No ads, no third-party analytics or tracking SDKs.

Contact during review: <review-contact-email>
```

Not: "Report / block" satırı WS12'deki Bildir/Engelle özelliği derlemeye girdiyse gerçek yolla
doldurulur; girmediyse satır kaldırılır ve Google Play UGC politikası açısından gönderim ertelenir (R4).

## 5. Google Play "Uygulama erişimi" (App access)

Play Console > Uygulama içeriği > Uygulama erişimi > "Tüm işlevler veya bazı işlevler kısıtlı":

| Alan | Değer |
|---|---|
| Talimat adı | Paired demo couple (A + B) |
| Kullanıcı adı / e-posta | `<demo-a-email>` (ikinci talimat: `<demo-b-email>`) |
| Şifre | `<posta-kutusu-şifresi>` — yalnız Play Console alanına |
| Diğer bilgiler | Yukarıdaki "WALKTHROUGH" 1–7 ve "SIGN-IN" paragrafı |

Play'de abonelik denemesi için inceleyiciler lisans test hesabı kullanmaz; satın alma adımı
"isteğe bağlı" olarak işaretlenir.

E-posta konuları üretim dashboard'undaki şablonlardan gelir (`supabase/config.toml` ve
`docs/production-deploy.md`: "ATCHA giriş kodun" / "ATCHA doğrulama kodun"); gönderimden önce üretimdeki
gerçek konu satırıyla eşleştirilmeli.

## 6. Gönderim öncesi kontrol

- [ ] Giriş yöntemi kararı (§2) uygulandı ve iki hesapla denendi.
- [ ] Demo çift aktif, bugünkü soru iki tarafta da cevaplanabilir durumda.
- [ ] Demo çiftte flörtöz ayarı varsayılanında (açık); örnek veride gerçek kişisel bilgi yok.
- [ ] `APPLE_ALLOW_SANDBOX=true` (inceleyici satın almaları sandbox'tır, `../billing-test-plan.md` §5).
- [ ] Hesap silme ve bağlantı kaldırma yolu derlemedeki etiketlerle aynı.
- [ ] Bildir/Engelle yolu dolduruldu veya satır kaldırıldı.
- [ ] Gizlilik politikası ve hesap silme web sayfası yayında.
