-- Atcha HS 1.0.3 — the in-app notification inbox.
--
-- Every partner event is already written to notification_outbox for its
-- recipient. The inbox reads those rows (last 30 days), one row per thread
-- (messages) or per activity (couple activities), newest first. Reminders
-- and "partner left" are not inbox items.
--
-- Push preferences decide delivery, not history: enqueue_notification now
-- records the event even when its category is switched off; claim_notifications
-- already marks such rows skipped_disabled, so nothing is pushed.
--
-- Unread = newer than the user's last visit to the inbox (inbox_state).
-- A new event bumps the couple's opaque "inbox" pulse (no content).
begin;

-- New opaque pulse topics: the inbox, and conversation threads (messages
-- and reactions, including memory threads).
alter table public.couple_pulse drop constraint couple_pulse_topic_check;
alter table public.couple_pulse add constraint couple_pulse_topic_check
  check (topic in ('today','sessions','plans','access','memories','inbox','threads'));

create or replace function public.enqueue_notification(p_user uuid,p_kind text,p_ref uuid,p_dedupe text) returns void
language plpgsql security definer set search_path=public as $$
declare v_couple uuid;
begin
 if p_user is null or p_user=auth.uid() then return; end if;
 select m.couple_id into v_couple from couple_members m join couples c on c.id=m.couple_id
 where m.user_id=p_user and m.left_at is null and c.status in ('solo','active') limit 1;
 if v_couple is null then return; end if;
 -- An event actor must still be the current partner in this same couple.
 if auth.uid() is not null and not exists(select 1 from couple_members where user_id=auth.uid() and couple_id=v_couple and left_at is null) then return; end if;
 insert into notification_outbox(user_id,kind,ref_id,dedupe_key,couple_id,actor_id,deliver_after,expires_at)
 values(p_user,p_kind,p_ref,p_dedupe,v_couple,auth.uid(),
  now()+case when p_kind in ('partner_reacted','discussion_message','memory_message') then interval '20 seconds' else interval '0' end,
  now()+case
   when p_kind in ('gentle_reminder','daily_urgent','daily_ready') then interval '110 minutes'
   when p_kind in ('partner_answered','reveal_ready') then interval '6 hours'
   else interval '1 day' end)
 on conflict(user_id,dedupe_key) do nothing;
end $$;
revoke all on function public.enqueue_notification(uuid,text,uuid,text) from public,anon,authenticated;

create table public.inbox_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  last_seen_at timestamptz not null default '-infinity'
);
alter table public.inbox_state enable row level security;
create policy inbox_state_own on public.inbox_state for select to authenticated using (user_id = auth.uid());
revoke all on public.inbox_state from public, anon, authenticated;
grant select on public.inbox_state to authenticated;

create index if not exists notification_outbox_inbox
  on public.notification_outbox (user_id, created_at desc, id desc);

-- Which inbox section an event belongs to (null: not an inbox item).
create or replace function public.inbox_section(p_kind text) returns text
language sql immutable set search_path = public as $$
  select case
    when p_kind in ('discussion_message','memory_message') then 'messages'
    when p_kind in ('game_nudge','guide_nudge','question_nudge','partner_answered','reveal_ready',
                    'partner_reacted','game_started','game_turn','game_results','guide_started',
                    'guide_turn','guide_results','question_asked','question_answered','memory_added',
                    'partner_joined','premium_shared') then 'activity'
    when p_kind in ('date_plan_reminder','important_date','anniversary','milestone') then 'dates'
  end
$$;
revoke all on function public.inbox_section(text) from public, anon, authenticated;

-- Whether the event's exact destination still exists.
create or replace function public.inbox_target_available(p_type text, p_id uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select case
    when p_type in ('thread','session','guide_session') then exists (select 1 from activities a where a.id = p_id)
    when p_type = 'item' then exists (select 1 from activity_items i where i.id = p_id)
    when p_type in ('memory','memory_thread') then exists (select 1 from memories m where m.id = p_id)
    when p_type = 'plan' then exists (select 1 from saved_date_ideas s where s.plan_id = p_id)
    when p_type = 'important_date' then exists (select 1 from important_dates d where d.id = p_id)
    else true end
$$;
revoke all on function public.inbox_target_available(text, uuid) from public, anon, authenticated;

-- The caller's collapsed inbox rows (internal; RPCs below page and count it).
create or replace function public.inbox_rows(p_user uuid)
returns table(id bigint, kind text, section text, target_type text, target_id uuid, group_key text,
              actor_id uuid, created_at timestamptz, count integer)
language sql stable security definer set search_path = public as $$
  with mine as (
    select o.*, t.target_type, t.target_id, t.group_key,
           case when t.group_key = 'messages' then 'm:' || coalesce(t.target_id::text, o.id::text)
                when t.group_key like 'act:%' then t.group_key
                else 'e:' || o.id end as collapse
    from notification_outbox o
    cross join lateral public.notification_target(o.kind, o.ref_id) t
    where o.user_id = p_user
      and o.couple_id = (select m.couple_id from couple_members m where m.user_id = p_user and m.left_at is null limit 1)
      and o.created_at > now() - interval '30 days'
      and public.inbox_section(o.kind) is not null
      and o.actor_id is distinct from p_user
  ), ranked as (
    select mine.*, row_number() over (partition by collapse order by created_at desc, id desc) as rn,
           count(*) over (partition by collapse) as n
    from mine
  )
  select r.id, r.kind, public.inbox_section(r.kind), r.target_type, r.target_id, r.group_key,
         r.actor_id, r.created_at, r.n::integer
  from ranked r where r.rn = 1
$$;
revoke all on function public.inbox_rows(uuid) from public, anon, authenticated;

create or replace function public.my_inbox(p_before timestamptz default null, p_before_id bigint default null,
                                           p_limit integer default 30) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare v_seen timestamptz;
begin
  if auth.uid() is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  select s.last_seen_at into v_seen from inbox_state s where s.user_id = auth.uid();
  v_seen := coalesce(v_seen, '-infinity'::timestamptz);
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', r.id, 'kind', r.kind, 'section', r.section,
             'target_type', r.target_type, 'target_id', r.target_id, 'group_key', r.group_key,
             'actor_name', (select p.display_name from profiles p where p.id = r.actor_id),
             -- A conversation counts its partner messages since the last read
             -- (pushes are bundled, so outbox rows undercount a burst).
             'count', case when r.target_type = 'thread' and r.section = 'messages' then greatest(1, (
                        select count(*)::integer from discussion_messages dm
                        where dm.activity_id = r.target_id and dm.user_id <> auth.uid()
                          and dm.created_at > coalesce((select d.read_at from discussion_reads d
                            where d.activity_id = r.target_id and d.user_id = auth.uid()), '-infinity')))
                      else r.count end,
             'created_at', r.created_at,
             'unread', r.created_at > v_seen,
             'available', public.inbox_target_available(r.target_type, r.target_id))
           order by r.created_at desc, r.id desc), '[]'::jsonb)
    from (
      select * from public.inbox_rows(auth.uid()) x
      where p_before is null or (x.created_at, x.id) < (p_before, coalesce(p_before_id, 9223372036854775807))
      order by x.created_at desc, x.id desc
      limit least(greatest(coalesce(p_limit, 30), 1), 100)
    ) r);
end $$;
revoke all on function public.my_inbox(timestamptz, bigint, integer) from public, anon;
grant execute on function public.my_inbox(timestamptz, bigint, integer) to authenticated;

create or replace function public.inbox_unread_count() returns integer
language sql stable security definer set search_path = public as $$
  select least(count(*), 99)::integer from public.inbox_rows(auth.uid()) r
  where r.created_at > coalesce((select s.last_seen_at from inbox_state s where s.user_id = auth.uid()), '-infinity')
$$;
revoke all on function public.inbox_unread_count() from public, anon;
grant execute on function public.inbox_unread_count() to authenticated;

create or replace function public.mark_inbox_seen() returns void
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  insert into inbox_state (user_id, last_seen_at) values (auth.uid(), now())
  on conflict (user_id) do update set last_seen_at = greatest(inbox_state.last_seen_at, excluded.last_seen_at);
  perform public.bump_pulse(public.my_couple_id(), 'inbox', null);
end $$;
revoke all on function public.mark_inbox_seen() from public, anon;
grant execute on function public.mark_inbox_seen() to authenticated;

create or replace function public.pulse_on_outbox() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if public.inbox_section(new.kind) is not null then
    perform public.bump_pulse(new.couple_id, 'inbox', null);
  end if;
  return new;
end $$;
revoke all on function public.pulse_on_outbox() from public, anon, authenticated;
create trigger notification_outbox_inbox_pulse after insert on public.notification_outbox
  for each row execute function public.pulse_on_outbox();

commit;
