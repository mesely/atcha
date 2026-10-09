-- Couple-level measurement (docs/research/deep-research-2026-10, report 6:
-- "Önerilen event şeması", "Dashboard seti"; report 1: activation = the first
-- time both partners open an answer together, not sign-up).
--
-- * The event list grows by the funnel, push, widget, rhythm, content and
--   growth events the 1.0.2 work emits. Property keys stay a whitelist of
--   catalog identifiers and buckets: no answer, message or memory text ever.
-- * The server writes the facts the client must not be trusted with:
--   starter_answer_submitted (a first answer before the partner joins),
--   pair_completed (a solo space becomes a couple) and joint_reveal /
--   first_joint_reveal (both partners have answered the same item).
-- * analytics.* views (not exposed through the REST API) give the weekly
--   dashboard: funnel, Weekly 3-day Connected Couples (W3C), pair retention,
--   push delivery and paywall funnels. Read with the service role / SQL only.
-- * experiments: arms are assigned per couple, so partners never see
--   different variants.

alter table public.analytics_events drop constraint if exists analytics_events_name_check;
alter table public.analytics_events add constraint analytics_events_name_check check (name in (
  'onboarding_started', 'onboarding_completed', 'partner_invite_created', 'partner_invite_shared',
  'partner_connected', 'daily_activity_opened', 'activity_answered', 'reveal_completed', 'reaction_added',
  'game_started', 'game_completed', 'memory_created', 'premium_viewed', 'purchase_started',
  'purchase_completed', 'purchase_cancelled', 'purchase_restored', 'notification_opened', 'date_idea_saved',
  'guide_started', 'guide_completed', 'item_saved', 'question_asked', 'theme_opened', 'insights_viewed',
  'today_question_opened', 'today_question_answered', 'today_quiz_opened', 'today_quiz_completed',
  'today_game_opened', 'today_game_completed', 'explore_activity_opened', 'discussion_message_sent',
  'round_item_answered', 'round_item_skipped', 'round_completed', 'memory_comment_sent', 'reaction_removed',
  'timeline_opened', 'discuss_opened',
  -- 1.0.2 final
  'starter_question_viewed', 'starter_answer_submitted', 'invite_link_opened', 'first_open_with_invite',
  'waiting_room_viewed', 'pair_completed', 'joint_reveal', 'first_joint_reveal',
  'notification_permission_prompted', 'notification_permission_result', 'deep_link_landed',
  'widget_added', 'widget_tapped', 'rhythm_day_completed', 'rhythm_repaired', 'rhythm_paused',
  'question_skipped', 'content_not_for_us', 'why_this_question_opened', 'safety_screen_opened',
  'paywall_viewed', 'trial_started', 'purchase_verified', 'share_card_created', 'share_card_shared',
  'unpair_completed', 'account_deleted', 'content_reported', 'partner_blocked'));

create or replace function public.track(p_name text, p_props jsonb default '{}'::jsonb) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_clean jsonb := '{}'::jsonb;
  v_key text;
  v_val jsonb;
begin
  if auth.uid() is null then
    return;
  end if;
  if (select count(*) from (
        select 1 from analytics_events
        where user_id = auth.uid() and created_at > now() - interval '1 hour'
        limit 300) recent) >= 300 then
    return;
  end if;
  for v_key, v_val in select * from jsonb_each(coalesce(p_props, '{}'::jsonb)) loop
    if v_key in ('game_type', 'pack_id', 'source', 'platform', 'step', 'format', 'product_id', 'count',
                 'guide_id', 'presentation', 'category', 'slot',
                 -- 1.0.2: identifiers and buckets only.
                 'question_id', 'channel', 'status', 'trigger', 'variant', 'widget', 'kind', 'route',
                 'length_bucket', 'days_bucket', 'experiment')
       and jsonb_typeof(v_val) in ('string', 'number', 'boolean')
       and char_length(v_val::text) <= 64 then
      v_clean := v_clean || jsonb_build_object(v_key, v_val);
    end if;
  end loop;
  insert into analytics_events (user_id, couple_id, name, props)
  values (auth.uid(), public.my_couple_id(), p_name, v_clean);
exception when check_violation then
  return;
end $$;
revoke execute on function public.track(text, jsonb) from public, anon;
grant execute on function public.track(text, jsonb) to authenticated;

-- A solo space becoming a couple is the network-activation moment.
create or replace function public.on_couple_paired() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.status = 'active' and old.status is distinct from 'active' then
    insert into analytics_events (user_id, couple_id, name, props)
    select m.user_id, new.id, 'pair_completed',
           jsonb_build_object('days_bucket', case
             when new.created_at > now() - interval '1 day' then '0'
             when new.created_at > now() - interval '3 days' then '1-2'
             else '3+' end)
    from couple_members m where m.couple_id = new.id and m.left_at is null
    order by m.joined_at desc nulls last limit 1;
  end if;
  return new;
end $$;
drop trigger if exists couple_paired_event on public.couples;
create trigger couple_paired_event after update of status on public.couples
  for each row execute function public.on_couple_paired();

-- Both partners have answered the same item: a joint reveal (the aha moment).
create or replace function public.on_answer_joint_reveal() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid;
  v_kind text;
  v_category text;
  v_answers integer;
begin
  if tg_op = 'UPDATE' then
    return new;
  end if;
  select a.couple_id, a.kind::text, coalesce(a.daily_slot, case when a.kind = 'daily' then 'question' else 'game' end)
    into v_couple, v_kind, v_category
  from activity_items i join activities a on a.id = i.activity_id where i.id = new.item_id;
  if v_couple is null then
    return new;
  end if;
  -- Answering before the partner joins: the starter answer (report 6).
  if (select status from couples where id = v_couple) = 'solo' then
    if not exists (select 1 from analytics_events where user_id = new.user_id and name = 'starter_answer_submitted') then
      insert into analytics_events (user_id, couple_id, name, props)
      values (new.user_id, v_couple, 'starter_answer_submitted', jsonb_build_object('category', v_category));
    end if;
    return new;
  end if;
  if (select status from couples where id = v_couple) <> 'active' then
    return new;
  end if;
  select count(distinct x.user_id) into v_answers
  from answers x join couple_members m on m.user_id = x.user_id and m.couple_id = v_couple and m.left_at is null
  where x.item_id = new.item_id;
  if v_answers < 2 then
    return new;
  end if;
  if not exists (select 1 from analytics_events where couple_id = v_couple and name = 'first_joint_reveal') then
    insert into analytics_events (user_id, couple_id, name, props)
    values (new.user_id, v_couple, 'first_joint_reveal', jsonb_build_object('category', v_category));
  end if;
  insert into analytics_events (user_id, couple_id, name, props)
  values (new.user_id, v_couple, 'joint_reveal', jsonb_build_object('category', v_category));
  return new;
end $$;
drop trigger if exists answer_joint_reveal_event on public.answers;
create trigger answer_joint_reveal_event after insert on public.answers
  for each row execute function public.on_answer_joint_reveal();

revoke all on function public.on_couple_paired(), public.on_answer_joint_reveal() from public, anon, authenticated;

-- Couple-level experiment arms (same arm for both partners).
create table public.experiment_arms (
  couple_id uuid not null references public.couples (id) on delete cascade,
  experiment text not null check (experiment ~ '^[a-z0-9_]{2,40}$'),
  arm text not null check (arm ~ '^[a-z0-9_]{1,24}$'),
  assigned_at timestamptz not null default now(),
  primary key (couple_id, experiment)
);
alter table public.experiment_arms enable row level security;

create or replace function public.experiment_arm(p_experiment text, p_arms text[]) returns text
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_arm text;
begin
  if v_couple is null or p_arms is null or cardinality(p_arms) = 0 then
    return null;
  end if;
  select arm into v_arm from experiment_arms where couple_id = v_couple and experiment = p_experiment;
  if v_arm is null then
    v_arm := p_arms[1 + (('x' || substr(md5(v_couple::text || ':' || p_experiment), 1, 8))::bit(32)::int & 2147483647)
                        % cardinality(p_arms)];
    insert into experiment_arms (couple_id, experiment, arm) values (v_couple, p_experiment, v_arm)
    on conflict (couple_id, experiment) do nothing;
    select arm into v_arm from experiment_arms where couple_id = v_couple and experiment = p_experiment;
  end if;
  return v_arm;
end $$;
revoke all on function public.experiment_arm(text, text[]) from public, anon;
grant execute on function public.experiment_arm(text, text[]) to authenticated;

-- ── Dashboard (service role / SQL only; schema not exposed through REST) ──
create schema if not exists analytics;
revoke all on schema analytics from public, anon, authenticated;

create or replace view analytics.couple_daily_facts as
select e.couple_id, (e.created_at at time zone coalesce(c.timezone, 'Europe/Istanbul'))::date as day,
       count(*) filter (where e.name = 'joint_reveal') as joint_reveals,
       count(*) filter (where e.name in ('discussion_message_sent', 'memory_comment_sent')) as messages,
       count(*) filter (where e.name = 'memory_created') as memories,
       count(distinct e.user_id) as active_partners
from public.analytics_events e join public.couples c on c.id = e.couple_id
group by 1, 2;

-- W3C: couples with joint reveals on at least three distinct days in a week.
create or replace view analytics.w3c_weekly as
select date_trunc('week', day)::date as week,
       count(*) filter (where joint_days >= 3) as w3c,
       count(*) as couples_with_a_joint_day
from (select couple_id, date_trunc('week', day) as wk, min(day) as day,
             count(*) filter (where joint_reveals > 0) as joint_days
      from analytics.couple_daily_facts group by couple_id, date_trunc('week', day)) w
group by 1 order by 1 desc;

create or replace view analytics.funnel as
select
  (select count(*) from auth.users) as accounts,
  (select count(distinct user_id) from public.analytics_events where name = 'starter_answer_submitted') as starter_answers,
  (select count(distinct user_id) from public.analytics_events where name in ('partner_invite_created', 'partner_invite_shared')) as inviters,
  (select count(distinct couple_id) from public.analytics_events where name = 'pair_completed') as pairs,
  (select count(distinct couple_id) from public.analytics_events where name = 'first_joint_reveal') as activated_pairs,
  (select count(distinct f.couple_id) from public.analytics_events f
    where f.name = 'first_joint_reveal' and exists (
      select 1 from public.analytics_events j where j.couple_id = f.couple_id and j.name = 'joint_reveal'
        and j.created_at >= f.created_at + interval '6 days' and j.created_at < f.created_at + interval '8 days')) as d7_pairs;

create or replace view analytics.pair_retention as
select date_trunc('week', f.created_at)::date as cohort_week,
       count(*) as activated,
       count(*) filter (where exists (select 1 from public.analytics_events j where j.couple_id = f.couple_id
         and j.name = 'joint_reveal' and j.created_at >= f.created_at + interval '1 day' and j.created_at < f.created_at + interval '2 days')) as d1,
       count(*) filter (where exists (select 1 from public.analytics_events j where j.couple_id = f.couple_id
         and j.name = 'joint_reveal' and j.created_at >= f.created_at + interval '7 days' and j.created_at < f.created_at + interval '14 days')) as d7,
       count(*) filter (where exists (select 1 from public.analytics_events j where j.couple_id = f.couple_id
         and j.name = 'joint_reveal' and j.created_at >= f.created_at + interval '30 days' and j.created_at < f.created_at + interval '37 days')) as d30
from public.analytics_events f where f.name = 'first_joint_reveal'
group by 1 order by 1 desc;

create or replace view analytics.push_funnel as
select kind, count(*) as queued,
       count(*) filter (where delivery_status = 'sent') as provider_accepted,
       count(*) filter (where opened_at is not null) as opened,
       count(*) filter (where delivery_status like 'skipped%') as suppressed,
       count(*) filter (where delivery_status in ('failed', 'invalid_token')) as failed
from public.notification_outbox where created_at > now() - interval '30 days'
group by kind order by queued desc;

create or replace view analytics.paywall_funnel as
select date_trunc('week', created_at)::date as week,
       count(*) filter (where name in ('paywall_viewed', 'premium_viewed')) as views,
       count(*) filter (where name = 'purchase_started') as started,
       count(*) filter (where name in ('purchase_verified', 'purchase_completed')) as purchases
from public.analytics_events group by 1 order by 1 desc;

revoke all on all tables in schema analytics from public, anon, authenticated;
