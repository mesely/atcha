from edit import *
x=read(SEED.read_text());changes={t:{} for t in x}
def q(id,tr,en,**kw): changes['questions'][id]={'prompt':bi(tr,en),**kw}
q('d_045','Benim yanımda kendini en rahat hangi hâlinle hissediyorsun?','Which side of yourself feels most at ease around me?')
q('d_136','Bugün işin iki saat erken bitse neye zaman ayırırdın?','If you finished two hours early today, what would you make time for?')
q('d_138','Benden gelen hangi bildirim seni gülümsetiyor?','Which notification from me makes you smile?')
q('d_141','Sadece ikimiz için bir mesaj grubu açsak adını ne koyardın?','What would you name a group chat for just us?')
q('d_191','Bir mesaj geldiğinde genelde nasıl cevap verirsin?','How do you usually reply when a message arrives?',options=opts([('Hemen cevaplarım','Reply right away'),('Sonuna kadar okuyup cevaplarım','Read it all before replying'),('Biraz düşünüp cevaplarım','Think a little before replying')]))
q('d_092','Stresli bir günün sonunda hangi sesi duymak iyi gelir?','What sound feels good after a stressful day?',options=opts([('Yağmur','Rain'),('Sevdiğim bir şarkı','A favorite song'),('Tanıdık bir ses','A familiar voice'),('Sessizlik','Silence')]))
q('d_103','Konuşurken gülmekten cümleyi bitiremediğimiz bir anı anlat.','Tell me about a conversation when we laughed too much to finish a sentence.')
q('pr_anilar_01','İlk mesajlaşmalarımızı genelde hangi saatte yapardık?','What time of day did we usually message each other early on?')
q('pr_anilar_02','İlk buluşmamız hangi mevsimdeydi?','What season was our first date in?')
q('pr_anilar_10','Arkadaşlarınla ilk tanışmamda kim vardı?','Who was there when I first met your friends?')
q('who_eglenceli_09','Hangimiz asansörde yanlış kata basar?','Which of us presses the wrong floor in an elevator?')
q('who_romantik_07','Hangimiz buluşmadan sonra ilk güzel mesajı yollar?','Which of us sends the first sweet message after a date?')
q('wwyd_kariyer_06','Partnerinin yetiştirmesi gereken bir iş var; senin akşamın boş. Ne yaparsın?','Your partner has a deadline to meet, and your evening is free. What do you do?')
q('wwyd_aile_08','Aile ziyaretinde konuşulan konu partnerine yabancı geliyor. Ne yaparsın?','Your partner is unfamiliar with a topic during a family visit. What do you do?')
q('wwyd_kiskanclik_06','Eski bir fotoğrafın sosyal medyada yeniden karşına çıktı. Ne yaparsın?','An old photo of you resurfaced on social media. What do you do?')
q('wwyd_iletisim_08','Sohbet ederken yapman gereken bir işi hatırladın. Ne yaparsın?','You remember a work task while chatting. What do you do?')
q('wyr_uzak_mesafe_01','Bir ayda birlikte geçirebileceğiniz toplam gün sayısı aynı. Hangisini seçerdin?','With the same total days together each month, which would you choose?')
q('gs_kiskanclik_02','Telefonundaki fotoğrafları en son neye göre ayırdın?','How did you last organize the photos on your phone?')
q('gs_flortoz_02','Bana yazdığın son iltifatta hangi özelliğimden söz ettin?','What feature of mine did you mention in your last compliment to me?')
changes['questions']['gs_romantik_03']={'options':opts([('Sadece adıyla','First name only'),('Adı ve soyadıyla','First and last name'),('Takma isimle','A nickname'),('Adı ve bir emojiyle','Name and an emoji')])}
changes['questions']['wwyd_romantik_02']={'options':opts([('Birlikte başka bir şeyle değiştirmeyi öneririm','Suggest exchanging it for something else together'),('Birlikte kullanmanın yolunu bulurum','Find a way to use it together'),('Sürprizin hikâyesini anlatırım','Tell the surprise’s story')])}
# Turkish casing: do not use English lower() on capital dotted I.
for r in x['questions']:
 tr=r['prompt']['tr']
 if r['id'].startswith('d_') and 231<=int(r['id'][2:])<=250:
  tr=tr.replace('Bugün Bugünkü','Bugünkü').replace('Bugün Birbirinize bugün','Bugün birbirinize').replace('Bugün Birbirinize','Bugün birbirinize').replace('Bugün Her','Bugün her').replace('Bugün Aynı','Bugün aynı').replace('Bugün Bu','Bugün bu').replace('Bugün Bulunduğunuz','Bugün bulunduğunuz').replace('Bugün Bir','Bugün bir').replace('Bugün İkinizin','Bugün ikinizin').replace('Bugün Hafta','Bugün hafta')
 if '\u0307' in tr: tr=tr.replace('i\u0307','i')
 if tr!=r['prompt']['tr']:changes['questions'].setdefault(r['id'],{})['prompt']=bi(tr,r['prompt']['en'])
# New quick-choice rounds receive real contexts instead of one generic lead-in.
contexts={'para':['Market alışverişinde','Hediye için','Harcama takibinde','Bir alışverişte','Bir eşya gerektiğinde','Birikim hedefinde','Bütçe planında','Bir hesabı paylaşırken'], 'aile':['Haberleşirken','Aileyle görüşürken','Ziyaret zamanı','Bir ziyarette','Aile buluşmasında','Birlikte vakit geçirirken','Bir ziyaret planında','Aileyle bir akşam'], 'kariyer':['Çalışırken','Yeni konu öğrenirken','Not alırken','Mola düzeninde','Ders çalışırken','İşe başlarken','Fikir geliştirirken','Öğrenme düzeninde'], 'sosyal_hayat':['Konsere giderken','Arkadaşlarla','Fotoğraf paylaşırken','Bir buluşmada','Arkadaş planında','Bir araya gelince','Buluşmada','Birlikte vakit geçirirken'], 'evlilik':['Bir nikâh düşünsen','Bir davet hazırlasan','Bir kutlamanın tatlısı','Bir kutlamanın müziği','Bir kutlamanın fotoğrafları','Bir kutlamada söz alsan','Bir nikâhtan sonra','Bir kutlamanın yeri'], 'gelecek':['Yaşamak istediğin yerde','Yeni bir beceri için','Bir taşınma düşünsen','Hayalindeki evde','Gezi planında','Yeni bir uğraşta','Yaşayacağın yerde','Gelecekte günlük hayatın']}
for pack,lead in contexts.items():
 qs=[r for r in x['questions'] if r['game_type_id']=='this_or_that' and r['pack_id']==pack]
 for r,c in zip(qs,lead):
  a,b=[o['label']['tr'] for o in r['options']]; a=a[0].replace('İ','i').replace('I','ı').lower()+a[1:]; b=b[0].replace('İ','i').replace('I','ı').lower()+b[1:]
  q(r['id'],c+': '+a+' / '+b+'?',r['prompt']['en'])
# Distinct guide subtitles and read-step setups, each specific to its activity.
setups={
'g_telefon_molasi':('Beş dakika, tek sohbet.','Five minutes, one conversation.','Birinizin acil bir iş beklemediği saati seçin. Yan yana ya da aramada başlayabilirsiniz.','Choose a time neither is waiting for something urgent. Begin together or on a call.'),
'g_hafta_plani':('Küçük planı takvime yazalım.','Put a little plan on the calendar.','Takvimlerinizi açın. Önce boş saatleri bulun; etkinliği sonra seçebilirsiniz.','Open your calendars. Find free times first; choose the activity later.'),
'g_yogun_hafta':('İş, ders ve aradaki boşluklar.','Work, study and the gaps between.','Bu haftanın programını önünüze alın. İş, ders ve diğer sorumlulukların hepsi sayılır.','Have this week’s schedule handy. Work, study and other responsibilities all count.'),
'g_uygun_butce':('Pahalı geleni rahatça söylemek.','Say comfortably when it feels expensive.','Küçük bir dışarı çıkma planını düşünün. Rakam söylemek istemezseniz uygun, biraz pahalı gibi tariflerle başlayın.','Think of a small outing. If you do not want to name figures, start with descriptions like affordable or a little expensive.'),
'g_yeniden_mesaj':('O cümlede ne demek istedin?','What did you mean in that sentence?','İkiniz de hazır değilseniz bekleyin. Hazırsanız sadece yanlış anlaşılan bir cümleyi seçin, bütün geçmişi açmak gerekmiyor.','Wait if either of you is not ready. Otherwise choose just one misunderstood sentence; no need to revisit everything.'),
'g_arama_enerjisi':('Kısa mesaj da yakınlık olabilir.','A short message can feel close too.','Yoğun bir günü ve rahat bir günü düşünün. İkisinde de aynı uzunlukta arama yapmak zorunda değilsiniz.','Think of a busy day and an easy day. Calls need not be equally long on both.'),
'g_aile_daveti':('Önce bizim takvimimiz.','Our calendar first.','Gerçek ya da olası bir davet seçin. Aileyle görüşmek istemiyorsanız başka bir yakınınızın davetini düşünebilirsiniz.','Choose a real or possible invitation. If you do not want to see family, consider another loved one’s invitation.'),
'g_paylasmadan_once':('Hangi kare, kimlere açık?','Which picture, visible to whom?','Bir fotoğrafı açabilirsiniz ama paylaşmak şart değil. Her biriniz kendiniz için neyin rahat olduğunu anlatın.','You may open a photo, but posting is optional. Each explain what feels comfortable for you.'),
'g_isin_takibi':('Sadece yapmak değil, hatırlamak da.','Remembering it as well as doing it.','Birlikte yaşasanız yapılacak tek bir iş seçin: alışveriş, çamaşır ya da fatura takibi. Başından sonuna kim neyi fark ediyor?','Choose one task you would have if living together: shopping, laundry or bills. Who notices each part from start to finish?'),
'g_tatil_ilk_adim':('Önce nasıl bir mola?','First, what kind of break?','Yakın ya da uzak bir gezi düşünün. Bugün bilet almıyoruz; sadece ikinizin ne beklediğini öğrenin.','Imagine a nearby or distant trip. No booking today; just learn what you each want from it.'),
'g_sinav_destegi':('Yoğun günde işe yarayan yardım.','Help that works on a busy day.','Yaklaşan bir teslim ya da sınav varsa onu seçin. Yoksa yoğun geçtiğini hatırladığınız bir güne bakın.','Choose an upcoming deadline or exam if there is one. Otherwise recall a busy day.'),
'g_ortak_rutin':('Yapınca iyi gelen küçük tekrarlar.','Little repeats that feel good.','Her gün yapmak zorunda olmayacağınız bir keyif arayın. Bir haftalık deneme yeter.','Look for a pleasure you do not have to repeat daily. A one-week trial is enough.'),
'g_ayin_detaylari':('Büyük olay değil, küçük iyi an.','Small good moments, not big events.','İlk konuşmanızdan bugüne bir an seçebilirsiniz. Bir ayı doldurmuş olmanız gerekmiyor.','Choose a moment from your first conversation onward. No need to have been together for a month.'),
'g_arkadas_zamani':('Kendi dostlarımız, ortak takvimimiz.','Our own friends, our shared calendar.','Bir arkadaş buluşması düşünün. Birlikte katılmak da ayrı gitmek de konuşabileceğiniz seçenekler.','Think of a gathering with friends. Attending together or separately are both options.'),
'g_uyku_duzeni':('Işık, ses ve sabah alarmı.','Lights, sounds and the morning alarm.','Birlikte bir gece geçirdiğinizi hayal edin. Gerçek bir ortak eviniz olması gerekmiyor.','Imagine spending a night together. No need to have an actual shared home.'),
'g_hediye_sohbeti':('Sürprizi bozmadan ölçüsünü seçmek.','Choose the scale without spoiling the surprise.','Yaklaşan bir kutlamayı ya da sıradan bir jesti düşünün. Hediye almak zorunda değilsiniz.','Think of an upcoming celebration or an everyday gesture. Buying a gift is optional.'),
'g_plan_degisti':('İptal olduysa başka bir yol var.','There is another way after cancellation.','İkiniz de hazır olduğunuzda açın. Son iptal olan küçük planı seçin; önce hevesinizin hangi kısmının yarım kaldığını anlatın.','Open this when you are both ready. Choose the last small canceled plan and first explain what you missed about it.'),
'g_kendime_zaman':('Kendimize ayırdığımız bir saat.','An hour we keep for ourselves.','Kendi başınıza geçen bir saat düşünün. Bunu birlikte zamandan vazgeçmek gibi değil, günlük bir tercih olarak anlatın.','Imagine an hour on your own. Describe it as an everyday preference rather than giving up time together.'),
'g_ziyaret_yolu':('Biletin yanında dinlenme vakti de var.','There is rest time alongside the ticket.','Bir sonraki buluşmanın olası yolunu düşünün. Henüz tarih yoksa örnek bir hafta sonu yeter.','Think of a possible journey for the next visit. If no date is set, a sample weekend is enough.'),
'g_kutlama_bizim':('Bizim sevdiğimiz gibi kutlamak.','Celebrate the way we like.','Evlilik istiyorsanız bir nikâhı, istemiyorsanız başka bir dönüm noktasını hayal edin. Bugün kesin karar vermeniz gerekmiyor.','Imagine a ceremony if you want marriage, or another milestone if you do not. No final decisions needed today.'),
'g_begeniler':('Etiket koymadan merak etmek.','Be curious without labeling.','İkiniz de sakin olduğunuzda örnek bir beğeni ya da yorumu konuşun. Gerçek hesapları açmanız gerekmiyor.','Discuss a sample like or comment when you are both calm. No need to open actual accounts.'),
'g_ilk_adim_yeni':('On dakika, ilk deneme.','Ten minutes, a first try.','Yanınıza kâğıt kalem ya da bir deste kart alın. Uzaktaysanız kamerada gösterebileceğiniz basit bir şey seçin.','Bring paper and pencil or a deck of cards. If apart, choose something simple you can show on camera.'),
'g_bulusma_ipucu':('Bir mesaj, küçük bir merak.','One message, a little curiosity.','İkiniz de isterseniz başlayın. Bir iltifat ya da kıyafet ayrıntısı yeter; rahat etmediğiniz adımı geçin.','Begin if you both want to. A compliment or outfit detail is enough; skip any step you do not feel comfortable with.'),
'g_gelecek_degisebilir':('Eski hayal, yeni fikir.','An old dream, a new idea.','Bir zamanlar istediğiniz küçük bir planı düşünün. Bütün geleceği tek konuşmada çözmek gerekmiyor.','Think of a small plan you once wanted. No need to settle your whole future in one conversation.')}
for r in x['guides']:
 s=r['steps']; fields={}
 if r['id'] in setups:
  sub,se,setup,ste=setups[r['id']];fields['subtitle']=bi(sub,se);s[0]['body']=bi(setup,ste)
 if r['id']=='g_plan_degisti':fields['title']=bi('Plan değişti, güzel bir şey kalsın','Plans changed; keep something to enjoy')
 if r['id']=='g_kesintisiz_dinleme':s[3]['prompt']=bi('Sözün kesilmeden dinlenmek sana nasıl geldi?','How did it feel to be listened to without interruption?')
 if r['id']=='g_sevildigini_hissetmek':s[3]['prompt']=bi('Bu hafta benim için yapmak istediğin küçük bir şey ne?','What small thing would you like to do for me this week?')
 if r['id']=='g_isin_takibi':s[2]['prompt']=bi('Bir işi hatırlamak, malzemesini almak ve tamamlamak: hangisi sana daha kolay gelir?','Remembering a task, getting supplies or finishing it: which feels easiest to you?')
 if r['id']=='g_ilk_adim_yeni':s[1]['prompt']=bi('Bana öğretmek için hangi küçük beceriyi seçerdin?','What small skill would you choose to teach me?')
 if fields or r['id'] in ['g_kesintisiz_dinleme','g_sevildigini_hissetmek','g_isin_takibi','g_ilk_adim_yeni']: fields['steps']=s;changes['guides'][r['id']]=fields
# Make close date concepts distinct, not different sized copies.
changes['date_ideas']['di_trenle_gunubirlik']={'title':bi('Rayların götürdüğü kasaba','A town along the rails'),'body':bi('Trenle ulaşabileceğiniz küçük bir kasaba seçin. Varınca bir yerel fırın ve kısa yürüyüş rotası keşfedin. Gidiş dönüş biletini ve saatleri önceden kontrol edin.','Choose a small town reachable by train. Discover a local bakery and a short walking route. Check return tickets and times beforehand.')}
changes['date_ideas']['di_kucuk_surpriz_teslim']={'title':bi('Aynı saatte küçük bir tat','A little taste at the same time'),'body':bi('İkiniz de isterseniz küçük bir bütçe belirleyip kendi adresinize aynı türden bir tatlı söyleyin. Teslim saatleri farklıysa bekletmek yerine sonra aramada tadını konuşun.','If you both like, set a small budget and order the same kind of dessert to your own addresses. If deliveries differ, compare tastes on a call later instead of waiting.')}
changes['date_ideas']['di_minik_foto_baski']={'title':bi('Fotoğraftan ayraç','A bookmark from a photo'),'body':bi('İkinizin de beğendiği bir fotoğrafı küçük boy bastırın. Evdeki kâğıtla iki kitap ayracı yapın; uzaktaysanız aynı fotoğrafı ayrı ayrı kullanabilirsiniz.','Print a small photo you both like. Use paper at home to make two bookmarks; if apart, use the same photo separately.'),'art':'book'}
save_changes(changes)
# Record the separate critic pass durably; full final per-ID decision reconciliation follows.
(ROOT/'tool/content/critic_changes.json').write_text(json.dumps(changes,ensure_ascii=False,indent=2)+'\n')
print('Critic repair rows',sum(len(v) for v in changes.values()))
