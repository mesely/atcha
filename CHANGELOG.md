# Changelog

## 1.2.0+53 — Neşter IV (2026-11-11)

Ayrıntılar: [docs/release-1.2/ATCHA_1.2_NESTER_4.md](docs/release-1.2/ATCHA_1.2_NESTER_4.md).

### Eklendi
- **Bugün:** her gün tek konu ve konu içinde tek ip; üçüncü adım olarak tek soruluk **yolculuk adımı**.
- **Haftanın Quizi:**
  - 16 seçenekli, canlı oynanan eleme turnuvası;
  - seçilen kartta oyuncunun yüzü belirir;
  - davet, bekleme odası, hızlı tepkiler ve yazı tura var;
  - Keşfet'in en üstünde durur, hafta sonu Bugün'de bir satır olarak görünür.
- **Zaman kapsülü:**
  - konu çipleri, "Kendi konum" ve 27 konu (döneme göre olanlar dahil);
  - öneri kartı quizden, Keşfet oyunlarından ve yolculuklardan sonra çıkar (quiz dışında haftada en fazla bir kez).
- **Ayarlar:** "Sahnelerde Hilo & Selo" kapatılabilir; kapalıyken kâğıt nesneler görünür.
- **CI/CD:**
  - CI'a v120 doğrulamaları ve içerik kuralları denetimi eklendi;
  - elle başlatılan, `production` ortamının onayına bağlı `cd.yml` eklendi.

### Değişti
- Yazarken yıldız çubuğu iki kat hızlı dolar (15 / 45 / 90 karakter).
- Konu döngüsü:
  - gündelik konu 8 gün bekler, sıra karışıktır;
  - yakınlık konuları haftada en fazla 2 akşam gelir;
  - uzak mesafe konusu 5 günde bir gelir;
  - yazılı ısınma haftada en fazla 2 kez gelir, hafta sonu hiç gelmez.
- Romantik herkese açık. Bugün bütün konularıyla ücretsiz.
- Bekleme ekranında sıradaki adım butonu ilk ekranda görünür. Açılan cevapların altında "Sırada: yolculuktan bir adım" butonu vardır.

### Kaldırıldı
- Bugün'deki "Bu akşam birlikte" kartı.
- Haftanın Sıralama Oyunu ve bütün film/dizi listeleri.

### Veritabanı
- `20261110000100_v120_nester4`: konu, ip, yolculuk ve quiz mantığı.
- `20261110000200_v120_n4_bank`: soru bankası.
- `20261110000300_v120_n4_content`: quiz setleri ve yolculuk adımları.
