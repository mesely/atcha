-- 1.0.3 final: inbox is pending work, not permanent event history.
-- Keep outbox, conversations, answers and push delivery untouched.
begin;
create table public.inbox_resolutions (
  user_id uuid not null references auth.users(id) on delete cascade,
  notification_id bigint not null references public.notification_outbox(id) on delete cascade,
  event_at timestamptz not null,
  primary key (user_id, notification_id)
);
alter table public.inbox_resolutions enable row level security;
revoke all on public.inbox_resolutions from public, anon, authenticated;

create or replace function public.inbox_target_done(p_user uuid, p_kind text, p_type text, p_id uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select case
    when not public.inbox_target_available(p_type, p_id) then true
    when p_kind = 'discussion_message' and p_type = 'thread' then
      not exists (select 1 from discussion_messages dm
        where dm.activity_id = p_id and dm.user_id <> p_user
          and dm.created_at > coalesce((select d.read_at from discussion_reads d
            where d.activity_id = p_id and d.user_id = p_user), '-infinity'::timestamptz))
    when p_type = 'item' and p_kind in
      ('question_asked','question_answered','question_nudge','partner_answered') then
      exists (select 1 from answers a where a.item_id = p_id and a.user_id = p_user)
    when p_type in ('session','guide_session') and p_kind in
      ('game_started','game_turn','game_nudge','guide_started','guide_turn','guide_nudge') then
      not exists (select 1 from activity_items i where i.activity_id = p_id
        and not exists (select 1 from answers a where a.item_id = i.id and a.user_id = p_user))
    else false end
$$;
revoke all on function public.inbox_target_done(uuid,text,text,uuid) from public, anon, authenticated;

create or replace function public.inbox_rows(p_user uuid)
returns table(id bigint, kind text, section text, target_type text, target_id uuid, group_key text,
              actor_id uuid, created_at timestamptz, count integer)
language sql stable security definer set search_path = public as $$
  with mine as (
    select o.id, o.kind, o.actor_id, o.couple_id,
           coalesce(latest.created_at, o.created_at) as created_at,
           t.target_type, t.target_id, t.group_key,
           case when t.group_key = 'messages' then 'm:' || coalesce(t.target_id::text, o.id::text)
                when t.group_key like 'act:%' then t.group_key
                else 'e:' || o.id end as collapse
    from notification_outbox o
    cross join lateral public.notification_target(o.kind, o.ref_id) t
    left join lateral (select max(dm.created_at) as created_at from discussion_messages dm
      where t.target_type in ('thread','memory_thread')
        and dm.couple_id = o.couple_id and dm.user_id <> p_user
        and ((t.target_type = 'thread' and dm.activity_id = t.target_id)
          or (t.target_type = 'memory_thread' and dm.memory_id = t.target_id))) latest on true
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
    and not public.inbox_target_done(p_user, r.kind, r.target_type, r.target_id)
    and not exists (select 1 from public.inbox_resolutions s
      where s.user_id = p_user and s.notification_id = r.id and s.event_at >= r.created_at)
$$;
revoke all on function public.inbox_rows(uuid) from public, anon, authenticated;


-- Called on returning from the destination. Unanswered work cannot be cleared
-- by tapping/backing out; informational events clear after viewing.
create or replace function public.complete_inbox_entry(p_id bigint, p_event_at timestamptz)
returns void language plpgsql security definer set search_path = public as $$
declare r record;
begin
  if auth.uid() is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  select * into r from public.inbox_rows(auth.uid()) where id = p_id;
  if not found then return; end if;
  if (r.target_type = 'item' and r.kind in
       ('question_asked','question_answered','question_nudge','partner_answered','reveal_ready'))
     or r.target_type in ('session','guide_session') then
    if r.target_type = 'item' then
      if not exists (select 1 from answers a where a.item_id = r.target_id and a.user_id = auth.uid()) then return; end if;
    elsif exists (select 1 from activity_items i where i.activity_id = r.target_id
      and not exists (select 1 from answers a where a.item_id = i.id and a.user_id = auth.uid())) then return;
    end if;
  end if;
  -- Never dismiss a message until the destination recorded the actual read.
  if r.kind = 'discussion_message' then return; end if;
  if p_event_at is null then return; end if;
  insert into public.inbox_resolutions(user_id, notification_id, event_at)
    values (auth.uid(), r.id, least(p_event_at, r.created_at))
  on conflict (user_id, notification_id) do update
    set event_at = greatest(inbox_resolutions.event_at, excluded.event_at);
  perform public.bump_pulse(public.my_couple_id(), 'inbox', null);
end $$;
revoke all on function public.complete_inbox_entry(bigint,timestamptz) from public, anon;
grant execute on function public.complete_inbox_entry(bigint,timestamptz) to authenticated;
commit;
