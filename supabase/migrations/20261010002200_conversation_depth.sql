-- Atcha HS 1.0.3 — deeper conversations: quote replies, reactions on single
-- messages, photo messages, and a live "threads" pulse.
--
-- Photo messages reuse the private couple-media bucket. Path:
-- <couple>/<thread>/<file>.jpg where <thread> is the conversation's activity
-- (or memory, already writable). A deleted message, thread or account queues
-- the photo for the media janitor. Older clients keep using send_message.
begin;

alter table public.discussion_messages
  add column reply_to uuid references public.discussion_messages(id) on delete set null,
  add column photo_path text,
  add column photo_width smallint check (photo_width between 1 and 8000),
  add column photo_height smallint check (photo_height between 1 and 8000);
-- A message has words, a photo, or both.
alter table public.discussion_messages drop constraint discussion_messages_body_check;
alter table public.discussion_messages add constraint discussion_messages_body_check
  check (char_length(body) <= 1000 and (char_length(body) >= 1 or photo_path is not null));

create table public.message_reactions (
  message_id uuid not null references public.discussion_messages(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  emoji text not null,
  created_at timestamptz not null default now(),
  primary key (message_id, user_id, emoji)
);
alter table public.message_reactions enable row level security;
create policy message_reactions_members on public.message_reactions for select to authenticated
  using (exists (select 1 from discussion_messages m where m.id = message_id and public.is_couple_member(m.couple_id)));
revoke all on public.message_reactions from public, anon, authenticated;
grant select on public.message_reactions to authenticated;

-- A conversation's activity is a valid photo owner, like a memory or a plan.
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

create or replace function public.message_reaction_summary(p_message uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object('emoji', s.emoji, 'count', s.n, 'mine', s.mine, 'user_ids', s.users)
         order by s.first_at, s.emoji), '[]'::jsonb)
  from (select r.emoji, count(*) as n, bool_or(r.user_id = auth.uid()) as mine,
               jsonb_agg(r.user_id order by r.created_at) as users, min(r.created_at) as first_at
        from message_reactions r where r.message_id = p_message group by r.emoji) s
$$;
revoke all on function public.message_reaction_summary(uuid) from public, anon, authenticated;

create or replace function public.message_json(m discussion_messages) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('id', m.id, 'activity_id', m.activity_id, 'memory_id', m.memory_id,
    'user_id', m.user_id, 'body', m.body, 'client_id', m.client_id, 'created_at', m.created_at,
    'mine', m.user_id = auth.uid(),
    'reply_to', (select jsonb_build_object('id', r.id, 'user_id', r.user_id,
                   'body', left(r.body, 140), 'has_photo', r.photo_path is not null)
                 from discussion_messages r where r.id = m.reply_to),
    'photo', case when m.photo_path is not null then
      jsonb_build_object('path', m.photo_path, 'width', m.photo_width, 'height', m.photo_height) end,
    'reactions', public.message_reaction_summary(m.id))
$$;
revoke all on function public.message_json(public.discussion_messages) from public, anon, authenticated;

create or replace function public.send_rich_message(
  p_activity uuid, p_memory uuid, p_body text, p_client_id uuid,
  p_reply_to uuid default null, p_photo_path text default null,
  p_photo_width integer default null, p_photo_height integer default null
) returns jsonb language plpgsql security definer set search_path = public as $$
declare v_existing discussion_messages; v_row discussion_messages; v_couple uuid; v_body text; v_owner uuid;
begin
  if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
  if p_client_id is null or num_nonnulls(p_activity,p_memory)<>1 then raise exception 'invalid_request' using errcode='22023'; end if;
  perform pg_advisory_xact_lock(hashtextextended(p_client_id::text,0));
  if (p_activity is not null and not public.can_discuss(p_activity)) or
     (p_memory is not null and not public.can_discuss_memory(p_memory)) then
    raise exception 'not_found' using errcode='P0002';
  end if;
  select * into v_existing from discussion_messages where client_id=p_client_id;
  if v_existing.id is not null then
    if v_existing.user_id<>auth.uid() or v_existing.activity_id is distinct from p_activity or v_existing.memory_id is distinct from p_memory then
      raise exception 'invalid_request' using errcode='22023';
    end if;
    return public.message_json(v_existing);
  end if;
  v_body := btrim(regexp_replace(coalesce(p_body,''),'[\x01-\x09\x0B-\x1F\x7F]','','g'));
  if char_length(v_body) > 1000 or (char_length(v_body) = 0 and p_photo_path is null) then
    raise exception 'invalid_request' using errcode='22023';
  end if;
  v_couple := public.my_couple_id();
  if p_reply_to is not null and not exists (
      select 1 from discussion_messages r where r.id = p_reply_to
      and r.activity_id is not distinct from p_activity and r.memory_id is not distinct from p_memory) then
    raise exception 'invalid_request' using errcode='22023';
  end if;
  if p_photo_path is not null then
    v_owner := coalesce(p_activity, p_memory);
    if p_photo_path !~ ('^' || v_couple::text || '/' || v_owner::text || '/[A-Za-z0-9_-]{8,64}\.jpg$')
       or not exists (select 1 from storage.objects o where o.bucket_id = 'couple-media' and o.name = p_photo_path)
       or coalesce(p_photo_width, 0) not between 1 and 8000 or coalesce(p_photo_height, 0) not between 1 and 8000 then
      raise exception 'invalid_request' using errcode='22023';
    end if;
  end if;
  if (select count(*) from (select 1 from discussion_messages where user_id=auth.uid() and created_at>now()-interval '1 hour' limit 120) r)>=120 then
    raise exception 'rate_limited' using errcode='P0001'; end if;
  insert into discussion_messages(activity_id,memory_id,couple_id,user_id,body,client_id,reply_to,photo_path,photo_width,photo_height)
  values(p_activity,p_memory,v_couple,auth.uid(),v_body,p_client_id,p_reply_to,p_photo_path,p_photo_width,p_photo_height)
  returning * into v_row;
  return public.message_json(v_row);
end $$;
revoke all on function public.send_rich_message(uuid,uuid,text,uuid,uuid,text,integer,integer) from public, anon;
grant execute on function public.send_rich_message(uuid,uuid,text,uuid,uuid,text,integer,integer) to authenticated;

create or replace function public.toggle_message_reaction(p_message uuid, p_emoji text, p_on boolean) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_emoji text := btrim(coalesce(p_emoji,'')); v_msg discussion_messages;
begin
  if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
  select * into v_msg from discussion_messages where id = p_message;
  if v_msg.id is null or not public.is_couple_member(v_msg.couple_id)
     or (v_msg.activity_id is not null and not public.can_discuss(v_msg.activity_id))
     or (v_msg.memory_id is not null and not public.can_discuss_memory(v_msg.memory_id)) then
    raise exception 'not_found' using errcode='P0002';
  end if;
  if char_length(v_emoji) not between 1 and 16 or v_emoji !~ '[^\x01-\x7F]'
     or v_emoji ~ '[[:space:]<>"''\\]' then raise exception 'invalid_request' using errcode='22023'; end if;
  if coalesce(p_on, true) then
    if (select count(*) from message_reactions where message_id = p_message and user_id = auth.uid() and emoji <> v_emoji) >= 8 then
      raise exception 'rate_limited' using errcode='P0001';
    end if;
    insert into message_reactions(message_id, user_id, emoji) values (p_message, auth.uid(), v_emoji) on conflict do nothing;
  else
    delete from message_reactions where message_id = p_message and user_id = auth.uid() and emoji = v_emoji;
  end if;
  perform public.bump_pulse(v_msg.couple_id, 'threads', coalesce(v_msg.activity_id, v_msg.memory_id));
  return public.message_reaction_summary(p_message);
end $$;
revoke all on function public.toggle_message_reaction(uuid, text, boolean) from public, anon;
grant execute on function public.toggle_message_reaction(uuid, text, boolean) to authenticated;

-- Photos leave with their message (and with the thread/couple cascade).
create or replace function public.queue_message_photo() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if old.photo_path is not null then
    insert into media_deletion_queue (storage_path, bucket) values (old.photo_path, 'couple-media') on conflict do nothing;
  end if;
  return old;
end $$;
revoke all on function public.queue_message_photo() from public, anon, authenticated;
create trigger discussion_messages_photo_delete after delete on public.discussion_messages
  for each row execute function public.queue_message_photo();

-- Every message (activity or memory thread) refreshes open threads live;
-- activity threads also refresh Today/sessions as before.
create or replace function public.pulse_on_message() returns trigger
language plpgsql security definer set search_path=public as $$
begin
  if new.activity_id is not null then
    perform public.bump_pulse(new.couple_id, public.activity_pulse_topic(new.activity_id), new.activity_id);
  end if;
  perform public.bump_pulse(new.couple_id, 'threads', coalesce(new.activity_id, new.memory_id));
  return new;
end $$;

-- Item and memory reactions refresh open threads too.
create or replace function public.pulse_on_reaction() returns trigger
language plpgsql security definer set search_path=public as $$
declare v_couple uuid; v_ref uuid;
begin
  if tg_table_name = 'memory_reactions' then
    v_ref := coalesce(new.memory_id, old.memory_id);
    select couple_id into v_couple from memories where id = v_ref;
  else
    v_ref := coalesce(new.activity_id, old.activity_id);
    select couple_id into v_couple from activities where id = v_ref;
  end if;
  perform public.bump_pulse(v_couple, 'threads', v_ref);
  return coalesce(new, old);
end $$;
revoke all on function public.pulse_on_reaction() from public, anon, authenticated;
create trigger memory_reactions_pulse after insert or delete on public.memory_reactions
  for each row execute function public.pulse_on_reaction();
create trigger activity_reactions_pulse after insert or delete on public.activity_reactions
  for each row execute function public.pulse_on_reaction();

commit;
