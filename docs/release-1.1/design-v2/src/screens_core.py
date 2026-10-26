from lib import *

PAIR = f'{AV}scene_pinky.webp'

def figure_on_bar(img=PAIR, h=190, right=22):
    return f'<img class="onbar" src="{img}" style="height:{h}px;right:{right}px" alt="">'

# ------------------------------------------------------------------ Bugün
def bugun_invite():
    inner = (
        topbar('bell', dot=True, right='avpair') +
        '<div class="eyebrow" style="margin-top:6px">24 Ekim · Cumartesi</div>'
        '<div class="h2" style="margin-top:6px">İyi akşamlar, <i>Defne</i></div>'
        '<div style="position:relative;margin-top:84px">'
        + peek('both', 98, 5, -66, left=150) +
        '<div class="paper stitched" style="padding:28px 26px 22px;--r-l:24px;z-index:2">'
        '<div class="tape" style="--tape:var(--saffron);left:-16px;top:-6px;transform:rotate(-40deg);width:64px;height:22px"></div>'
        f'<div class="sticker" style="right:-12px;top:-28px;transform:rotate(9deg)">{obj("headphones","saffron",66)}</div>'
        '<div class="eyebrow" style="color:var(--ink-2)">Günün sorusu</div>'
        '<div class="h3" style="color:var(--ink);margin:12px 0 18px;font-size:29px;line-height:35px">Bizim bir şarkımız olsa <i>hangisi</i> olurdu?</div>'
        f'<div class="row" style="gap:10px;margin-bottom:20px">{avpair(26,"on-paper")}<span class="cap" style="color:var(--ink-2)">Cevaplarınız ikiniz de bitirince açılır</span></div>'
        '<div class="btn">Cevapla</div>'
        '<div style="text-align:center;margin-top:16px"><span class="link">Bu soruyu geç</span></div>'
        '</div></div>'
        '<div class="eyebrow" style="margin:28px 0 0">Sonra, isterseniz</div>'
        + row('Mini quiz', '2 dk · ikinizin cevapları', 'coral', obj_name='cards')
        + row('Bu mu, o mu?', '5 soru · birkaç dakika', 'lav', ic_name='puzzle')
    )
    return phone(inner, 'today')

def bugun_waiting():
    inner = (
        topbar('bell', right='avpair') +
        '<div class="eyebrow" style="margin-top:6px">24 Ekim · Cumartesi</div>'
        '<div class="h2" style="margin-top:6px">Cevabınız <i>kapalı zarfta</i></div>'
        '<div class="small muted" style="margin-top:10px;max-width:290px">Kerem de cevaplayınca ikiniz birlikte açarsınız. Acele yok.</div>'
        '<div style="position:relative;margin-top:96px">'
        + peek('selo', 104, 4, -70, left=34, alt=True) +
        '<div class="paper stitched" style="padding:26px 24px 24px;z-index:2">'
        '<div class="tape" style="--tape:var(--rose);right:30px;top:-12px;transform:rotate(4deg)"></div>'
        '<div class="eyebrow" style="color:var(--ink-2)">Günün sorusu</div>'
        '<div style="font:300 24px/30px var(--font-serif);color:var(--ink);margin:10px 0 18px">Bizim bir şarkımız olsa <i>hangisi</i> olurdu?</div>'
        f'<div class="row" style="gap:14px;padding:14px;border-radius:16px;background:rgba(58,15,34,.06)">{obj("letter","rose",54)}'
        '<div style="flex:1"><div style="font:600 14px/19px var(--font-sans);color:var(--ink)">Senin cevabın mühürlendi</div>'
        '<div class="cap" style="color:var(--ink-2);margin-top:2px">Yalnızca ikiniz açabilirsiniz</div></div></div>'
        '<div style="margin-top:18px;text-align:center"><span class="link">Bu arada Kerem\'in cevabını tahmin et</span></div>'
        '</div></div>'
    )
    return phone(inner, 'today') + figure_on_bar if False else phone(inner, 'today')

def bugun_partner_answered():
    inner = (
        topbar('bell', dot=True, right='avpair') +
        '<div class="eyebrow" style="margin-top:6px">24 Ekim · Cumartesi</div>'
        '<div class="h2" style="margin-top:6px"><i>Kerem</i> cevapladı</div>'
        '<div class="small muted" style="margin-top:10px">Sıra sende. İstediğin zaman.</div>'
        '<div style="position:relative;margin-top:88px">'
        + peek('hilo', 104, 4, -72, left=40) +
        '<div class="paper stitched" style="padding:28px 26px 22px;z-index:2">'
        '<div class="tape" style="--tape:var(--cini);right:34px;top:-12px;transform:rotate(5deg)"></div>'
        f'<div class="sticker" style="right:-14px;top:36px;transform:rotate(8deg)">{obj("letter","cini",78)}</div>'
        '<div class="eyebrow" style="color:var(--ink-2)">Günün sorusu</div>'
        '<div style="font:300 29px/35px var(--font-serif);color:var(--ink);margin:12px 0 20px;max-width:270px">Bizim bir şarkımız olsa <i>hangisi</i> olurdu?</div>'
        '<div class="btn">Cevapla</div>'
        '<div style="text-align:center;margin-top:16px"><span class="link">Bu soruyu geç</span></div></div></div>'
    )
    return phone(inner, 'today')

def bugun_done():
    chips = ''.join(f'<span class="chip p" style="margin:0 6px 8px 0">{t}</span>' for t in ['Neden bunu seçtin?', 'Bunu bilmiyordum', 'Bu bana bir şey hatırlattı'])
    inner = (
        topbar('bell', right='avpair') +
        '<div class="eyebrow" style="margin-top:6px">24 Ekim · Cumartesi</div>'
        '<div class="h2" style="margin-top:6px">Bugünün <i>sohbeti</i></div>'
        '<div class="small muted" style="margin-top:10px;max-width:300px">Üçünü de bitirdiniz. Asıl güzel kısım, cevaplarınız üzerine konuşmak.</div>'
        '<div class="paper stitched" style="margin-top:22px;padding:22px 22px 14px">'
        '<div class="tape" style="--tape:var(--saffron);left:26px;top:-12px"></div>'
        '<div class="eyebrow" style="color:var(--ink-2)">Konuşmaya bir yerden başlayın</div>'
        f'<div style="font:300 23px/29px var(--font-serif);color:var(--ink);margin:10px 0 14px">Bizim bir şarkımız olsa <i>hangisi</i> olurdu?</div>{chips}</div>'
        '<div class="eyebrow" style="margin:22px 0 0">Bugün tamamladıklarınız</div>'
        '<div style="padding-right:104px">'
        + row('Günün sorusu', 'İkiniz de cevapladınız', 'saffron', ic_name='today', done=True)
        + row('Mini quiz', 'Sonuçlar açık', 'coral', obj_name='cards', done=True)
        + row('Bu Ay Biz hazır', '6 dk · ayrı ayrı', 'nar', ic_name='stamp', trail='chev_r')
        + '</div>'
        + figure_on_bar(f'{AV}scene_walk.webp', 190, 10)
    )
    return phone(inner, 'today')


def _hd(left='back', title=None, right='more'):
    mid = f'<div class="eyebrow" style="color:var(--ivory-2)">{title}</div>' if title else ''
    r = f'<div class="iconbtn">{ic(right,22,"var(--ivory)")}</div>' if right else '<div style="width:44px"></div>'
    return f'<div class="topbar"><div class="iconbtn">{ic(left,22,"var(--ivory)")}</div>{mid}{r}</div>'

# ------------------------------------------------------------------ answer + reveal
def answer_compose():
    inner = (
        _hd('back', 'Günün sorusu', 'more') +
        '<div style="position:relative;margin-top:40px">' + peek('hilo', 96, 4, -64, left=224) +
        '<div class="h3" style="font-size:28px;line-height:34px;margin-bottom:20px;position:relative;z-index:3;max-width:280px">Bizim bir şarkımız olsa <i>hangisi</i> olurdu?</div></div>'
        '<div style="position:relative;margin-top:26px">'
        '<div class="paper stitched ruled" style="padding:22px 24px;height:268px;z-index:2">'
        '<div style="font:300 22px/34px var(--font-serif);color:var(--ink)">Hep aynı yere gidip aynı şarkıyı açıyoruz sanki. İkimizin de ezbere bildiği o şarkı<span class="caret"></span></div></div></div>'
        '<div class="hint" style="margin-top:14px">Birkaç cümle yeter; istersen sadece şarkının adı.</div>'
        '<div style="margin-top:24px" class="btn on-canvas">Gönder</div>'
        '<div style="text-align:center;margin-top:16px"><span class="link on-canvas-link" style="color:var(--ivory-2)">Sonra devam ederim</span></div>'
    )
    return phone(inner, None)

def reveal():
    react = ''.join(f'<div class="iconbtn" style="width:48px;height:48px">{ic(n,24,c)}</div>' for n,c in [('heart','var(--nar)'),('hand','var(--saffron)'),('bulb','var(--cini)'),('talk','var(--rose)')])
    chips = ''.join(f'<span class="chip" style="margin:0 6px 8px 0">{t}</span>' for t in ['Neden bunu seçtin?', 'Bunu bilmiyordum', 'Bana bir şey hatırlattı'])
    inner = (
        _hd('back', 'Cevaplar açıldı', 'bookmark') +
        '<div style="font:300 22px/28px var(--font-serif);margin:6px 0 22px;color:var(--ivory)">Bizim bir şarkımız olsa <i>hangisi</i> olurdu?</div>'
        '<div style="position:relative;height:292px">'
        '<div class="paper stitched" style="position:absolute;left:0;top:0;width:262px;padding:18px 18px 16px;transform:rotate(-2deg)">'
        '<div class="tape" style="--tape:var(--rose);left:20px;top:-11px;transform:rotate(-4deg);width:64px"></div>'
        f'<div class="row" style="gap:8px;margin-bottom:10px">{av("hilo",28,"")}<span style="font:600 13px var(--font-sans);color:var(--ink)">Defne</span></div>'
        '<div style="font:300 19px/26px var(--font-serif);color:var(--ink)">Hep aynı yere gidip aynı şarkıyı açıyoruz sanki. İkimizin de ezbere bildiği o şarkı.</div></div>'
        '<div class="paper stitched" style="position:absolute;right:0;top:124px;width:262px;padding:18px 18px 16px;transform:rotate(1.6deg)">'
        '<div class="tape" style="--tape:var(--cini);right:22px;top:-11px;transform:rotate(5deg);width:64px"></div>'
        f'<div class="row" style="gap:8px;margin-bottom:10px">{av("selo",28,"")}<span style="font:600 13px var(--font-sans);color:var(--ink)">Kerem</span></div>'
        '<div style="font:300 19px/26px var(--font-serif);color:var(--ink)">Arabada yüksek sesle söylediğimiz o eski şarkı. Sözlerini yanlış bilsek de.</div></div></div>'
        f'<div class="row" style="justify-content:center;gap:14px;margin:8px 0 18px">{react}</div>'
        f'<div style="text-align:center">{chips}</div>'
        '<div class="felt" style="margin-top:10px;display:flex;align-items:center;padding:6px 6px 6px 18px;border-radius:26px;height:52px">'
        '<span class="small muted" style="flex:1">Bir şey yaz…</span>'
        f'<div class="tile" style="width:40px;height:40px;border-radius:50%;--hue-f:var(--rose)">{ic("send",20,"var(--ink)")}</div></div>'
    )
    return phone(inner, None)

# ------------------------------------------------------------------ Keşfet
def _stars(n=1, hue='saffron', size=13):
    out = ''
    for i in range(5):
        out += ic('star', size, hv(hue), blob=(i < n), blob_color=hv(hue), blob_opacity=.95) if i < n else ic('star', size, 'rgba(255,239,228,.35)')
    return f'<span class="stars">{out}</span>'

MEDAL_OF = {'Günlük': 'gunluk', 'Anılar': 'anilar', 'Takdir': 'takdir_minnet', 'Para': 'para', 'Aile': 'aile', 'Onarım': 'onarim_baglanma', 'Gelecek': 'gelecek'}

def _topic_tile(name, obj_name, hue, stars=1, shape='rr', w=104):
    ink, pap, felt = HUE[hue]
    rad = {'rr': '22px', 'arch': '999px 999px 22px 22px', 'tab': '22px 22px 22px 8px', 'pill': '40px'}[shape]
    return (f'<div style="width:{w}px;flex:none"><div style="height:112px;border-radius:{rad};background:{pap};position:relative;display:grid;place-items:center;'
            f'box-shadow:inset 0 1px 0 #fff,0 2px 0 rgba(20,2,10,.28),0 12px 16px -10px rgba(10,0,5,.6)">{medal(MEDAL_OF.get(name,""), 84, obj_name, hue)}</div>'
            f'<div style="font:300 17px/20px var(--font-serif);margin:10px 2px 4px">{name}</div>{_stars(stars,hue,11)}</div>')

def kesfet_top():
    durs = ''.join(f'<span class="chip{" on" if t=="10 dk" else ""}" style="--hue:var(--cini);height:34px;padding:0 14px">{t}</span>' for t in ['2 dk', '10 dk', '30 dk', 'Bir akşam'])
    inner = (
        '<div class="spread" style="height:44px;margin-bottom:10px"><div class="h1" style="font-size:38px">Keşfet</div>'
        f'<div class="iconbtn">{ic("search",22,"var(--ivory)")}</div></div>'
        '<div class="small muted" style="margin:2px 0 12px">Bu akşam ne kadar vaktiniz var?</div>'
        f'<div class="pillrow" style="flex-wrap:nowrap;overflow:hidden">{durs}</div>'
        '<div class="eyebrow" style="margin:28px 0 12px">Sıradaki adım</div>'
        '<div class="paper stitched" style="padding:0;overflow:visible"><div style="display:flex;gap:0">'
        '<div class="stage arch" style="--wall:var(--cini-f);--floor:rgba(0,0,0,.2);width:128px;height:200px;margin:18px 0 18px 18px;border-radius:999px 999px 18px 18px;flex:none">'
        f'<img class="pair" src="{PAIR}" style="height:92%;bottom:4%" alt=""></div>'
        '<div style="padding:22px 20px 20px 18px;flex:1;min-width:0">'
        f'<div style="font:300 25px/29px var(--font-serif);color:var(--ink)">Aileler &amp; Kayınlar</div>'
        f'<div class="row" style="gap:8px;margin:10px 0 8px">{_stars(1,"saffron",14)}<span class="cap" style="color:var(--ink-2)">Merak</span></div>'
        '<div class="small" style="color:var(--ink-2)">Birbirinizi bu konuda tanımak için 5 soru kaldı.</div>'
        '<div class="btn sm" style="margin-top:16px;width:100%">Hemen oyna</div></div></div>'
        '<div class="row" style="justify-content:space-between;padding:0 22px 16px">'
        f'<span class="link" style="display:inline-flex;gap:6px;align-items:center">{ic("info",16,"var(--ink-2)")} Neden bu?</span><span class="link">Daha az göster</span></div></div>'
        '<div class="sec-h"><span class="t">Konular</span><span class="m">Tümü</span></div>'
        '<div class="hscroll">'
        + _topic_tile('Günlük', 'mug', 'saffron', 1, 'arch')
        + _topic_tile('Anılar', 'camera', 'kraft', 2, 'rr')
        + _topic_tile('Takdir', 'letter', 'rose', 1, 'tab')
        + _topic_tile('Para', 'piggy', 'sage', 0, 'pill')
        + '</div>'
    )
    return phone(inner, 'explore')

def kesfet_scroll():
    grid = (_topic_tile('Günlük', 'mug', 'saffron', 1, 'arch', 100) + _topic_tile('Anılar', 'camera', 'kraft', 2, 'rr', 100) + _topic_tile('Takdir', 'letter', 'rose', 1, 'tab', 100))
    grid2 = (_topic_tile('Aile', 'tree', 'cini', 0, 'rr', 100) + _topic_tile('Onarım', 'mend', 'nar', 0, 'pill', 100) + _topic_tile('Gelecek', 'ring', 'lav', 0, 'arch', 100))
    inner = (
        '<div class="spread" style="height:44px;margin-bottom:4px"><div class="h1" style="font-size:38px">Konular</div>'
        f'<div class="iconbtn">{ic("filter",22,"var(--ivory)")}</div></div>'
        '<div class="small muted" style="margin-bottom:18px">Yıldızlar, bu konuda birlikte ne kadar yol aldığınızı gösterir; bir not değildir.</div>'
        f'<div style="display:flex;gap:14px;margin-bottom:22px">{grid}</div>'
        f'<div style="display:flex;gap:14px;margin-bottom:26px">{grid2}</div>'
        '<div class="sec-h" style="margin-top:6px"><span class="t">Kısa bir şey</span><span class="m">Beş soru, birkaç dakika</span></div>'
        + row('Ne kadar benziyoruz?', 'Eşleşme · 5 soru · 3 dk', 'coral', obj_name='cards')
        + row('Hangimiz daha…?', 'Hangimiz · 5 soru · 2 dk', 'lav', ic_name='puzzle')
        + row('Bu mu, o mu?', 'Eşleşme · 5 soru · 3 dk', 'sage', obj_name='flags')
    )
    return phone(inner, 'explore')

def kesfet_dates():
    def card(t, m, obj_name, hue, w=170):
        ink, pap, felt = HUE[hue]
        return (f'<div style="width:{w}px;flex:none"><div style="height:130px;border-radius:22px;background:{pap};display:grid;place-items:center;box-shadow:inset 0 1px 0 #fff,0 2px 0 rgba(20,2,10,.28),0 12px 16px -10px rgba(10,0,5,.6)">{obj(obj_name,hue,84)}</div>'
                f'<div style="font:300 18px/22px var(--font-serif);margin:10px 2px 3px">{t}</div><div class="cap" style="color:var(--ivory-3)">{m}</div></div>')
    inner = (
        '<div class="spread" style="height:44px;margin-bottom:4px"><div class="h1" style="font-size:38px">Birlikte</div></div>'
        '<div class="small muted" style="margin-bottom:6px">Yolculuklar: acele etmeden, adım adım.</div>'
        '<div class="sec-h" style="margin-top:14px"><span class="t">Yolculuklar</span><span class="m">Tümü</span></div>'
        '<div class="hscroll">'
        '<div class="paper stitched" style="width:230px;flex:none;padding:18px"><div class="eyebrow" style="color:var(--ink-2)">Teşekkür</div>'
        f'<div style="font:300 21px/26px var(--font-serif);color:var(--ink);margin:8px 0 12px">Üç güzel şey</div><div class="row" style="gap:10px"><span class="chip p">{ic("clock",15,"var(--ink-2)")} 5 dk</span><span class="chip p">4 adım</span></div>'
        f'<div class="sticker" style="right:-6px;top:-18px">{obj("sprout","sage",62)}</div></div>'
        '<div class="paper stitched" style="width:230px;flex:none;padding:18px"><div class="eyebrow" style="color:var(--ink-2)">Ritüel</div>'
        f'<div style="font:300 21px/26px var(--font-serif);color:var(--ink);margin:8px 0 12px">Günün sonunda beş dakika</div><div class="row" style="gap:10px"><span class="chip p">7 dk</span><span class="chip p">4 adım</span></div></div></div>'
        '<div class="sec-h"><span class="t">Buluşma fikirleri</span><span class="m">Tümü</span></div>'
        '<div class="hscroll">' + card('Uzun bir kahvaltı', 'Bir sabah', 'mug', 'saffron') + card('Gün batımı yürüyüşü', 'Bir akşam', 'sunset', 'cini') + card('Evde sinema', '2 saat', 'clapper', 'nar') + '</div>'
        '<div class="row" style="gap:14px;margin-top:28px;padding:14px;border-radius:18px;background:rgba(255,239,228,.06)">'
        f'{tile(None,"kraft",50,obj_name="envelope" if False else "letter",ico=False)}'
        '<div style="flex:1"><div style="font:600 15px var(--font-sans)">Zaman kapsülü</div><div class="cap" style="color:var(--ivory-3);margin-top:2px">Geleceğinize bir mektup</div></div>'
        f'{ic("chev_r",20,"var(--ivory-3)")}</div>'
    )
    return phone(inner, 'explore')
