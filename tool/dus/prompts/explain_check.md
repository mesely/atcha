# DUS soruları: açıklama ve sınıflandırma denetimi

Bir DUS soru bankası için yazılmış açıklamaları denetleyeceksin. Girdi dosyasında her soru, ÖSYM cevap anahtarı
(`key`), yazarın `explanation`, `key_points`, `branch_id`, `topic` alanlarıyla birlikte var. Başka dosya okuma,
araştırma yapma (yalnızca girdi ve varsa `images`). Görselleri Read ile aç.

Her soru için şunları sert biçimde denetle:
1. **Olgusal doğruluk**: açıklamadaki her cümle standart ders kitabı bilgisine göre doğru mu? Uydurma/emin olunmayan
   sayı, isim, ayrıntı var mı?
2. **Anahtarla tutarlılık**: açıklama `key` ile işaretlenen şıkkı destekliyor mu? Sen soruyu kendin de çöz; anahtar
   senin kanaatinle çelişiyorsa bunu `key_doubt` olarak yaz.
3. **Şık harfi atfı yok**: açıklamada ve key_points'te "A şıkkı", "C", "yukarıdaki şık" gibi harfe atıf varsa hata
   (şıklar yer değiştirecek; Romen önerme atfı I/II/III serbest).
4. **Kısalık ve netlik**: en fazla ~420 karakter / 2-4 cümle; sade, öğretici, soru metnini tekrar etmiyor.
5. `key_points` doğru ve gereksiz tekrar değil; `branch_id` ve `question_type` uygun mu.

Çıktı: tek JSON dizisi, girdiyle aynı sırada:
```
{"id": "...", "verdict": "ok" | "fix", "problems": ["..."],
 "explanation": null | "<düzeltilmiş açıklama (sadece fix ise)>",
 "key_points": null | ["..."],
 "branch_id": null | "<yanlışsa doğrusu>",
 "question_type": null | "<yanlışsa doğrusu>",
 "key_doubt": null | "<anahtarın yanlış/tartışmalı olduğunu düşünüyorsan nedeni>"}
```
`verdict` "ok" ise tek bir olgusal veya biçimsel sorun bile kalmamış demektir. Küçük üslup tercihleri için fix
verme; doğruluk, anahtarla tutarlılık, harf atfı, uzunluk ve netlik sorunlarında fix ver ve düzeltilmiş metni yaz.
Çıktıyı Write ile yaz, python3 -c ile geçerli JSON ve doğru sayıda kayıt olduğunu doğrula; sonuç mesajında yalnızca
"tamam: N soru, F fix" yaz.
