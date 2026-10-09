-- Candidate only: started Today experiences stay open; all discovery metadata advertises its gate.
create or replace function public.today_access(p_couple uuid, p_day date) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'state', public.couple_access(p_couple),
    'order', to_jsonb(public.daily_order(p_couple, p_day)),
    'free_slot', public.daily_free_slot(p_couple, p_day),
    'locked', case when public.couple_access(p_couple) = 'free' then
      coalesce((select jsonb_agg(s) from unnest(public.daily_order(p_couple, p_day)) s
                where s is distinct from public.daily_free_slot(p_couple, p_day)
                  and not exists (select 1 from activities a join activity_items i on i.activity_id = a.id
                    join answers x on x.item_id = i.id where a.couple_id = p_couple
                    and ((s = 'question' and a.kind = 'daily' and a.day = p_day)
                      or (a.daily_pick_day = p_day and a.daily_slot = s)))), '[]'::jsonb)
      else '[]'::jsonb end,
    'preview_expires_at', (select preview_expires_at from couples where id = p_couple))
$$;
revoke all on function public.today_access(uuid, date) from public, anon, authenticated;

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
      ) order by p.sort_order, p.id), '[]'::jsonb)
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
      ) order by g.sort_order, g.id), '[]'::jsonb)
      from guides g
      where g.is_active and (g.tone <> 'flirty' or v_flirty)
    )
  );
end $$;

-- One guide with its steps, for a couple allowed to open it.
