from edit import *
x=read(SEED.read_text());c={t:{} for t in x}
def q(id,tr,en,**kw):c['questions'][id]={'prompt':bi(tr,en),**kw}
def scale(id,tr,en,a,ae,b,be):q(id,tr,en,scale_labels={'min':bi(a,ae),'max':bi(b,be)})
scale('d_044','Kalabalık bir ortamda ne kadar rahat edersin?','How comfortable are you in a crowded setting?','Pek rahat değilim','Not very comfortable','Çok rahatım','Very comfortable')
scale('d_082','Bugün keyfin nasıl?','How is your mood today?','Keyifsizim','Feeling low','Keyfim yerinde','Feeling good')
scale('d_171','Bugün yeni bir plan yapmaya ne kadar hâlin var?','How much energy do you have for a new plan today?','Hiç hâlim yok','No energy for it','Hazırım','Ready for it')
scale('pr_eglenceli_02','Bir filmde ağlama ihtimalin ne kadar?','How likely are you to cry during a film?','Hiç olası değil','Very unlikely','Çok olası','Very likely')
q('rg_kiskanclik_06','Partnerinin paylaşmak istediği eski bir ilişki anısını dinlemek.','Listening to an old relationship memory your partner chooses to share.')
q('wwyd_birlikte_yasam_02','Birlikte yaşadığınızı düşün. Evde misafir kalacak ama senin sınav haftan. Ne yaparsın?','Imagine living together. A guest will stay during your exam week. What do you do?')
q('tot_aile_03','Aile ziyareti: bayramdan önce / bayramdan sonra?','Family visit: before or after bayram?')
q('tot_gelecek_07','Yaşayacağın yerde: her yere yürümek / iyi toplu taşıma?','Where you live: walking everywhere or good public transport?',options=opts([('Her yere yürümek','Walking everywhere'),('İyi toplu taşıma','Good public transport')]))
# Natural English meaning now includes the actual quick-choice context.
for r in x['questions']:
 if r['game_type_id']=='this_or_that' and r['pack_id'] in ['para','aile','kariyer','sosyal_hayat','evlilik','gelecek']:
  en={'para':'For money and spending','aile':'For family time','kariyer':'For work or study','sosyal_hayat':'For social plans','evlilik':'For an imagined celebration','gelecek':'For future plans'}[r['pack_id']]+': '+r['options'][0]['label']['en'].lower()+' or '+r['options'][1]['label']['en'].lower()+'?'
  c['questions'].setdefault(r['id'],{})['prompt']=bi(c['questions'].get(r['id'],{}).get('prompt',r['prompt'])['tr'],en)
for r in x['guides']:
 id=r['id'];s=r['steps'];kw={}
 if id=='g_para_rahatca':kw['subtitle']=bi('Harcama, birikim ve hesabı paylaşmak üzerine sakin bir sohbet.','A calm conversation about spending, saving and sharing the bill.')
 if id=='g_arama_enerjisi':s[2]['prompt']=bi('Uzun bir konuşma için sana en uygun zaman hangisi?','When is the best time for you to have a longer conversation?');kw['steps']=s
 if id=='g_uyku_duzeni':kw['intro']=bi('Birlikte bir gece geçirseniz farklı uyku saatlerinize nasıl uyum sağlarsınız?','If you spent a night together, how would you accommodate different bedtimes?')
 if kw:c['guides'][id]=kw
c['date_ideas']['di_kutu_oyunu_turnuvasi']={'body':bi('Evdeki oyunları çıkarıp üç turluk bir turnuva yapın. Sonraki oyunu kaybeden seçsin.','Bring out games you own for a three-round tournament. Let the person who lost choose the next game.')}
c['date_ideas']['di_soru_kavanozu']={'body':bi('İkiniz de kendi kavanozunuza onar soru koyun. Yemekte ya da aramada sırayla bir soru çekip birbirinize sorun.','Each put ten questions in your own jar. At dinner or on a call, take turns drawing one and asking each other.')}
c['date_ideas']['di_uzaktan_sabah_kahvesi']={'minutes':5}
c['date_ideas']['di_portre']={'body':bi('Kâğıt, kalem ve on dakika ayırın. Birbirinizin portresini çizip gösterin. Ne kadar benzediğinden çok hangi ayrıntıyı yakaladığınız konuşulsun.','Set aside paper, pencils and ten minutes. Draw each other and show your portraits. Focus on the detail you captured rather than how closely the drawing resembles them.')}
c['date_ideas']['di_ses_haritasi']={'body':bi('Yakında kısa bir yürüyüş yapıp üç farklı sesi not edin. Eve dönünce duyduğunuz sesleri sırayla taklit edin; öbürü hangi ses olduğunu tahmin etsin.','Take a short nearby walk and note three sounds. Back home, take turns imitating the sounds and let the other guess each one.')}
# Choice-based partner knowledge: specific, plausible answers rather than all new text.
def lines(s):return [z.split('|') for z in s.strip().splitlines()]
for id,a,ae,b,be,d,de in lines('''pr_eglenceli_11|Kedilerle ilgili kural|A rule about cats|Yemekle ilgili kural|A rule about food|Oyunla ilgili kural|A rule about games
pr_romantik_07|Tuzlu bir şey|Something savory|Tatlı bir şey|Something sweet|Meyve|Fruit
pr_romantik_08|Sessiz bir köşe|A quiet corner|Manzaralı bir yer|Somewhere with a view|Hareketli bir sokak|A lively street
pr_romantik_09|Sıcak bir şey|Something warm|Peynir ve zeytin|Cheese and olives|Meyve|Fruit
pr_anilar_08|Evde odama çekilirdim|In my room at home|Yolda olurdum|On my way somewhere|Bir molada olurdum|On a break
pr_derin_08|Yakın bir arkadaşım|A close friend|Seni büyüten biri|Someone who raised me|Sen|You
pr_derin_09|Biraz düşünmek istiyorum|I want to think a bit|Bunu sonra konuşalım|Let us discuss it later|Şimdilik kendime kalsın|I will keep it to myself for now
pr_iletisim_07|Önce planlarım|Plan it first|Doğaçlarım|Improvise|Kısa kısa gönderirim|Send it in short parts
pr_iletisim_08|Kaldığım yere dönerim|Return to where I was|Sonra devam ederim|Continue later|Kısa bir özet yaparım|Give a short recap
pr_iletisim_10|Yürürken|On a walk|Sakin bir masada|At a quiet table|Kısa bir aramada|On a short call
pr_iletisim_11|Bir saat seçerim|Choose a time|Kısa not bırakırım|Leave a short note|Müsait olunca yazarım|Write when free
pr_birlikte_yasam_01|Müzik|Music|Sohbet kaydı|A spoken recording|Sessizlik|Quiet
pr_birlikte_yasam_03|Mutfağı|The kitchen|Girişi|The entrance|Oturma yerini|The sitting area
pr_birlikte_yasam_04|Bir şey dinlerim|Listen to something|Bir şey izlerim|Watch something|Sessizce bitiririm|Finish in quiet
pr_birlikte_yasam_05|Işığa|The light|Sessizliğe|The quiet|Masanın yerine|Desk position
pr_sosyal_hayat_02|Ev sahibine|The host|Yanımdaki arkadaşa|The friend beside me|Sana|You
pr_sosyal_hayat_03|Masaya, ekranı aşağı|On the table, face down|Çantama|In my bag|Cebime|In my pocket
pr_sosyal_hayat_04|Ortak tanıdıklardan|Mutual friends|O günkü etkinlikten|The day’s activity|Müzik ya da filmden|Music or film
pr_sosyal_hayat_05|Ayakta|Standing|Oturarak|Sitting|Mekâna göre|Depends on the venue
pr_uzak_mesafe_06|Koltuk|The couch|Masa başı|At the desk|Pencere yanı|By the window
pr_uzak_mesafe_07|Yediğim bir şeyi|Something I ate|Yol manzarasını|A view on the way|Yaptığım bir işi|Something I did
pr_uzak_mesafe_08|Şarj aleti|A charger|Kıyafet|Clothes|Küçük bir hediye|A small gift
pr_uzak_mesafe_09|Günümün ayrıntısı|A detail from my day|Aklımdaki soru|A question on my mind|Yeni gördüğüm şey|Something new I saw
pr_gelecek_07|Market|A grocery store|Yürüyüş yeri|A walking spot|Kütüphane|A library
pr_gelecek_08|Yolda beklemek|Waiting on the road|Ekrana bakmak|Looking at screens|İşleri yetiştirmek|Rushing to finish tasks
pr_gelecek_10|Market|A grocery store|Park|A park|Bir dostumun evi|A friend’s home
pr_para_07|Önceki fiyatıyla|Its previous price|Ne kadar kullanacağımla|How much I will use it|Benzer ürünlerle|Similar products
pr_para_08|Ayın diğer harcamalarını|Other monthly expenses|Kargonun ücretini|Delivery cost|Kutlama planını|The celebration plan
pr_para_11|Paket yemek|Takeaway|Küçük alışverişler|Small purchases|Ücretli etkinlikler|Paid activities
pr_aile_06|Kimlerin geleceğini|Who will be there|Ne kadar kalacağımızı|How long we will stay|Yemek saatini|Mealtime
pr_aile_08|Bugün kısa kalacağız|We will keep it short today|Başka işimiz de var|We have another commitment|Bir sonraki sefere uzun oturalım|Let us stay longer next time
pr_aile_10|Önce dinlerim|Listen first|Önce sorarım|Ask first|Kendi örneğimi anlatırım|Share my example
pr_kariyer_06|Tuzlu atıştırmalık|Savory snack|Meyve|Fruit|Tatlı|Something sweet
pr_kariyer_07|Bilgisayarı|The computer|Bildirimleri|Notifications|Ders notlarını|Study notes
pr_kariyer_08|Sabah|Morning|Öğle molası|Lunch break|Akşam|Evening
pr_evlilik_07|Ana yemek|A main dish|Tatlı|Dessert|Küçük atıştırmalıklar|Little snacks
pr_evlilik_08|Nerede yaşayacağımızı|Where we would live|Masrafları|Costs|Günlük düzeni|Daily routine
pr_kiskanclik_06|Kim olduğuna|Who it is|Ne yazdığına|What it says|Ortak tanıdığa|A mutual connection
pr_kiskanclik_07|Biraz bakarım|Look for a while|Geçerim|Scroll past|Arşive koyarım|Archive it
pr_flortoz_01|Saçımı|My hair|Kıyafetimi|My outfit|Gülüşümü|My smile
pr_flortoz_04|Gülümserim|Smile|Biraz utanırım|Feel shy|İltifatla cevaplarım|Respond with a compliment'''):
 c['questions'].setdefault(id,{}).update(format='choice',options=opts([(a,ae),(b,be),(d,de)]))
# One choice references the answerer's upbringing, not the other person's.
c['questions']['pr_derin_08']['options'][1]['label']=bi('Beni büyüten biri','Someone who raised me')
# Deep follow-ups are individually authored, shown only after reveal by existing RPC logic.
for id,tr,en in lines('''pr_para_07|Bu ölçüyü en son ne alırken kullandın?|What did you last buy using that comparison?
pr_para_08|Bir hediyenin masrafını önceden konuşmak sana nasıl gelir?|How does talking about gift cost ahead of time feel?
pr_para_11|Azaltmak istemediğin küçük keyif ne?|What small pleasure would you not want to cut?
pr_aile_06|Bu ayrıntıyı bilmek neyi kolaylaştırır?|What would knowing that detail make easier?
pr_aile_08|Kısa kalmak istediğini kim söylemekte daha rahat olur?|Who would feel more comfortable saying you want a short visit?
pr_aile_10|Bir öneri duymadan önce neyi anlatmak istersin?|What would you want to explain before hearing advice?
pr_evlilik_08|Bu konu başka hangi planını etkiler?|What other plan would this topic affect?
pr_kiskanclik_06|Cevap vermemeyi seçtiğin mesajlar nasıl oluyor?|What are messages you choose not to reply to like?
pr_kiskanclik_07|Anıyı saklamakla paylaşmak senin için nasıl farklı?|How does keeping a memory differ from sharing it for you?
pr_derin_08|Cesaret veren bir cümleyi hatırlıyor musun?|Do you remember an encouraging sentence?
pr_derin_09|O cümlenin rahatça kabul edilmesi sana nasıl gelir?|How would it feel if that sentence were readily accepted?
pr_iletisim_07|Yazmakla sesli anlatmak hangi konuda değişiyor?|What topics make writing differ from speaking for you?
pr_iletisim_08|Cümlene dönmene hangi işaret yardımcı olur?|What cue helps you return to your sentence?
pr_iletisim_10|O ortamda konuşmayı kolaylaştıran ne?|What makes talking easier in that setting?
pr_iletisim_11|Ne kadar ara vermek sana yeter?|How long a break would be enough for you?
wwyd_para_01|Daha uygun bir plan bulurken neyi korumak istersin?|What would you want to keep when finding a cheaper plan?
wwyd_para_02|Bu önceliği belirleyen deneyimin ne?|What experience shaped that priority?
wwyd_aile_06|Dinlenme ihtiyacını nasıl haber vermek istersin?|How would you like to explain your need for rest?
wwyd_aile_07|Bu soruya cevap verirken neyi açıklamak zorunda hissetmek istemezsin?|What would you not want to feel obliged to explain in that answer?
wwyd_kiskanclik_08|Asıl mesajın hangi kısmı senin için önemliydi?|What part of the original message mattered to you?
wwyd_iletisim_06|Yanlış anlaşılmaya hangi kelime yol açmış olabilir?|What word might have caused the misunderstanding?
wwyd_iletisim_07|Bir sonraki planda saati nasıl netleştirelim?|How should we make the time clear in the next plan?
wwyd_evlilik_02|Mevsim seçiminde en çok hangi ayrıntıya bakarsın?|What detail matters most in choosing a season?
wwyd_gelecek_02|O kurstan nasıl bir şey öğrenmek isterdin?|What would you want to learn from that course?
wwyd_gelecek_04|Yeni yerdeki günlük yolun kararını nasıl etkiler?|How would your everyday journey affect the decision?
wyr_para_01|Hangi konaklama ayrıntısı senin için gerçekten önemli?|What accommodation detail really matters to you?
wyr_aile_01|Ziyaret aralarında kendine nasıl zaman ayırırsın?|How do you make time for yourself between visits?
wyr_kiskanclik_01|Tanışınca en çok neyi öğrenmek istersin?|What would you most want to learn when meeting them?
wyr_evlilik_06|O günün yoğunluğunu azaltacak bir şey ne olabilir?|What could make that day less hectic?
wyr_gelecek_06|Bu denemenin sonunda neyi bilmek isterdin?|What would you like to know by the end of that trial?'''):
 c['questions'].setdefault(id,{})['follow_up']=bi(tr,en)
save_changes(c)
(ROOT/'tool/content/final_polish_changes.json').write_text(json.dumps(c,ensure_ascii=False,indent=2)+'\n')
print('Final polish',sum(len(v) for v in c.values()))
