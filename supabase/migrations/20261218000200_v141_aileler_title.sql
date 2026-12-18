-- 1.4.1: the families topic is called "Aileler" in Turkish. "Kayınlar" is not
-- a word couples use, and it assumes a marriage. Only the Turkish title
-- changes; the other languages keep theirs.
update public.content_packs
   set title = title || '{"tr": "Aileler"}'::jsonb
 where id = 'kayin_aile';
