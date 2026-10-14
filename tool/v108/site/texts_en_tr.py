# -*- coding: utf-8 -*-
# Legal pages: privacy, terms, delete-account. {CONTACT} and {DATE} are filled by build_site.py.
T = {}

T['privacy'] = {
'en': ('Privacy Policy', 'Atcha HS · updated {DATE}', [
 ('Who we are', ['Atcha HS is an app for couples, made by an independent developer in Türkiye. This policy explains what the app stores, why, and what you can do about it. It is for adults (18+). Questions: {CONTACT}.']),
 ('What we store', ['Your email address (to sign you in with a one-time code), your first name and, if you add one, a profile photo.',
   'What you write in the app: your answers, messages, saved questions, memories and the photos you add to them, dates you enter, and time capsules. These belong to you and your partner.',
   'The link between you and your partner, your time zone and language, and your notification settings.',
   'A push-notification token for your phone, and the status of a subscription (a store token, never your card).',
   'A small closed set of usage events (for example "opened Today"), without any of your content, to keep the app working and improve it.',
   'Crash reports (the type of error and where it happened, plus the phone model, system version and app version) through Google Firebase Crashlytics, so we can fix bugs. They never contain what you wrote.']),
 ('What we never do', ['No ads, no selling data, no third-party advertising or analytics SDKs. Nobody but the two of you can read your answers, messages, memories or time capsules; our staff do not read them either. Your weekly summary is computed on your phone, not sent to an AI service.']),
 ('Where it lives', ['Your data is stored with Supabase (database, sign-in and private file storage, hosted in the EU). Push notifications are delivered through Google Firebase Cloud Messaging; they carry a notification type and a first name, never the content of what you wrote. Purchases go through Google Play or the Apple App Store; we receive only the subscription status.']),
 ('Photos and time capsules', ['Photos are stored privately and are only available to the two of you through short-lived links. A time capsule is locked on our server until its opening day: nobody, you and your partner included, can read it before then.']),
 ('Keeping and deleting', ['You can export your data and delete your account in Settings. Deleting removes your profile, answers, messages and photos from our systems; what your partner already shared with you in your common space stays visible to them until the couple space is closed. Copies in the provider\'s backups expire on its standard schedule. You can also ask us to delete your account by email (see the Delete account page).']),
 ('Your rights', ['You can ask what we hold about you, correct it, export it or have it deleted. Write to {CONTACT}. If you are in the EU/EEA or Türkiye you may also complain to your data-protection authority.']),
 ('Changes', ['If this policy changes in a way that matters, we will say so in the app before it applies.']),
]),
'tr': ('Gizlilik Politikası', 'Atcha HS · güncelleme {DATE}', [
 ('Biz kimiz', ['Atcha HS, Türkiye\'de bağımsız bir geliştirici tarafından yapılan, çiftler için bir uygulamadır. Bu politika uygulamanın neyi sakladığını, neden sakladığını ve sizin ne yapabileceğinizi anlatır. Yetişkinler (18+) içindir. Sorularınız için: {CONTACT}.']),
 ('Neleri saklıyoruz', ['E-posta adresiniz (tek kullanımlık kodla giriş için), adınız ve eklerseniz profil fotoğrafınız.',
   'Uygulamada yazdıklarınız: cevaplarınız, mesajlarınız, kaydettiğiniz sorular, anılarınız ve onlara eklediğiniz fotoğraflar, girdiğiniz tarihler ve zaman kapsülleri. Bunlar size ve partnerinize aittir.',
   'Sizinle partneriniz arasındaki bağlantı, saat diliminiz ve diliniz, bildirim ayarlarınız.',
   'Telefonunuz için bir bildirim anahtarı ve aboneliğin durumu (mağazanın verdiği bir kod; kart bilginiz değil).',
   'Uygulamanın çalışması ve gelişmesi için küçük, kapalı bir kullanım olayı listesi (örneğin "Bugün açıldı"). İçeriğinizden hiçbiri bunlarda yoktur.',
   'Hataları düzeltebilmemiz için Google Firebase Crashlytics ile çökme raporları (hatanın türü ve yeri, telefon modeli, sistem ve uygulama sürümü). Yazdığınız hiçbir şey bunlarda yoktur.']),
 ('Asla yapmadığımız şeyler', ['Reklam yok, veri satışı yok, üçüncü taraf reklam ya da analiz yazılımı yok. Cevaplarınızı, mesajlarınızı, anılarınızı ve zaman kapsüllerinizi ikiniz dışında kimse okuyamaz; ekibimiz de okumaz. Haftalık özetiniz telefonunuzda hesaplanır, bir yapay zekâ servisine gönderilmez.']),
 ('Nerede duruyor', ['Verileriniz Supabase\'de (veritabanı, giriş ve özel dosya depolama; AB\'de barındırılır) saklanır. Bildirimler Google Firebase Cloud Messaging ile iletilir; yalnızca bildirimin türünü ve bir ilk adı taşır, yazdığınız içeriği asla. Satın alımlar Google Play veya Apple App Store üzerinden yapılır; bize yalnızca abonelik durumu ulaşır.']),
 ('Fotoğraflar ve zaman kapsülleri', ['Fotoğraflar özel olarak saklanır ve yalnızca ikinize, kısa ömürlü bağlantılarla açılır. Zaman kapsülü, açılış gününe kadar sunucumuzda kilitlidir: o güne kadar kimse, siz ve partneriniz dâhil, okuyamaz.']),
 ('Saklama ve silme', ['Verilerinizi Ayarlar\'dan dışa aktarabilir ve hesabınızı silebilirsiniz. Silme, profilinizi, cevaplarınızı, mesajlarınızı ve fotoğraflarınızı sistemlerimizden kaldırır; ortak alanda partnerinize zaten gösterilmiş olanlar, çift alanı kapanana kadar onun için görünür kalır. Sağlayıcının yedeklerindeki kopyalar kendi standart takvimine göre silinir. Hesap silme talebini e-postayla da iletebilirsiniz (Hesabı sil sayfasına bakın).']),
 ('Haklarınız', ['Hakkınızda neleri tuttuğumuzu sorabilir, düzeltilmesini, dışa aktarılmasını ya da silinmesini isteyebilirsiniz. {CONTACT} adresine yazın. AB/AEA ya da Türkiye\'deyseniz veri koruma kurumuna da başvurabilirsiniz.']),
 ('Değişiklikler', ['Politika önemli biçimde değişirse, uygulanmadan önce uygulamada duyururuz.']),
]),
}

T['terms'] = {
'en': ('Terms of Use', 'Atcha HS · updated {DATE}', [
 ('Using Atcha HS', ['Atcha HS is for adults (18+) and for two people at a time. By using it you agree to these terms. If you do not agree, please do not use the app.']),
 ('Your account and content', ['You sign in with your email. Keep your device safe: what happens under your account is your responsibility. What you write and the photos you add stay yours; you allow the app to store them and show them to your partner as the app is designed to do. Do not use the app to harass, threaten or deceive anyone, to share anyone\'s private information, or to upload illegal content.']),
 ('Atcha+ subscription', ['Atcha+ is an optional subscription, sold monthly or yearly through Google Play or the Apple App Store. The price and the renewal date are shown before you buy. It renews until you cancel, and you cancel in the store account settings; access stays until the end of the paid period. One subscription opens Atcha+ for both partners of a couple while the subscriber is in it. Newly linked couples get a three-day introduction to Atcha+ at no cost. Refunds follow the store\'s rules.']),
 ('Not advice', ['Atcha HS offers conversation prompts and games for fun and closeness. It is not therapy, medical or legal advice. If you or someone you know is in danger, contact local emergency services.']),
 ('Availability and changes', ['We work to keep the app running but cannot promise it will never be interrupted. Features and content can change. We may suspend accounts that break these terms.']),
 ('Ending', ['You can stop at any time and delete your account in Settings. These terms are governed by the laws of Türkiye. Contact: {CONTACT}.']),
]),
'tr': ('Kullanım Koşulları', 'Atcha HS · güncelleme {DATE}', [
 ('Atcha HS\'i kullanmak', ['Atcha HS yetişkinler (18+) içindir ve her seferinde iki kişiye yöneliktir. Kullanarak bu koşulları kabul etmiş olursunuz. Kabul etmiyorsanız lütfen kullanmayın.']),
 ('Hesabınız ve içeriğiniz', ['E-postanızla giriş yaparsınız. Cihazınızı güvende tutun: hesabınızda olanlardan siz sorumlusunuz. Yazdıklarınız ve eklediğiniz fotoğraflar size ait kalır; uygulamanın tasarlandığı biçimde bunları saklamasına ve partnerinize göstermesine izin verirsiniz. Uygulamayı kimseyi taciz etmek, tehdit etmek ya da kandırmak, başkasının özel bilgilerini paylaşmak veya yasa dışı içerik yüklemek için kullanmayın.']),
 ('Atcha+ aboneliği', ['Atcha+, Google Play veya Apple App Store üzerinden aylık ya da yıllık satılan isteğe bağlı bir aboneliktir. Fiyat ve yenilenme tarihi satın almadan önce gösterilir. İptal edene kadar yenilenir; iptali mağaza hesabı ayarlarınızdan yaparsınız ve erişim ödenen dönemin sonuna kadar sürer. Bir abonelik, abone çiftte olduğu sürece Atcha+\'ı çiftin iki kişisi için de açar. Yeni bağlanan çiftlere Atcha+\'a üç günlük ücretsiz tanışma erişimi verilir. İadeler mağazanın kurallarına tabidir.']),
 ('Tavsiye değildir', ['Atcha HS eğlence ve yakınlık için sohbet soruları ve oyunlar sunar. Terapi, tıbbi ya da hukuki tavsiye değildir. Siz ya da tanıdığınız biri tehlikedeyse yerel acil durum hizmetlerini arayın.']),
 ('Erişilebilirlik ve değişiklikler', ['Uygulamanın çalışır kalması için çabalarız ama kesintisiz olacağını vaat edemeyiz. Özellikler ve içerik değişebilir. Bu koşulları ihlal eden hesapları askıya alabiliriz.']),
 ('Sona erme', ['İstediğiniz zaman bırakabilir ve Ayarlar\'dan hesabınızı silebilirsiniz. Bu koşullar Türkiye hukukuna tabidir. İletişim: {CONTACT}.']),
]),
}

T['delete'] = {
'en': ('Delete your account', 'Atcha HS · updated {DATE}', [
 ('In the app (fastest)', ['Open Atcha HS → Settings → Delete account, and confirm. Your account is deleted straight away.']),
 ('By email', ['If you cannot open the app, write to {CONTACT} from the email address of your account with the subject "Delete my account". We confirm by email and delete the account within 30 days.']),
 ('What is deleted', ['Your profile, answers, messages, memories, photos, saved items, time capsule and notification settings. Your partner keeps what was already shared in your common space until the couple space is closed. Residual copies in the hosting provider\'s backups expire on its standard schedule.']),
 ('Your subscription', ['Deleting the account does not cancel a store subscription. Cancel it in Google Play (Payments & subscriptions) or in your Apple ID subscriptions so you are not charged again.']),
]),
'tr': ('Hesabınızı silin', 'Atcha HS · güncelleme {DATE}', [
 ('Uygulamada (en hızlısı)', ['Atcha HS → Ayarlar → Hesabı sil\'i açın ve onaylayın. Hesabınız hemen silinir.']),
 ('E-postayla', ['Uygulamayı açamıyorsanız, hesabınızın e-posta adresinden {CONTACT} adresine "Hesabımı sil" konusuyla yazın. E-postayla onaylar, hesabı 30 gün içinde sileriz.']),
 ('Neler silinir', ['Profiliniz, cevaplarınız, mesajlarınız, anılarınız, fotoğraflarınız, kaydettikleriniz, zaman kapsülünüz ve bildirim ayarlarınız. Ortak alanda partnerinize zaten gösterilmiş olanlar, çift alanı kapanana kadar onda kalır. Barındırma sağlayıcısının yedeklerindeki kalıntı kopyalar kendi standart takvimine göre silinir.']),
 ('Aboneliğiniz', ['Hesabı silmek bir mağaza aboneliğini iptal etmez. Yeniden ücretlendirilmemek için Google Play\'de (Ödemeler ve abonelikler) ya da Apple Kimliği aboneliklerinizden iptal edin.']),
]),
}
