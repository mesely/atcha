-- Production delivery: server scheduling, couple-scoped events, leases and expiry.
-- Existing explicit opt-outs are preserved. Only the default changes.
alter table public.notification_prefs alter column gentle_reminder set default true;
alter table public.notification_prefs add column messages boolean not null default true,
 add column memories boolean not null default true, add column reactions boolean not null default true;
alter table public.notification_outbox drop constraint notification_outbox_kind_check;
alter table public.notification_outbox add constraint notification_outbox_kind_check check (kind in (
 'daily_ready','partner_answered','reveal_ready','partner_reacted','game_started','game_turn','game_results',
 'guide_started','guide_turn','guide_results','question_asked','question_answered','partner_joined','partner_left',
 'anniversary','milestone','gentle_reminder','daily_urgent','premium_shared','discussion_message','memory_added','memory_message'));
alter table public.notification_outbox add column couple_id uuid references public.couples(id) on delete set null,
 add column actor_id uuid references auth.users(id) on delete set null,
 add column deliver_after timestamptz not null default now(),add column expires_at timestamptz,
 add column claimed_until timestamptz,add column delivery_status text not null default 'queued'
 check(delivery_status in ('queued','sent','skipped_sender','skipped_completed','skipped_disabled','skipped_stale','failed','invalid_token'));

create or replace function public.pref_allows(p_user uuid,p_kind text) returns boolean
language sql stable security definer set search_path=public as $$
 select case
 when p_kind='daily_ready' then coalesce(p.daily_question,true)
 when p_kind in ('gentle_reminder','daily_urgent') then coalesce(p.daily_question,true) and coalesce(p.gentle_reminder,true)
 when p_kind in ('discussion_message','memory_message') then coalesce(p.messages,true) and (p_kind<>'memory_message' or coalesce(p.memories,true))
 when p_kind='memory_added' then coalesce(p.memories,true)
 when p_kind='partner_reacted' then coalesce(p.reactions,true)
 when p_kind in ('anniversary','milestone') then coalesce(p.milestones,true)
 when p_kind in ('partner_answered','reveal_ready','game_started','game_turn','game_results','guide_started','guide_turn','guide_results','question_asked','question_answered') then coalesce(p.partner_activity,true)
 else true end from (select 1) x left join notification_prefs p on p.user_id=p_user
$$;

create or replace function public.enqueue_notification(p_user uuid,p_kind text,p_ref uuid,p_dedupe text) returns void
language plpgsql security definer set search_path=public as $$
declare v_couple uuid;
begin
 if p_user is null or p_user=auth.uid() or not public.pref_allows(p_user,p_kind) then return; end if;
 select m.couple_id into v_couple from couple_members m join couples c on c.id=m.couple_id
 where m.user_id=p_user and m.left_at is null and c.status in ('solo','active') limit 1;
 if v_couple is null then return; end if;
 -- An event actor must still be the current partner in this same couple.
 if auth.uid() is not null and not exists(select 1 from couple_members where user_id=auth.uid() and couple_id=v_couple and left_at is null) then return; end if;
 insert into notification_outbox(user_id,kind,ref_id,dedupe_key,couple_id,actor_id,deliver_after,expires_at)
 values(p_user,p_kind,p_ref,p_dedupe,v_couple,auth.uid(),
  now()+case when p_kind in ('partner_reacted','discussion_message','memory_message') then interval '20 seconds' else interval '0' end,
  now()+case when p_kind in ('gentle_reminder','daily_urgent','daily_ready') then interval '110 minutes' else interval '1 day' end)
 on conflict(user_id,dedupe_key) do nothing;
end $$;

create or replace function public.on_context_message() returns trigger
language plpgsql security definer set search_path=public as $$
declare v_partner uuid; v_kind text; v_ref uuid; v_slot text;
begin
 select user_id into v_partner from couple_members where couple_id=new.couple_id and left_at is null and user_id<>new.user_id;
 v_kind:=case when new.memory_id is null then 'discussion_message' else 'memory_message' end;
 v_ref:=coalesce(new.activity_id,new.memory_id);
 v_slot:=floor(extract(epoch from new.created_at)/30)::bigint::text;
 perform public.enqueue_notification(v_partner,v_kind,v_ref,v_kind||':'||v_ref||':'||new.user_id||':'||v_slot);
 return new;
end $$;
create trigger context_message_notify after insert on public.discussion_messages for each row execute function public.on_context_message();
create or replace function public.on_memory_added() returns trigger
language plpgsql security definer set search_path=public as $$
begin
 perform public.enqueue_notification(m.user_id,'memory_added',new.id,'memory_added:'||new.id)
 from couple_members m where m.couple_id=new.couple_id and m.left_at is null and m.user_id<>new.created_by;
 return new;
end $$;
create trigger memory_added_notify after insert on public.memories for each row execute function public.on_memory_added();

-- 10:00..21:59 local time. One bucket every 2h, no missed-bucket catch-up.
-- From 20:00 the same bucket becomes urgent, never a second notification.
create or replace function public.enqueue_scheduled_notifications() returns integer
language plpgsql security definer set search_path=public as $$
declare r record; v_day date; v_hour integer; v_item uuid; v_kind text; v_added integer:=0; v_expiry timestamptz;
begin
 for r in select m.user_id,c.id,c.timezone,c.relationship_start,(now() at time zone c.timezone) local_now
  from couples c join couple_members m on m.couple_id=c.id and m.left_at is null where c.status in ('solo','active')
 loop
  v_day:=r.local_now::date;v_hour:=extract(hour from r.local_now)::integer;
  if v_hour<10 or v_hour>=22 then continue; end if;
  v_expiry:=((v_day::timestamp+interval '22 hours') at time zone r.timezone);
  select i.id into v_item from activities a join activity_items i on i.activity_id=a.id
   where a.couple_id=r.id and a.kind='daily' and a.day=v_day order by i.position limit 1;
  if v_item is null or not exists(select 1 from answers where item_id=v_item and user_id=r.user_id) then
   v_kind:=case when v_hour>=20 then 'daily_urgent' else 'gentle_reminder' end;
   perform public.enqueue_notification(r.user_id,v_kind,v_item,'daily-reminder:'||r.id||':'||v_day||':'||((v_hour-10)/2));
   update notification_outbox set expires_at=least(v_expiry,now()+interval '110 minutes')
    where user_id=r.user_id and dedupe_key='daily-reminder:'||r.id||':'||v_day||':'||((v_hour-10)/2) and sent_at is null;
   v_added:=v_added+1;
  end if;
  if v_hour=10 and (exists(select 1 from important_dates d where d.couple_id=r.id and
   (d.date=v_day or (d.recurring and to_char(d.date,'MM-DD')=to_char(v_day,'MM-DD') and d.date<v_day))) or
   (r.relationship_start<v_day and to_char(r.relationship_start,'MM-DD')=to_char(v_day,'MM-DD'))) then
   perform public.enqueue_notification(r.user_id,'anniversary',null,'anniversary:'||r.id||':'||v_day);
  end if;
 end loop;
 return v_added;
end $$;

-- Cancel unanswered-day notifications as soon as this user answers (not when
-- their partner answers). Dispatch rechecks as well, protecting queued retries.
create or replace function public.on_answer_cancel_reminders() returns trigger
language plpgsql security definer set search_path=public as $$
#variable_conflict use_column
begin
 update notification_outbox o set sent_at=now(),delivery_status='skipped_completed',claimed_until=null
 from activities a join activity_items i on i.activity_id=a.id
 where i.id=new.item_id and a.kind='daily' and o.user_id=new.user_id and o.couple_id=a.couple_id
 and o.kind in ('daily_ready','gentle_reminder','daily_urgent') and o.sent_at is null
 and a.day=public.couple_day(a.couple_id);
 return new;
end $$;
create trigger answer_cancels_reminders after insert or update on public.answers for each row execute function public.on_answer_cancel_reminders();

-- Retire pre-scope pending events. Their original couple cannot always be
-- recovered safely, and replaying a backlog after reconnect is undesirable.
update public.notification_outbox set sent_at=now(),delivery_status='skipped_stale' where sent_at is null and couple_id is null;

create or replace function public.claim_notifications(p_limit integer default 100)
returns table(id bigint,user_id uuid,kind text,ref_id uuid,partner_name text,tokens jsonb)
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
 return query with batch as (select o.id from notification_outbox o where o.sent_at is null and o.deliver_after<=now()
  and (o.claimed_until is null or o.claimed_until<now()) order by o.created_at limit least(greatest(coalesce(p_limit,100),1),500) for update skip locked),
 upd as (update notification_outbox o set attempts=o.attempts+1,claimed_until=now()+interval '2 minutes' from batch where o.id=batch.id returning o.*)
 select u.id,u.user_id,u.kind,u.ref_id,
  (select p.display_name from profiles p where p.id=u.actor_id),
  (select coalesce(jsonb_agg(jsonb_build_object('token',t.token,'platform',t.platform,'locale',t.locale)),'[]'::jsonb) from device_tokens t where t.user_id=u.user_id)
 from upd u;
end $$;
create or replace function public.mark_notification_sent(p_id bigint) returns void
language sql security definer set search_path=public as $$ update notification_outbox set sent_at=now(),delivery_status='sent',claimed_until=null where id=p_id $$;

revoke all on function public.on_context_message(),public.on_memory_added(),public.on_answer_cancel_reminders() from public,anon,authenticated;
-- Keep the existing service-only claim / enqueue privileges.

-- Revocation is own-device only; safe across account handover.
create or replace function public.unregister_device(p_token text) returns void
language sql security definer set search_path=public as $$
 delete from device_tokens where token=p_token and user_id=auth.uid()
$$;
revoke all on function public.unregister_device(text) from public,anon;
grant execute on function public.unregister_device(text) to authenticated;
