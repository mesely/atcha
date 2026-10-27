# DUS soruları: sınıflandırma + kısa açıklama (yazar geçişi)

Diş Hekimliğinde Uzmanlık Sınavı (DUS) sorularından oluşan bir JSON dosyası okuyacaksın. Her soruda ÖSYM'nin cevap
anahtarı (`key`) var. Her soru için aşağıdaki alanları üretip **tek bir JSON dizisi** olarak çıktı dosyasına yaz
(Write aracıyla; dizi sırası girdiyle aynı, her girdi için tam bir nesne). Başka hiçbir dosyayı değiştirme.
Girdideki `images` yollarını Read aracıyla aç ve görseli gerçekten incele (radyograf, şekil, fotoğraf).
`tool/dus/taxonomy.json` dosyasını oku: her branşın konu başlıkları orada.

## Çıktı nesnesi (her soru için)
```
{
 "id": "<girdideki id>",
 "branch_id": "<aşağıdaki 16 değerden biri>",
 "topic": "<taxonomy.json'da o branşın altındaki BAŞLIKLARDAN birebir biri>" | null,
 "topic_suggestion": null | "<hiçbiri uymuyorsa kısa yeni konu başlığı (Türkçe, 2-4 sözcük)>",
 "question_type": "single_choice" | "negative_stem" | "statement_combo" | "case_vignette" | "image_based",
 "skill": "recall" | "comprehension" | "application" | "analysis",
 "difficulty": 1-5,
 "explanation": "<Türkçe, kısa açıklama>",
 "key_points": ["<en fazla 3 kısa madde>"],
 "tags": ["<2-5 küçük harfli Türkçe anahtar sözcük>"],
 "figure_note": null | "<görselde ne gösteriliyor: 1-2 cümle>",
 "key_doubt": null | "<anahtarın yanlış/tartışmalı olduğunu düşünüyorsan nedeni>"
}
```
Branşlar: anatomi, histoloji_embriyoloji, fizyoloji, tibbi_biyokimya, tibbi_mikrobiyoloji, tibbi_patoloji,
tibbi_farmakoloji, tibbi_biyoloji_genetik (temel bilimler); restoratif, protetik, agiz_cene_cerrahisi,
agiz_cene_radyolojisi, periodontoloji, ortodonti, endodonti, cocuk_dis_hekimligi (klinik bilimler).
Dikkat: oral patoloji/ağız hastalıkları soruları, klinik bilimlerde sorulduğu yerde (genellikle KBT) ağız-diş-çene
cerrahisi veya periodontoloji gibi en yakın klinik branşa girer; TBT'deki sorular temel bilim branşlarındadır.
Anestezi/ilaç soruları klinik bağlamdaysa o klinik branşa, saf farmakolojiyse tibbi_farmakoloji'ye.

`question_type` (öncelik sırasıyla, ilk uyan): görsel varsa `image_based`; I., II., III. önermeler varsa
`statement_combo`; bir hasta/vaka anlatılıyorsa `case_vignette`; "değildir / yanlıştır / olmaz / hariç" soruyorsa
`negative_stem`; diğerleri `single_choice`.
`skill`: recall (bilgiyi hatırlama), comprehension (kavrama/ilişkilendirme), application (klinik uygulama, vaka),
analysis (yorum, ayırıcı tanı, çok adımlı çıkarım). `difficulty`: 1 çok kolay … 5 çok zor (uzman adayı için).

## Açıklama kuralları (bunlar sert kurallar: bir sınav bankası, yanlış açıklama kabul edilemez)
- `explanation`: Türkçe, sade, öğretici, **en fazla 2-4 cümle ve ~420 karakter**. Neden doğru cevabın doğru olduğunu
  söyle; yararlıysa en çekici çeldiricinin neden yanlış olduğunu bir cümleyle ekle. Soru metnini tekrar etme.
- **Şık harflerine (A, B, C, D, E) asla atıf yapma**, "yukarıdaki/aşağıdaki şık" deme: şıklar sonradan yer
  değiştirecek. Şıkları içerikleriyle an. İfadeli sorularda (I, II, III) önermelere Romen rakamıyla atıf yapabilirsin.
- Yalnızca eminsen yaz. Uydurma sayı, tarih, yazar adı, ders kitabı sayfası verme. Standart ders kitabı bilgisine
  dayan. Emin olmadığın ayrıntıyı hiç yazma.
- Açıklama **verilen anahtarı** desteklemeli. Anahtarın yanlış ya da soru belirsiz/güncel olmayan/iki doğru
  şıklı diyorsan: yine de dürüstçe elindeki en iyi açıklamayı yaz, `key_doubt` alanına nedenini yaz (kısa).
  Anahtara uydurma bir gerekçe yazma.
- `key_points`: öğrencinin aklında tutacağı 1-3 kısa gerçek (her biri ≤ 90 karakter), açıklamayı tekrarlamasın.
- Markdown, madde işareti, tırnak içinde şık, emoji yok. Düz metin.
- Sınıflandırmada tereddüdün varsa `topic` null bırak ve `topic_suggestion` ver.

Çıktıyı yazdıktan sonra dosyanın geçerli JSON olduğunu ve girdideki her `id` için bir nesne içerdiğini bir komutla
(python3 -c) doğrula; sonuç mesajında yalnızca "tamam: N soru" ve varsa `key_doubt` dolu olanların id'lerini yaz.
