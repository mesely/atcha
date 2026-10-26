from lib import *
from screens_core import _hd, _stars, PAIR
from screens_more import _mini

NAR = 'nar'


def _step(i, n=6, hue='nar'):
    dots = ''.join(f'<i style="flex:1;height:4px;border-radius:2px;background:{hv(hue) if k < i else "rgba(255,239,228,.16)"}"></i>' for k in range(n))
    return f'<div class="row" style="gap:5px;margin:2px 0 14px">{dots}</div>'


def _card_q(q, hue='nar', top=10):
    return f'<div class="h3" style="font-size:27px;line-height:33px;margin-top:{top}px">{q}</div>'


# ------------------------------------------------------------------ F1 Keşfet hero
def bab_hero():
    inner = (
        '<div class="spread" style="height:44px;margin-bottom:10px"><div class="h1" style="font-size:38px">Keşfet</div>'
        f'<div class="iconbtn">{ic("search",22,"var(--ivory)")}</div></div>'
        '<div class="small muted" style="margin:2px 0 22px">Ayın son günleri: kendi hızınızda.</div>'
        '<div class="paper stitched" style="padding:0;overflow:visible;margin-top:80px">'
        f'<div class="tape" style="--tape:var(--nar);left:24px;top:-12px"></div>'
        f'{scene("gaze", 150, style="position:absolute;right:14px;top:-92px;z-index:3")}'
        '<div style="padding:26px 22px 20px">'
        '<div class="eyebrow" style="color:var(--ink-2)">Bu Ay Biz</div>'
        '<div style="font:300 28px/33px var(--font-serif);color:var(--ink);margin:8px 0 6px;max-width:220px">Ekim nasıl <i>geçti?</i></div>'
        '<div class="small" style="color:var(--ink-2);max-width:230px">Altı kısa adım; önce ayrı ayrı, sonra birlikte. İsterseniz bir adımı atlayabilirsiniz.</div>'
        '<div class="row" style="gap:10px;margin:16px 0 16px">' + _mini(2, 26, True) + '<span class="cap" style="color:var(--ink-2)">Yaklaşık 6 dakika</span></div>'
        '<div class="btn">Başlayalım</div></div>'
        '<div class="row" style="justify-content:space-between;padding:0 22px 16px">'
        f'<span class="link" style="display:inline-flex;gap:6px;align-items:center">{ic("info",16,"var(--ink-2)")} Neden bu?</span><span class="link">Bu ay değil</span></div></div>'
        '<div class="sec-h"><span class="t">Önceki kartpostallar</span><span class="m">Tümü</span></div>'
        '<div class="hscroll">'
        + ''.join(f'<div class="paper" style="width:150px;flex:none;padding:10px 10px 12px;transform:rotate({r}deg)"><div style="height:84px;border-radius:10px;background:var({c});display:grid;place-items:center">{obj(o,h,56)}</div>'
                  f'<div style="font:300 15px/18px var(--font-serif);color:var(--ink);margin-top:8px">{m}</div></div>'
                  for m, o, h, c, r in [('Eylül', 'sunset', 'cini', '--cini-p', -2), ('Ağustos', 'balloons', 'rose', '--rose-p', 1.6), ('Temmuz', 'mug', 'saffron', '--saffron-p', -1)])
        + '</div>'
    )
    return phone(inner, 'explore')


# ------------------------------------------------------------------ F2 intro
def bab_intro():
    inner = (
        _hd('close', 'Bu Ay Biz', None) + _step(1) +
        '<div class="stage arch" style="--wall:var(--nar-f);--floor:rgba(0,0,0,.2);height:250px;margin:6px 70px 0">'
        f'{scene("forehead", 218, style="position:absolute;left:50%;bottom:6%;transform:translateX(-50%);z-index:2")}</div>'
        '<div style="text-align:center;margin-top:24px"><div class="h2">Ekim nasıl <i>geçti?</i></div>'
        '<div class="small muted" style="margin:12px auto 0;max-width:290px">Her soruyu önce kendi başınıza yanıtlarsınız. Sonunda ikiniz birlikte açarsınız.</div></div>'
        '<div style="position:absolute;left:24px;right:24px;bottom:50px"><div class="btn on-canvas">Başlayalım</div>'
        '<div style="text-align:center;margin-top:14px"><span class="link on-canvas-link">Sonra devam ederim</span></div></div>'
    )
    return phone(inner, None)


# ------------------------------------------------------------------ F3 scale
def bab_scale():
    labels = ['Uzak', 'Biraz uzak', 'Fena değil', 'Yakın', 'Çok yakın']
    btns = ''
    for i, l in enumerate(labels):
        on = i == 3
        st = (f'background:var(--paper);color:var(--ink);box-shadow:inset 0 1px 0 #fff,0 3px 0 #b99f90;transform:translateY(-6px)' if on
              else 'background:var(--felt);color:var(--ivory-2);box-shadow:inset 0 1px 0 rgba(255,239,228,.1),0 3px 0 rgba(0,0,0,.35)')
        btns += (f'<div style="flex:1;height:{74 if on else 62}px;border-radius:16px;display:grid;place-items:center;{st}">'
                 f'<span style="font:300 {26 if on else 22}px var(--font-serif)">{i+1}</span></div>')
    inner = (
        _hd('back', 'Bu Ay Biz', None) + _step(2) +
        '<div class="eyebrow">Bu ay</div>'
        + _card_q('Birbirimize ne kadar <i>yakın</i> hissettik?') +
        '<div class="small muted" style="margin-top:10px">Doğru ya da yanlış yok; yalnızca şu anki hissiniz.</div>'
        '<div style="position:relative;margin-top:120px">'
        f'{peek("hilo", 104, 4, -76, left=24, alt=True)}'
        f'<div class="row" style="gap:8px;align-items:flex-end;position:relative;z-index:2">{btns}</div>'
        '<div class="spread" style="margin-top:12px"><span class="cap muted">Uzak</span><span class="cap muted">Çok yakın</span></div></div>'
        '<div class="paper stitched" style="margin-top:34px;padding:16px 18px"><div class="eyebrow" style="color:var(--ink-2)">Yakın</div>'
        '<div class="small" style="color:var(--ink);margin-top:4px">Bu cevap yalnızca ikiniz de bitirince açılır.</div></div>'
        '<div style="position:absolute;left:24px;right:24px;bottom:44px"><div class="btn on-canvas">Devam</div></div>'
    )
    return phone(inner, None)


# ------------------------------------------------------------------ F4 appreciation
def bab_thanks():
    chips = ''.join(f'<span class="chip" style="margin:0 6px 8px 0">{t}</span>' for t in ['Bana çay yaptı', 'Beni güldürdü', 'Beni dinledi', 'Bir şey fark etti'])
    inner = (
        _hd('back', 'Bu Ay Biz', None) + _step(3) +
        '<div class="eyebrow">Teşekkür</div>'
        + _card_q('Bu ay <i>Kerem’in</i> yaptığı, seni mutlu eden küçük bir şey?') +
        '<div style="position:relative;margin-top:84px">' + peek('selo', 100, 4, -72, left=222) +
        '<div class="paper stitched ruled" style="padding:20px 22px;height:190px;z-index:2">'
        '<div style="font:300 21px/34px var(--font-serif);color:var(--ink)">Pazar sabahı kimse istemeden kahvaltıyı hazırlamıştı<span class="caret"></span></div></div></div>'
        '<div class="hint" style="margin:14px 0 10px">İsterseniz bunlardan biriyle başlayabilirsiniz:</div>'
        f'<div>{chips}</div>'
        '<div style="position:absolute;left:24px;right:24px;bottom:44px"><div class="btn on-canvas">Devam</div></div>'
    )
    return phone(inner, None)


# ------------------------------------------------------------------ F5 one word
def bab_word():
    inner = (
        _hd('back', 'Bu Ay Biz', None) + _step(4) +
        '<div class="eyebrow">Tek kelime</div>'
        + _card_q('Ekim’i tek kelimeyle <i>anlatsan?</i>') +
        '<div style="position:relative;margin-top:96px">' + peek('both', 96, 5, -68, left=96, alt=True) +
        '<div class="paper stitched" style="padding:34px 22px;text-align:center;z-index:2">'
        '<div class="tape" style="--tape:var(--saffron);left:50%;margin-left:-42px;top:-12px"></div>'
        '<div style="font:300 54px/58px var(--font-serif);color:var(--ink)"><i>Yoğun</i><span class="caret" style="height:46px;vertical-align:-8px"></span></div></div></div>'
        '<div class="small muted" style="margin-top:18px;text-align:center">Sonra kartpostalınıza birlikte yazılır.</div>'
        '<div style="position:absolute;left:24px;right:24px;bottom:44px"><div class="btn on-canvas">Gönder</div></div>'
    )
    return phone(inner, None)


# ------------------------------------------------------------------ F6 wait
def bab_wait():
    inner = (
        _hd('close', 'Bu Ay Biz', None) + _step(5) +
        '<div style="text-align:center;margin-top:14px"><div class="h2">Cevaplarınız <i>kapalı zarfta</i></div>'
        '<div class="small muted" style="margin:10px auto 0;max-width:280px">Kerem de bitirince ikiniz birlikte açarsınız. Acele yok.</div></div>'
        '<div class="stage arch" style="--wall:var(--felt);--floor:rgba(0,0,0,.2);height:260px;margin:26px 64px 0">'
        f'{scene("backrest", 150, style="position:absolute;left:50%;bottom:8%;transform:translateX(-50%);z-index:2")}'
        f'<div class="sticker" style="right:20px;top:26px;transform:rotate(8deg)">{obj("letter","nar",66)}</div></div>'
        '<div class="felt flat" style="margin-top:22px;padding:14px 16px;display:flex;align-items:center;gap:12px;border-radius:18px">'
        f'{av("selo",34,"")}<div style="flex:1"><div style="font:600 14px var(--font-sans)">Kerem yanıtlıyor</div><div class="cap muted" style="margin-top:2px">3 / 6 adım</div></div>'
        f'{ic("hourglass",22,"var(--ivory-3)")}</div>'
        '<div style="text-align:center;margin-top:18px"><span class="link on-canvas-link">Bildirim gönder: “Hazır olduğunda bekliyorum”</span></div>'
    )
    return phone(inner, None)


# ------------------------------------------------------------------ F7 reveal
def bab_reveal():
    def slip(who, name, word, quote, rot, hue, side):
        return (f'<div class="paper stitched" style="position:absolute;{side}:0;width:262px;padding:16px 18px;transform:rotate({rot}deg)">'
                f'<div class="tape" style="--tape:var(--{hue});left:20px;top:-11px;width:64px"></div>'
                f'<div class="row" style="gap:8px;margin-bottom:6px">{av(who,26,"")}<span style="font:600 13px var(--font-sans);color:var(--ink)">{name}</span></div>'
                f'<div style="font:300 34px/38px var(--font-serif);color:var(--ink)"><i>{word}</i></div>'
                f'<div class="small" style="color:var(--ink-2);margin-top:6px">{quote}</div></div>')
    inner = (
        _hd('close', 'Cevaplar açıldı', 'share') + _step(6) +
        '<div class="eyebrow">Tek kelime</div>'
        '<div style="font:300 22px/28px var(--font-serif);margin:6px 0 20px">Ekim’i tek kelimeyle <i>anlatsan?</i></div>'
        '<div style="position:relative;height:300px">'
        + slip('hilo', 'Defne', 'Yoğun', 'Çok koştuk ama güzel koştuk.', -2, 'rose', 'left')
        + '<div style="position:absolute;right:0;top:150px;width:262px">' + slip('selo', 'Kerem', 'Sıcak', 'Eve dönmek bu ay çok iyi geldi.', 1.6, 'cini', 'right').replace('position:absolute;right:0;', 'position:relative;') + '</div></div>'
        '<div class="paper stitched" style="margin-top:24px;padding:16px 18px;display:flex;align-items:center;gap:12px">'
        f'{obj("heart" if False else "star","saffron",46)}<div style="flex:1"><div style="font:300 18px/22px var(--font-serif);color:var(--ink)">İkinizin kelimesi de ayın <i>sıcak</i> yanını gösteriyor</div></div></div>'
        '<div style="position:absolute;left:24px;right:24px;bottom:44px"><div class="btn on-canvas">Bir konu seçin</div></div>'
    )
    return phone(inner, None)


# ------------------------------------------------------------------ F8 topic choice
def bab_topic():
    def opt(t, m, name, hue, on=False):
        ink, pap, felt = HUE[hue]
        st = 'box-shadow:0 0 0 2.4px ' + ink + ',0 12px 18px -12px rgba(0,0,0,.7)' if on else ''
        return (f'<div class="paper" style="padding:16px 18px;display:flex;align-items:center;gap:14px;{st}">{tile(name,hue,50,rad=16)}'
                f'<div style="flex:1"><div style="font:300 20px/24px var(--font-serif);color:var(--ink)">{t}</div><div class="cap" style="color:var(--ink-2);margin-top:2px">{m}</div></div>'
                f'{ic("check",24,ink) if on else ic("plus",22,"var(--ink-3)")}</div>')
    inner = (
        _hd('back', 'Bu Ay Biz', None) +
        '<div class="eyebrow">Birlikte</div>' + _card_q('Bu ay üzerine <i>konuşmak</i> ister misiniz?') +
        '<div class="small muted" style="margin:10px 0 18px">İkinizin işaretlediklerinden üç öneri; hiçbirini seçmeyebilirsiniz.</div>'
        '<div style="display:flex;flex-direction:column;gap:12px">'
        + opt('Birlikte geçirdiğimiz zaman', 'İkiniz de “yakın” dediniz', 'clock', 'cini', True)
        + opt('Evdeki küçük işler', 'Yük paylaşımı', 'sprout', 'sage')
        + opt('Gelecek planlarımız', 'Bir sonraki adım', 'flag', 'lav') + '</div>'
        f'<div style="position:relative;margin-top:10px;height:150px">{scene("think", 140, style="position:absolute;left:50%;margin-left:-60px;top:0")}</div>'
        '<div style="position:absolute;left:24px;right:24px;bottom:44px"><div class="btn on-canvas">Bunu konuşalım</div>'
        '<div style="text-align:center;margin-top:12px"><span class="link on-canvas-link">Bu ay konuşmayalım</span></div></div>'
    )
    return phone(inner, None)


# ------------------------------------------------------------------ F9 conversation invitation
def bab_talk():
    starters = ['Bu ay en çok hangi anımız aklında kaldı?', 'Birbirimize daha çok vakit ayırmak için küçük bir şey ne olur?', 'Seni en çok hangi anda yakın hissettim?']
    items = ''.join(f'<div class="row" style="gap:12px;padding:12px 0;border-bottom:1.6px dashed rgba(58,15,34,.14)">{ic("quote",18,"var(--ink-2)")}'
                    f'<div style="font:300 18px/23px var(--font-serif);color:var(--ink)">{s}</div></div>' for s in starters)
    inner = (
        _hd('close', 'Bu Ay Biz', None) +
        '<div style="position:relative;margin-top:44px">' + f'{scene("earwhisper", 130, style="position:absolute;right:16px;top:-110px;z-index:3")}'
        '<div class="paper stitched" style="padding:24px 22px 16px;z-index:2"><div class="tape" style="--tape:var(--nar);left:24px;top:-12px"></div>'
        '<div class="eyebrow" style="color:var(--ink-2)">Birlikte zaman</div>'
        '<div style="font:300 26px/31px var(--font-serif);color:var(--ink);margin:8px 0 6px;max-width:230px">Bir yere <i>oturup</i> konuşmak ister misiniz?</div>'
        '<div class="small" style="color:var(--ink-2);margin-bottom:4px">Çözmek zorunda değilsiniz. Sadece birbirinizi duyun.</div>'
        f'<div class="eyebrow" style="color:var(--ink-2);margin-top:14px">Buradan başlayabilirsiniz</div>{items}</div></div>'
        '<div style="position:absolute;left:24px;right:24px;bottom:44px"><div class="btn on-canvas">Konuştuk</div>'
        '<div style="text-align:center;margin-top:12px"><span class="link on-canvas-link">Sonra</span></div></div>'
    )
    return phone(inner, None)


# ------------------------------------------------------------------ F10 postcard
def _postcard(month='Ekim', words=('Yoğun', 'Sıcak'), sc='lying', w=330, rot=0, hue='nar', shadow=True):
    ink, pap, felt = HUE[hue]
    return (f'<div class="paper" style="width:{w}px;padding:14px 14px 16px;transform:rotate({rot}deg);flex:none">'
            f'<div class="tape" style="--tape:var(--{hue});left:{w//2-40}px;top:-12px"></div>'
            f'<div style="height:{int(w*.56)}px;border-radius:14px;background:{pap};position:relative;overflow:hidden;display:grid;place-items:center">'
            f'<div class="stamp" style="position:absolute;right:12px;top:10px;width:52px;height:52px;font-size:8px;line-height:10px;color:{ink};border-color:{ink}">{month}<br>2026</div>'
            f'{scene(sc, int(w*.5), style="margin-top:12px")}</div>'
            f'<div class="row" style="justify-content:space-between;align-items:flex-end;margin-top:12px"><div>'
            f'<div class="eyebrow" style="color:var(--ink-2)">{month} kartpostalı</div>'
            f'<div style="font:300 22px/26px var(--font-serif);color:var(--ink);margin-top:4px"><i>{words[0]}</i> &amp; <i>{words[1]}</i></div></div>{_mini(2, 30, True)}</div></div>')


def kartpostal():
    inner = (
        _hd('close', None, 'share') +
        '<div style="text-align:center"><div class="eyebrow">Bu ayın kartpostalı</div><div class="h2" style="margin-top:6px">Ekim <i>sizinle</i> geçti</div></div>'
        f'<div style="display:grid;place-items:center;margin-top:40px">{_postcard(rot=-2)}</div>'
        '<div class="small muted" style="text-align:center;margin:26px auto 0;max-width:290px">Kelimeleriniz ve ayın bir sahnesi. Yalnızca ikinizin görebileceği bir yerde saklanır.</div>'
        '<div style="position:absolute;left:24px;right:24px;bottom:44px;display:flex;gap:12px"><div class="btn ghost" style="flex:1">Saklayın</div><div class="btn on-canvas" style="flex:1">Paylaşın</div></div>'
    )
    return phone(inner, None)


def kartpostal_deck():
    cards = [(_postcard('Ekim', ('Yoğun', 'Sıcak'), 'lying', 300, -3, 'nar'), 40), (_postcard('Eylül', ('Yavaş', 'Sakin'), 'picnic', 300, 2, 'cini'), 150), (_postcard('Ağustos', ('Deniz', 'Neşe'), 'walk', 300, -1.5, 'saffron'), 260)]
    stack = ''.join(f'<div style="position:absolute;left:32px;top:{t}px;z-index:{3-i}">{c}</div>' for i, (c, t) in enumerate(cards))
    inner = (
        _hd('back', 'Kartpostallarımız', 'more') +
        '<div class="small muted" style="margin-bottom:10px;max-width:290px">Her ayın bir sahnesi ve iki kelime. Yukarı kaydırarak eskilere dönebilirsiniz.</div>'
        f'<div style="position:relative;height:600px">{stack}</div>'
    )
    return phone(inner, 'us')


# ------------------------------------------------------------------ F12 year book
def yearbook():
    months = ''.join(f'<div style="aspect-ratio:1;border-radius:14px;background:var({p});display:grid;place-items:center;box-shadow:0 2px 0 rgba(20,2,10,.25)">{obj(o,h,40)}</div>'
                     for p, o, h in [('--nar-p', 'balloons', 'nar'), ('--cini-p', 'sunset', 'cini'), ('--saffron-p', 'mug', 'saffron'), ('--rose-p', 'letter', 'rose'),
                                     ('--sage-p', 'sprout', 'sage'), ('--lav-p', 'moon', 'lav'), ('--kraft-p', 'camera', 'kraft'), ('--coral-p', 'cake', 'coral')])
    inner = (
        _hd('back', None, 'share') +
        '<div style="text-align:center"><div class="eyebrow">2026</div><div class="h2" style="margin-top:6px">Bizim <i>yılımız</i></div>'
        '<div class="small muted" style="margin:8px auto 0;max-width:280px">Yılın sonunda kartpostallarınız küçük bir kitapta toplanır.</div></div>'
        '<div class="paper stitched" style="margin-top:132px;padding:22px 20px 20px;overflow:visible">'
        '<div class="tape" style="--tape:var(--kraft);left:50%;margin-left:-42px;top:-12px"></div>'
        f'{scene("heart", 150, style="position:absolute;left:50%;margin-left:-70px;top:-104px;z-index:3")}'
        f'<div style="display:grid;grid-template-columns:repeat(4,1fr);gap:10px;margin-top:34px">{months}</div>'
        '<div class="row" style="justify-content:space-between;margin-top:16px"><span class="cap" style="color:var(--ink-2)">8 kartpostal</span><span class="cap" style="color:var(--ink-2)">Aralık’ta tamamlanır</span></div></div>'
        '<div style="position:absolute;left:24px;right:24px;bottom:44px"><div class="btn on-canvas">Önizleyin</div></div>'
    )
    return phone(inner, None)


# ------------------------------------------------------------------ small gesture
def jest():
    inner = (
        topbar('bell', right='avpair') +
        '<div class="eyebrow" style="margin-top:6px">Küçük bir jest</div>'
        '<div class="h2" style="margin-top:6px">Bugün <i>küçük</i> bir şey?</div>'
        '<div style="position:relative;margin-top:120px">' + f'{scene("hairstroke", 150, style="position:absolute;right:10px;top:-120px;z-index:3")}'
        '<div class="paper stitched" style="padding:26px 24px 20px;z-index:2"><div class="tape" style="--tape:var(--coral);left:24px;top:-12px"></div>'
        '<div class="eyebrow" style="color:var(--ink-2)">İsterseniz</div>'
        '<div style="font:300 28px/34px var(--font-serif);color:var(--ink);margin:10px 0 14px;max-width:230px">Ona sevdiği bir <i>şarkıyı</i> gönderebilirsiniz</div>'
        '<div class="small" style="color:var(--ink-2)">Kerem’in cevaplarında “müzik” geçiyordu.</div>'
        '<div class="btn" style="margin-top:18px">Gönderdim</div>'
        '<div class="row" style="justify-content:space-between;margin-top:14px"><span class="link">Başka bir fikir</span><span class="link">Bugün olmasın</span></div></div></div>'
    )
    return phone(inner, 'today')


# ------------------------------------------------------------------ "Neden bu?" sheet
def neden_bu():
    rows = ''.join(f'<div class="row" style="gap:12px;padding:12px 0;border-bottom:1.6px dashed rgba(58,15,34,.14)">{tile(n,h,40,rad=13)}'
                   f'<div style="flex:1"><div style="font:600 14px var(--font-sans);color:var(--ink)">{t}</div><div class="cap" style="color:var(--ink-2);margin-top:2px">{m}</div></div></div>'
                   for t, m, n, h in [('Son beş günün cevapları', 'İkiniz de “yakın” dediniz', 'calendar', 'cini'), ('Yapmadığınız bir konu', 'Aileler & Kayınlar henüz yarım', 'book', 'kraft'), ('Yeni bir şey', 'Bu hafta farklı bir tür deneyebilirsiniz', 'shuffle', 'lav')])
    inner = (
        topbar('bell', right='avpair') +
        '<div class="eyebrow" style="margin-top:6px">Keşfet</div><div class="h2" style="margin-top:6px">Sıradaki adım</div>'
        '<div style="position:absolute;left:0;right:0;bottom:0;height:560px;border-radius:30px 30px 0 0;background:var(--paper);color:var(--ink);padding:14px 24px 0;box-shadow:0 -20px 40px rgba(0,0,0,.5);z-index:60">'
        '<div style="width:44px;height:5px;border-radius:3px;background:var(--ink-3);margin:0 auto 16px;opacity:.5"></div>'
        '<div class="row" style="gap:14px"><div style="flex:1"><div class="eyebrow" style="color:var(--ink-2)">Neden bu?</div>'
        '<div style="font:300 28px/33px var(--font-serif);margin-top:6px">Size bunu <i>önerdik</i></div></div>'
        f'{scene("point", 96)}</div>'
        '<div class="small" style="color:var(--ink-2);margin:8px 0 8px">Bir not ya da puan değil; yalnızca son günlerdeki seçimleriniz.</div>' + rows +
        '<div class="btn" style="margin-top:20px">Anladım</div>'
        '<div style="text-align:center;margin-top:12px"><span class="link">Daha az göster</span></div></div>'
    )
    return phone(inner, None)
