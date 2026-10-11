# atcha
atcha couple app

### iOS bildirimleri (geliştirme hesabı)

iOS uzaktan bildirimleri ücretsiz geliştirici hesabı kısıtlamaları nedeniyle
şimdilik devre dışı bırakıldı ve yerel bildirim (Local Notification)
altyapısına çekildi. Ücretli hesaba geçildiğinde APNs entegrasyonu
tamamlanacak. Android bildirim altyapısı korunmuştur.

İlk ortak cevap açıldıktan sonra izin teklifi ve Ayarlar içindeki “Bildirimlere
izin ver” aksiyonu `UNUserNotificationCenter` kullanır. İzin reddedildiğinde
sistem uygulama ayarları açılır. Yerel günlük hatırlatıcı hesap tercihlerindeki
saat/açık-kapalı durumuna uyar, çıkışta iptal edilir; partnerin başka cihazdan
hareketini uzaktan teslim ettiği iddia edilmez.
Apple izin akışı: https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications
