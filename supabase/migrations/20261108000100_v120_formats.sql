-- Atcha HS 1.2 — Neşter: game formats, a support topic and two new constructs.
-- Why: docs/release-1.2/ATCHA_1.2_NESTER.md §0, §2, §3, §4.
--
--   * Two constructs the bank never named: `support` (dyadic coping, safe haven; Falconier et al.
--     2015) and `autonomy` (one's own space; Deci et al. 2006).
--   * "Ne Kadar Benziyoruz?" is now "Yan Yana": similarity is not compatibility (Joel et al. 2020;
--     Dyrenforth et al. 2010). Same id (`predict`), so history and topic bonds stay.
--   * "Kırmızı/Yeşil Bayrak" retires; "Bize Göre" sets a shared norm instead of judging a person
--     (three answers: Bize uyar · Konuşalım · Bize göre değil).
--   * "Fark Ettim" (three cards, appreciation that puts "you" in "thank you"; Algoe et al. 2016) and
--     "Merdiven" (five cards that climb from light to meaningful; Aron et al. 1997, Sprecher et al.
--     2013, Kardas et al. 2022). A Merdiven round is put in depth order when it is created.
--   * "Yanımda": a free topic for stress and support.
--   * Bizim Quizimiz asks you to recall only light, low-risk answers (Simpson et al. 2003).
begin;

-- ─── constructs ──────────────────────────────────────────────────────────────
alter table public.questions drop constraint if exists questions_construct_check;
alter table public.questions add constraint questions_construct_check check (construct in (
  'curiosity', 'self_disclosure', 'responsiveness', 'capitalization', 'appreciation',
  'self_expansion', 'empathic_accuracy', 'repair', 'sexual_communication', 'shared_meaning',
  'family_boundaries', 'play', 'support', 'autonomy'));

-- ─── evidence ledger: the sources the new items lean on ─────────────────────
insert into public.evidence_sources (id, citation, doi, url, grade, shows, limits) values
  ('falconier_2015', 'Falconier, M. K., Jackson, J. B., Hilpert, P. ve Bodenmann, G. (2015). Dyadic coping and relationship satisfaction: A meta-analysis. Clinical Psychology Review, 42, 28-46.',
   '10.1016/j.cpr.2015.07.002', 'https://doi.org/10.1016/j.cpr.2015.07.002', 'A',
   '{"tr": "Stresle birlikte baş etmek, ilişki doyumuyla en güçlü ilişkili şeylerden biri (72 örneklem).", "en": "Coping with stress together is one of the strongest correlates of relationship satisfaction (72 samples)."}',
   '{"tr": "Çoğu çalışma kesitsel ve öz-bildirime dayalı; neden-sonuç göstermez.", "en": "Most studies are cross-sectional self-reports; they do not show cause and effect."}'),
  ('algoe_2016', 'Algoe, S. B., Kurtz, L. E. ve Hilaire, N. M. (2016). Putting the "you" in "thank you". Social Psychological and Personality Science, 7(7), 658-666.',
   '10.1177/1948550616651681', 'https://doi.org/10.1177/1948550616651681', 'B',
   '{"tr": "Teşekkürde karşındakinin iyi bir yanını söylemek, yalnızca kendi faydanı anlatmaktan daha çok yakınlık hissettiriyor.", "en": "Praising the other person when thanking them builds more closeness than describing only your own benefit."}',
   '{"tr": "Kısa süreli gözlem çalışmaları; uzun vadeli etki ölçülmedi.", "en": "Short observational studies; long-term effects were not measured."}'),
  ('kardas_2022', 'Kardas, M., Kumar, A. ve Epley, N. (2022). Overly shallow?: Miscalibrated expectations create a barrier to deeper conversation. JPSP, 122(3), 367-398.',
   '10.1037/pspa0000281', 'https://doi.org/10.1037/pspa0000281', 'B',
   '{"tr": "İnsanlar derin sohbetin ne kadar iyi geleceğini küçümsüyor; denediklerinde beklediklerinden daha bağlı hissediyorlar.", "en": "People underestimate how good deep conversation feels; when they try it they feel more connected than expected."}',
   '{"tr": "Çoğunlukla yabancılarla yapılmış deneyler.", "en": "Mostly experiments between strangers."}'),
  ('sprecher_2013', 'Sprecher, S., Treger, S. ve Wondra, J. D. (2013). Taking turns: Reciprocal self-disclosure promotes liking in initial interactions. JESP, 49(5), 860-866.',
   '10.1016/j.jesp.2013.03.017', 'https://doi.org/10.1016/j.jesp.2013.03.017', 'B',
   '{"tr": "Sırayla açılmak, tek taraflı anlatmaktan daha çok yakınlık ve sevgi doğuruyor.", "en": "Taking turns to open up builds more closeness and liking than one-sided telling."}',
   '{"tr": "İlk tanışma deneyleri; yerleşik çiftlerde test edilmedi.", "en": "First-meeting experiments; not tested in established couples."}'),
  ('girme_2015', 'Girme, Y. U., Overall, N. C., Simpson, J. A. ve Fletcher, G. J. O. (2015). "All or nothing": Attachment avoidance and the curvilinear effects of partner support. JPSP, 108(3), 450-475.',
   '10.1037/a0038866', 'https://doi.org/10.1037/a0038866', 'B',
   '{"tr": "Desteğin dozu ve türü önemli: kimi zaman az ve doğru destek, çok destekten daha iyi geliyor.", "en": "The dose and kind of support matter: sometimes a little of the right support helps more than a lot."}',
   '{"tr": "Yeni Zelanda örneklemleri; kişiye göre değişir.", "en": "New Zealand samples; it differs between people."}'),
  ('park_2019', 'Park, Y., Impett, E. A., MacDonald, G. ve Lemay, E. P. (2019). Saying "thank you": Partners'' expressions of gratitude protect relationship satisfaction and commitment from the harmful effects of attachment insecurity. JPSP, 117(4), 773-806.',
   '10.1037/pspi0000178', 'https://doi.org/10.1037/pspi0000178', 'B',
   '{"tr": "Eşin teşekkür etmesi, güvensizlik hissinin ilişkiye zararını hafifletiyor.", "en": "A partner''s thanks softens the harm insecurity does to the relationship."}',
   '{"tr": "Korelasyonel ve günlük kayıt çalışmaları.", "en": "Correlational and diary studies."}'),
  ('coulter_2013', 'Coulter, K. ve Malouff, J. M. (2013). Effects of an intervention designed to enhance romantic relationship excitement: A randomized-control trial. Couple and Family Psychology, 2(1), 34-44.',
   '10.1037/a0031719', 'https://doi.org/10.1037/a0031719', 'B',
   '{"tr": "Dört hafta boyunca birlikte yeni ve heyecanlı şeyler yapan çiftlerde heyecan ve memnuniyet arttı.", "en": "Couples who did new, exciting things together for four weeks reported more excitement and satisfaction."}',
   '{"tr": "Tek bir deneme; uzun vadeli takip sınırlı.", "en": "A single trial; long-term follow-up is limited."}'),
  ('drigotas_1999', 'Drigotas, S. M., Rusbult, C. E., Wieselquist, J. ve Whitton, S. W. (1999). Close partner as sculptor of the ideal self. JPSP, 77(2), 293-323.',
   '10.1037/0022-3514.77.2.293', 'https://doi.org/10.1037/0022-3514.77.2.293', 'B',
   '{"tr": "Eşin, kişinin olmak istediği hâline destek olması hem kişiyi hem ilişkiyi besliyor.", "en": "A partner who supports who you want to become helps both you and the relationship."}',
   '{"tr": "ABD örneklemleri; çoğunlukla öz-bildirim.", "en": "US samples; mostly self-report."}'),
  ('deci_2006', 'Deci, E. L., La Guardia, J. G., Moller, A. C., Scheiner, M. J. ve Ryan, R. M. (2006). On the benefits of giving as well as receiving autonomy support. PSPB, 32(3), 313-327.',
   '10.1177/0146167205282148', 'https://doi.org/10.1177/0146167205282148', 'B',
   '{"tr": "Birbirinin kendi alanına ve seçimlerine saygı göstermek, iki taraf için de iyi geliyor.", "en": "Respecting each other''s own space and choices is good for both sides."}',
   '{"tr": "Yakın arkadaşlıklar üzerine; çiftlere genelleme bir çıkarım.", "en": "About close friendships; applying it to couples is an inference."}'),
  ('neff_2009', 'Neff, L. A. ve Karney, B. R. (2009). Stress and reactivity to daily relationship experiences. JPSP, 97(3), 435-450.',
   '10.1037/a0015663', 'https://doi.org/10.1037/a0015663', 'B',
   '{"tr": "Dışarıdan gelen stres, günlük küçük olaylara tepkimizi büyütebiliyor; önce stresi konuşmak işe yarayabilir.", "en": "Outside stress can magnify how we react to small daily events; talking about the stress first may help."}',
   '{"tr": "Yeni evli ABD çiftleri.", "en": "US newlywed couples."}'),
  ('lambert_2011', 'Lambert, N. M. ve Fincham, F. D. (2011). Expressing gratitude to a partner leads to more relationship maintenance behavior. Emotion, 11(1), 52-60.',
   '10.1037/a0021557', 'https://doi.org/10.1037/a0021557', 'B',
   '{"tr": "Eşe minnetini söylemek, ilişkiyi besleyen davranışları artırıyor.", "en": "Telling a partner you are grateful increases the behaviours that keep a relationship going."}',
   '{"tr": "Üniversite öğrencisi örneklemleri.", "en": "University student samples."}')
on conflict (id) do nothing;

-- ─── game families ───────────────────────────────────────────────────────────
update public.game_types set
  title = title || '{"tr": "Yan Yana", "en": "Side by Side"}'::jsonb,
  subtitle = subtitle || '{"tr": "Beş soru. İkiniz de kendinizi anlatın, sonra yan yana okuyun: farklar en güzel sohbetler.", "en": "Five questions. Each of you answers for yourself, then read them side by side: the differences make the best conversations."}'::jsonb
where id = 'predict';

update public.game_types set is_active = false where id in ('red_green', 'guess');

-- Bizim Quizimiz is not a memory exam (Sened et al. 2017; Simpson et al. 2003): the subtitle stops asking
-- "how much do you remember?".
update public.game_types set subtitle = subtitle || '{"tr": "Sorular sizden: eski cevaplarınız ve anılarınız. Hatırladıklarınız da unuttuklarınız da yeni bir sohbet.", "en": "Made of you: your past answers and memories. What you remember and what you forgot both start a new conversation."}'::jsonb
where id = 'bizim_quiz';

insert into public.game_types (id, title, subtitle, mode, round_size, sort_order, is_active, category) values
  ('bize_gore', '{"tr": "Bize Göre", "en": "Our Way"}'::jsonb,
   '{"tr": "Beş durum. Her biri bize uyar mı, konuşalım mı, yoksa bize göre değil mi? Kuralları siz koyarsınız.", "en": "Five situations. Does each suit us, should we talk, or is it not for us? You set the rules."}'::jsonb,
   'match', 5, 40, true, 'game'),
  ('fark_ettim', '{"tr": "Fark Ettim", "en": "I Noticed"}'::jsonb,
   '{"tr": "Üç kart. Onda fark ettiğin güzel bir şeyi ve bunun onun hakkında ne söylediğini yaz.", "en": "Three cards. Write something good you noticed in them and what it says about them."}'::jsonb,
   'match', 3, 16, true, 'quiz'),
  ('merdiven', '{"tr": "Merdiven", "en": "The Ladder"}'::jsonb,
   '{"tr": "Beş basamak. Hafif başlar, her basamakta biraz daha derine iner. Acele yok.", "en": "Five steps. It starts light and goes a little deeper with each step. No hurry."}'::jsonb,
   'match', 5, 55, true, 'game')
on conflict (id) do update set title = excluded.title, subtitle = excluded.subtitle, mode = excluded.mode,
  round_size = excluded.round_size, sort_order = excluded.sort_order, is_active = excluded.is_active,
  category = excluded.category;

-- A Merdiven round climbs: whatever creates it (start_game, the daily rounds), its items are put
-- in depth order when the transaction commits. Positions are rewritten in two steps because
-- (activity_id, position) is unique.
create or replace function public.order_ladder_items() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select game_type_id from activities where id = new.activity_id) is distinct from 'merdiven' then
    return null;
  end if;
  update activity_items set position = position + 1000 where activity_id = new.activity_id and position < 1000;
  update activity_items i set position = r.n
  from (select x.id, (row_number() over (order by coalesce(q.depth, 2), x.position) - 1)::smallint as n
        from activity_items x left join questions q on q.id = x.question_id
        where x.activity_id = new.activity_id) r
  where i.id = r.id;
  return null;
end $$;
revoke all on function public.order_ladder_items() from public, anon, authenticated;
drop trigger if exists activity_items_ladder on public.activity_items;
create constraint trigger activity_items_ladder after insert on public.activity_items
  deferrable initially deferred for each row execute function public.order_ladder_items();

-- ─── Yanımda ─────────────────────────────────────────────────────────────────
insert into public.content_packs (id, title, description, tone, is_premium, sort_order, is_active, art,
                                  requires_intimate, locales, intimacy_tier) values
  ('yanimda', '{"tr": "Yanımda", "en": "By My Side"}'::jsonb,
   '{"tr": "Zor günler, yorgun haftalar, dışarıdan gelen stres: birbirinize en çok neyin iyi geldiğini bulmak için.", "en": "Hard days, tiring weeks, stress from outside: finding what helps each of you most."}'::jsonb,
   'deep', false, 168, true, 'tea', false, array['tr'], 0)
on conflict (id) do nothing;

-- ─── Bizim Quizimiz: recall only what is light ───────────────────────────────
-- Accuracy about a partner is a weak goal and can hurt on threatening content (Simpson et al.
-- 2003; Sened et al. 2017): the quiz only re-uses answers to light, low-risk, non-intimate
-- catalogue questions (never a custom question, whose content is unknown).
create or replace function public.quiz_safe_question(p_question text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from questions q join content_packs p on p.id = q.pack_id
    where q.id = p_question and q.risk = 'R0' and coalesce(q.depth, 1) <= 2
      and p.intimacy_tier = 0 and q.tone <> 'flirty')
$$;
revoke all on function public.quiz_safe_question(text) from public, anon, authenticated;

create or replace function public.start_our_quiz(p_client_id uuid default null) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_activity uuid;
  v_item uuid;
  v_pos integer := 0;
  v_r record;
  v_names jsonb;
  v_months text[] := array['Ocak','Şubat','Mart','Nisan','Mayıs','Haziran','Temmuz','Ağustos','Eylül','Ekim','Kasım','Aralık'];
  v_month int;
  v_opts jsonb;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_activity := public.claim_activity_key(p_client_id, v_couple, 'game');
  if v_activity is not null then
    return v_activity;
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;

  insert into activities (couple_id, kind, game_type_id, pack_id, client_id, created_by)
  values (v_couple, 'game', 'bizim_quiz', null, p_client_id, v_uid)
  returning id into v_activity;

  -- a) "Hatırlıyor musun?": a structured answer one of you gave before. The
  --    person it is about answers again, the other one guesses; the key is
  --    the original answer. Two per person at most, freshest first.
  for v_r in
    select * from (
      select i.id, i.prompt, i.options, i.format, x.user_id, x.value,
             row_number() over (partition by x.user_id order by md5(i.id::text || v_activity::text)) as n
      from activity_items i
      join answers x on x.item_id = i.id
      join activities a on a.id = i.activity_id
      where i.couple_id = v_couple and i.revealed_at is not null and i.format in ('choice', 'binary')
        and a.game_type_id is distinct from 'bizim_quiz'
        and public.quiz_safe_question(i.question_id)
        and i.revealed_at > now() - interval '120 days'
    ) s where s.n <= 2
    order by md5(s.id::text || v_activity::text)
    limit 3
  loop
    insert into activity_items (activity_id, couple_id, position, format, mode, prompt, options, tone,
                                target_user, prompt_other)
    values (v_activity, v_couple, v_pos, v_r.format, 'match',
      jsonb_build_object('tr', 'Hatırlıyor musun? “' || (v_r.prompt ->> 'tr') || '” sorusuna ne demiştin?',
                         'en', 'Remember? What did you say to “' || coalesce(v_r.prompt ->> 'en', v_r.prompt ->> 'tr') || '”?'),
      v_r.options, 'light', v_r.user_id,
      jsonb_build_object('tr', 'Bunu biliyor musun? “' || (v_r.prompt ->> 'tr') || '” sorusuna partnerin ne demişti?',
                         'en', 'Do you know? What did your partner say to “' || coalesce(v_r.prompt ->> 'en', v_r.prompt ->> 'tr') || '”?'))
    returning id into v_item;
    insert into item_keys (item_id, couple_id, value) values (v_item, v_couple, v_r.value);
    v_pos := v_pos + 1;
  end loop;

  -- b) "Bu cevap kimin?": an open answer you both already read.
  select coalesce(jsonb_agg(jsonb_build_object('id', m.user_id::text,
           'label', jsonb_build_object('tr', coalesce(nullif(btrim(p.display_name), ''), 'Biri'))) order by m.user_id), '[]'::jsonb)
    into v_names
  from couple_members m left join profiles p on p.id = m.user_id
  where m.couple_id = v_couple and m.left_at is null;
  if jsonb_array_length(v_names) = 2 then
    for v_r in
      select i.prompt, x.user_id, x.value ->> 'text' as body
      from activity_items i join answers x on x.item_id = i.id
      where i.couple_id = v_couple and i.revealed_at is not null and i.format = 'text'
        and public.quiz_safe_question(i.question_id)
        and char_length(x.value ->> 'text') between 8 and 160
      order by md5(i.id::text || x.user_id::text || v_activity::text)
      limit 1
    loop
      insert into activity_items (activity_id, couple_id, position, format, mode, prompt, options, tone)
      values (v_activity, v_couple, v_pos, 'choice', 'match',
        jsonb_build_object('tr', '“' || v_r.body || '” — bu cevap kimin? (' || (v_r.prompt ->> 'tr') || ')',
                           'en', '“' || v_r.body || '” — whose answer is this? (' || coalesce(v_r.prompt ->> 'en', v_r.prompt ->> 'tr') || ')'),
        v_names, 'light')
      returning id into v_item;
      insert into item_keys (item_id, couple_id, value) values (v_item, v_couple, jsonb_build_object('choice', v_r.user_id::text));
      v_pos := v_pos + 1;
    end loop;
  end if;

  -- c) "Hangi ay?": one of your memories.
  for v_r in
    select m.title, m.happened_on from memories m
    where m.couple_id = v_couple
    order by md5(m.id::text || v_activity::text) limit 1
  loop
    v_month := extract(month from v_r.happened_on)::int;
    select jsonb_agg(jsonb_build_object('id', o::text, 'label', jsonb_build_object('tr', v_months[o])) order by o)
      into v_opts
    from (select v_month as o union
          select o from (select ((v_month - 1 + k) % 12) + 1 as o from unnest(array[2, 5, 9]) k) z) s;
    insert into activity_items (activity_id, couple_id, position, format, mode, prompt, options, tone)
    values (v_activity, v_couple, v_pos, 'choice', 'match',
      jsonb_build_object('tr', '“' || v_r.title || '” anımız hangi ayda?', 'en', 'Which month is our memory “' || v_r.title || '”?'),
      v_opts, 'light')
    returning id into v_item;
    insert into item_keys (item_id, couple_id, value) values (v_item, v_couple, jsonb_build_object('choice', v_month::text));
    v_pos := v_pos + 1;
  end loop;

  -- Top up from older structured answers when the recent window was short.
  if v_pos < 5 then
    for v_r in
      select i.id, i.prompt, i.options, i.format, x.user_id, x.value
      from activity_items i join answers x on x.item_id = i.id
      join activities a on a.id = i.activity_id
      where i.couple_id = v_couple and i.revealed_at is not null and i.format in ('choice', 'binary')
        and a.game_type_id is distinct from 'bizim_quiz'
        and public.quiz_safe_question(i.question_id)
        and not exists (select 1 from activity_items q where q.activity_id = v_activity
                        and q.prompt ->> 'tr' like '%' || (i.prompt ->> 'tr') || '%')
      order by md5(i.id::text || x.user_id::text || v_activity::text)
      limit 5 - v_pos
    loop
      insert into activity_items (activity_id, couple_id, position, format, mode, prompt, options, tone,
                                  target_user, prompt_other)
      values (v_activity, v_couple, v_pos, v_r.format, 'match',
        jsonb_build_object('tr', 'Hatırlıyor musun? “' || (v_r.prompt ->> 'tr') || '” sorusuna ne demiştin?'),
        v_r.options, 'light', v_r.user_id,
        jsonb_build_object('tr', 'Bunu biliyor musun? “' || (v_r.prompt ->> 'tr') || '” sorusuna partnerin ne demişti?'))
      returning id into v_item;
      insert into item_keys (item_id, couple_id, value) values (v_item, v_couple, v_r.value);
      v_pos := v_pos + 1;
    end loop;
  end if;

  if v_pos < 3 then
    -- Not enough shared history yet: nothing is created.
    raise exception 'no_content' using errcode = 'P0001';
  end if;
  perform public.notify_partner('game_started', (select id from activity_items where activity_id = v_activity and position = 0));
  return v_activity;
end $$;

commit;
