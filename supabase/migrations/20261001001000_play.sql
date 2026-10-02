-- Phase 4: Play tab catalog and saved date ideas.
--
--   play_catalog()        — what the Play tab can offer this couple: game
--                           families with the packs that have questions for
--                           them, as counts. Premium question bodies stay
--                           behind the questions_read policy; a count reveals
--                           nothing a locked row does not already say.
--   saved_date_ideas       — ideas a couple keeps for later. Couple-owned,
--                           written only through set_date_idea_saved().
--   timeline()             — gains 'idea' rows (a saved idea, at the moment it
--                           was saved), so saving shows up in Biz.

-- ─────────────────────────────────────────────────────────────────────────────
-- Catalog
-- ─────────────────────────────────────────────────────────────────────────────
-- Flirty packs are left out entirely until both partners opted in: a locked
-- "Flörtöz" row would itself suggest one of them might want it.
create or replace function public.play_catalog() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_premium boolean;
  v_flirty boolean;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_premium := coalesce(public.couple_is_premium(v_couple), false);
  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);
  return jsonb_build_object(
    'is_premium', v_premium,
    'free_games_per_day', public.free_games_per_day(),
    'games', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id', g.id, 'title', g.title, 'subtitle', g.subtitle, 'mode', g.mode,
        'round_size', g.round_size,
        'packs', (
          select coalesce(jsonb_agg(jsonb_build_object(
            'id', p.id, 'title', p.title, 'description', p.description, 'tone', p.tone,
            'is_premium', p.is_premium, 'locked', p.is_premium and not v_premium,
            'question_count', x.n
          ) order by p.sort_order, p.id), '[]'::jsonb)
          from content_packs p
          join lateral (
            select count(*) as n from questions q
            where q.pack_id = p.id and q.game_type_id = g.id and q.is_active
          ) x on x.n > 0
          where p.is_active and (p.tone <> 'flirty' or v_flirty)
        )
      ) order by g.sort_order, g.id), '[]'::jsonb)
      from game_types g where g.is_active
    ),
    'date_ideas', jsonb_build_object(
      'available', (select count(*) from date_ideas d where d.is_active and (not d.is_premium or v_premium)),
      'locked', (select count(*) from date_ideas d where d.is_active and d.is_premium and not v_premium)
    )
  );
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Saved date ideas
-- ─────────────────────────────────────────────────────────────────────────────
create table public.saved_date_ideas (
  couple_id uuid not null references public.couples (id) on delete cascade,
  idea_id text not null references public.date_ideas (id) on delete cascade,
  saved_by uuid references auth.users (id) on delete set null,
  saved_at timestamptz not null default now(),
  primary key (couple_id, idea_id)
);
create index saved_date_ideas_couple_time on public.saved_date_ideas (couple_id, saved_at desc);

alter table public.saved_date_ideas enable row level security;
create policy saved_date_ideas_read on public.saved_date_ideas for select to authenticated
  using (public.is_couple_member(couple_id));
revoke all on public.saved_date_ideas from anon;
revoke insert, update, delete, truncate, trigger, references on public.saved_date_ideas from authenticated;

-- Saves (or with p_saved = false, forgets) an idea for the caller's couple.
-- Only ideas the couple can read may be saved: a free couple cannot keep a
-- premium idea by guessing its id.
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
  if not exists (
    select 1 from date_ideas d
    where d.id = p_idea and d.is_active and (not d.is_premium or public.couple_is_premium(v_couple))
  ) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  insert into saved_date_ideas (couple_id, idea_id, saved_by)
  values (v_couple, p_idea, auth.uid())
  on conflict (couple_id, idea_id) do nothing;
  return true;
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Joining carries saved ideas over with the rest of the solo space.
-- (Replaces the space migration's version; same contract.)
-- ─────────────────────────────────────────────────────────────────────────────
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
  insert into saved_date_ideas (couple_id, idea_id, saved_by, saved_at)
  select p_to, s.idea_id, s.saved_by, s.saved_at from saved_date_ideas s where s.couple_id = p_from
  on conflict (couple_id, idea_id) do nothing;
  delete from saved_date_ideas where couple_id = p_from;
  update couples t set relationship_start = f.relationship_start
  from couples f
  where t.id = p_to and f.id = p_from and t.relationship_start is null and f.relationship_start is not null;
end $$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Timeline: the space migration's stream plus saved ideas.
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.timeline(
  p_before timestamptz default null, p_before_id uuid default null, p_limit integer default 30
)
returns jsonb
language sql stable security definer set search_path = public as $$
  with c as (select public.my_couple_id() as id),
  entries as (
    select 'answer' as type, i.id, i.revealed_at as at,
      jsonb_build_object('prompt', i.prompt, 'pack_id', i.pack_id, 'tone', i.tone, 'format', i.format,
        'day', a.day, 'activity_id', a.id) as data
    from activity_items i join activities a on a.id = i.activity_id, c
    where i.couple_id = c.id and a.kind = 'daily' and i.revealed_at is not null
    union all
    select 'game', a.id, a.completed_at,
      jsonb_build_object('game_type_id', a.game_type_id, 'pack_id', a.pack_id,
        'total', (select count(*) from activity_items i where i.activity_id = a.id))
    from activities a, c
    where a.couple_id = c.id and a.kind = 'game' and a.completed_at is not null
    union all
    select 'memory', m.id, (m.happened_on::timestamp + time '12:00') at time zone 'UTC',
      jsonb_build_object('title', m.title, 'body', left(m.body, 160), 'happened_on', m.happened_on,
        'location_label', m.location_label, 'category', m.category, 'created_by_me', m.created_by = auth.uid(),
        'cover_path', (select mm.storage_path from memory_media mm where mm.memory_id = m.id order by mm.position limit 1),
        'photo_count', (select count(*) from memory_media mm where mm.memory_id = m.id))
    from memories m, c
    where m.couple_id = c.id
    union all
    -- Ideas have text ids; the row id is derived so the (at, id) cursor
    -- stays a uuid across every entry type.
    select 'idea', md5(s.couple_id::text || ':' || s.idea_id)::uuid, s.saved_at,
      jsonb_build_object('idea_id', s.idea_id, 'title', d.title, 'saved_by_me', s.saved_by = auth.uid())
    from saved_date_ideas s join date_ideas d on d.id = s.idea_id, c
    where s.couple_id = c.id
  )
  select coalesce(jsonb_agg(jsonb_build_object('type', type, 'id', id, 'at', at, 'data', data) order by at desc, id), '[]'::jsonb)
  from (
    select * from entries
    where p_before is null
       or at < p_before
       or (p_before_id is not null and at = p_before and id > p_before_id)
    order by at desc, id
    limit least(greatest(p_limit, 1), 100)
  ) page
$$;

revoke execute on function public.carry_over_solo_space(uuid, uuid) from public, anon, authenticated;
revoke execute on all functions in schema public from public, anon;
grant execute on function public.play_catalog() to authenticated;
grant execute on function public.set_date_idea_saved(text, boolean) to authenticated;
grant execute on function public.timeline(timestamptz, uuid, integer) to authenticated;
