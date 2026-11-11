# Neşter IV — içerik brifingi (Bugün'ün tek konusu, Haftanın Quizi, yolculuk adımları, zaman kapsülü)

Bağlayıcı kurallar `tool/v120/n3/BRIEF.md`'deki gibidir: doğal konuşma Türkçesi, emir yok ("mutlaka" yok, davet dili), eşin cevabını merak ettirir, bağ kurar, sekiz personanın (§5) hepsine uyar, klişe ve "bizimle ilgisi olmayan" içerik yok. Geçme koşulu da aynıdır: **her ölçütün panel ortalaması ≥ 90 ve hiçbir persona 80'in altında değil.** Geçemeyen her madde atılır.

## Yeni Bugün

Bugün üç adımdır ve üçü **aynı konudadır**:
1. **Isınma:** O konudan bir oyun. Oyun her gün rastgele değişir: Hızlı Tur, Hangimiz Daha...?, Hangi Bayrak?, Fark Ettim, Merdiven.
2. **Günün sorusu:** O konudan açık uçlu bir soru.
3. **Yolculuk adımı:** O konudan tek soruluk küçük bir yolculuk. Bir başlık, bir cümlelik giriş, tek bir soru ve isteğe bağlı bir "birlikte" cümlesi.

Bugün'ün konuları: anilar, derin, eglenceli, iletisim, iyi_haber, romantik, sosyal_hayat, takdir_minnet, gelecek, yanimda, uzak_mesafe (yalnızca uzak mesafe çiftine), flortoz, dokunus, yakinlik, arzu, cesur_gece (son beşi yalnızca flörtöz içeriği açmış çiftlere).

## Yolculuk adımı biçimi

Dosya: `tool/v120/q4/bits/<konu>.txt`

```
# gb_<ascii_slug> pack=<konu> guide=<kaynak rehber id ya da none> construct=<construct>
title: <2-5 kelimelik başlık>
lead: <bir cümle: neden bu adım, ne hakkında; davet dili>
tr: <tek, açık uçlu soru; ikiniz de kendi kelimelerinizle cevaplarsınız>
together: <isteğe bağlı: cevaplar açılınca birlikte yapılacak bir cümlelik küçük şey; yoksa satırı yazma>
// skor D.. M.. B.. K.. G.. min..
```

Bir yolculuk adımı **günün sorusunun tekrarı değildir**: bir rehberin içinden gelir, biraz daha "yol" hissi taşır. Örneğin sırayla dinlemek, bir anıyı birlikte tamamlamak ya da küçük bir karar.

## Haftanın Quizi biçimi

Haftanın Quizi bir eleme turnuvasıdır. Her eşleşmede iki seçenek vardır. İkiniz aynı seçeneği işaretleyince o seçenek bir üst tura geçer. Sonunda tek bir kazanan kalır. 16 seçenek 15 eşleşme, 32 seçenek 31 eşleşme demektir.

Dosya: `tool/v120/q4/quiz/<qz_slug>.txt`

```
# qz_<ascii_slug> size=<16|32>
title: <konu, ör. "İlişkide olmazsa olmaz">
subtitle: <bir cümle davet>
- <seçenek 1>
- <seçenek 2>
...
```

Seçeneklerin kuralları:
- Kısa olmalı: en fazla 28 karakter.
- Aynı türden ve paralel olmalı: hepsi bir huy, ya da hepsi bir an.
- Her biri gerçek bir aday olmalı: "hangisi daha iyi" diye konuşturmalı.
- Birbirinin tekrarı olmamalı.
- Konular ilişkiler hakkındadır, çoğu olumludur. Kitap, film ve dizi yoktur.

## Zaman kapsülü konuları

Dosya: `tool/v120/q4/capsule.txt`, satır başına bir konu:

```
- <kısa başlık> // <yazmaya çağıran bir cümle>
```

## Puanlama dosyaları

Yolculuk adımı ve kapsül için: `tool/v120/q4/scores/<dosya adı>.tsv`, başlık satırı `id\tD\tM\tB\tK\tG\tmin\tpass\treason`, pass değeri 1 ya da 0. Quizde her seçenek için bir satır yazılır (id = qz_slug#sıra); set satırının id'si qz_slug'dır.
