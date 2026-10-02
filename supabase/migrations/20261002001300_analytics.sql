-- Analytics for the Round 4 surface. Same rules as before: a closed set of
-- event names, a whitelist of non-content property keys, 300 events per
-- user per rolling hour, everything else dropped silently.
--
--   + guide_started, guide_completed, item_saved, question_asked,
--     theme_opened, insights_viewed
--   + keys guide_id and presentation (catalog identifiers, never content)

alter table public.analytics_events drop constraint analytics_events_name_check;
alter table public.analytics_events add constraint analytics_events_name_check check (name in (
  'onboarding_started', 'onboarding_completed', 'partner_invite_created', 'partner_invite_shared',
  'partner_connected', 'daily_activity_opened', 'activity_answered', 'reveal_completed', 'reaction_added',
  'game_started', 'game_completed', 'memory_created', 'premium_viewed', 'purchase_started',
  'purchase_completed', 'purchase_cancelled', 'purchase_restored', 'notification_opened', 'date_idea_saved',
  'guide_started', 'guide_completed', 'item_saved', 'question_asked', 'theme_opened', 'insights_viewed'));

create or replace function public.track(p_name text, p_props jsonb default '{}'::jsonb) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_clean jsonb := '{}'::jsonb;
  v_key text;
  v_val jsonb;
begin
  if auth.uid() is null then
    return;
  end if;
  if (select count(*) from (
        select 1 from analytics_events
        where user_id = auth.uid() and created_at > now() - interval '1 hour'
        limit 300) recent) >= 300 then
    return;
  end if;
  for v_key, v_val in select * from jsonb_each(coalesce(p_props, '{}'::jsonb)) loop
    if v_key in ('game_type', 'pack_id', 'source', 'platform', 'step', 'format', 'product_id', 'count',
                 'guide_id', 'presentation')
       and jsonb_typeof(v_val) in ('string', 'number', 'boolean')
       and char_length(v_val::text) <= 64 then
      v_clean := v_clean || jsonb_build_object(v_key, v_val);
    end if;
  end loop;
  insert into analytics_events (user_id, couple_id, name, props)
  values (auth.uid(), public.my_couple_id(), p_name, v_clean);
exception when check_violation then
  return;
end $$;

revoke execute on all functions in schema public from public, anon;
grant execute on function public.track(text, jsonb) to authenticated;
