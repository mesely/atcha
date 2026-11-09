# Bugün ekranı — persona değerlendirmesi için tarif (1.2.0, Neşter III)

Uygulama: Atcha, iki kişilik çift uygulaması. Beş sekme var: Bugün, Keşfet, Konuş, Geçmiş, Biz.
Bugün, her gün açılan ana sayfadır.

Bu belge yalnızca Bugün'ü tarif eder. Ekran görüntüleri:
- `test/features/today/goldens/` klasöründe.
- `today_day_fresh_standard.png`: kimse başlamamış, gece teması.
- `today_day_fresh_yellow_standard.png`: kimse başlamamış, güneş teması.
- `today_day_waiting_standard.png`: sen bitirdin, eşin bekleniyor.
- `today_day_ready_standard.png`: ikiniz de cevapladınız, açmaya hazır.
- `today_day_done_standard.png`: tam gün.
- `today_day_fresh_small.png`: küçük ekran.

## Sayfanın sırası, yukarıdan aşağı

1. **Başlık.** Tarih, selamlama ("Günaydın, Selman") ve tek satır durum. Durum satırı şunlardan biri:
   - Günün teması ve bu akşamın fikri: "Bugün takdir günü. Bu akşam: Bir külah kestane."
   - Eşin cevapladıysa: "Hilal cevapladı · Sıra sende. İstediğin zaman."
   - Bugün birlikte bir şey yaptıysanız: "Bugün birlikte bir şey yaptınız, ritminiz sürüyor. Gerisi isterseniz burada."
2. **Hafta şeridi.** Pazartesiden pazara yedi nokta.
   - İkinizin bir şey yaptığı gün dolu nokta, üçünü de yaptığınız gün ("tam gün") kalpli nokta, bugün halkalı.
   - Boş gün yalnızca boş: çarpı, "kaçırdınız" ya da sayı yok.
   - Altında: "★ Ritminiz: N gün". Arka arkaya birlikte bir şey yaptığınız günler; tek boş gün affedilir. Ritim 2 günün altına düşünce sayı küçülmez, yerine "★ Bu ay birlikte N gün" yazar (yalnızca büyüyen bir sayı). Kayıp mesajı hiç gösterilmez.
3. **Bugünün turu kartı.** Kağıt kart. Üstünde Hilo & Selo'dan bir sahne; öpüşme sahneleri yalnızca flörtöz içeriği açmış çiftlere çıkar, diğerlerinde sarılma, el ele, çay gibi sahneler. Küçük ekranda sahne gizlenir, buton ilk ekranda kalır.
   - En üstte "BUGÜNÜN TURU · 3 adım · kendi hızınızda", altında **günün sorusu** büyük serif yazıyla.
   - Altında üç adımlı yol: **Isınma**, **Soru**, **Bu akşam**. Bu üçü aynı zamanda "tam gün"ün üç parçasıdır. Açılış ayrı bir adım değil, Sorunun durumu: "Senin cevabın mühürlendi · Hilal bekleniyor", "Açılmaya hazır". Adımlara dokunulabilir: Isınma oyunu açar, Soru soruyu, Bu akşam sayfayı akşam kartına kaydırır.
   - Tek buton, sıradaki adıma götürür: "Başla", "Devam et", "Soruya geç", "Cevapları aç".
   - Altında "Başka bir soru" bağlantısı (soruyu değiştirir).
   - **Isınma** hızlı bir oyun: Hızlı Tur (4 ikilik), Hangimiz Daha...? (3 soru: sen mi o mu) ya da Hangi Bayrak? (3 durum: kırmızı "olmaz", gri "duruma göre" ya da yeşil "çok iyi" bayrak; sonunda turun tek bir konuşma sorusu, en çok ayrıştığınız kartınki). Aynı oyun iki gün üst üste gelmez, Hangi Bayrak haftada en fazla iki kez. Isınma isteğe bağlıdır: soruya doğrudan geçmek de mümkün.
   - Isınmanın son kartından sonra bir köprü ekranı açılır: "Isınma tamam · Sırada günün sorusu · [Soruya geç] / Sonra".
   - **Soru** açık uçlu: kendi kelimelerinle yazarsın.
   - **Açılış:** İki cevap da ancak ikiniz cevaplayınca açılır. Sen cevaplayıp eşin cevaplamadıysa kartın ana öğesi mühürlü zarftır: "Senin cevabın mühürlendi". Isınma bitmediyse altında yalnızca küçük bir bağlantı: "Isınmayı bitir, istersen".
4. **Açılmış cevaplar.** Soru açılınca kart yerini "GÜNÜN SORUSU · AÇILDI" kağıdına bırakır.
   - İki cevap, her birinin yanında yazanın fotoğrafı (fotoğraf yoksa adının baş harfi; ekran görüntülerinde H ve S).
   - Sorunun konuşma satırı, varsa.
   - Üç sohbet başlatıcı: "Neden bunu seçtin?", "Bunu bilmiyordum", "Bu bana bir şey hatırlattı".
   - "Konuşmayı aç" bağlantısı.
5. **Bu akşam birlikte kartı.**
   - Başlık satırı: "BU AKŞAM BİRLİKTE · 20 dk · dışarıda". Uzak mesafedeki çiftte "telefonda da olur".
   - Fikir seçimi: uzak mesafe çiftine yalnızca telefonda yapılabilen fikirler gelir; aynı evdekilere "uzaktan" fikirleri gelmez. Aynı türden fikir (konuşma, yapma, fotoğraf, dışarı, flört) iki gün üst üste gelmez; fotoğraf fikri haftada en fazla bir, konuşma fikri en fazla iki. Hafta sonu dışarıda geçen daha uzun bir fikir öne çıkar. Flörtöz fikirler yalnızca bunu açmış çiftlere, Cuma ve Cumartesi.
   - Etkinliğin adı serif, altında davet cümlesi.
   - Büyük "Yaptık" butonu (ikinizden biri basar, ikiniz için sayılır) ve "Başka bir fikir" (günde iki kez).
   - Yaptıktan sonra: "Yaptınız. Bugün birlikte bir şey daha biriktirdiniz.", fotoğraflık bir etkinlikse "Fotoğrafını Geçmiş'e ekle", ve "Geri al".
6. **Bitenler.** Bitirdiğiniz ısınma, sonuçlarıyla bir satır.
7. **Yarın satırı.** Bugün bir şey yaptıysanız: "Yarın merak günü. Yeni bir tur sizi bekliyor."
8. **Tam gün.** Üçü de bittiyse başlık "Bugün tam gün" olur, ekranda bir kutlama belirir ve Hilo & Selo sayfanın sonunda durur.

## Haftanın yayı

Her günün teması günün sorusunu seçer (yeni bir çiftin ilk iki haftasında da):

| Gün | Tema |
|---|---|
| Pazartesi | destek |
| Salı | merak |
| Çarşamba | oyun |
| Perşembe | takdir |
| Cuma | iyi haber |
| Cumartesi | yenilik |
| Pazar | anlam |

Yeni bir çiftin ilk günlerinde sorular hafiftir; derinlik, birlikte açılan cevaplar arttıkça açılır.

## Ücretsiz plan

Bugün'deki her şey her gün ücretsiz. Atcha+ Keşfet'in tamamını açar: tüm konular, oyunlar, Merdiven, Fark Ettim ve yolculuklar.

## Asla yapılmayanlar

- Puan, uyum yüzdesi, lider tablosu.
- "X gün kaçırdınız", seri kaybı, suçluluk mesajı, emir cümlesi, zamanlayıcı.

## Isınma nasıl oynanır

Herkes kendi telefonunda seçer; ikiniz de bitirince seçimleriniz yan yana açılır (sonuç ekranı, sonra Bugün'de "Bitenler" satırı). Aynı/farklı olduğunuz kartlar işaretlenir; Hangi Bayrak turunda en çok ayrıştığınız kartın tek bir konuşma sorusu çıkar. Bekleme ekranında, ısınma bittiyse zarfın altında "Bu arada bu akşama göz at" bağlantısı akşam kartına götürür.

## Ayrı evler

Kişiselleştirmede "Ayrı evlerde yaşıyoruz" seçilebilir (uzak mesafeden ayrı). Bu çiftlere hafta içi telefonda ya da kısa bir buluşmada yapılabilecek fikirler, hafta sonu dışarıda geçen fikirler gelir; tek bir salonu varsayan fikirler gelmez.
