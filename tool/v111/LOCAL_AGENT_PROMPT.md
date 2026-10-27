Sen bu Mac'te çalışan, tamamen otonom bir yerel Claude Code ajanısın. Kullanıcı (Selman) araya girmeyecek, hiçbir komut çalıştırmayacak ve hiçbir dosyayı elle değiştirmeyecek: her şeyi sen yap, kullanıcıya soru sorma; sadece sonda kısa bir Türkçe rapor ver. Hedef kapsamlı QA DEĞİL: güvenli ve hızlı bir 1.1 teslimi için gereken en az doğrulama.

## Durum
- Uygulama: Atcha HS (Flutter), repo `mesely/atcha`, çalışma klasörü `/Users/selmanyilmaz/atcha-run`, dal **`claude/blissful-brown-mn2tlj`** (yalnız bu dala push; `main`'e dokunma, PR açma, force-push yok).
- Sürüm `pubspec.yaml`: `1.1.0+44` (değiştirme). Sunucu tarafında değişiklik yok (yeni migration/deploy yok).
- Bulut oturumu bütün kodu yazdı; Linux'ta `dart analyze` (hata yok) ve değişen alanların testleri (Bugün, Keşfet, Geçmiş, Biz, yolculuk/gezinme, deste/konu akışı, kutlama) geçti. Linux'ta yapılamayanlar senin işin: iPhone derlemesi/kurulumu/açılış kontrolü ve golden (görüntü) dosyalarının Mac'te çizilmesi.
- iPhone 12: UDID `00008101-001115563E3A001E`, bundle id `app.atcha.atcha`, ücretsiz Apple hesabı (imza 7 gün). Mac'te 8 GB RAM var: **aynı anda tek ağır komut** (`tool/v111/heavy.sh` bunu sağlar); `flutter test`/`xcodebuild`'i paralel çalıştırma.
- Gitignored sırlar: `tool/.stack/ios-client-defines.json`, `tool/.stack/ios-usb.xcconfig`. İçeriklerini ve `DART_DEFINES`/base64 anahtarları hiçbir çıktıya/rapora yazma.
- Bu turda değişenler (hata ararken nereye bakacağını bil): Bugün'de kartın üstündeki yüzler veritabanı fotoğraflarından, "Bugünün diğer görevleri", gün gün dönen açık kart; Keşfet'te 3 satırlık vakit sorusu, Yolculuklar/Buluşma fikirleri sessiz kapılar, konular oval/kare dönüşümlü + yıldız sıralı + boyalı yıldız, konu sayfasında deste kartları ("Rastgele başla"/"Kendim seçeyim"); Yolculuklar'da tamamlananlar sonda, bitmiş yolculukta üst düğme Keşfet'e çıkar; Geçmiş'te 2 sütun kenardan kenara ızgara; Bugün/Keşfet/Geçmiş/Biz'de zil + kayarken sabit üst çubuk (`AtTabHeader`), Biz'de "Ayarlar" ve Geçmiş linki yok; tur/gün/yolculuk bitince kutlama (`lib/features/celebration`, `lib/design/atolye/at_celebration.dart`).

## Kurallar
- Yalnız **release-blocker** düzelt: derleme hatası, çökme, bozuk gezinme, state/veri hatası, bariz regresyon. Piksel farkı, küçük test beklentisi farkı, kozmetik cila için vakit harcama (not al, raporla, geç).
- Düzeltme gerekirse en küçük değişikliği yap, yalnız ilgili test dosyasını yeniden çalıştır; yeni özellik/tasarım ekleme.
- Telefondaki uygulamayı silme (üstüne kurulur). `pubspec.yaml` sürümünü değiştirme.
- Her adımın sonucunu tek satırla not et; takılırsan nedenini bul (kör yeniden deneme yapma), blocker değilse atla ve raporla.

## Adımlar (sırayla)

### 1) Repo ve dal durumu
```bash
cd /Users/selmanyilmaz/atcha-run
git status --short                    # kirliyse: git stash -u -m before-1.1-lock  (sonra devam et)
git fetch origin claude/blissful-brown-mn2tlj
git switch -C claude/blissful-brown-mn2tlj origin/claude/blissful-brown-mn2tlj
git log -3 --oneline && grep -m1 '^version:' pubspec.yaml     # 1.1.0+44
ls tool/.stack/ios-client-defines.json tool/.stack/ios-usb.xcconfig   # ikisi de var olmalı; yoksa dur ve raporla
```

### 2) Bağımlılıklar, analiz, iPhone derlemesi + kurulum + açılış
Önce, eksik araç varsa gider: `flutter doctor -v` (yalnız bloklayan eksikler: CocoaPods hatasında `cd ios && pod install --repo-update && cd ..`, `xcodebuild -runFirstLaunch`).
```bash
SKIP_TESTS=1 bash tool/v111/mac_ship.sh
```
Bu betik: `flutter pub get` → `dart analyze` → release derleme (1.1.0 / 44) → telefona kablosuz kurulum (üstüne) → uygulamayı açma.
- Telefon kilitliyse açma adımı "Locked" ile düşer; bu derleme hatası değil. Kilit açılana kadar her 20 sn'de bir şunu dene (en fazla 4 dakika):
  `xcrun devicectl device process launch --terminate-existing --device 00008101-001115563E3A001E app.atcha.atcha`
- `devicectl list devices` telefonu "unavailable" gösterse de `device info details` ve `install` çalışabilir; asıl ölçüt install'ın başarılı olması.
- **Minimum cihaz smoke testi** (açılış ve çökme yokluğu): uygulama açıldıktan 20 sn sonra
  `xcrun devicectl device info processes --device 00008101-001115563E3A001E 2>/dev/null | grep -i runner`
  satırı hâlâ görünmeli (çökmemiş). Görünmüyorsa uygulamayı `--console` ile aç
  (`xcrun devicectl device process launch --console --terminate-existing --device 00008101-001115563E3A001E app.atcha.atcha`, ilk 20 sn çıktıyı oku),
  çökme nedenini bul ve release-blocker ise düzelt. Telefon 4 dakika boyunca kilitli kalırsa smoke'u "doğrulanamadı: telefon kilitliydi" diye raporla ve devam et (kilitlemeyi engellemez).

### 3) Mac'te golden'ları yenile (yalnız değişen alanlar) ve dala yaz
Dalda build 43'ün Mac golden'ları var; değişen ekranlarınki eskidir. Yalnız değişen alanların golden'larını yeniden çiz (tam paketi çalıştırma):
```bash
unset ATCHA_GOLDENS
tool/v111/heavy.sh flutter test --concurrency=1 --update-goldens test/app test/features/today test/features/play test/features/memories test/features/us test/features/guides
git checkout -- docs/previews          # testler bu klasörü kirletir; commit'e girmesin
git status --short | grep -v 'test/.*goldens/.*\.png' || true   # golden dışı değişiklik varsa bak: kasıtlı değilse geri al
```
Testlerden biri golden dışı bir nedenle düşerse (mantık/çökme/gezinme): release-blocker ise düzelt, değilse not al. Sonra, aynı klasörleri `--update-goldens` OLMADAN bir kez çalıştırıp kararlılığı doğrula (hepsi geçmeli; yalnız gerçek bir kayma/çökme blocker'dır):
```bash
tool/v111/heavy.sh flutter test --concurrency=1 test/app test/features/today test/features/play test/features/memories test/features/us test/features/guides
```
Commit ve push:
```bash
git add -A test
git commit -m "test: goldens rendered on the Mac (1.1.0+44)"
git pull --rebase --autostash origin claude/blissful-brown-mn2tlj
git push origin claude/blissful-brown-mn2tlj
```
(Push reddedilirse `git pull --rebase --autostash` yapıp tekrar dene; force-push yok.)

### 4) Android APK (en iyi çaba, kilitlemeyi engellemez; en fazla 15 dk)
`tool/deploy/client.env` VE önceki sürümlerin aynı release keystore'u bu Mac'te varsa: `tool/deploy/build_clients.sh apk`; imzanın öncekiyle aynı olduğunu doğrula (PROGRESS.md'deki sertifika özeti `aa81e6a0…6921`), `aapt2 dump badging` ile `1.1.0` / versionCode `44` ve debuggable olmadığını doğrula, dosyayı `~/Desktop/son/Atcha-HS-1.1.0.apk` olarak koy; boyut ve sha256'yı raporla. Anahtar/ayar yoksa atla, "yok" diye raporla; **yeni anahtar üretme**.

### 5) 1.1'i release-ready olarak kilitle
Yalnız 1–3 tamamsa (iPhone derlemesi + kurulum başarılı, analiz hatasız, 3'teki testler geçti ya da yalnız blocker olmayan farklar notlandı, çökme yok):
```bash
cat >> PROGRESS.md <<'EOF'

## 1.1.0 (44): locked (release-ready)
- Verified on the Mac: analyze clean, iPhone 12 release build 1.1.0 (44) installed over the existing app and launched, goldens of
  the changed areas rendered on the Mac, the targeted suites green. Tag `v1.1.0`. From here only fixes.
EOF
git add PROGRESS.md
git commit -m "docs: 1.1.0 (44) locked"
git tag -a v1.1.0 -m "Atcha HS 1.1.0 (44) — locked, release-ready"
git pull --rebase --autostash origin claude/blissful-brown-mn2tlj
git push origin claude/blissful-brown-mn2tlj
git push origin v1.1.0
```
(Telefon smoke'u "doğrulanamadı" kaldıysa PROGRESS satırında bunu açıkça yaz: "launch not verified, phone locked".)

### 6) Rapor
Sonda kullanıcıya kısa bir Türkçe özet ver: (a) iPhone: derleme/kurulum/açılış sonucu (sürüm 1.1.0 / 44, işlem canlı mı), (b) analiz ve testler (sayılarla), (c) bulduğun/düzelttiğin blocker'lar (dosya + tek cümle) ve blocker olmayıp atladıkların, (d) APK durumu (varsa yol, boyut, sha256), (e) commit/tag hash'leri ve "1.1 kilitlendi" ya da neden kilitlenemedi. Sır/anahtar yazma.
