-- Fewer, better reminders (docs/research/deep-research-2026-10, report 3:
-- "Önerilen bildirim matrisi"; reports 1, 4 and 6 agree).
--
-- Before: 10:00–22:00 a reminder every two hours until the user answered and
-- an "only four hours left" push at 20:00 (6–7 a day). Now:
--   * one reminder at the hour the user picked (notification_prefs.reminder_hour,
--     default 20:00), only while today's question is unanswered;
--   * if that hour is 17:00 or earlier, one evening reminder at least four
--     hours later (20:00–21:00), only if still unanswered;
--   * habit pushes (reminders) are capped at two per local day;
--   * no habit push once the partner has answered today (the "partner
--     answered" push already says it) and none for a solo space;
--   * partner pushes keep firing as they happen; message bursts are bundled
--     into one push per five minutes and "partner answered" expires after six
--     hours instead of a day, so nothing stale arrives the next morning.
-- Explicit opt-outs are untouched; the reminder hour keeps its stored value.
-- Telemetry: every push now reports when it was opened (opened_at).

alter table public.notification_prefs alter column reminder_hour set default 20;
-- Reminders live inside quiet-hour bounds (08:00–22:00); clamp stored values.
update public.notification_prefs set reminder_hour = least(greatest(reminder_hour, 8), 22)
where reminder_hour not between 8 and 22;
alter table public.notification_prefs drop constraint if exists notification_prefs_reminder_hour_check;
alter table public.notification_prefs add constraint notification_prefs_reminder_hour_check
  check (reminder_hour between 8 and 22);

alter table public.notification_outbox add column opened_at timestamptz;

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
  now()+case
   when p_kind in ('gentle_reminder','daily_urgent','daily_ready') then interval '110 minutes'
   when p_kind in ('partner_answered','reveal_ready') then interval '6 hours'
   else interval '1 day' end)
 on conflict(user_id,dedupe_key) do nothing;
end $$;

-- One push per five-minute window and conversation (was 30 seconds).
create or replace function public.on_context_message() returns trigger
language plpgsql security definer set search_path=public as $$
declare v_partner uuid; v_kind text; v_ref uuid; v_slot text;
begin
 select user_id into v_partner from couple_members where couple_id=new.couple_id and left_at is null and user_id<>new.user_id;
 v_kind:=case when new.memory_id is null then 'discussion_message' else 'memory_message' end;
 v_ref:=coalesce(new.activity_id,new.memory_id);
 v_slot:=floor(extract(epoch from new.created_at)/300)::bigint::text;
 perform public.enqueue_notification(v_partner,v_kind,v_ref,v_kind||':'||v_ref||':'||new.user_id||':'||v_slot);
 return new;
end $$;

-- Reminder pushes already queued or sent to this user on this local day.
create or replace function public.habit_pushes_today(p_user uuid,p_couple uuid,p_day date) returns integer
language sql stable security definer set search_path=public as $$
 select count(*)::integer from notification_outbox
 where user_id=p_user and couple_id=p_couple and kind in ('gentle_reminder','daily_urgent','daily_ready')
   and dedupe_key like 'daily-reminder:'||p_couple||':'||p_day||':%'
   and delivery_status not in ('skipped_completed','skipped_disabled','skipped_stale')
$$;

-- Runs hourly (cron atcha-scheduled-notifications, minute 1).
create or replace function public.enqueue_scheduled_notifications() returns integer
language plpgsql security definer set search_path=public as $$
declare r record; v_day date; v_hour integer; v_item uuid; v_added integer:=0;
 v_main integer; v_evening integer; v_slot text; v_kind text;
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
  -- Habit reminders: active couples only, at the user's hours, while today's
  -- question is unanswered, before the partner has answered, at most two.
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
  if v_hour=10 and (exists(select 1 from important_dates d where d.couple_id=r.id and
   (d.date=v_day or (d.recurring and to_char(d.date,'MM-DD')=to_char(v_day,'MM-DD') and d.date<v_day))) or
   (r.relationship_start<v_day and to_char(r.relationship_start,'MM-DD')=to_char(v_day,'MM-DD'))) then
   perform public.enqueue_notification(r.user_id,'anniversary',null,'anniversary:'||r.id||':'||v_day);
  end if;
 end loop;
 return v_added;
end $$;

-- A queued reminder also gives way when the partner answers first: the
-- "partner answered" push replaces it.
create or replace function public.on_answer_cancel_reminders() returns trigger
language plpgsql security definer set search_path=public as $$
#variable_conflict use_column
begin
 update notification_outbox o set sent_at=now(),delivery_status='skipped_completed',claimed_until=null
 from activities a join activity_items i on i.activity_id=a.id
 join couple_members m on m.couple_id=a.couple_id and m.left_at is null
 where i.id=new.item_id and a.kind='daily' and o.user_id=m.user_id and o.couple_id=a.couple_id
 and o.kind in ('daily_ready','gentle_reminder','daily_urgent') and o.sent_at is null
 and a.day=public.couple_day(a.couple_id);
 return new;
end $$;

-- The app reports a tap on a push, so delivery can be read end to end
-- (queued → provider accepted (sent_at) → opened).
create or replace function public.mark_notification_opened(p_id bigint) returns void
language sql security definer set search_path=public as $$
 update notification_outbox set opened_at=coalesce(opened_at,now()) where id=p_id and user_id=auth.uid()
$$;
revoke all on function public.mark_notification_opened(bigint) from public,anon;
grant execute on function public.mark_notification_opened(bigint) to authenticated;
revoke all on function public.habit_pushes_today(uuid,uuid,date),public.enqueue_scheduled_notifications(),
 public.on_context_message(),public.on_answer_cancel_reminders() from public,anon,authenticated;
revoke all on function public.enqueue_notification(uuid,text,uuid,text) from public,anon,authenticated;

-- Retire reminders queued under the old two-hour schedule.
update public.notification_outbox set sent_at=now(),delivery_status='skipped_stale',claimed_until=null
where sent_at is null and kind in ('gentle_reminder','daily_urgent','daily_ready');
