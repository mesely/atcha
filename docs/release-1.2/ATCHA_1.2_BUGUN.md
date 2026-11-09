# Atcha 1.2 — Bugün: üç görevden tek bir yola

> **Okuma kuralı.** Kaynakların çoğu Batılı, çoğunlukla öz-bildirim ve laboratuvar örneklemlerinden gelir. Çift uygulamasının ekran süresini veya bağı artırdığını gösteren bir deneme yok. Aşağıdaki her öngörü **hipotezdir**. Kendi kullanım verimiz tek bir çiftten (siz) geliyor: **[U, N = 1]**, uygulamayı yapan kişi de bu çiftin içinde.
>
> Etiketler:
> - [S] çalışma: ✔ DOI'si Crossref'te doğrulanmış (1.1 kataloğu veya bu belge, §9)
> - [U] kendi kullanım verimiz
> - [I] çıkarım

## 0. Özet: ne değişti

| | Önce (1.2.0+49) | Şimdi |
|---|---|---|
| **Bugün'ün yapısı** | Eşit ağırlıkta üç ayrı görev: Günün Sorusu, Bugünün Quiz'i, Bugünün Oyunu. Biri büyük kart, ikisi satır. Hangisinin öne çıkacağını dönen bir sıra belirliyordu. | **Tek bir yol, tek bir kart:** *Isınma → Günün sorusu → Birlikte açılış*. Ardından isteğe bağlı **"İsterseniz bir tur daha"**. |
| **Kart sayısı / gün** | 1 soru + 5 + 5 = 11 kart | Isınma 3 kart (Hızlı Tur'da 5, Fark Ettim'de 2) + 1 soru + isteğe bağlı 3 kart |
| **Akış** | Her biri ayrı açılıyor, ayrı bitiyor | "Başla" ısınmayı açar. Isınma bitince **soruya köprü** gelir ("Sırada günün sorusu"). Tek dokunuşla tüm yol. |
| **Ödül nerede** | Açılınca Bugün'de yalnızca "Günün sorusu · İkiniz de cevapladınız" satırı kalıyordu; cevaplar bir dokunuş uzaktaydı | **İki cevap Bugün'ün kendisinde**, yan yana. Sorunun kendi konuşma satırı ve üç sohbet başlatıcısı da orada. |
| **Hafta** | Bugün'de yok | **Hafta şeridi:** ikinizin bir şey yaptığı her gün için bir keçe nokta. Sayı yok, seri yok, boş gün işareti yok, her pazartesi temiz. |
| **Günün anlamı** | Yok | "Bugün takdir günü." (haftalık yay görünür oldu) |
| **Günün sonu** | "Bugünün sohbeti" kağıdı | Aynısı, artı **yarın satırı**: "Yarın *merak* günü. Yeni bir tur sizi bekliyor." |
| **Ücretsiz plan** | Günde üç deneyimden **biri** (gün gün dönüyor) | **Yolun tamamı her gün ücretsiz** (ısınma + soru + açılış + konuşma). Atcha+ ek turu ve Keşfet'in tamamını açar. |
| **Dil** | "Bugünün diğer görevleri" | "İsterseniz bir tur daha". Görev dili kalktı. |
| **Keşfet** | Bugün ile bağı yok | Soru açılınca en üstte **"Bugünün sorusu X konusundandı · Bu konuda bir tur daha ister misiniz?"** |
| **Geçmiş** | Yalnızca elle eklenen anılar | **"Sözlerinizden":** en az bir hafta önce birlikte açtığınız bir soru ve iki cevabınız. Her gün başka biri gelir, dokununca o konuşma açılır. |
| **Biz** | "3 tanesinde aynı yerdeydiniz." (benzerlik ödülü) | "2 tanesinde farklı yerdeydiniz; en güzel sohbetler orada." |

## 1. Kendi verimiz ne diyor [U, N = 1]

Kaynak: prod veritabanında salt okunur sorgular, 5 Ekim – 8 Kasım 2026.
- Prod'da tek bir aktif çift ve 2 profil var.
- Bulgular aşağıdaki tabloda.

| Bugün'deki deneyim | Sunulan | İkiniz de bitirdi | Bitenlerde iki taraflı konuşma | Mesaj |
|---|---:|---:|---:|---:|
| Günün sorusu | 42 gün | **20 (%48)** | **17/20 (%85)** | 86 |
| Bugünün Quiz'i (5 kart) | 34 | 23 (%68) | 12/23 (%52) | 69 |
| Bugünün Oyunu (5 kart) | 34 | 22 (%65) | 9/22 (%41) | 170 |

**Okuma:**
1. **Soru en az bitirilen deneyim, ama bitince neredeyse her zaman konuşmaya dönüyor.** 20 açılışın 17'sinde ikiniz de yazdınız. 1.1 araştırması da aynı sızıntıyı bulmuştu ("en çok atlanan ama tek konuşmaya dönen madde", §27.7). 1.1'in "önce soru" düzeltmesi bunu çözmedi: soru hâlâ %48'de.
2. **Turlar daha çok bitiyor, daha az konuşmaya dönüyor.**
3. Cevapların **%58'i 17:00–22:59 arasında**, en yoğun saat 19:00. Bu bir akşam ritüeli.
4. İlk cevabı veren taraf 56/44 dağılıyor: denge iyi.

**Tasarım sonucu:**
- Sorunun önündeki engel **başlamak**. Çözüm, hafif bir ısınmanın soruya *akması*.
- Turlar kısalmalı. Bitmiş küçük setler, yarım kalmış beşli setlerden daha iyi.
- Ödülün (eşin sözleri) olduğu yer, kullanıcının zaten bulunduğu yer olmalı.

## 2. Literatür: hangi mekanizma, hangi kanıt

### 2.1 Yakınlık, sırayla ve kademeli açılmayla büyür

- Yakınlık modeli üç parçadan oluşur: biri açılır, öbürü karşılık verir, ilk kişi anlaşıldığını hisseder. Günlük ölçümde yakınlığı en çok algılanan karşılık yordar (Laurenceau, Barrett & Pietromonaco 1998 ✔). [S]
- Yabancılar arasında 45 dakikada **hafiften derine** ilerleyen sorular yakınlık üretir (Aron vd. 1997 ✔). [S]
- Sırayla açılmak, tek taraflı açılmadan daha çok sevgi doğurur (Sprecher, Treger & Wondra 2013 ✔). [S]
- İnsanlar derin sohbetin ne kadar tuhaf olacağını abartır, ne kadar bağlayıcı olacağını küçümser. Bu yüzden **derin soruya başlamak** zordur (Kardas, Kumar & Epley 2022 ✔). [S]

**→ Isınma → soru.** Üç hafif kart, derin soruya giden basamak. Yol tek dokunuşla akıyor, bitince köprü soruyu davet ediyor. [I]

### 2.2 Merak boşluğu ve mühür

- Merak, dikkatin bilgideki bir boşluğa çekilmesiyle doğar (Loewenstein 1994 ✔). [S]
- Bir belirsizlik yaratıp sonra çözmek, sonucu baştan söylemekten daha keyiflidir. İnsanlar bunu küçümser (Ruan, Hsee & Lu 2018 ✔, "teasing effect"). [S]

**→ Mühürlü açılış Atcha'nın en iyi mekaniği olarak kalıyor** (1.1 §26.4).
- Bugün kartı merakı açıkça kuruyor:
  - "Hilal cevapladı · sıra sende": eşin cevabı orada ama kapalı.
  - "Cevabınız kapalı zarfta"
  - "Açılmaya hazır"
- Ödül sahte değil: eşin gerçek sözü.
- Açılınca iki cevap **Bugün'ün kendisinde** görünüyor. Çözülme anı, merakın kurulduğu yerde yaşanıyor. [I]

### 2.3 Görünür ilerleme ve bitirme isteği

- Hedefe yaklaştıkça çaba artar (Kivetz, Urminsky & Zheng 2006 ✔).
- Başlanmış görünen bir yol, sıfırdan başlayana göre daha çok tamamlanır (Nunes & Drèze 2006 ✔).
- İlerlemeyi izlemek hedefe ulaşmayı artırır (meta-analiz: Harkin vd. 2016 ✔). [S]

**→ Kartın üzerindeki iplik:**
- Adım bittikçe düğüm doluyor; ikiniz de bitirince iplik bir sonraki adıma uzanıyor.
- **Sayı ve yüzde yok.** Yol üç adım: hep yetişilebilir, hep biter. [I]

### 2.4 Seri değil, hafta

- Bozulan seri sonraki katılımı düşürür (Silverman & Barasch 2022 ✔).
- Alışkanlık oluşurken tek bir günü kaçırmak süreci bozmaz (Lally vd. 2010 ✔).
- "Taze başlangıç" anları (hafta başı gibi) hedef davranışını artırır (Dai, Milkman & Riis 2014 ✔). [S]

**→ Hafta şeridi.**
- Yedi nokta. Ortak bir şey yapılan gün dolar, bugünkü halkalıdır.
- Boş gün sadece boştur: çarpı, "kaçırdınız", sayı yok.
- Her pazartesi temiz başlar.
- Bir seri gibi kırılamaz; yalnızca haftayı görünür yapar. [I]

### 2.5 Sabit ritim, yeni içerik

- Alışkanlık, sabit bir bağlamda tekrarla kurulur (Wood & Neal 2007 ✔; Wood & Rünger 2016 ✔).
- Saate bağlı hatırlatmalar tekrarı destekler ama otomatikliği zayıflatabilir. Bir olaya bağlı ipucu daha iyidir (Stawarz, Cox & Blandford 2015 ✔). [S]

**→ Ritim ve ipucu:**
- Yol her gün aynı (ısınma → soru → açılış). İçerik ise haftanın yayına göre değişiyor ve **görünür**: "Bugün takdir günü."
- En güçlü ipucu eşin hareketi ("Hilal cevapladı"). Bu zaten var ve 60 saniyelik yoklamayla canlı. [I]

### 2.6 Beklenti ve iyi bir son

- Bir deneyimi beklemek, bir eşyayı beklemekten daha keyiflidir (Kumar, Killingsworth & Gilovich 2014 ✔). [S]
- Bir deneyim en yoğun anı ve sonuyla hatırlanır (Kahneman vd. 1993 ✔; Fredrickson & Kahneman 1993 ✔). [S]

**→ Gün tasarlanmış bir sonla bitiyor:**
- "Bugünün sohbeti", iki cevap, sohbet başlatıcıları.
- Ardından **yarın satırı**: "Yarın *merak* günü."
- Geri sayım ve "kaçırma" yok, yalnızca beklenti. [I]

### 2.7 Oyun ve gülme

- Ortak gülme ilişki iyiliğiyle ilişkili (Kurtz & Algoe 2015 ✔). [S]
- Yeni ve heyecanlı ortak etkinlikler ilişki kalitesini artırıyor (Aron vd. 2000 ✔). [S]

**→ Isınma oyun ailelerinden geliyor:** Hangimiz Daha...?, Yan Yana, Hızlı Tur ve perşembe Fark Ettim.
- Ek tur ağır aileler: Hangi Bayrak?, Sırala, Sen Olsan Ne Yapardın?.
- Keşfet "Bu konuda devam" ile akşamı aynı konuda uzatabiliyor. [I]

### 2.8 Hafıza: konuşmayı kimse hatırlamıyordu

- Ortak anılar yakınlık işlevi görür (Alea & Bluck 2007 ✔).
- Çiftin geçmişine nasıl baktığı geleceğini yordar (Buehlman, Gottman & Katz 1992 ✔). [S]
- 1.1'in en büyük sızıntı bulgusu: iyi bir konuşma oluyor ve sonra **hiçbir şey onu hatırlamıyor** (§27.7).

**→ Geçmiş'te "Sözlerinizden":**
- Bir hafta önceki kendi sözleriniz geri geliyor: "Bugün olsa ne derdiniz?"
- Uygulamaya her gün dönmek için bir sebep daha. Kaynağı çiftin kendisi; kanıt değil. [I]

### 2.9 Benzerlik ödül değil

- Benzerlik, ilişki memnuniyetindeki farkın %0,5'inden azını açıklıyor (Dyrenforth vd. 2010 ✔).
- 43 veri setinde ilişkiye özgü algılar, benzerlikten çok daha güçlü yordayıcı (Joel vd. 2020 ✔). [S]

**→ Biz'deki haftalık cümle artık farkları sohbet olarak sunuyor.**

## 3. "Bağımlılık" ve ekran süresi: nasıl ve nereye kadar

İstediğiniz: her gün geri gelme, uygulamada daha çok vakit, ama bağı artırarak. 1.1'de "uygulamadaki dakika asla hedef değil" kararı vardı (§27.1). Bu belge onu şöyle güncelliyor:

**Hedef artık *değerli dakika*.**
- Konuşmada, cevapları okumakta ve birlikte oynamakta geçen süreyi artırmak hedef.
- Kaydırmada, sayaçta ya da suçlulukta geçen süreyi artırmak hedef değil.

Bunun nedeni:
- Kontrol edici ödüller içsel motivasyonu oyar (Deci, Koestner & Ryan 1999 ✔).
- Oyunların çekiciliği özerklik, yeterlik ve ilişkisellikten gelir (Ryan, Rigby & Przybylski 2006 ✔).
- Karanlık desenler kullanıcıya karşı çalışır (Gray vd. 2018 ✔).

[S]

**Bu sürümdeki kaldıraçlar ve 1.1 etik testi (§26.3):**

| Kaldıraç | Ne yapıyor | Özerklik | Kayıp yok | Suçluluk yok | Karşılaştırma yok | Simetri |
|---|---|:-:|:-:|:-:|:-:|:-:|
| Tek yol + köprü | Başlamayı kolaylaştırır, soruya akar. "Sonra" her zaman var. | ✔ | ✔ | ✔ | ✔ | ✔ |
| Mühür + Bugün'de açılış | Merak → çözülme, eşin gerçek sözüyle | ✔ | ✔ | ✔ | ✔ | ✔ |
| İplik | Görünür ilerleme, sayı yok | ✔ | ✔ | ✔ | ✔ | ✔ |
| Hafta şeridi | Haftayı görünür kılar, kırılmaz | ✔ | ✔ (boş gün iz bırakmaz) | ✔ | ✔ | ✔ |
| Gün teması + yarın satırı | Beklenti, sabit ritim | ✔ | ✔ | ✔ | ✔ | ✔ |
| Ek tur | Daha çok zaman isteyene; isteğe bağlı | ✔ | ✔ | ✔ | ✔ | ✔ |
| Keşfet devam | Akşamı aynı konuda uzatır | ✔ | ✔ | ✔ | ✔ | ✔ |
| Sözlerinizden | Kendi geçmişiniz geri gelir | ✔ | ✔ | ✔ | ✔ | ✔ |

**Yapılmayanlar:** seri sayacı, "X gün kaçırdınız", seri kurtarma, puan, rozet, lider tablosu, uyum yüzdesi, sahte geri sayım, sonsuz akış, eşe "o daha bitirmedi" bildirimi.

## 4. Bugün'ün yeni kurgusu

### 4.1 Durumlar

| Durum | Başlık | Kart | Altında |
|---|---|---|---|
| Kimse başlamadı | "Günaydın, *Selman*" · "Bugün takdir günü." · hafta şeridi | **Bugünün turu** (3 adım · birkaç dakika), sorunun kendisi serif, iplikte üç adım, **Başla**, "Bu soruyu geç" | İsterseniz bir tur daha (oyun satırı) |
| Isınmadasın | aynı | Isınma düğümü yarı dolu, **Devam et** | aynı |
| Isınma bitti, soru değil | aynı | **Soruya geç** | aynı |
| Eş soruyu cevapladı, sen cevaplamadın | "*Hilal* cevapladı" · "Sıra sende. İstediğin zaman." | Soru adımı: "Hilal cevapladı, sıra sende" | aynı |
| Sen bitirdin, eşin bekleniyor | "Cevabınız *kapalı zarfta*" | Isınma yarımsa **Isınmaya dön**. Değilse **mühürlü zarf** ve buton yok. | Beklerken bir tur daha |
| İkiniz de cevapladınız | "İkiniz de *cevapladınız*" | Açılış düğümü sırada, **Cevapları aç** (mevcut açılış animasyonu) | aynı |
| Açıldı | Selamlama | **Günün sorusu · açıldı:** iki cevap, konuşma satırı, üç başlatıcı, "Konuşmayı aç · 2 yeni mesaj" | Ek tur / bitenler |
| Yol bitti | "Bugünün *sohbeti*" | Açılmış cevaplar | Bitenler, ay satırı, derin zaman, **yarın satırı**, Hilo & Selo |

**Kısa ekranlar (yükseklik < 760 pt):**
- Yol tek satıra iner: "● Isınma — ○ Soru — ○ Açılış".
- Soru bir punto küçülür, tema satırı yerini hafta şeridine bırakır.
- **Eylem butonu iPhone SE'de de ilk ekranda** (test: `today_menu_test`).

### 4.2 Neden üç değil, bir (+1)

- Üç eşit görev, her gün "hangisi?" kararı ve bir yapılacaklar listesi duygusu üretiyordu ("diğer görevler").
- Bunlar iç içe geçmiş tek bir hikâye oldu:
  - ısınma (oyun, gülme)
  - soru (açılma)
  - açılış (merak çözülür)
  - konuşma (karşılık)
- Bu, yakınlık modelinin kendi sırası (§2.1).
- Ek tur, daha çok zaman isteyen çift için duruyor. Ama yolun parçası değil: bitirmeden gün "bitmiş" sayılıyor.

### 4.3 Ücretsiz plan

- Eski kural "üçten biri" idi. Bu kural yolu üç günden ikisinde ortadan kesiyordu: ya soru kilitliydi ya ısınma.
- Alışkanlık **çekirdek yolda** oluşuyor. Bu yüzden çekirdek her gün ücretsiz.
- Atcha+ ek turu, Keşfet'in tamamını, yolculukları ve tüm buluşma fikirlerini açıyor.
- Bu bir gelir kararı. Ödeme duvarını alışkanlığın önünden alıp "daha fazlası"nın önüne koyuyor. Etkisi ölçülmeli (§6).

## 5. Diğer sekmeler

| Sekme | Bu sürümde | Neden | Bekleyen öneri |
|---|---|---|---|
| **Keşfet** | "Bu konuda devam" satırı (yalnızca soru açılınca, kilitli değilse) | Akşamı aynı ipte uzatmak (§2.7) | "Ne kadar vaktiniz var?" sorusu ile "Sıradaki adım" kartı aynı işi yapıyor. Birleştirilebilir. Bu sürümde dokunulmadı, çünkü Keşfet'in bilgi mimarisi ayrı bir değişiklik. |
| **Konuş** | Değişmedi | Açılan cevap artık Bugün'de, konuşmaya oradan bir dokunuşla geçiliyor | Konuşma listesinde okunmamış ilk konuşmanın kendi kağıdında öne çıkması |
| **Geçmiş** | "Sözlerinizden" kağıdı | Konuşmayı hatırlayan bir şey yoktu (§2.8) | Yankıya tek dokunuşla "Bugün de cevaplayalım" (aynı soruyu yeniden sorma) |
| **Biz** | Haftalık cümle farkları sohbet olarak söylüyor | Benzerlik ödül değil (§2.9) | Hafta şeridinin Biz'deki haftalık ritimle tek bileşene inmesi |

## 6. Ne ölçülecek

| Ölçü | Önce [U] | Beklenti (hipotez) |
|---|---|---|
| Çekirdek yolun ikiniz tarafından bitmesi (soru açıldı) | soru %48 | yükselmeli (ısınma köprüsü + ücretsiz yol) |
| Açılan soruda iki taraflı konuşma | %85 | korunmalı (Bugün'de açılış + başlatıcılar) |
| Ek turun oynanması | — | isteğe bağlı; düşük olması sorun değil |
| Haftada ortak gün sayısı | — | şerit görünür olduktan sonra izlenecek; **hedef değil, gözlem** |
| "Bize uygun değil" / bildirim kapatma | — | artmamalı (koruma ölçüsü) |

## 7. Teknik

**Migration `20261109000100_v120_today_flow.sql`** (yerelde, prod'a basılmadı):
- `daily_round_size(game, slot)`: ısınma 3 kart (Hızlı Tur 5, Fark Ettim 2), ek tur 3 kart. `ensure_daily_rounds` yalnızca `limit` satırında değişti.
- `daily_order` → `['quiz','question','game']`.
- `today_access`: ücretsiz planda `locked = ['game']` ve `free_slots = ['quiz','question']`. Eski istemci için `free_slot = 'question'`.
- `answers_respect_access`: ücretsiz planda yalnızca ek tur kapalı.
- `get_today_all` → `week` anahtarı (`today_week_json`).
- `answer_echo()`: en az 7 günlük, açılmış, iki tarafın da en az 3 harf yazdığı bir günlük soru. Yalnızca çiftin kendisi okuyabiliyor.

**İstemci:**
- `today_flow.dart`: `TodayFlowCard`, `TodayRevealPaper`, `TodayWeekStrip`, `TodayTomorrowLine`.
- `today_screen.dart`: bağlı çiftin dalı yeniden yazıldı. Dönen sıra kodu (`todayOrder`/`todayLead`) kaldırıldı.
- `session_screen.dart`: `thenItemId` alanı ve köprü ekranı.
- `answer_echo.dart`, `today_topic_continue.dart`, `said_line.dart`.

**Eski sunucuyla uyum:**
- `week` gelmezse şerit görünmüyor.
- Eski ücretsiz plan yanıtında kilitli adımlar iplikte Atcha+ etiketiyle görünüyor (test: `v103_access_test`).
- Eski istemciler yeni anahtarları yok sayıyor. Eski istemcide ısınma 3 kart olarak "3 soru" diye görünür.

**Doğrulama:**
- PGlite `tool/v120/verify.mjs`, §7:
  - tur boyutları
  - ücretsiz erişim, ısınmaya cevap verilebiliyor, ek tur kapalı
  - hafta şeridi
  - yankı: yalnızca çiftin kendisine
- `dart analyze` temiz.
- Testler: birim testleri ve golden dosyaları (sonuçlar sürüm notunda).

## 8. Riskler

- **Isınma soruyu geciktirebilir.** Bir kullanıcı ısınmadan sonra bırakırsa soru hiç açılmaz.
  - Önlem: köprü, ve soru adımına iplikten doğrudan dokunulabiliyor.
  - Ölçü: §6.
- **Ücretsiz planın genişlemesi** Atcha+ dönüşümünü düşürebilir. Prod'da şu an tek çift var; önce ölçülmeli.
- **Hafta şeridi bir seri gibi okunabilir.** Önlem: sayı yok, boş gün işaretsiz, pazartesi temiz. Kullanıcı yorumu izlenmeli.
- **Kanıt aktarımı:** §2'deki çalışmaların hiçbiri bir çift uygulamasında yapılmadı.

## 9. Bu belgede yeni doğrulanan kaynaklar

1.1 kataloğunda olmayan dört kaynak 9 Kasım 2026'da Crossref'te çözüldü. Yazar, yıl ve başlık eşleşiyor.

- Loewenstein, G. (1994). The psychology of curiosity: A review and reinterpretation. *Psychological Bulletin* 116(1):75–98. https://doi.org/10.1037/0033-2909.116.1.75 ✔
- Ruan, B., Hsee, C.K., Lu, Z.Y. (2018). The Teasing Effect: An Underappreciated Benefit of Creating and Resolving an Uncertainty. *Journal of Marketing Research*. https://doi.org/10.1509/jmr.15.0346 ✔
- Kumar, A., Killingsworth, M.A., Gilovich, T. (2014). Waiting for Merlot: Anticipatory Consumption of Experiential and Material Purchases. *Psychological Science*. https://doi.org/10.1177/0956797614546556 ✔
- Kurtz, L.E., Algoe, S.B. (2015). Putting laughter in context: Shared laughter as behavioral indicator of relationship well-being. *Personal Relationships*. https://doi.org/10.1111/pere.12095 ✔

Diğer tüm kaynaklar `docs/release-1.1/ATCHA_1.1_REFERENCES.md` ve `ATCHA_1.2_NESTER.md` kaynakçasında DOI'leriyle duruyor:
- Aron vd. 1997, 2000
- Sprecher vd. 2013
- Kardas vd. 2022
- Laurenceau vd. 1998
- Kivetz vd. 2006
- Nunes & Drèze 2006
- Harkin vd. 2016
- Silverman & Barasch 2022
- Lally vd. 2010
- Dai vd. 2014
- Wood & Neal 2007
- Wood & Rünger 2016
- Stawarz vd. 2015
- Kahneman vd. 1993
- Fredrickson & Kahneman 1993
- Alea & Bluck 2007
- Buehlman vd. 1992
- Dyrenforth vd. 2010
- Joel vd. 2020
- Deci vd. 1999
- Ryan vd. 2006
- Gray vd. 2018

✔ yalnızca kaynağın var olduğunu ve kimliğini kanıtlar. Etki cümleleri özetlerden alınmıştır.
