"""Foundation panels and the honest scorecard for the Atölye board."""
import os
from lib import *
from icons import ICONS
from objects import NAMES

AVD = os.path.join(os.path.dirname(__file__), '..', 'avatars')


def _sw(name, var, fg='#fff', note=''):
    return f'<div class="sw" style="background:var({var});color:{fg}"><b>{name}</b><span style="opacity:.8">{note}</span></div>'


def colors():
    canvas = ''.join([_sw('wine-0', '--wine-0', '#FFEFE4', '#2A0915'), _sw('wine-1', '--wine-1', '#FFEFE4', '#3B0F24'), _sw('wine-2', '--wine-2', '#FFEFE4', '#4A1530'),
                      _sw('felt', '--felt', '#FFEFE4', '#5B1D3A'), _sw('ivory', '--ivory', '#3A0F22', '#FFEFE4'), _sw('paper', '--paper', '#3A0F22', '#F6E7DA'),
                      _sw('ink', '--ink', '#FFEFE4', '#3A0F22')])
    hues = ''
    for h, tab in [('saffron', 'Bugün'), ('cini', 'Keşfet'), ('rose', 'Konuş'), ('kraft', 'Geçmiş'), ('nar', 'Biz'), ('coral', 'oyun'), ('lav', 'derin'), ('sage', 'büyüme')]:
        hues += (f'<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:6px">'
                 f'<div class="sw" style="background:var(--{h});color:#2b0b17;min-height:70px"><b>{h}</b><span>{tab}</span></div>'
                 f'<div class="sw" style="background:var(--{h}-p);color:#3A0F22;min-height:70px"><span>kâğıt</span></div>'
                 f'<div class="sw" style="background:var(--{h}-f);color:#FFEFE4;min-height:70px"><span>keçe</span></div></div>')
    return (f'<div class="panel"><h3>Renk: keçe zemin, kâğıt kartlar, sekme renkleri</h3>'
            f'<div class="grid" style="grid-template-columns:repeat(7,1fr);margin-bottom:18px">{canvas}</div>'
            f'<div class="grid" style="grid-template-columns:repeat(4,1fr)">{hues}</div>'
            '<p class="small muted" style="margin-top:14px;max-width:760px">Her sekmenin kendi rengi var; bu renk sekme çubuğundaki aktif kâğıtta, başlık çizgisinde, kartın bandında ve satır ikonlarının keçe zemininde tekrar eder. '
            'Renk bilgi taşır, süs değildir: kullanıcı nerede olduğunu renkten de okur.</p></div>')


def typography():
    rows = [('Display', '300 49px/52px var(--font-serif)', 'Bizim <i>yılımız</i>'), ('H1', '300 39px/44px var(--font-serif)', 'Keşfet'), ('H2', '300 31px/36px var(--font-serif)', 'Bugünün <i>sohbeti</i>'),
            ('H3', '300 25px/31px var(--font-serif)', 'Bizim bir şarkımız olsa hangisi olurdu?'), ('Gövde', '400 16px/24px var(--font-sans)', 'Kerem de cevaplayınca ikiniz birlikte açarsınız.'),
            ('Küçük', '400 14px/20px var(--font-sans)', 'Doğru ya da yanlış yok; yalnızca şu anki hissiniz.'), ('Etiket', '600 11px/16px var(--font-sans);letter-spacing:.14em;text-transform:uppercase', 'GÜNÜN SORUSU')]
    body = ''.join(f'<div class="row" style="gap:20px;padding:10px 0;border-bottom:1.6px dashed rgba(255,239,228,.12)"><span class="cap muted" style="width:70px">{n}</span><span style="font:{f}">{t}</span></div>' for n, f, t in rows)
    return ('<div class="panel"><h3>Tipografi: Fraunces Light + Inter, majör üçlü ölçek (×1.25)</h3>' + body +
            '<p class="small muted" style="margin-top:14px;max-width:760px">Başlıklar ince serif ve vurgu italik; gövde Inter. Kiril (uk) için Inter Cyrillic yedeği. 4-pt ızgara, 24 px kenar boşluğu, dikey ritim 8-pt.</p></div>')


def components():
    chips = ''.join(f'<span class="chip{" on" if i == 0 else ""}" style="--hue:var(--cini)">{t}</span>' for i, t in enumerate(['10 dk', '30 dk', 'Bir akşam']))
    return ('<div class="panel"><h3>Malzemeler: kâğıt, dikiş, bant, keçe, kâğıt-kesim gölge</h3><div class="row" style="gap:26px;flex-wrap:wrap;align-items:flex-start">'
            '<div class="paper stitched" style="width:230px;padding:22px"><div class="tape" style="--tape:var(--saffron);left:20px;top:-12px"></div><div class="eyebrow" style="color:var(--ink-2)">Kâğıt + dikiş + bant</div>'
            '<div style="font:300 22px/27px var(--font-serif);color:var(--ink);margin-top:8px">Odak her ekranda <i>tek</i> kâğıt</div></div>'
            '<div style="width:200px"><div class="btn">Birincil</div><div class="btn on-canvas" style="margin-top:12px">Tuval üstünde</div><div class="btn ghost" style="margin-top:12px">Hayalet</div></div>'
            f'<div><div class="pillrow" style="width:220px">{chips}</div><div class="bub you" style="margin-top:16px;width:200px">Mesaj balonu</div><div class="bub me" style="margin-top:10px;width:180px">Cevap</div></div>'
            f'<div style="display:flex;gap:12px">{tile("heart","rose",56)}{tile("talk","cini",56)}{tile("book","kraft",56)}{tile("star","saffron",56)}</div>'
            '</div></div>')


def icon_panel():
    hs = ['saffron', 'cini', 'rose', 'kraft', 'nar', 'coral', 'lav', 'sage']
    cells = ''
    for i, n in enumerate(sorted(ICONS)):
        h = hs[i % len(hs)]
        cells += f'<div style="display:grid;place-items:center;gap:6px;padding:8px 0">{ic(n,30,hv(h),blob=True,blob_color=hv(h),blob_opacity=.28)}<span class="cap" style="color:var(--ivory-3);font-size:10px">{n}</span></div>'
    return (f'<div class="panel"><h3>İkonlar: {len(ICONS)} özgün iplik-çizgi ikon (Material/Phosphor yok)</h3>'
            f'<div class="grid" style="grid-template-columns:repeat(10,1fr);gap:4px">{cells}</div>'
            '<p class="small muted" style="margin-top:14px;max-width:760px">Tek kalınlık, hafif dalga (el çizgisi) filtresi, aktif durumda keçe leke. Çizgi ikonlar yalnızca arayüz içindir; nesne ve karakter görselleri ayrı sistemde.</p></div>')


def object_panel():
    hs = ['saffron', 'cini', 'rose', 'kraft', 'nar', 'coral', 'lav', 'sage']
    cells = ''.join(f'<div style="display:grid;place-items:center;gap:6px;padding:10px;border-radius:16px;background:var(--{hs[i % 8]}-p)">{obj(n,hs[i % 8],62)}<span class="cap" style="color:#3A0F22;font-size:10px">{n}</span></div>' for i, n in enumerate(NAMES))
    return (f'<div class="panel"><h3>Nesneler: {len(NAMES)} kâğıt-kesim nesne (Fluent Emoji yok)</h3>'
            f'<div class="grid" style="grid-template-columns:repeat(10,1fr);gap:10px">{cells}</div>'
            '<p class="small muted" style="margin-top:14px;max-width:760px">Dış çizgi yok; sert kâğıt gölgesi, iki ton, küçük bir "dikiş" ayrıntısı. Konu kartlarında, satır ikonlarında ve boş durumlarda kullanılır.</p></div>')


def _imgs(prefix, h=120, names=None, cls=''):
    fs = sorted(f for f in os.listdir(AVD) if f.startswith(prefix) and f.endswith('.webp'))
    if names:
        fs = [f for f in fs if any(n in f for n in names)]
    return ''.join(f'<img src="{AV}{f}" style="height:{h}px;width:auto" alt="">' for f in fs), len(fs)


def avatar_panel():
    scenes, n_sc = _imgs('scene_', 150)
    faces_h, n_h = _imgs('face_hilo_', 96)
    faces_s, n_s = _imgs('face_selo_', 96)
    return (f'<div class="panel"><h3>Hilo &amp; Selo: gerçek çifte benzeyen, el yapımı kukla stili — {n_sc} sahne, {n_h + n_s} mimik</h3>'
            f'<div class="row" style="gap:14px;flex-wrap:wrap;align-items:flex-end;margin-bottom:22px"><img src="{AV}hilo_bust_v3.webp" style="height:170px" alt=""><img src="{AV}selo_bust_v3.webp" style="height:170px" alt="">'
            f'<img src="{AV}hilo_avatar_v3.webp" style="height:70px" alt=""><img src="{AV}selo_avatar_v3.webp" style="height:70px" alt=""><img src="{AV}hilo_avatar_v3.webp" style="height:44px" alt=""><img src="{AV}selo_avatar_v3.webp" style="height:44px" alt="">'
            f'<img src="{AV}hilo_avatar_v3.webp" style="height:30px" alt=""><img src="{AV}selo_avatar_v3.webp" style="height:30px" alt=""></div>'
            f'<div class="row" style="gap:10px;flex-wrap:wrap;margin-bottom:22px">{faces_h}{faces_s}</div>'
            f'<div class="row" style="gap:18px;flex-wrap:wrap;align-items:flex-end">{scenes}</div>'
            '<p class="small muted" style="margin-top:14px;max-width:820px">Her sahne saydam arka planlı kesim (düz #00FF00 üzerinde üretilir): koyu ve açık temada aynı dosya, yalnızca arkadaki kâğıt/keçe rengi değişir. '
            'Kıyafetler sahneden sahneye değişir; yüzler, saçlar, gözlük ve bıyık sabit kalır.</p></div>')


def medal_panel():
    fs = sorted(f for f in os.listdir(AVD) if f.startswith('medal_') and f.endswith('.webp'))
    cells = ''.join(f'<div style="display:grid;place-items:center;gap:6px"><img class="medal" src="{AV}{f}" style="width:92px;height:92px" alt=""><span class="cap" style="color:var(--ivory-3);font-size:10px">{f[6:-8].replace("_", " ")}</span></div>' for f in fs)
    return (f'<div class="panel"><h3>Konu madalyonları: {len(fs)} (her biri farklı poz, kıyafet ve nesne)</h3>'
            f'<div class="grid" style="grid-template-columns:repeat(12,1fr);gap:14px 8px">{cells}</div>'
            '<p class="small muted" style="margin-top:14px;max-width:820px">Madalyon = saydam yuvarlak kesim (pastel zemin + krem kenar). Pozlar tekrar etmez; Hilo\'in gözleri açık ve simetriktir. Konu karolarında, konuşma satırlarında ve rozetlerde kullanılır.</p></div>')


def avatar_rules():
    def card(t, d, inner):
        return f'<div class="felt flat" style="padding:16px;border-radius:18px;width:230px"><div style="height:150px;position:relative;overflow:hidden;border-radius:14px;background:var(--felt)">{inner}</div><div style="font:600 14px var(--font-sans);margin-top:12px">{t}</div><div class="small muted" style="margin-top:4px">{d}</div></div>'
    peek_i = (f'<div class="paper" style="position:absolute;left:20px;right:20px;top:78px;height:90px;border-radius:14px"></div>'
              f'<img src="{AV}hilo_bust_v3.webp" style="position:absolute;left:36px;top:6px;width:80px;transform:rotate(-5deg)" alt=""><img src="{AV}selo_bust_v3.webp" style="position:absolute;left:100px;top:0;width:86px;transform:rotate(5deg)" alt="">')
    stage_i = f'<div class="stage arch" style="position:absolute;left:55px;top:8px;width:110px;height:150px;--wall:var(--nar-f)"><img class="pair" src="{AV}scene_dance.webp" style="height:84%" alt=""></div>'
    onbar_i = (f'<div class="tabbar" style="height:70px"><div class="strip" style="bottom:10px;height:50px;left:6px;right:6px"></div></div>'
               f'<img src="{AV}scene_walk.webp" style="position:absolute;right:30px;bottom:48px;height:110px" alt="">')
    row_i = ''.join(f'<div class="row" style="position:absolute;left:14px;top:{14 + k * 44}px;gap:10px">{av("hilo" if k % 2 else "selo", 30)}<span class="cap">Satır {k + 1}</span></div>' for k in range(3))
    medal_i = f'<div style="position:absolute;left:50%;top:50%;width:104px;height:104px;margin:-52px 0 0 -52px;border-radius:50%;background:var(--rose-p);box-shadow:0 0 0 4px #F6E7DA,0 8px 12px -6px rgba(0,0,0,.6);overflow:hidden"><img src="{AV}hilo_bust_v3.webp" style="position:absolute;left:8px;top:14px;width:70px" alt=""><img src="{AV}selo_bust_v3.webp" style="position:absolute;left:42px;top:10px;width:62px" alt=""></div>'
    return ('<div class="panel"><h3>Karakter yerleşimi: 5 kural</h3><div class="row" style="gap:18px;flex-wrap:wrap;align-items:flex-start">'
            + card('Gözetleme (peek)', 'Kartın üst kenarından bakarlar; içeriği örtmez.', peek_i)
            + card('Sahne (stage)', 'Kemer pencere; çiftin kendi odası, sonuç ve konu başlıklarında.', stage_i)
            + card('Raf (onbar)', 'Sekme çubuğu figürlerin rafı; Bugün tamamlanınca üstünde dururlar.', onbar_i)
            + card('Satır çipi', 'Yuvarlak avatar: kimin cevapladığını gösterir.', row_i)
            + card('Madalyon', 'Konu ve bağlantı rozetleri; ikili büst + nesne.', medal_i) + '</div></div>')


def principles():
    rows = [('Denge', 'Her ekranda tek kâğıt odak; dışında boşluk. Asimetrik denge: figür sağda, metin solda.', 'Bugün · davet, Konu sayfası'),
            ('Boşluk', '24 px kenar, 8-pt dikey ritim, kartın içinde ≥ 22 px; bölümler arası 26–32 px.', 'Keşfet, Ayarlar'),
            ('Hiyerarşi', 'Büyük serif başlık → kâğıt odak → tek birincil düğme → ikincil bağlantı.', 'Cevap yazma, Yakınlık'),
            ('Yakınlık / gruplama', 'İlgili satırlar kesik çizgi ile gruplanır; avatar çipi metne bitişik.', 'Konuş, Sonuç'),
            ('Kontrast', 'Kâğıt üstünde koyu mürekkep, keçe üstünde fildişi; vurgu italik serif.', 'Tüm ekranlar'),
            ('Ritim ve tekrar', 'Bant, dikiş, kâğıt gölgesi her kartta aynı; sekme rengi her yerde aynı.', 'Sekmeler'),
            ('Tutarlılık', 'Tek karakter ailesi, tek ikon ailesi, tek nesne ailesi.', 'Varlık sistemi'),
            ('Sınırlama (restraint)', 'Emir yok, sayaç yok, suçluluk yok; her cümle bir davet.', 'Bu Ay Biz'),
            ('Duygu', 'Sarılma, öpüşme, saç okşama, fısıldama: yakınlık sahneleri içerik başına değişir.', 'Sahneler')]
    body = ''.join(f'<tr><td style="padding:10px 14px 10px 0;font:600 13px var(--font-sans);white-space:nowrap;vertical-align:top">{a}</td><td class="small muted" style="padding:10px 14px;vertical-align:top">{b}</td><td class="cap" style="padding:10px 0;color:var(--ivory-3);vertical-align:top">{c}</td></tr>' for a, b, c in rows)
    return f'<div class="panel"><h3>Modern tasarım ilkeleri ve tahtada nerede görüldükleri</h3><table style="border-collapse:collapse;width:100%">{body}</table></div>'


# ------------------------------------------------------------------ scorecard (predictions)
CRIT = [  # name, weight, paired, b41, atolye, lo, hi, why
    ('Hiyerarşi ve odak', 10, 76, 78, 84, 78, 88, 'Her ekranda tek kâğıt odak, tek birincil düğme'),
    ('Renk sistemi ve içerik türü kodlaması', 8, 80, 68, 86, 80, 90, 'Beş sekme rengi + sekiz ton çifti'),
    ('Tipografi ve ritim', 8, 74, 80, 84, 78, 88, 'Fraunces Light + Inter, majör üçlü ölçek'),
    ('İllüstrasyon ve görsel dil', 10, 68, 74, 88, 80, 92, 'Gerçeğe benzeyen kukla çift, 34 sahne, 39 madalyon, kâğıt-kesim nesneler'),
    ('Marka ayırt ediciliği', 9, 70, 80, 90, 84, 94, 'Keçe + kâğıt + dikiş dili başka üründe yok'),
    ('Bilgi kokusu ve etiketleme', 8, 55, 74, 80, 72, 86, 'Tam başlıklar, "Neden bu?" kartı'),
    ('Bilgi mimarisi ve gezinme', 8, 76, 68, 78, 70, 84, 'Keşfet\'te tek sıradaki adım; Biz bir hikâye'),
    ('Eş varlığı ve karşılıklılık', 9, 80, 78, 90, 84, 94, 'Çift her ekranda; kapalı zarf, birlikte açılış'),
    ('Duygusal ton ve yakınlık', 8, 68, 78, 90, 84, 94, 'Sarılma/öpüşme sahneleri, davet dili'),
    ('Işçilik ve cila (durumlar, kenarlar, hareket)', 8, 74, 76, 82, 72, 88, 'Hareket ve durumlar henüz yok: geniş aralık'),
    ('Ölçülülük ve etik UX', 7, 45, 88, 92, 86, 95, 'Emir yok, seri/suçluluk yok, kilitli satır yok'),
    ('Erişilebilirlik, yerelleştirme, kapsayıcılık', 7, 60, 82, 80, 70, 88, 'Dekoratif katmanlar kontrast riski getirir; denetlenmedi'),
]


def scorecard():
    tw = sum(c[1] for c in CRIT)
    def tot(i): return sum(c[1] * c[i] for c in CRIT) / tw
    lo = sum(c[1] * c[5] for c in CRIT) / tw; hi = sum(c[1] * c[6] for c in CRIT) / tw
    rows = ''
    for n, w, p, b, a, l, h, why in CRIT:
        d = a - b
        rows += (f'<tr><td style="padding:9px 10px 9px 0">{n}</td><td class="cap" style="text-align:right;color:var(--ivory-3)">{w}</td>'
                 f'<td style="text-align:right">{p}</td><td style="text-align:right">{b}</td><td style="text-align:right;font-weight:600;color:var(--saffron)">{a} <span class="cap" style="color:var(--ivory-3);font-weight:400">({l}–{h})</span></td>'
                 f'<td style="text-align:right;color:{"var(--sage)" if d > 0 else "var(--coral)"}">{d:+d}</td><td class="cap" style="color:var(--ivory-3);padding-left:16px">{why}</td></tr>')
    rows += (f'<tr style="border-top:1.6px solid rgba(255,239,228,.25)"><td style="padding:12px 10px 8px 0;font-weight:600">Ağırlıklı toplam</td><td class="cap" style="text-align:right;color:var(--ivory-3)">{tw}</td>'
             f'<td style="text-align:right;font-weight:600">{tot(2):.1f}</td><td style="text-align:right;font-weight:600">{tot(3):.1f}</td>'
             f'<td style="text-align:right;font-weight:700;color:var(--saffron)">{tot(4):.1f} <span class="cap" style="color:var(--ivory-3);font-weight:400">({lo:.0f}–{hi:.0f})</span></td><td style="text-align:right">{tot(4) - tot(3):+.1f}</td><td></td></tr>')
    return ('<div class="panel"><h3>Dürüst puan tablosu: Paired — Atcha b41 — Atölye tahtası (tahmin)</h3>'
            '<p class="small muted" style="max-width:860px;margin-bottom:14px">Paired ve b41 satırları araştırmadaki (§10.3) puanlarla aynıdır. <b>Atölye sütunu ölçüm değil, bu tahtadaki ekranlardan yapılan tahmindir</b>; '
            'hareket, durumlar, cihaz testi ve kontrast denetimi yapılmadığı için aralıklar geniştir. Hedef 100 değil: bu tahtadan beklenen yaklaşık 85; '
            '90 üstü için hareket, tüm durumlar ve erişilebilirlik denetimi gerekir.</p>'
            '<table style="border-collapse:collapse;width:100%;font:400 13.5px var(--font-sans)"><thead><tr class="cap" style="color:var(--ivory-3);text-align:right"><th style="text-align:left;padding-bottom:8px">Ölçüt</th><th>Ağ.</th><th>Paired</th><th>b41</th><th>Atölye (tahmin)</th><th>Δ b41</th><th style="text-align:left;padding-left:16px">Dayanak</th></tr></thead>'
            f'<tbody>{rows}</tbody></table>'
            '<div class="row" style="gap:36px;margin-top:22px;flex-wrap:wrap">'
            f'<div><div class="num-xl" style="font-size:54px;line-height:54px">{tot(4):.0f}</div><div class="cap muted">tahmin (Atölye)</div></div>'
            f'<div><div class="num-xl" style="font-size:54px;line-height:54px;opacity:.55">{tot(3):.0f}</div><div class="cap muted">Atcha b41</div></div>'
            f'<div><div class="num-xl" style="font-size:54px;line-height:54px;opacity:.55">{tot(2):.0f}</div><div class="cap muted">Paired</div></div></div></div>')


def facts():
    rows = [('Çifte özgü kukla sahne (kesim)', '0 (stok portre)', '24', '34 sahne + 12 mimik + 4 büst'),
            ('Konu madalyonu', 'Stok illüstrasyon', '32', '39 (her biri farklı poz)'),
            ('Özgün ikon', '—', '0 (Phosphor, 198 Material kullanımı)', '57 → ~130 gerekir'),
            ('Özgün nesne', '—', '99 Fluent Emoji (MIT)', '19 → ~100 gerekir'),
            ('Kilitli/premium rozetli satır (ücretsiz yüzeyde)', 'Hemen her satır', '0', '0'),
            ('Satır başına avatar', 'Çift avatar', 'Çift avatar', 'Çift avatar + sahne')]
    body = ''.join(f'<tr><td style="padding:9px 10px 9px 0">{a}</td><td class="muted">{b}</td><td class="muted">{c}</td><td style="color:var(--saffron)">{d}</td></tr>' for a, b, c, d in rows)
    return ('<div class="panel"><h3>Sayılabilir olgular</h3><table style="border-collapse:collapse;width:100%;font:400 13.5px var(--font-sans)">'
            '<thead><tr class="cap" style="color:var(--ivory-3);text-align:left"><th>Başlık</th><th>Paired</th><th>Atcha 1.0.9</th><th>Atölye</th></tr></thead>'
            f'<tbody>{body}</tbody></table></div>')


def foundations_html():
    return (colors() + typography() + components() + icon_panel() + object_panel() + avatar_panel() + medal_panel() + avatar_rules() + principles())


def compare_html():
    return scorecard() + facts()
