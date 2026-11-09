# Atcha 1.2 — Neşter III: doğal sorular, birlikte yapılan akşamlar, affeden ritim

> **Okuma kuralı.** Puanlar, persona ajanlarının (yapay zekâ) üç haftalık simülasyonu "yaşayıp" verdiği değerlendirmelerdir; gerçek kullanıcı verisi değildir. Hipotez üretmek ve hataları yakalamak için kullanıldı. Kendi kullanım verimiz tek bir çiftten geliyor: **[U, N = 1]**.

## 0. Özet: ne değişti

| | Önce (1.2.0+50) | Şimdi (1.2.0+51) |
|---|---|---|
| **Sorular** | 1.679 aktif soru | **751 soru**, her biri 8 personalı jüriden her ölçütte ≥ 90 aldı (D doğallık, M merak, B bağ, K kolaylık, G güven). Tekrarlar, klişeler ve "bizimle ilgili olmayan" sorular elendi. |
| **Günün sorusu** | Çoğu geçmişe bakıyordu, tema çoğu gün tutmuyordu | Geçmişe bakan sorular azaltıldı, "şimdi ve bu hafta" soruları eklendi. Günün teması ilk günden itibaren 28 günün 26'sında tutuyor. |
| **Oyun aileleri** | Tahmin, Ne Yapardın, Sırala dahil 8+ aile | Isınma için yalnızca **Hızlı Tur (4 ikilik)**, **Hangimiz Daha...? (3)**, **Hangi Bayrak? (3)**. Fark Ettim ve Merdiven Keşfet'te kalıyor. Beş soruluk oyun yok. |
| **Bugün** | Isınma → Soru → Açılış (3 adım) | **Isınma → Soru → Bu akşam**. Açılış sorunun bir durumu. Aynı üçü "tam gün"ü oluşturuyor. |
| **Bu akşam birlikte** | Yok | Her gün küçük bir etkinlik: 43 fikir. Türü (yap, dışarı, flört, foto, konuş) ve uzaktan yapılıp yapılamayacağı biliniyor. "Yaptık" ikiniz için sayılıyor, günde iki "Başka bir fikir". |
| **Başarı ve seri** | Yalnızca hafta şeridi | **Bir parça bile günü sayar**, ritim sürer. **Üçü birden "Bugün tam gün"** olur ve hafta şeridinde kalp çıkar. Ritimde tek boş gün affedilir. Ritim kısalınca sayı küçülmez; yerine "Bu ay birlikte N gün" yazar. Kayıp mesajı yok. |
| **Sıralama** | Uzun basmak gerekiyordu | Sürükleme 150 ms basılı tutunca başlıyor. |
| **Keşfet** | "Ne kadar vaktiniz var" seçici | Kaldırıldı. |
| **Geçmiş** | Kaydetmeden de "Sözlerinizden" çıkıyordu | Yalnızca **kaydettiğiniz** sorular geri geliyor. Anı önerileri: galeride zaten olan, eşinizin hangi kareyi seçtiğinizi merak edeceği 25 öneri. |
| **Güneş teması** | Bordo butonlar | **Altın sarısı** butonlar. |
| **Kapsayıcılık** | — | Öpüşme sahneleri yalnızca flörtöz içeriği açmış çiftlerde çıkıyor. Fotoğraf yoksa cevapta Hilo/Selo yerine ismin baş harfi gösteriliyor (cinsiyet tahmini yok). Bayrak seçeneklerinin altında "olmaz / duruma göre / çok iyi" yazıyor. |
| **Ayrı evler** | Yalnızca "uzak mesafe" biliniyordu | Kişiselleştirmede **"Ayrı evlerde yaşıyoruz"** seçeneği var. Bu çiftlere hafta içi telefonda yapılabilen, hafta sonu dışarıda geçen fikirler geliyor. |

## 1. Seçim kuralları (sunucu)

### Isınma (`ensure_daily_rounds`)
- Yalnızca her çiftin yaşadığı konulardan gelir.
- Evlilik, düğün, kayın aile, aile, gelenekler, ortak ev, Bizim Evde, iş, para, onarım ve kıskançlık konuları Keşfet'te kalır.
- Uzak Mesafe yalnızca uzak mesafe çiftine gelir. Dokunuş uzak mesafe çiftine gelmez.
- Tazelik her şeyden önce gelir: görülmüş kart, yenisi beklerken dönmez.
- Aynı oyun art arda gelmez, Hangi Bayrak haftada en fazla iki kez gelir. Geçen haftanın aynı gününün oyun ve konusu tekrarlanmaz, bir konu on gün bekler.
- Yakınlık konuları flörtöz içeriği açmış çiftte Çarşamba, Cuma ve Cumartesi; açmamış çiftte yalnızca Cumartesi gelir.

### Günün sorusu (`pick_daily_question`)
- İlk iki haftanın sorusu da günün temasına uyar (her tema için iki başlangıç sorusu).
- Hayat evresine bağlı konular kullanılmaz. Uzak Mesafe soruları yalnızca uzak mesafe çiftine gelir.

### Bu akşam birlikte (`pick_together`)
- Uzak mesafe çiftine yalnızca telefonda yapılabilen fikirler, aynı evdeki çifte "uzaktan" fikirleri gelmez. Ayrı evlerde yaşayan çifte hafta içi telefonda yapılabilenler, hafta sonu evde geçmeyenler gelir.
- Hafta içi kimse dışarı gönderilmez. Cumartesi dışarı çıkılır. Flörtöz içeriği açmış çiftte Cuma flört akşamıdır; uzak mesafe çiftinde Cumartesi görüntülü randevu akşamıdır.
- Son iki günün türü bekler. Fotoğraf fikri iki haftada bir, konuşma fikri haftada bir gelir. Bir fikir 60 gün dönmez.

## 2. İçerik süreci

1. **Yeniden yazım.** 30 konunun her biri için bir yazar ajan `tool/v120/n3/BRIEF.md`'ye göre soruları baştan yazdı: doğal dil, eşin cevabını merak ettiren, bağ kuran, çoktan seçmeli yok (yalnızca gerçek ikilikler ve bayraklar).
2. **Jüri.** Bağımsız bir jüri ajanı her maddeyi 8 persona olarak puanladı. Geçemeyen ya yeniden yazıldı (en fazla iki tur) ya da atıldı. Varsayılan karar: at.
3. **Etkinlik jürisi.** "Bu akşam" fikirleri soru ölçütüyle değil etkinlik ölçütüyle puanlandı ("bu akşam gerçekten yapmak ister miyiz?"). Her fikri yalnızca onu görecek çiftler puanladı: flörtü açanlar, uzak mesafedekiler, aynı evdekiler.
4. **Bugün paneli.** Sekiz persona, üç farklı çift tipinin 21 günlük simülasyonunu (`tool/v120/simulate_days.mjs`) ve ekran görüntülerini "yaşadı". Ardından 8 ölçütte puan verdi: geri dönüş, değerli zaman, soru kalitesi, ısınma keyfi, birlikte etkinliği, bağ, baskısız başarı, akış netliği.
5. Her turdan sonra bulgular (havuzlar arası tekrarlar, mevsime uymayan fikirler, hayat evresi varsayımları, ekran tutarsızlıkları) düzeltildi ve panel yeniden çalıştırıldı.

## 3. Panel sonuçları (en düşük – en yüksek ölçüt puanı)

| Tur | Aralık | Öne çıkan düzeltme |
|---|---|---|
| 1 | 56 – 86 | Yol Isınma · Soru · Bu akşam oldu. Avatar karışıklığı, küçük ekran ve öpüşme sahnesi düzeltildi. Konuşma ve fotoğraf fikirleri sınırlandı. |
| 2 | 68 – 87 | Havuzlar arası tekrarlar temizlendi, hayat evresine bağlı konular ısınmadan çıktı. Bekleme ekranındaki cümle tekrarı giderildi. Bayraklara açıklama ve tek konuşma sorusu geldi. |
| 3 | 70 – 88 | Uzak Mesafe sızıntısı giderildi. Cumartesi dışarı ve Cuma flört kuralı geldi, kış akşamına uymayan fikirler çıktı. |
| 4 | 66 – 90 | Ayrı evler seçeneği eklendi, kıskançlık ısınmadan çıktı. Hafta içi dışarı fikri kalktı. "Kendi hızınızda" ifadesi geldi. |
| 5 | 72 – 90 | Akşam fikri durum satırında; bekleme ekranından akşama bağlantı; ayrı evlerde hafta içi telefon veya kısa buluşma. |
| 6 | 68 – 91 | İlk 90+ (baskısız başarı). Isınma havuzu temizlikten sonra inceldi (Hangimiz 21 günün 10'u): bir oyun haftada en fazla üç kez kuralı eklendi. |

**Altıncı turun ölçüt ortalamaları:**

| Ölçüt | Ortalama |
|---|---|
| Baskısız başarı | 87,9 |
| Akış netliği | 85,5 |
| Değerli zaman | 84,9 |
| Soru kalitesi | 84,9 |
| Bağ | 84,1 |
| Geri dönüş | 83 |
| Birlikte etkinliği | 80,1 |
| Isınma keyfi | 75,5 |

**Hedef (her ölçütte her persona ≥ 90) henüz tutmadı.** En büyük açıklar:
- **Isınma kartlarının sayısı ve çeşitliliği:** zorlama ikilikler çıkarıldıkça Hızlı Tur havuzu küçüldü.
- **Akşam fikirlerinin sayısı:** özellikle kış akşamına uyan dışarı fikirleri az; etkinlik jürisi yazılanların yalnızca %20–30'unu geçirdi.

### Yedinci – dokuzuncu tur (1.2.0+52; migration'lar 20261109000400 ve 000500)

| Tur | Aralık | Öne çıkan düzeltme |
|---|---|---|
| 7 | 73 – 91 | Isınmaya 137 yeni kart eklendi (Hızlı Tur 37 → ~170). Akşam fikirlerine motif etiketi verildi. Uzak mesafe çiftine Cumartesi randevusu, ısınmada takvim haftasına göre bayrak sınırı ve yakınlık sınırı geldi. |
| 8 | 56 – 90 | Konular arası tekrar eden 83 ısınma kartı silindi, akşam fikirlerinin tür ve ortam etiketleri düzeltildi. Ayrı evlerdeki çiftin havuzu daraldığı için puanı 56'ya düştü. |
| 9 | 77 – 91 | Ayrı evler kuralı (telefon ya da 20 dakikalık buluşma) ve en uzun süredir gelmeyen fikri seçme eklendi. Konu bekleme kuralı oyun dönüşümünün önüne alındı. Bayrakların ana metni "Olmaz / Duruma göre / Çok iyi" oldu. |

**Dokuzuncu turun ortalamaları:**

| Ölçüt | Ortalama |
|---|---|
| Baskısız başarı | 89,2 |
| Akış netliği | 86,4 |
| Bağ | 85,9 |
| Değerli zaman | 85,2 |
| Soru kalitesi | 85,2 |
| Geri dönüş | 85 |
| Isınma keyfi | 82,6 |
| Birlikte etkinliği | 80,9 |

64 hücreden 3'ü 90 ve üstünde, en düşük hücre 77.

**Plato.** Son üç turun genel ortalaması 84,5 → 84 → 85. Her tur 15–20 yeni ve giderek ince kusur buluyor (ör. "dizimiz" kelimesinin iki anlamı, bir ödülün mantığı). Her turun bulguları düzeltildi. Ama yapay personaların her ölçütte 90 vermesi bu yöntemle yakınsamıyor. Bundan sonraki doğru veri gerçek kullanım: "Yaptık" oranı, tam gün oranı, ritim uzunluğu, "Başka bir fikir" ve "Başka bir soru" kullanımı.

## 4. Bilinen sınırlar ve sonraki işler

- **Hilo & Selo bir kadın ve bir erkek.** İki kadından oluşan persona her akşam kartın üstünde kendini görmediğini söyledi. Uygulama çiftin cinsiyetlerini bilmiyor. Sahneyi kapatma ya da cinsiyetsiz sahne seçeneği ayrı bir iş.
- **Kavga sonrası mod.** Gergin bir akşam için daha alçak sesli bir Bugün (P6 önerisi) yok.
- **Mevsim.** Fikirlerde mevsim etiketi yok; kış dışı aylarda dışarı fikirleri yeniden gözden geçirilmeli.
- **Havuz boyutu.** Yaklaşık 90 günlük soru (≈ 3 ay) ve 43 akşam fikri var; kış dışarı fikri yalnızca 3. Uzun süre kullanan çiftler için ek üretim gerekecek; jüri barajı aynı kalmalı.
- **Panel ajan, kullanıcı değil.** Gerçek kullanımda ölçülecekler: "Yaptık" oranı, tam gün oranı, ritim uzunluğu, "Başka bir fikir" ve "Başka bir soru" kullanımı.
