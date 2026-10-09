-- Free Explore exposes metadata; future guide bodies require effective Atcha+.
-- Historical activities retain their immutable guide_steps snapshots.
drop policy guides_read on public.guides;
create policy guides_read on public.guides for select to authenticated
  using (is_active and (public.my_couple_is_premium()
    or (not is_premium and public.my_couple_id() is null))
    and (tone <> 'flirty' or public.my_couple_allows_flirty()));

create or replace function public.get_guide(p_guide text) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_g guides;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  select * into v_g from guides where id = p_guide and is_active;
  if v_g.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_g.tone = 'flirty' and not (v_couple is not null and public.couple_allows_flirty(v_couple)) then
    raise exception 'tone_not_enabled' using errcode = 'P0001';
  end if;
  if public.couple_access(v_couple) = 'free'
     or (v_g.is_premium and not coalesce(public.couple_is_premium(v_couple), false)) then
    raise exception 'premium_required' using errcode = 'P0001';
  end if;
  return jsonb_build_object(
    'id', v_g.id, 'pack_id', v_g.pack_id, 'category', v_g.category, 'title', v_g.title,
    'subtitle', v_g.subtitle, 'intro', v_g.intro, 'minutes', v_g.minutes, 'tone', v_g.tone,
    'is_premium', v_g.is_premium, 'art', v_g.art, 'steps', public.guide_steps_out(v_g.steps));
end $$;
