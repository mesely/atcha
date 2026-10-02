-- Saved reveals: a couple keeps an answered-together item to come back to.
--
--   saved_items  couple-owned (one row per couple and item, saved_by who
--                kept it). Readable by active members, and only while the
--                item is revealed. Written only through set_item_saved().
--
-- Lifecycle (same as the rest of the shared space):
--   * unlinking ends access for both partners at once (is_couple_member);
--   * the same two people restoring within 30 days get them back with the
--     couple;
--   * a new partner means a new couple id: nothing carries over. A solo
--     space has nothing to carry anyway (solo items never reveal);
--   * purged with the couple (30 days after it ended, or at once when a
--     member deletes their account).
--
-- list_saved_items() returns the prompt and both answers. Answers are read
-- server-side, so the RPC re-checks the reveal itself for every row.

create table public.saved_items (
  id uuid primary key default gen_random_uuid(),
  couple_id uuid not null references public.couples (id) on delete cascade,
  item_id uuid not null references public.activity_items (id) on delete cascade,
  saved_by uuid references auth.users (id) on delete set null,
  saved_at timestamptz not null default now(),
  unique (couple_id, item_id)
);
create index saved_items_couple_time on public.saved_items (couple_id, saved_at desc, id);

alter table public.saved_items enable row level security;
create policy saved_items_read on public.saved_items for select to authenticated
  using (public.is_couple_member(couple_id) and public.is_item_revealed(item_id));
revoke all on public.saved_items from anon;
revoke insert, update, delete, truncate, trigger, references on public.saved_items from authenticated;

-- Saves (p_saved true) or forgets an item for the caller's couple. Only a
-- revealed item of the caller's own couple; anything else is not_found.
-- Concurrent saves of the same item end in one row (no raw 23505).
create or replace function public.set_item_saved(p_item uuid, p_saved boolean) returns boolean
language plpgsql security definer set search_path = public as $$
declare
  v_item activity_items;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  select * into v_item from activity_items where id = p_item;
  if v_item.id is null or not public.is_couple_member(v_item.couple_id) or not public.is_item_revealed(p_item) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not coalesce(p_saved, false) then
    delete from saved_items where couple_id = v_item.couple_id and item_id = p_item;
    return false;
  end if;
  insert into saved_items (couple_id, item_id, saved_by)
  values (v_item.couple_id, p_item, auth.uid())
  on conflict (couple_id, item_id) do nothing;
  return true;
end $$;

-- Saved items, newest first, keyset-paginated like timeline: pass the last
-- row's saved_at and id to continue.
create or replace function public.list_saved_items(
  p_before timestamptz default null, p_before_id uuid default null, p_limit integer default 30
) returns jsonb
language sql stable security definer set search_path = public as $$
  with page as (
    select s.*
    from saved_items s
    where s.couple_id = public.my_couple_id()
      and public.is_item_revealed(s.item_id)
      and (p_before is null
           or s.saved_at < p_before
           or (p_before_id is not null and s.saved_at = p_before and s.id > p_before_id))
    order by s.saved_at desc, s.id
    limit least(greatest(coalesce(p_limit, 30), 1), 100)
  )
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', s.id, 'item_id', i.id, 'activity_id', a.id, 'kind', a.kind, 'day', a.day,
    'game_type_id', a.game_type_id, 'guide_id', a.guide_id, 'pack_id', i.pack_id,
    'presentation', i.presentation, 'format', i.format, 'mode', i.mode, 'prompt', i.prompt,
    'options', i.options, 'scale_labels', i.scale_labels, 'tone', i.tone,
    'revealed_at', i.revealed_at, 'saved_at', s.saved_at, 'saved_by_me', s.saved_by = auth.uid(),
    'mine', (select jsonb_build_object('value', x.value, 'prediction', x.prediction)
             from answers x where x.item_id = i.id and x.user_id = auth.uid()),
    'partner', (select jsonb_build_object('value', x.value, 'prediction', x.prediction)
                from answers x where x.item_id = i.id and x.user_id = public.partner_id()),
    'outcome', public.item_outcome(i.id)
  ) order by s.saved_at desc, s.id), '[]'::jsonb)
  from page s
  join activity_items i on i.id = s.item_id
  join activities a on a.id = i.activity_id
$$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Export: + saved items (prompt, both answers, who kept it).
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.export_my_data() returns jsonb
language sql stable security definer set search_path = public as $$
  with c as (select public.my_couple_id() as id)
  select jsonb_build_object(
    'exported_at', now(),
    'profile', (select to_jsonb(p) - 'id' from profiles p where p.id = auth.uid()),
    'settings', jsonb_build_object(
      'allow_flirty', public.my_flirty_consent(),
      'notifications', (select to_jsonb(n) - 'user_id' from notification_prefs n where n.user_id = auth.uid())
    ),
    'couple', (select jsonb_build_object('relationship_start', x.relationship_start, 'connected_at', x.connected_at)
               from couples x, c where x.id = c.id),
    'answers', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'date', coalesce(a.day::text, i.created_at::date::text),
        'prompt', i.prompt -> 'tr',
        'mine', (select x.value from answers x where x.item_id = i.id and x.user_id = auth.uid()),
        'my_prediction', (select x.prediction from answers x where x.item_id = i.id and x.user_id = auth.uid()),
        'partner', case when i.revealed_at is not null then
          (select x.value from answers x where x.item_id = i.id and x.user_id <> auth.uid()) end
      ) order by i.created_at), '[]'::jsonb)
      from activity_items i join activities a on a.id = i.activity_id, c
      where i.couple_id = c.id
        and (i.revealed_at is not null or exists (select 1 from answers x where x.item_id = i.id and x.user_id = auth.uid()))
    ),
    'memories', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'title', m.title, 'body', m.body, 'happened_on', m.happened_on, 'location', m.location_label,
        'category', m.category,
        'photos', (select coalesce(jsonb_agg(mm.storage_path order by mm.position), '[]'::jsonb)
                   from memory_media mm where mm.memory_id = m.id)
      ) order by m.happened_on), '[]'::jsonb)
      from memories m, c where m.couple_id = c.id
    ),
    'important_dates', (
      select coalesce(jsonb_agg(jsonb_build_object('title', d.title, 'date', d.date, 'kind', d.kind,
        'recurring', d.recurring) order by d.date), '[]'::jsonb)
      from important_dates d, c where d.couple_id = c.id
    ),
    'saved_date_ideas', (
      select coalesce(jsonb_agg(jsonb_build_object('title', di.title -> 'tr', 'saved_at', s.saved_at)
        order by s.saved_at), '[]'::jsonb)
      from saved_date_ideas s join date_ideas di on di.id = s.idea_id, c where s.couple_id = c.id
    ),
    'saved_items', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'prompt', i.prompt -> 'tr', 'saved_at', s.saved_at, 'saved_by_me', s.saved_by = auth.uid(),
        'mine', (select x.value from answers x where x.item_id = i.id and x.user_id = auth.uid()),
        'partner', (select x.value from answers x where x.item_id = i.id and x.user_id <> auth.uid())
      ) order by s.saved_at), '[]'::jsonb)
      from saved_items s join activity_items i on i.id = s.item_id, c
      where s.couple_id = c.id and i.revealed_at is not null
    )
  )
$$;

revoke execute on all functions in schema public from public, anon;
grant execute on function public.set_item_saved(uuid, boolean) to authenticated;
grant execute on function public.list_saved_items(timestamptz, uuid, integer) to authenticated;
grant execute on function public.export_my_data() to authenticated;
