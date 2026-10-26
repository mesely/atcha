from lib import *
from screens_core import _hd, _stars, _topic_tile, PAIR, figure_on_bar


def _mini(n=2, size=24, on_paper=False):
    who = ['hilo', 'selo']
    return f'<span class="av-pair{" on-paper" if on_paper else ""}">' + ''.join(av(who[i], size) for i in range(n)) + '</span>'


# ------------------------------------------------------------------ Konu sayfası
def konu_page():
    stg = ''.join(f'<div class="col" style="display:flex;flex-direction:column;align-items:center;gap:6px;flex:1">{ic("star",22,hv("saffron") if i == 0 else "rgba(255,239,228,.3)",blob=(i == 0),blob_color=hv("saffron"),blob_opacity=.95)}'
                  f'<span class="cap" style="color:{"var(--ivory)" if i == 0 else "var(--ivory-3)"}">{t}</span></div>'
                  for i, t in enumerate(['Merak', 'Aşinalık', 'Anlayış', 'Güven', 'Derinlik']))
    games = (
        row('Ne kadar benziyoruz?', 'Eşleşme · 5 soru · 3 dk', 'coral', obj_name='cards', sub=None)
        + row('Hangimiz daha…?', 'Hangimiz · 5 soru · 2 dk', 'lav', ic_name='puzzle')
        + row('Kayınvalide sofrası', 'Sohbet kartı · 1 soru', 'kraft', obj_name='mug')
    )
    inner = (
        _hd('back', None, 'more') +
        '<div class="stage arch" style="--wall:var(--cini-f);--floor:rgba(0,0,0,.22);height:230px;margin:2px 52px 0">'
        f'{scene("kitchen", 196, style="position:absolute;left:50%;bottom:6%;transform:translateX(-50%);z-index:2")}</div>'
        '<div style="text-align:center;margin-top:18px"><div class="eyebrow" style="color:var(--cini)">Konu</div>'
        '<div class="h2" style="margin-top:6px">Aileler <i>&amp;</i> Kayınlar</div>'
        '<div class="small muted" style="margin:8px auto 0;max-width:300px">Birbirinizin ailesine nasıl baktığınızı, acele etmeden keşfedin.</div></div>'
        '<div class="felt flat" style="margin-top:22px;padding:14px 8px 12px;border-radius:20px"><div class="row" style="align-items:flex-start">' + stg + '</div>'
        '<div class="cap" style="text-align:center;margin-top:10px;color:var(--ivory-2)">Birlikte ne kadar yol aldığınızı gösterir; bir not değildir.</div></div>'
        '<div class="sec-h" style="margin-top:20px"><span class="t">Oyunlar</span><span class="m">3</span></div>' + games
    )
    return phone(inner, 'explore')


# ------------------------------------------------------------------ Oyun sonucu
def oyun_sonuc():
    def slip(q, a, b, same):
        mark = ic('check', 18, hv('sage')) if same else ic('wave', 18, hv('saffron'))
        return (f'<div class="row" style="padding:11px 0;border-bottom:1.6px dashed rgba(58,15,34,.14);gap:10px">'
                f'<div style="flex:1;min-width:0"><div style="font:500 13.5px/18px var(--font-sans);color:var(--ink)">{q}</div>'
                f'<div class="row" style="gap:6px;margin-top:6px">{av("hilo",20,"")}<span class="cap" style="color:var(--ink-2)">{a}</span>'
                f'{av("selo",20,"")}<span class="cap" style="color:var(--ink-2)">{b}</span></div></div>{mark}</div>')
    inner = (
        _hd('close', 'Ne kadar benziyoruz?', 'share') +
        '<div style="text-align:center;position:relative;margin-top:2px">'
        f'{scene("cheers", 152, style="margin:0 auto")}'
        '<div class="h2" style="margin-top:10px">Beş sorunun <i>dördünde</i><br>aynı yerdeydiniz</div>'
        '<div class="small muted" style="margin:8px auto 0;max-width:290px">Bu bir uyum puanı değil; sadece bugün nerede buluştuğunuzun fotoğrafı.</div></div>'
        '<div class="paper stitched" style="margin-top:22px;padding:8px 22px 8px">'
        '<div class="tape" style="--tape:var(--coral);left:30px;top:-12px"></div>'
        + slip('Tatilde sabah mı akşam mı?', 'Sabah', 'Sabah', True)
        + slip('Hafta sonu evde mi dışarıda mı?', 'Dışarıda', 'Evde', False)
        + slip('Tatlı mı tuzlu mu?', 'Tatlı', 'Tatlı', True)
        + '</div>'
        '<div class="btn on-canvas" style="margin-top:22px">Ayrıldığınız soruyu konuşun</div>'
        '<div style="text-align:center;margin-top:14px"><span class="link on-canvas-link">Sonra</span></div>'
    )
    return phone(inner, None)


# ------------------------------------------------------------------ Konuş
def _thread(title, last, hue, unread=False, obj_name='mug', time='21:08', mk=''):
    ink, pap, felt = HUE[hue]
    dot = f'<i style="width:9px;height:9px;border-radius:50%;background:{ink};display:block"></i>' if unread else ''
    return (f'<div class="row" style="padding:13px 0;border-bottom:1.6px dashed rgba(255,239,228,.12);gap:13px">'
            f'{medal(mk,50,None,hue) or tile(None,hue,50,obj_name=obj_name,ico=False)}'
            f'<div style="flex:1;min-width:0"><div style="font:600 15px/20px var(--font-sans)">{title}</div>'
            f'<div class="small muted" style="white-space:nowrap;overflow:hidden;text-overflow:ellipsis;margin-top:1px">{last}</div></div>'
            f'<div style="display:flex;flex-direction:column;align-items:flex-end;gap:8px"><span class="cap" style="color:var(--ivory-3)">{time}</span>{dot or _mini(2,18)}</div></div>')


def konus_inbox():
    inner = (
        '<div class="spread" style="height:44px;margin-bottom:6px"><div class="h1" style="font-size:38px">Konuş</div>'
        f'<div class="iconbtn">{ic("edit",22,"var(--ivory)")}</div></div>'
        '<div class="small muted" style="margin-bottom:16px">Cevaplarınızın üzerine, kendi hızınızda.</div>'
        '<div class="paper stitched" style="padding:16px 18px 16px;margin:46px 0 6px">'
        f'{scene("whisper", 96, style="position:absolute;right:10px;top:-56px;z-index:3")}'
        '<div class="tape" style="--tape:var(--rose);left:22px;top:-12px"></div>'
        '<div class="eyebrow" style="color:var(--ink-2)">Bu akşam</div>'
        '<div style="font:300 22px/27px var(--font-serif);color:var(--ink);margin:6px 0 4px;max-width:210px">Saat <i>21.00</i>’da birlikte oturalım mı?</div>'
        '<div class="cap" style="color:var(--ink-2)">Kerem de bu saati seçti</div></div>'
        + _thread('Bizim şarkımız', 'Kerem: Sözlerini yanlış bilsek de 😄', 'rose', True, 'headphones', mk='eglenceli')
        + _thread('Aileler & Kayınlar', 'Sen: Annenle ilk buluşmamızı hatırlıyor musun?', 'cini', False, 'tree', 'Dün', mk='kayin_aile')
        + _thread('Üç güzel şey', 'Kerem: Bugün senin için…', 'sage', False, 'sprout', 'Paz', mk='takdir_minnet')
        + '<div style="height:12px"></div>'
    )
    return phone(inner, 'talk')


def konus_thread():
    inner = (
        _hd('back', None, 'more').replace('<div class="topbar">', '<div class="topbar" style="margin-bottom:10px">', 1)
        + f'<div style="text-align:center;margin-top:-52px;margin-bottom:12px">{_mini(2,36)}<div class="eyebrow" style="margin-top:8px">Bizim şarkımız</div></div>'
        '<div style="display:flex;flex-direction:column;gap:10px;margin-top:12px">'
        '<div class="cap muted" style="text-align:center">Bugün 20:41</div>'
        '<div class="bub you">Arabada yüksek sesle söylediğimiz o eski şarkı. Sözlerini yanlış bilsek de.</div>'
        '<div class="bub me">Evet! İkimiz de refrene gelince aynı anda bağırıyoruz 😂</div>'
        '<div class="bub you">O şarkıyı bu hafta sonu yine açalım mı?</div>'
        '<div class="row" style="gap:8px;margin:2px 0 0 4px">'
        + ''.join(f'<span class="chip" style="height:28px">{ic(n,14,c)}</span>' for n, c in [('heart', 'var(--nar)'), ('smile', 'var(--saffron)')])
        + '</div></div>'
        '<div style="position:absolute;left:24px;right:24px;bottom:30px">'
        f'<div style="position:relative">{scene("lap", 118, style="position:absolute;right:6px;bottom:44px;z-index:2")}</div>'
        '<div class="felt" style="display:flex;align-items:center;padding:6px 6px 6px 18px;border-radius:26px;height:52px">'
        '<span class="small muted" style="flex:1">Bir şey yaz…</span>'
        f'<div class="tile" style="width:40px;height:40px;border-radius:50%;--hue-f:var(--rose)">{ic("send",20,"var(--ink)")}</div></div></div>'
    )
    return phone(inner, None)


def konus_empty():
    inner = (
        '<div class="spread" style="height:44px;margin-bottom:6px"><div class="h1" style="font-size:38px">Konuş</div>'
        f'<div class="iconbtn">{ic("edit",22,"var(--ivory)")}</div></div>'
        '<div style="text-align:center;margin-top:70px">'
        '<div class="stage arch" style="--wall:var(--rose-f);--floor:rgba(0,0,0,.2);width:210px;height:250px;margin:0 auto">'
        f'{scene("blanket", 182, style="position:absolute;left:50%;bottom:7%;transform:translateX(-50%);z-index:2")}</div>'
        '<div class="h3" style="margin-top:26px">Henüz konuşmadınız</div>'
        '<div class="small muted" style="margin:10px auto 0;max-width:270px">Bir cevabı açtığınızda, üzerine konuşmak için burada bir yer olur.</div>'
        '<div style="margin:26px auto 0;width:220px" class="btn on-canvas">Günün sorusuna git</div></div>'
    )
    return phone(inner, 'talk')


# ------------------------------------------------------------------ Geçmiş
def gecmis():
    def photo(w, h, hue, obj_name, date, tilt=0):
        ink, pap, felt = HUE[hue]
        return (f'<div style="position:relative;width:{w}px;height:{h}px;border-radius:14px;background:{pap};display:grid;place-items:center;transform:rotate({tilt}deg);'
                f'box-shadow:0 2px 0 rgba(20,2,10,.3),0 12px 14px -10px rgba(0,0,0,.6)">{obj(obj_name,hue,int(min(w,h)*.55))}'
                f'<span class="cap" style="position:absolute;left:10px;bottom:8px;color:var(--ink-2)">{date}</span></div>')
    inner = (
        '<div class="spread" style="height:44px;margin-bottom:4px"><div class="h1" style="font-size:38px">Geçmiş</div>'
        f'<div class="iconbtn">{ic("plus",22,"var(--ivory)")}</div></div>'
        '<div class="small muted" style="margin-bottom:16px">Birlikte biriktirdikleriniz.</div>'
        '<div class="paper stitched" style="padding:16px 18px;margin-bottom:22px;display:flex;align-items:center;gap:12px">'
        '<div class="tape" style="--tape:var(--kraft);right:26px;top:-12px;transform:rotate(4deg)"></div>'
        '<div style="flex:1"><div class="eyebrow" style="color:var(--ink-2)">Bir an ekleyin</div>'
        '<div style="font:300 18px/23px var(--font-serif);color:var(--ink);margin-top:4px">Belki ilk kez ailesiyle tanıştığın gün?</div></div>'
        f'{scene("album", 84)}</div>'
        '<div class="eyebrow">Ekim 2026</div>'
        '<div style="display:flex;gap:12px;margin:12px 0 12px">' + photo(166, 190, 'kraft', 'camera', '12 Eki', -1.5)
        + '<div style="display:flex;flex-direction:column;gap:12px">' + photo(166, 89, 'saffron', 'mug', '9 Eki', 1.2) + photo(166, 89, 'rose', 'letter', '3 Eki', -1) + '</div></div>'
        '<div class="eyebrow" style="margin-top:20px">Eylül 2026</div>'
        '<div style="display:flex;gap:12px;margin-top:12px">' + photo(110, 118, 'cini', 'sunset', '28 Eyl') + photo(110, 118, 'sage', 'sprout', '21 Eyl', 1.4) + photo(110, 118, 'nar', 'balloons', '14 Eyl', -1.2) + '</div>'
    )
    return phone(inner, 'history')


# ------------------------------------------------------------------ Biz
def biz_story():
    inner = (
        '<div class="spread" style="height:44px"><div class="eyebrow">Biz</div>'
        f'<div class="iconbtn">{ic("settings",22,"var(--ivory)")}</div></div>'
        '<div style="text-align:center;margin-top:4px"><div class="h2">Defne <i>&amp;</i> Kerem</div>'
        '<div class="row" style="justify-content:center;gap:10px;margin-top:6px"><span class="num-xl" style="font-size:64px;line-height:60px">412</span>'
        '<span class="small muted" style="text-align:left;max-width:90px">gündür<br>birlikte</span></div></div>'
        '<div class="stage arch" style="--wall:var(--nar-f);--floor:rgba(0,0,0,.2);height:190px;margin:12px 70px 0">'
        f'{scene("dance", 160, style="position:absolute;left:50%;bottom:6%;transform:translateX(-50%);z-index:2")}</div>'
        '<div class="paper stitched" style="padding:18px 20px;margin-top:20px">'
        '<div class="tape" style="--tape:var(--nar);left:24px;top:-12px"></div>'
        '<div class="eyebrow" style="color:var(--ink-2)">Bu ay</div>'
        '<div style="font:300 22px/27px var(--font-serif);color:var(--ink);margin:6px 0 10px">Ekim kartpostalınız <i>hazır</i></div>'
        '<div class="row" style="gap:10px">' + _mini(2, 24, True) + '<span class="cap" style="color:var(--ink-2)">İkiniz de bir kelime seçtiniz</span></div></div>'
        '<div class="sec-h" style="margin-top:18px"><span class="t">Yaklaşan</span></div>'
        + row('Yıldönümünüz', '27 gün sonra', 'nar', obj_name='cake')
    )
    return phone(inner, 'us')


# ------------------------------------------------------------------ Ayarlar
def ayarlar():
    def item(label, val, name, hue):
        return (f'<div class="row" style="padding:13px 0;border-bottom:1.6px dashed rgba(255,239,228,.12);gap:13px">{tile(name,hue,40,rad=13)}'
                f'<div style="flex:1;font:500 15px var(--font-sans)">{label}</div><span class="small muted">{val}</span>{ic("chev_r",18,"var(--ivory-3)")}</div>')
    inner = (
        _hd('back', 'Ayarlar', None) +
        '<div class="paper stitched" style="padding:16px 18px;display:flex;align-items:center;gap:14px;margin-top:6px">'
        f'<div class="tape" style="--tape:var(--lav);right:30px;top:-12px;transform:rotate(3deg)"></div>{_mini(2,48,True)}'
        '<div style="flex:1"><div style="font:300 21px/25px var(--font-serif);color:var(--ink)">Defne <i>&amp;</i> Kerem</div>'
        '<div class="cap" style="color:var(--ink-2);margin-top:2px">412 gündür birlikte</div></div></div>'
        '<div class="eyebrow" style="margin:24px 0 2px">Sizin için</div>'
        + item('Dil', 'Türkçe', 'globe', 'cini') + item('Bildirimler', 'Akşam 21.00', 'bell', 'saffron') + item('Buradayken göster', 'Açık', 'eye', 'sage')
        + '<div class="eyebrow" style="margin:22px 0 2px">Verileriniz</div>'
        + item('Verilerimi dışa aktar', '', 'share', 'kraft') + item('Hesabı sil', '', 'trash', 'nar')
        + '<div class="eyebrow" style="margin:22px 0 2px">Yardım</div>'
        + item('Destek ve geri bildirim', '', 'talk', 'rose')
    )
    return phone(inner, None)


# ------------------------------------------------------------------ Onboarding
def onb_welcome():
    inner = (
        '<div style="height:36px"></div>'
        '<div class="stage arch" style="--wall:var(--felt);--floor:rgba(0,0,0,.22);height:330px;margin:8px 20px 0">'
        f'{scene("embrace", 290, style="position:absolute;left:50%;bottom:5%;transform:translateX(-50%);z-index:2")}</div>'
        '<div style="text-align:center;margin-top:28px"><div class="h-display" style="font-size:46px;line-height:50px">İkiniz için,<br><i>sakin</i> bir yer</div>'
        '<div class="small muted" style="margin:14px auto 0;max-width:280px">Her gün küçük bir soru. Cevaplarınız ikiniz de bitirince açılır.</div></div>'
        '<div style="position:absolute;left:24px;right:24px;bottom:50px"><div class="btn on-canvas">Başlayalım</div>'
        '<div style="text-align:center;margin-top:14px"><span class="link on-canvas-link">Zaten hesabım var</span></div></div>'
    )
    return phone(inner, None)


def onb_invite():
    inner = (
        _hd('back', None, None) +
        '<div class="h2" style="margin-top:2px">Eşinizi <i>davet</i> edin</div>'
        '<div class="small muted" style="margin-top:10px;max-width:300px">Bir bağlantı paylaşın; o da katılınca sorular başlar. Beklerken tek başınıza da başlayabilirsiniz.</div>'
        '<div style="position:relative;margin-top:110px">'
        f'{peek("both", 100, 5, -68, left=140, alt=True)}'
        '<div class="paper stitched" style="padding:24px 22px 20px;z-index:2">'
        '<div class="tape" style="--tape:var(--cini);left:24px;top:-12px"></div>'
        '<div class="eyebrow" style="color:var(--ink-2)">Davet bağlantınız</div>'
        '<div class="row" style="gap:10px;margin:12px 0 18px;padding:12px 14px;border-radius:14px;background:rgba(58,15,34,.06)">'
        f'<span style="flex:1;font:500 14px var(--font-sans);color:var(--ink)">atcha.app/d/x7K2-nQ</span>{ic("copy",20,"var(--ink-2)")}</div>'
        '<div class="btn">Bağlantıyı paylaş</div></div></div>'
        '<div style="text-align:center;margin-top:22px"><span class="link on-canvas-link">Önce tek başıma bakayım</span></div>'
    )
    return phone(inner, None)
