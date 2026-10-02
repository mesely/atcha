-- The caller's own avatar in the session snapshot, so every screen can show
-- both photos (the partner's was already there). Same shape otherwise.
create or replace function public.get_session_state() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'user_id', auth.uid(),
    'display_name', p.display_name,
    'avatar_path', p.avatar_path,
    'onboarded', p.onboarded_at is not null,
    'locale', p.locale,
    'allow_flirty', public.my_flirty_consent(),
    'couple', (
      select jsonb_build_object('id', c.id, 'status', c.status, 'relationship_start', c.relationship_start,
        'connected_at', c.connected_at, 'long_distance', c.long_distance, 'timezone', c.timezone,
        'flirty_enabled', public.couple_allows_flirty(c.id))
      from couples c where c.id = public.my_couple_id()
    ),
    'partner', (
      select jsonb_build_object('id', pp.id, 'display_name', pp.display_name, 'avatar_path', pp.avatar_path)
      from profiles pp where pp.id = public.partner_id()
    ),
    'pending_invite', (
      select jsonb_build_object('code', i.code, 'expires_at', i.expires_at)
      from invites i where i.created_by = auth.uid() and i.status = 'pending' and i.expires_at > now()
      order by i.created_at desc limit 1
    )
  )
  from profiles p where p.id = auth.uid()
$$;
