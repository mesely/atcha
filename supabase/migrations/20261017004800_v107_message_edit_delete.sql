-- Atcha HS 1.0.7 (lock): edit or delete your own message in a thread.
--
-- Additive only: one nullable column, two functions, one trigger. A partner's
-- message can never be changed or removed by the other partner; couple
-- isolation is the same as for sending. Deleting removes the message for both
-- of you (there is no "delete for me"): replies keep their place and lose the
-- quote (reply_to … on delete set null), reactions go with it (cascade), a
-- photo is queued for removal by the existing trigger.

begin;

alter table public.discussion_messages add column if not exists edited_at timestamptz;

create or replace function public.message_json(m discussion_messages) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('id', m.id, 'activity_id', m.activity_id, 'memory_id', m.memory_id,
    'user_id', m.user_id, 'body', m.body, 'client_id', m.client_id, 'created_at', m.created_at,
    'edited_at', m.edited_at,
    'mine', m.user_id = auth.uid(),
    'reply_to', (select jsonb_build_object('id', r.id, 'user_id', r.user_id,
                   'body', left(r.body, 140), 'has_photo', r.photo_path is not null)
                 from discussion_messages r where r.id = m.reply_to),
    'photo', case when m.photo_path is not null then
      jsonb_build_object('path', m.photo_path, 'width', m.photo_width, 'height', m.photo_height) end,
    'reactions', public.message_reaction_summary(m.id))
$$;
revoke all on function public.message_json(public.discussion_messages) from public, anon, authenticated;

-- Your own message, in your own couple; anything else reads as not found.
create or replace function public.own_message(p_message uuid) returns discussion_messages
language plpgsql stable security definer set search_path = public as $$
declare v discussion_messages;
begin
  if auth.uid() is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  select * into v from discussion_messages where id = p_message;
  if v.id is null or v.user_id <> auth.uid() or not public.is_couple_member(v.couple_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  return v;
end $$;
revoke all on function public.own_message(uuid) from public, anon, authenticated;

create or replace function public.edit_message(p_message uuid, p_body text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v discussion_messages := public.own_message(p_message);
        v_body text := btrim(coalesce(p_body, ''));
begin
  if char_length(v_body) > 1000 or (char_length(v_body) = 0 and v.photo_path is null) then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if v_body is distinct from v.body then
    update discussion_messages set body = v_body, edited_at = now() where id = v.id returning * into v;
  end if;
  return public.message_json(v);
end $$;
revoke all on function public.edit_message(uuid, text) from public, anon;
grant execute on function public.edit_message(uuid, text) to authenticated;

create or replace function public.delete_message(p_message uuid) returns boolean
language plpgsql security definer set search_path = public as $$
declare v discussion_messages := public.own_message(p_message);
begin
  delete from discussion_messages where id = v.id;
  return true;
end $$;
revoke all on function public.delete_message(uuid) from public, anon;
grant execute on function public.delete_message(uuid) to authenticated;

-- An edit or a delete refreshes the open thread the way a new message does
-- (same pulse topics; no new channel).
create or replace function public.pulse_on_message_change() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_couple uuid; v_activity uuid; v_memory uuid; v_topic text;
begin
  if tg_op = 'DELETE' then
    v_couple := old.couple_id; v_activity := old.activity_id; v_memory := old.memory_id;
  else
    v_couple := new.couple_id; v_activity := new.activity_id; v_memory := new.memory_id;
  end if;
  -- A message removed along with its activity, memory or couple (cascade)
  -- has nothing left to refresh: no pulse, and never an error that would
  -- stop that deletion.
  if v_activity is not null then
    v_topic := public.activity_pulse_topic(v_activity);
    if v_topic is null then return null; end if;
    perform public.bump_pulse(v_couple, v_topic, v_activity);
  else
    if not exists (select 1 from memories where id = v_memory) then return null; end if;
    perform public.bump_pulse(v_couple, 'memories', v_memory);
  end if;
  perform public.bump_pulse(v_couple, 'threads', coalesce(v_activity, v_memory));
  return null;
end $$;
revoke all on function public.pulse_on_message_change() from public, anon, authenticated;
drop trigger if exists messages_pulse_change on public.discussion_messages;
create trigger messages_pulse_change after update of body or delete on public.discussion_messages
  for each row execute function public.pulse_on_message_change();

commit;
