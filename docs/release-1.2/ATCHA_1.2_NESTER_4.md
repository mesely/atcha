# Atcha 1.2 — Neşter IV: tek konulu gün, yolculuk adımı, Haftanın Quizi, zaman kapsülü (1.2.0+53)

> **Okuma kuralı.** Panel puanları, persona ajanlarının (yapay zekâ) 21 günlük simülasyonu "yaşayıp" verdiği değerlendirmelerdir; gerçek kullanıcı verisi değildir. Gerçek kullanım verisi tek bir çiftten geliyor: **[U, N = 1]**.

## 0. Özet

| | Önce (1.2.0+52) | Şimdi (1.2.0+53) |
|---|---|---|
| **Bugün** | Isınma → Soru → Bu akşam birlikte | **Isınma → Soru → Yolculuk adımı**. Bir gün = **tek konu**; konu içinde **tek ip** (alt fikir). Soru ve yolculuk adımı 4 çiftin 21 gününün 21'inde aynı ipte. |
| **Isınma oyunu** | Konudan bağımsız | Konudan; her gün Hızlı Tur, Hangimiz Daha, Hangi Bayrak, Fark Ettim, Merdiven arasından. Dün oynanan oyun gelmez. Yazılı oyunlar haftada en fazla 2, aralarında en az 3 gün olur, hafta sonu hiç gelmez. |
| **Konu döngüsü** | Haftanın teması | Gündelik konu 8 gün bekler, sıra karışık. Yakınlık konuları haftada en fazla 2 akşam ve 6 gün arayla gelir. Uzak mesafe konusu 5 günde bir gelir. Geçen haftanın aynı günündeki konu o gün gelmez. Romantik herkese açık. Bugün bütün konularıyla ücretsiz. |
| **Bu akşam birlikte** | Bugün'de bir kart | Kaldırıldı. |
| **Yazarken yıldızlar** | 30 / 90 / 180 karakter | **15 / 45 / 90** (iki kat hızlı). |
| **Haftanın Sıralama Oyunu** | Film/dizi listeleri | Kaldırıldı. Yerine **Haftanın Quizi** geldi: 16 seçenek, 15 eşleşme, canlı oynanır. |
| **Zaman kapsülü** | Boş sayfa | Konu çipleri ve "Kendi konum" eklendi. 27 konu: genel ve döneme göre. Öneri kartı quizden, Keşfet'teki oyunlardan ve yolculuklardan sonra çıkar; quiz dışında haftada en fazla bir kez. |
| **Sahneler** | Hep Hilo & Selo | Ayarlar'da "Sahnelerde Hilo & Selo" kapatılabilir; kapalıyken kâğıt nesneler görünür. |

## 1. Haftanın Quizi

- **Seçenekler.** İki seçenekli eleme turnuvası. İkiniz aynı seçeneğe dokununca o seçenek bir üst tura geçer. Her oyuncunun yüzü (profil fotoğrafı ya da baş harfi) dokunduğu kartta anında belirir (Realtime broadcast).
- **Başlangıç.** Davet bildirimi `quiz_invite` ile gider ve 10 dakikada en fazla bir kez gönderilebilir; uygulama açıksa eşinin ekranında "Geliyorum" düşer. Bekleme odasında "geldi" ve "hazır" durumları görünür. İkiniz de "Hazırım" deyince başlar.
- **Ayrı düşünce.** Üç hızlı tepki gönderilebilir ("Ciddi misin?", "İkna et beni", "Tamam, seninki olsun"). Bir de **Yazı tura** vardır: `quiz_coin`, yalnızca ikiniz farklı seçtiğinizde. Final yazı turayla belirlenmişse kazanan kartı bunu söyler.
- **Keşfet'teki yeri.** Bu hafta oynanmadıysa Keşfet'in en üstündedir, oynandıysa haftanın oyununun yanına iner ("Bir tane daha?"). Hafta sonu Bugün'de "Haftanın Quizi bu hafta sizi bekliyor" satırı çıkar.
- **Setler.** 7 set, her biri 16 seçenekli; her seçenek 8 personalı jüriden geçti. *Olmazsa olmaz* ve *Sürprizin en güzel hâli* setlerinde 15/16 seçenek var; bu ikisi `tool/v120/q4/quiz_pending/` klasöründe bekliyor.

## 2. Seçim kuralları (sunucu, `20261110000100_v120_nester4.sql`)

- `ensure_daily_topic` günün konusunu, ipini ve ısınma oyununu bir kez seçer. Yalnızca üç adımı da görülmemiş içerikle doldurabilen konular ve ipler aday olur.
- İp bir ay boyunca aynı konuda dönmez. Son üç günün ipiyle kelime paylaşan bir ip (ör. "cesaret") bekler.
- Yazılı ısınma kuralı konu sıralamasında da uygulanır. Böylece yalnızca yazılı oyunu kalan bir konu, o gün öne çıkmaz.
- `ensure_daily_journey` günün konusundan ve ipinden, oynanmamış bir yolculuk adımı seçer (`guides.is_bit`).
- Tam gün sayılması için üç adımın üçünün de yapılması gerekir. Atcha+ Keşfet'in tamamını açar; Bugün herkese ücretsizdir.

## 3. İçerik

- **Bugün'ün 16 konusu.** Günün soruları ve ısınma kartları: 834 aktif soru (bütün bank). Her soru ve kart bir ipe bağlı: `tool/v120/q4/threads/<konu>.tsv`.
- **Yolculuk adımları.** 114 adım, konu başına 6–8. Her birinde "birlikte" satırı bu akşam ve telefonda yapılabilecek küçük bir eylemdir.
- **Tekrar ayıklama.** Konular arası bir denetim tekrar eden motifleri temizledi: şarkı, gülüş, gözler kapalı, "aynı odada mesaj", "hangi söz". 100'ü aşkın soru ve kart ile yaklaşık 30 adım emekliye ayrıldı (`drop_r*.txt`).
- **Kapsül konuları.** 27 konu, yazanın ağzından. Dönem konuları `long_distance`, `lives_apart`, `discovering`, `established`, `committed` içindir.
- **Kurallar.** Atcha hiçbir zaman emir vermez. "tahmin" geçen her satır, inşa sırasında hata olarak reddedilir.

## 4. Persona paneli (8 çift × 11 ölçüt, 21 gün)

| Tur | geri dönüş | değerli zaman | soru | ısınma | yolculuk | tek konu | quiz | kapsül | bağ | baskısız başarı | akış |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 81 | 79 | 83 | 77 | 78 | 76 | 76 | 71 | 83 | 87 | 83 |
| 2 | 84 | 83 | 84 | 82 | 82 | 80 | 83 | 77 | 85 | 88 | 85 |
| 3 | 84 | 81 | 85 | 78 | 80 | 81 | 84 | 76 | 86 | 87 | 87 |
| **4** | **86** | **83** | **85** | **81** | **82** | **83** | **85** | **81** | **85** | **89** | **87** |

- **4. tur.** Kişi bazında puanlar 73–90 aralığında.
- **Hedef.** Her ölçütte ≥ 90 hedefine ulaşılmadı. Kullanıcı kararıyla (2026-11-11) bu hedef bırakıldı ve Neşter IV dördüncü turda kapandı.
- **4. turdan sonra düzeltilenler.** Kullanıcının istediği gibi yalnızca kritik bulgular düzeltildi:
  - yazılı ısınmanın hafta sonu gelmesi;
  - eski kapsül metni ("bir yıl sonra");
  - panelin baktığı eski ekran görüntüsü;
  - "hangi söz" motifinin tekrarı.

## 5. Doğrulama

- **Backend.** PGlite üzerinde 12 doğrulama betiği geçti: `tool/v105`–`v112`, `v120/verify.mjs`, `v120/verify_n4.mjs`.
  - `verify_n4` şunları denetler: 21 günün tek konu olması, yazılı oyun kuralı, quiz akışı (hazır, ayrı düşme, yazı tura, kazanan, ikinci tur, davet), Atcha+ konularının Bugün'de ücretsiz olması.
  - Önceki sürümlerin betiklerinde 1.2 davranışına uymayan beklentiler güncellendi; her değişikliğin nedeni yanında yorum olarak duruyor.
- **Edge functions.** Typecheck, lint ve 99 test geçti. `quiz_invite` push metni 7 dilde var.
- **Flutter.** Analyze temiz. Birim ve widget testleri geçti. Golden'lar yeniden üretildi: Bugün, quiz, kapsül, yolculuk bitişi, ayarlar, ödeme duvarı.
- **CI/CD.** CI'a v120 doğrulamaları ve `build_q4.py --check` eklendi. Yeni `cd.yml` elle başlatılır ve şu sırayla çalışır: önce dry-run, sonra `production` ortamının onayı, ardından `db push` ve isteğe bağlı olarak function deploy.

## 6. Bilinen sınırlar

- Bazı konularda yazılı aile kartı az: Dokunuş'ta Merdiven yok. Böyle bir konuda o oyun hiç seçilmez.
- İki quiz seti 15/16 seçenekte kaldığı için yayına alınmadı.
- Panel puanları 81–89 aralığında. Bir sonraki sinyal gerçek kullanım olacak.
