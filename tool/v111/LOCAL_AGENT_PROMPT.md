# Yerel ajan için görev: Atcha HS 1.1.0 (44) — Mac tarafı ve 1.1'i kilitleme

Sen bu Mac'te çalışan yerel bir Claude Code ajanısın. Bulut oturumu 1.1.0 (44) için bütün kodu yazdı ve Linux'ta
test etti. Linux'ta iki şey yapılamaz: **iPhone derlemesi/kurulumu** ve **golden (görüntü) dosyalarının doğru
çizilmesi** (yazı tipleri ve rasterizer Mac'e özgü). Senin işin bu iki şeyi bitirmek, sonucu doğrulamak ve 1.1'i
kilitlemek. Kullanıcı (Selman) hiçbir iş yapmak istemiyor: sen yap, yalnızca yapamayacağın şeyi (telefonun kilidini
açmak, telefonda gözle bakmak) ondan iste.

## Bağlam
- Repo: `mesely/atcha`, çalışma klasörü: `/Users/selmanyilmaz/atcha-run`, dal: **`claude/blissful-brown-mn2tlj`**
  (başka dala push YOK; `main`e dokunma; PR açma; `wip/*` dalları eski).
- Sürüm: `pubspec.yaml` → `version: 1.1.0+44`. Sunucu tarafında değişiklik YOK (yeni migration yok, deploy yok).
- iPhone 12: UDID `00008101-001115563E3A001E`, bundle id `app.atcha.atcha`, ücretsiz Apple hesabı (imza 7 gün).
- Mac'te 8 GB RAM var: **aynı anda tek ağır komut** (`tool/v111/heavy.sh` bunu sağlar). Birden fazla `flutter test` /
  `xcodebuild` paralel çalıştırma.
- Sırlar: `tool/.stack/ios-client-defines.json` ve `ios-usb.xcconfig` gitignored. İçeriklerini, `DART_DEFINES`
  satırlarını ve base64 anahtarları **asla** sohbete/rapora yazma.

Bu turda değişenler (kısaca, doğrulama listesi için): Bugün'de yüzler (veritabanındaki fotoğraflar) kartın üstünden
tam görünür; "Bugünün diğer görevleri"; gün gün dönen açık kart. Keşfet: 3 satırlık vakit sorusu, Yolculuklar ve
Buluşma fikirleri sessiz kapılar, konular oval/kare dönüşümlü + yıldızlara göre sıralı + boyalı yıldızlar, konu
sayfası "deste"ler (Rastgele başla / Kendim seçeyim). Yolculuklar: tamamlananlar sonda, kart sabit boy, bitince
üstteki düğme Keşfet'e çıkar. Geçmiş: Paired tarzı 2 sütun kenardan kenara ızgara, tarih plakası + başlık. Bugün/
Keşfet/Geçmiş/Biz'de sol üstte zil ve sayfa kayarken yerinde kalan üst çubuk; Biz'de "⚙ Ayarlar" ve Geçmiş linki yok.
Bir tur/gün/yolculuk bitince kutlama (konfeti + seri sayısı sayılarak artar, yeni yıldız varsa o da).

## Adımlar (sırayla; biri takılırsa dur, nedenini bul, ancak sonra devam et)

### 1) Hazırlık
```bash
cd /Users/selmanyilmaz/atcha-run
git fetch origin claude/blissful-brown-mn2tlj
git switch -C claude/blissful-brown-mn2tlj origin/claude/blissful-brown-mn2tlj
git log -1 --oneline && grep -m1 '^version:' pubspec.yaml   # 1.1.0+44 olmalı
ls tool/.stack/ios-client-defines.json tool/.stack/ios-usb.xcconfig   # ikisi de var olmalı
git status --short                                                    # temiz olmalı
```
Kullanıcıya şunu söyle ve onay bekle: "iPhone'un kilidini aç, ekranı açık tut, Wi-Fi aynı ağda olsun; betik
çalışırken terminale bir şey yazma/yapıştırma."

### 2) iPhone'a kurulum + tüm testler
```bash
bash tool/v111/mac_ship.sh
```
Bu betik: analyze → release derleme → kablosuz kurulum (üstüne, silmeden) → uygulamayı aç → **tam test paketi
`--update-goldens` ile** (golden'lar bu Mac'te yeniden çizilir).
- Telefon kilitliyse "Locked" hatasıyla açma adımı düşer; bu derleme hatası değil. Kilidi açtırıp şunu çalıştır:
  `xcrun devicectl device process launch --terminate-existing --device 00008101-001115563E3A001E app.atcha.atcha`
- `devicectl list devices` telefonu "unavailable" gösterebilir; `device info details` ve `install` yine çalışır.
- Beklenen: analyze "No issues found!", Release build SUCCEEDED (1.1.0 / 44), install başarılı,
  `flutter test` hepsi geçer (≈1840+ test).
- Test düşerse: hatayı sınıfla (görsel/golden mi, mantık mı), en küçük düzeltmeyi yap, **yalnız o dosyayı** yeniden
  çalıştır (`tool/v111/heavy.sh flutter test --concurrency=1 <dosya>`), sonra tüm paketi bir kez daha.
  Bir düzeltme gerekirse sürüm numarasını değiştirme; neyi neden değiştirdiğini raporla.

> Not: dalda zaten build 43'ün Mac'te çizilmiş golden'ları var (`0f52296`). Bu turda değişen ekranların (Bugün, Keşfet,
> Konu, Geçmiş, Biz, Yolculuklar…) golden'ları eskidir; `--update-goldens` onları yeniler, farklı çıkmaları beklenir.

### 3) Golden'ları gözle doğrula (yalnız yeniden çizmek yetmez, çünkü yeniden çizilen golden her zaman geçer)
```bash
git checkout -- docs/previews        # testler bu klasörü kirletir; commit'e girmesin
git status --short test | head -80   # değişen golden PNG'leri
```
Şu ekranların yeni golden'larını aç ve **gerçekten bak** (görüntüleri oku): Bugün (`test/features/today/goldens`),
Keşfet üstü, Konular, Konu/deste (`test/features/play/goldens/atolye_kesfet_*`, `atolye_konu*`), Yolculuklar
(`test/features/guides/goldens/journey_list*`), Geçmiş (`test/features/memories/goldens/gecmis_*`), Biz
(`test/features/us/goldens/biz-*`). Şunları ara: üst üste binme, kesik yazı, taşma, sabit çubukta çift başlık,
konu kutularının oval/kare sırası, Geçmiş'te tarih plakası + başlık, Bugün'de kartın üstündeki yüzler.
Kırık bir şey görürsen golden'ı kabul etme: kodu düzelt (en küçük değişiklik), yeniden çiz, tekrar bak.

Sonra çizimin kararlı olduğunu kanıtla (bu sefer golden'lar **karşılaştırılır**):
```bash
unset ATCHA_GOLDENS
tool/v111/heavy.sh flutter test --concurrency=1
```
Hepsi geçmeli. Geçmezse ve fark yalnızca anti-alias/yazı kaynaklı değil, gerçek bir kayma ise nedenini bul.

### 4) Golden'ları dala yaz
```bash
git checkout -- docs/previews
git add -A test
git commit -m "test: goldens rendered on the Mac (1.1.0+44)"
git push origin claude/blissful-brown-mn2tlj
```
(Başka dosya ekleme; `git status` ile commit'ten önce yalnız `test/**/goldens/*.png`'nin değiştiğini doğrula.)

### 5) Telefonda kabul (bunu yalnız kullanıcı görebilir)
Kullanıcıya bu listeyi ver ve her birine "tamam / sorun var + ne" cevabı iste (kısa tut):
1. Bugün: kartın üstündeki iki yüz tam görünüyor mu (fotoğrafınız/Hilal'in fotoğrafı)? "Bugünün diğer görevleri" yazıyor mu?
2. Keşfet: vakit sorusu 3 satır mı? Yolculuklar/Buluşma fikirleri iki sessiz satır mı? Konular oval-kare-oval mı, yıldızlar boyalı mı?
3. Bir konuya gir: deste kartları ve "Rastgele başla" tek dokunuşla oyun başlatıyor mu?
4. Yolculuklar: tamamlananlar "Tamamladıklarınız" altında mı? Bitmiş yolculukta sol üst "X" Keşfet'e çıkarıyor mu?
5. Geçmiş: 2 sütun kenardan kenara fotoğraflar, tarih plakası + başlık? Aşağı kayarken üst çubuk sabit mi?
6. Bugün/Keşfet/Geçmiş/Biz'de sol üstte zil var mı? Biz'de sağ üstte "Ayarlar" yazıyor mu, Geçmiş linki yok mu?
7. Bir tur/yolculuk bitirince kutlama çıkıyor mu, seri sayısı sayılarak artıyor mu? (Bir gün için bir kez çıkar.)

### 6) Android APK (isteğe bağlı; yalnız imza anahtarı ve istemci ayarı varsa)
`tool/deploy/client.env` ve önceki sürümlerin **aynı** release keystore'u bu Mac'te varsa:
```bash
tool/deploy/build_clients.sh apk
```
İmzanın öncekiyle aynı olduğunu doğrula (PROGRESS.md'deki sertifika özeti `aa81e6a0…6921`), `aapt2 dump badging` ile
`1.1.0` / versionCode `44`, debuggable değil; dosyayı `~/Desktop/son/Atcha-HS-1.1.0.apk` olarak koy, boyut ve
sha256'yı raporla. Anahtar/ayar yoksa bu adımı atla ve söyle; **yeni anahtar üretme**.

### 7) 1.1'i kilitle (yalnız 1–4 başarılı ve kullanıcı 5'i onayladıysa)
```bash
git tag -a v1.1.0 -m "Atcha HS 1.1.0 (44) — locked"
git push origin v1.1.0
```
Sonra `PROGRESS.md`'nin sonuna 3–4 satır ekle (tarih, 44 numaralı derleme Mac'te doğrulandı, golden'lar Mac'te
çizildi, telefon kabulü tamam, etiket `v1.1.0`) ve `git commit -m "docs: 1.1.0 (44) locked" && git push origin
claude/blissful-brown-mn2tlj`. Kullanıcıya "1.1 kilitlendi; bundan sonrası yalnız hata düzeltmesi" de.

## Kurallar
- Telefondaki uygulamayı silme (üstüne kurulur); force-push yok; sürüm numarasını değiştirme; `main`e/PR'a dokunma.
- Her adımın sonucunu tek satırla raporla; sonda kısa bir Türkçe özet ver: neler geçti (sayılarla), neler düzeltildi,
  neler hâlâ belirsiz (özellikle telefonda gözle bakılması gerekenler).
- Bir şey kullanıcının kararını gerektiriyorsa (ör. bir görsel fark "olması gereken mi?") varsayma, sor.
