-- Atcha HS 1.0.3 — a saved date idea can become "our plan".
--
-- Additive on saved_date_ideas (old rows stay plain saves, nothing is
-- rewritten). Every field is optional:
--   venue         free text ("Mekân"), 1–80 characters, no maps/business API
--   photo_path    couple-media/<couple>/<plan_id>/<random>.jpg — the same
--                 bucket, metadata stripping and signed URLs as Anılar
--   plan_when     'date'          an exact calendar day (plan_date)
--                 'this_week'     broad: the rest of the current week
--                 'this_weekend'  broad: the coming Saturday–Sunday
--                 'next_week'     broad: next Monday–Sunday
--                 For a broad choice the server stores the resolved window
--                 (window_start … window_end, in the couple's timezone, on
--                 the day it was chosen). A broad choice is never stored as a
--                 fake exact date.
--   remind        one reminder the day before an exact date (10:00 in the
--                 couple's timezone, to both partners, if their "Planlarınız"
--                 notifications are on). Broad windows get no reminder: there
--                 is no honest "tomorrow" to announce.
-- Plans are couple-shared like the saves themselves (either partner edits),
-- and stay readable and editable whatever the couple's Atcha+ access is.

alter table public.saved_date_ideas
  add column plan_id uuid not null default gen_random_uuid(),
  add column venue text check (venue is null or char_length(btrim(venue)) between 1 and 80),
  add column photo_path text,
  add column plan_when text check (plan_when in ('date', 'this_week', 'this_weekend', 'next_week')),
  add column plan_date date,
  add column window_start date,
  add column window_end date,
  add column remind boolean not null default true,
  add column updated_at timestamptz not null default now(),
  add column updated_by uuid references auth.users (id) on delete set null;
alter table public.saved_date_ideas add constraint saved_date_ideas_when_shape check (
  (plan_when is null and plan_date is null and window_start is null and window_end is null)
  or (plan_when = 'date' and plan_date is not null and window_start is null and window_end is null)
  or (plan_when in ('this_week', 'this_weekend', 'next_week') and plan_date is null
      and window_start is not null and window_end >= window_start));
create unique index saved_date_ideas_plan on public.saved_date_ideas (plan_id);

-- The broad windows, from the day they were chosen (ISO weeks: Monday first).
create or replace function public.plan_window(p_when text, p_today date) returns daterange
language sql immutable as $$
  select case p_when
    when 'this_week' then daterange(p_today, p_today + (7 - extract(isodow from p_today)::int), '[]')
    when 'this_weekend' then case
      when extract(isodow from p_today) = 7 then daterange(p_today, p_today, '[]')
      when extract(isodow from p_today) = 6 then daterange(p_today, p_today + 1, '[]')
      else daterange(p_today + (6 - extract(isodow from p_today)::int),
                     p_today + (7 - extract(isodow from p_today)::int), '[]') end
    when 'next_week' then daterange(p_today + (8 - extract(isodow from p_today)::int),
                                    p_today + (14 - extract(isodow from p_today)::int), '[]')
  end
$$;

create or replace function public.date_plan_json(s saved_date_ideas) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'plan_id', s.plan_id, 'idea_id', s.idea_id, 'venue', s.venue, 'photo_path', s.photo_path,
    'when', s.plan_when, 'date', s.plan_date, 'window_start', s.window_start, 'window_end', s.window_end,
    'remind', s.remind, 'saved_at', s.saved_at, 'updated_at', s.updated_at,
    'saved_by_me', s.saved_by = auth.uid(), 'updated_by_me', s.updated_by = auth.uid())
$$;

-- May this couple save an idea it has not saved before? (Readable ideas only;
-- the Atcha+ access migration narrows this for couples on the free plan.)
create or replace function public.idea_saveable(p_couple uuid, p_idea text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from date_ideas d where d.id = p_idea and d.is_active
                 and (not d.is_premium or public.couple_is_premium(p_couple)))
$$;
revoke all on function public.idea_saveable(uuid, text) from public, anon, authenticated;

create or replace function public.set_date_idea_saved(p_idea text, p_saved boolean) returns boolean
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_couple := public.ensure_couple(null);
  if not coalesce(p_saved, false) then
    delete from saved_date_ideas where couple_id = v_couple and idea_id = p_idea;
    return false;
  end if;
  if exists (select 1 from saved_date_ideas where couple_id = v_couple and idea_id = p_idea) then
    return true;
  end if;
  if not public.idea_saveable(v_couple, p_idea) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  insert into saved_date_ideas (couple_id, idea_id, saved_by, updated_by)
  values (v_couple, p_idea, auth.uid(), auth.uid())
  on conflict (couple_id, idea_id) do nothing;
  return true;
end $$;

-- Saves the idea if needed and replaces its plan with exactly these values
-- (null clears a field). The app always sends the whole plan, so two edits
-- never merge into something neither partner chose.
--   p_when 'date' needs p_date (today … 5 years ahead in the couple's zone);
--   broad choices ignore p_date; null clears the timing.
--   p_photo_path must be <couple>/<plan_id>/<file> (uploaded first, by the
--   same storage policy as memory photos); a replaced or cleared photo is
--   queued for deletion.
-- → date_plan_json
create or replace function public.save_date_plan(
  p_idea text,
  p_venue text default null,
  p_when text default null,
  p_date date default null,
  p_photo_path text default null,
  p_remind boolean default true
) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid;
  v_row saved_date_ideas;
  v_today date;
  v_window daterange;
  v_venue text := nullif(regexp_replace(btrim(coalesce(p_venue, '')), '\s+', ' ', 'g'), '');
  v_parts text[];
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_couple := public.ensure_couple(null);
  v_today := public.couple_day(v_couple);
  if v_venue is not null and (char_length(v_venue) > 80 or v_venue ~ '[<>[:cntrl:]]') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if p_when is not null and p_when not in ('date', 'this_week', 'this_weekend', 'next_week') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if p_when = 'date' and (p_date is null or p_date < v_today or p_date > v_today + 365 * 5) then
    raise exception 'invalid_date' using errcode = '22023';
  end if;

  select * into v_row from saved_date_ideas where couple_id = v_couple and idea_id = p_idea for update;
  if not found then
    if not public.idea_saveable(v_couple, p_idea) then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    insert into saved_date_ideas (couple_id, idea_id, saved_by, updated_by)
    values (v_couple, p_idea, auth.uid(), auth.uid())
    on conflict (couple_id, idea_id) do nothing;
    select * into v_row from saved_date_ideas where couple_id = v_couple and idea_id = p_idea for update;
  end if;

  if p_photo_path is not null and p_photo_path is distinct from v_row.photo_path then
    v_parts := string_to_array(p_photo_path, '/');
    if array_length(v_parts, 1) <> 3 or public.try_uuid(v_parts[1]) is distinct from v_couple
       or public.try_uuid(v_parts[2]) is distinct from v_row.plan_id
       or v_parts[3] !~ '^[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png|webp|heic)$' then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
  end if;

  v_window := case when p_when in ('this_week', 'this_weekend', 'next_week')
    then public.plan_window(p_when, v_today) end;
  update saved_date_ideas set
    venue = v_venue,
    photo_path = p_photo_path,
    plan_when = p_when,
    plan_date = case when p_when = 'date' then p_date end,
    window_start = lower(v_window),
    window_end = upper(v_window) - 1,
    remind = coalesce(p_remind, true),
    updated_at = now(),
    updated_by = auth.uid()
  where couple_id = v_couple and idea_id = p_idea
  returning * into v_row;
  return public.date_plan_json(v_row);
end $$;
revoke all on function public.save_date_plan(text, text, text, date, text, boolean) from public, anon;
grant execute on function public.save_date_plan(text, text, text, date, text, boolean) to authenticated;

-- Photos that leave a plan (replaced, cleared, plan forgotten, couple
-- purged) go to the media janitor like memory photos; a pending reminder for
-- a changed or forgotten plan never goes out.
create or replace function public.date_plan_changed() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_old saved_date_ideas := old;
begin
  if tg_op = 'DELETE' or v_old.photo_path is distinct from new.photo_path then
    if v_old.photo_path is not null then
      insert into media_deletion_queue (storage_path) values (v_old.photo_path) on conflict do nothing;
    end if;
  end if;
  if tg_op = 'DELETE' or v_old.plan_date is distinct from new.plan_date or not new.remind then
    update notification_outbox set sent_at = now(), delivery_status = 'skipped_stale', claimed_until = null
    where kind = 'date_plan_reminder' and ref_id = v_old.plan_id and sent_at is null;
  end if;
  perform public.bump_pulse(v_old.couple_id, 'plans', v_old.plan_id);
  return case when tg_op = 'DELETE' then old else new end;
end $$;
create trigger saved_date_ideas_changed after update or delete on public.saved_date_ideas
  for each row execute function public.date_plan_changed();

create or replace function public.date_plan_added() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform public.bump_pulse(new.couple_id, 'plans', new.plan_id);
  return new;
end $$;
create trigger saved_date_ideas_added after insert on public.saved_date_ideas
  for each row execute function public.date_plan_added();
revoke all on function public.date_plan_changed(), public.date_plan_added() from public, anon, authenticated;

-- Plan photos use the memory photos' bucket and policy: writable by members
-- into one of their own plans, readable by members (also a plan carried over
-- from a solo space, whose path keeps the old prefix).
create or replace function public.can_access_media_path(p_name text, p_write boolean) returns boolean
language plpgsql stable security definer set search_path = public, storage as $$
declare
  v_parts text[] := string_to_array(p_name, '/');
  v_couple uuid;
  v_owner uuid;
begin
  if array_length(v_parts, 1) <> 3 or v_parts[3] !~ '^[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png|webp|heic)$' then
    return false;
  end if;
  v_couple := public.try_uuid(v_parts[1]);
  v_owner := public.try_uuid(v_parts[2]);
  if v_couple is null or v_owner is null then
    return false;
  end if;
  if public.is_couple_member(v_couple) then
    return not p_write
      or exists (select 1 from memories m where m.id = v_owner and m.couple_id = v_couple)
      or exists (select 1 from saved_date_ideas s where s.plan_id = v_owner and s.couple_id = v_couple);
  end if;
  return not p_write and (
    exists (select 1 from memory_media mm
            where mm.storage_path = p_name and mm.memory_id = v_owner and public.is_couple_member(mm.couple_id))
    or exists (select 1 from saved_date_ideas s
               where s.photo_path = p_name and s.plan_id = v_owner and public.is_couple_member(s.couple_id)));
end $$;

-- Joining a partner carries the solo space's plans with everything in them.
create or replace function public.carry_over_solo_space(p_from uuid, p_to uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if p_from is null or p_to is null or p_from = p_to
     or (select status from couples where id = p_from) is distinct from 'solo' then
    return;
  end if;
  update memories set couple_id = p_to where couple_id = p_from;
  update memory_media set couple_id = p_to where couple_id = p_from;
  update important_dates set couple_id = p_to where couple_id = p_from;
  -- Move whole plans (photo, venue, date) unless the shared space already
  -- saved that idea; then the shared plan wins and fills only what it lacks.
  update saved_date_ideas t set
    venue = coalesce(t.venue, f.venue),
    plan_when = coalesce(t.plan_when, f.plan_when),
    plan_date = case when t.plan_when is null then f.plan_date else t.plan_date end,
    window_start = case when t.plan_when is null then f.window_start else t.window_start end,
    window_end = case when t.plan_when is null then f.window_end else t.window_end end
  from saved_date_ideas f
  where f.couple_id = p_from and t.couple_id = p_to and t.idea_id = f.idea_id;
  update saved_date_ideas f set couple_id = p_to
  where f.couple_id = p_from
    and not exists (select 1 from saved_date_ideas t where t.couple_id = p_to and t.idea_id = f.idea_id);
  delete from saved_date_ideas where couple_id = p_from;
  update couples t set relationship_start = f.relationship_start
  from couples f
  where t.id = p_to and f.id = p_from and t.relationship_start is null and f.relationship_start is not null;
end $$;
revoke execute on function public.carry_over_solo_space(uuid, uuid) from public, anon, authenticated;

-- ─────────────────────────────────────────────────────────────────────────
-- Notifications: the plan reminder and a direct important-day push.
-- ─────────────────────────────────────────────────────────────────────────
alter table public.notification_prefs add column date_plans boolean not null default true;

alter table public.notification_outbox drop constraint notification_outbox_kind_check;
alter table public.notification_outbox add constraint notification_outbox_kind_check check (kind in (
 'daily_ready','partner_answered','reveal_ready','partner_reacted','game_started','game_turn','game_results',
 'guide_started','guide_turn','guide_results','question_asked','question_answered','partner_joined','partner_left',
 'anniversary','milestone','gentle_reminder','daily_urgent','premium_shared','discussion_message','memory_added',
 'memory_message','date_plan_reminder','important_date'));

create or replace function public.pref_allows(p_user uuid,p_kind text) returns boolean
language sql stable security definer set search_path=public as $$
 select case
 when p_kind='daily_ready' then coalesce(p.daily_question,true)
 when p_kind in ('gentle_reminder','daily_urgent') then coalesce(p.daily_question,true) and coalesce(p.gentle_reminder,true)
 when p_kind in ('discussion_message','memory_message') then coalesce(p.messages,true) and (p_kind<>'memory_message' or coalesce(p.memories,true))
 when p_kind='memory_added' then coalesce(p.memories,true)
 when p_kind='partner_reacted' then coalesce(p.reactions,true)
 when p_kind in ('anniversary','milestone','important_date') then coalesce(p.milestones,true)
 when p_kind='date_plan_reminder' then coalesce(p.date_plans,true)
 when p_kind in ('partner_answered','reveal_ready','game_started','game_turn','game_results','guide_started','guide_turn','guide_results','question_asked','question_answered') then coalesce(p.partner_activity,true)
 else true end from (select 1) x left join notification_prefs p on p.user_id=p_user
$$;

-- Runs hourly (cron atcha-scheduled-notifications, minute 1). Unchanged
-- reminders; at 10:00 local: an important day names its own row (the push
-- opens that day), the relationship anniversary stays `anniversary`, and a
-- plan whose exact date is tomorrow sends one `date_plan_reminder` to each
-- partner (dedupe: plan + date, so a moved date reminds again, once).
create or replace function public.enqueue_scheduled_notifications() returns integer
language plpgsql security definer set search_path=public as $$
declare r record; v_day date; v_hour integer; v_item uuid; v_added integer:=0;
 v_main integer; v_evening integer; v_slot text; v_kind text; d record;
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
  if v_hour=10 then
   for d in select id from important_dates where couple_id=r.id and
     (date=v_day or (recurring and to_char(date,'MM-DD')=to_char(v_day,'MM-DD') and date<v_day))
   loop
    perform public.enqueue_notification(r.user_id,'important_date',d.id,'important-date:'||d.id||':'||v_day);
   end loop;
   if r.relationship_start<v_day and to_char(r.relationship_start,'MM-DD')=to_char(v_day,'MM-DD') then
    perform public.enqueue_notification(r.user_id,'anniversary',null,'anniversary:'||r.id||':'||v_day);
   end if;
   for d in select plan_id,plan_date from saved_date_ideas
     where couple_id=r.id and plan_when='date' and remind and plan_date=v_day+1
   loop
    perform public.enqueue_notification(r.user_id,'date_plan_reminder',d.plan_id,'plan:'||d.plan_id||':'||d.plan_date);
   end loop;
  end if;
 end loop;
 return v_added;
end $$;
revoke all on function public.enqueue_scheduled_notifications() from public, anon, authenticated;
