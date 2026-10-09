# Türk Kültürü Paketi — yazar brief'i

Atcha HS, Türkiye'deki çiftler için Türkçe bir ilişki uygulaması. İki partner aynı soruyu **ayrı ayrı** cevaplar;
ikisi de cevaplayınca cevaplar **birlikte açılır** ve altında konuşurlar. Bu paket, Türkiye'deki çiftlerin gerçek
hayatından (aile, gelenek, sınırlar, ev hayatı, düğün, para) doğal Türkçe içerik ekler.

## Görev
Sana atanan **tek paket** için tam **80 soru** yaz ve yalnızca kendi dosyana kaydet:
`tool/content/kultur/<paket_id>.json` (UTF-8, JSON dizi). Başka hiçbir dosyayı düzenleme.

## Dağılım (80, birebir)
| Tür | `game_type_id` | `format` | Adet | Kural |
|---|---|---|---|---|
| Günün sorusu | `null` | `text` | 6 | `presentation: "question"` |
| Günün sorusu | `null` | `text` | 2 | `presentation: "conversation"`, `tone: "deep"` (sohbet açan, biraz derin) |
| Günün sorusu | `null` | `choice` | 6 | `presentation: "question"`, 3–4 seçenek, ids `a,b,c,d` |
| Günün sorusu | `null` | `scale` | 4 | `presentation: "check_in"`, `scale_labels` min/max |
| Günün sorusu | `null` | `binary` | 2 | `presentation: "would_you_rather"`, ids `a,b` |
| Ne Kadar Benziyoruz? | `predict` | `text` / `choice` / `scale` | 14 | Kişi kendisi için cevaplar. Karışık format (yaklaşık 5 text, 6 choice, 3 scale). `presentation: null` |
| Bu mu, O mu? | `this_or_that` | `binary` | 14 | Prompt **"…: A mı, B mi?"** kalıbında (ünlü uyumu!). "A / B?" YASAK. ids `a,b`, seçenekler A ve B'nin kendisi |
| Hangimiz Daha…? | `who_more` | `who` | 10 | Prompt **"Hangimiz"** ile başlar. `options: null`. Oyunbaz davranış; karakter yargısı YASAK ("Hangimiz daha kıskanç/toksik/bencil/inatçı") |
| Sen Olsan Ne Yapardın? | `what_would_you_do` | `choice` | 14 | Kısa senaryo + prompt **"Ne yaparsın?"** (veya "ne yaparsın?") ile biter. 3–4 seçenek, birinci tekil şahıs ("…sorarım / …söylerim / …denerim"), birbirine paralel |
| Kırmızı Bayrak / Yeşil Bayrak | `red_green` | `binary` | 8 | Prompt bir **davranış** ifadesi (mastar/isim cümlesi, nokta ile biter). Seçenekler sabit: `[{"id":"red","label":{"tr":"Kırmızı bayrak","en":"Red flag"}},{"id":"green","label":{"tr":"Yeşil bayrak","en":"Green flag"}}]`. Kişilik değil davranış; bağlamlı |

Günlük sorular (game_type_id null) düşük riskli olmalı (risk R0 veya R1). R2 içerik yalnız oyun türlerine.

## JSON şeması (her öğe)
```json
{
  "id": "k_<kisaltma>_<tur>_<nn>",
  "game_type_id": null,
  "format": "text",
  "presentation": "question",
  "tone": "light",
  "prompt": {"tr": "...", "en": "..."},
  "options": null,
  "scale_labels": null,
  "risk": "R0",
  "construct": "curiosity",
  "depth": 2,
  "cultural_tags": ["kok_aile"]
}
```
- `id`: `k_` + paket kısaltması + tür kısaltması + iki haneli sıra. Tür kısaltmaları: `d` (günlük), `pr` (predict),
  `tot` (this_or_that), `who` (who_more), `wwyd`, `rg` (red_green). Örn. `k_ka_wwyd_03`. Yalnız `[a-z0-9_]`.
- `presentation`: yalnız günlük sorularda; oyun türlerinde `null`.
- `tone`: `light` veya `deep` (flörtöz YOK).
- `options`: choice/binary için `[{"id":"a","label":{"tr":"...","en":"..."}}, ...]`; text/scale/who için `null`.
- `scale_labels`: yalnız scale için `{"min":{"tr","en"},"max":{"tr","en"}}`.
- `risk`: `R0` (eğlenceli/günlük), `R1` (değer, küçük duygu), `R2` (aile çatışması, kıskançlık, para gerginliği,
  inanç farkı, kontrol davranışları). `R3` (şiddet, ihanet ayrıntısı, kendine zarar) YAZMA.
- `construct`: curiosity, self_disclosure, responsiveness, capitalization, appreciation, self_expansion,
  empathic_accuracy, repair, shared_meaning, family_boundaries, play.
- `depth`: 1–5 (1 tercih/eğlence … 4 para/aile sınırı/kıskançlık).
- `cultural_tags`: serbest kısa etiketler (kok_aile, bayram, dugun, kiz_isteme, mahremiyet, ev_isi, para, inanc,
  memleket, misafir, sosyal_medya, kiyafet …).
- Her `tr` metnin bir `en` karşılığı olmalı: sade, doğru İngilizce, anlam eşdeğeri.

## Ton ve dil (en önemlisi)
- **Doğal Türkiye Türkçesi.** Bir Türk çiftin gerçekten soracağı gibi: sıcak, kısa, merak uyandıran, hafif esprili
  yerinde. Çeviri kokusu, ders kitabı Türkçesi, kurumsal dil, terapi klişesi, zorlama gençlik argosu YOK.
- mı/mi/mu/mü ünlü uyumu ve ayrı yazımı; â/î (nikâh, kâğıt, hâlâ, hikâye); "herşey/şuan/birşey" yanlış yazımları yok.
- Seçenekler dilbilgisel olarak paralel ve gerçekçi; biri açıkça "doğru cevap" gibi durmasın.
- "Partnerin" kullanılabilir ama bir soruda en fazla bir kez; uygunsa "sevgilin". Cinsiyet varsayma.
- Kalıp yargı/özcülük yok ("kadınlar/erkekler şöyledir", "Türk aileleri böyledir"). Geleneksel normlar
  **soru** olarak sorulabilir ("Hesabı kim ödemeli?"), **norm** olarak dayatılmaz.
- Din/inanç: saygılı, kimseyi doğru/yanlış ilan etmeyen, merak odaklı.
- Kontrol davranışları (kıyafete karışma, telefon karıştırma, konum isteme): ifade normalleştirmesin; seçeneklerde
  hem "uyarım" hem "sınır koyarım" gibi gerçekçi tepkiler olabilir.
- Teşhis/etiket kelimeleri YASAK: toksik, narsist, manipülatif, red flag (tr metinde), %, "kanıtlanmış".
- Eski sevgili konusu: yalnız sınır/rahatlık çerçevesinde; kıyaslama/çekicilik tahmini yok.
- Uzunluk: prompt ≤ 140 karakter, seçenek ≤ 48 karakter.
- Mevcut 984 soruyla aynı/çok benzer soru yazma (liste: brief'te verilen `existing_prompts.txt`).
- Kendi paketinde de tekrar yok; konu çeşitliliği geniş olsun (aşağıdaki konu listesinin hepsine dağıt).

## Sahip örnekleri (ilgili pakete birebir girmeli)
- sinirlar · predict choice: "Partnerin kıyafetine karışsa tepkin ne olur?" → "Neden rahatsız olduğunu sorarım" /
  "Kararın bende olduğunu söylerim" / "Bu seferlik değiştirir, sonra konuşuruz" / "Tartışırız, sakinleşince konuşuruz"
- sinirlar · predict scale: "“Partnerin kıyafetine karışması ayrılık sebebidir.” Ne kadar katılıyorsun?" →
  min "Hiç katılmıyorum" / max "Tamamen katılıyorum"
- kayin_aile · wwyd: "Partnerinin ailesi seni kabul etmezse ne yaparsın?" → "Zaman tanır, sabırlı olurum" /
  "Önce partnerimle aramızda konuşurum" / "Onlarla açık açık konuşmayı denerim" / "Mesafemi korurum"
- kayin_aile · wwyd: "Partnerinin ailesi senden hayat tarzını değiştirmeni istese ne yaparsın?" →
  "Neyi kastettiklerini anlamaya çalışırım" / "Sınırımı nazikçe ama net söylerim" / "Önce partnerimin ne düşündüğünü
  sorarım" / "Küçük şeylerde uyarım, önemlilerde uymam"

## Kalite çıtası (bu tonda)
- this_or_that: "Bayram sabahı: önce seninkiler mi, önce benimkiler mi?" · "Pazar kahvaltısı: serpme mi, çay ve tost mu?"
- who_more: "Hangimiz aile yemeğinde 'bir tabak daha' teklifine hayır diyemez?" · "Hangimiz düğünde halaya ilk kalkar?"
- red_green: "Partnerinin telefonunu habersiz karıştırmak." · "Ortak bütçeden habersiz büyük bir harcama yapmak."
- daily choice: "Misafir gelecek; evde ilk neyi toparlarsın?" → Salonu / Mutfağı / Banyoyu / Hiçbirini, böyle gelsinler

## Bitirince
Dosyayı kaydet, `python3 -c "import json;d=json.load(open('<dosya>'));print(len(d))"` ile 80 olduğunu doğrula.
Son mesajında yalnız: dosya yolu, sayı, türlere göre dağılım ve emin olmadığın 3–5 öğe.
