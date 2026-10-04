from edit import *
def lines(s): return [x.split("|") for x in s.strip().splitlines()]
existing=read(SEED.read_text()); packs={r['id']:r for r in existing['content_packs']}; rows=[]
prefix={'predict':'pr','who_more':'who','would_you_rather':'wyr','this_or_that':'tot','red_green':'rg','what_would_you_do':'wwyd','guess':'gs'}
def add(game,pack,tr,en,options=None):
 pre=prefix[game]+'_'+pack+'_'; n=1+max([int(r['id'][len(pre):]) for r in existing['questions']+rows if r['id'].startswith(pre)],default=0)
 rows.append(question(pre+f'{n:02}',pack,game,tr,en,options=options,tone=packs[pack]['tone']))
for pack,tr,en in lines('''eglenceli|Bir videoyu komik bulunca kime ilk gönderirsin?|Who do you first send a video to when you find it funny?
eglenceli|Bir dizi karakteriyle aynı evde kalsan kimi seçerdin?|Which series character would you choose to share a home with?
eglenceli|Yanlış söylediğini sonradan öğrendiğin şarkı sözü ne?|What song lyric did you later discover you had been singing wrong?
eglenceli|Telefonunda en çok açtığın oyunun adı ne?|What game do you open most on your phone?
eglenceli|Küçükken ciddiye aldığın en komik kural neydi?|What is the funniest rule you took seriously as a child?
romantik|Bana alacağın ufak bir atıştırmalık ne olurdu?|What little snack would you buy for me?
romantik|Birlikte otururken en rahat ettiğin yer nasıl bir yer?|What kind of place feels most comfortable when we sit together?
romantik|Bana sürpriz bir kahvaltı hazırlasan ilk ne koyardın?|What would you put out first for a surprise breakfast for me?
romantik|Benden gelen hangi sesli mesajı yeniden dinlemişsindir?|Which voice message from me have you probably listened to again?
romantik|Bir buluşmamız için tek bir şarkı seçsen ne açarsın?|What one song would you play for a date with me?
anilar|İlk zamanlarda bana sormaya çekindiğin sıradan bir soru neydi?|What ordinary question were you shy about asking me early on?
anilar|İlk konuşmalarımızı yaparken genelde nerede oturuyordun?|Where did you usually sit during our early conversations?
anilar|Bana önerdiğin ilk dizi ya da film neydi?|What was the first series or film you recommended to me?
anilar|Birlikte tanıştığımız ilk arkadaşını hangi ayrıntıyla hatırlarsın?|What detail do you remember about the first friend we met together?
anilar|Bana gönderdiğin ilk şarkı hangisiydi?|What was the first song you sent me?
derin|Bir şeyi yapamayacağını düşündüğünde kimden cesaret alırsın?|Who encourages you when you think you cannot do something?
derin|Bir kararını açıklamak istemediğinde ne demeyi tercih edersin?|What do you prefer to say when you do not want to explain a decision?
derin|Kendinle kalınca zamanın nasıl geçtiğini unutturan uğraş ne?|What activity makes you lose track of time when you are alone?
derin|Birinden yardım istemeden önce en çok neyi düşünürsün?|What do you think about most before asking someone for help?
derin|Bu yıl değiştirmek istediğin, sana ait olmayan bir beklenti ne?|What expectation from others would you like to change this year?
iletisim|Uzun bir sesli mesaj atarken önce planlar mısın, doğaçlar mısın?|Do you plan a long voice message or improvise it?
iletisim|Biri sözünü kesince cümlene nasıl dönersin?|How do you return to your sentence after someone interrupts you?
iletisim|Bir konuda fikir isterken kime önce yazarsın?|Who do you message first when you want an opinion?
iletisim|Bir yanlış anlaşılmayı çözmek için nerede konuşmayı seversin?|Where do you like to talk to clear up a misunderstanding?
iletisim|Bir konuşmayı sonra sürdürmek istersen nasıl haber verirsin?|How do you say you would like to continue a conversation later?
birlikte_yasam|Evde tek başınayken hangi sesi açarsın?|What sound do you put on when alone at home?
birlikte_yasam|Birlikte yaşasak kendi rafına ilk ne koyardın?|If we lived together, what would you put on your own shelf first?
birlikte_yasam|Eve misafir geleceğinde ilk hangi köşeyi toplarsın?|What area do you tidy first before guests come?
birlikte_yasam|Çamaşırları katlarken genelde ne yaparsın?|What do you usually do while folding laundry?
birlikte_yasam|Evde çalışma köşeni seçerken ilk neye bakarsın?|What do you look for first when choosing a workspace at home?
sosyal_hayat|Arkadaş grubunda genelde hangi planı sen önerirsin?|What plan do you usually suggest to your friends?
sosyal_hayat|Bir davetten ayrılmaya karar verince ilk kime söylersin?|Who do you tell first when you decide to leave a gathering?
sosyal_hayat|Arkadaşlarınla buluşurken telefonunu nereye koyarsın?|Where do you put your phone when meeting friends?
sosyal_hayat|Yeni biriyle tanışınca hangi konudan sohbet açarsın?|What topic do you use to start a conversation with someone new?
sosyal_hayat|Bir konser için ayakta mı, oturarak mı dinlemeyi seçersin?|Would you choose to stand or sit at a concert?
uzak_mesafe|Uzaktan aramamız için evde en rahat köşen neresi?|What is your most comfortable spot at home for our calls?
uzak_mesafe|Bana gününden fotoğraf gönderirken en çok neyi çekersin?|What do you most often photograph when sending me a glimpse of your day?
uzak_mesafe|Ziyaret yolculuğuna çıkmadan önce çantana ilk ne koyarsın?|What do you pack first before traveling for a visit?
uzak_mesafe|Aramada sessizlik olunca ilk ne anlatırsın?|What do you talk about first when a call goes quiet?
uzak_mesafe|Buluşma tarihine bakarken iş ya da okulda ilk hangi günü kontrol edersin?|Which work or school day do you check first when planning a visit?
gelecek|Yeni bir şehre taşınsan ilk hangi yeri bulmak isterdin?|What place would you want to find first after moving to a new city?
gelecek|İleride günlük hayatında daha az yapmak istediğin şey ne?|What would you like to do less of in everyday life in the future?
gelecek|Bir yıllık boş zamanın olsa hangi beceriyi geliştirirdin?|What skill would you develop if you had a year of free time?
gelecek|Yaşayacağın yerde yürüyerek ulaşmak istediğin şey ne?|What would you want within walking distance where you live?
gelecek|Önümüzdeki yıl kendine hangi küçük hedefi koymak istersin?|What small goal would you like to set for yourself next year?
para|Bir şeyin pahalı olup olmadığına karar verirken neyle karşılaştırırsın?|What do you compare a price with when deciding whether it is expensive?
para|Bir hediye için bütçe ayırırken ilk neyi hesaplarsın?|What do you consider first when budgeting for a gift?
para|Hangi aboneliği en çok kullandığın için tutarsın?|Which subscription do you keep because you use it most?
para|Market alışverişinde daha ucuzunu aramadığın tek ürün ne?|What grocery item do you not look for a cheaper version of?
para|Tatil için biriktirirken hangi küçük harcamayı azaltmak daha kolay gelir?|What small expense would be easiest to cut when saving for a holiday?
aile|Ailenle görüşmeye gitmeden önce hangi ayrıntıyı bilmek istersin?|What detail would you like to know before visiting family?
aile|Aile sohbetinde en çok hangi konu açılınca anlatmaya başlarsın?|What topic gets you talking in a family conversation?
aile|Bir aile ziyaretini kısa tutmak gerekse bunu nasıl söylersin?|How would you say that a family visit needs to be short?
aile|Seni büyütenlerden öğrendiğin hangi tarifi göstermek isterdin?|What recipe from the people who raised you would you like to show me?
aile|Aileden biri fikrini sorunca önce dinler misin, soru mu sorarsın?|When family asks your opinion, do you listen first or ask questions?
kariyer|Sınav ya da iş tesliminden önce en çok hangi atıştırmalığı ararsın?|What snack do you reach for before an exam or deadline?
kariyer|İşin ya da dersin bitince dinlenmek için ilk neyi kapatırsın?|What do you turn off first to rest after work or study?
kariyer|Yeni bir şeyi öğrenmek için hangi saati seçersin?|What time do you choose to learn something new?
kariyer|Yoğun haftanda benden hangi küçük yardımı istemek kolay gelir?|What small help is easy to ask me for during a busy week?
kariyer|Bir başarı haberini aldığında önce kime söylersin?|Who do you tell first when you hear good news about an achievement?
evlilik|Bir nikâh düşünsen en yakınında kimin olmasını istersin?|If you imagined a wedding ceremony, who would you want closest to you?
evlilik|Bir kutlama sofrası kursan vazgeçmeyeceğin yemek ne?|What food would you insist on at a celebration meal?
evlilik|Evlilik konuşulurken önce hangi pratik konuyu açarsın?|What practical topic would you raise first when discussing marriage?
evlilik|Bir düğün davetiyesinde nasıl bir cümle görmek isterdin?|What kind of sentence would you want on a wedding invitation?
evlilik|Evlensen de kendine ayırmak istediğin haftalık zaman nasıl geçsin?|How would you spend your weekly personal time even if married?
kiskanclik|Sosyal medyada tanımadığın birinden mesaj gelince ilk neye bakarsın?|What do you check first when a stranger messages you online?
kiskanclik|Eski bir fotoğrafın karşına çıkınca genelde ne yaparsın?|What do you usually do when an old photo appears?
kiskanclik|Bir beğeniyi sormak istesen hangi cümleyle başlarsın?|What would you say first if you wanted to ask about a like?
kiskanclik|Telefonunda özel kalmasını istediğin bir şeyi nasıl söylersin?|How do you say you want something on your phone to stay private?
kiskanclik|Bir arkadaşımı tanımak istesen nasıl bir buluşmayı seçersin?|What kind of meeting would you choose to get to know a friend of mine?
flortoz|Buluşmadan önce aynada en son neyi kontrol edersin?|What do you check last in the mirror before a date?
flortoz|Bana flörtöz bir mesaj yazacak olsan hangi saati seçersin?|What time would you choose to send me a flirty message?
flortoz|Birlikte dans ederken hangi şarkıyı açmamı istersin?|What song would you want me to play when we dance?
flortoz|İltifatımı duyunca ilk tepkin ne olur?|What is your first reaction to a compliment from me?
flortoz|Bir buluşmanın başında beni görünce ilk ne demek istersin?|What do you want to say first when you see me at the start of a date?'''):add('predict',pack,tr,en)
for pack,tr,en in lines('''eglenceli|Hangimiz navigasyona bakıp yine yanlış yöne yürür?|Which of us still walks the wrong way after checking navigation?
eglenceli|Hangimiz yemek gelmeden öbürünün tabağını seçmiştir?|Which of us has picked the other’s plate before the food arrives?
eglenceli|Hangimiz bir oyunun kurallarını oynarken değiştirmeye çalışır?|Which of us tries to change game rules mid-game?
romantik|Hangimiz buluşma biterken yeni bir bahane bulup kalır?|Which of us finds another reason to stay as a date ends?
romantik|Hangimiz güzel bir haberi önce öbürüne söylemek için bekler?|Which of us waits to tell the other good news first?
anilar|Hangimiz eski bir konuşmayı ararken bütün akşamı kaybeder?|Which of us loses an evening searching for an old chat?
anilar|Hangimiz bir fotoğrafın hangi gün çekildiğini hemen bilir?|Which of us instantly knows when a photo was taken?
derin|Hangimiz yeni bir fikri önce tek başına düşünmek ister?|Which of us likes thinking about a new idea alone first?
derin|Hangimiz bir kitabın cümlesini günlerce düşünür?|Which of us thinks about a line from a book for days?
iletisim|Hangimiz sesli mesajı göndermeden önce yeniden dinler?|Which of us listens again before sending a voice message?
iletisim|Hangimiz konu değişince eski soruya geri döner?|Which of us returns to the original question after the topic changes?
birlikte_yasam|Hangimiz sandalye üstünü kıyafet rafına çevirir?|Which of us turns a chair into a clothing shelf?
birlikte_yasam|Hangimiz mutfağa girip neden geldiğini unutur?|Which of us walks into the kitchen and forgets why?
sosyal_hayat|Hangimiz arkadaş grubunda mekânın kapanış saatini sorar?|Which of us asks about closing time in a group outing?
sosyal_hayat|Hangimiz buluşma fotoğrafını göndermeden önce herkese gösterir?|Which of us shows everyone the gathering photo before sending it?
uzak_mesafe|Hangimiz aramada gösterecek bir şey bulup odadan çıkar?|Which of us leaves the room to find something to show on a call?
uzak_mesafe|Hangimiz ziyaret çantasını günler öncesinden hazırlar?|Which of us packs for a visit days early?
gelecek|Hangimiz taşınma hayalinde önce mutfağı tasarlar?|Which of us designs the kitchen first when imagining a move?
gelecek|Hangimiz bir gezi planına daha gitmeden yenisini ekler?|Which of us adds another trip before taking the first one?
para|Hangimiz kargo ücretsiz olsun diye sepeti yeniden düzenler?|Which of us rearranges the basket to qualify for free delivery?
para|Hangimiz kullanmadığı aboneliği daha erken fark eder?|Which of us notices an unused subscription sooner?
aile|Hangimiz aile ziyaretinde eski fotoğraf albümünü açtırır?|Which of us asks to see old photo albums on a family visit?
aile|Hangimiz aile sofrasından bir tarif öğrenerek döner?|Which of us comes home from a family meal with a new recipe?
kariyer|Hangimiz mola verince de işle ilgili fikir anlatır?|Which of us talks about work ideas even during a break?
kariyer|Hangimiz yeni defter alınca düzenli çalışma planı yapar?|Which of us makes a study schedule after buying a new notebook?
evlilik|Bir düğün planlasak hangimiz çalma listesini önce hazırlar?|If we planned a wedding, which of us would make the playlist first?
evlilik|Bir nikâha hazırlansak hangimiz evrak listesini daha çok kontrol eder?|If preparing for a wedding ceremony, which of us would check the paperwork more?
kiskanclik|Hangimiz tanımadığı bir ismi görünce hikâyesini merak eder?|Which of us wonders about the story behind an unfamiliar name?
flortoz|Hangimiz bir bakışla öbürünü güldürür?|Which of us makes the other laugh with a look?
flortoz|Hangimiz iltifat ederken kendisi de kızarır?|Which of us blushes while giving a compliment?'''):add('who_more',pack,tr,en)
for pack,tr,en in lines('''sosyal_hayat|Story paylaşmak yerine yakın arkadaş grubuna fotoğraf göndermek.|Sending a photo to close friends instead of posting a story.
sosyal_hayat|Arkadaş buluşmasına bazen tek başına katılmak.|Sometimes attending friend gatherings alone.
sosyal_hayat|İlişkiyi paylaşmak için özel bir günü beklemek.|Waiting for a special day to post about the relationship.
sosyal_hayat|Paylaşılan çift fotoğrafında birbirini etiketlememek.|Not tagging each other in a shared couple photo.
sosyal_hayat|Gece dışarı çıkarken dönüş saatini yaklaşık söylemek.|Giving an approximate return time before a night out.
kiskanclik|Eski sevgiliyi takipte tutup hiç iletişim kurmamak.|Still following an ex without communicating.
kiskanclik|Yakın arkadaşlar listesini arkadaş grubuyla sınırlı tutmak.|Keeping a close-friends list to a friend group.
kiskanclik|Eski ilişkiden kalan fotoğrafları ayrı bir arşivde saklamak.|Keeping old relationship photos in a separate archive.
kiskanclik|Bir mesajı cevaplayamayınca sonra dönmek için işaretlemek.|Marking a message to reply to later when busy.
kiskanclik|Konumu sadece yolculuk bitene kadar, karşılıklı isteyerek paylaşmak.|Sharing location only until a journey ends, by mutual choice.
iletisim|Çevrimiçi görünürken mesajlara akşam dönmek.|Replying in the evening despite appearing online.
iletisim|Cevap vermeden önce mesajı birkaç kez okuyup düşünmek.|Reading a message several times before replying.
iletisim|Bir konuyu doğrudan açmak yerine ilgili bir video göndermek.|Sending a relevant video rather than bringing up a topic directly.
iletisim|Mesajlaşırken görüldü bilgisini kapalı tutmak.|Keeping read receipts off while messaging.
iletisim|Uzun bir konuyu konuşmadan önce kısa bir özet yazmak.|Writing a short summary before discussing a long topic.
aile|Bayramın bir gününü sadece ikiniz için ayırmak.|Setting aside one holiday day just for the two of you.
aile|Aile grubundaki her mesaja cevap vermemek.|Not replying to every message in the family chat.
aile|Bir aile ziyaretinde dönüş saati için alarm kurmak.|Setting an alarm for departure time during a family visit.
aile|Aileyle tanışmayı ilişki ilerleyene kadar bekletmek.|Waiting until the relationship develops before meeting family.
aile|Ailenin önerdiği tatil planını ayrı değerlendirmek.|Considering a family-suggested holiday plan separately.
para|Tatil bütçesini iki kişinin gelirine göre farklı katkılarla toplamak.|Contributing different amounts to a holiday budget based on income.
para|Hediye almak yerine birlikte bir gün planlamak.|Planning a day together instead of buying a gift.
para|Hesabı kuruşuna kadar değil yaklaşık bölüşmek.|Splitting the bill approximately rather than to the penny.
para|Kendi hobisine ayırdığı bütçeyi ayrı tutmak.|Keeping a personal hobby budget separate.
para|Ortak abonelik masrafını sırayla ödemek.|Taking turns paying for a shared subscription.
birlikte_yasam|Birlikte yaşasanız hafta içi farklı saatlerde uyumak.|If living together, having different weekday bedtimes.
birlikte_yasam|Evde misafir kalacağı günleri önceden takvime yazmak.|Putting overnight guest dates on the calendar ahead of time.
birlikte_yasam|Ortak evde herkesin kendi yiyecek rafı olması.|Having individual food shelves in a shared home.
birlikte_yasam|Ev işlerinin hatırlatmasını telefondaki ortak listeye bırakmak.|Using a shared phone list to remind you about chores.
birlikte_yasam|Birlikte yaşasanız bazı akşamları ayrı odalarda geçirmek.|If living together, spending some evenings in separate rooms.
romantik|Buluşma yerini her seferinde sırayla seçmek.|Taking turns choosing the date location each time.
romantik|Çiçek yerine sevdiği meyveden bir paket götürmek.|Bringing their favorite fruit instead of flowers.
romantik|Romantik bir akşamı özel güne denk getirmemek.|Not tying a romantic evening to a special occasion.
uzak_mesafe|Her gün aramak yerine haftada iki uzun arama planlamak.|Planning two long calls a week rather than calling daily.
uzak_mesafe|Görüntülü konuşurken arada kendi işiyle uğraşmak.|Sometimes doing one's own tasks during a video call.'''):add('red_green',pack,tr,en,opts([('Kırmızı bayrak','Red flag'),('Yeşil bayrak','Green flag')],['red','green']))
for pack,tr,en,a,ae,b,be in lines('''para|Tatil bütçesinde hangisine yer açarsın?|What would you prioritize in a holiday budget?|Rahat konaklama, yakın rota|Comfortable stay nearby|Sade konaklama, uzak rota|Simple stay farther away
para|Bir ortak harcamada hangisi sana uyar?|What suits you for a shared expense?|Her ay küçük katkı|A small monthly contribution|Gerektikçe ayrı konuşmak|Discuss each expense as needed
aile|Uzun tatilde aile ziyareti için hangisi?|For family visits on a long holiday, which?|Tek uzun ziyaret|One long visit|Birkaç kısa ziyaret|Several short visits
aile|Aileyle tanışma ortamı nasıl olsun?|What setting would you choose to meet family?|Evde sakin bir öğün|A quiet meal at home|Dışarıda kısa kahve|A short coffee out
birlikte_yasam|Birlikte yaşasak sabah düzeni hangisi?|If we lived together, what morning routine?|Aynı anda kahvaltı|Breakfast together|Herkes kendi saatinde|Each at their own time
birlikte_yasam|Ortak ev için hangisi?|For a shared home, which?|Küçük ev, kısa yol|Smaller home, shorter commute|Geniş ev, uzun yol|Bigger home, longer commute
kiskanclik|Yeni arkadaşlarımla nasıl tanışmak istersin?|How would you like to meet my new friends?|Kalabalık bir buluşmada|At a group gathering|Az kişiyle sakin bir yerde|Somewhere calm with fewer people
kiskanclik|Aklına takılan bir beğeniyi nasıl konuşmak istersin?|How would you like to discuss a like that bothers you?|O gün kısa bir konuşma|A brief chat that day|Sakin zamanda uzun konuşma|A longer chat when calm
kariyer|Yoğun bir haftada buluşma için hangisi?|For a date in a busy week, which?|Öğle arasında kısa mola|A short lunchtime break|Hafta sonu uzun buluşma|A longer weekend date
kariyer|Yeni bir beceriyi nasıl öğrenirsin?|How would you learn a new skill?|Düzenli küçük dersler|Regular short lessons|Tek yoğun hafta sonu|One intensive weekend
sosyal_hayat|İki arkadaş grubunu nasıl buluşturursun?|How would you bring two friend groups together?|Evde oyun akşamı|A game night at home|Dışarıda kısa etkinlik|A short activity out
sosyal_hayat|Kutlama planı hangisi olsun?|What celebration plan?|Az kişi, uzun akşam|Few people, a long evening|Çok kişi, kısa buluşma|Many people, a short gathering
uzak_mesafe|Ziyaret hakkın aynı. Hangisi?|Same visit time available. Which?|Sık, kısa ziyaretler|Frequent short visits|Seyrek, uzun ziyaretler|Less frequent longer visits
uzak_mesafe|Aramada ne yapalım?|What shall we do on a call?|Aynı oyunu oynayalım|Play the same game|Ayrı işlerle oyalanıp konuşalım|Chat while doing our own things
gelecek|Bir yıl yeni bir düzen denesen hangisi?|If trying a new routine for a year, which?|Aynı şehir, yeni uğraş|Same city, a new interest|Yeni şehir, bildiğim iş|New city, familiar work
gelecek|İleride ulaşım için hangisi?|For getting around in the future, which?|Her yere yürüyebilmek|Be able to walk everywhere|Uzağa kolay gidebilmek|Be able to travel far easily
evlilik|Bir nikâh düşünsen kutlama ne zaman?|If imagining a wedding ceremony, when is the celebration?|Aynı gün|On the same day|Başka sakin bir gün|On another quieter day
evlilik|Bir evlilik kutlamasında hangisi?|At a marriage celebration, which?|Evde kalabalık sofra|A full table at home|Dışarıda küçük yemek|A small meal out
anilar|Eski bir anıyı nasıl canlandıralım?|How shall we revisit an old memory?|O günkü müziği açalım|Play the music from that day|O günkü yemeği yapalım|Make the food from that day
anilar|Tanışma hikâyemizi nasıl saklayalım?|How shall we keep our meeting story?|İki ayrı anlatım|Two separate accounts|Bir ortak ses kaydı|One joint recording
romantik|Bir buluşmayı nasıl başlatalım?|How shall we start a date?|Birbirimize küçük sürpriz|A small surprise for each other|Birlikte yeni yer seçmek|Choose a new place together
romantik|Yoğun günde hangisi gelsin?|What would you like on a busy day?|Kısa ve komik mesaj|A short funny message|Sakin bir sesli mesaj|A calm voice message
eglenceli|Birlikte yarışsak hangisi?|If we competed together, which?|Bilgi yarışması|A trivia quiz|Kelime oyunu|A word game
eglenceli|Bir dükkân açsak hangisi?|If we opened a shop, which?|Kitap ve kahve|Books and coffee|Oyun ve atıştırmalık|Games and snacks
derin|Bir hafta kendine ayırsan hangisi?|If you took a week for yourself, which?|Bilmediğim yerde keşif|Explore somewhere new|Bildiğim yerde dinlenme|Rest somewhere familiar
derin|Bir karar öncesi hangisi?|Before a decision, which?|Tek kişiyle derin sohbet|A deep talk with one person|Birkaç farklı görüş|Several different views
iletisim|Önemli sohbeti nerede yapalım?|Where shall we have an important chat?|Yürürken|On a walk|Oturup çay içerken|Sitting over tea
iletisim|Konuyu unutmayalım diye hangisi?|To remember the topic, which?|Kısa not düşmek|Leave a short note|Konuşma saati seçmek|Choose a time to talk
flortoz|Bir buluşmaya hazırlıkta hangisi?|Getting ready for a date, which?|Ne giyeceğim sürpriz kalsın|Keep my outfit a surprise|Önceden ipucu vereyim|Give a hint beforehand
flortoz|Hangisi seni daha çok heyecanlandırır?|Which would excite you more?|Buluşma öncesi tatlı mesaj|A sweet message before a date|Buluşmada beklenmedik iltifat|An unexpected compliment during it'''):add('would_you_rather',pack,tr,en,opts([(a,ae),(b,be)]))
# Full new quick-choice rounds in six formerly absent premium pack/family pairs.
for pack,a,ae,b,be in lines('''para|Listeyle alışveriş|Shopping with a list|Raflara bakarak|Browsing shelves
para|Tek büyük hediye|One big gift|Birkaç küçük hediye|Several small gifts
para|Günlük not|Daily notes|Ay sonu özeti|Month-end summary
para|Kargo beklemek|Waiting for delivery|Gidip almak|Picking it up
para|Tamir ettirmek|Repair it|İkinci el almak|Buy secondhand
para|Gezi için birikim|Save for a trip|Hobi için birikim|Save for a hobby
para|Haftalık bütçe|Weekly budget|Aylık bütçe|Monthly budget
para|Sırayla ödeme|Take turns paying|O anda paylaşma|Split it then
aile|Kısa arama|A short call|Uzun mesaj|A long message
aile|Ev ziyareti|Home visit|Dışarıda buluşma|Meet outside
aile|Bayramdan önce|Before the holiday|Bayramdan sonra|After the holiday
aile|Tarif öğrenmek|Learn a recipe|Fotoğraflara bakmak|Look at photos
aile|Hep aynı sofra|A familiar table|Yeni bir yer|Somewhere new
aile|Birlikte yemek|A meal together|Birlikte yürüyüş|A walk together
aile|Önceden saat|Set a time ahead|O gün haberleşme|Arrange it that day
aile|Hikâye dinlemek|Listen to stories|Oyun oynamak|Play games
kariyer|Sessiz çalışma|Work in quiet|Müzikle çalışma|Work with music
kariyer|Sabah öğrenmek|Learn in the morning|Akşam öğrenmek|Learn in the evening
kariyer|Kâğıt not|Paper notes|Telefon notu|Phone notes
kariyer|Tek uzun mola|One long break|Birkaç kısa mola|Several short breaks
kariyer|Evde ders|Study at home|Kütüphanede ders|Study at a library
kariyer|Önce kolay iş|Easy task first|Önce zor iş|Hard task first
kariyer|Yazarak düşünmek|Think by writing|Konuşarak düşünmek|Think by talking
kariyer|Küçük çalışma grubu|Small study group|Kendi başına|On your own
sosyal_hayat|Konsere erken|Early to a concert|Başlama saatinde|At starting time
sosyal_hayat|Oyun buluşması|Game gathering|Yemek buluşması|Meal gathering
sosyal_hayat|Story atmak|Post a story|Gruba göndermek|Send to the group
sosyal_hayat|Evde ağırlamak|Host at home|Dışarıda buluşmak|Meet outside
sosyal_hayat|Az kişi|Few people|Büyük grup|A big group
sosyal_hayat|Uzun sofra|A long meal|Kısa kahve|A short coffee
sosyal_hayat|Yeni arkadaşlarla|With new friends|Eski dostlarla|With old friends
sosyal_hayat|Bir etkinlik|An activity|Sadece sohbet|Just chat
evlilik|Gündüz nikâhı|Daytime ceremony|Akşam nikâhı|Evening ceremony
evlilik|Dijital davet|Digital invitation|Kâğıt davet|Paper invitation
evlilik|Küçük pasta|Small cake|Paylaşılan tatlı|Shared dessert
evlilik|Canlı müzik|Live music|Kendi listemiz|Our playlist
evlilik|Masa fotoğrafı|Table photos|Doğal kareler|Candid photos
evlilik|Kısa konuşma|Short speech|Uzun teşekkür|Long thank-you
evlilik|Aynı gün gezi|Trip that day|Sonra tatil|Holiday later
evlilik|Bahçede kutlama|Garden celebration|İçeride kutlama|Indoor celebration
gelecek|Şehre yakın|Near the city|Doğaya yakın|Near nature
gelecek|Yeni dil|A new language|Yeni zanaat|A new craft
gelecek|Bir yıllık deneme|One-year trial|Kalıcı taşınma|Permanent move
gelecek|Küçük bahçe|Small garden|Geniş balkon|Big balcony
gelecek|Uzun tek gezi|One long trip|Kısa birkaç gezi|Several short trips
gelecek|Birlikte proje|Joint project|Ayrı uğraşlar|Separate interests
gelecek|Yürüme mesafesi|Walking distance|İyi toplu taşıma|Good public transport
gelecek|Esnek takvim|Flexible schedule|Sabit düzen|Fixed routine'''):
 tr=f'{a} mı, {b.lower()} mı?' # Edited into idiomatic questions below; no guessed vowel harmony.
 tr=f'Hangisi sana göre: {a.lower()} / {b.lower()}?'
 if pack=='evlilik':tr=f'Bir kutlama düşünsen: {a.lower()} / {b.lower()}?'
 add('this_or_that',pack,tr,f'Which suits you: {ae.lower()} or {be.lower()}?',opts([(a,ae),(b,be)]))
for pack,tr,en,a,ae,b,be,c,ce in lines('''sosyal_hayat|Akşam planınız var. Arkadaş grubun aynı saate başka bir buluşma önerdi. Ne yaparsın?|You have evening plans together, but friends suggest a gathering at the same time. What do you do?|Bu planı tutarım|Keep the current plan|Saatleri kaydırmayı sorarım|Ask about shifting times|Başka gün öneririm|Suggest another day
sosyal_hayat|Arkadaş buluşmasında erken yoruldun, partnerin kalmak istiyor. Ne yaparsın?|You tire early at a gathering, but your partner wants to stay. What do you do?|Ayrı dönmeyi konuşurum|Discuss going back separately|Bir süre daha kalırım|Stay a little longer|Kısa mola veririm|Take a short break
sosyal_hayat|Çift fotoğrafını paylaşmak istiyorsun ama ikiniz farklı kareyi seviyorsunuz. Ne yaparsın?|You want to post a couple photo but like different pictures. What do you do?|Yeni fotoğraf öneririm|Suggest a new photo|İki kareyi birlikte koyarım|Post both pictures|Paylaşmayı sonraya bırakırım|Leave posting until later
para|Seçtiğiniz etkinlik bütçeni aşıyor. Ne yaparsın?|The activity you chose is over your budget. What do you do?|Daha uygun bir seçenek bulurum|Find a cheaper option|Başka güne ertelemeyi sorarım|Ask to postpone|Bu ay başka masrafı azaltırım|Cut another expense this month
para|İkiniz de farklı bir tatil masrafına öncelik veriyorsunuz. Ne yaparsın?|You prioritize different holiday expenses. What do you do?|İki kısa rota karşılaştırırım|Compare two short routes|Bütçeyi baştan konuşurum|Discuss the budget again|Sırayla öncelik seçmeyi öneririm|Suggest taking turns choosing
para|Ortak kullandığınız abonelik pahalanmış. Ne yaparsın?|A shared subscription got more expensive. What do you do?|Kullanımımıza bakarım|Check how much we use it|Alternatif ararım|Look for alternatives|Bir ay ara vermeyi öneririm|Suggest a month off
birlikte_yasam|Birlikte yaşadığınızı düşün. Biriniz erken, öbürü geç uyuyor. Ne yaparsın?|Imagine living together with different bedtimes. What do you do?|Sessiz saat belirlerim|Set quiet hours|Ayrı köşe düzenlerim|Arrange a separate corner|Hafta içi düzenini denerim|Try a weekday routine
birlikte_yasam|Ortak evde misafir kalacak ama senin sınav haftan. Ne yaparsın?|A guest will stay in your shared home during your exam week. What do you do?|Ziyareti kaydırmayı sorarım|Ask to shift the visit|Kendime sessiz alan ayırırım|Reserve a quiet area|Daha kısa kalmasını öneririm|Suggest a shorter stay
birlikte_yasam|Birlikte yemek yapıyorsunuz; ikiniz de tarifin farklı hâlini istiyorsunuz. Ne yaparsın?|You cook together but want different versions of the recipe. What do you do?|İki küçük porsiyon yaparım|Make two small portions|Bugün birini seçerim|Choose one today|Malzemeleri ayrı sunarım|Serve ingredients separately
uzak_mesafe|Arama saatiniz geldi ama ikinizin de enerjisi düşük. Ne yaparsın?|It is call time, but both of you have little energy. What do you do?|Kısa sesli mesaj öneririm|Suggest short voice messages|Yarın için saat seçerim|Choose a time tomorrow|Sessizce kısa arama açarım|Open a short quiet call
uzak_mesafe|Ziyaret biletleri beklediğinizden pahalı. Ne yaparsın?|Visit tickets cost more than expected. What do you do?|Tarihi değiştiririm|Change the date|Yolu ve süreyi karşılaştırırım|Compare route and duration|Bir süre birlikte biriktiririm|Save together for a while
uzak_mesafe|Aynı dizide farklı bölümlere gelmişsiniz. Ne yaparsın?|You are on different episodes of the same series. What do you do?|Geri dönüp birlikte izlerim|Go back and watch together|Diğerinin yetişmesini beklerim|Wait for the other to catch up|Başka bir film seçerim|Choose another film
kariyer|Partnerin teslim yetiştirecek, senin de boş akşamın var. Ne yaparsın?|Your partner has a deadline and you have a free evening. What do you do?|Kısa mola için haberleşirim|Arrange a short break|Kendi planımı yaparım|Make my own plan|Yemek işini üstlenmeyi öneririm|Offer to handle the meal
kariyer|Sınav haftanla ortak gezi fikri aynı zamana geldi. Ne yaparsın?|Your exam week clashes with a shared trip idea. What do you do?|Daha kısa rota öneririm|Suggest a shorter route|Sınav sonrasını planlarım|Plan for after exams|Çalışma saatini netleştiririm|Set clear study times
kariyer|İşten erken çıktın ama partnerinin programı dolu. Ne yaparsın?|You finish work early but your partner is busy. What do you do?|Kendi uğraşıma vakit ayırırım|Make time for an interest|Sonrası için kısa plan öneririm|Suggest a short plan later|Bir arkadaşımla görüşürüm|Meet a friend
aile|Aile yemeğine çağrıldınız, aynı gün dinlenmek istemiştiniz. Ne yaparsın?|You are invited to a family meal on your planned rest day. What do you do?|Kısa ziyareti öneririm|Suggest a short visit|Başka güne davet ederim|Invite them another day|Bu sefer katılırım|Attend this time
aile|Bir aile büyüğü düğün tarihini soruyor ama böyle bir planınız yok. Ne yaparsın?|A relative asks about a wedding date but you have no such plan. What do you do?|Şimdilik plan yok derim|Say there is no plan now|Şakayla konuyu değiştiririm|Change the subject with a joke|Kendi planlarımdan söz ederim|Talk about my own plans
aile|Aile ziyaretinde partnerin bir konuyu pek tanımıyor. Ne yaparsın?|Your partner is unfamiliar with a topic during a family visit. What do you do?|Kısaca bağlamı anlatırım|Briefly explain the context|Başka konuya geçerim|Move to another topic|Sonra baş başa anlatırım|Explain privately later
kiskanclik|Bir eski fotoğrafın sosyal medyada yeniden karşısına çıktı. Ne yaparsın?|An old photo of you resurfaced on social media. What do you do?|Olduğu gibi bırakırım|Leave it as it is|Arşive kaldırırım|Archive it|Partnerime hikâyesini anlatırım|Tell my partner its story
kiskanclik|Partnerinin yakın arkadaş grubundaki şakayı anlamadın. Ne yaparsın?|You did not understand an inside joke in your partner’s friend group. What do you do?|Hikâyesini sorarım|Ask for its story|Sonra partnerime sorarım|Ask my partner later|Kendi sohbetime dönerim|Return to my conversation
kiskanclik|Mesajına cevap gelmedi ama partnerin bir video gönderdi. Ne yaparsın?|Your message is unanswered, but your partner sent a video. What do you do?|Mesajı kısaca hatırlatırım|Briefly mention my message|Videoya cevap veririm|Reply to the video|Akşam konuşmayı beklerim|Wait to talk in the evening
iletisim|Gönderdiğin uzun mesajın bir kısmı yanlış anlaşıldı. Ne yaparsın?|Part of your long message was misunderstood. What do you do?|Kısa sesli mesaj atarım|Send a short voice message|Tek cümleyi yeniden yazarım|Rewrite that sentence|Arama için saat sorarım|Ask when we can call
iletisim|İkiniz aynı plana farklı saat yazmışsınız. Ne yaparsın?|You wrote different times for the same plan. What do you do?|Yeni ortak saat seçerim|Choose a new time together|Eski mesajı kontrol ederim|Check the old message|Planı kısaltmayı öneririm|Suggest shortening the plan
iletisim|Sohbet ederken aklına işle ilgili bir iş düştü. Ne yaparsın?|A work task comes to mind while you are chatting. What do you do?|Not edip sohbete dönerim|Note it and return to chatting|Kısa ara isteyip bitiririm|Ask for a short break to finish|Sonraya hatırlatma kurarım|Set a reminder for later
eglenceli|Yemeğiniz geldi; ikiniz de öbürünün siparişini daha güzel buldunuz. Ne yaparsın?|Food arrives and you both prefer the other’s order. What do you do?|Tabakları takas ederim|Swap plates|Yarı yarıya paylaşırım|Share half of each|Önce birer lokma denerim|Try a bite first
eglenceli|Bir oyun gecesinde kimse kuralları tam bilmiyor. Ne yaparsın?|Nobody quite knows the rules at game night. What do you do?|Kuralları açıp okurum|Read the rules|Bir deneme eli öneririm|Suggest a practice round|Daha kolay oyun seçerim|Choose an easier game
romantik|Buluşmada yağmur başladı ve planınız açık havadaydı. Ne yaparsın?|It starts raining during an outdoor date. What do you do?|Yakın bir kafeye geçerim|Move to a nearby cafe|Kısa yürüyüşle devam ederim|Continue with a short walk|Evde bir plan öneririm|Suggest a plan at home
romantik|Küçük sürprizin partnerinin zaten aldığı bir şey çıktı. Ne yaparsın?|Your little surprise turns out to be something your partner already bought. What do you do?|Birlikte değişim seçerim|Choose an exchange together|Paylaşabileceğimiz şeyi ararım|Find a way to share it|Sürprizin hikâyesini anlatırım|Tell the surprise’s story
gelecek|İkiniz de farklı şehirlerde yaşamayı hayal ediyorsunuz. Ne yaparsın?|You imagine living in different cities. What do you do?|İki şehri sırayla gezmeyi öneririm|Suggest visiting both in turn|Günlük hayatı karşılaştırırım|Compare everyday life|Bir süre düşünmeye bırakırım|Leave time to think
evlilik|Bir kutlama düşünüyorsunuz ama davet listesi büyüyor. Ne yaparsın?|You are imagining a celebration but the guest list keeps growing. What do you do?|Küçük iki buluşma öneririm|Suggest two small gatherings|Listeyi yeniden konuşurum|Discuss the list again|Başka bir mekân araştırırım|Look for another space'''):add('what_would_you_do',pack,tr,en,opts([(a,ae),(b,be),(c,ce)]))
for pack,tr,en in lines('''eglenceli|Telefonunda en son neyi arattın?|What did you last search for on your phone?
eglenceli|Çantanda gereksiz yere taşıdığın komik şey ne?|What funny unnecessary thing do you carry in your bag?
romantik|Bana gönderdiğin son emojinin anlamı neydi?|What did the last emoji you sent me mean?
romantik|Son buluşmamızdan sonra aklında kalan koku neydi?|What scent stayed with you after our last date?
anilar|İlk zamanlarda mesajlarımı okuduğun yer neresi olurdu?|Where did you read my messages early on?
anilar|Bana ilk anlattığın çocukluk hikâyesinde kim vardı?|Who was in the first childhood story you told me?
derin|Bu hafta aklına takılan ama sonra önemsiz gelen şey ne?|What bothered you this week but later seemed unimportant?
derin|En son hangi kararını bir gece uyuyup verdin?|What decision did you last sleep on?
iletisim|Bir şey anlatmak için bana son hangi kelimeyle seslendin?|What word did you last use to get my attention to tell me something?
iletisim|Bana en son hangi konuda fikrimi sordun?|What did you last ask my opinion about?
birlikte_yasam|Evdeki hangi eşyayı hep aynı yere koyarsın?|What object do you always put in the same place at home?
birlikte_yasam|En son aldığın mutfak malzemesi neydi?|What was the last kitchen item you bought?
sosyal_hayat|Arkadaşlarınla en son neyi kutladınız?|What did you last celebrate with friends?
sosyal_hayat|Bir buluşmadan ayrılırken genelde hangi cümleyi söylersin?|What do you usually say when leaving a gathering?
uzak_mesafe|Son aramamızda yanında hangi eşya vardı?|What object was beside you on our last call?
uzak_mesafe|Bana göndermek için son çektiğin günlük fotoğraf neydi?|What everyday photo did you last take to send me?
gelecek|Gezi listene en son hangi yeri ekledin?|What place did you last add to your travel list?
gelecek|Gelecekte yapmak için not aldığın son fikir ne?|What idea did you last note down for the future?
para|Fiyatını görünce almaktan vazgeçtiğin son şey ne?|What did you last decide not to buy after seeing the price?
para|Bu ay aldığın en işe yarar küçük şey ne?|What is the most useful little thing you bought this month?
aile|Aile sohbetinde en son kimin hikâyesini dinledin?|Whose story did you last hear in a family conversation?
aile|Seni büyütenlerin sık kullandığı hangi sözü sen de kullanırsın?|What phrase from the people who raised you do you also use?
kariyer|Çalışırken molanda en son ne yaptın?|What did you do during your last work or study break?
kariyer|Şu an öğrenmeye çalıştığın en küçük şey ne?|What is the smallest thing you are trying to learn now?
evlilik|Bir kutlama hayalinde masa üstünde ne olsun isterdin?|What would you want on the table in an imagined celebration?
evlilik|Bir nikâh sonrası ilk kime fotoğraf göndermek isterdin?|Who would you want to send a photo to first after a wedding ceremony?
kiskanclik|Sosyal medyada en son hangi bildirimi kapattın?|What social media notification did you last turn off?
kiskanclik|Telefonundaki hangi albümü kimseye göstermeden saklarsın?|Which phone album do you keep to yourself?
flortoz|Buluşma öncesi kullandığın son koku neydi?|What scent did you last wear before a date?
flortoz|Bana bir iltifat yazarken son hangi kelimeyi değiştirdin?|What word did you last change while writing me a compliment?'''):add('guess',pack,tr,en)
append_rows('questions',rows)
print('Games added',len(rows))
