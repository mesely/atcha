-- Sessions for every multi-step activity: game rounds, guides, custom
-- questions (and the daily activity, which get_session always accepted).
--
-- get_session(p_activity) gains:
--   items[].presentation            (daily items; null otherwise)
--   guide_id, guide {id, title, subtitle, category, minutes, tone, art},
--   steps [{position, kind, …, item_id}]   (guides: the snapshot taken at
--                                    start; answer steps carry their item id)
-- list_sessions(p_limit, p_kind) lists one kind: 'game' (default, the old
-- behaviour), 'guide' or 'custom'.

create or replace function public.get_session(p_activity uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_activity activities;
begin
  select * into v_activity from activities where id = p_activity;
  if v_activity.id is null or not public.is_couple_member(v_activity.couple_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  return jsonb_build_object(
    'id', v_activity.id, 'kind', v_activity.kind, 'game_type_id', v_activity.game_type_id,
    'pack_id', v_activity.pack_id, 'day', v_activity.day, 'created_at', v_activity.created_at,
    'completed_at', v_activity.completed_at, 'created_by_me', v_activity.created_by = auth.uid(),
    'guide_id', v_activity.guide_id,
    'guide', (
      select jsonb_build_object('id', g.id, 'title', g.title, 'subtitle', g.subtitle, 'category', g.category,
        'minutes', g.minutes, 'tone', g.tone, 'art', g.art)
      from guides g where g.id = v_activity.guide_id),
    'steps', case when v_activity.kind = 'guide' then (
      select coalesce(jsonb_agg(
        s || jsonb_build_object('item_id',
          (select i.id from activity_items i where i.activity_id = v_activity.id and i.position = (s ->> 'position')::int))
        order by (s ->> 'position')::int), '[]'::jsonb)
      from jsonb_array_elements(coalesce(v_activity.guide_steps, '[]'::jsonb)) s) end,
    'items', (
      select coalesce(jsonb_agg(
        jsonb_build_object('id', i.id, 'position', i.position, 'format', i.format, 'mode', i.mode,
          'allow_prediction', i.allow_prediction, 'prompt', i.prompt, 'options', i.options,
          'scale_labels', i.scale_labels, 'tone', i.tone, 'pack_id', i.pack_id,
          'presentation', i.presentation, 'activity_id', i.activity_id,
          'outcome', public.item_outcome(i.id))
        || public.item_status(i.id)
        order by i.position), '[]'::jsonb)
      from activity_items i where i.activity_id = v_activity.id
    )
  );
end $$;

drop function if exists public.list_sessions(integer);
create or replace function public.list_sessions(p_limit integer default 20, p_kind text default 'game') returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  if coalesce(p_kind, '') not in ('game', 'guide', 'custom') then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  return (
    select coalesce(jsonb_agg(s order by (s ->> 'completed_at') is not null, s ->> 'created_at' desc), '[]'::jsonb)
    from (
      select jsonb_build_object(
        'id', a.id, 'kind', a.kind, 'game_type_id', a.game_type_id, 'pack_id', a.pack_id,
        'guide_id', a.guide_id, 'created_at', a.created_at,
        'completed_at', a.completed_at, 'created_by_me', a.created_by = auth.uid(),
        'total', (select count(*) from activity_items i where i.activity_id = a.id),
        'my_answered', (select count(*) from activity_items i join answers x on x.item_id = i.id
                         where i.activity_id = a.id and x.user_id = auth.uid()),
        'partner_answered', (select count(*) from activity_items i join answers x on x.item_id = i.id
                         where i.activity_id = a.id and x.user_id = public.partner_id()),
        'guide', (select jsonb_build_object('title', g.title, 'art', g.art, 'category', g.category, 'minutes', g.minutes)
                  from guides g where g.id = a.guide_id),
        'item', case when a.kind = 'custom' then (
          select jsonb_build_object('id', i.id, 'prompt', i.prompt, 'format', i.format, 'options', i.options)
                 || public.item_status(i.id)
          from activity_items i where i.activity_id = a.id and i.position = 0) end
      ) as s
      from activities a
      where a.couple_id = public.my_couple_id() and a.kind::text = p_kind
      order by a.created_at desc
      limit least(greatest(coalesce(p_limit, 20), 1), 50)
    ) t
  );
end $$;

revoke execute on all functions in schema public from public, anon;
grant execute on function public.get_session(uuid) to authenticated;
grant execute on function public.list_sessions(integer, text) to authenticated;
