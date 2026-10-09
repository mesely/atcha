-- Private per-person preferences, combining both current partners softly.
-- Topics reuse content_packs IDs. No hard filtering, no change to consent,
-- starter sequence, safe eligibility, or already-selected couple-day content.
create table public.relationship_preferences (
 user_id uuid primary key references auth.users(id) on delete cascade,
 stage text check (stage in ('discovering','building','established','transition')),
 interests text[] not null default '{}',
 updated_at timestamptz not null default now()
);
alter table public.relationship_preferences enable row level security;
create policy preferences_own on public.relationship_preferences for select to authenticated using (user_id = auth.uid());
revoke all on public.relationship_preferences from anon;
revoke insert, update, delete on public.relationship_preferences from authenticated;
grant select on public.relationship_preferences to authenticated;

create function public.save_relationship_preferences(p_stage text default null, p_interests text[] default '{}') returns void
language plpgsql security definer set search_path=public as $$
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 if (p_stage is not null and p_stage not in ('discovering','building','established','transition'))
    or p_interests is null or cardinality(p_interests)>6
    or exists (select 1 from unnest(p_interests) x where not exists(select 1 from content_packs p where p.id=x and p.is_active)) then
   raise exception 'invalid_request' using errcode='22023';
 end if;
 insert into relationship_preferences(user_id,stage,interests) values(auth.uid(),p_stage,array(select distinct x from unnest(p_interests) x order by x))
 on conflict(user_id) do update set stage=excluded.stage, interests=excluded.interests,updated_at=now();
end $$;
revoke all on function public.save_relationship_preferences(text,text[]) from public,anon;
grant execute on function public.save_relationship_preferences(text,text[]) to authenticated;

-- Score 0..1. Both partners contribute equally; every third couple-day is
-- neutral. Stage is a context, never a relationship rank or inferred label.
create function public.preference_affinity(p_couple uuid,p_pack text,p_construct text default null,p_day date default null) returns numeric
language sql stable security definer set search_path=public as $$
 select case when extract(doy from coalesce(p_day,public.couple_day(p_couple)))::int % 3 = 0 then 0 else
 coalesce(avg(least(1.0,
   case when p_pack=any(r.interests) then 0.75 else 0 end +
   case when (r.stage='discovering' and p_construct in ('curiosity','self_disclosure'))
     or (r.stage='building' and p_construct in ('shared_meaning','self_expansion'))
     or (r.stage='established' and p_construct in ('appreciation','capitalization'))
     or (r.stage='transition' and p_construct in ('responsiveness','repair')) then 0.25 else 0 end)),0) end
 from couple_members m left join relationship_preferences r on r.user_id=m.user_id
 where m.couple_id=p_couple and m.left_at is null
$$;
revoke all on function public.preference_affinity(uuid,text,text,date) from public,anon,authenticated;

create or replace function public.pick_daily_question(p_couple uuid, p_day date default null) returns text
language sql stable security definer set search_path = public as $$
  with ctx as (
    select coalesce(p_day, public.couple_day(p_couple)) as day,
           (select c.status from couples c where c.id = p_couple) as status
  ), eligible as (
    select q.id, q.pack_id, q.construct, q.daily_rank, coalesce(q.presentation, 'question'::presentation_kind) as kind
    from questions q
    join content_packs p on p.id = q.pack_id
    cross join ctx
    where q.is_active and p.is_active and q.game_type_id is null and q.daily_rank is not null
      and (not p.is_premium or public.couple_is_premium(p_couple))
      and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
      and (coalesce(q.presentation, 'question'::presentation_kind) <> 'tiny_challenge' or ctx.status = 'active')
      -- A question the couple skipped or marked "not for us" does not come back.
      and not exists (select 1 from question_skips s where s.couple_id = p_couple and s.question_id = q.id)
  ), usage as (
    select i.question_id, max(i.created_at) as last_used
    from activity_items i join activities a on a.id = i.activity_id
    where a.couple_id = p_couple and a.kind = 'daily'
    group by i.question_id
  )
  select coalesce(
    (select e.id from eligible e left join usage u on u.question_id = e.id
     where e.daily_rank <= 14 and u.last_used is null
     order by e.daily_rank, e.id
     limit 1),
    (select e.id from eligible e left join usage u on u.question_id = e.id cross join ctx
     order by u.last_used is not null,
              e.kind <> public.daily_presentation_for(ctx.day),
              e.kind <> 'question',
              public.preference_affinity(p_couple, e.pack_id, e.construct, ctx.day) desc,
              u.last_used nulls first, e.daily_rank, e.id
     limit 1))
$$;
revoke execute on function public.pick_daily_question(uuid, date) from public, anon, authenticated;


create or replace function public.pack_catalog() returns jsonb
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
    'packs', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id', p.id, 'title', p.title, 'description', p.description, 'tone', p.tone,
        'is_premium', p.is_premium, 'locked', public.couple_access(v_couple) = 'free' or (p.is_premium and not v_premium), 'art', p.art,
        'question_count', x.questions, 'guide_count', x.guides, 'games', x.games
      ) order by case when v_premium then public.preference_affinity(v_couple, p.id) else 0 end desc, p.sort_order, p.id), '[]'::jsonb)
      from content_packs p
      cross join lateral (
        select
          (select count(*) from questions q join game_types g on g.id = q.game_type_id
            where q.pack_id = p.id and q.is_active and g.is_active and (q.tone <> 'flirty' or v_flirty)) as questions,
          (select count(*) from guides gd
            where gd.pack_id = p.id and gd.is_active and (gd.tone <> 'flirty' or v_flirty)) as guides,
          (select coalesce(jsonb_agg(jsonb_build_object(
              'id', g.id, 'title', g.title, 'mode', g.mode, 'round_size', g.round_size,
              'question_count', n.n, 'full_round', n.n >= g.round_size
            ) order by g.sort_order, g.id), '[]'::jsonb)
            from game_types g
            cross join lateral (
              select count(*) as n from questions q
              where q.pack_id = p.id and q.game_type_id = g.id and q.is_active and (q.tone <> 'flirty' or v_flirty)
            ) n
            where g.is_active and n.n > 0) as games
      ) x
      where p.is_active and (p.tone <> 'flirty' or v_flirty) and (x.questions > 0 or x.guides > 0)
    )
  );
end $$;


create or replace function public.guide_catalog() returns jsonb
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
    'guides', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id', g.id, 'pack_id', g.pack_id, 'category', g.category, 'title', g.title, 'subtitle', g.subtitle,
        'intro', g.intro, 'minutes', g.minutes, 'tone', g.tone, 'is_premium', g.is_premium,
        'locked', public.couple_access(v_couple) = 'free' or (g.is_premium and not v_premium), 'art', g.art,
        'step_count', jsonb_array_length(g.steps),
        'answer_count', (select count(*) from jsonb_array_elements(g.steps) s where s ->> 'kind' = 'answer'),
        'active_session', (
          select a.id from activities a
          where a.couple_id = v_couple and a.guide_id = g.id and a.completed_at is null
          order by a.created_at desc limit 1),
        'completed_count', (
          select count(*) from activities a
          where a.couple_id = v_couple and a.guide_id = g.id and a.completed_at is not null)
      ) order by case when v_premium then public.preference_affinity(v_couple, g.pack_id) else 0 end desc, g.sort_order, g.id), '[]'::jsonb)
      from guides g
      where g.is_active and (g.tone <> 'flirty' or v_flirty)
    )
  );
end $$;

-- One guide with its steps, for a couple allowed to open it.
