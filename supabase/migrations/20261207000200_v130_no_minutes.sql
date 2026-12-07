-- 1.3: journey and topic copy without minute or day counts.
-- Titles g_kesintisiz_dinleme / g_tatil_ilk_adim were already renamed in
-- v120_guides; this covers what was left.

update public.guides
   set title = title || $j${"tr": "Kısacık bir randevu"}$j$::jsonb,
       subtitle = subtitle || $j${"tr": "Romantik bir an için bütün bir akşam gerekmez; kısa ama tam bir an yeter."}$j$::jsonb
 where id = 'gb_ro_r8_bir_dakikalik_randevu';

update public.journeys set subtitle = subtitle || $j${"tr": "Dinlemekten onarıma, kısa ve sakin adımlar."}$j$::jsonb
 where id = 'j_yakinlasmak';
update public.journeys set subtitle = subtitle || $j${"tr": "Birbirinizde fark ettiğiniz emeği söze dökün."}$j$::jsonb
 where id = 'j_takdir';
update public.journeys set subtitle = subtitle || $j${"tr": "Hayallerden takvime, birlikte."}$j$::jsonb
 where id = 'j_gelecek';

update public.journey_steps set note = note || $j${"tr": "Önce sözü kesmeden dinleyin."}$j$::jsonb
 where journey_id = 'j_yakinlasmak' and day = 1;
