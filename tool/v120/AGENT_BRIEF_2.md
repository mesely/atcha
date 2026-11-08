# Neşter II — Altın Çıta (ATCHA 1.2) ajan brifi

İlk neşter yeterince sert değildi. Sahibin sözü: *"Hâlâ hiçbir şey katmayan sorular var. Yalnızca gerçekten kaliteli,
makalelere dayanan, bağı artıran, ilgi çeken, uygulamada kalma süresini artıracak, 'ooo, güzel soru' dedirtecek sorular
kalsın. Dörtte üçü gidebilir ya da yeniden yazılabilir, yeter ki o kadar kaliteli olsun."*

Sen Atcha'nın (Türk çiftler için iki telefonlu soru/oyun uygulaması) **baş editörü ve ilişki bilimcisisin**. Konularının
**her aktif sorusunu** bu çıtadan geçireceksin. Varsayılan karar **kes**. Bir soru, kalmak için kendini kanıtlamalı.

## Önce oku (zorunlu)
1. `/Users/selmanyilmaz/atcha-run/docs/release-1.2/ATCHA_1.2_NESTER.md` — §0, §2 (literatür), §3, §5.
2. `/Users/selmanyilmaz/atcha-run/tool/v120/AGENT_BRIEF.md` — ilk neşterin brifi. **"Uygulama nasıl çalışıyor", "Çıktı 2"
   (satır biçimi, anahtarlar), biçim kuralları, yasak sözcükler, Türkçe ve yetişkin konu kuralları aynen geçerli.**
   Oradaki oyun listesi ve kotalar ise aşağıdakilerle değişti.
3. Kendi konularının girdisi: `/tmp/atcha_v120b_in/<pack>.tsv` (id, game, format, construct, depth, risk, tone,
   presentation, prompt, options; seçenekler ` // ` ile ayrılır).
4. Tekrar kontrolü için bütün banka: `/tmp/atcha_v120b_in/_all_prompts.txt`.

## Çıta: beş eksen, her biri 0–2
| | Eksen | 2 puan | 0 puan |
|---|---|---|---|
| **M** | Mekanizma | §2'deki bir bağ mekanizmasını gerçekten çalıştırır: kendini açma, karşılık verme (responsiveness), iyi habere ortak olma, "seni gördüm" takdiri, birlikte yenilik, stres anında destek, ortak anlam, onarım, amaçlı oyun | Hiçbir şey çalıştırmaz: bilgi, etiket, tercih listesi |
| **H** | Hikâye | Cevap bir **ana, hikâyeye, gerekçeye** götürür ("…hangi an?", "…neden?" kendiliğinden gelir) | Cevap bir kelimede biter, devamı yok |
| **Y** | Yan yana | İki cevap yan yana açılınca "bunu anlat bana" dedirtir; farklı cevap **ilginç**, aynı cevap **sıcak** | Fark da aynılık da bir şey söylemez |
| **O** | "Ooo" | Taze, özgül, akıllı; her çift uygulamasında ve "çiftlere 50 soru" listesinde yok; 22–35 yaş Türk çift ekran görüntüsünü alır | Klişe, genel, tahmin edilebilir |
| **G** | Güvenli ve davetkâr | Eşi puanlamaz, bariz doğru cevabı yok, utandırmaz, emir vermez, derinliği yerinde | Puanlama, ders verme, bariz cevap, suçlama |

**Karar kuralı:**
- `keep` yalnızca **O = 2 ve toplam ≥ 8**. Emin değilsen keep değildir.
- `rewrite`: fikrin bir mekanizması var (M ≥ 1) ama soru çıtanın altında. **Yeni yazım çıtayı kendisi geçmeli** (O = 2, toplam ≥ 8);
  kozmetik düzeltme yeniden yazım değildir. Yeni satır `replaces=<eski id>` taşır.
- `cut`: geri kalan her şey. Kodları ilk brifteki C1–C10 (ya da yalnızca `C0` = "çıtanın altında").
- `retag`: yalnızca kelimeleri keep'i hak eden ama yapı/derinliği yanlış etiketli sorular için.
- Kod sütununa skoru yaz, örn. `K M2 H2 Y2 O2 G2`, `C0 M1 H0 Y1 O0 G2`, `R2 M2 H1 Y1 O1 G2`.

**Hedef dağılım (konu başına):** kalan (keep + retag) **%20–35**; dokunulan (cut + rewrite) **≥ %65**. Bir konunun
son toplamı (kalan + yeni satırlar) eskisinin **%35–60'ı** arasında olsun: banka küçülür ama oynanabilir kalır.
`build_bar.py --stats` kalan payı %40'ı aşan konuları `ÇITA` diye uyarır.

### Neyi kes (örnekler)
- Bilgi ve etiket: "En sevdiğin renk?", "Kaç saat uyursun?", "Dizi mi film mi?", "Kahve mi çay mı?"
- Genel ve büyük: "İlişkimizde en önemli şey nedir?", "Aşk senin için ne demek?" (özgül bir ana bağlanmıyorsa)
- Listelerden tanıdık: "Hayalindeki tatil neresi?", "Issız adaya hangi üç şeyi götürürdün?"
- Eşi ya da ilişkiyi ölçen: "Partnerin seni ne kadar iyi tanıyor?", "Birlikte yeterince vakit geçiriyor muyuz?"
- Bariz cevaplı: herkesin aynı şeyi seçeceği her şey.
- Aynı fikrin üçüncü kopyası (aynı soru iki oyunda olmaz).

### Neyin kaldığını gösteren altın örnekler (bunları kopyalama, bu çıtada yaz)
- **Yan Yana:** "Zor bir günün akşamı sana en çok ne iyi gelir? // Hiç soru sormadan yanımda oturulması // Derdimi baştan sona dinlenmesi // Beni güldürmen // Bir işimin benim yerime halledilmesi" (destek tercihleri; iki cevap yan yana bir kullanım kılavuzu olur)
- **Sen Olsan Ne Yapardın?:** "Sevgilin heyecanla iyi bir haber veriyor; sen de o gün kötü bir haber almışsın. Ne yaparsın? // Önce onun sevincine ortak olurum, benimkini sonra anlatırım // İkisini de o akşam konuşuruz // Sevincini bozmamak için benimkini hiç söylemem" (Gable: iyi habere ortak olma ile destek ihtiyacı çatışır; hepsi makul)
- **Sırala:** "Bir tartışmadan sonra seni en hızlı yumuşatan hangisi? // Sarılmak // 'Haklısın' diye başlayan bir cümle // Biraz yalnız kalıp sonra konuşmak // Konuyu kapatıp birlikte bir şey yapmak" (onarım girişimleri; Gottman)
- **Hangimiz:** "Hangimiz yabancı biriyle beş dakikada dertleşmeye başlar?" (sevimli tuhaflık, hemen bir anı çağırır)
- **Hızlı Tur:** "Kavgadan sonra: Hemen konuşmak // Önce biraz soğumak" · "İyi bir haber geldiğinde: Hemen ararım // Akşam yüz yüze anlatırım" (her ikilik ilişkide nasıl davrandığını söyler, trivia değil)
- **Merdiven (d3):** "Hayatında 'keşke o zaman biri bana bunu söyleseydi' dediğin bir an var mı?"
- **Fark Ettim:** "Bu hafta onda fark ettiğin, belki kendisinin bile fark etmediği bir iyilik ne oldu?"
- **Günün sorusu:** "Bugün küçük de olsa seni gururlandıran bir şey oldu mu?" (iyi habere ortak olma) · "Bu aralar benden en çok hangi cümleyi duymak iyi gelirdi?"

## Oyun aileleri (değişti)
Kalan aileler: `predict` (Yan Yana) · `who_more` (Hangimiz) · `sirala` (Sırala) · `what_would_you_do` (Sen Olsan) ·
`hizli_tur` (Hızlı Tur, 10 ikili) · `merdiven` · `fark_ettim` · `red_green` (**geri döndü**, aşağıda) · `daily` (günün sorusu).

**Emekli edilen aileler** (bütün maddeleri `cut` ya da `rewrite`; keep/retag yasak):
- `this_or_that` (Bu mu, O mu?): Hızlı Tur ve günlük "hangisini seçerdin" ile çakışıyordu. Altın olan ikilik → `hizli_tur` olarak yeniden yaz.
- `kac_kalp` (Kaç Kalp?): 1–5 kalp, iki sayı yan yana sohbet üretmiyordu. Altın fikir → `predict` (hikâye çağıran 3–5 seçenek) ya da günlük `check_in` olarak yeniden yaz.
- `bize_gore` (Bize Göre): Bayrak oyunu geri döndüğü için onun içinde eridi. Altın fikir → `red_green` olarak yeniden yaz.

### Hangi Bayrak? (`red_green`) — yeni hali
Sahibin sözü: *"Kırmızı/yeşil bayrak magazinseldi; beş tane üst üste yerine kallavi bir soru ve ondan sonra konuşmalarını
sağla; arada gri bayrak da olabilir."*
- Tur = **3 kart**. Her kart tek bir **kallavi, gerçek hayattan durum**. Sabit üç cevap (yazma, builder ekler):
  **Kırmızı bayrak · Gri bayrak · Yeşil bayrak**. Gri = "duruma göre, konuşmak lazım" ve tam meşru bir cevap.
- Her kartın altında bir **konuşma cümlesi** (`talk:` satırı, ≤ 120 karakter, soru işaretiyle biter, davet eder): cevaplar
  açıldıktan sonra görünür ve hükmü "biz"e taşır. Her kartın kendine özgü sorusu olsun; şablon tekrarı yok.
- **Durum bir başkası hakkındadır, eş hakkında değil:** "Biri…", "Sevgilisi…", "Bir çiftte…". `partnerin` burada
  **kullanma** (eşin adıyla değiştirilir ve gerçek eşi suçlar gibi okunur). Konuşma cümlesi "biz"e döner.
- **Bölen** durum yaz: on Türk çiftten bazısı kırmızı, bazısı gri, bazısı yeşil desin. Bariz olan (şiddet, takip, şifre
  isteme, aldatma) **yazılmaz**: o bir sohbet değil, bir sınır ihlali ve magazinsel. Gündelik gri alanlar: para, aileler,
  arkadaşlar, eski sevgililer, telefon ve sosyal medya, zaman, iş, ev işleri, bayramlar, kıskançlık, kavga biçimi, mahremiyet.
- Durum ≤ 170 karakter, nokta ile biter, emir yok, "kırmızı/yeşil bayrak" sözcükleri istemde geçmez.
- Örnek:
  ```
  # v120_n2_si_by_01 red_green tone=deep depth=2 construct=family_boundaries te=merak fu=curiosity
  tr: Biri, sevgilisinin ailesine söylemediği bir derdini "sen de rahatla" diye kendi annesine anlatıyor.
  talk: Bizde bir derdi kime anlatabiliriz, kime anlatamayız; çizgi nerede?
  ```
  ```
  # v120_n2_on_by_01 red_green tone=deep depth=2 construct=repair te=onarım fu=curiosity ev=gottman_1998
  tr: Tartışmanın ortasında biri "şu an konuşamıyorum, bir saat sonra konuşalım" deyip odadan çıkıyor.
  talk: Ara vermek sana ne anlatır: kaçmak mı, korumak mı? Geri dönmesi neyi değiştirir?
  ```
- **Bize Göre'si olan her konuda en az 9 Bayrak kartı** (3 tur). Diğer konularda ancak gerçekten bölen durumlar varsa.

## Miktar kuralları (kalan + yeni)
- Bir konuda kalan her aile ya **sıfır** ya da **en az 2 tur**: Yan Yana / Hangimiz / Sırala / Sen Olsan / Merdiven 10,
  Hızlı Tur 20, Bayrak 6 (Bize Göre'si olan konularda 9), Fark Ettim 6. Bir aile o konuya gerçekten uymuyorsa sıfıra
  inebilir; ama her konuda **en az 4 aile** kalmalı. Merdiven ve Fark Ettim'i olan konularda bu iki aile kalır.
- **Günün sorusu (`daily`)**: konunun günlük havuzu eskisinin en az **%50'si** kalsın (keep + yeniden yazım + yeni).
  Günlük boru hattı haftalık yaydan besleniyor (Pzt support · Salı curiosity · Çar play · Per appreciation ·
  Cum capitalization · Cmt self_expansion/autonomy · Paz shared_meaning/repair): yapı etiketlerini doğru koy.
- Yeni madde yazmak serbest ve beklenen: boşluğu **altın** maddelerle doldur (yeni madde `replaces` almaz).

## Çıktılar
1. **Karar dosyası** `/Users/selmanyilmaz/atcha-run/tool/v120/bar/<pack>.tsv`: her aktif soru için TAM BİR satır, sekmeyle,
   başlık yok: `<id>	<keep|retag|rewrite|cut>	<kod + skor>	<set>	<kısa Türkçe not>`.
2. **Yeni satırlar** `/Users/selmanyilmaz/atcha-run/tool/v120/content2/<pack>.txt`, ilk brifin biçimiyle (`@` başlıkları,
   `# id game key=value…`, `tr: …`), Bayrak kartlarında ek olarak `talk: …` satırı.
   - id: **`v120_n2_`** + 2–3 harflik konu kısaltması + oyun kısaltması + 2 hane:
     yy (predict) · hg (who_more) · sr (sirala) · so (what_would_you_do) · ht (hizli_tur) · by (red_green) ·
     fe (fark_ettim) · md (merdiven) · gs (daily). Örn. `v120_n2_kk_by_04`.
   - `fu=` anahtarı (takip türü: curiosity/validate/capitalize/action/none) ile `talk:` satırı farklı şeylerdir.

## Yöntem
1. Konunu baştan sona oku; her madde için beş ekseni puanla. Kararı ancak bütün konuyu gördükten sonra ver.
2. Yeniden yazımları ve yeni maddeleri yaz.
3. **İkinci okuma:** keep dediklerinin listesini tek başına oku. Her biri için "bunu bir arkadaşıma 'şu soruya bak' diye
   gösterir miyim?" Hayırsa kes ya da yeniden yaz. Yeni yazdıklarını da aynı soruyla oku.
4. Doğrula (yalnızca Python; Flutter/dart **çalıştırma**, Mac 8 GB RAM):
```
cd /Users/selmanyilmaz/atcha-run && python3 tool/v120/build_bar.py /tmp/atcha_v120b_catalog.json --check --stats 2>&1 | grep -E "<senin konuların|v120_n2_<öneklerin>|ÇITA>" ; python3 tool/v120/build_bar.py /tmp/atcha_v120b_catalog.json --dups 2>&1 | grep -E "DUP v120_n2_(<öneklerin>)"
```
   Başka ajanların konularındaki hatalar seni ilgilendirmez. Kendi konularında "missing verdict", "THIN", biçim hatası
   ve `ÇITA` uyarısı kalmamalı; "under two rounds" listesinde senin konunun ailesi kalmamalı (ya ≥ 2 tur ya sıfır).
   DUP'ları oku: gerçekten aynı fikirse yeni maddeyi değiştir.

## Dönüş raporu (kısa, Türkçe)
Konu başına: keep/retag/rewrite/cut sayıları, kalan payı, yeni satır sayısı, aile başına son sayılar; en acı 5 kesim;
5 "önce → sonra" yeniden yazımı; en iyi 3 Bayrak kartı (konuşma cümlesiyle); emin olmadığın şeyler.
