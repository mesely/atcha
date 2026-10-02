-- Timeline: the Phase 4 stream plus guides, custom questions and saved
-- reveals. Same keyset contract: ordered by (at desc, id), continue with the
-- last row's (at, id).
--
--   answer  (unchanged; data gains presentation)
--   game    (unchanged)
--   guide   a completed guide: {guide_id, title, art, category, total}
--   ask     a revealed custom question (id = item id):
--           {prompt, format, activity_id, asked_by_me}
--   memory, idea (unchanged)
--   saved   a saved reveal (id = saved_items.id, at = saved_at):
--           {item_id, activity_id, kind, prompt, saved_by_me}
-- Every question-like row is a revealed item, so nothing sealed appears.
--
-- N-03 (found in this pass): clients drop row types they don't know and
-- treat a short page as the end of the history (`hasMore = page.length >=
-- limit`). New row types would have silently truncated Biz for every app
-- version already installed. So the new types are opt-in: p_types null
-- means the four Phase 4 types; a client that renders more lists them,
-- e.g. p_types => {answer,game,guide,ask,memory,idea,saved}.

drop function if exists public.timeline(timestamptz, uuid, integer);
create or replace function public.timeline(
  p_before timestamptz default null, p_before_id uuid default null, p_limit integer default 30,
  p_types text[] default null
)
returns jsonb
language sql stable security definer set search_path = public as $$
  with c as (select public.my_couple_id() as id),
  entries as (
    select 'answer' as type, i.id, i.revealed_at as at,
      jsonb_build_object('prompt', i.prompt, 'pack_id', i.pack_id, 'tone', i.tone, 'format', i.format,
        'day', a.day, 'activity_id', a.id, 'presentation', coalesce(i.presentation, 'question')) as data
    from activity_items i join activities a on a.id = i.activity_id, c
    where i.couple_id = c.id and a.kind = 'daily' and i.revealed_at is not null
    union all
    select 'game', a.id, a.completed_at,
      jsonb_build_object('game_type_id', a.game_type_id, 'pack_id', a.pack_id,
        'total', (select count(*) from activity_items i where i.activity_id = a.id))
    from activities a, c
    where a.couple_id = c.id and a.kind = 'game' and a.completed_at is not null
    union all
    select 'guide', a.id, a.completed_at,
      jsonb_build_object('guide_id', a.guide_id, 'title', g.title, 'art', g.art, 'category', g.category,
        'total', (select count(*) from activity_items i where i.activity_id = a.id))
    from activities a join guides g on g.id = a.guide_id, c
    where a.couple_id = c.id and a.kind = 'guide' and a.completed_at is not null
    union all
    select 'ask', i.id, i.revealed_at,
      jsonb_build_object('prompt', i.prompt, 'format', i.format, 'activity_id', a.id,
        'asked_by_me', a.created_by = auth.uid())
    from activity_items i join activities a on a.id = i.activity_id, c
    where i.couple_id = c.id and a.kind = 'custom' and i.revealed_at is not null
    union all
    select 'memory', m.id, (m.happened_on::timestamp + time '12:00') at time zone 'UTC',
      jsonb_build_object('title', m.title, 'body', left(m.body, 160), 'happened_on', m.happened_on,
        'location_label', m.location_label, 'category', m.category, 'created_by_me', m.created_by = auth.uid(),
        'cover_path', (select mm.storage_path from memory_media mm where mm.memory_id = m.id order by mm.position limit 1),
        'photo_count', (select count(*) from memory_media mm where mm.memory_id = m.id))
    from memories m, c
    where m.couple_id = c.id
    union all
    select 'idea', md5(s.couple_id::text || ':' || s.idea_id)::uuid, s.saved_at,
      jsonb_build_object('idea_id', s.idea_id, 'title', d.title, 'saved_by_me', s.saved_by = auth.uid())
    from saved_date_ideas s join date_ideas d on d.id = s.idea_id, c
    where s.couple_id = c.id
    union all
    select 'saved', s.id, s.saved_at,
      jsonb_build_object('item_id', i.id, 'activity_id', a.id, 'kind', a.kind, 'prompt', i.prompt,
        'saved_by_me', s.saved_by = auth.uid())
    from saved_items s join activity_items i on i.id = s.item_id join activities a on a.id = i.activity_id, c
    where s.couple_id = c.id and i.revealed_at is not null
  )
  select coalesce(jsonb_agg(jsonb_build_object('type', type, 'id', id, 'at', at, 'data', data) order by at desc, id), '[]'::jsonb)
  from (
    select * from entries
    where type = any (coalesce(p_types, array['answer', 'game', 'memory', 'idea']))
      and (p_before is null
           or at < p_before
           or (p_before_id is not null and at = p_before and id > p_before_id))
    order by at desc, id
    limit least(greatest(p_limit, 1), 100)
  ) page
$$;

revoke execute on all functions in schema public from public, anon;
grant execute on function public.timeline(timestamptz, uuid, integer, text[]) to authenticated;
