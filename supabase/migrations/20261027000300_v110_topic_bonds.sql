-- Atcha HS 1.0.9 (build 40) — bond stages per topic.
-- topic_bonds(): for the caller's couple, how many questions of each topic the
-- two of you have answered together (opened side by side). The app turns that
-- into a stage (Merak → Yakınlık → Güven → Güvenli üs → Derin bağ) and a
-- suggestion for what to play next. Read-only; nothing else changes.
begin;

create or replace function public.topic_bonds() returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object('pack_id', t.pack_id, 'together', t.n) order by t.pack_id), '[]'::jsonb)
  from (
    select coalesce(i.pack_id, a.pack_id) as pack_id, count(*)::int as n
    from activity_items i
    join activities a on a.id = i.activity_id
    where i.couple_id = public.my_couple_id()
      and i.revealed_at is not null
      and coalesce(i.pack_id, a.pack_id) is not null
    group by 1
  ) t
$$;

revoke all on function public.topic_bonds() from public, anon;
grant execute on function public.topic_bonds() to authenticated;

commit;
