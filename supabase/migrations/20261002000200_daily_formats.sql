-- Daily rotation: Today shows varied formats, not the same card every day.
--
--   questions.presentation      how a daily item is framed (presentation_kind).
--                               Only daily-pool questions carry one; game
--                               questions keep null.
--   questions.follow_up         an optional "talk about it" prompt {tr, en},
--                               handed out only after the reveal (get_today,
--                               item_outcome). Never on activity_items, so it
--                               cannot be read before both answered.
--   activity_items.presentation snapshot of the above at pick time; null for
--                               game, guide and custom items. Catalog data
--                               only, nothing partner-authored.
--
-- Rotation (pick_daily_question):
--   1. The onboarding run comes first: unused items with daily_rank <= 14,
--      in rank order (light, under a minute, never flirty; seed-checked).
--   2. Then a weekday pattern picks the preferred kind:
--        Mon check_in · Tue question · Wed would_you_rather · Thu prediction
--        Fri tiny_challenge · Sat memory_prompt · Sun conversation
--      Unused items beat used ones; among unused, the day's kind first, then
--      plain questions, then the rest, each by rank. When everything has
--      been used, the day's kind cycles least recently used first.
--   Flirty items stay out unless both partners opted in (O-11), premium
--   items unless the couple is premium, and tiny challenges ("do this
--   together today") until a partner has joined.
--
-- Per kind, the item is created with:
--   mode 'match' always (the guess on prediction days is added after the
--   answer, exactly like the optional daily guess, so no client is forced
--   into a two-step submit), allow_prediction only for question and
--   prediction days.

alter table public.questions add column presentation public.presentation_kind;
alter table public.questions add column follow_up jsonb;

alter table public.questions add constraint questions_presentation_daily_only
  check (presentation is null or game_type_id is null);
alter table public.questions add constraint questions_presentation_format check (
  presentation is null
  or presentation = 'question'
  or (presentation = 'prediction' and format in ('choice', 'scale', 'text'))
  or (presentation = 'would_you_rather' and format = 'binary')
  or (presentation = 'check_in' and format = 'scale' and scale_labels is not null)
  or (presentation in ('memory_prompt', 'tiny_challenge', 'conversation') and format = 'text'));
alter table public.questions add constraint questions_follow_up_shape
  check (follow_up is null or (jsonb_typeof(follow_up) = 'object' and follow_up ? 'tr'));

update public.questions set presentation = 'question' where game_type_id is null and presentation is null;

alter table public.activity_items add column presentation public.presentation_kind;
update public.activity_items i set presentation = 'question'
from public.activities a
where a.id = i.activity_id and a.kind = 'daily' and i.presentation is null;

-- ─────────────────────────────────────────────────────────────────────────────
-- Item creation: same signature, now snapshots the daily presentation.
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.add_item(
  p_activity uuid, p_couple uuid, p_position int, p_question text, p_mode public.compare_mode, p_allow_prediction boolean
) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_id uuid;
begin
  insert into activity_items (activity_id, couple_id, position, question_id, pack_id, format, mode,
    allow_prediction, prompt, options, scale_labels, tone, presentation)
  select p_activity, p_couple, p_position, q.id, q.pack_id, q.format, p_mode,
    p_allow_prediction and q.format <> 'who', q.prompt, q.options, q.scale_labels, q.tone,
    case when q.game_type_id is null then coalesce(q.presentation, 'question') end
  from questions q where q.id = p_question
  returning id into v_id;
  return v_id;
end $$;

-- The kind a weekday prefers (ISO: Monday = 1).
create or replace function public.daily_presentation_for(p_day date) returns public.presentation_kind
language sql immutable set search_path = public as $$
  select (array['check_in', 'question', 'would_you_rather', 'prediction', 'tiny_challenge', 'memory_prompt',
                'conversation']::public.presentation_kind[])[extract(isodow from p_day)::int]
$$;

-- p_day defaults to the couple's own calendar day. Deterministic for a given
-- history and day, so two solo users joining on the same day were offered
-- the same question (carry_over_solo_answers relies on that).
drop function if exists public.pick_daily_question(uuid);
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

create or replace function public.ensure_daily(p_couple uuid) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_day date := public.couple_day(p_couple);
  v_activity uuid;
  v_question text;
  v_kind presentation_kind;
begin
  select id into v_activity from activities where couple_id = p_couple and kind = 'daily' and day = v_day;
  if v_activity is not null then
    return v_activity;
  end if;
  v_question := public.pick_daily_question(p_couple, v_day);
  if v_question is null then
    return null;
  end if;
  insert into activities (couple_id, kind, day, pack_id)
  values (p_couple, 'daily', v_day, (select pack_id from questions where id = v_question))
  on conflict (couple_id, day) where kind = 'daily' do nothing
  returning id into v_activity;
  if v_activity is null then
    -- A concurrent request created it first.
    select id into v_activity from activities where couple_id = p_couple and kind = 'daily' and day = v_day;
    return v_activity;
  end if;
  select coalesce(presentation, 'question') into v_kind from questions where id = v_question;
  perform public.add_item(v_activity, p_couple, 0, v_question, 'match', v_kind in ('question', 'prediction'));
  return v_activity;
end $$;

-- The follow-up prompt of an item's question, for the caller, only once the
-- item is revealed.
create or replace function public.item_follow_up(p_item uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select q.follow_up
  from activity_items i join questions q on q.id = i.question_id
  where i.id = p_item and public.is_item_revealed(i.id)
$$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Today and open items: + presentation; Today also carries the follow-up
-- after the reveal.
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.get_today(p_timezone text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid;
  v_activity uuid;
  v_item activity_items;
  v_partner uuid;
  v_open integer;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_couple := public.ensure_couple(p_timezone);
  v_partner := public.partner_id();
  v_activity := public.ensure_daily(v_couple);
  select * into v_item from activity_items where activity_id = v_activity and position = 0;

  select count(*) into v_open
  from activity_items i join activities a on a.id = i.activity_id
  where a.couple_id = v_couple and a.kind = 'daily'
    and i.revealed_at is null
    and a.day < public.couple_day(v_couple)
    and a.day >= public.couple_day(v_couple) - 30;

  return jsonb_build_object(
    'couple', (
      select jsonb_build_object(
        'id', c.id, 'status', c.status, 'relationship_start', c.relationship_start,
        'connected_at', c.connected_at, 'timezone', c.timezone, 'long_distance', c.long_distance,
        'day', public.couple_day(c.id)
      ) from couples c where c.id = v_couple
    ),
    'me', (select jsonb_build_object('id', p.id, 'display_name', p.display_name, 'avatar_path', p.avatar_path)
           from profiles p where p.id = v_uid),
    'partner', (select jsonb_build_object('id', p.id, 'display_name', p.display_name, 'avatar_path', p.avatar_path)
                from profiles p where p.id = v_partner),
    'item', case when v_item.id is null then null else
      jsonb_build_object(
        'id', v_item.id, 'activity_id', v_item.activity_id, 'format', v_item.format, 'mode', v_item.mode,
        'allow_prediction', v_item.allow_prediction, 'prompt', v_item.prompt, 'options', v_item.options,
        'scale_labels', v_item.scale_labels, 'tone', v_item.tone, 'pack_id', v_item.pack_id,
        'presentation', coalesce(v_item.presentation, 'question'),
        'follow_up', public.item_follow_up(v_item.id)
      ) || public.item_status(v_item.id)
    end,
    'open_count', v_open
  );
end $$;

create or replace function public.open_items() returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(
    jsonb_build_object('id', i.id, 'day', a.day, 'prompt', i.prompt, 'format', i.format, 'tone', i.tone,
      'pack_id', i.pack_id, 'options', i.options, 'scale_labels', i.scale_labels,
      'allow_prediction', i.allow_prediction, 'mode', i.mode, 'activity_id', a.id,
      'presentation', coalesce(i.presentation, 'question'))
      || public.item_status(i.id)
    order by a.day desc), '[]'::jsonb)
  from activity_items i join activities a on a.id = i.activity_id
  where a.couple_id = public.my_couple_id() and a.kind = 'daily' and i.revealed_at is null
    and a.day < public.couple_day(a.couple_id)
    and a.day >= public.couple_day(a.couple_id) - 30
$$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Outcomes: + follow_up (revealed items only, like everything here).
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.item_outcome(p_item uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_item activity_items;
  v_me answers;
  v_partner answers;
  v_my_verdict prediction_verdict;
  v_their_verdict prediction_verdict;
  v_same boolean;
  v_hint real;
  v_partner_hint real;
begin
  select * into v_item from activity_items where id = p_item;
  if v_item.id is null or not public.is_couple_member(v_item.couple_id) or not public.is_item_revealed(p_item) then
    return null;
  end if;
  select * into v_me from answers where item_id = p_item and user_id = auth.uid();
  select * into v_partner from answers where item_id = p_item and user_id = public.partner_id();
  select verdict into v_my_verdict from prediction_verdicts where item_id = p_item and predictor_id = auth.uid();
  select verdict into v_their_verdict from prediction_verdicts where item_id = p_item and predictor_id = v_partner.user_id;

  v_same := case
    when v_item.format = 'text' then null
    when v_item.mode = 'who' then (v_me.value ->> 'who') <> (v_partner.value ->> 'who')
    else v_me.value = v_partner.value
  end;

  if v_item.format = 'text' and v_me.prediction is not null then
    v_hint := extensions.similarity(lower(v_me.prediction ->> 'text'), lower(v_partner.value ->> 'text'));
  end if;
  if v_item.format = 'text' and v_partner.prediction is not null then
    v_partner_hint := extensions.similarity(lower(v_partner.prediction ->> 'text'), lower(v_me.value ->> 'text'));
  end if;

  return jsonb_build_object(
    'item_id', p_item,
    'same', v_same,
    'my_prediction', public.prediction_result(v_item.format, v_me.prediction, v_partner.value, v_my_verdict),
    'partner_prediction', public.prediction_result(v_item.format, v_partner.prediction, v_me.value, v_their_verdict),
    'my_prediction_similarity', v_hint,
    'partner_prediction_similarity', v_partner_hint,
    'follow_up', (select q.follow_up from questions q where q.id = v_item.question_id)
  );
end $$;

revoke execute on all functions in schema public from public, anon;
revoke execute on function public.add_item(uuid, uuid, int, text, public.compare_mode, boolean) from authenticated;
revoke execute on function public.ensure_daily(uuid) from authenticated;
revoke execute on function public.pick_daily_question(uuid, date) from authenticated;
revoke execute on function public.item_follow_up(uuid) from authenticated;
grant execute on function public.get_today(text) to authenticated;
grant execute on function public.open_items() to authenticated;
grant execute on function public.item_outcome(uuid) to authenticated;
