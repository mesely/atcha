-- Atcha HS 1.0.8 — Zaman kapsülü.
--
-- One open capsule per person: up to 1,000 characters and one photo, sealed
-- for 30 days to 2 years. Once sealed it cannot be edited, only deleted (the
-- app asks first). Until the opening day the content is locked on the SERVER:
-- there is no table access at all (RLS on, every grant revoked), the RPCs
-- return metadata only (when it opens, whether there is a photo), and the
-- photo's storage path is unreadable for everyone, its author and partner
-- included. On the day both get one notification; opening it turns the
-- capsule into a memory (Anılar) for the couple, with the same id.
begin;

create table if not exists public.time_capsules (
  id uuid primary key,
  couple_id uuid not null references public.couples (id) on delete cascade,
  author_id uuid not null references auth.users (id) on delete cascade,
  body text check (body is null or char_length(body) between 1 and 1000),
  photo_path text,
  created_at timestamptz not null default now(),
  sealed_at timestamptz,
  opens_on date,
  opened_at timestamptz,
  check (sealed_at is null or (body is not null and opens_on is not null))
);
-- One open (draft or sealed, not yet opened) capsule per person.
create unique index if not exists time_capsules_one_open on public.time_capsules (author_id) where opened_at is null;
create index if not exists time_capsules_couple on public.time_capsules (couple_id);
alter table public.time_capsules enable row level security;
revoke all on public.time_capsules from anon, authenticated;

-- ─── the photo: nobody reads it before the day ──────────────────────────────
-- <couple_id>/<capsule_id>/<random>.jpg in the private couple-media bucket.
-- Written only by the author while the capsule is still a draft; readable by
-- the couple only once opened (the memory then carries the same path).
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
  if exists (select 1 from time_capsules c where c.id = v_owner) then
    return public.is_couple_member(v_couple) and exists (
      select 1 from time_capsules c
      where c.id = v_owner and c.couple_id = v_couple
        and ((p_write and c.author_id = auth.uid() and c.sealed_at is null)
          or (not p_write and c.opened_at is not null)));
  end if;
  if public.is_couple_member(v_couple) then
    return not p_write
      or exists (select 1 from memories m where m.id = v_owner and m.couple_id = v_couple)
      or exists (select 1 from saved_date_ideas s where s.plan_id = v_owner and s.couple_id = v_couple)
      or (exists (select 1 from activities a where a.id = v_owner and a.couple_id = v_couple)
          and public.can_discuss(v_owner));
  end if;
  return not p_write and (
    exists (select 1 from memory_media mm
            where mm.storage_path = p_name and mm.memory_id = v_owner and public.is_couple_member(mm.couple_id))
    or exists (select 1 from saved_date_ideas s
               where s.photo_path = p_name and s.plan_id = v_owner and public.is_couple_member(s.couple_id)));
end $$;

-- ─── RPCs ───────────────────────────────────────────────────────────────────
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
    'opened', coalesce((
      select jsonb_agg(jsonb_build_object('id', c.id, 'author_id', c.author_id, 'opened_at', c.opened_at,
                                          'mine', c.author_id = p_uid) order by c.opened_at desc)
      from (select * from time_capsules where couple_id = p_couple and opened_at is not null
            order by opened_at desc limit 6) c), '[]'::jsonb));
end $$;
revoke all on function public.capsule_json(uuid, uuid) from public, anon, authenticated;

create or replace function public.capsule_state() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  return public.capsule_json(v_couple, auth.uid());
end $$;

-- Step 1 (only when there is a photo): claim an id so the photo can be uploaded.
create or replace function public.capsule_begin(p_id uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_old time_capsules;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('capsule:' || v_uid::text, 0));
  select * into v_old from time_capsules where author_id = v_uid and opened_at is null;
  if v_old.id is not null then
    if v_old.sealed_at is not null then
      raise exception 'capsule_exists' using errcode = 'P0001';
    end if;
    -- An abandoned draft is replaced; its photo (if any) goes to the janitor.
    if v_old.photo_path is not null then
      insert into media_deletion_queue (storage_path) values (v_old.photo_path) on conflict do nothing;
    end if;
    delete from time_capsules where id = v_old.id;
  end if;
  insert into time_capsules (id, couple_id, author_id) values (p_id, v_couple, v_uid);
  return public.capsule_json(v_couple, v_uid);
end $$;

-- Step 2: seal it. The date must be 30 days to 2 years away (couple's calendar).
create or replace function public.capsule_seal(p_id uuid, p_body text, p_opens_on date, p_photo_path text default null) returns jsonb
language plpgsql security definer set search_path = public, storage as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_today date;
  v_body text := btrim(coalesce(p_body, ''));
  c time_capsules;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  v_today := public.couple_day(v_couple);
  perform pg_advisory_xact_lock(hashtextextended('capsule:' || v_uid::text, 0));
  select * into c from time_capsules where id = p_id and author_id = v_uid and couple_id = v_couple for update;
  if c.id is null then
    -- No photo: the draft step is skipped.
    if p_photo_path is not null or exists (select 1 from time_capsules where author_id = v_uid and opened_at is null) then
      raise exception 'capsule_exists' using errcode = 'P0001';
    end if;
    insert into time_capsules (id, couple_id, author_id) values (p_id, v_couple, v_uid) returning * into c;
  end if;
  if c.sealed_at is not null then
    raise exception 'capsule_exists' using errcode = 'P0001';
  end if;
  if char_length(v_body) < 1 or char_length(v_body) > 1000 then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if p_opens_on is null or p_opens_on < v_today + 30 or p_opens_on > v_today + 730 then
    raise exception 'invalid_date' using errcode = 'P0001';
  end if;
  if p_photo_path is not null then
    if p_photo_path !~ ('^' || v_couple::text || '/' || p_id::text || '/[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png|webp|heic)$')
       or not exists (select 1 from storage.objects o where o.bucket_id = 'couple-media' and o.name = p_photo_path) then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
  end if;
  update time_capsules set body = v_body, opens_on = p_opens_on, photo_path = p_photo_path, sealed_at = now()
  where id = p_id;
  return public.capsule_json(v_couple, v_uid);
end $$;

-- Only the author, only before it opens; the app asks to confirm first.
create or replace function public.capsule_delete(p_id uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  c time_capsules;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  select * into c from time_capsules where id = p_id and author_id = v_uid and opened_at is null for update;
  if c.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if c.photo_path is not null then
    insert into media_deletion_queue (storage_path) values (c.photo_path) on conflict do nothing;
  end if;
  delete from time_capsules where id = c.id;
  return public.capsule_json(v_couple, v_uid);
end $$;

-- On or after the day, either of you can open it: it becomes a memory for both.
create or replace function public.capsule_open(p_id uuid, p_title text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  c time_capsules;
  v_title text := left(btrim(coalesce(p_title, '')), 80);
  v_claim text := current_setting('request.jwt.claim.sub', true);
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  select * into c from time_capsules where id = p_id and couple_id = v_couple for update;
  if c.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if c.sealed_at is null or c.opens_on > public.couple_day(v_couple) then
    raise exception 'not_today' using errcode = 'P0001';
  end if;
  if c.opened_at is null then
    update time_capsules set opened_at = now() where id = c.id;
    -- The memory is the author's: the row triggers stamp whoever is acting, so
    -- act as the author for these two inserts only (transaction-local).
    perform set_config('request.jwt.claim.sub', c.author_id::text, true);
    insert into memories (id, couple_id, created_by, title, body, happened_on, category)
    values (c.id, c.couple_id, c.author_id, case when char_length(v_title) = 0 then 'Zaman kapsülü' else v_title end,
            c.body, c.opens_on, 'milestone');
    if c.photo_path is not null then
      insert into memory_media (memory_id, couple_id, storage_path, position, created_by)
      values (c.id, c.couple_id, c.photo_path, 0, c.author_id);
    end if;
    perform set_config('request.jwt.claim.sub', coalesce(v_claim, ''), true);
    -- Opening is not "added a memory": the day's notification already told you.
    delete from notification_outbox where dedupe_key = 'memory_added:' || c.id;
  end if;
  return public.capsule_json(v_couple, v_uid) || jsonb_build_object('opened_id', c.id);
end $$;

revoke all on function public.capsule_state(), public.capsule_begin(uuid),
  public.capsule_seal(uuid, text, date, text), public.capsule_delete(uuid), public.capsule_open(uuid, text)
  from public, anon;
grant execute on function public.capsule_state(), public.capsule_begin(uuid),
  public.capsule_seal(uuid, text, date, text), public.capsule_delete(uuid), public.capsule_open(uuid, text)
  to authenticated;

-- ─── the day: one notification to each of you ───────────────────────────────
alter table public.notification_outbox drop constraint notification_outbox_kind_check;
alter table public.notification_outbox add constraint notification_outbox_kind_check check (kind in (
 'game_nudge','guide_nudge','question_nudge','duel_invite','daily_ready','partner_answered','reveal_ready','partner_reacted','game_started','game_turn','game_results',
 'guide_started','guide_turn','guide_results','question_asked','question_answered','partner_joined','partner_left',
 'anniversary','milestone','gentle_reminder','daily_urgent','premium_shared','discussion_message','memory_added',
 'memory_message','date_plan_reminder','important_date','weekly_report','capsule_ready'));

create or replace function public.pref_allows(p_user uuid, p_kind text)
 returns boolean
 language sql
 stable security definer
 set search_path to 'public'
as $function$
 select coalesce(p.enabled,true) and case
 when p_kind='daily_ready' then coalesce(p.daily_question,true)
 when p_kind in ('gentle_reminder','daily_urgent') then coalesce(p.daily_question,true) and coalesce(p.gentle_reminder,true)
 when p_kind in ('discussion_message','memory_message') then coalesce(p.messages,true) and (p_kind<>'memory_message' or coalesce(p.memories,true))
 when p_kind='memory_added' then coalesce(p.memories,true)
 when p_kind='partner_reacted' then coalesce(p.reactions,true)
 when p_kind in ('anniversary','milestone','important_date','capsule_ready') then coalesce(p.milestones,true)
 when p_kind='date_plan_reminder' then coalesce(p.date_plans,true)
 when p_kind in ('game_nudge','guide_nudge','question_nudge','duel_invite','partner_answered','reveal_ready','game_started','game_turn','game_results','guide_started','guide_turn','guide_results','question_asked','question_answered') then coalesce(p.partner_activity,true)
 else true end from (select 1) x left join notification_prefs p on p.user_id=p_user
$function$;

create or replace function public.inbox_section(p_kind text)
 returns text
 language sql
 immutable
 set search_path to 'public'
as $function$
  select case
    when p_kind in ('discussion_message','memory_message') then 'messages'
    when p_kind in ('weekly_report','game_nudge','guide_nudge','question_nudge','duel_invite','partner_answered','reveal_ready',
                    'partner_reacted','game_started','game_turn','game_results','guide_started',
                    'guide_turn','guide_results','question_asked','question_answered','memory_added',
                    'partner_joined','premium_shared') then 'activity'
    when p_kind in ('date_plan_reminder','important_date','anniversary','milestone','capsule_ready') then 'dates'
  end
$function$;

create or replace function public.notification_target(p_kind text, p_ref uuid, out target_type text, out target_id uuid, out group_key text)
 returns record
 language plpgsql
 stable security definer
 set search_path to 'public'
as $function$
declare
  v_activity activities;
begin
  case
    when p_kind='capsule_ready' then
      target_type:='capsule'; target_id:=p_ref;
    when p_kind='weekly_report' then
      target_type:='weekly_report'; target_id:=p_ref; group_key:='week:'||p_ref;
    when p_kind = 'duel_invite' then
      target_type := 'duel'; target_id := p_ref;
    when p_kind = 'discussion_message' then
      target_type := 'thread'; target_id := p_ref; group_key := 'messages';
    when p_kind = 'memory_message' then
      target_type := 'memory_thread'; target_id := p_ref; group_key := 'messages';
    when p_kind = 'memory_added' then
      target_type := 'memory'; target_id := p_ref;
    when p_kind in ('game_nudge','game_started', 'game_turn', 'game_results') then
      target_type := 'session'; target_id := p_ref; group_key := 'act:' || p_ref;
    when p_kind in ('guide_nudge','guide_started', 'guide_turn', 'guide_results') then
      target_type := 'guide_session'; target_id := p_ref; group_key := 'act:' || p_ref;
    when p_kind in ('question_nudge','partner_answered', 'reveal_ready', 'partner_reacted', 'question_asked', 'question_answered') then
      select a.* into v_activity from activity_items i join activities a on a.id = i.activity_id where i.id = p_ref;
      if v_activity.id is null then
        target_type := 'today';
      elsif p_kind = 'partner_reacted' and v_activity.kind in ('game', 'guide') then
        target_type := 'thread'; target_id := v_activity.id;
      elsif v_activity.kind = 'game' then
        target_type := 'session'; target_id := v_activity.id;
      elsif v_activity.kind = 'guide' then
        target_type := 'guide_session'; target_id := v_activity.id;
      else
        target_type := 'item'; target_id := p_ref;
      end if;
      if v_activity.id is not null then group_key := 'act:' || v_activity.id; end if;
    when p_kind = 'date_plan_reminder' then
      target_type := 'plan'; target_id := p_ref;
    when p_kind = 'important_date' then
      target_type := 'important_date'; target_id := p_ref;
    when p_kind in ('anniversary', 'milestone', 'partner_joined', 'partner_left') then
      target_type := 'us';
    when p_kind = 'premium_shared' then
      target_type := 'premium';
    else
      target_type := 'today';
  end case;
end $function$;

-- Hourly job: at 09:00 local on the opening day, tell both of you.
create or replace function public.enqueue_capsule_notifications() returns integer
language plpgsql security definer set search_path = public as $$
declare
  r record;
  v_added integer := 0;
begin
  for r in
    select c.id as capsule_id, c.couple_id, m.user_id
    from time_capsules c
    join couples cp on cp.id = c.couple_id and cp.status = 'active'
    join couple_members m on m.couple_id = c.couple_id and m.left_at is null
    where c.sealed_at is not null and c.opened_at is null
      and c.opens_on = (now() at time zone cp.timezone)::date
      and extract(hour from (now() at time zone cp.timezone)) >= 9
  loop
    perform public.enqueue_notification(r.user_id, 'capsule_ready', r.capsule_id, 'capsule-ready:' || r.capsule_id || ':' || r.user_id);
    v_added := v_added + 1;
  end loop;
  return v_added;
end $$;
revoke all on function public.enqueue_capsule_notifications() from public, anon, authenticated;
grant execute on function public.enqueue_capsule_notifications() to service_role;

do $$
begin
  if to_regnamespace('cron') is not null then
    perform cron.schedule('atcha-capsule-notifications', '7 * * * *', 'select public.enqueue_capsule_notifications()');
  end if;
exception when others then
  null;
end $$;

commit;
