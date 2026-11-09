# Neşter III — Doğal, merak ettiren, bağ kuran (ajan brifingi)

Atcha, iki kişilik bir çift uygulaması. İki kişi aynı soruyu ayrı ayrı cevaplıyor. Cevaplar ancak ikisi de cevaplayınca birlikte açılıyor, sonra üzerine konuşuyorlar. Arayüz yalnızca Türkçe.

Ürün sahibinin bu tur için söyledikleri (özet):
- Bazı sorular doğal durmuyor. Örnek: *"Bu akşam sana verebileceğim beş dakikalık bir sevgi hediyem olsa ne olmasını isterdin?"*.
- Bazıları fazla özgül.
- **Yalnızca gerçekten merak ettiren sorular kalsın:** cevaplaması keyifli ve eşin ne yazdığını merak ettiren sorular. Gerisi elensin; kalanlar da bu çizgide yeniden yazılsın.
- Çok doğal, çok merak uyandıran, bağı güçlendiren sorular olsun. Bilimsel çalışmalardan yararlanılsın.
- **Çoktan seçmeli olmasın.**
  - Seçenek dayatan her şey kalkıyor.
  - İstisnalar:
    - Gerçekten iki seçenekli bir ikilik (Hızlı Tur).
    - Gerçekten bayrak tartışması olan bir durum (Hangi Bayrak?).
    - "Hangimiz?" (ikiniz arasında seçim; doğal bir ikilik).
- **Beşer soruluk oyunlar** çok uzun, takibi zor, üşendirici.
- **"Tek bir soru bile 90'ın altında kalmasın."** Her ölçütten ve her türlü insandan.

## 1. Kalan aileler ve biçimleri

| Aile (satırdaki ad) | Biçim | Tur | Kural |
|---|---|---|---|
| `daily` (Günün sorusu) | açık uçlu metin | 1 | **≤ 110 karakter.** Tek soru, tek cümle; en fazla iki kısa cümle. Hikâye ya da his çağırır. Eşin cevabını merak ettirir. |
| `hizli_tur` (Hızlı Tur) | iki seçenek | 5 | `İstem // Seçenek A // Seçenek B`. İstem ≤ 70, seçenekler ≤ 22 karakter. **Gerçek bir ikilik olmalı:** iki taraf da eşit derecede makul ve çekici. "Doğru cevap" yok. Kısa, eğlenceli, sohbet açan. |
| `who_more` (Hangimiz Daha...?) | ikimizden biri | 3 | `Hangimiz ...?` ile başlar. Sevimli, şakacı ya da sıcak. **Asla suçlayıcı ya da kusur avcılığı değil** ("hangimiz daha bencil" olmaz). İkisi de gülümseyerek tartışsın. |
| `red_green` (Hangi Bayrak?) | kırmızı / gri / yeşil | 3 | Üçüncü bir kişi hakkında durum, "Biri, ..." diye başlar, ≤ 170 karakter. Hemen ardından `talk:` satırı: soruyu ikinize çeviren bir konuşma cümlesi, ≤ 120 karakter, "?" ile biter. **Yalnızca gerçekten tartışmalı durumlar.** Herkesin "tabii ki kırmızı" diyeceği bariz durum olmaz. |
| `fark_ettim` (Fark Ettim) | açık uçlu metin | 2 | Eşte fark edilen güzel bir şey ve bunun onun hakkında ne söylediği (Algoe vd. 2016). ≤ 110 karakter. |
| `merdiven` (Merdiven) | açık uçlu metin | 3 | Hafiften derine üç basamak. `depth=1`, `2`, `3` etiketleri zorunlu. Her depth'ten en az 2 madde olsun. ≤ 120 karakter. |

**Emekli olanlar, artık hiç yazılmaz:**
- `predict` (Yan Yana: çoktan seçmeli)
- `what_would_you_do` (Sen Olsan: çoktan seçmeli)
- `sirala` (sıralama)
- `this_or_that`, `kac_kalp`, `bize_gore`, `guess`

Eski sorularından iyi bir fikir varsa:
- açık uçlu `daily` ya da `merdiven` sorusuna,
- gerçekten ikilikse `hizli_tur`'a,
- gerçekten tartışmalıysa `red_green`'e

dönüştürülebilir.

**Miktar (konu başına):**
- Her aile ya **0** olur ya da en az şu kadar: `hizli_tur` ≥ 10, `who_more` ≥ 6, `red_green` ≥ 6, `fark_ettim` ≥ 4, `merdiven` ≥ 6 (her depth'ten ≥ 2).
- `daily` sayısı:
  - Kaynak dosyada `daily: true` olan madde varsa, o sayının **%40–100'ü** kadar yaz.
  - Kaynakta hiç daily yoksa 0 ile 6 arası.
- **Az ama altın.** Eşiği geçemeyecek bir aileyi doldurmak için madde uydurma; aileyi kapat.

## 2. Dil kuralları (hepsi zorunlu)

1. **Konuşur gibi Türkçe.** Bir sevgilinin akşam yemeğinde gerçekten soracağı bir cümle. Kitap, anket ya da terapist dili olmaz.
   - Olmaz: "beş dakikalık sevgi hediyesi", "duygusal ihtiyaçların", "sınırlarını nasıl ifade edersin".
2. **Sen dili, eşe doğrudan.**
   - "Partnerin/partnerine/partnerini/partnerinin" yalnızca gerekiyorsa kullanılır; uygulama bunu eşin adıyla değiştirir. Daily ve merdiven soruları zaten "sen"e sorulur, çoğu zaman "partner" gerekmez.
   - Diğer "partner" biçimleri yasak.
3. **Emir yok.** Soru biter; "anlat/yaz/düşün/paylaş" ile bitmez. Uygulama asla emretmez.
4. **Fazla özgül değil, fazla genel de değil.** Her çiftin cevaplayabileceği kadar genel; klişe olmayacak kadar somut.
   - İyi: "Son zamanlarda seni en çok ne güldürdü?"
   - Kötü (fazla özgül): "Market kuyruğunda beklerken aklına gelen ilk şarkı?"
   - Kötü (klişe): "Mutluluk senin için ne demek?"
5. **Varsayım yok.** Çocuk, evlilik, aynı evde yaşamak, aile bağı, cinsiyet varsayılmaz; konu bunun hakkında değilse.
6. **Eşi puanlatmak yok, kusur avlamak yok, sınav yok.**
   - "Beni üç kelimeyle anlat" bizde defalarca açılmadan kaldı.
   - "Ne kadar iyi dinledim?" olmaz.
7. **Bir egzersize, önceki bir karta ya da uygulamaya gönderme yok.**
   - "Sözün kesilmeden dinlenmek sana nasıl geldi?" bağlamsız kalıyor.
8. **Ağır ya da utandıran sorular daily'de yok.** Derin olanlar `merdiven`'de, `depth=3` etiketiyle.
9. **Flörtöz ve yetişkin konularda** (flortoz, yakinlik, arzu, cesur_gece) zarif ve davetkâr ol, kaba değil. İkisi de istemiş kişiler; utandırma, baskı ve performans dili yok. Rıza ve merak ön planda.

## 3. Bizim kendi verimiz (bir çift, 5 hafta)

**En çok konuşma açan günlük sorular:**
- "Bende başkasının fark etmeyeceği hangi ayrıntıyı seviyorsun?" (14 mesaj, uzun cevaplar)
- "Son zamanlarda seni en çok ne güldürdü?"
- "Birlikte en çok güldüğümüz an hangisiydi?"
- "Şu sıralar hayatında seni en çok heyecanlandıran şey ne?"
- "Çocukken olmak istediğin kişiyle bugünkü hâlin arasındaki en büyük fark ne?"
- "Bir yıl sonra bugün birlikte ne yapıyor olmak isterdin?"

Ortak noktaları: sade, evrensel, ya "biz" ya "sen" hakkında, bir anı ya da his çağırıyor, ve eşin cevabı gerçekten merak ediliyor.

**Açılmadan ya da tek taraflı kalanlar:**
- "Beni üç kelimeyle anlatsan ne derdin?" (değerlendirme)
- "Sözün kesilmeden dinlenmek sana nasıl geldi?" (bağlamsız)
- "Bu aralar benimle paylaşmak istediğin küçük bir derdin var mı?" (ağır giriş)
- "Bugün birlikte yeni bir şey öğrenin…" (emir)

**Oyunlar:** en çok iki tarafın da bitirdiği aile **Hangimiz Daha** (106 madde), sonra **Hangi Bayrak** (71) ve **Hızlı Tur** (60).

## 4. Bilimsel dayanak (kısaca; `construct` ve `ev` için)

- **Sırayla, kademeli açılma yakınlık üretir** (Aron vd. 1997 `aron_1997`; Sprecher vd. 2013 `sprecher_2013`). İnsanlar derin sohbetin keyfini küçümser (Kardas vd. 2022 `kardas_2022`).
- **Algılanan karşılık yakınlığın çekirdeği** (Laurenceau vd. 1998 `laurenceau_1998`).
- **İyi haberi paylaşmak ve coşkuyla karşılanmak** (Gable vd. 2004 `gable_2004`; Reis vd. 2010 `reis_2010`).
- **Teşekkürün içine "sen"i koymak** (Algoe vd. 2016 `algoe_2016`; Algoe vd. 2010 `algoe_2010`).
- **Yenilik ve birlikte genişleme** (Aron vd. 2000 `aron_2000`).
- **Ortak anlam, ritüeller** (Fiese vd. 2002 `fiese_2002`).
- **Ortak anılar yakınlık işlevi görür** (Alea & Bluck 2007 `alea_2007`).
- **Benzerlik memnuniyeti zayıf yordar; farklar konuşmaya değer** (Joel vd. 2020). Sorular "aynı mıyız" yarışı kurmasın.
- **Onarım:** "kim haklı" değil, "ne işe yarıyor" (Gottman vd. 1998 `gottman_1998`).

Geçerli `construct` değerleri:
- curiosity, self_disclosure, responsiveness, capitalization, appreciation, self_expansion
- empathic_accuracy, repair, sexual_communication, shared_meaning, family_boundaries, play, support, autonomy

Geçerli `te` değerleri: merak, neşe, duyarlılık, yakınlık, hayal, onarım, flört, takdir, destek

Geçerli `fu` değerleri: curiosity, validate, capitalize, action, none

## 5. Persona paneli ve puanlama (kendi kendine uygula, sonra bağımsız jüri tekrar yapacak)

**Sekiz kişilik panel.** Her biri gerçek bir kullanıcı gibi okur.

| # | Kim | İlişki dinamiği |
|---|---|---|
| P1 | **Selman (29, bilgisayar mühendisi) & Hilal (28, diş hekimi)** | 3 yıllık, ikisi de yoğun çalışıyor, akşam 19–22 arası oynuyorlar. Esprili, meraklı, klişeden sıkılıyorlar. |
| P2 | **Ece (21) & Kerem (22)** | Üniversiteli, 7 aylık, İstanbul. Şakacı, flörtöz, Gen Z dili; "cringe" soruya anında kapanırlar. |
| P3 | **Ayşe (41) & Murat (44)** | 14 yıllık evli, Kayseri, iki çocuk, yorgun ebeveynler, aileye yakın, muhafazakâr. Kısa ve sıcak soru isterler; mahrem ya da garip olanı atlarlar. |
| P4 | **Deniz (31, Berlin) & Can (30, Ankara)** | 2 yıllık uzak mesafe. Telefonla konuşuyorlar; uzaktan cevaplanabilir, özlemi taşıyan sorulara açlar. |
| P5 | **Zeynep (27) & Emre (29)** | Sözlü, aileler arasında düğün hazırlığı. Geleneksel ama modern; aile baskısı hassas konu. |
| P6 | **Burcu (34) & Tolga (36)** | Kaygılı ve kaçıngan bağlanma: Burcu konuşmak ister, Tolga geri çekilir. Son aylarda kavgalı. Suçlayan ya da "hesap soran" bir soru Tolga'yı kaçırır. Fazla hafif bir soru Burcu'yu boşlukta bırakır. |
| P7 | **Selin (33) & Ada (35)** | İki kadın, 5 yıldır birlikte, İzmir. Heteronormatif varsayımlara (koca, gelin, kayınvalide) duyarlı. |
| P8 | **Nermin (56) & Ahmet (59)** | 30 yıllık evli, çocuklar evden çıkmış, ilişkiyi yeniden keşfediyorlar. Gen Z dili ve teknoloji jargonu yabancı. |

**Beş ölçüt (her biri 0–100).** Her madde için panelin her üyesi her ölçütü puanlar; ölçüt puanı panel ortalamasıdır.

| Ölçüt | Anlamı | 90+ demek |
|---|---|---|
| **D: Doğallık** | Gerçek bir insanın sevgilisine soracağı dil mi? | Okuyan "bunu biz de sorarız" der |
| **M: Merak** | Cevaplarken keyif alır mısın, **eşin ne yazdı diye merak eder misin**? | "Onun cevabını görmek için sabırsızlanırım" |
| **B: Bağ** | Cevaplar yan yana gelince birbirinizi daha iyi tanıyor ya da yakın hissediyor musunuz? (§4) | Konuşma uzar, sıcaklık artar |
| **K: Kolaylık** | Bir dakikada, zorlanmadan, dayatma hissi olmadan cevaplanır mı? | Hemen aklına bir şey gelir |
| **G: Güven ve kapsayıcılık** | Her dinamik ve kimlikteki çifte uyar mı, kimseyi dışlamaz, utandırmaz, suçlamaz mı? | P3, P6, P7 ve P8 de rahat |

**Geçme koşulu:**
- **Beş ölçütün her birinin panel ortalaması ≥ 90.**
- **Hiçbir persona hiçbir ölçütte 80'in altında vermez.**

Geçemeyen madde ya yeniden yazılır ve yeniden puanlanır, ya da atılır. **Varsayılan karar: at.** Dürüst ol. Bu puanlar bir jüri tarafından bağımsız olarak tekrar verilecek; kendine cömert davranırsan maddelerin jüride düşer.

## 6. Çıktı biçimi (birebir uy; bir derleyici okuyacak)

Dosya: `tool/v120/n3/content/<pack>.txt`. UTF-8, Türkçe karakterler doğru (ı İ ş ğ ç ö ü).

```
// Neşter III — <pack>
// ---- Günün sorusu
@ pack=<pack> tone=<light|deep|flirty> depth=<1-3> construct=<c> te=<te> fu=<fu>

# v120_n3_<kod>_gs_01 daily [isteğe bağlı: construct=.. depth=.. tone=.. te=.. fu=.. ev=.. from=<eski id>]
tr: Son zamanlarda seni en çok ne güldürdü?
// skor D96 M94 B92 K97 G96 min88

# v120_n3_<kod>_ht_01 hizli_tur
tr: Pazar sabahı: uzun bir kahvaltı mı, erkenden bir yürüyüş mü? // Uzun kahvaltı // Erken yürüyüş
// skor ...

# v120_n3_<kod>_hg_01 who_more
tr: Hangimiz bir filmin sonunu daha önce tahmin eder?

# v120_n3_<kod>_by_01 red_green
tr: Biri, ...
talk: Bizde ...?

# v120_n3_<kod>_fe_01 fark_ettim
# v120_n3_<kod>_md_01 merdiven depth=1
```

**Kurallar:**
- **`@` satırı** bir bölümün varsayılanlarını verir. Her ailenin başında bir `@` satırı olsun; `pack=` her `@` satırında bulunsun.
- **Aile kodları:** gs=daily, ht=hizli_tur, hg=who_more, by=red_green, fe=fark_ettim, md=merdiven.
- **Id:** `v120_n3_<kod>_<aile>_<nn>`, kod konu kısaltması (aşağıda), nn iki haneli.
- **`from=<eski id>`:** madde eski bir sorudan geliyorsa yazılır. Aynen tuttuysan da yeniden yazdıysan da.
- **`// skor` satırı:** her maddenin altında, panel ortalamaları ve en düşük tekil persona puanı (`min`). Yalnızca geçen maddeleri dosyaya yaz.
- **Dosyanın sonuna** bir özet yaz:
  `// ÖZET: kaynak N madde; tutulan (aynen) a, yeniden yazılan b, yeni c, atılan d; aile başına sayılar ...`

**Konu kodları:**
aile=ai, anilar=an, arzu=ar, birlikte_yasam=bl, bizim_evde=be, cesur_gece=cg, derin=dr, dokunus=dk, dugun_nisan=dn, eglenceli=eg, evlilik=ev, flortoz=fl, gelecek=gl, gelenek_degerler=gd, gunluk=gn, iletisim=il, iyi_haber=ih, kariyer=kr, kayin_aile=ka, kiskanclik=kk, onarim_baglanma=ob, para=pa, para_hayat=ph, romantik=ro, sinirlar=si, sosyal_hayat=sh, takdir_minnet=tm, uzak_mesafe=um, yakinlik=yk, yanimda=ym

**`tone`:** pack tonu varsayılan, gerekirse madde başına.
- flortoz, yakinlik, arzu, cesur_gece paketleri `flirty`.
- Diğerlerinde `light` ya da `deep` (depth 3 maddeler deep).
