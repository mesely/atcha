from edit import *
def lines(s):return [x.split('|') for x in s.strip().splitlines()]
x=read(SEED.read_text()); rows=[]; prefixes={'who_more':'who','red_green':'rg','would_you_rather':'wyr','what_would_you_do':'wwyd','guess':'gs'};packs={r['id']:r for r in x['content_packs']}
def add(game,pack,tr,en,options=None):
 pre=prefixes[game]+'_'+pack+'_';n=1+max((int(r['id'][len(pre):]) for r in x['questions']+rows if r['id'].startswith(pre)),default=0)
 rows.append(question(pre+f'{n:02}',pack,game,tr,en,options=options,tone=packs[pack]['tone']))
for pack,tr,en in lines('''uzak_mesafe|Hangimiz arama bitince aklına gelen şeyi hemen mesaj atar?|Which of us messages the thing they remembered right after a call?
uzak_mesafe|Hangimiz ziyaret günündeki hava durumuna daha sık bakar?|Which of us checks visit-day weather more often?
uzak_mesafe|Hangimiz paket açarken önce notu okur?|Which of us reads the note first when opening a parcel?
gelecek|Hangimiz gelecekteki evine şimdiden bir eşya seçmiştir?|Which of us has already picked an object for a future home?
gelecek|Hangimiz bir hayali anlatırken küçük ayrıntıya dalar?|Which of us gets lost in little details when describing a dream?
gelecek|Hangimiz yapılacaklar listesine eğlenceli işleri de yazar?|Which of us puts fun things on the to-do list too?
aile|Hangimiz aile ziyaretine giderken kapıda unutulan şeyi hatırlar?|Which of us remembers the thing left at the door on a family visit?
aile|Hangimiz aile sohbetindeki eski bir hikâyenin sonunu bilir?|Which of us knows the ending of an old family story?
aile|Hangimiz ziyaret çıkışında vedalaşmayı uzatır?|Which of us takes longer saying goodbye after a visit?
kariyer|Hangimiz bir teslimden sonra masayı hemen toplar?|Which of us tidies the desk right after a deadline?
kariyer|Hangimiz çalışma molasını bir şarkıya göre ayarlar?|Which of us times a study break by a song?
kariyer|Hangimiz ders notuna küçük çizimler ekler?|Which of us adds little drawings to study notes?
evlilik|Bir kutlama yapsak hangimiz masaların yerini önce çizer?|If we held a celebration, which of us would sketch the table layout first?
evlilik|Bir nikâha gitsek hangimiz tebrik cümlesini önceden düşünür?|If attending a wedding ceremony, which of us would plan what to say first?
evlilik|Bir düğün planlasak hangimiz son şarkıya kadar dans eder?|If we planned a wedding, which of us would dance to the last song?
kiskanclik|Hangimiz eski bir fotoğrafın arka planındaki kişiyi hatırlar?|Which of us remembers the person in the background of an old photo?
kiskanclik|Hangimiz bir arkadaş grubunun iç şakasını daha hızlı çözer?|Which of us figures out a friend group’s inside joke faster?
kiskanclik|Hangimiz merak ettiği şeyi doğrudan sorup rahatlar?|Which of us feels better asking directly about something they wonder?
kiskanclik|Hangimiz aynı isimli iki kişiyi daha kolay karıştırır?|Which of us more easily mixes up two people with the same name?'''):add('who_more',pack,tr,en)
for tr,en in lines('''Uzaktan konuşurken bazı günler kamerayı kapalı tutmak.|Keeping the camera off on some calls from afar.
Ziyaretin ilk akşamına hiçbir etkinlik koymamak.|Planning no activity on the first evening of a visit.
Bir sonraki ziyaretin yol masrafını birlikte karşılamak.|Sharing travel costs for the next visit.'''):add('red_green','uzak_mesafe',tr,en,opts([('Kırmızı bayrak','Red flag'),('Yeşil bayrak','Green flag')],['red','green']))
for pack,tr,en,a,ae,b,be in lines('''para|Bir eşya seçerken hangisi?|When choosing an item, which?|İyi ikinci el|Good secondhand|Sade ve yeni|Simple and new
para|Küçük keyif bütçesi için hangisi?|For a small-treat budget, which?|Her hafta ufak mola|A little break weekly|Ayda tek özel gün|One special day monthly
para|Bir hediye alırken hangisi?|When buying a gift, which?|Önceden biriktirmek|Save ahead|O ay ayrı bütçe açmak|Set a separate budget that month
aile|Aile sofrasına ne götürelim?|What shall we bring to a family meal?|Birlikte yaptığımız yemek|Food we made together|Seçtiğimiz küçük tatlı|A little dessert we chose
aile|Uzun aile sohbetinde hangisi?|During a long family conversation, which?|Eski hikâyeler|Old stories|Yeni planlar|New plans
aile|Aile tanışmasını ne zaman yapalım?|When shall we meet family?|Sıradan bir hafta sonu|An ordinary weekend|Özel bir kutlamada|At a special celebration
birlikte_yasam|Birlikte yaşasak misafir için hangisi?|If we lived together, what about guests?|Kısa ve sık buluşmalar|Short frequent gatherings|Seyrek, uzun akşamlar|Rare long evenings
birlikte_yasam|Ortak evin düzeni hangisi olsun?|What shared-home layout?|Ayrı çalışma köşeleri|Separate workspaces|Büyük ortak masa|A large shared table
birlikte_yasam|Evde yemek planı için hangisi?|For meals at home, which?|Haftalık tek alışveriş|One weekly shop|Günlük küçük alışveriş|Small daily shops
kiskanclik|Eski bir fotoğrafı nasıl saklarsın?|How would you keep an old photo?|Ayrı özel albümde|In a separate private album|Diğer anılarla birlikte|With other memories
kiskanclik|Bir arkadaşımı tanırken hangisi?|When getting to know my friend, which?|Ben de yanında olayım|I am there too|Kendi sohbetiniz olsun|Have your own conversation
kiskanclik|Bir sınırı anlatırken hangisi?|When explaining a boundary, which?|Geçmiş bir örnek|An example from the past|Olası bir durum|A possible situation
uzak_mesafe|Bir ziyaretin ilk günü hangisi?|On the first day of a visit, which?|Önce dinlenme|Rest first|Kısa bir şehir turu|A short city tour
uzak_mesafe|Aynı yemeği uzaktan yaparken hangisi?|Cooking the same food from afar, which?|Adım adım arama|Call through every step|Sonuçta birlikte yemek|Meet to eat at the end
uzak_mesafe|Bir haftalık haberleşmede hangisi?|For a week of keeping in touch, which?|Her gün bir fotoğraf|One photo each day|Hafta sonu uzun özet|A long weekend catch-up'''):add('would_you_rather',pack,tr,en,opts([(a,ae),(b,be)]))
for pack,tr,en,a,ae,b,be,c,ce in lines('''sosyal_hayat|Arkadaşların başka bir arkadaşını da buluşmaya çağırmak istedi. Ne yaparsın?|Friends want to invite another friend to your gathering. What do you do?|Gruba uyarım|Go with the group|Önce kim olduğunu sorarım|Ask who they are first|Daha küçük buluşmayı öneririm|Suggest a smaller gathering
sosyal_hayat|Konser sonrası herkes başka yere geçmek istiyor, sen sabah erken kalkacaksın. Ne yaparsın?|Everyone wants to continue after a concert, but you must get up early. What do you do?|Vedalaşıp dönerim|Say goodbye and go back|Kısa süre kalırım|Stay briefly|Başka güne plan öneririm|Suggest a plan another day
para|Birlikte yemek için ayırdığınız bütçeden biraz arttı. Ne yaparsın?|There is some money left in your shared meal budget. What do you do?|Sonraki plan için saklarım|Keep it for the next plan|Küçük tatlı öneririm|Suggest a little dessert|Ulaşım masrafına ayırırım|Put it toward transport
para|Bir hediye fikri buldun ama kargo ücreti yüksek. Ne yaparsın?|You found a gift idea but delivery is expensive. What do you do?|Yakında benzerini ararım|Look for similar nearby|Teslim gününü değiştiririm|Change the delivery day|Başka küçük fikir seçerim|Choose another little idea
birlikte_yasam|Birlikte yaşadığınızı düşün. Evde ikiniz de aynı anda toplantı yapacaksınız. Ne yaparsın?|Imagine living together and both having meetings at once. What do you do?|Ayrı odaları planlarım|Plan separate rooms|Bir toplantının saatini sorarım|Ask about shifting one meeting|Kulaklıkla farklı köşe seçerim|Choose another spot with headphones
birlikte_yasam|Ortak evde küçük bir eşya kayboldu, ikiniz de farklı yere koyduğunuzu hatırlıyorsunuz. Ne yaparsın?|In a shared home, a small item is missing and you remember different locations. What do you do?|Sırayla iki yere bakarım|Check both places in turn|Son kullanımı hatırlarım|Recall its last use|Aramayı kısa süre bırakırım|Pause the search briefly
romantik|Buluşmaya küçük bir not yazdın ama evde unuttun. Ne yaparsın?|You wrote a small date note but left it at home. What do you do?|İçeriğini söylerim|Say what it contained|Sonradan fotoğraf yollarım|Send a photo later|Yeni kısa not yazarım|Write a new short note
romantik|Güzel bir haberin var ama partnerin şu an meşgul. Ne yaparsın?|You have good news but your partner is busy. What do you do?|Sonra aramak için sorarım|Ask about calling later|Kısa müjde mesajı atarım|Send a short good-news message|Akşam anlatmayı beklerim|Wait to tell it in the evening
romantik|Yıldönümünüz hafta içi yoğun bir güne geldi. Ne yaparsın?|Your anniversary falls on a busy weekday. What do you do?|O gün kısa bir mola seçerim|Choose a short break that day|Hafta sonuna planlarım|Plan for the weekend|Ufak notla günü işaretlerim|Mark the day with a little note
gelecek|Bir kurs ikinizin de ilgisini çekiyor ama saatleri farklı uyuyor. Ne yaparsın?|A course interests both of you but different times suit you. What do you do?|Ayrı saatlerde katılırım|Attend at separate times|Başka kurs ararım|Look for another course|Bu dönemde sırayla denerim|Try it in turn this term
gelecek|Gelecek ay için bir plan yaptınız, programın değişti. Ne yaparsın?|You planned next month, but your schedule changed. What do you do?|Yeni tarih bulurum|Find a new date|Planı iki parçaya bölerim|Split the plan into two parts|Daha kısa hâlini öneririm|Suggest a shorter version
gelecek|Yeni bir şehir fikrinde ikiniz farklı semtleri seviyorsunuz. Ne yaparsın?|You like different neighborhoods in a possible new city. What do you do?|İkisini gezmeyi planlarım|Plan to explore both|İşe gidişleri karşılaştırırım|Compare commutes|Bir üçüncü seçenek ararım|Look for a third option
gelecek|Birlikte hobiye başlamak istiyorsunuz, malzemeler bütçeyi aşıyor. Ne yaparsın?|You want a shared hobby but supplies are over budget. What do you do?|Ödünç seçenek ararım|Look for borrowing options|Daha küçük denemeyle başlarım|Start with a smaller trial|Bir süre birikim yaparım|Save for a while
evlilik|Bir nikâh planını düşünün. İkiniz farklı mevsimler istiyorsunuz. Ne yaparsın?|Imagine planning a wedding ceremony with different season preferences. What do you do?|Tarih seçeneklerini karşılaştırırım|Compare possible dates|Tören ve kutlamayı ayırırım|Separate ceremony and celebration|Ulaşımı önce düşünürüm|Consider travel first
evlilik|Bir kutlama planında sevdiğiniz şarkılar çok farklı. Ne yaparsın?|Your favorite songs differ greatly for a celebration. What do you do?|Sırayla şarkı seçerim|Choose songs in turn|İki ayrı bölüm yaparım|Make two sections|İkimizin sevdiği birkaçını ararım|Look for some we both like
evlilik|Bir düğün hayalinde yakınların çok uzak şehirlerde. Ne yaparsın?|In an imagined wedding, loved ones live far away. What do you do?|Tarihi erken haber veririm|Announce the date early|Küçük ayrı kutlama düşünürüm|Consider a small separate celebration|Çevrimiçi katılma seçeneği ararım|Look for an online attendance option
evlilik|Bir kutlama hazırlığında yapılacak işlerin listesi uzadı. Ne yaparsın?|The task list for a celebration keeps growing. What do you do?|Listeyi sadeleştiririm|Simplify the list|İşleri aramızda bölerim|Divide tasks between us|Yardım isteyecek kişileri seçerim|Choose people to ask for help'''):add('what_would_you_do',pack,tr,en,opts([(a,ae),(b,be),(c,ce)]))
for pack,tr,en,a,ae,b,be,c,ce in lines('''iletisim|Mesaj yazarken en sık hangi işareti kullanırsın?|What punctuation do you use most in messages?|Üç nokta|Ellipsis|Ünlem|Exclamation mark|Nokta|Period
iletisim|Derdini anlatmadan önce genelde ne yaparsın?|What do you usually do before sharing a concern?|Biraz düşünürüm|Think a little|Not alırım|Make notes|Hemen konuşurum|Talk right away
iletisim|Bir aramaya hazırlanırken nerede olmayı seçersin?|Where do you choose to be for a call?|Yürürken|On a walk|Evde otururken|Sitting at home|Mola köşesinde|In a break spot
birlikte_yasam|Evde su içerken en çok ne kullanırsın?|What do you most often drink water from at home?|Bardak|Glass|Şişe|Bottle|Kupa|Mug
birlikte_yasam|Evde bir şey ararken ilk nereye bakarsın?|Where do you look first when searching at home?|Masaya|The table|Çantama|My bag|Girişe|The entrance
birlikte_yasam|Bulaşık yıkarken ne açarsın?|What do you put on while washing dishes?|Müzik|Music|Bir sohbet kaydı|A spoken recording|Hiçbir şey|Nothing
sosyal_hayat|Grup planı yapılırken ilk neyi sorarsın?|What do you ask first when a group makes plans?|Saati|The time|Yeri|The place|Kimlerin geleceğini|Who is coming
sosyal_hayat|Bir doğum gününü nasıl hatırlarsın?|How do you remember a birthday?|Takvimden|From a calendar|Aklımdan|From memory|Gruptan|From the group chat
sosyal_hayat|Bir davette boş tabakları görünce ne yaparsın?|What do you do when you see empty plates at a gathering?|Toplarım|Collect them|Ev sahibine sorarım|Ask the host|Kendi tabağımı kaldırırım|Clear my own plate
uzak_mesafe|Aramada en çok hangi içeceğin yanında olur?|What drink do you most often have on a call?|Çay|Tea|Kahve|Coffee|Su|Water
uzak_mesafe|Buluşma yolunda ilk neye bakarsın?|What do you check first on the way to a visit?|Varış saatine|Arrival time|Mesajlara|Messages|Yol durumuna|Travel conditions
uzak_mesafe|Uzun aramadan sonra ilk ne yaparsın?|What do you do first after a long call?|Bir şeyler yerim|Eat something|Hazırlanırım|Get ready|Kısa not yazarım|Write a short note
para|Alışveriş fişini genelde ne yaparsın?|What do you usually do with a shopping receipt?|Saklarım|Keep it|Fotoğraf çekerim|Photograph it|Kontrol edip atarım|Check and discard it
para|Büyük alışverişte en çok hangi bilgiye bakarsın?|What information matters most for a big purchase?|Kullanım ömrü|Useful life|Fiyatı|Price|Yorumlar|Reviews
para|Bir ödeme gününü nasıl hatırlarsın?|How do you remember a payment date?|Takvim|Calendar|Otomatik hatırlatma|Automatic reminder|Aklımda|Memory
aile|Aile ziyaretine giderken nasıl haber verirsin?|How do you announce a family visit?|Ararım|Call|Mesaj atarım|Message|Önceden gün seçerim|Choose a day ahead
aile|Aile sofrasında en çok hangi içeceği alırsın?|What drink do you most often have at a family meal?|Çay|Tea|Su|Water|Kahve|Coffee
aile|Eski bir aile fotoğrafına bakınca ilk neyi sorarsın?|What do you ask first about an old family photo?|Nerede çekildiğini|Where it was taken|Kimlerin olduğunu|Who is in it|Ne zaman olduğunu|When it was taken
kariyer|Çalışmaya başlamadan önce masanda ne olsun istersin?|What do you want on your desk before starting work or study?|İçecek|A drink|Defter|A notebook|Boş alan|Clear space
kariyer|Bir işi bitirince onu nasıl işaretlersin?|How do you mark a finished task?|Üstünü çizerim|Cross it out|Tik atarım|Tick it off|Liste tutmam|Do not keep a list
kariyer|Yeni konu öğrenirken ilk hangi kaynağı açarsın?|What resource do you open first to learn a topic?|Yazı|An article|Video|A video|Örnek uygulama|A worked example
kiskanclik|Yakın arkadaş listesi oluştururken neye bakarsın?|What guides your close-friends list?|Günlük görüştüklerime|Daily contacts|Eski dostlarıma|Old friends|Paylaşacağım konuya|The topic I will share
kiskanclik|Eski mesajları genelde nasıl tutarsın?|How do you usually keep old messages?|Arşivlerim|Archive them|Olduğu gibi bırakırım|Leave them as they are|Ara sıra ayıklarım|Sort them occasionally
kiskanclik|Bir yeni arkadaşını tanıtırken önce ne söylersin?|What do you say first when introducing a new friend?|Nereden tanıştığımızı|How we met|İsmini|Their name|Ortak ilgimizi|Our shared interest
flortoz|İltifat duyunca en çok ne yaparsın?|What do you most often do on hearing a compliment?|Gülümserim|Smile|Ben de iltifat ederim|Return a compliment|Biraz utanırım|Feel a little shy
flortoz|Bir buluşma için kıyafeti ne zaman seçersin?|When do you choose an outfit for a date?|Bir gün önce|A day before|Çıkmadan hemen önce|Just before leaving|Gün içinde|During the day
flortoz|Flörtöz mesajın sonuna ne koyarsın?|What do you put at the end of a flirty message?|Bir emoji|An emoji|Bir soru|A question|Hiçbir şey|Nothing'''):add('guess',pack,tr,en,opts([(a,ae),(b,be),(c,ce)]))
append_rows('questions',rows);print('Completed rounds with',len(rows),'items')
