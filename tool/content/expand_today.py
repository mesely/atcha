from edit import *
rows=[]; n=130
def add(kind,pack,tr,en,options=None,scale=None,follow=None):
 global n
 n+=1; rows.append(question(f'd_{n:03}',pack,None,tr,en,options=options,scale=scale,presentation=kind,tone='deep' if kind=='conversation' else 'light',follow=follow))
def lines(s): return [x.split('|') for x in s.strip().splitlines()]
for pack,tr,en in lines('''gunluk|Telefonunda bana göstermek için sakladığın son şey ne?|What is the last thing you saved on your phone to show me?
gunluk|Bugün birlikte markete gitsek listeye fazladan ne atardın?|If we went grocery shopping today, what extra would you add?
eglenceli|İkimiz bir yarışmaya katılsak hangi konuda şansımız olurdu?|If we entered a competition together, what could we win at?
romantik|Beni görmeden önce hangi küçük hazırlığı yapıyorsun?|What little preparation do you make before seeing me?
gunluk|Bu aralar yolculukta seni oyalayan şey ne?|What keeps you entertained on your commute lately?
gunluk|İki saat erken boşalsan bugün neye yetişirdin?|If you finished two hours early today, what would you fit in?
eglenceli|İkimizin bir dükkânı olsa ne satardık?|If we had a little shop together, what would we sell?
romantik|Sana benden gelen hangi bildirim gülümsetiyor?|Which notification from me makes you smile?
gunluk|Bugün bana bir lokma ayıracak olsan ne olurdu?|If you saved me a bite of something today, what would it be?
gunluk|Evden çıkarken geri dönüp kontrol ettiğin şey ne?|What do you go back to check before leaving home?
eglenceli|İkimize bir grup adı koysak ne olurdu?|What would you name a group chat for just us?
gunluk|Bir işi birlikte yaparken benden kaptığın bir alışkanlık var mı?|Have you picked up any habit from doing things with me?
romantik|Sıradan bir buluşmayı güzelleştiren ayrıntı sence ne?|What detail makes an ordinary date better for you?
gunluk|Bu hafta beraber deneyebileceğimiz en kolay yenilik ne?|What is the easiest new thing we could try together this week?
eglenceli|Bana bir telefon uygulaması tasarlasan ne işe yarardı?|If you designed a phone app for me, what would it do?
gunluk|Bu akşam karar vermeyi bana bırakmak istediğin şey ne?|What decision would you like to leave to me tonight?
gunluk|Uzun bir kuyruğu birlikte beklerken hangi konuyu açardın?|What topic would you bring up while we waited in a long line?
romantik|Günün hangi saatinde aklına daha çok geliyorum?|At what time of day do I most often cross your mind?
gunluk|Bana kendi mahallenden tek bir köşe gösterecek olsan nereyi seçerdin?|If you could show me one corner of your neighborhood, which would it be?
eglenceli|İkimizin sohbetine bir ses efekti eklesen ne olurdu?|What sound effect would you add to our conversations?'''):add('question',pack,tr,en)
for tr,en,a,ae,b,be in lines('''Bir günlüğüne hangisini devralırdın?|Which would you take over for one day?|Müziği seçmek|Choosing the music|Yemeği seçmek|Choosing the food
İkimiz için bir akşam hakkın var. Hangisi?|You have one evening to choose for us. Which?|Yeni bir tarif denemek|Try a new recipe|Yeni bir oyun öğrenmek|Learn a new game
Kötü hava planı bozdu. Hangisi?|Bad weather changed the plan. Which?|Evde kahvaltı sofrası|Breakfast at home|Yağmurda kısa yürüyüş|A short rainy walk
Bir gün için telefonun hangisini yapabilsin?|What could your phone do for a day?|Şarjı hiç bitmesin|Never run out of charge|Kaybolan eşyayı bulsun|Find lost things
Baş başa bir saat: nasıl geçsin?|One hour together: how should it go?|Birlikte bir şey üretmek|Make something together|Hiçbir şey yapmadan oturmak|Sit and do nothing
Hafta sonuna küçük bir yenilik: hangisi?|A little novelty this weekend: which?|Bilmediğimiz bir sokak|An unfamiliar street|Bilmediğimiz bir yemek|An unfamiliar dish
Evdeki akşamımızın kaydı kalsın. Hangisi?|Keep a record of an evening at home. Which?|Bir fotoğraf|One photo|Bir ses kaydı|One audio recording
Bir yolculukta hangisi olsun?|What would you choose on a journey?|Pencere kenarı, sessizlik|Window seat and quiet|Yan yana sohbet|Chatting side by side
Birlikte bir şey biriktirsek hangisi?|If we collected something together, which?|Küçük çizimler|Little drawings|Komik cümlelerimiz|Our funny phrases
Bir buluşmayı hangisi uzatsın?|What should extend a date?|Tatlı molası|A dessert break|Yeni bir yürüyüş rotası|A new walking route
Akşamı erken bitirmek gerekse hangisi kalsın?|If the evening had to end early, what stays?|Yemek|Dinner|Uzun sohbet|A long chat
Birbirimize küçük bir şey öğretsek hangisi?|What should we teach each other?|Sevdiğimiz bir oyun|A game we like|Bildiğimiz bir tarif|A recipe we know
Bir pazar sabahını hangisine ayırırsın?|How would you spend a Sunday morning?|Semt pazarını gezmek|Browse a neighborhood market|Sahaf raflarını karıştırmak|Browse secondhand books
Buluşma öncesi hangisini merak edersin?|What would you rather know before a date?|Nereye gideceğimizi|Where we are going|Ne yiyeceğimizi|What we will eat
Bir akşam aynı şeyi uzaktan yapacağız. Hangisi?|We will do the same thing from afar one evening. Which?|Aynı filmi izlemek|Watch the same film|Aynı oyunu oynamak|Play the same game
Bir anı saklama hakkın var. Hangisi?|You can keep one kind of memory. Which?|Birlikte duyduğumuz ses|A sound we heard together|Birlikte gördüğümüz manzara|A view we saw together
Bugün ikimize ne iyi gelir?|What would feel good for us today?|Kısa bir keşif|A little exploration|Bildiğimiz yerde mola|A break somewhere familiar
Bir hafta sonu planında hangisini üstlenirsin?|What would you handle for a weekend plan?|Ulaşımı|Transport|Yemek duraklarını|Food stops
Bir akşam tek bir ekran açılacak. Hangisi?|One screen activity tonight. Which?|Birlikte oyun|A game together|Beraber fotoğraflara bakmak|Looking at photos together
Bir küçük sürpriz seçeceksin. Hangisi?|You are choosing a little surprise. Which?|Evde saklanan not|A note hidden at home|Gün ortasında sesli mesaj|A midday voice message'''):add('would_you_rather','gunluk',tr,en,opts([(a,ae),(b,be)]))
for tr,en,a,ae,b,be in lines('''Bugün yeni bir plan yapmaya ne kadar hâlin var?|How much energy do you have for a new plan today?|Bildiklerim yeter|Familiar things are enough|Yeni bir şey olsun|Ready for something new
Bugün telefonundan biraz uzaklaşmak nasıl gelir?|How does some time away from your phone sound today?|Şimdilik gerek yok|No need right now|İyi gelir|Would feel good
Bu hafta kendine ait zamanın ne kadar bölündü?|How interrupted was your own time this week?|Pek bölünmedi|Hardly at all|Sürekli bölündü|Constantly
Bugün bedenin hangi tempoyu istiyor?|What pace does your body want today?|Yavaş yavaş|Very slowly|Hareket edelim|Let us get moving
Bugün karar vermek sana nasıl geliyor?|How does making decisions feel today?|Kolay geliyor|Feels easy|Bir başkası seçsin|Someone else can choose
Bugün gürültüye ne kadar tahammülün var?|How much noise can you handle today?|Sessizlik arıyorum|Looking for quiet|Kalabalık da olur|A crowd is fine
Bu aralar günlerin ne kadar birbirine benziyor?|How similar do your days feel lately?|Her gün başka|Different each day|Hep aynı gibi|Feels much the same
Bugün akşam planın ne kadar belli?|How settled are your evening plans today?|Hiç belli değil|Not settled at all|Her şey belli|All settled
Bu hafta aklında ne kadar yarım iş kaldı?|How many unfinished tasks are on your mind this week?|Pek bir şey yok|Not much|Liste uzuyor|The list keeps growing
Bugün evden çıkmak sana nasıl geliyor?|How does going out feel today?|Ev iyi geliyor|Home feels good|Dışarı çıkasım var|Feel like going out
Bu aralar sabahları kendine gelmen ne kadar sürüyor?|How long does it take you to get going in the morning lately?|Hemen açılıyorum|Get going right away|Biraz zaman lazım|Need some time
Bugün beklemek sana ne kadar zor geliyor?|How hard does waiting feel today?|Acelem yok|No rush|Sabırsızım|Feeling impatient
Bugün ufak bir sürprize ne kadar açıksın?|How open are you to a little surprise today?|Bildiklerimle kalayım|Prefer what I know|Şaşırt beni|Surprise me
Bu hafta programın ne kadar değişti?|How much did your schedule change this week?|Olduğu gibi kaldı|Stayed as planned|Sürekli değişti|Kept changing
Bugün komik bir şey izlemeye ne kadar ihtiyacın var?|How much do you need something funny to watch today?|Şimdilik yok|Not right now|Gülmek iyi gelir|A laugh would help
Bugün bir şeye odaklanmak ne kadar kolay?|How easy is it to focus on something today?|Aklım dağılıyor|My mind wanders|Rahatça odaklanıyorum|Can focus easily
Bu aralar boş zamanın ne kadar öngörülebilir?|How predictable is your free time lately?|Son anda belli oluyor|Only know last minute|Önceden biliyorum|Know ahead of time
Bugün kalabalıktan uzak bir yere gitmek nasıl gelir?|How does going somewhere away from crowds sound today?|İhtiyacım yok|Do not need it|Tam aradığım şey|Just what I want
Bu hafta yol ve ulaşım seni ne kadar yordu?|How tiring has transport been this week?|Pek yormadı|Not very tiring|Epey yordu|Very tiring
Bugün yeni bir şey öğrenmeye ne kadar merakın var?|How curious are you to learn something new today?|Bildiğim şeyler yeter|Familiar things are enough|Bir şey keşfedelim|Let us discover something'''):add('check_in','gunluk',tr,en,scale={'min':bi(a,ae),'max':bi(b,be)})
for pack,tr,en,a,ae,b,be,c,ce in lines('''gunluk|Bir mesajı cevaplamadan önce en çok ne yaparsın?|What do you most often do before replying to a message?|Hemen yazarım|Type right away|Önce sonuna kadar okurum|Read it all first|Biraz düşünürüm|Think for a moment
romantik|Buluşmadan önce en çok hangisini kontrol edersin?|What do you check most before a date?|Saati|The time|Kıyafetimi|My outfit|Gideceğim yolu|My route
gunluk|Market listeni nasıl tutarsın?|How do you keep a grocery list?|Telefona yazarım|On my phone|Aklımda tutarım|In my head|Kâğıda yazarım|On paper
eglenceli|Bir oyunun kurallarını nasıl öğrenirsin?|How do you learn game rules?|Okuyarak|By reading|İzleyerek|By watching|Oynarken|While playing
gunluk|Otobüste yer buldun. Ne yaparsın?|You found a seat on the bus. What do you do?|Müzik açarım|Put on music|Dışarı bakarım|Look outside|Mesajlara dönerim|Reply to messages
gunluk|Bir tarifin malzemesi eksik. İlk ne yaparsın?|A recipe ingredient is missing. What do you do first?|Yerine başka şey koyarım|Substitute something|Almaya çıkarım|Go buy it|Başka tarif seçerim|Choose another recipe
gunluk|Çantanda hangisi olmadan çıkmak istemezsin?|What would you not want to leave without?|Su|Water|Kulaklık|Earphones|Şarj aleti|A charger
eglenceli|Güzel bir manzara görünce ilk ne yaparsın?|What do you do first when you see a lovely view?|Fotoğraf çekerim|Take a photo|Biraz durup bakarım|Stop and look|Birine gösteririm|Show someone
romantik|Birinden hoşlandığında en çok neyi fark edersin?|What do you notice most when you like someone?|Sesini|Their voice|Gülüşünü|Their smile|Konuşma tarzını|How they talk
gunluk|Boş bir akşamda ilk neyi açarsın?|What do you open first on a free evening?|Bir kitap|A book|Bir dizi|A series|Bir oyun|A game
gunluk|Paket siparişinde en çok neye bakarsın?|What matters most when ordering food?|Teslim süresi|Delivery time|Canımın istediği|What I am craving|Fiyat|Price
eglenceli|Bir şarkıyı çok sevince ne yaparsın?|What do you do when you love a song?|Tekrar tekrar dinlerim|Play it on repeat|Birine yollarım|Send it to someone|Sözlerini araştırırım|Look up the lyrics
gunluk|Uykun kaçınca ilk ne denersin?|What do you try first when you cannot sleep?|Bir şey okurum|Read something|Müzik açarım|Put on music|Işığı kapatıp beklerim|Wait with the lights off
gunluk|Telefonundaki fotoğrafları nasıl saklarsın?|How do you keep photos on your phone?|Albüm yaparım|Make albums|Olduğu gibi bırakırım|Leave them as they are|Ara sıra ayıklarım|Sort them occasionally
gunluk|Yeni bir kafede önce ne seçersin?|What do you choose first in a new cafe?|Oturacağım köşe|A place to sit|İçecek|A drink|Tatlı|Dessert
eglenceli|Bir film seçerken hangisine bakarsın?|What do you look at when choosing a film?|Süresine|Length|Konusuna|Plot|Oyuncularına|Cast
gunluk|Sabah bir işin iptal oldu. Ne yaparsın?|A morning task was canceled. What do you do?|Biraz daha uyurum|Sleep some more|Uzun kahvaltı yaparım|Have a long breakfast|Başka işi bitiririm|Finish another task
romantik|Bana komik bir video gönderdin. En çok neyi beklersin?|You sent me a funny video. What do you most hope for?|Hemen gülmemi|That I laugh right away|Sonra konuşmamızı|That we talk about it later|Benim de bir şey göndermemi|That I send something back
gunluk|Bir yolculukta açlık bastırınca ilk tercihin ne?|What is your first choice when hungry on a journey?|Yanımdaki atıştırmalık|A snack I packed|İlk uygun yerde mola|A stop at the first suitable place|Varınca yemek|Eat on arrival
eglenceli|Yeni bir semte gidince ilk ne ararsın?|What do you look for first in a new neighborhood?|Fırın|A bakery|Sakin bir sokak|A quiet street|Oturacak bir yer|A place to sit'''):add('prediction',pack,tr,en,opts([(a,ae),(b,be),(c,ce)]))
for tr,en in lines('''İlk konuşmalarımızda seni güldüren bir yanlış anlaşılma neydi?|What misunderstanding made you laugh in our early conversations?
Senden bir şey öğrenirken en çok güldüğüm anı hatırlıyor musun?|Do you remember when I laughed most while learning something from you?
Bana gönderdiğin ilk fotoğraflardan birinin hikâyesi neydi?|What was the story behind one of the first photos you sent me?
Birlikte beklediğimiz bir sırada ne konuşmuştuk?|What did we talk about while waiting in a line together?
Bana kendi zevkini ilk hangi yemek ya da şarkıyla göstermiştin?|Which food or song first showed me your taste?
Bir konuşmamız bittiğinde yüzünde gülümseme kalan bir an neydi?|When did one of our conversations end with a smile on your face?
Bir planımızın son anda değişip iyiye döndüğü bir günü hatırlıyor musun?|Do you remember a day when a last-minute change turned out well?
Yanlış yere gittiğimiz ya da yanlış saati anladığımız bir an var mı?|Was there a time we went to the wrong place or misunderstood the time?
Bana ilk kez sesli mesaj gönderirken ne anlatmıştın?|What did you talk about in your first voice message to me?
Birbirimize aynı anda aynı şeyi yazdığımız bir anı hatırlıyor musun?|Do you remember a time we wrote the same thing at the same time?
Seni tanımaya başlarken şaşırdığım bir özelliğin neydi?|What trait of yours surprised me when I was getting to know you?
Bir konuşmamızdan sonra fikrini değiştirdiğin küçük bir şey neydi?|What small thing did you change your mind about after a conversation with me?
Birlikteyken beklediğinden daha çok eğlendiğin sıradan iş neydi?|What ordinary task was more fun with me than you expected?
Birbirimize yemek önerdiğimiz ilk zamanlardan ne aklında kaldı?|What do you remember from when we first recommended food to each other?
İlk zamanlarda benim hakkımda yaptığın komik bir tahmin neydi?|What funny guess did you make about me early on?
Benden duyup sonra kendin de kullanmaya başladığın bir söz var mı?|Is there a phrase you heard from me and started using too?
Bana anlatmaya sabırsızlandığın küçük bir olay neydi?|What small event could you not wait to tell me about?
Birbirimize gönderdiğimiz hangi video aramızda şakaya dönüştü?|Which video we sent each other became an inside joke?
Konuşurken dışarıdan gelen bir ses bizi ne zaman güldürmüştü?|When did a sound around us make us laugh during a conversation?
Senden gelen kısa bir mesajın günümü değiştirdiği bir anı hatırlıyor musun?|Do you remember a short message from you that changed my day?'''):add('memory_prompt','anilar',tr,en)
for action,en,reflection,refen in lines('''Birbirinize bugün gördüğünüz ilginç bir tabelayı anlatın; fotoğraf da olur.|Tell each other about an interesting sign you saw today; a photo works too.|Nerede gördün?|Where did you see it?
Her biriniz bu akşam için bir atıştırmalık önerin; yan yana ya da mesajla seçin.|Each suggest a snack for tonight and choose together or by message.|Ne önerdin?|What did you suggest?
Birbirinize gününüzü tek bir emojiyle anlatın, sonra anlamını açıklayın.|Describe your day to each other with one emoji, then explain.|Hangi emojiyi seçtin?|Which emoji did you choose?
Birbirinize evinizdeki en eski eşyanın hikâyesini anlatın; aramada da olur.|Tell each other the story of the oldest object at home; a call works too.|Hangi eşyayı anlattın?|Which object did you talk about?
Aynı kelimeyi duyunca aklınıza gelen ilk şeyi birbirinize yazın: yaz.|Write each other the first thing that comes to mind from the word summer.|Aklına ne geldi?|What came to mind?
Birbirinize en son keşfettiğiniz şarkıyı gönderin.|Send each other the last song you discovered.|Neden bu şarkı?|Why this song?
Bu hafta işinizi kolaylaştıracak bir öneriyi birbirinize söyleyin ya da yazın.|Tell or write each other one suggestion that could make this week easier.|Ne önerdin?|What did you suggest?
Bulunduğunuz yerden gökyüzüne bakıp birbirinize tarif edin; mesaj yeter.|Look at the sky where you are and describe it to each other; a message is enough.|Gökyüzü nasıldı?|What was the sky like?
Her biriniz bir sokak adı uydurun, birbirinize gönderin.|Each invent a street name and send it to the other.|Sokağın adı ne?|What is the street called?
Birbirinize küçük bir çizim yapıp gösterin; fotoğrafla da olur.|Make each other a small drawing and show it; a photo works too.|Ne çizdin?|What did you draw?
Bir sonraki buluşma için birer içecek önerin; mesajla konuşabilirsiniz.|Suggest a drink each for your next date; messaging works.|Ne içelim dedin?|What drink did you suggest?
Birbirinize telefonunuzdaki son manzara fotoğrafını gösterin; özel fotoğraf seçmek zorunda değilsiniz.|Show each other your last landscape photo; no need to choose anything private.|Fotoğrafta ne vardı?|What was in the photo?
İkinizin de bildiği bir filmden birer replik yazın; öbürü tahmin etsin.|Write a line each from a film you both know and let the other guess.|Hangi filmi seçtin?|Which film did you choose?
Birbirinize bugünün en güzel sesini anlatın; sesli mesaj da olur.|Describe the nicest sound of today to each other; a voice message works.|Hangi sesi anlattın?|Which sound did you describe?
Hafta sonu için para harcamadan yapılacak birer şey bulun, birbirinize yazın.|Find a free activity each for the weekend and write it to each other.|Senin fikrin neydi?|What was your idea?
Her biriniz beş dakika telefondan uzaklaşıp sonra birbirinize ne yaptığınızı anlatın.|Each take five minutes away from your phone, then tell each other what you did.|O beş dakika nasıl geçti?|How were those five minutes?
Birbirinize çocukken sevdiğiniz bir oyunun tek bir kuralını anlatın; mesajla da olur.|Explain one rule of a childhood game to each other; messaging works.|Hangi oyunu anlattın?|Which game did you explain?
Bugünkü kıyafetinizden bir rengi seçip birbirinize söyleyin; öbürü kendi çevresinde o rengi bulsun.|Choose a color from your outfit and tell each other; find that color around you.|Hangi rengi seçtin?|Which color did you choose?
Birlikte denemek için birer yeni kelime bulun ve birbirinize anlamını yazın.|Find a new word each to try together and write its meaning to each other.|Kelimen neydi?|What was your word?
Birbirinize yarın kolaylık olsun diye küçük bir hatırlatma gönderin.|Send each other a small reminder to make tomorrow easier.|Neyi hatırlattın?|What did you remind them about?'''):add('tiny_challenge','gunluk','Bugün '+action+' Sonra yaz: '+reflection,'Today '+en[0].lower()+en[1:]+' Then write: '+refen)
for pack,tr,en,follow,fe in lines('''iletisim|Birimizin programı doluyken öbürü görüşmek istese bunu nasıl konuşalım?|How should we talk when one of us is busy and the other wants to meet?|Sana uygun olmadığını söylemek nasıl kolaylaşır?|What makes it easier to say a time does not work for you?
derin|Farklı gelirlerimiz olsa ortak bir planın bütçesini nasıl seçmek isterdin?|If our incomes differed, how would you want to choose a shared plan’s budget?|Hangi masrafı önceden konuşmak seni rahatlatır?|What cost would you feel better discussing in advance?
iletisim|Aileden gelen bir davete hayır dememiz gerekse nasıl söylemek isterdin?|If we needed to decline a family invitation, how would you want to say it?|Bu cevabı vermeden önce neyi aramızda konuşalım?|What should we discuss between us before replying?
derin|Birlikte yaşasak kendine ait hangi köşeyi korumak isterdin?|If we lived together, what personal corner would you want to keep?|O köşede en çok ne yapardın?|What would you do there most?
iletisim|İkimizin fotoğrafını paylaşırken hangi ayrıntıyı önceden konuşalım?|What detail should we discuss before posting a photo of us?|Paylaşmak istemediğin bir anı nasıl söylemek istersin?|How would you like to say that you do not want a moment shared?
derin|Bir iş fırsatı başka bir şehirde olsa karar vermeden önce neyi konuşmak isterdin?|What would you want to discuss before deciding on a job opportunity in another city?|Bu kararda senin için ilk bilinmesi gereken ne?|What would you need to know first?
iletisim|Uzun bir günün ardından anlatacak hâlin yoksa bunu nasıl anlayayım?|How can I tell when you do not have energy to talk after a long day?|O akşam sana nasıl eşlik etmem iyi gelir?|How could I keep you company that evening?
derin|Birlikte birikim yapsak hangi harcamaları yine kendimize bırakmak isterdin?|If we saved together, which expenses would you still want to keep individual?|Ortak hedefle kendi keyfinin dengesi nasıl olsun?|How would you balance the shared goal and personal treats?
iletisim|Arkadaşlarımızla ayrı ayrı görüşmek için nasıl alan açalım?|How can we make room to see our own friends separately?|Birlikte katılmak istediğin buluşmalar hangileri?|Which gatherings would you like to attend together?
derin|Çocukluk evinden farklı olmasını istediğin bir ev alışkanlığı ne?|What home habit would you like to be different from your childhood home?|Bunun yerine neyi denemek isterdin?|What would you like to try instead?
iletisim|Planları hep aynı kişi yapıyorsa işi nasıl paylaşmak isterdin?|If the same person always makes plans, how would you like to share that task?|Planın hangi kısmını sen seçmeyi seversin?|Which part of a plan do you enjoy choosing?
derin|Birbirimizin ailesiyle görüşme sıklığını neye göre ayarlayalım?|What should guide how often we see each other’s families?|Bu sıklık hayat yoğunlaşınca nasıl değişsin?|How should that change when life gets busy?
iletisim|Özel bir konuşmamızı başkasına anlatmadan önce neyi sormamı istersin?|What would you want me to ask before telling someone else about a private conversation?|İsim vermeden anlatmak senin için fark eder mi?|Would leaving out names make a difference to you?
derin|İleride hayatında aynı kalmasını istediğin hangi dostluk var?|Which friendship would you like to keep in your future life?|Bu dostluğa zaman ayırmanı nasıl destekleyebilirim?|How could I support you making time for it?
iletisim|Uzaktayken sıradan günlerimizi paylaşmanın bizi yormayan yolu ne olurdu?|What would be a way to share ordinary days from afar without tiring us?|Her gün paylaşmak zorunda hissetmediğin şey ne?|What would you not want to feel obliged to share every day?
derin|Bir kutlamada en çok neye para ayırmak istersin, neyi sade tutarsın?|What would you spend on for a celebration, and what would you keep simple?|Başkalarının beklentisi bu tercihini değiştirir mi?|Would other people’s expectations change your choice?
iletisim|Birimiz bir konuyu şakayla geçiştiriyorsa öbürü nasıl yeniden açsın?|If one of us brushes a topic off with a joke, how should the other bring it up again?|Hangi ortamda ciddi konuşmak daha kolay?|What setting makes a serious conversation easier?
derin|İş ya da okul değişikliği düşünürken senden önce neyi anlamamı istersin?|What would you want me to understand first if you were considering changing work or school?|Hemen öneri vermeden önce neyi sorayım?|What should I ask before offering suggestions?
iletisim|İkimiz de yorulduğumuzda ertelenebilecek hangi planımız var?|What plan could we postpone when we are both tired?|Ertelemekle iptal etmek senin için nasıl farklı?|How does postponing differ from canceling for you?
derin|Hayatımızda hep başkalarının takvimine göre yaptığımız hangi şeyi kendimiz seçelim?|What do we always schedule around others that we could choose for ourselves?|İlk küçük değişiklik ne olsun?|What should the first small change be?'''):add('conversation',pack,tr,en,follow=(follow,fe))
append_rows('questions',rows)
print('Today added',len(rows))
