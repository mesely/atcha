-- Atcha 1.4 — Geçmiş, Hatıralarımız and the time capsule.
--
-- 1. memory_week_streak(): the weeks in a row (Monday to Sunday on the
--    couple's calendar, Europe/Istanbul unless set) in which the couple added
--    at least one memory. This week counts once it has one; until it does,
--    the streak is still alive (it ends only when a whole week passes empty).
-- 2. monthly_card_json(): a postcard also carries `answers`, every question
--    of the month both of you answered and shared, once the answers opened,
--    so a keepsake can say which question it was and what each of you said.
--    The visibility rule is the reveal's: both answered, neither skipped, both
--    shared. The promises keep their own field and rule.
-- 3. capsule_json(): `sealed` lists every sealed, unopened capsule of both of
--    you (who wrote it and when it opens, never what it says). The other
--    fields are unchanged.
begin;

-- ─── 1. the weekly memory streak ────────────────────────────────────────────
create or replace function public.memory_week_streak() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_tz text;
  v_week date;
  v_weeks date[];
  v_at date;
  v_streak integer := 0;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_tz := coalesce((select timezone from couples where id = v_couple), 'Europe/Istanbul');
  -- date_trunc('week') starts on Monday.
  v_week := date_trunc('week', now() at time zone v_tz)::date;
  select coalesce(array_agg(distinct date_trunc('week', m.created_at at time zone v_tz)::date), '{}'::date[])
    into v_weeks
    from memories m
    where v_couple is not null and m.couple_id = v_couple;
  v_at := case when v_week = any (v_weeks) then v_week else v_week - 7 end;
  while v_at = any (v_weeks) loop
    v_streak := v_streak + 1;
    v_at := v_at - 7;
  end loop;
  return jsonb_build_object(
    'weeks', v_streak,
    'this_week', v_week = any (v_weeks),
    'week_start', v_week,
    -- The last six weeks, oldest first, this week last.
    'recent', (select jsonb_agg((v_week - 7 * i) = any (v_weeks) order by i desc)
               from generate_series(0, 5) i));
end $$;
revoke all on function public.memory_week_streak() from public, anon;
grant execute on function public.memory_week_streak() to authenticated;

-- ─── 2. a postcard's questions and both answers ─────────────────────────────
create or replace function public.monthly_card_json(p_card_id uuid, p_uid uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  p_card monthly_cards;
  r monthly_reviews;
  v_other uuid;
  v_me monthly_review_members;
  v_sealed boolean;
begin
  select * into p_card from monthly_cards where id = p_card_id;
  v_sealed := p_card.sealed_at is not null;
  select * into r from monthly_reviews where id = p_card.review_id;
  select m.user_id into v_other from couple_members m
    where m.couple_id = p_card.couple_id and m.user_id <> p_uid and m.left_at is null;
  select * into v_me from monthly_review_members where review_id = r.id and user_id = p_uid;
  return jsonb_build_object(
    'id', p_card.id, 'month', p_card.month, 'scene', p_card.scene, 'plan', to_jsonb(r.plan),
    'seal', case when v_me.done_at is null then 0 when v_sealed then 2 else 1 end,
    'sealed_at', case when v_sealed then p_card.sealed_at end,
    'topic', r.topic_key,
    'words', coalesce((
      select jsonb_agg(jsonb_build_object('mine', a.user_id = p_uid, 'text', a.body) order by (a.user_id = p_uid) desc)
      from monthly_review_answers a
      where a.review_id = r.id and a.item_key = 'opn_01' and not a.skipped and a.shared
        and a.user_id in (p_uid, v_other)
        and exists (select 1 from monthly_review_answers b
                    where b.review_id = r.id and b.user_id = p_uid and b.item_key = 'opn_01'
                      and not b.skipped and b.shared)), '[]'::jsonb),
    'promises', coalesce((
      select jsonb_agg(jsonb_build_object('mine', a.user_id = p_uid, 'key', a.item_key, 'text', a.body)
                       order by (a.user_id = p_uid) desc, a.item_key)
      from monthly_review_answers a
      where a.review_id = r.id and a.item_key in ('opn_12', 'opn_13') and not a.skipped and a.shared
        and (a.user_id = p_uid or (a.user_id = v_other and v_sealed))), '[]'::jsonb),
    'answers', coalesce((
      select jsonb_agg(jsonb_build_object('mine', a.user_id = p_uid, 'key', a.item_key,
                                          'heart', a.heart, 'choice', a.choice, 'body', a.body)
                       order by a.item_key, (a.user_id = p_uid) desc)
      from monthly_review_answers a
      where r.revealed_at is not null and v_other is not null
        and a.review_id = r.id and a.user_id in (p_uid, v_other)
        and a.item_key not in ('opn_12', 'opn_13') and not a.skipped and a.shared
        and (select count(*) from monthly_review_answers b
             where b.review_id = r.id and b.item_key = a.item_key and b.user_id in (p_uid, v_other)
               and not b.skipped and b.shared) = 2), '[]'::jsonb));
end $$;
revoke all on function public.monthly_card_json(uuid, uuid) from public, anon, authenticated;

-- ─── 3. every sealed capsule of both of you ─────────────────────────────────
create or replace function public.capsule_json(p_couple uuid, p_uid uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_today date := public.couple_day(p_couple);
  v_mine time_capsules;
  v_theirs time_capsules;
begin
  select * into v_mine from time_capsules where author_id = p_uid and couple_id = p_couple and opened_at is null;
  select c.* into v_theirs from time_capsules c where c.couple_id = p_couple and c.author_id <> p_uid
    and c.opened_at is null and c.sealed_at is not null order by c.sealed_at desc limit 1;
  return jsonb_build_object(
    'today', v_today,
    'mine', case when v_mine.id is null then null else jsonb_build_object(
      'id', v_mine.id, 'sealed', v_mine.sealed_at is not null, 'opens_on', v_mine.opens_on,
      'has_photo', v_mine.photo_path is not null,
      'ready', v_mine.sealed_at is not null and v_mine.opens_on <= v_today,
      'days_left', case when v_mine.opens_on is null then null else greatest(v_mine.opens_on - v_today, 0) end) end,
    'partner', case when v_theirs.id is null then null else jsonb_build_object(
      'id', v_theirs.id, 'opens_on', v_theirs.opens_on, 'has_photo', v_theirs.photo_path is not null,
      'ready', v_theirs.opens_on <= v_today,
      'days_left', greatest(v_theirs.opens_on - v_today, 0)) end,
    -- Who wrote it and when it opens: never the words or the photo.
    'sealed', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', c.id, 'mine', c.author_id = p_uid, 'author_id', c.author_id,
               'opens_on', c.opens_on, 'sealed_at', c.sealed_at, 'has_photo', c.photo_path is not null,
               'ready', c.opens_on <= v_today, 'days_left', greatest(c.opens_on - v_today, 0))
             order by c.opens_on, c.sealed_at)
      from time_capsules c
      where c.couple_id = p_couple and c.opened_at is null and c.sealed_at is not null), '[]'::jsonb),
    'opened', coalesce((
      select jsonb_agg(jsonb_build_object('id', c.id, 'author_id', c.author_id, 'opened_at', c.opened_at,
                                          'mine', c.author_id = p_uid) order by c.opened_at desc)
      from (select * from time_capsules where couple_id = p_couple and opened_at is not null
            order by opened_at desc limit 6) c), '[]'::jsonb));
end $$;
revoke all on function public.capsule_json(uuid, uuid) from public, anon, authenticated;

-- 4. Atcha+ is gone: every couple has everything. The app no longer shows a
-- paywall, a lock or an upsell, so nothing may be refused for the plan
-- either. couple_is_premium() answers true (every premium_required and
-- free_limit_reached check passes), and couple_access() never says 'free'
-- (no locked Bugün step, pack or game). 'paid' is kept as the open state
-- because installed clients already read it as "nothing locked".
create or replace function public.couple_is_premium(p_couple uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select true
$$;
revoke execute on function public.couple_is_premium(uuid) from public, anon, authenticated;

create or replace function public.couple_access(p_couple uuid) returns text
language sql stable security definer set search_path = public as $$
  select case
    when p_couple is null then 'solo'
    when (select status from couples where id = p_couple) = 'active' then 'paid'
    else 'solo' end
$$;
revoke all on function public.couple_access(uuid) from public, anon, authenticated;

commit;
