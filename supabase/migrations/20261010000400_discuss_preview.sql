-- Atcha HS 1.0.3 — Konuş history rows read like conversations.
--
-- discussion_reads keeps when each person last opened a thread (own rows
-- only), so a row can show an unread dot; discussion_row adds the newest
-- message as a one-line, in-app preview and that unread flag. Opening a
-- thread calls mark_discussion_read.

create table public.discussion_reads (
  activity_id uuid not null references public.activities (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  read_at timestamptz not null default now(),
  primary key (activity_id, user_id)
);
alter table public.discussion_reads enable row level security;
create policy discussion_reads_own on public.discussion_reads for select to authenticated
  using (user_id = auth.uid());
revoke all on public.discussion_reads from anon;
revoke insert, update, delete, truncate, trigger, references on public.discussion_reads from authenticated;

create or replace function public.mark_discussion_read(p_activity uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if not exists (select 1 from activities a where a.id = p_activity and public.is_couple_member(a.couple_id)) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  insert into discussion_reads (activity_id, user_id) values (p_activity, auth.uid())
  on conflict (activity_id, user_id) do update set read_at = now();
end $$;
revoke all on function public.mark_discussion_read(uuid) from public, anon;
grant execute on function public.mark_discussion_read(uuid) to authenticated;

create or replace function public.discussion_row(p_activity activities) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', p_activity.id, 'kind', p_activity.kind, 'category', public.activity_category(p_activity),
    'daily_slot', p_activity.daily_slot,
    'day', coalesce(p_activity.day, p_activity.daily_pick_day,
                    (p_activity.created_at at time zone coalesce(c.timezone, 'Europe/Istanbul'))::date),
    'created_at', p_activity.created_at, 'completed_at', p_activity.completed_at,
    'game_type_id', p_activity.game_type_id,
    'title', coalesce(
      (select g.title from game_types g where g.id = p_activity.game_type_id),
      (select gd.title from guides gd where gd.id = p_activity.guide_id)),
    'guide_id', p_activity.guide_id,
    'pack', (select jsonb_build_object('id', p.id, 'title', p.title, 'tone', p.tone, 'art', p.art)
             from content_packs p where p.id = p_activity.pack_id),
    'prompt', (select i.prompt from activity_items i where i.activity_id = p_activity.id
               order by i.position limit 1),
    'item', case when (select count(*) from activity_items i where i.activity_id = p_activity.id) = 1 then (
      select jsonb_build_object('id', i.id, 'format', i.format, 'mode', i.mode, 'options', i.options,
               'scale_labels', i.scale_labels, 'presentation', i.presentation, 'prompt', i.prompt,
               'revealed', i.revealed_at is not null)
             || public.item_answers_json(i.id)
      from activity_items i where i.activity_id = p_activity.id) end,
    'same', (
      select jsonb_build_object('same', count(*) filter (where s.same), 'total', count(*))
      from (
        select case when i.format = 'who' then (mine.value ->> 'who') is distinct from (theirs.value ->> 'who')
                    else mine.value = theirs.value end as same
        from activity_items i
        join answers mine on mine.item_id = i.id and mine.user_id = auth.uid()
        join answers theirs on theirs.item_id = i.id and theirs.user_id = public.partner_id()
        where i.activity_id = p_activity.id and i.revealed_at is not null and i.format <> 'text'
      ) s),
    'reactions', public.activity_reaction_summary(p_activity.id),
    'message_count', (select count(*) from discussion_messages m where m.activity_id = p_activity.id),
    'last_message_at', (select max(m.created_at) from discussion_messages m where m.activity_id = p_activity.id),
    -- 1.0.3: the newest message as a one-line preview (in-app only; pushes
    -- never carry message text) and whether the partner wrote since you
    -- last opened the thread.
    'last_message', (select jsonb_build_object('body', left(m.body, 140), 'mine', m.user_id = auth.uid(),
                                               'at', m.created_at)
                     from discussion_messages m where m.activity_id = p_activity.id
                     order by m.created_at desc, m.id desc limit 1),
    'unread', exists (select 1 from discussion_messages m
                      where m.activity_id = p_activity.id and m.user_id <> auth.uid()
                        and m.created_at > coalesce((select r.read_at from discussion_reads r
                                                      where r.activity_id = p_activity.id and r.user_id = auth.uid()),
                                                     '-infinity'::timestamptz))
  ) || public.activity_progress(p_activity.id)
  from couples c where c.id = p_activity.couple_id
$$;
