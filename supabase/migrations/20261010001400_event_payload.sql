begin;
drop function if exists public.claim_notifications(integer);
create function public.claim_notifications(p_limit integer default 100)
returns table(id bigint, user_id uuid, kind text, ref_id uuid, partner_name text, tokens jsonb,
              target_type text, target_id uuid, group_key text, bundle_count integer, couple_id uuid, event_at timestamptz, activity_id uuid, question_id text, couple_day date, resource_type text, resource_id uuid)
language plpgsql security definer set search_path=public as $$
#variable_conflict use_column
begin
 update notification_outbox o set sent_at=now(),claimed_until=null,delivery_status=case
 when o.expires_at<=now() or (o.kind<>'partner_left' and not exists(select 1 from couples c join couple_members m on m.couple_id=c.id
  where c.id=o.couple_id and c.status in ('solo','active') and m.user_id=o.user_id and m.left_at is null))
  or (o.kind<>'partner_left' and o.actor_id is not null and not exists(select 1 from couple_members where couple_id=o.couple_id and user_id=o.actor_id and left_at is null)) then 'skipped_stale'
 when o.actor_id=o.user_id then 'skipped_sender'
 when not public.pref_allows(o.user_id,o.kind) then 'skipped_disabled'
 when o.attempts>=5 then 'failed' else 'skipped_completed' end
 where o.sent_at is null and (o.expires_at<=now() or o.attempts>=5 or o.actor_id=o.user_id or not public.pref_allows(o.user_id,o.kind)
 or (o.kind<>'partner_left' and not exists(select 1 from couples c join couple_members m on m.couple_id=c.id where c.id=o.couple_id and c.status in ('solo','active') and m.user_id=o.user_id and m.left_at is null))
 or (o.kind<>'partner_left' and o.actor_id is not null and not exists(select 1 from couple_members where couple_id=o.couple_id and user_id=o.actor_id and left_at is null))
 or (o.kind in ('daily_ready','gentle_reminder','daily_urgent') and exists(select 1 from activities a join activity_items i on i.activity_id=a.id join answers x on x.item_id=i.id
  where a.couple_id=o.couple_id and a.kind='daily' and a.day=public.couple_day(o.couple_id) and x.user_id=o.user_id)));
 -- Keep the latest exact resource in each visible group; never a generic root target.
 update notification_outbox older set sent_at=now(),delivery_status='skipped_stale',claimed_until=null
 where older.sent_at is null and exists (
  select 1 from notification_outbox newer
  cross join lateral notification_target(newer.kind,newer.ref_id) n
  cross join lateral notification_target(older.kind,older.ref_id) o
  where newer.user_id=older.user_id and newer.id<>older.id and n.group_key is not null and (n.group_key=o.group_key or (n.group_key like 'act:%' and o.group_key like 'act:%'))
   and newer.delivery_status in ('queued','sent') and (newer.created_at,newer.id)>(older.created_at,older.id));
 return query with batch as (select o.id from notification_outbox o where o.sent_at is null and o.deliver_after<=now()
  and (o.claimed_until is null or o.claimed_until<now()) order by o.created_at,o.id limit least(greatest(coalesce(p_limit,100),1),500) for update skip locked),
 upd as (update notification_outbox o set attempts=o.attempts+1,claimed_until=now()+interval '2 minutes' from batch where o.id=batch.id returning o.*)
 select u.id,u.user_id,u.kind,u.ref_id,
  (select p.display_name from profiles p where p.id=u.actor_id),
  (select coalesce(jsonb_agg(jsonb_build_object('token',t.token,'platform',t.platform,'locale',t.locale)),'[]'::jsonb) from device_tokens t where t.user_id=u.user_id),
  nt.target_type, nt.target_id, nt.group_key,
  case when nt.group_key='messages' then greatest(1,(select count(*)::integer from discussion_messages dm where dm.couple_id=u.couple_id and dm.user_id<>u.user_id and dm.created_at>now()-interval '6 hours' and dm.created_at>coalesce((select read_at from discussion_reads r where r.activity_id=dm.activity_id and r.user_id=u.user_id),'-infinity'::timestamptz))) else 1 end,
 u.couple_id,u.created_at,
 case when nt.target_type in ('session','guide_session','thread') then nt.target_id else (select activity_id from activity_items where id=nt.target_id) end,
 (select question_id from activity_items where id=nt.target_id),
 (select coalesce(a.day,a.daily_pick_day) from activities a where a.id=case when nt.target_type in ('session','guide_session','thread') then nt.target_id else (select activity_id from activity_items where id=nt.target_id) end),
 nt.target_type,nt.target_id
 from upd u cross join lateral public.notification_target(u.kind,u.ref_id) nt;
end $$;
revoke all on function public.claim_notifications(integer) from public, anon, authenticated;
grant execute on function public.claim_notifications(integer) to service_role;

-- Today unread state is independent of the result state; cached older servers default to zero.
alter function public.get_today_all(text) rename to get_today_all_before_feedback;
revoke all on function public.get_today_all_before_feedback(text) from public,anon,authenticated;
create function public.get_today_all(p_timezone text default null) returns jsonb language plpgsql security definer set search_path=public as $$
declare j jsonb; slot text; a uuid; n integer;
begin
 j:=public.get_today_all_before_feedback(p_timezone);
 foreach slot in array array['question','quiz','game'] loop
  a:=case when slot='question' then (j#>>'{item,activity_id}')::uuid else (j#>>array['rounds',slot,'activity_id'])::uuid end;
  if a is null then continue; end if;
  select count(*) into n from discussion_messages dm where dm.activity_id=a and dm.user_id<>auth.uid()
   and dm.created_at>coalesce((select read_at from discussion_reads where activity_id=a and user_id=auth.uid()),'-infinity'::timestamptz);
  if slot='question' then j:=jsonb_set(j,'{discussion}',coalesce(nullif(j->'discussion','null'::jsonb),'{}'::jsonb)||jsonb_build_object('unread_count',n));
  else j:=jsonb_set(j,array['rounds',slot],(j#>array['rounds',slot])||jsonb_build_object('unread_count',n)); end if;
 end loop;
 return j;
end $$;
revoke all on function public.get_today_all(text) from public,anon;
grant execute on function public.get_today_all(text) to authenticated;

commit;
