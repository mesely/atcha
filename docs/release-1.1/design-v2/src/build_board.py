import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from lib import *
import importlib, screens_core as sc, screens_more as sm, screens_bab as sb, panels as pn
css = open(os.path.join(os.path.dirname(__file__), 'atolye.css')).read()
ONLY = '''<script>(function(){var m=location.search.match(/only=([\\w-]+)/);if(!m)return;var id='f-'+m[1];
document.querySelectorAll('.fr').forEach(function(f){if(f.id!==id)f.remove()});
document.querySelectorAll('.b-head,.b-sec>h2,.b-sec>.lede,.panel,.cap-t,.cap-n').forEach(function(e){if(!e.closest('#'+id))e.remove()});
var fr=document.getElementById(id);if(fr){document.body.className='';document.body.style.cssText='margin:0;padding:0;background:#1b0610';var secs=document.querySelectorAll('.b-sec');secs.forEach(function(s){s.style.cssText='margin:0;padding:0';var fs=s.querySelector('.frames');if(fs)fs.style.cssText='display:block'});
fr.querySelectorAll('.cap-t,.cap-n').forEach(function(e){e.remove()})}})()</script>'''

NOTES = {
    'bugun-invite': "<b>Tek odak:</b> günün sorusu kâğıdı. Büstler kartın kenarından bakar; ikincil işler \u201cisterseniz\u201d başlığı altında. Emir, sayaç, kilit yok.",
    'bugun-waiting': "Cevap <b>kapalı zarfta</b>; \u201cacele yok\u201d. Kerem kartın üstünden bekler, ekranda tek eylem bile yok.",
    'bugun-partner': "\u201cKerem cevapladı\u201d: sıra <b>davet</b> olarak söylenir, suçlama olarak değil. Zarf nesnesi odağı taşır.",
    'bugun-done': "Üçü bitince sohbete davet. Figürler <b>sekme rafında</b> durur; \u201cBu Ay Biz hazır\u201d tek ince satır. Seri yok.",
    'answer': "Çizgili yazı kâğıdı; örnek cevap yok, yalnızca \u201cBirkaç cümle yeter\u201d ipucu. Selo yazarken kenardan bakar.",
    'reveal': "İki kâğıt, iki bant rengi, hafif eğim. Tepkiler ikon, sohbet başlatıcılar çip. <b>Birlikte açılış</b> hissi.",
    'kesfet-top': "<b>Tek \u201cSıradaki adım\u201d</b> kartı (kemer sahne + yıldız evresi) ve süre çipleri. \u201cNeden bu?\u201d her öneride görünür.",
    'kesfet-konular': "Konu karoları <b>madalyon + yıldız</b> (puan değil, birlikte kat edilen yol). Kısa oyunlar nesne karolu satırlar.",
    'kesfet-dates': "Yolculuklar kâğıt kartlar, buluşma fikirleri nesne plakaları, zaman kapsülü ayrı satır. Renk: çini sekmesi.",
    'konu': "Kemer sahne içinde çift; beş bağ evresi (Merak…Derinlik) bir not değil; oyunlar satır. Hepsi çini tonunda.",
    'sonuc': "\u201cBeş sorunun dördünde aynı yerdeydiniz\u201d: <b>uyum puanı yok</b>. Ayrıldığınız soru sohbete davet olur.",
    'konus-inbox': "Satır = konu nesnesi + son cümle + iki yüz. Üstte \u201cBu akşam\u201d daveti; fısıltı sahnesi kâğıdın kenarında.",
    'konus-thread': "Balonlar: kâğıt (o) ve gül (ben). Kucakta okuma sahnesi yazma alanının üstünde küçük bir ödül.",
    'konus-empty': "Boş durum <b>sahne</b> ile: battaniye altında çift. Tek bir davet düğmesi.",
    'gecmis': "Fotoğraf plakaları tarih etiketli; boş sayfa için albüm sahneli davet kartı.",
    'biz': "Gün sayısı + sahne + \u201cBu ay\u201d kartı: <b>hikâye</b> birikir. Yaklaşan tarihler altta.",
    'ayarlar': "Kâğıt profil kartı, renkli keçe satırlar. \u201cDestek ve güvenlik\u201d bu turda tasarlanmadı (karar bekliyor).",
    'onb-welcome': "Karşılama: kemer içinde çift, tek cümle, tek düğme.",
    'onb-invite': "Davet kâğıdı; çift kartın üstünden bakar. \u201cÖnce tek başıma bakayım\u201d çıkışı serbest.",
    'bab-hero': "Keşfet'te davet kartı: <b>altı kısa adım</b>, \u201cBu ay değil\u201d seçeneği ve önceki kartpostallar.",
    'bab-intro': "Karşılama: ilerleme çubuğu, tek cümle, \u201cSonra devam ederim\u201d.",
    'bab-scale': "1–5 keçe düğmeler, seçilen kâğıda yükselir; \u201cDoğru ya da yanlış yok\u201d. Eşin cevabı görünmez.",
    'bab-thanks': "Teşekkür: serbest yazı; <b>öneri çipleri</b> isteğe bağlı (\u201cİsterseniz…\u201d).",
    'bab-word': "Tek kelime, büyük serif. Kelime ay sonunda kartpostala yazılır.",
    'bab-wait': "Kapalı zarf; \u201cKerem yanıtlıyor 3/6\u201d bir ilerleme bilgisi, baskı değil.",
    'bab-reveal': "İki kelime yan yana; altta ikisini birleştiren sıcak bir cümle (puan yok).",
    'bab-topic': "Üç konu önerisi, <b>hiçbirini seçmeme</b> hakkı açıkça yazılı.",
    'bab-talk': "<b>Açık davet</b>: \u201cBir yere oturup konuşmak ister misiniz?\u201d Telefon talimatı, zamanlayıcı, kural yok. \u201cKonuştuk\u201d ile kapanır.",
    'kartpostal': "Ayın iki kelimesi + o ayın bir sahnesi; damga. \u201cSaklayın\u201d veya \u201cPaylaşın\u201d.",
    'deck': "Kartpostallarımız: yığın; en yeni üstte, öncekiler altta görünür.",
    'yearbook': "Yıl sonunda 8–12 kartpostal küçük bir kitapta toplanır.",
    'jest': "Açıkça yazılan isteklerden <b>küçük bir jest</b> önerisi; \u201cBaşka bir fikir\u201d ve \u201cBugün olmasın\u201d her zaman var.",
    'neden': "\u201cNeden bu?\u201d: önerinin kaynağı üç madde; \u201cBir not ya da puan değil\u201d.",
}

def fr(key, title, notes, ph):
    if notes == 'Not.': notes = NOTES.get(key, '')
    return f'<div class="fr" id="f-{key}">{ph}<div class="cap-t">{title}</div><div class="cap-n">{notes}</div></div>'

def section(title, lede, frames_html):
    return f'<section class="b-sec"><h2>{title}</h2><p class="lede">{lede}</p><div class="frames">{frames_html}</div></section>'

def build(path):
    importlib.reload(sc); importlib.reload(sm); importlib.reload(sb); importlib.reload(pn)
    secs = []
    secs.append('<header class="b-head"><span class="tag">CONCEPT — NOT IMPLEMENTED</span><h1>Atcha 1.1 — <i>Atölye</i> tasarım tahtası</h1>'
                '<p>Keçe zemin, kâğıt kartlar, kesik dikiş, bant. Emir yok, davet var. Hilo &amp; Selo gerçek çifte benzer; her uygun ekranda, çeşitli pozlarda ve kıyafetlerde. '
                'Aşağıda önce temeller, sonra ekranlar, en sonda dürüst puan tablosu. Hiçbir şey uygulamaya aktarılmadı.</p></header>')
    secs.append(section('Temeller', 'Renk, tipografi, malzeme, ikon, nesne, karakter ve ilkeler.', pn.foundations_html()))
    secs.append(section('Bugün', 'Günün çekirdek döngüsü.',
        fr('bugun-invite', 'Bugün — davet', 'Not.', sc.bugun_invite()) +
        fr('bugun-waiting', 'Bugün — beklerken', 'Not.', sc.bugun_waiting()) +
        fr('bugun-partner', 'Bugün — sıra sende', 'Not.', sc.bugun_partner_answered()) +
        fr('bugun-done', 'Bugün — tamam', 'Not.', sc.bugun_done()) +
        fr('answer', 'Cevap yazma', 'Not.', sc.answer_compose()) +
        fr('reveal', 'Cevaplar açıldı', 'Not.', sc.reveal())))
    secs.append(section('Açık tema', 'Aynı sistem, gündüz zemini: karakterler saydam kesim olduğu için aynı dosyalar iki temada da kullanılır.',
        fr('sun-bugun', 'Bugün — açık tema', 'Keçe yerine açık zemin; kâğıt, bant, dikiş ve sekme renkleri aynı. <b>Karakter dosyaları aynı</b>.', sc.bugun_invite().replace('class="phone"', 'class="phone sun"')) +
        fr('sun-kesfet', 'Keşfet — açık tema', 'Çini sekmesi aynı ton; yıldızlar ve çipler mürekkep renginde.', sc.kesfet_top().replace('class="phone"', 'class="phone sun"')) +
        fr('sun-konu', 'Konu sayfası — açık tema', 'Kemer sahne açık duvar tonunda; yazı koyu şarap.', sm.konu_page().replace('class="phone"', 'class="phone sun"'))))
    secs.append(section('Keşfet', 'Keşif.',
        fr('kesfet-top', 'Keşfet — üst', 'Not.', sc.kesfet_top()) +
        fr('kesfet-konular', 'Konular', 'Not.', sc.kesfet_scroll()) +
        fr('kesfet-dates', 'Birlikte', 'Not.', sc.kesfet_dates())))
    secs.append(section('Konu ve oyun', 'Konu sayfası ve oyun sonucu.',
        fr('konu', 'Konu sayfası', 'Not.', sm.konu_page()) +
        fr('sonuc', 'Oyun sonucu', 'Not.', sm.oyun_sonuc())))
    secs.append(section('Konuş', 'Konuşmalar.',
        fr('konus-inbox', 'Konuş — gelen kutusu', 'Not.', sm.konus_inbox()) +
        fr('konus-thread', 'Konuş — sohbet', 'Not.', sm.konus_thread()) +
        fr('konus-empty', 'Konuş — boş', 'Not.', sm.konus_empty())))
    secs.append(section('Geçmiş, Biz, Ayarlar', 'Birikenler.',
        fr('gecmis', 'Geçmiş', 'Not.', sm.gecmis()) +
        fr('biz', 'Biz', 'Not.', sm.biz_story()) +
        fr('ayarlar', 'Ayarlar', 'Not.', sm.ayarlar())))
    secs.append(section('Başlangıç', 'İlk karşılaşma.',
        fr('onb-welcome', 'Karşılama', 'Not.', sm.onb_welcome()) +
        fr('onb-invite', 'Davet', 'Not.', sm.onb_invite())))
    secs.append(section('Bu Ay Biz', 'Ayda bir kez: önce ayrı ayrı, sonra birlikte. Hiçbir adımda talimat yok; her cümle bir davet.',
        fr('bab-hero', 'Keşfet — davet kartı', 'Not.', sb.bab_hero()) +
        fr('bab-intro', 'Karşılama', 'Not.', sb.bab_intro()) +
        fr('bab-scale', 'Yakınlık', 'Not.', sb.bab_scale()) +
        fr('bab-thanks', 'Teşekkür', 'Not.', sb.bab_thanks()) +
        fr('bab-word', 'Tek kelime', 'Not.', sb.bab_word()) +
        fr('bab-wait', 'Kapalı zarf', 'Not.', sb.bab_wait()) +
        fr('bab-reveal', 'Açılış', 'Not.', sb.bab_reveal()) +
        fr('bab-topic', 'Konu seçimi', 'Not.', sb.bab_topic()) +
        fr('bab-talk', 'Konuşma daveti', 'Not.', sb.bab_talk())))
    secs.append(section('Kartpostal ve yıl', 'Ayın iki kelimesi ve bir sahnesi; yıl sonunda kitap.',
        fr('kartpostal', 'Kartpostal', 'Not.', sb.kartpostal()) +
        fr('deck', 'Kartpostallarımız', 'Not.', sb.kartpostal_deck()) +
        fr('yearbook', 'Yıl kitabı', 'Not.', sb.yearbook()) +
        fr('jest', 'Küçük jest', 'Not.', sb.jest()) +
        fr('neden', 'Neden bu?', 'Not.', sb.neden_bu())))
    secs.append(section('Karşılaştırma', 'Paired ile; dürüst ve tahmine dayalı.', pn.compare_html()))
    html = f'<!doctype html><html lang="tr"><meta charset="utf-8"><meta name="viewport" content="width=1400"><title>Atcha 1.1 — tasarım panosu (CONCEPT)</title><style>{css}</style><body class="board">{SVGDEFS}{"".join(secs)}{ONLY}</body></html>'
    open(path, 'w').write(html)

if __name__ == '__main__':
    build(os.path.join(os.path.dirname(__file__), '..', 'ATCHA_1.1_DESIGN_BOARD.html'))
    print('built')
