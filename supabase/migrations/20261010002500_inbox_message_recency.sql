-- W3/W9: push bursts are deduplicated; inbox recency follows real messages.
-- No delivery grouping, preference, message, or owner data is changed.
begin;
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
             'count', case when r.target_type in ('thread','memory_thread') and r.section = 'messages' then greatest(1, (
                        select count(*)::integer from discussion_messages dm
                        where ((r.target_type = 'thread' and dm.activity_id = r.target_id)
                          or (r.target_type = 'memory_thread' and dm.memory_id = r.target_id)) and dm.user_id <> auth.uid()
                          and dm.created_at > coalesce((select d.read_at from discussion_reads d
                            where d.activity_id = r.target_id and d.user_id = auth.uid()),
                            '-infinity')))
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


create or replace function public.pulse_on_message() returns trigger
language plpgsql security definer set search_path=public as $$
begin
  if new.activity_id is not null then
    perform public.bump_pulse(new.couple_id, public.activity_pulse_topic(new.activity_id), new.activity_id);
  else
    perform public.bump_pulse(new.couple_id, 'memories', new.memory_id);
  end if;
  perform public.bump_pulse(new.couple_id, 'threads', coalesce(new.activity_id, new.memory_id));
  perform public.bump_pulse(new.couple_id, 'inbox', null);
  return new;
end $$;
revoke all on function public.pulse_on_message() from public,anon,authenticated;
commit;
