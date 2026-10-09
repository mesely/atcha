-- Atcha HS 1.0.3 — account deletion works for couples that saved a date plan.
--
-- delete_my_account deletes the couple; the cascade deletes saved_date_ideas,
-- whose AFTER DELETE trigger (date_plan_changed) bumps the couple's realtime
-- pulse. couple_pulse references couples, so that insert failed with 23503
-- and the whole deletion rolled back. A couple that no longer exists has no
-- one to refresh: the pulse is skipped. Forward-only, same signature/grants.
begin;
create or replace function public.bump_pulse(p_couple uuid, p_topic text, p_ref uuid default null) returns void
language sql security definer set search_path = public as $$
  insert into couple_pulse (couple_id, topic, ref_id, actor_id)
  select p_couple, p_topic, p_ref, auth.uid()
  where p_couple is not null and exists (select 1 from couples c where c.id = p_couple)
  on conflict (couple_id, topic) do update
    set version = couple_pulse.version + 1, ref_id = excluded.ref_id,
        actor_id = excluded.actor_id, updated_at = now()
$$;
revoke all on function public.bump_pulse(uuid, text, uuid) from public, anon, authenticated;
commit;
