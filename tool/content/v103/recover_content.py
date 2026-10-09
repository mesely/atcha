"""Forward editorial recovery. Stable IDs and activity snapshots are preserved.
Never rebuild the earlier candidate migrations: only the new forward file + seed.
"""
import json
import re
import subprocess
from pathlib import Path
ROOT = Path(__file__).resolve().parents[3]
SOURCE = Path(__file__).with_name('focused_packs.json')
REWRITES = {
'onarim_baglanma_02': ('Sesimiz yükselmeye başlayınca ne dersem biraz sakinleşirsin?', 'When our voices start rising, what could I say that would help you calm down a little?'),
'onarim_baglanma_03': ('Konuşmaya biraz ara vermem gerekse, bunu sana nasıl söyleyeyim?', 'How would you like me to tell you I need a short break from a conversation?'),
'onarim_baglanma_04': ('Son zamanlarda yanlış anladığımız bir mesajı düşün. Aslında ne demek istemiştin?', 'Think of a recent message we misunderstood. What did you actually mean?'),
'onarim_baglanma_05': ('Tartıştıktan sonra yeniden konuşurken önce neyi anlatmak istersin?', 'What would you want to explain first when we talk again after an argument?'),
'onarim_baglanma_06': ('Özür dilediğimde ne yaparsam seni gerçekten anladığımı hissedersin?', 'When I apologize, what could I do that makes you feel I really understood you?'),
'onarim_baglanma_08': ('Zor bir konuyu yüz yüze mi, yürürken mi, telefonda mı daha rahat konuşursun?', 'Is it easier for you to discuss a difficult topic face to face, on a walk or on the phone?'),
'onarim_baglanma_09': ('Seni yanlış anladığımda, hangi ayrıntıyı tekrar sormamı istersin?', 'When I misunderstand you, which detail would you like me to ask about again?'),
'onarim_baglanma_10': ('Bir tartışmadan sonra, aklında kalan şeyi hemen mi konuşursun, biraz sonra mı?', 'After an argument, do you talk about what is still on your mind right away or a little later?'),
'onarim_baglanma_11': ('Konuşmaya ara verdiğimizde, ne zaman devam edeceğimizi nasıl kararlaştıralım?', 'How should we agree when to return to a conversation after a break?'),
'onarim_baglanma_12': ('Aramız biraz gerginken bir çay koymam mı, mesaj atmam mı, yanında oturmam mı iyi gelir? Başka bir şey de olabilir.', 'When things feel tense between us, would making tea, sending a message or sitting beside you help? It can be something else too.'),
'takdir_minnet_02': ('Son günlerde yaptığın ama fark etmediğimi düşündüğün bir şey var mı?', 'Is there something you did recently that you think I did not notice?'),
'takdir_minnet_04': ('Bir kahve, bir mesaj, biraz zaman… Senin için yaptığım küçük bir şey en son ne zaman hoşuna gitti?', 'A coffee, a message, a little time… When did something small I did for you last make you happy?'),
'takdir_minnet_05': ('Sadece “sağ ol” demek yerine hangi ayrıntıyı duymak hoşuna gider?', 'Which detail would you enjoy hearing instead of just “thanks”?'),
'takdir_minnet_06': ('Birlikte hallettiğimiz son küçük iş neydi? O işte benim yaptığım neyi beğendin?', 'What was the last small task we handled together? What did you like about my part in it?'),
'takdir_minnet_09': ('Çay demlemek, akşam mesajı, hafta sonu planı… Hangi küçük alışkanlığım hoşuna gidiyor?', 'Brewing tea, an evening text, weekend plans… Which small habit of mine do you like?'),
'takdir_minnet_10': ('Yoğun bir iş ya da okul gününde yaptığım hangi şey sana iyi gelmişti?', 'What did I do that helped you on a busy work or school day?'),
'takdir_minnet_11': ('Bu hafta uğraştığın hangi şeyi sana sormamı isterdin?', 'What have you been working on this week that you would like me to ask about?'),
'takdir_minnet_12': ('Son günlerde beraber yaptığımız hangi sıradan şey için “iyi ki” diyorsun?', 'Which ordinary thing we did together lately makes you think “I am glad we did that”?'),
'iyi_haber_02': ('Sana güzel bir haber verdiğimde ilk tepkin genelde ne olur?', 'What is usually your first reaction when I share good news?'),
'iyi_haber_04': ('Güzel bir haberini anlatırken hangi kısmını tekrar tekrar anlatmak istersin?', 'Which part of a good-news story would you love to tell again?'),
'iyi_haber_05': ('İşlerin rast gittiği bir günü nasıl kutlayalım: kahve, yürüyüş ya da sevdiğin bir yemek?', 'How should we celebrate a day that went well: coffee, a walk or a meal you love?'),
'iyi_haber_06': ('İşte ya da okulda iyi geçen bir gününü anlatırken sana ne sormamı istersin?', 'What would you like me to ask when you tell me about a good day at work or school?'),
'iyi_haber_09': ('Beklediğin güzel haber gelince bana ilk hangi ayrıntıyı anlatırsın?', 'When good news you have been waiting for arrives, which detail would you tell me first?'),
'iyi_haber_11': ('Güzel bir haber aldığında hemen mesaj mı atarsın, arar mısın, yoksa yüz yüze anlatmayı mı beklersin?', 'When you get good news, do you text right away, call, or wait to tell me in person?'),
'iyi_haber_12': ('Güzel bir haberine sevindiğimi en çok nasıl anlarsın?', 'How can you best tell that I am happy about your good news?'),
}
def literal(v):
    return "'" + json.dumps(v, ensure_ascii=False).replace("'", "''") + "'::jsonb"
def main():
    original = json.loads(subprocess.check_output(['git','show','02fe9cd:tool/content/v103/focused_packs.json'], cwd=ROOT))
    current = json.loads(SOURCE.read_text())
    decisions=[]
    for q in current['questions']:
        before = next(x for x in original['questions'] if x['id']==q['id'])
        key=q['id'].removeprefix('v103_')
        if key in REWRITES:
            tr,en=REWRITES[key]; q['prompt']={'tr':tr,'en':en}
        decisions.append({'id':q['id'],'classification':'B — REWRITE' if key in REWRITES else 'A — KEEP','reason':'Concrete everyday language; removes abstract therapy phrasing' if key in REWRITES else 'Specific, answerable and natural','before':before['prompt']['tr'],'after':q['prompt']['tr']})
    guide_edits={
      'g_v103_tesekkur':{'title':{'tr':'Teşekkür etmek istedim','en':'I wanted to say thank you'},'subtitle':{'tr':'Son günlerden küçük bir iyiliği hatırlayın ve neden sevindiğinizi birbirinize söyleyin.','en':'Recall a small kindness from recent days and tell each other why it mattered.'}},
      'g_v103_iyi_haber':{'title':{'tr':'Bugünün güzel haberi','en':'Today’s good news'},'subtitle':{'tr':'Biriniz sevindiği bir şeyi anlatsın; diğeri merak ettiği ayrıntıyı sorsun.','en':'One shares something that made them happy; the other asks about a detail.'}},
    }
    lines=['-- Forward 1.0.3 editorial recovery. No deletion, reseed or historical snapshot change.','begin;']
    seed=(ROOT/'supabase/seed.sql').read_text()
    for q in current['questions']:
        if q['id'].removeprefix('v103_') not in REWRITES: continue
        old=next(x for x in original['questions'] if x['id']==q['id'])
        # The source seed inserts each stable ID exactly once. Only its prompt changes.
        pat=re.compile(r"(\('"+re.escape(q['id'])+r"',\s*'(?:[^']|'')*',\s*(?:null|'(?:[^']|'')*'),\s*'(?:[^']|'')*',\s*)'(?:[^']|'')*'::jsonb")
        seed,n=pat.subn(lambda m:m[1]+literal(q['prompt']),seed); assert n==1,q['id']
        lines.append(f"update public.questions set prompt={literal(q['prompt'])} where id='{q['id']}';")
    for g in current['guides']:
        old=next(x for x in original['guides'] if x['id']==g['id'])
        edits=guide_edits.get(g['id'],{})
        if edits:
            pat=re.compile(r"(\('"+re.escape(g['id'])+r"',\s*'(?:[^']|'')*',\s*'(?:[^']|'')*',\s*)'(?:[^']|'')*'::jsonb,\s*'(?:[^']|'')*'::jsonb")
            seed,n=pat.subn(lambda m:m[1]+literal(edits['title'])+', '+literal(edits['subtitle']),seed); assert n==1,g['id']
            g.update(edits)
            lines.append(f"update public.guides set title={literal(g['title'])},subtitle={literal(g['subtitle'])} where id='{g['id']}';")
        decisions.append({'id':g['id'],'classification':'B — REWRITE' if edits else 'A — KEEP','reason':'Natural exercise identity; existing safe, concrete steps preserved' if edits else 'Concrete, voluntary exercise with listening/safety limits','before':old['title']['tr'],'after':g['title']['tr']})
    lines.append('commit;')
    SOURCE.write_text(json.dumps(current,ensure_ascii=False,indent=2)+'\n')
    (ROOT/'supabase/seed.sql').write_text(seed)
    (ROOT/'supabase/migrations/20261010001500_editorial_recovery.sql').write_text('\n'.join(lines)+'\n')
    (Path(__file__).parent/'recovery_decisions.json').write_text(json.dumps(decisions,ensure_ascii=False,indent=2)+'\n')
    print(f'Audited {len(decisions)} recent items: {sum(d["classification"].startswith("A") for d in decisions)} KEEP, {sum(d["classification"].startswith("B") for d in decisions)} REWRITE; 0 retire/merge/delete.')
if __name__=='__main__':main()
