# ATCHA 1.2 — Neşter: ilişki bilimi literatür taraması, soru bankası ve oyun formatı kararları

> **Durum.** 8 Kasım 2026, otonom çalışma oturumu. Bu doküman hem bir literatür taraması hem de uygulanmış kararların gerekçesidir. Kararlar kod ve migration olarak `claude/blissful-brown-mn2tlj` dalına işlendi (yerel commit'ler; **hiçbir şey Supabase prod'a uygulanmadı**, prod'a basmak sahibin onayını bekler).
>
> **Kanıt etiketleri** (1.1 disiplini): **[S]** bilimsel kanıt · **[A]** Atcha kodu/kataloğu · **[U]** Atcha kullanımı (N = 1 çift) · **[C]** kültürel · **[I]** çıkarım / editoryal yargı. Güven: YÜKSEK / ORTA / DÜŞÜK. ✔ = kaynak Crossref'te yazar + yıl + başlık olarak doğrulandı (1.1'in 612 DOI'lik listesi `docs/release-1.1/ATCHA_1.1_REFERENCES.md` ya da bu oturumdaki yeni sorgular, §9).
>
> **Okuma kuralı.** Etki büyüklüklerinin çoğu Batılı, çoğunlukla heteroseksüel, çoğunlukla öz-bildirim ve kesitsel örneklemlerden gelir; **Türkiye'de yapılmış bir müdahale denemesi yoktur.** Bu dokümanın hiçbir cümlesi "Atcha ilişkinizi iyileştirir" iddiasını desteklemez. Sayılar hipotezdir, vaat değildir.

---

## 0. Bir sayfada karar

> **Neşter II (9 Kasım 2026, §10) bu tablonun üç satırını değiştirdi:** sahip ilk neşteri yeterince sert bulmadı. Banka
> "ooo, güzel soru" çıtasından yeniden geçti (3.126 → 1.679 aktif; eski soruların yalnızca %22'si kaldı). **Bayrak geri
> döndü** (*Hangi Bayrak?*: üç kallavi durum, kırmızı · gri · yeşil, her kartın altında bir konuşma cümlesi);
> **Bize Göre** onun içinde eridi; **Kaç Kalp?** ve **Bu mu, O mu?** emekli.

| | Karar | Neden (en güçlü kanıt) |
|---|---|---|
| **Benzerlik ödülü** | Sonuç ekranı artık "kaçında aynı yerdeydiniz"i başarı gibi sunmuyor; farklar "konuşmaya değer köşe" olarak çerçeveleniyor. *Ne Kadar Benziyoruz?* → **Yan Yana**. | Benzerlik, çift memnuniyetindeki varyansın **%0,5'inden azını** açıklıyor (Dyrenforth vd. 2010 ✔); 43 boylamsal veri setinde benzerlik zayıf, ilişkiye özgü algılar güçlü yordayıcı (Joel vd. 2020 ✔) [S, YÜKSEK] |
| **Kırmızı/Yeşil Bayrak** | **Emekli.** Yerine **Bize Göre**: bir davranış + "Bize uyar · Konuşalım · Bize göre değil". Bayrak dili bir *kişiyi eleme* dilidir; sizin ilişkinizin *ortak normunu kurma* dili değildir. Bariz cevaplı maddeler (yüzlercesi) sohbet üretmiyor. | Kontrol davranışlarını "eşit seçenek" gibi sunmak normalleştirir (1.1 F5 [A/I]); sosyal istenirlik bariz maddelerde bilgi taşımaz [I]; ortak kural konuşması "kaymak yerine karar vermek" (Stanley) çizgisinde [I] |
| **Hangimiz Daha…?** | Kalıyor; **olumsuz özellik atfeden** maddeler (kim daha inatçı, kim daha dağınık, kim daha kıskanç…) çıkarıldı/yeniden yazıldı. Kalan maddeler sevimli tuhaflık ya da güçlü yan. | Eşe olumsuz, kalıcı özellik atfetmek memnuniyetsizlikle ilişkili; "kim daha kötü" turu karşılaştırma ve suçlama doğurur [S/I]; eşi öven takdir (other-praising) en güçlü şeritte (Algoe vd. 2016 ✔) |
| **Kaç Kalp?** | **Eşi ya da ilişkiyi puanlayan** cümleler ("Partnerim beni dinler", "Birlikte zamanımız yeterli") çıkarıldı; yerini kendi ihtiyaç ve hislerini söyleyen cümleler aldı. | Algılanan duyarlılık mekanizmadır ama **puana dönüşürse eşi notlar** (1.1 §5.5); güvensizliği yüksek kişide "az kalp" görmek kaygıyı besler (Lemay & Clark 2008 ✔) [S/I] |
| **Bizim Quizimiz** | Kalıyor; ama tahmin sorusu artık **yalnızca hafif, risksiz (R0, derinlik ≤ 2, yakınlık katmanı 0)** cevaplardan üretiliyor. | Tehdit içeren konularda isabet yakınlığı düşürebilir (Simpson vd. 2003 ✔); isabet–memnuniyet ilişkisi küçük (r ≈ .13; Sened vd. 2017 ✔) [S, ORTA] |
| **Yeni: Fark Ettim** | Eşte bu hafta fark edilen bir şey + bunun onun hakkında söyledikleri (3 kart). Takdirin "seni gördüm" biçimi. | Eşi öven teşekkür, kendine fayda anlatan teşekkürden daha çok yakınlık doğurur (Algoe, Kurtz & Hilaire 2016 ✔); minnet ifadesi ilişki bakım davranışını artırır (Lambert & Fincham 2011 ✔); güvensiz bağlanmanın zararını tamponlar (Park vd. 2019 ✔) [S, ORTA-YÜKSEK] |
| **Yeni: Merdiven** | 5 basamak, D1'den D3'e yavaşça derinleşen karşılıklı açılma; basamaklar sırayla gelir. | Kademeli karşılıklı açılma yakınlık üretir (Aron vd. 1997 ✔; Sprecher vd. 2013 ✔); insanlar derin sohbetin ne kadar iyi geleceğini **küçümser** (Kardas vd. 2022 ✔); çiftler arasında bile tutku artışı (Welker vd. 2014 ✔) [S, ORTA] |
| **Yeni: Yanımda** (konu) | Destek ve dışarıdan gelen stres: "bugün sana ne iyi gelir — dinlenmek mi, akıl mı, dikkat dağıtmak mı, biraz yalnızlık mı?" | İkili başa çıkma, memnuniyetle en güçlü ilişkili bağlam değişkeni (72 örneklem, r = .45; Falconier vd. 2015 ✔); dış stres günlük tepkiselliği artırır (Neff & Karney 2009 ✔); desteğin **türünü** sormak, yanlış destekten korur (Girme vd. 2015 ✔) [S, YÜKSEK] |
| **Günlük boru hattı** | Haftalık **işlev yayı** (Pzt destek · Sal merak · Çar oyun · Per takdir · Cum iyi haber · Cmt yenilik · Paz anı ve anlam), **derinlik kapısı** (az birlikte açılmış çiftte en çok D2), tek ağır madde/gün, gün daima olumlu biter. | Dış stres önce (Neff & Karney 2009); olumlu şerit güvenli (Gable 2004 ✔, Algoe 2010 ✔); kaçınmacı kişi olumlu deneyimden daha çok kazanıyor (Stanton vd. 2017 ✔); derinlik açık davet olmalı (Lemay & Clark 2008) [S/I] |
| **Bağımlılık** | Evet ama **etik**: merak boşluğu (mühürlü açılış), karşılıklılık, küçük tamamlanmış setler, çeşitlilik, kendi sözlerinizden gelen ödül. **Seri kaybı, suçluluk, sayaç yok.** | Kontrol edici ödüller içsel motivasyonu oyar (Deci vd. 1999 ✔); bozulan seri sonraki katılımı düşürür (Silverman & Barasch 2022 ✔); alışkanlık bir günü kaçırınca bozulmaz (Lally vd. 2009 ✔) [S, ORTA] |

**Soru bankasında ne oldu (özet; ayrıntı §7):** 2.793 aktif sorunun **her biri** neşterden geçti, sonra iki bağımsız okumadan daha: 1.162 tut · 274 yeniden etiket · 480 yeniden yaz · 877 çıkar, artı 1.209 tamamen yeni soru. Neşter bankanın **%58'ine** dokundu; yeni bankanın yarısından fazlası yeni yazım. 44 rehber ve 100 buluşma fikri de davet diline çevrildi.

---

## 1. Yöntem

1. **Katalog gerçeği.** Bütün migration'lar PGlite'ta yeniden oynatıldı (`tool/v112/dump_catalog.mjs`), 2.793 aktif soru, 29 konu, 10 oyun ailesi döküldü [A].
2. **Kod gerçeği.** Oyun ekranı soruyu **formatına** göre çiziyor (metin · seçenek · ikili · ölçek · kim · sıralama); oyun türü yalnızca isim, görsel ve sonuç cümlesini belirliyor (`lib/design/tokens.dart`, `game_result_screen.dart`). Günlük seçim `pick_daily_question` + `ensure_daily_rounds` (son hali `20261028001000_v110_daily_intimacy.sql`) [A].
3. **Literatür.** 1.1 fazının 612 DOI'lik doğrulanmış listesi temel alındı; neşterin yeni ihtiyaç duyduğu 16 kaynak bu oturumda Crossref API'si ile doğrulandı (§9). Web arama aracı bu oturumda çalışmadı; doğrulama doğrudan Crossref'e yapıldı. Etki büyüklükleri yalnızca okunmuş özetlerden alındı.
4. **Neşter.** Her soru aynı kurallarla (§5) okundu: *tut · yeniden etiketle · yeniden yaz · çıkar*. Yeniden yazılan soru **yeni kimlik** alır, eskisi pasife çekilir (silinmez): böylece "bu soruyu daha önce gördünüz" geçmişi ve eski cevaplar bozulmaz, `activity_items` zaten sorunun anlık kopyasını tutar.
5. **Kayıt.** Her kararın gerekçe kodu `tool/v120/scalpel/*.tsv` dosyalarında, migration'lar `tool/v120/build_scalpel.py` ile üretilir ve PGlite'ta doğrulanır.

---

## 2. Mekanizmalar: neyin işe yaradığına dair literatür

### 2.1 Samimiyetin süreç modeli: soru değil, *soru + açılış + ilk tepki*

Yakınlık, bir kişinin açılması ve diğerinin bunu **anlaşıldığını, onaylandığını, önemsendiğini** hissettirecek şekilde karşılamasıyla büyür (Reis & Shaver 1988; günlük veriyle Laurenceau, Barrett & Pietromonaco 1998 ✔; evlilikte Laurenceau, Barrett & Rovine 2005 ✔). Açılma tek başına zayıf; **algılanan duyarlılıkla karşılanan açılma** etkiyi taşıyor [S, YÜKSEK]. "Anlaşıldığını hissetmek" kendi başına bir mekanizma (Reis, Lemay & Finkenauer 2017 ✔).

**Neşter kuralı.** Bir soru, açılışından sonra *bir tepkiyi davet etmiyorsa* (sadece "aynı/farklı" üretiyorsa) zayıftır. İyi soru: (a) somut bir an ya da tercih ister, (b) iki cevap yan yana durduğunda bir "Bunu biraz anlatır mısın?" doğal gelir. Kötü soru: cevabı tek kelimelik, merak uyandırmayan, iki cevap yan yana gelince söylenecek bir şey bırakmayan bilgi sorusu ("Günde kaç bardak çay içersin?").

### 2.2 Bağlanma: insanları sınıflandırma, *işlevleri* tasarla

Yetişkin bağlanması iki boyutludur (kaygı, kaçınma), ilişkiye özgüdür ve kişi içinde dalgalanır; sabit bir "stil" etiketi savunulamaz (Fraley 2019; Girme vd. 2018 ✔). Türkçe ölçüm uyarlaması vardır (YİYE-II; Selçuk, Günaydın, Sümer & Uysal 2005 ✔) ama **Atcha bir ölçek uygulamaz, davranıştan bağlanma çıkarmaz**: davranıştan çıkarımın geçerliliği yok, ECR ticari lisans ister (1.1 §5.2).

Bunun yerine soru bankası, bağlanma kuramının **iki işlevini** hedefler:

- **Güvenli liman** — sıkıntıda yanında olmak. Destek, dış stres, zor gün. Bankada **hiç yoktu** (12 yapıdan hiçbiri `support` değildi) → **Yanımda** konusu ve `support` yapısı eklendi.
- **Güvenli üs** — eşin keşfini, hedeflerini, büyümesini desteklemek (Feeney & Collins 2015 ✔). Michelangelo olgusu: eş, kişinin ideal benliğine doğru "yontar" (Drigotas vd. 1999 ✔; Rusbult, Finkel & Kumashiro 2009 ✔); büyümeye yönelik destek ilişki kalitesini artırır (Overall, Fletcher & Simpson 2010 ✔). → Kariyer, gelecek ve günlük havuzda "senin hedefin, benim desteğim" maddeleri.

**Kaygı boyutu yüksek bir kişi için** (kim olduğunu bilmeden, herkes için güvenli tasarım):
- Güvensizliği dile getirmek, karşılık güvence olsa bile, güvenceye inanılmadığında döngüyü sürdürebilir ("yumurta kabukları üzerinde yürümek"; Lemay & Clark 2008 ✔). → **"Hangimiz daha çok seviyor/özlüyor/emek veriyor?"** türü yatırım karşılaştırmaları çıkarıldı. Her iki kalbin yan yana göründüğü "eşimi/ilişkimizi puanla" cümleleri çıkarıldı.
- Eşin minnet ifadesi, bağlanma kaygısının ilişki memnuniyetine zararını tamponluyor (Park, Impett, MacDonald & Lemay 2019 ✔). → Takdir şeridi büyütüldü, **Fark Ettim** eklendi.
- Eşin ne düşündüğünü *tahmin etmek* yerine *sormak* daha isabetli (Eyal, Steffel & Epley 2018 ✔). → Tahmin mekaniği yalnızca hafif, risksiz konularda.

**Kaçınma boyutu yüksek bir kişi için:**
- Destek "ya hep ya hiç": kaçınmacı kişi için **çok fazla** pratik destek ters tepebiliyor (Girme, Overall, Simpson & Fletcher 2015 ✔). → Destek maddeleri her zaman **türünü sorar** ("ne iyi gelir?") ve "biraz yalnız kalmak"ı meşru bir seçenek olarak sunar.
- Kaçınmacı kişiler **olumlu ilişki deneyimlerinden** daha çok kazanıyor (Stanton, Campbell & Pink 2017 ✔); çatışmada eşin yumuşatıcı tavrı savunmaları azaltıyor (Overall, Simpson & Struthers 2013 ✔). → Günlük akış olumlu ve oyunlu şeritle açılır; derinlik **davettir**, zorunlu değildir; metin yazmak istemeyene seçenekli format her zaman vardır.
- Güvenlik zamanla ilişki durumlarıyla revize olabilir (Arriaga, Kumashiro, Simpson & Overall 2018 ✔): tekrar eden, öngörülebilir, güven veren küçük etkileşimler. → Haftalık yay her hafta aynı ritimde döner (öngörülebilirlik), içerik değişir (yenilik).

### 2.3 Benzerlik ≠ uyum

- Kişilik benzerliği, üç ulusal örneklemde aktör ve eş etkileri kontrol edildikten sonra memnuniyetin **< %0,5**'ini açıklıyor (Dyrenforth, Kashy, Donnellan & Lucas 2010 ✔).
- Gerçek benzerlik mevcut ilişkilerde çekimi yordamıyor; *algılanan* benzerlik yordayıcı (Montoya, Horton & Kirchner 2008 ✔).
- 43 boylamsal çalışmada ilişki kalitesinin en güçlü yordayıcıları **ilişkiye özgü algılar** (algılanan eş bağlılığı, takdir, cinsel doyum, algılanan eş memnuniyeti, çatışma); bireysel farklar ve benzerlik çok az ekliyor (Joel vd. 2020 ✔).
- Çiftlerde duygusal yakınsama zamanla oluşabiliyor, ama bu bir *süreç*, bir test sonucu değil (Gonzaga, Campos & Bradbury 2007 ✔).

**Neşter.** "Beş sorunun beşinde aynı yerdeydiniz" + özel kutlama sahnesi, kullanıcıya *aynı olmak iyidir* dersini veriyordu [A]. Yeni çerçeve: kutlama sahnesi kalktı; başlık yalnızca ne olduğunu söyler ("Beş sorunun üçünde aynı yerdeydiniz"), her sonucun altındaki satır **"Bu bir uyum puanı değil. Farklı cevaplar, birbirinizi tanımanın en kısa yolu."** der; hepsi aynıysa başlık "nedenleri de aynı mı?" diye merak açar. Aynı ve farklı eşit değerde, hiçbiri skor değil (başlığa sığdırılan uzun çerçeve küçük ekranda altı satıra taşıyordu; açıklama alt satıra indi). Oyunun adı da *Yan Yana* oldu.

### 2.4 "Beni ne kadar tanıyorsun?" zayıf ve bazen zararlı

- Empatik isabet ile memnuniyet arasındaki ilişki küçük (r = .13; Sened vd. 2017 ✔).
- İlişkiyi tehdit eden düşünceler hakkında isabet yakınlığı **düşürüyor** (Simpson, Oriña & Ickes 2003 ✔).
- Mutlu evliliklerde "genel hayranlık + özel isabet" birlikte işliyor (Neff & Karney 2005 ✔): yani eşi doğru tanımak değerli, ama bir **sınav** olarak değil, bir **merak** olarak.

**Neşter.** Eşi tahmin etme 1.0.9'da zaten çıkarılmıştı; kalan tek tahmin yüzeyi *Bizim Quizimiz*. Artık yalnızca hafif cevaplardan soru üretir. `empathic_accuracy` etiketi, içeriği "eşin iç dünyasını doğru okumak" olmayan maddelerden kaldırıldı (1.1 F2: 299 maddede yanlış etiket).

### 2.5 Takdir ve minnet: en güçlü, en ucuz şerit

- Günlük minnet, ilişki için "güçlendirici doz" (Algoe, Gable & Maisel 2010 ✔); *bul–hatırlat–bağla* işlevi (Algoe 2012 ✔).
- **"Sen"i teşekküre koymak**: eşin iyi niteliğini öven teşekkür, yalnızca kendi faydasını anlatandan daha çok yakınlık doğuruyor (Algoe, Kurtz & Hilaire 2016 ✔).
- Minnet ifadesi ilişki bakım davranışını artırıyor (Lambert & Fincham 2011 ✔); güvensiz bağlanmanın zararını tamponluyor (Park vd. 2019 ✔).
- **Sınır:** eş duyarsız algılandığında zorla minnet ters tepebilir (Algoe & Zhaoyang 2016 ✔). → Takdir **davettir**, kota değildir; "hangimiz daha çok teşekkür ediyor" yoktur.

### 2.6 İyi haber: birlikte sevinmek

Olumlu bir olayı paylaşmak ve **aktif-yapıcı** karşılık görmek, olayın kendisinin ötesinde iyi oluş ve ilişki yararı sağlıyor (Gable, Reis, Impett & Asher 2004 ✔; Gable, Gonzaga & Strachman 2006 ✔; Gable & Reis 2010 ✔) [S, ORTA-YÜKSEK]. → Cuma günü iyi haber günü; iyi haber maddeleri "olanı anlat" + "nasıl kutlanmak istersin" ekseninde.

### 2.7 Stres ve ikili başa çıkma: en büyük boşluk

- İkili başa çıkma ile ilişki memnuniyeti: 72 örneklem, **r = .45** (Falconier, Jackson, Hilpert & Bodenmann 2015 ✔) — bankanın hiç hedeflemediği en güçlü değişken.
- Dış stres, günlük ilişki olaylarına tepkiselliği artırıyor ve uyumlu süreçleri bozuyor (Neff & Karney 2009 ✔; 2004 ✔). Türkiye'de ekonomik baskı yüksek (1.1 §6.6 [C]).
- Desteğin türü önemli; yanlış tür ters tepiyor (Girme vd. 2015 ✔); ekonomik zorlanmada çift süreçleri (Falconier & Epstein 2011 ✔).

**Neşter.** Yeni yapı `support`, yeni konu **Yanımda** (ücretsiz; destek ve stres herkesindir), pazartesi günü "bu hafta seni ne bekliyor?". Her destek maddesi *türü sorar*, eşin destek becerisini puanlamaz.

### 2.8 Yenilik ve kendini genişletme

- Yeni ve hafif heyecan verici ortak etkinlik kısa vadede ilişki kalitesini artırıyor (Aron vd. 2000 ✔); 4 haftalık "heyecan" müdahalesi bekleme listesine göre heyecanı ve memnuniyeti artırdı (Coulter & Malouff 2013 ✔, RKÇ).
- Kendini genişleten etkinlikler uzun ilişkide arzuyu destekliyor (Muise vd. 2019 ✔); "buluşma gecesi" ancak iki taraf da istekli ve duyarlıysa bakım işlevi görüyor (Girme, Overall & Faingataa 2014 ✔); yakınlık hedefli plan yapmak (Harasymchuk vd. 2021 ✔).

**Neşter.** *Bu mu, O mu?* ve *Hızlı Tur*'daki bağlamsız tercih soruları ("Telefon mu, yüz yüze mi?") ya çıkarıldı ya da **birlikte yapılacak somut bir yeniliğe** bağlandı ("Bu cumartesi: hiç gitmediğimiz bir semt mi, bildiğimiz kafe mi?"). Cumartesi yenilik günü.

### 2.9 Derin sohbet ve açılma merdiveni

- Aron'un 36 sorusu: yabancılar arasında 45 dakikada kademeli karşılıklı açılma yakınlık üretti (Aron vd. 1997 ✔). Bu etki **yerleşik çiftler için kanıtlanmış değil**; iddiası ödünç alınmaz.
- Sırayla açılmak, tek taraflı açılmadan daha çok sevgi doğuruyor (Sprecher, Treger & Wondra 2013 ✔).
- İnsanlar derin sohbetin garipliğini abartıp bağlayıcılığını küçümsüyor (Kardas, Kumar & Epley 2022 ✔).
- Çiftler başka bir çiftle yüksek açılma–duyarlılık etkileşimi yaşayınca kendi aralarındaki tutku arttı (Welker vd. 2014 ✔).
- Soru sormak ve takip sorusu sevilmeyi artırıyor (Huang vd. 2017 ✔).

**Neşter.** Yeni oyun **Merdiven**: beş metin sorusu, derinliğe göre sıralı (D1 → D3), her basamak bir öncekinden biraz daha kişisel. Derinlik 4–5 rastgele günlük akışa hiç girmez (1.1 §19.2 kapısı).

### 2.10 Çatışma ve onarım

- Gottman'ın fikirleri (yumuşak başlangıç, onarım girişimi, aşağılamanın zararı; Gottman & Levenson 1992, 2000 ✔) kullanılır, **sayıları** (5:1, %90 boşanma tahmini) kullanılmaz: çapraz geçerlemede isabet düşüyor (Heyman & Slep 2001), olumluluk manipülasyonunun ana etkisi yok (1.1 §5.1 #5).
- Doğrudan ama yumuşak tonlu iletişim; dolaylılık değişim üretmiyor (Overall, Fletcher, Simpson & Sibley 2009 ✔; McNulty & Russell 2010 ✔; Overall & McNulty 2017 ✔).
- 21 dakikalık "tarafsız gözlemci" yeniden değerlendirmesi evlilik kalitesini korudu (Finkel vd. 2013 ✔; bağımsız tekrar yok).

**Neşter.** Onarım maddeleri "kim haklı" değil "neyin işe yaradığı" sorusunu sorar. *Sen Olsan Ne Yapardın?* senaryolarında **doğru cevabı belli** seçenek setleri (biri açıkça kötü) yeniden yazıldı: dört seçeneğin dördü de makul bir insanın seçebileceği yollar olmalı, yoksa madde ölçtüğü şeyi değil sosyal istenirliği ölçer [I].

### 2.11 Cinsel iletişim

- Cinsel iletişimin **niteliği**, ilişki memnuniyetiyle sıklıktan daha güçlü ilişkili (r = .43; Mallory 2022 ✔; Mallory, Stanton & Handy 2019 ✔).
- Cinsel açılma doyumla ilişkili (Rehman, Rellini & Fallis 2011 ✔); "daha çok her zaman daha iyi değil" (Muise, Schimmack & Impett 2016 ✔); yaklaşım hedefleri kaçınma hedeflerinden iyi (Impett, Gable & Peplau 2005 ✔).

**Neşter.** Yetişkin paketleri (karşılıklı açık rıza ile) kalır; **önce sevdiklerin**, sıklık sayacı yok, "hoşuna gitmeyeni ısrarla dene" türü maddeler yalnızca *Bize göre değil* normu olarak. Yetişkin bayrak maddeleri Bize Göre'ye taşındı.

### 2.12 Popüler psikoloji tuzakları

- **Sevgi dilleri**: beş sabit kategori, eşleşme hipotezi ve "tek dil" fikri bilimsel incelemeden geçmiyor (Impett, Park & Muise 2024 ✔). → "Senin sevgi dilin hangisi?" türü maddeler yeniden yazıldı: "Bu hafta seni en çok ne sevindirdi?" (somut olay, kategori değil).
- **"Red flag" kültürü**: flört elemesinden gelen, bir *kişiyi* değerlendiren dil [I/C]. İlişkinin içindeki iki kişinin ortak normunu konuşturmak için yanlış araç → Bize Göre.
- **Gottman sayıları**: bkz. §2.10.

### 2.13 Türk bağlamı

- Türk ailesinde *duygusal karşılıklı bağımlılık* modeli: özerklik ve ilişkisellik birlikte var olabilir (Kağıtçıbaşı 2005 ✔). → Aile maddelerinde "aile mi, biz mi" ikilemi yerine "ikisini nasıl birlikte taşırız".
- Kayın, bayram, misafir, düğün masrafı, hayat pahalılığı Türk çiftinin gerçek gündemi (1.1 §6 [C]); bu zenginlik korunur, ama **kontrolü normalleştiren** dengeli seçenekler (şifre, kıyafet, konum) Bize Göre'de "Bize göre değil" ucuna yerleşir.
- Hitap: tekil için sıcak **sen**; çifte davetlerde **siz**. "Partnerin" kelimesi korunur, çünkü uygulama onu eşin adıyla değiştiriyor (`personalizePrompt`, "Hilal'in") [A].

### 2.14 Oyunlaştırma, alışkanlık ve *etik* bağımlılık

- Beklenen somut ödüller içsel motivasyonu azaltıyor (128 deney; Deci, Koestner & Ryan 1999 ✔); oyunların çekiciliği özerklik, yeterlik ve ilişkisellik ihtiyacını karşılamasından geliyor (Ryan, Rigby & Przybylski 2006 ✔; Ryan & Deci 2000 ✔).
- Sınıf içi oyunlaştırma (rozet, lider tablosu) zamanla içsel motivasyonu düşürdü (Hanus & Fox 2015 ✔).
- Bozulan seri sonraki katılımı düşürüyor (Silverman & Barasch 2022 ✔). Alışkanlık ortalama 66 günde oluşuyor, **bir günü kaçırmak süreci bozmuyor** (Lally vd. 2009 ✔).
- Karanlık desenler (suçluluk, sahte aciliyet, zorla devamlılık) kullanıcıya karşı tasarımdır (Gray vd. 2018 ✔).

**Atcha'nın bağımlılık modeli (etik):**

| Kaldıraç | Nasıl | Neden etik |
|---|---|---|
| Merak boşluğu | Mühürlü açılış: eş cevapladı, seninki bekleniyor | Ödül, eşin gerçek sözü; sahte değil |
| Karşılıklılık | "Sıra sende" ama sayaçsız, suçlamasız | İlişkisellik ihtiyacı (SDT) |
| Küçük, biten setler | 3–5 kartlık turlar; Hızlı Tur 1 dakika | Yeterlik; sonsuz kaydırma yok |
| Değişken içerik, sabit ritim | Haftalık yay aynı, sorular hep yeni | Öngörülebilirlik + yenilik |
| Kendi sözünüz ödül olur | Fark Ettim kartları, anılar, Geçmiş | Bilgilendirici tanınma, kontrol edici ödül değil |
| Eşleşme sürprizi | Yan Yana'da ortak zemin, Bize Göre'de "ikimiz de uyar" | Benzerlik ödülü değil; farklar da eşit değerde |

**Yok:** seri kaybı, "X gün kaçırdınız", lider tablosu, ilişki puanı, uyum yüzdesi, sahte geri sayım.

---

## 3. Oyun formatı kararları

| Aile | Önce | Karar | Yeni hali |
|---|---|---|---|
| `predict` *Ne Kadar Benziyoruz?* | 426 | **Yeniden çerçeve + ayıklama** | **Yan Yana**: "İkiniz de kendinizi anlatın, yan yana okuyun." Bilgi/trivia maddeleri ayıklandı; her madde bir hikâye ya da tercih gerekçesi çağırıyor. |
| `kac_kalp` *Kaç Kalp?* | 249 | **Ayıklama** | Yalnızca *kendi* his/ihtiyaç cümleleri; eşi/ilişkiyi puanlayan cümle yok. |
| `hizli_tur` *Hızlı Tur* | 162 | **Tut, ayıkla** | Isınma ve yorgun gün formatı; bağlamsız tekrarlar ("Dizi ya da film?" üç oyunda) tekilleştirildi. |
| `who_more` *Hangimiz Daha…?* | 274 | **Ayıklama** | Olumsuz özellik, yatırım karşılaştırması, suçlama yok; sevimli tuhaflık ve güçlü yanlar. |
| `this_or_that` *Bu mu, O mu?* | 382 | **Ayıklama + yenilik** | Bağlamsız ikilikler azaltıldı; "birlikte" seçimlere (yenilik, plan, ev) bağlandı. |
| `red_green` *Kırmızı/Yeşil Bayrak* | 214 | **Emekli** | Yerine **Bize Göre** (`bize_gore`): üç seçenekli norm kurma. İyi maddeler taşındı, bariz olanlar çıktı. |
| `what_would_you_do` *Sen Olsan Ne Yapardın?* | 308 | **Yeniden yazım** | Seçeneklerin hepsi makul; destek, onarım, sınır senaryoları. |
| `sirala` *Sırala* | 190 | **Tut** | Öncelik farkları en iyi sohbet üreten format; zayıf başlıklar ("Hayatta öncelikler.") tam cümleye çevrildi. |
| `bizim_quiz` *Bizim Quizimiz* | dinamik | **Daralt** | Yalnızca R0, D≤2, katman 0 cevaplardan. |
| `guess` | 35 (pasif oyun) | **Çıkar** | Oyun zaten pasifti; maddeleri de pasife alındı. |
| — | — | **Yeni: Fark Ettim** (`fark_ettim`) | 3 metin kartı, takdirin "seni gördüm" biçimi. |
| — | — | **Yeni: Merdiven** (`merdiven`) | 5 metin kartı, derinliğe göre sıralı. |

**Düşünülüp ertelenen: "İkimiz de Evet".** Her eş bir fikir listesini gizlice *evet / belki / hayır* diye işaretler; yalnızca ikisinin de istediği görünür. Cinsel iletişim ve yenilik için güçlü (reddedilme korkusunu kaldırır), çok da bağımlılık yapıcı bir mekanik [I]. Ama "hayır"ın gizli kalması **sunucu tarafında** açılış kuralının değişmesini (RLS) gerektirir; bu, mahremiyet garantisi olan bir değişiklik ve sahibin kararını ister. §8'de tasarımı var.

---

## 4. Konu (paket) kararları

| Konu | Karar |
|---|---|
| **Yanımda** (`yanimda`, yeni, ücretsiz) | Destek ve dış stres: güvenli liman. `support` yapısı. |
| Takdir & Minnet, İyi Haber, Onarım | Büyümeye devam; Fark Ettim'in ana kaynağı |
| Sınırlar & Kıskançlık, Kıskançlık | Kontrolü normalleştiren maddeler Bize Göre'de "Bize göre değil" ucuna; kıskançlığı aşk kanıtı sayan maddeler çıktı |
| Eğlenceli, Günlük | En çok ayıklanan: bağlamsız trivia |
| Diğerleri | Madde madde neşter (§7) |

---

## 5. Neşter kuralları (her madde bu sırayla okundu)

**ÇIKAR (pasife al)** — madde şunlardan biriyse:
- **C1 Benzerlik/uyum ödülü**: "aynı mıyız", "uyumlu muyuz" sınavı.
- **C2 Eşi ya da ilişkiyi puanlama**: Kaç Kalp'te "partnerim beni …", "ilişkimizde … yeterli"; herhangi bir formatta eşin karakterine not.
- **C3 Olumsuz atıf / suçlama**: "Hangimiz daha inatçı/tembel/kıskanç/dağınık…", "kim daha az…".
- **C4 Yatırım karşılaştırması**: kim daha çok seviyor, özlüyor, emek veriyor, fedakârlık yapıyor.
- **C5 Kontrolü normalleştirme**: şifre, konum, kıyafet, telefon, kimle konuşulduğu; izleme ya da kısıtlamayı eşit bir tercih gibi sunan seçenekler.
- **C6 Bariz cevap**: herkesin aynı "doğru" cevabı vereceği, bilgi taşımayan madde (bayrak maddelerinin çoğu).
- **C7 Bağlamsız trivia**: ilişkiye ya da ortak hayata hiçbir kanca taşımayan, iki cevap yan yana gelince sohbet bırakmayan bilgi sorusu.
- **C8 Tekrar**: aynı fikir başka bir oyunda/konuda zaten var (bankada "aynı soru iki oyunda olmaz" kuralı).
- **C9 Sözde-bilim**: sevgi dili kategorisi, burç, "erkekler/kadınlar şöyledir" kalıbı.
- **C10 Kıskançlığı sevgi kanıtı sayma** ya da baskıyı romantikleştirme.

**YENİDEN YAZ** — fikir değerli ama:
- **R1** soyut ("Sence aşk nedir?") → somut an ("En son ne zaman 'iyi ki' dedin?").
- **R2** tek kelimelik bilgi → tercih + gerekçe çağrısı.
- **R3** seçeneklerden biri açıkça kötü → dört makul seçenek.
- **R4** başlık gibi okunan istem ("Hayatta öncelikler.") → tek başına anlamlı cümle (≤ 90 karakter hedef).
- **R5** emir kipi ("Telefonları kapatın") → davet ("…ister misiniz?") — *Atcha asla emretmez* kuralı.
- **R6** yanlış yapı/derinlik etiketi → içerikten etiketle.
- **R7** soğuk "partnerin" yerine isimle güzel okunan yapı (uygulama "partnerin"i adla değiştirir; korunur).

**TUT** — somut, simetrik (ikisi de cevaplayabilir), açılış sonrası doğal bir "anlat" bırakan, Türkçesi doğal maddeler.

**Etiket kuralı:** `empathic_accuracy` yalnızca eşin iç dünyasını *anlamaya* dönük maddelerde; tercih ve oyun maddeleri `play`/`self_disclosure`. Kanıt kimliği (`evidence_ids`) yalnızca madde yapıyı gerçekten çalıştırıyorsa.

---

## 6. Günlük boru hattı (uygulandı)

### 6.1 Haftalık işlev yayı

Her gün, günün sorusu ve iki turdan **en az biri** o günün işlevinden gelir; diğerleri her zamanki çeşitlilikte. Yay, kullanıcıya bir kural olarak gösterilmez; yalnızca seçimin sıralamasında bir anahtar olarak çalışır (bir kuyruk değil, bir eğilim).

| Gün | İşlev | Yapılar | Neden |
|---|---|---|---|
| Pazartesi | **Güvenli liman** — haftaya başlarken | support, responsiveness | Dış stres önce (Neff & Karney 2009) |
| Salı | **Merak** — iç dünyanı haritalamak | curiosity, self_disclosure | Soru sormak bağ kurar (Huang 2017) |
| Çarşamba | **Oyun** — hafta ortası hafiflik | play | Kaçınmacılar olumlu deneyimden kazanır (Stanton 2017) |
| Perşembe | **Takdir** | appreciation | Minnet tamponu (Algoe 2010; Park 2019) |
| Cuma | **İyi haber** | capitalization | Haftanın sevinci (Gable 2004) |
| Cumartesi | **Yenilik / güvenli üs** | self_expansion | Ortak yenilik (Aron 2000; Coulter & Malouff 2013) |
| Pazar | **Anlam ve onarım** | shared_meaning, repair | Haftayı birlikte kapatmak; gün olumlu biter |

### 6.2 Derinlik kapısı

- Çiftin **birlikte açtığı** madde sayısı < 30 → günlük akışta en çok D2.
- Daha fazlası → en çok D3. D4–D5 rastgele günlük akışta sona sıralanır (bankada artık yalnızca 24 D4 madde var; seçilen konularda ve rehberlerde yaşarlar).
- R2 (dikkat isteyen) madde tur başına en fazla bir (1.0.8'den beri). Gün başına tek R1 sınırı **uygulanmadı**: Derin gibi maddelerinin çoğu R1 olan konularda turlar dolamazdı; derinlik kapısı aynı işi daha yumuşak görüyor.
- Günün sorusu "bize uygun değil" diye atlanırsa (atlama tablosu), ertesi gün derinlik bir basamak iner.

### 6.3 Neden bu sıra

Kanıt sırayı **doğrudan** test etmiyor (1.1 §5.3: "olumludan zora" sırası denenmemiş). Bu yay, bileşenlerin ayrı ayrı desteğinden kurulmuş **gerekçeli bir sentezdir** [I, ORTA]: dış stres önce, olumlu şeritler hafta boyunca, yenilik hafta sonu, anlam ve onarım haftanın sonunda ama asla çözülmemiş bir zorlukla bitmeyen bir gün.

---

## 7. Sonuç tablosu

Kaynak: `python3 tool/v120/build_scalpel.py <katalog.json> --stats`; doğrulama: `node tool/v120/verify.mjs` (PGlite, bütün migration zinciri) [A].

### 7.1 Karar dağılımı (2.793 aktif sorunun her biri)

| Karar | Sayı | Pay |
|---|---:|---:|
| Tut | 1.162 | %42 |
| Yeniden etiketle (kelimeler aynı, yapı/derinlik içerikten) | 274 | %10 |
| Yeniden yaz (yeni kimlikle, eskisi pasif) | 480 | %17 |
| Çıkar | 877 | %31 |
| **Neşterin dokunduğu (çıkar + yeniden yaz + etiket)** | **1.631** | **%58** |
| Tamamen yeni madde | 1.209 | — |

Aktif katalog **2.758 → 3.123**. Yeni bankanın **yarısından fazlası yeni yazım** (1.687 / 3.123).

**Üç okuma.** (1) Dokuz konu ajanı her soruya karar verdi ve yeni satırları yazdı. (2) İki bağımsız eleştirmen 1.549 yeni satırı yeniden okudu: 104 bulgu uygulandı (ör. izinsiz telefon kullanımını norm sayan bir Bize Göre maddesi, "hayır"ı pazarlığa açan bir kalp cümlesi). (3) İki eleştirmen "tut" kararı alan 1.277 eski soruyu okudu: 141 bulgu (138 yeniden yazım, 3 çıkarma; ör. eş geri çekildiğinde "hızımı keser, yumuşatırım" seçeneği). Bulgular `tool/v120/review/` altında.

**Çıkarma ve yeniden yazma gerekçeleri** (bir madde birden çok kod taşıyabilir): C8 tekrar 480 · C7 bağlamsız trivia 266 · R3 kötü seçenek seti 141 · C6 bariz cevap 108 · C2 eşi/ilişkiyi puanlama 95 · R4 başlık gibi istem 58 · R7 hitap 49 · R5 emir kipi 48 · R1 soyut→somut 44 · C4 yatırım kıyası 40 · R2 tek kelime→gerekçe 33 · C3 olumsuz atıf 30 · C5 kontrolü normalleştirme 29 · R6 etiket 24 · C1 benzerlik/hafıza sınavı 16 · C9 sözde-bilim (sevgi dili kategorileri) 6 · C10 2.

### 7.2 Oyun aileleri

| Aile | Önce | Sonra |
|---|---:|---:|
| Yan Yana (eski *Ne Kadar Benziyoruz?*) | 426 | 320 |
| Kaç Kalp? | 249 | 297 |
| Hızlı Tur | 162 | 247 |
| Hangimiz Daha…? | 274 | 300 |
| Bu mu, O mu? | 382 | 320 |
| Kırmızı/Yeşil Bayrak | 214 | **0 (emekli)** |
| **Bize Göre** | 0 | **281** |
| Sırala | 190 | 263 |
| Sen Olsan Ne Yapardın? | 308 | 333 |
| **Fark Ettim** | 0 | **93** |
| **Merdiven** | 0 | **160** |
| Günlük havuz | 553 | 509 |
| guess (pasif oyun) | 35 | 0 |

Her konu × aile en az bir tur dolduruyor (doğrulayıcı kontrol eder); konuların büyük çoğunluğunda her aile en az iki tur.

### 7.3 Yapılar (construct) — bankanın neyi çalıştırdığı

| Yapı | Önce | Sonra | Not |
|---|---:|---:|---|
| empathic_accuracy | 347 | **4** | 1.1 F2: etiket formattan geliyordu, içerikten değil |
| **support** (yeni) | 0 | **172** | güvenli liman; en güçlü bağlam değişkeni |
| **autonomy** (yeni) | 0 | **126** | kendi alanı; kontrol yerine güven |
| appreciation | 119 | 206 | Fark Ettim + takdir |
| self_disclosure | 204 | 472 | trivia yerine hikâye çağıran Yan Yana / Merdiven |
| self_expansion | 75 | 123 | ortak yenilik |
| capitalization | 108 | 126 | |
| repair | 113 | 133 | |
| sexual_communication | 196 | 225 | yalnızca karşılıklı rıza katmanlarında |
| play | 603 | 752 | oyun şeridi korunur, "iddia yok" etiketiyle |
| shared_meaning | 534 | 395 | formattan gelen yanlış etiketler ayrıştı |
| responsiveness / curiosity / family_boundaries | 234 / 136 / 124 | 174 / 93 / 122 | |

**Derinlik:** D1 1.212 → 1.250 · D2 1.115 → 1.405 · D3 395 → 444 · D4 71 → 24 (D4 artık seçilen konularda; rastgele günlük akışta yok).

### 7.4 Konu bazında öne çıkanlar

- **Derin:** Kaç Kalp cümlelerinin 12'sinin 12'si eşi ya da ilişkiyi puanlıyordu; 9'u çıktı, 3'ü kişinin kendi hissine döndü, 8 yeni cümle yazıldı. Merdiven 18 basamak.
- **Sınırlar & Kıskançlık:** şifre, kıyafete karışma, story izleyenlerini denetleme, saat başı "neredesin", "göz ucuyla bakarım" seçeneği çıktı (C5); hiçbiri Bize Göre'ye taşınmadı. Yerine 44 özerklik maddesi.
- **Bizim Evde:** "bu hafta ev işlerinin ne kadarını sen üstlendin" türü sayaçlar çıktı; görünmez emek kıyasla değil Fark Ettim'le konuşuluyor.
- **Romantik / Dokunuş / Flörtöz:** "kim daha çok seviyor/özlüyor/sarılmak istiyor" (11 madde) çıktı; sevgi dili kategorileri çıktı; Dokunuş'ta rıza normları ("Sarılmadan önce sormak").
- **Yetişkin paketler:** "hoşuna gitmeyeni ısrarla denemek" ve "ikna etmeye çalışmak" Bize Göre'ye bile taşınmadı; "kim daha sık başlatır" sayaçları çıktı; "'Bugün değil' diyebildiğimi bilmek, başka bir gün 'evet' dememi kolaylaştırıyor."
- **Evlilik:** Düğün sorularından ayrıştı (onlar Söz, Nişan, Düğün'de); evlenmeyi düşünmeyen çiftleri de kapsayan maddeler.
- **Gelenekler:** "planları erkek yapar", "hesabı erkek öder" çıktı (C9); kültürel zenginlik büyüdü (aşure, yeni eve ekmek-tuz, nazar).
- **Yanımda (yeni, 111 madde):** her madde desteğin *türünü* soruyor; "biraz yalnız kalmak" meşru seçenek; eşin destek becerisini puanlayan madde yok.

### 7.5 Yolculuklar ve buluşma fikirleri

- **44 rehber:** 1.1'deki "Atcha asla emretmez" kuralı rehberlere hiç uygulanmamıştı. Hepsi davet diline çevrildi; "Önce bir kural" başlığı, iki dakikalık süreler, "bildirimleri sessize alın" ve 5 adımdaki zamanlayıcı (`timer_seconds`) kaldırıldı; telefonu kenara koyma fikrine dayanan `g_telefon_molasi` pasif. Literatür güçlendirildi: eşi öven takdir (Algoe 2016), desteğin türü (Girme 2015), tarafsız arkadaş gözü (Finkel 2013), aktif-yapıcı karşılık (Gable 2004).
- **100 buluşma fikri:** 96'sı emir kipindeydi; hepsi davete döndü, "telefonları başka odaya bırakın" çıktı, çoğuna bir yenilik kancası (ilk kez denenen bir tat, hiç gidilmemiş bir semt, birbirine bir şey öğretmek) ve tek bir sohbet sorusu eklendi; 2 tekrar gizlendi.

### 7.6 Günlük boru hattı (PGlite, 28 gün, iki çift)

| Ölçüt | Premium, ikisi de rıza | Ücretsiz, rıza kapalı |
|---|---|---|
| Başlangıç dizisinden sonra günün sorusu haftalık yaya uydu | 17/17 gün | 17/17 gün |
| Turların günün işlevine değmesi | 47/56 | 47/56 |
| Yeni çiftin ilk haftasında derinlik > 2 günlük soru | 0 | 0 |
| Merdiven günlük tur olarak verildi | 0 | 0 |
| Fark Ettim perşembe dışında | 0 | 0 |
| Plan / rıza kapısını aşan madde | 0 | 0 |

### 7.7 Uygulanmadı / açık kalanlar

- **Prod'a hiçbir migration basılmadı** (`20261108000100`–`000500`). Basmadan önce: PGlite zinciri (yapıldı) → `supabase db push --dry-run` → sahibin onayı → push.
- **Uygulamanın ad değiştirmesi düzeltildi:** "partnerinle/partnerinde/partnerinden" artık "Hilal'le/Selman'da/Ahmet'ten" (önce "Hilalle/Hilalde" çıkıyordu); testi eklendi.
- **Flutter SDK bu makinede yok** (`~/development` silinmiş); istemci değişiklikleri (yeni ailelerin sahne/kutucuk eşlemeleri, sonuç cümlesi) okunarak yazıldı, derlenip test edilmedi. SDK geri gelince: `tool/v111/heavy.sh flutter gen-l10n`, `dart analyze`, ilgili golden'lar.
- **Yeni ailelere ve Yanımda'ya özel sahneler aday olarak hazır, uygulamaya bağlanmadı:** `docs/release-1.2/art-candidates/` (Gemini, mevcut referans sohbeti; 1.1 hattıyla kesildi; `LOG.md` iki sahnede gömleğin içeride okunup okunmadığını sahibin bakmasına bırakıyor). Onaya kadar mevcut Hilo & Selo sahneleri (el ele, elde öpücük, alın alına, sıkı sarılma) kullanılıyor.
- **İkimiz de Evet** (§8) tasarım olarak duruyor.
- 1.1'deki diğer diller (en, es, pt-BR, de, fr, uk) için yeni içerik yok: 1.1 yalnızca Türkçe yayında.

---

## 8. "İkimiz de Evet" — tasarım (uygulanmadı, sahibin kararı)

- Bir tur: 10 fikir (buluşma, yenilik; yetişkin paketlerde karşılıklı rızayla cinsel tercihler).
- Her eş gizlice **Evet · Belki · Hayır**.
- Açılışta yalnızca **ikisinin de Evet/Belki** dediği fikirler görünür; "Hayır" hiçbir zaman eşe gösterilmez, sunucu `answers` satırını açılıştan sonra da eşe döndürmez.
- Gerekli değişiklik: `answers_read` politikasında bu mod için istisna + `item_answers_json`'da filtre + istemcide "eşleşmeler" sonuç ekranı.
- Kanıt: reddedilme korkusu cinsel açılmanın önündeki başlıca engel; açılma doyumla ilişkili (Rehman vd. 2011 ✔) [S/I]; yenilik ortak plana dönüşür (Harasymchuk 2021 ✔).

---

## 9. Bu oturumda Crossref'te doğrulanan yeni kaynaklar

- Arriaga, X.B., Kumashiro, M., Simpson, J.A., Overall, N.C. (2018). Revising working models across time. *PSPR* 22(1). https://doi.org/10.1177/1088868317705257 ✔
- Coulter, K., Malouff, J.M. (2013). Effects of an intervention designed to enhance romantic relationship excitement: A randomized-control trial. *Couple and Family Psychology*. https://doi.org/10.1037/a0031719 ✔
- Drigotas, S.M., Rusbult, C.E., Wieselquist, J., Whitton, S.W. (1999). Close partner as sculptor of the ideal self. *JPSP* 77(2). https://doi.org/10.1037/0022-3514.77.2.293 ✔
- Feeney, B.C., Collins, N.L. (2015). A new look at social support. *PSPR*. https://doi.org/10.1177/1088868314544222 ✔
- Gray, C.M., Kou, Y., Battles, B., Hoggatt, J., Toombs, A.L. (2018). The dark (patterns) side of UX design. *CHI '18*. https://doi.org/10.1145/3173574.3174108 ✔
- Kağıtçıbaşı, Ç. (2005). Autonomy and relatedness in cultural context. *JCCP* 36(4). https://doi.org/10.1177/0022022105275959 ✔
- Lally, P., van Jaarsveld, C.H.M., Potts, H.W.W., Wardle, J. (2010; çevrimiçi 2009). How are habits formed. *EJSP* 40(6). https://doi.org/10.1002/ejsp.674 ✔
- Lambert, N.M., Fincham, F.D. (2011). Expressing gratitude to a partner leads to more relationship maintenance behavior. *Emotion* 11(1). https://doi.org/10.1037/a0021557 ✔
- Overall, N.C., Simpson, J.A., Struthers, H. (2013). Buffering attachment-related avoidance. *JPSP* 104(5). https://doi.org/10.1037/a0031798 ✔
- Rehman, U.S., Rellini, A.H., Fallis, E. (2011). The importance of sexual self-disclosure to sexual satisfaction and functioning in committed relationships. *J Sex Med* 8(11). https://doi.org/10.1111/j.1743-6109.2011.02439.x ✔
- Selçuk, E., Günaydın, G., Sümer, N., Uysal, A. (2005). Yetişkin bağlanma boyutları için yeni bir ölçüm: YİYE-II (PsycTESTS kaydı). https://doi.org/10.1037/t73648-000 ✔
- Silverman, J., Barasch, A. (2022). On or off track: How (broken) streaks affect consumer decisions. *JCR*. https://doi.org/10.1093/jcr/ucac029 ✔
- Sprecher, S., Treger, S., Wondra, J.D. (2013). Taking turns: Reciprocal self-disclosure promotes liking in initial interactions. *JESP* 49(5). https://doi.org/10.1016/j.jesp.2013.03.017 ✔
- Stanton, S.C.E., Campbell, L., Pink, J.C. (2017). Benefits of positive relationship experiences for avoidantly attached individuals. *JPSP* 113(4). https://doi.org/10.1037/pspi0000098 ✔
- Welker, K.M., Baker, L., Padilla, A., Holmes, H., Aron, A., Slatcher, R.B. (2014). Effects of self-disclosure and responsiveness between couples on passionate love within couples. *Personal Relationships* 21(4). https://doi.org/10.1111/pere.12058 ✔

Diğer bütün kaynaklar 1.1 listesindedir (`docs/release-1.1/ATCHA_1.1_REFERENCES.md`, ✔).

---

## 10. Neşter II — Altın Çıta (9 Kasım 2026)

**Neden.** Sahip, ilk neşterden sonra bankayı yeterince sert bulmadı: *"Hâlâ hiçbir şey katmayan sorular var. Yalnızca
gerçekten kaliteli, makalelere dayanan, bağı artıran, ilgi çeken, 'ooo, güzel soru' dedirtecek sorular kalsın; dörtte
üçü gidebilir."* Ayrıca Bayrak oyununun ilişkisel çekişmesini sevdiğini, sorunun beşli ve magazinsel olması olduğunu
söyledi.

### 10.1 Çıta
Her aktif soru beş eksende 0–2 puanlandı (`tool/v120/AGENT_BRIEF_2.md`):
- **M** — §2'deki bir mekanizmayı çalıştırıyor mu?
- **H** — hikâye ya da gerekçe çağırıyor mu?
- **Y** — iki cevap yan yana gelince "anlat" dedirtiyor mu?
- **O** — taze ve özgül mü, liste klişesi mi?
- **G** — güvenli ve davetkâr mı?

Kararlar:
- **Keep** yalnızca O = 2 ve toplam ≥ 8.
- **Yeniden yazım** kendisi çıtayı geçmek zorunda.
- **Varsayılan karar kes.**

Yedi ajan konu konu okudu; her birinin keep listesini ikinci kez okuması istendi. Birleşen banka ortak bir tekrar
denetiminden geçti ve ajanlar arası dört çakışma elle çözüldü [I].

### 10.2 Sonuç
| | |
|---|---:|
| Okunan aktif soru | 3.126 |
| Tut / yeniden etiket | 672 / 8 (**%22**) |
| Yeniden yaz | 333 eski madde → 318 yeni satır |
| Çıkar | 2.113 (C0 "çıtanın altında" 1.195, C7 bağlamsız trivia 488, C8 tekrar 345, C6 bariz cevap 137) |
| Tamamen yeni | 681 |
| **Neşterin dokunduğu** | **%78** |
| Aktif banka | **3.126 → 1.679** (günlük havuz 509 → 281; Bayrak kartı 248) |

Konu başına son toplam, eskinin %43–60'ı. Kalan aileler konu başına ya en az iki tur ya da sıfır. 36 konu × aile
çifti bilerek kapandı: kalan maddeler iki turu taşıyacak kadar altın değildi. Örnekler: yetişkin konulardaki "pamuk mu
saten mi" Hızlı Turları, Kıskançlık'taki "kim daha kıskanç"a kayan Hangimiz.

### 10.3 Oyun aileleri
| Aile | Karar | Gerekçe |
|---|---|---|
| **Hangi Bayrak?** (`red_green`) | **Geri döndü, yeni biçimde.** | Tur = 3 kallavi durum. Cevaplar: kırmızı · **gri** ("duruma göre, konuşmak lazım") · yeşil. Cevaplar açılınca kartın kendi **konuşma cümlesi** görünür (`questions.follow_up`, `item_extras`). |
| Bize Göre | Emekli; Bayrak'ın içinde eridi | Aynı norm konuşması, ama sahibin istediği çekişme olmadan. İyi fikirleri Bayrak kartı oldu. |
| Kaç Kalp? | Emekli | İki kalp sayısı yan yana sohbet üretmiyordu [I]. İyi fikirler Yan Yana'ya (hikâye çağıran seçenekler) ya da günlük ölçeğe geçti. |
| Bu mu, O mu? | Emekli | Hızlı Tur ve günlük "hangisini seçerdin" ile çakışıyordu [A]. Altın ikilikler Hızlı Tur'a geçti. |
| Yan Yana, Hangimiz, Sırala, Sen Olsan, Hızlı Tur, Merdiven, Fark Ettim, Bizim Quizimiz | Kalıyor | Bunlar artık yalnızca çıtayı geçen maddelerle oynanıyor. Emir kipindeki alt başlıklar ("Düşünmeden seç.", "İkiniz de seçin", "dizin") betimlemeye çevrildi. |

**Bayrak neden şimdi uygun?** İlk neşterde Bayrak'ı emekliye ayırmamın iki gerekçesi vardı. Birincisi, bayrak dili
bir kişiyi eleme diliydi. İkincisi, maddelerin çoğunun cevabı barizdi ve kontrol davranışlarını "eşit seçenek" gibi
sunuyordu (§0). Yeni biçim üçünü de ayrı ayrı karşılıyor [I]:
- **Durum eşle ilgili değil.** "Biri…", "Sevgilisi…" diye anlatılıyor; `partnerin` kullanılmıyor. Konuşma cümlesi
  hükmü "biz"e çeviriyor ("Bizde çizgi nerede?").
- **Yalnızca bölen durumlar var.** Şiddet, takip, şifre ve aldatma yazılmadı. Gri bayrak, "duruma göre" demeyi meşru
  bir cevap yapıyor.
- **Tur artık beşli seri değil.** Üç kart var ve her kartın altında bir sohbet açılıyor. Bu, ortak kuralı "kaymak
  yerine konuşarak koymak" (Stanley vd. 2006, katalogdaki `stanley_2006`) çizgisinde [I].

### 10.4 Doğrulama
`tool/v120/verify.mjs`, PGlite üzerinde bütün migration zincirini çalıştırdı. Kontroller:
- Emekli ailelerde aktif soru yok.
- Her Bayrak kartı `red`/`grey`/`green` seçeneklerini ve `?` ile biten bir konuşma cümlesini taşıyor.
- `item_extras`, `follow_up`'ı yalnızca açılıştan sonra gönderiyor.
- Her aktif konu × aile en az bir tur dolduruyor.
- 28 günlük iki çift simülasyonunda günün sorusu 28 günün 26'sında haftalık yaya oturuyor.
- İlk hafta derinlik 2'yi aşmıyor.

Eski istemciler (build 47/48) üç seçenekli bayrak kartını satır seçeneklerle (Yan Yana görünümü) gösterir ve
konuşma cümlesini görmez. 1.2 istemcisi üç bayrağı çizer ve konuşma cümlesini oyun sonucunda ve sohbet sayfasında
gösterir.

### 10.5 Açık kalanlar ve riskler
- **Envanter.** Banka yarıya indi. Tekrar etmeme hafızası olan bir çift, seçtiği konularda turları daha erken
  bitirir. Sonraki içerik dalgaları yalnızca bu çıtada yazılmalı ve sayıyı yavaş yavaş geri büyütmeli [I].
- **Sahibin bir kez okuması iyi olur** (hassas ama bölen kartlar):
  - `v120_n2_ar_by_02` (yetişkin içerik)
  - `v120_n2_cg_by_04` (mahrem fotoğraflar)
  - `v120_n2_ev_by_05` (evlilik öncesi aynı ev, aileler bilmiyor)
  - `v120_n2_gl_by_03` (çocuk isteğine "bilmiyorum")
  - `v120_n2_kk_by_11` (eski sevgilinin spor salonu)
  - `v120_n2_si_by_06` (telefonun mahremiyeti)
  - `v120_n2_gd_by_02` (kandil)
  - `v120_n2_ai_so_06` (miras)
- **Kapanan aileler.** Kayın Aile ve Aile'de Hangimiz gibi kapanan ailelerin bir kısmı, 8–10 altın madde yazılırsa
  geri açılabilir.
- **Prod.** `20261108000700_v120_flags.sql` ve `20261108000800_v120_bar.sql` henüz yalnızca yerelde. Prod'a basmak
  sahibin onayını bekler.

