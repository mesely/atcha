-- Theme discovery and richer date ideas.
--
--   content_packs.art   art key for the theme card (is_art_key).
--   date_ideas.art      art key for the idea card.
--   date_ideas.minutes  approximate duration, for "kısa" style filtering
--                       and the card's meta line.
--   pack_catalog()      themes with counts: questions per game type (what
--                       can be played with the theme) and guides. Bodies
--                       never; premium themes are listed as locked.
--
-- O-11: a flirty pack is absent until both partners opted in, and so are
-- flirty-tone questions and guides inside other packs: no count changes
-- unless consent is mutual (start_game and start_guide skip them the same
-- way). The daily-only pack (no game questions, no guides) is left out.

alter table public.content_packs add column art text check (art is null or public.is_art_key(art));
alter table public.date_ideas add column art text check (art is null or public.is_art_key(art));
alter table public.date_ideas add column minutes smallint check (minutes is null or minutes between 5 and 1440);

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
        'is_premium', p.is_premium, 'locked', p.is_premium and not v_premium, 'art', p.art,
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

revoke execute on all functions in schema public from public, anon;
grant execute on function public.pack_catalog() to authenticated;
