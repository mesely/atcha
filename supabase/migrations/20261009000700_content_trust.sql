-- Content trust layer (PROGRESS.md WS2; docs/research/deep-research-2026-10 report 2).
--
-- * skip_daily_question: "Bu soruyu geç" / "Bize uygun değil" on the daily
--   question. Only before anyone has answered it, once per couple and day.
--   The item keeps its id and takes the next question in place; the skipped
--   question never returns to that couple. The reason is recorded for the
--   content editors, never the answer text (there is none yet).
-- * question_context: what "Bu soru neden burada?" shows for an item: its
--   construct, follow-up kind, review level and evidence sources. A reviewer
--   name is shown only when a real review was recorded. The risk tier stays
--   internal.
-- * Rounds and pack games take at most one R2 (sensitive) item per round.
-- * submit_answer takes the question the client answered (p_question). A
--   partner who still had the skipped question open, or an answer that waited
--   in the offline outbox, is refused with question_changed instead of being
--   stored against the replacement question. Older clients omit it.

create table public.question_skips (
  id bigint generated always as identity primary key,
  couple_id uuid not null references public.couples (id) on delete cascade,
  user_id uuid references auth.users (id) on delete set null,
  question_id text not null references public.questions (id) on delete cascade,
  reason text not null check (reason in ('skip', 'not_for_us')),
  day date not null,
  created_at timestamptz not null default now(),
  unique (couple_id, question_id)
);
create index question_skips_day on public.question_skips (couple_id, day);
alter table public.question_skips enable row level security;
-- No policies: written and read only through the functions below.

create or replace function public.pick_daily_question(p_couple uuid, p_day date default null) returns text
language sql stable security definer set search_path = public as $$
  with ctx as (
    select coalesce(p_day, public.couple_day(p_couple)) as day,
           (select c.status from couples c where c.id = p_couple) as status
  ), eligible as (
    select q.id, q.daily_rank, coalesce(q.presentation, 'question'::presentation_kind) as kind
    from questions q
    join content_packs p on p.id = q.pack_id
    cross join ctx
    where q.is_active and p.is_active and q.game_type_id is null and q.daily_rank is not null
      and (not p.is_premium or public.couple_is_premium(p_couple))
      and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
      and (coalesce(q.presentation, 'question'::presentation_kind) <> 'tiny_challenge' or ctx.status = 'active')
      -- A question the couple skipped or marked "not for us" does not come back.
      and not exists (select 1 from question_skips s where s.couple_id = p_couple and s.question_id = q.id)
  ), usage as (
    select i.question_id, max(i.created_at) as last_used
    from activity_items i join activities a on a.id = i.activity_id
    where a.couple_id = p_couple and a.kind = 'daily'
    group by i.question_id
  )
  select coalesce(
    (select e.id from eligible e left join usage u on u.question_id = e.id
     where e.daily_rank <= 14 and u.last_used is null
     order by e.daily_rank, e.id
     limit 1),
    (select e.id from eligible e left join usage u on u.question_id = e.id cross join ctx
     order by u.last_used is not null,
              e.kind <> public.daily_presentation_for(ctx.day),
              e.kind <> 'question',
              u.last_used nulls first, e.daily_rank, e.id
     limit 1))
$$;
revoke execute on function public.pick_daily_question(uuid, date) from public, anon, authenticated;

create or replace function public.ensure_daily_rounds(p_couple uuid, p_day date default null)
returns void
language plpgsql security definer set search_path = public as $$
declare
  v_day date := coalesce(p_day, public.couple_day(p_couple));
  v_premium boolean := coalesce(public.couple_is_premium(p_couple), false);
  v_flirty boolean := public.couple_allows_flirty(p_couple);
  v_slot text;
  v_prev_game text;
  v_game game_types;
  v_pack text;
  v_activity uuid;
  v_q record;
  v_pos integer;
  -- With flirty content allowed, one round a day is drawn from a flirty
  -- pack: the game on even days, the quiz on odd ones.
  v_flirty_slot text := case when v_flirty then
    case when (v_day - date '2026-01-01') % 2 = 0 then 'game' else 'quiz' end end;
begin
  if (select status from couples where id = p_couple) is distinct from 'active' then
    return;
  end if;
  -- One creator per couple and day; a concurrent request then finds the rows.
  perform pg_advisory_xact_lock(hashtextextended('daily_rounds:' || p_couple::text || ':' || v_day::text, 0));

  foreach v_slot in array array['quiz', 'game'] loop
    if exists (select 1 from activities where couple_id = p_couple and daily_pick_day = v_day
               and daily_slot = v_slot) then
      continue;
    end if;
    select a.game_type_id into v_prev_game
    from activities a
    where a.couple_id = p_couple and a.daily_slot = v_slot and a.daily_pick_day < v_day
    order by a.daily_pick_day desc limit 1;

    v_pack := null;
    select g.*, x.pack_id as pick_pack into v_q
    from game_types g
    join lateral (
      select q.pack_id
      from questions q join content_packs p on p.id = q.pack_id
      where q.game_type_id = g.id and q.is_active and p.is_active
        and (not p.is_premium or v_premium)
        and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      group by q.pack_id
      having count(*) >= 5
    ) x on true
    where g.is_active and g.category = v_slot
    order by
      -- The flirty slot prefers a flirty pack; the other slot avoids one.
      (case when v_slot is not distinct from v_flirty_slot
        then (select p.tone from content_packs p where p.id = x.pack_id) is distinct from 'flirty'
        else (select p.tone from content_packs p where p.id = x.pack_id) is not distinct from 'flirty' end),
      (g.id is not distinct from v_prev_game),
      (select max(a.created_at) from activities a
        where a.couple_id = p_couple and a.game_type_id = g.id and a.pack_id = x.pack_id) nulls first,
      md5(p_couple::text || ':' || v_day::text || ':' || v_slot || ':' || g.id || ':' || x.pack_id)
    limit 1;
    if not found then
      continue;
    end if;
    select * into v_game from game_types where id = v_q.id;
    v_pack := v_q.pick_pack;

    insert into activities (couple_id, kind, game_type_id, pack_id, daily_pick_day, daily_slot)
    values (p_couple, 'game', v_game.id, v_pack, v_day, v_slot)
    returning id into v_activity;

    v_pos := 0;
    for v_q in
      select r.id from (
        select q.id, q.risk, (q.format = 'text') as is_text, u.uses, u.last_used,
               md5(p_couple::text || ':' || v_day::text || ':' || q.id) as shuffle,
               row_number() over (partition by q.risk = 'R2'
                                  order by (q.format = 'text'), u.uses, u.last_used nulls first,
                                           md5(p_couple::text || ':' || v_day::text || ':' || q.id)) as nth
        from questions q join content_packs p on p.id = q.pack_id
        left join lateral (
          select count(*) as uses, max(i.created_at) as last_used
          from activity_items i where i.couple_id = p_couple and i.question_id = q.id
        ) u on true
        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
          and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      ) r
      -- At most one sensitive (R2) item per round.
      where r.risk is distinct from 'R2' or r.nth = 1
      order by r.is_text, r.uses, r.last_used nulls first, r.shuffle
      limit 5
    loop
      perform public.add_item(v_activity, p_couple, v_pos, v_q.id, v_game.mode, false);
      v_pos := v_pos + 1;
    end loop;
  end loop;
end $$;
revoke execute on function public.ensure_daily_rounds(uuid, date) from public, anon, authenticated;

create or replace function public.start_game(p_game_type text, p_pack text default null, p_client_id uuid default null)
returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_game game_types;
  v_pack content_packs;
  v_activity uuid;
  v_premium boolean;
  v_pos integer := 0;
  v_q record;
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
  select * into v_game from game_types where id = p_game_type and is_active;
  if v_game.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_premium := public.couple_is_premium(v_couple);
  if p_pack is not null then
    select * into v_pack from content_packs where id = p_pack and is_active;
    if v_pack.id is null then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    if v_pack.is_premium and not v_premium then
      raise exception 'premium_required' using errcode = 'P0001';
    end if;
    if v_pack.tone = 'flirty' and not public.couple_allows_flirty(v_couple) then
      raise exception 'tone_not_enabled' using errcode = 'P0001';
    end if;
  end if;
  if not v_premium and (
    select count(*) from activities
    where couple_id = v_couple and kind = 'game' and daily_pick_day is null
      and (created_at at time zone (select timezone from couples where id = v_couple))::date = public.couple_day(v_couple)
  ) >= public.free_games_per_day() then
    raise exception 'free_limit_reached' using errcode = 'P0001';
  end if;

  insert into activities (couple_id, kind, game_type_id, pack_id, client_id, created_by)
  values (v_couple, 'game', v_game.id, p_pack, p_client_id, v_uid)
  returning id into v_activity;

  for v_q in
    select r.id from (
      select q.id, q.risk, u.uses, u.last_used, x.shuffle,
             row_number() over (partition by q.risk = 'R2' order by u.uses, u.last_used nulls first, x.shuffle) as nth
      from questions q join content_packs p on p.id = q.pack_id
      left join lateral (
        select count(*) as uses, max(i.created_at) as last_used
        from activity_items i where i.couple_id = v_couple and i.question_id = q.id
      ) u on true
      cross join lateral (select random() as shuffle) x
      where q.is_active and p.is_active and q.game_type_id = v_game.id
        and (p_pack is null or q.pack_id = p_pack)
        and (not p.is_premium or v_premium)
        and (q.tone <> 'flirty' or public.couple_allows_flirty(v_couple))
    ) r
    -- At most one sensitive (R2) item per round.
    where r.risk is distinct from 'R2' or r.nth = 1
    order by r.uses, r.last_used nulls first, r.shuffle
    limit v_game.round_size
  loop
    perform public.add_item(v_activity, v_couple, v_pos, v_q.id, v_game.mode, v_game.mode = 'predict');
    v_pos := v_pos + 1;
  end loop;

  if v_pos = 0 then
    raise exception 'no_content' using errcode = 'P0001';
  end if;
  perform public.notify_partner('game_started', (select id from activity_items where activity_id = v_activity and position = 0));
  return v_activity;
end $$;
revoke execute on function public.start_game(text, text, uuid) from public, anon;
grant execute on function public.start_game(text, text, uuid) to authenticated;

create or replace function public.skip_daily_question(p_item uuid, p_reason text default 'skip')
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_item activity_items;
  v_activity activities;
  v_day date;
  v_next text;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_reason not in ('skip', 'not_for_us') then
    raise exception 'invalid_reason' using errcode = '22023';
  end if;
  select * into v_item from activity_items where id = p_item and couple_id = v_couple for update;
  if v_item.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select * into v_activity from activities where id = v_item.activity_id;
  v_day := public.couple_day(v_couple);
  if v_activity.kind <> 'daily' or v_activity.day <> v_day then
    raise exception 'not_today' using errcode = 'P0001';
  end if;
  if exists (select 1 from answers where item_id = p_item) then
    raise exception 'already_answered' using errcode = 'P0001';
  end if;
  if exists (select 1 from question_skips where couple_id = v_couple and day = v_day) then
    raise exception 'skip_limit' using errcode = 'P0001';
  end if;

  insert into question_skips (couple_id, user_id, question_id, reason, day)
  values (v_couple, v_uid, v_item.question_id, p_reason, v_day)
  on conflict (couple_id, question_id) do nothing;
  insert into analytics_events (user_id, couple_id, name, props)
  values (v_uid, v_couple, case p_reason when 'skip' then 'question_skipped' else 'content_not_for_us' end,
          jsonb_build_object('question_id', v_item.question_id));

  v_next := public.pick_daily_question(v_couple, v_day);
  if v_next is null or v_next = v_item.question_id then
    raise exception 'no_content' using errcode = 'P0001';
  end if;
  update activity_items i
  set question_id = q.id, pack_id = q.pack_id, format = q.format, prompt = q.prompt, options = q.options,
      scale_labels = q.scale_labels, tone = q.tone, presentation = coalesce(q.presentation, 'question')
  from questions q
  where i.id = p_item and q.id = v_next;
  update activities set pack_id = (select pack_id from questions where id = v_next) where id = v_activity.id;
  return jsonb_build_object('item_id', p_item, 'question_id', v_next);
end $$;
revoke execute on function public.skip_daily_question(uuid, text) from public, anon;
grant execute on function public.skip_daily_question(uuid, text) to authenticated;

create or replace function public.question_context(p_item uuid)
returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'construct', q.construct,
    'followup_type', q.followup_type,
    'review_level', q.review_level,
    -- A name only when someone actually reviewed it.
    'reviewed_by', case when q.reviewed_at is not null and q.review_level <> 'editorial' then q.reviewed_by end,
    'evidence', coalesce((
      select jsonb_agg(jsonb_build_object('id', e.id, 'citation', e.citation, 'url', e.url, 'grade', e.grade,
                                          'shows', e.shows, 'limits', e.limits) order by e.grade, e.id)
      from evidence_sources e where e.id = any(q.evidence_ids)), '[]'::jsonb))
  from activity_items i join questions q on q.id = i.question_id
  where i.id = p_item and i.couple_id = public.my_couple_id()
$$;
revoke execute on function public.question_context(uuid) from public, anon;
grant execute on function public.question_context(uuid) to authenticated;

-- Same body as 20261008000200, plus the p_question guard.
drop function public.submit_answer(uuid, jsonb, jsonb, uuid);
create function public.submit_answer(
  p_item uuid, p_value jsonb, p_prediction jsonb default null, p_client_id uuid default null,
  p_question text default null
) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_item activity_items;
  v_existing answers;
  v_value jsonb;
  v_prediction jsonb;
  v_client uuid := coalesce(p_client_id, gen_random_uuid());
  v_count integer;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;

  -- Idempotent retry: the same client_id returns the current state unchanged.
  select * into v_existing from answers where client_id = v_client;
  if v_existing.id is not null then
    if v_existing.user_id <> v_uid or v_existing.item_id <> p_item or not public.is_couple_member(v_existing.couple_id) then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    return public.item_status(v_existing.item_id);
  end if;

  select * into v_item from activity_items where id = p_item for update;
  if v_item.id is null or not public.is_couple_member(v_item.couple_id) then
    -- Same error for "does not exist" and "not yours": no ID probing.
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  -- The daily question was skipped after this answer was written.
  if p_question is not null and v_item.question_id is distinct from p_question then
    raise exception 'question_changed' using errcode = 'P0001';
  end if;

  v_value := public.normalize_answer(v_item.format, v_item.options, p_value);
  if p_prediction is not null and jsonb_typeof(p_prediction) <> 'null' then
    if not v_item.allow_prediction then
      raise exception 'invalid_answer' using errcode = '22023';
    end if;
    v_prediction := public.normalize_answer(v_item.format, v_item.options, p_prediction);
  end if;

  if v_item.revealed_at is not null or public.is_item_revealed(v_item.id) then
    raise exception 'already_revealed' using errcode = 'P0001';
  end if;

  insert into answers (item_id, couple_id, user_id, value, prediction, client_id)
  values (v_item.id, v_item.couple_id, v_uid, v_value, v_prediction, v_client)
  on conflict (item_id, user_id) do update
    set value = excluded.value, prediction = coalesce(excluded.prediction, answers.prediction),
        client_id = excluded.client_id, updated_at = now();

  v_count := public.item_answer_count(v_item.id);
  if v_count >= 2 then
    update activity_items set revealed_at = now() where id = v_item.id;
    update activities a set completed_at = now()
      where a.id = v_item.activity_id and a.completed_at is null
        and not exists (select 1 from activity_items i where i.activity_id = a.id and i.revealed_at is null);
    perform public.notify_partner('reveal_ready', v_item.id);
    perform public.notify_user(v_uid, 'reveal_ready', v_item.id, true);
  else
    perform public.notify_partner('partner_answered', v_item.id);
  end if;

  return public.item_status(v_item.id);
end $$;
revoke execute on function public.submit_answer(uuid, jsonb, jsonb, uuid, text) from public, anon;
grant execute on function public.submit_answer(uuid, jsonb, jsonb, uuid, text) to authenticated;
