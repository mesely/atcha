-- d_235 is a tiny challenge: the client splits its prompt at "Sonra yaz:"
-- into the challenge and the line both partners reveal. 20261008000600 kept
-- the meaning but dropped the marker, so the card fell back to plain text.
-- Turkish only; id, English and every other column stay.
update public.questions
set prompt = jsonb_set(prompt, '{tr}', to_jsonb('Bugün "yaz" kelimesini (mevsim olanı) duyunca aklınıza ilk geleni birbirinize söyleyin. Sonra yaz: Aklına ne geldi?'::text))
where id = 'd_235';
