-- Atcha HS 1.0.5 — fixes after the first install (PROGRESS.md, 1.0.5 final).
--
-- 1. Tahmin Et is no longer offered (its past rounds stay readable); Bizim
--    Quizimiz is the last quiz family (its card is the wide one).
-- 2. Haftanın Düellosu, together and live: one bracket per couple and week.
--    It starts when both have joined; a round moves on only when both pick
--    the same side. Different picks stay open, both picks shown, until they
--    agree. (The 1.0.5 solo brackets in duel_runs are kept, unused.)
-- 3. 21:00 prime time: one gentle reminder when you have not opened any of
--    today's three yet (existing notifications, prefs, daily cap, dedupe).
-- 4. Turkish quality pass on the new 1.0.5 content (ids unchanged).
begin;

-- ─── 1 ──────────────────────────────────────────────────────────────────────
update public.game_types set is_active = false where id = 'guess';
update public.game_types set sort_order = 99 where id = 'bizim_quiz';

-- ─── 2 ──────────────────────────────────────────────────────────────────────
create table if not exists public.duel_matches (
  couple_id uuid not null references public.couples (id) on delete cascade,
  topic_id text not null references public.duel_topics (id),
  week date not null,
  state jsonb not null,
  joined uuid[] not null default '{}',
  picks jsonb not null default '{}'::jsonb,
  conflict boolean not null default false,
  finished_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key (couple_id, topic_id)
);
alter table public.duel_matches enable row level security;
revoke all on public.duel_matches from anon, authenticated;

-- What the caller sees: their own pick; the partner's only once both have
-- picked (so neither copies the other), and whether the partner picked.
create or replace function public.duel_match_json(p_match public.duel_matches) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'week', p_match.week,
    'topic', (select jsonb_build_object('id', t.id, 'title', t.title, 'tone', t.tone, 'options', to_jsonb(t.options))
              from duel_topics t where t.id = p_match.topic_id),
    'state', p_match.state,
    'joined_me', auth.uid() = any(p_match.joined),
    'joined_partner', exists (select 1 from unnest(p_match.joined) j where j <> auth.uid()),
    'my_pick', p_match.picks ->> auth.uid()::text,
    'partner_picked', exists (select 1 from jsonb_object_keys(p_match.picks) k where k <> auth.uid()::text),
    'partner_pick', case when (select count(*) from jsonb_object_keys(p_match.picks)) >= 2 then
      (select p_match.picks ->> k from jsonb_object_keys(p_match.picks) k where k <> auth.uid()::text limit 1) end,
    'conflict', p_match.conflict,
    'finished', p_match.finished_at is not null)
$$;
revoke all on function public.duel_match_json(public.duel_matches) from public, anon, authenticated;

create or replace function public.duel_join() returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_week date;
  v_topic text;
  v_order jsonb;
  m duel_matches;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  v_week := public.couple_week(v_couple);
  v_topic := public.duel_week_topic(v_couple, v_week);
  if v_topic is null then
    raise exception 'no_content' using errcode = 'P0001';
  end if;
  -- The same shuffled order for the couple, fixed for the week.
  select jsonb_agg(i order by md5(v_topic || ':' || v_week || ':' || i)) into v_order
  from generate_series(0, 63) i;
  insert into duel_matches (couple_id, topic_id, week, state)
  values (v_couple, v_topic, v_week, jsonb_build_object(
    'order', v_order, 'champion', v_order -> 0, 'next', 1, 'wins', '{}'::jsonb, 'lost_at', '{}'::jsonb))
  on conflict (couple_id, topic_id) do nothing;
  update duel_matches set joined = array(select distinct x from unnest(joined || v_uid) x), updated_at = now()
  where couple_id = v_couple and topic_id = v_topic
  returning * into m;
  return public.duel_match_json(m);
end $$;

create or replace function public.duel_pick(p_next integer, p_side text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_topic text;
  m duel_matches;
  v_state jsonb;
  v_next integer;
  v_champion integer;
  v_challenger integer;
  v_winner integer;
  v_loser integer;
  v_sides text[];
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or p_side not in ('leader', 'challenger') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  v_topic := public.duel_week_topic(v_couple, public.couple_week(v_couple));
  select * into m from duel_matches where couple_id = v_couple and topic_id = v_topic for update;
  if m.couple_id is null or cardinality(m.joined) < 2 or not (v_uid = any(m.joined)) then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  if m.finished_at is not null then
    raise exception 'already_finished' using errcode = 'P0001';
  end if;
  v_state := m.state;
  v_next := (v_state ->> 'next')::int;
  if p_next is distinct from v_next then
    -- A stale tap from an older round: nothing changes.
    return public.duel_match_json(m);
  end if;
  m.picks := m.picks || jsonb_build_object(v_uid::text, p_side);
  m.conflict := false;
  select array_agg(value) into v_sides from jsonb_each_text(m.picks);
  if cardinality(v_sides) >= 2 then
    if v_sides[1] = v_sides[2] then
      v_champion := (v_state ->> 'champion')::int;
      v_challenger := (v_state -> 'order' ->> v_next)::int;
      v_winner := case when v_sides[1] = 'leader' then v_champion else v_challenger end;
      v_loser := case when v_sides[1] = 'leader' then v_challenger else v_champion end;
      v_state := v_state
        || jsonb_build_object('champion', v_winner, 'next', v_next + 1)
        || jsonb_build_object('wins', (v_state -> 'wins') || jsonb_build_object(v_winner::text,
             coalesce((v_state -> 'wins' ->> v_winner::text)::int, 0) + 1))
        || jsonb_build_object('lost_at', (v_state -> 'lost_at') || jsonb_build_object(v_loser::text, v_next));
      m.state := v_state;
      m.picks := '{}'::jsonb;
      if v_next + 1 >= jsonb_array_length(v_state -> 'order') then
        m.finished_at := now();
      end if;
    else
      -- They differ: the round stays open, both picks shown, until they agree.
      m.conflict := true;
    end if;
  end if;
  update duel_matches set state = m.state, picks = m.picks, conflict = m.conflict,
    finished_at = m.finished_at, updated_at = now()
  where couple_id = m.couple_id and topic_id = m.topic_id
  returning * into m;
  return public.duel_match_json(m);
end $$;

create or replace function public.duel_match() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_topic text;
  m duel_matches;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  v_topic := public.duel_week_topic(v_couple, public.couple_week(v_couple));
  select * into m from duel_matches where couple_id = v_couple and topic_id = v_topic;
  if m.couple_id is null then
    return jsonb_build_object('topic', (select jsonb_build_object('id', t.id, 'title', t.title, 'tone', t.tone,
      'options', to_jsonb(t.options)) from duel_topics t where t.id = v_topic),
      'week', public.couple_week(v_couple), 'joined_me', false, 'joined_partner', false, 'finished', false);
  end if;
  return public.duel_match_json(m);
end $$;
revoke all on function public.duel_join(), public.duel_pick(integer, text), public.duel_match() from public, anon;
grant execute on function public.duel_join(), public.duel_pick(integer, text), public.duel_match() to authenticated;

-- ─── 3 ──────────────────────────────────────────────────────────────────────
create or replace function public.enqueue_scheduled_notifications() returns integer
language plpgsql security definer set search_path=public as $$
declare r record; v_day date; v_hour integer; v_item uuid; v_added integer:=0;
 v_main integer; v_evening integer; v_slot text; v_kind text; d record;
begin
 for r in select m.user_id,c.id,c.status,c.timezone,c.relationship_start,(now() at time zone c.timezone) local_now,
   coalesce(p.reminder_hour,20) reminder_hour
  from couples c join couple_members m on m.couple_id=c.id and m.left_at is null
  left join notification_prefs p on p.user_id=m.user_id
  where c.status in ('solo','active')
 loop
  v_day:=r.local_now::date;v_hour:=extract(hour from r.local_now)::integer;
  v_main:=least(greatest(r.reminder_hour,8),22);
  v_evening:=case when v_main<=17 then least(greatest(v_main+4,20),21) end;
  v_slot:=case when v_hour=v_main then 'main' when v_hour=v_evening then 'evening' end;
  if v_slot is not null and r.status='active' then
   select i.id into v_item from activities a join activity_items i on i.activity_id=a.id
    where a.couple_id=r.id and a.kind='daily' and a.day=v_day order by i.position limit 1;
   if v_item is not null
    and not exists(select 1 from answers where item_id=v_item and user_id=r.user_id)
    and not exists(select 1 from answers x join couple_members pm on pm.user_id=x.user_id
                   where x.item_id=v_item and pm.couple_id=r.id and pm.left_at is null and pm.user_id<>r.user_id)
    and public.habit_pushes_today(r.user_id,r.id,v_day)<2 then
    v_kind:=case when v_slot='evening' then 'daily_urgent' else 'gentle_reminder' end;
    perform public.enqueue_notification(r.user_id,v_kind,v_item,'daily-reminder:'||r.id||':'||v_day||':'||v_slot);
    v_added:=v_added+1;
   end if;
  end if;
  -- 21:00 prime time (when no other reminder slot is 21:00): one quiet
  -- invitation if you have not answered any of today's three yet.
  if v_hour=21 and v_slot is null and r.status='active' then
   select i.id into v_item from activities a join activity_items i on i.activity_id=a.id
    where a.couple_id=r.id and (a.daily_pick_day=v_day or (a.kind='daily' and a.day=v_day))
    order by (a.daily_slot='quiz') desc nulls last, i.position limit 1;
   if v_item is not null
    and not exists(select 1 from answers x join activity_items i on i.id=x.item_id
                   join activities a on a.id=i.activity_id
                   where x.user_id=r.user_id and a.couple_id=r.id
                     and (a.daily_pick_day=v_day or (a.kind='daily' and a.day=v_day)))
    and public.habit_pushes_today(r.user_id,r.id,v_day)<2 then
    perform public.enqueue_notification(r.user_id,'gentle_reminder',v_item,'prime-time:'||r.id||':'||v_day);
    v_added:=v_added+1;
   end if;
  end if;
  if v_hour=10 then
   for d in select id from important_dates where couple_id=r.id and
     (date=v_day or (recurring and to_char(date,'MM-DD')=to_char(v_day,'MM-DD') and date<v_day))
   loop
    perform public.enqueue_notification(r.user_id,'important_date',d.id,'important-date:'||d.id||':'||v_day);
   end loop;
   if r.relationship_start<v_day and to_char(r.relationship_start,'MM-DD')=to_char(v_day,'MM-DD') then
    perform public.enqueue_notification(r.user_id,'anniversary',null,'anniversary:'||r.id||':'||v_day);
   end if;
   for d in select plan_id,plan_date from saved_date_ideas
     where couple_id=r.id and plan_when='date' and remind and plan_date=v_day+1
   loop
    perform public.enqueue_notification(r.user_id,'date_plan_reminder',d.plan_id,'plan:'||d.plan_id||':'||d.plan_date);
   end loop;
  end if;
 end loop;
 return v_added;
end $$;
revoke all on function public.enqueue_scheduled_notifications() from public, anon, authenticated;

-- ─── 4 ──────────────────────────────────────────────────────────────────────
-- Modern, natural Turkish for 2026 couples; ids and formats unchanged.
update public.questions q set prompt = x.prompt::jsonb from (values
  ('v105_kk_sinirlar_01', '{"tr": "Birbirimizin telefonunu karıştırmak doğru değil.", "en": "Going through each other''s phones is not okay."}'),
  ('v105_kk_sinirlar_03', '{"tr": "Eski sevgiliyle sosyal medyada takipleşmek sorun değil.", "en": "Following an ex on social media is fine."}'),
  ('v105_kk_sinirlar_04', '{"tr": "Story''lerde birbirimizi paylaşmamız önemli.", "en": "Posting each other in stories matters."}'),
  ('v105_kk_sinirlar_05', '{"tr": "Arkadaşlarımla partnerim olmadan tatile gidebilirim.", "en": "I can go on holiday with friends without my partner."}'),
  ('v105_kk_kayin_aile_01', '{"tr": "Ailelerin ilişkimize karışmasına hiç sıcak bakmıyorum.", "en": "I do not like families getting involved in our relationship."}'),
  ('v105_kk_kayin_aile_03', '{"tr": "Ailemle yaşadığım gerginlikleri partnerime anlatırım.", "en": "I tell my partner about tension with my family."}'),
  ('v105_kk_kayin_aile_06', '{"tr": "Aile WhatsApp grubunda yazılanlar ilişkimizi etkilememeli.", "en": "What is said in the family WhatsApp group should not affect us."}'),
  ('v105_kk_iletisim_04', '{"tr": "Ciddi konular mesajla değil, yüz yüze konuşulmalı.", "en": "Serious things belong face to face, not in texts."}'),
  ('v105_kk_iletisim_06', '{"tr": "Bazen susmak, hemen cevap vermekten iyidir.", "en": "Sometimes silence beats an instant reply."}'),
  ('v105_kk_gelenek_degerler_01', '{"tr": "Planları hep erkeğin yapması gerekir.", "en": "The man should always make the plans."}'),
  ('v105_kk_gelenek_degerler_04', '{"tr": "İlk buluşmalarda hesabı erkeğin ödemesi gerekir.", "en": "The man should pay on early dates."}'),
  ('v105_kk_gelenek_degerler_05', '{"tr": "Bayramlarda iki aileyi de ziyaret etmek şart.", "en": "Visiting both families on holidays is a must."}'),
  ('v105_kk_para_hayat_01', '{"tr": "Birlikte yaşayan çiftlerin ortak bir hesabı olmalı.", "en": "Couples who live together should have a joint account."}'),
  ('v105_kk_para_hayat_04', '{"tr": "Kirayı gelire göre bölüşmek, yarı yarıya bölüşmekten daha adil.", "en": "Splitting rent by income is fairer than half and half."}'),
  ('v105_kk_dugun_nisan_03', '{"tr": "Nişan ve düğün gelenekleri bizim tarzımıza göre sadeleşebilir.", "en": "Engagement and wedding traditions can be simplified to fit us."}'),
  ('v105_kk_romantik_03', '{"tr": "Birlikteyken telefonlar masada değil, cepte kalmalı.", "en": "When we are together, phones stay in pockets."}'),
  ('v105_sy_gelenek_degerler_01', '{"tr": "Kız isteme günü yaklaşıyor ve kahveye tuz konup konmayacağı tartışılıyor. Sen ne dersin?", "en": "The asking-for-the-hand day is coming and everyone debates salt in the coffee. What do you say?"}'),
  ('v105_sy_gelenek_degerler_06', '{"tr": "Ailen yeni evinizin yedek anahtarını \"acil durum için\" istiyor. Ne yaparsın?", "en": "Your family asks for a spare key to your new home, \"for emergencies\". What do you do?"}'),
  ('v105_sy_kayin_aile_05', '{"tr": "Ailen hafta sonu planlarınızı sürekli aile grubunda soruyor. Ne yaparsın?", "en": "Your family keeps asking about your weekend plans in the family group. What do you do?"}')
) as x(id, prompt)
where q.id = x.id;

update public.questions set options = '[{"id":"a","label":{"tr":"Gelenek gelenektir, olsun"}},{"id":"b","label":{"tr":"Şakasına biraz"}},{"id":"c","label":{"tr":"Tuz yerine şekerle sürpriz"}},{"id":"d","label":{"tr":"Biz karar verelim, aileler değil"}}]'::jsonb
where id = 'v105_sy_gelenek_degerler_01';
update public.questions set options = '[{"id":"a","label":{"tr":"Veririm, güveniyorum"}},{"id":"b","label":{"tr":"Partnerimle konuşup birlikte karar veririz"}},{"id":"c","label":{"tr":"Kibarca hayır derim"}},{"id":"d","label":{"tr":"Yakın bir komşuya bırakmayı öneririm"}}]'::jsonb
where id = 'v105_sy_gelenek_degerler_06';
update public.questions set options = '[{"id":"a","label":{"tr":"Grupta kısa ve tatlı cevaplarım"}},{"id":"b","label":{"tr":"Partnerimle ortak bir cevap belirleriz"}},{"id":"c","label":{"tr":"Bazen hiç plan paylaşmam"}},{"id":"d","label":{"tr":"Bir hafta sonunu tamamen bize ayırırız"}}]'::jsonb
where id = 'v105_sy_kayin_aile_05';

update public.questions set options = '[{"id":"a","label":{"tr":"Battaniye ve dizi"}},{"id":"b","label":{"tr":"Kayak tatili"}}]'::jsonb,
  prompt = '{"tr": "Battaniye ve dizi ya da Kayak tatili?", "en": "Blanket and a series or a ski trip?"}'::jsonb
where id = 'v105_ht_bizim_evde_13';

notify pgrst, 'reload schema';
commit;
