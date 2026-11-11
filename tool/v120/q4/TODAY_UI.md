# Bugün, Haftanın Quizi ve zaman kapsülü: persona değerlendirmesi için tarif (1.2.0, Neşter IV)

Uygulama: Atcha, iki kişilik bir çift uygulaması. Beş sekmesi var: Bugün, Keşfet, Konuş, Geçmiş, Biz.
Bugün, her gün açılan ana sayfadır.

## Ekran görüntüleri

Bugün (`test/features/today/goldens/`):
- `today_day_fresh_standard.png`: kimse başlamamış, gece teması.
- `today_day_fresh_yellow_standard.png`: kimse başlamamış, güneş teması.
- `today_day_waiting_standard.png`: sen bitirdin, eşin bekleniyor.
- `today_day_ready_standard.png`: ikiniz de cevapladınız, açmaya hazır.
- `today_day_done_standard.png`: tam gün.
- `today_day_fresh_small.png`: küçük ekran.

Haftanın Quizi (`test/features/quiz/goldens/`):
- `quiz_lobby.png`: bekleme odası.
- `quiz_match.png`: canlı bir eşleşme; ikiniz farklı seçmişsiniz (altında "Yazı tura atalım").
- `quiz_entry_top.png`, `quiz_entry_after.png`: Keşfet'teki quiz kartı.
- `quiz_champion.png`: kazanan, "Bir quiz daha" ve kapsül önerisi.
- Güneş teması: aynı adların `_sun` ekli hâli.

Zaman kapsülü (`test/features/memories/goldens/`): `capsule_write_red.png` (yazma ekranı: "Ne hakkında yazmak istersin?", konu çipleri, "Kendi konum"), `capsule_sealed_yellow.png`. Kapsül önerisi: `test/features/quiz/goldens/quiz_champion.png` ve `test/features/guides/goldens/journey_done_standard.png`.

## Bugün: bir gün, tek konu

Her günün **tek bir konusu** vardır, örneğin Anılar, İletişim, Takdir ya da Gelecek. Başlığın altında "Bugünün konusu: Anılar" yazar. Günün üç adımı da bu konudadır.

Konular dönerek gelir:
- Gündelik bir konu en az sekiz gün sonra yeniden gelir; sıra her seferinde karışır, sabit bir döngü yoktur.
- Yakınlık konuları (Flörtöz, Dokunuş, Yakınlık, Arzu, Cesur gece) yalnızca bunu ikisi de açmış çiftlere ve yalnızca Çarşamba, Cuma ve Cumartesi akşamları gelir; haftada en fazla iki akşam, bir yakınlık konusu altı gün bekler. Romantik her çifte açık gündelik bir konudur (flörtöz kartları yine yalnızca açmış çiftlere).
- Bir konu, geçen haftanın aynı gününde geldiyse o gün gelmez (Cumartesi hep aynı konu olmaz).
- Uzak mesafe konusu yalnızca uzak mesafedeki çiftlere gelir; onlara beş günde bir gelir.

**Bir konunun içinde bir ip.** Her konu 5–8 alt fikre ("ip") ayrılmıştır; örneğin Dokunuş: el ele, saç ve omuz, sarılma, uzaktan dokunuş. Bir gün tek bir ipten kurulur: ısınma kartları, günün sorusu ve yolculuk adımı aynı ipten gelir (taze içerik yetmezse en yakını). Bir ip, aynı konuda bir ay geri dönmez; son üç günün iplerinden birine benzeyen bir ip de (ör. "zor anda cesaret"in ardından "zor günler ve cesaret") beklemeye alınır. Konular arası tekrar eden imgeler (şarkı, gülüş, gözler kapalı, "aynı odada mesaj") içerikten ayıklandı.
- Bugün her gün ve bütün konularıyla ücretsizdir; Atcha+ Keşfet'in tamamını açar.

Kartlarda "partnerin" yazan yerlerde uygulama eşinin adını yazar (örneklerde "Hilal"): "Hilal'in zor günlerde bile kaybetmediği hangi yanını seviyorsun?".

### Sayfanın sırası, yukarıdan aşağı

1. **Başlık.** Tarih, selamlama ("Günaydın, Selman") ve "Bugünün konusu: Anılar". Eşin cevapladıysa "Hilal cevapladı · Sıra sende. İstediğin zaman." yazar.
2. **Hafta şeridi.** Pazartesiden pazara yedi nokta.
   - Birlikte bir şey yaptığınız gün dolu nokta olur, üç adımı da yaptığınız gün ("tam gün") kalpli nokta.
   - Boş gün yalnızca boştur: çarpı, "kaçırdınız" ya da sayı yoktur.
   - Altında "★ Ritminiz: N gün" yazar. Tek boş gün affedilir. Ritim düşerse "★ Bu ay birlikte N gün" yazar. Kayıp mesajı hiç gösterilmez.
3. **Bugünün turu kartı.** Kağıt bir kart. Üstünde Hilo & Selo'dan bir sahne vardır. Öpüşme sahneleri yalnızca flörtöz içeriği açmış çiftlere çıkar.
   - Kartın üstünde "BUGÜNÜN TURU · 3 adım · acele yok", altında **günün sorusu** büyük serif yazıyla.
   - Altında üç adımlı yol: **Isınma**, **Soru**, **Yolculuk**. Üçü de tam günün parçasıdır. Her adıma dokunulabilir.
   - Isınma satırı oyunu ve konuyu söyler: "Hızlı Tur · Anılar · 4 kart".
   - Tek bir buton sıradaki adıma götürür: "Isınmayla başla", "Devam et", "Soruya geç", "Cevapları aç" ya da "Adıma geç".
   - "Başka bir soru" bağlantısı soruyu değiştirir.
4. **Isınma.** Günün konusundan, her gün seçilen hızlı bir oyun. Aynı oyun iki gün üst üste gelmez; o hafta en az oynanan öne çıkar; yazı isteyen iki oyun (Fark Ettim, Merdiven) toplamda haftada en fazla iki kez, aralarında en az üç gün olacak şekilde gelir ve hafta sonu hiç gelmez (hafta sonu quiz var); diğer günler dokunarak oynanır (Hızlı Tur, Hangimiz Daha, Hangi Bayrak). Isınma isteğe bağlıdır.
   - Hızlı Tur: 4 ikilik.
   - Hangimiz Daha...?: 3 soru; cevap sen ya da o.
   - Hangi Bayrak?: 3 durum; kırmızı "olmaz", gri "duruma göre", yeşil "çok iyi". Sonunda en çok ayrıştığınız kartın konuşma sorusu çıkar.
   - Fark Ettim: 2 kısa yazı.
   - Merdiven: 3 basamak; hafiften derine.
   - Son karttan sonra bir köprü ekranı gelir: "Isınma tamam · Sırada günün sorusu".
5. **Soru.** Açık uçlu; kendi kelimelerinle yazarsın.
   - İki cevap da ancak ikiniz cevaplayınca açılır. O zamana kadar senin cevabın mühürlü bir zarftır. Beklerken sahne kenara çekilir ve zarfın hemen altında, ilk ekranda bir buton durur: "Isınmayı bitir · 2/4" ya da "Bu arada yolculuk adımına göz at".
   - Açılınca cevapların hemen altında "Sırada: yolculuktan bir adım" butonu vardır.
   - Açılınca iki cevap yazanların fotoğraflarıyla yan yana görünür. Altında üç sohbet başlatıcı ("Neden bunu seçtin?", "Bunu bilmiyordum", "Bu bana bir şey hatırlattı") ve "Konuşmayı aç" vardır.
6. **Yolculuk adımı kartı.** Keşfet'teki yolculukların içinden gelen ya da onların ruhunda yazılmış, tek soruluk küçük bir adım. Günün konusundadır.
   - Kartın üstünde "YOLCULUKTAN BİR ADIM". Altında adımın başlığı (örneğin "İlk buluşmanın bir ayrıntısı"), sorunun kendisi ve durum satırı.
   - Açınca üç küçük sayfa gelir: bir cümlelik giriş, tek soru, cevaplar açılınca birlikte yapılacak bir cümlelik küçük şey.
   - Durum satırı: "3 dk · tek soru", "Hilal cevapladı · sıra sende", "Senin cevabın mühürlendi · Hilal bekleniyor", "Açılmaya hazır" ya da "Birlikte açtınız". Buton: "Adıma geç".
   - Bitiş sayfası: kısa bir kutlama, ardından bir zaman kapsülü önerisi. Geri dönünce Bugün'e dönersin.
   - Beklerken, ısınma bitmişse, zarfın altında "Bu arada yolculuk adımına göz at" bağlantısı vardır.
7. **Haftanın Quizi satırı.** Cumartesi ve Pazar, bu haftanın quizi oynanmadıysa günün altında sessiz bir satır: "Haftanın Quizi bu hafta sizi bekliyor · Quize göz at".
8. **Yarın satırı.** Bugün bir şey yaptıysanız: "Yarın yeni bir konu. Yeni bir tur sizi bekliyor."
9. **Tam gün.** Üçü de bittiyse başlık "Bugün tam gün" olur, ekranda bir kutlama belirir.

### Yazarken yıldız çubuğu

Cevap yazarken alttaki küçük yıldız çubuğu dolar. 15, 45 ve 90 karakterde birer yıldız yanar. Kısa bir cümle bile ilk yıldızı yakar. Çubuk bir zorunluluk değil, yazdıkça gelen küçük bir başarı hissidir.

## Haftanın Quizi (Keşfet)

İki seçenekli bir eleme turnuvası. Sizin ikinizle ilgili, ilişkiler hakkında bir konusu vardır. Örneğin "İlişkide olmazsa olmaz", "Barışmanın en tatlı yolu", "Bir tartışmayı en çok büyüten şey", "Sevgilide en çekici huy". Çoğu konu olumludur. Film, dizi ya da kitap yoktur.
- Her quiz 16 seçenek, 15 eşleşmedir (yaklaşık 5-8 dakika). Tur adları: Son 16, Çeyrek final, Yarı final, Final. Yarıda bırakılırsa kaldığınız yerden devam eder.
- **Keşfet'teki yeri.** Bu haftanın quizi oynanmadıysa Keşfet'in en üstündedir. Oynandıysa haftanın oyununun yanına iner ve "Bu haftanın kazananı: Birbirine güvenmek. Bir tane daha?" der.
- **Davet ve bekleme odası.** Quizi açınca ikinizin yüzü yan yana görünür. Her yüzün altında bir durum yazar: "Burada", "Hazır", "Davet gitti" ya da "Henüz gelmedi".
  - "Hilal'i davet et" butonu bir bildirim gönderir; on dakikada en fazla bir kez gönderilebilir. Uygulama açıksa Hilal'in ekranına "Selman seni Haftanın Quizi'ne çağırıyor · Geliyorum" satırı düşer.
  - Hilal quizi açınca sende "Hilal geldi", Hilal hazır olunca "Hilal hazır" yazan kısa bir satır belirir.
  - "Hazırım" butonu vardır. İkiniz de hazır olunca quiz başlar.
  - Bekleme odasında: "Ayrı yerlerdeyseniz telefonda konuşarak oynamak çok daha keyifli."
- **Canlı oyun.** Ekranda iki seçenek kartı ve aralarında "ya da" vardır.
  - Sen bir karta dokununca o kartta senin yüzün belirir. Hilal dokununca onun yüzü kendi seçtiği kartta belirir; anında, kendi telefonunda.
  - İkiniz aynı kartı seçince o seçenek bir üst tura geçer ve sıradaki eşleşme gelir.
  - Farklı seçerseniz iki yüz de yerinde kalır ve şu yazı çıkar: "Ayrı düştünüz. Biraz konuşunca biriniz fikrini değiştirebilir; isterseniz yazı tura da olur." Altında üç hızlı tepki vardır ("Ciddi misin?", "İkna et beni", "Tamam, seninki olsun"); dokununca eşinin ekranında "Selman: İkna et beni" diye belirir. Onun altında "Yazı tura atalım" bağlantısı vardır: ikinizden biri dokunursa iki seçenekten biri yazı turayla geçer. Uygulama kendi zevkine göre seçmez.
  - Yüzler: profil fotoğrafınız varsa kartta o görünür (ekran görüntülerinde Hilo & Selo fotoğrafları), yoksa adınızın baş harfi.
- **Kazanan.** "Bu haftanın kazananı" yazar, altında "İkinizin birlikte seçtiği. Neden bu olduğunu konuşmak ister misiniz?" Puan, kazanan kişi ya da uyum yüzdesi yoktur.
  - Başka bir set varsa "Bir quiz daha" butonu görünür.
  - Final yazı turayla belirlendiyse kazanan kartında "Finali yazı tura seçti. Sizce doğru mu seçti?" yazar.
  - Altında bir zaman kapsülü önerisi yer alır: "Bu haftanın seçimini kapsülü açtığınız gün okumak çok tatlı olur." ve önerilen konu cümlesi "Bu hafta quizde birlikte “Birbirine güvenmek” seçtik; bunu açtığımızda…".

## Zaman kapsülü ve öneriler

Zaman kapsülü, gelecekteki ikinize yazılan bir mektuptur. En fazla 1.000 karakter ve bir fotoğraf alır. 1, 3, 6 ya da 12 ay sonra açılır; mühürlenince kimse okuyamaz.
- **Kapsül önerisi.** Küçük bir kağıt kart: "ZAMAN KAPSÜLÜ", "Bunu bir zaman kapsülüne koymak ister misin?", bir cümle, "Konu önerisi: ..." ve "Kapsüle yazayım" butonu. Herkesin aynı anda tek bir mühürlü kapsülü olur; seninki mühürlüyken öneri çıkmaz. Quiz dışında en fazla haftada bir kez çıkar (o gün içinde kalır). Şu anlarda çıkar:
  - Haftanın Quizi bitince.
  - Keşfet'te bir oyunun sonuçları açılınca.
  - Bir yolculuk bitince, Bugün'ün yolculuk adımı da dahil.

  Bir zorunluluk değildir; bir davettir.
- **Yazma ekranı.** Üstte "Ne hakkında yazmak istersin?" sorusu ve 4 konu önerisi çipi yer alır; önerilen konu seçili gelir. Bir de "Kendi konum" çipi vardır.
  - Bir konu seçince altında o konunun tek cümlelik daveti kutu içinde görünür.
  - "Kendi konum" seçilirse küçük bir alan açılır: "Konun ne olsun?"
  - Mühürlenen mektubun başına konunun adı yazılır.
- **Konular.** Konuların tam listesi `lib/features/capsule/capsule_topics.dart` dosyasındadır; yazanın ağzından, cümlenin başını verip devamını yazdıran konulardır. Bir kısmı yalnızca o dönemdeki çiftlere görünür (`capsuleTopicStage`): uzak mesafe (long_distance), ayrı evlerde yaşayanlar (lives_apart), yeni tanışanlar (discovering), uzun yıllardır birlikte olanlar (established), yeni bağlananlar (committed); her iki günden birinde önerilen konu o çiftin döneminden gelir.

## Sahneler

Ayarlar'da "Sahnelerde Hilo & Selo" seçeneği vardır. Kapalıyken bütün sahnelerde bir çift yerine iki küçük kâğıt nesne görünür (iki fincan, ay ve yıldız gibi). Seçim yalnızca o telefonda geçerlidir.

## Asla yapılmayanlar

- Puan, uyum yüzdesi, lider tablosu.
- "X gün kaçırdınız", seri kaybı, suçluluk mesajı, emir cümlesi, zamanlayıcı.

## Ayrı evler

Kişiselleştirmede "Ayrı evlerde yaşıyoruz" seçilebilir; bu, uzak mesafeden ayrı bir seçenektir. Bugün'ün adımları telefonda da yapılabilir.
