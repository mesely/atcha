from edit import *
x=read(SEED.read_text());qs={r['id']:r for r in x['questions']};gs={r['id']:r for r in x['guides']};c={'questions':{},'guides':{}}
def q(id,tr,en,**kw):c['questions'][id]={'prompt':bi(tr,en),**kw}
q('pr_anilar_08','İlk konuşmalarımız sırasında genelde neredeydin?','Where were you usually during our early conversations?')
q('pr_evlilik_07','Bir kutlama sofrasında hangi tür yemek mutlaka olsun istersin?','What kind of food would you definitely want at a celebration meal?')
q('pr_birlikte_yasam_01','Evde tek başınayken hangisi sana iyi gelir?','Which feels good when you are home alone?')
q('gs_iletisim_04','Bir derdini anlatırken genelde nasıl başlarsın?','How do you usually start sharing a concern?')
q('gs_uzak_mesafe_03','Aramada yanında en çok hangi içecek olur?','What drink do you most often have on a call?')
q('pr_eglenceli_12','Küçükken ciddiye aldığın komik kural neyle ilgiliydi?','What was a funny rule you took seriously as a child about?',follow_up=bi('O kural neydi?','What was the rule?'))
q('gs_flortoz_03','Son aldığın iltifat ne hakkındaydı?','What was your last compliment about?',options=opts([('Tarzım','My style'),('Yaptığım bir iş','Something I did'),('Bir davranışım','A way I behaved')]))
q('wwyd_birlikte_yasam_05','Birlikte yaşadığınızı düşün. Küçük bir eşya kayboldu; ikiniz de farklı yere koyduğunuzu hatırlıyorsunuz. Ne yaparsın?','Imagine living together. A small item is missing, and you remember putting it in different places. What do you do?')
q('wwyd_gelecek_02','Bir kurs ikinizin de ilgisini çekiyor ama size uygun ders saatleri farklı. Ne yaparsın?','A course interests both of you, but different class times suit you. What do you do?')
o=qs['wwyd_para_05']['options'];o[1]['label']=bi('Daha ucuz bir teslimat seçerim','Choose a cheaper delivery option');c['questions']['wwyd_para_05']={'options':o}
q('d_221','Beni tanımaya başlarken seni şaşırtan bir özelliğim neydi?','What trait of mine surprised you when you were getting to know me?')
q('d_230','Benden gelen kısa bir mesajın gününü değiştirdiği bir anı hatırlıyor musun?','Do you remember a short message from me that changed your day?')
o=qs['wyr_uzak_mesafe_04']['options'];o[1]['label']=bi('Pişirince aramada birlikte yemek','Eat together on a call once it is ready');c['questions']['wyr_uzak_mesafe_04']={'options':o}
o=qs['wwyd_birlikte_yasam_04']['options'];o[1]['label']=bi('Bir toplantının saatini değiştirmeyi sorarım','Ask about shifting one meeting');c['questions']['wwyd_birlikte_yasam_04']={'options':o}
s=gs['g_aile_daveti']['steps'];s[3]['body']=bi('Görüşmek istiyorsanız bir ziyaret planı kurun. Kabul, kısa ziyaret ya da başka gün seçeneklerinden ikinize uyanı seçip cevap cümlenizi yazın.','If you want to meet, plan a visit. Choose accepting, a short visit or another day and write your reply.');c['guides']['g_aile_daveti']={'steps':s}
save_changes(c)
(ROOT/'tool/content/critic_second_changes.json').write_text(json.dumps(c,ensure_ascii=False,indent=2)+'\n')
