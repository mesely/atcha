-- Phase 4: game rounds notify once per round, not once per item.
--
-- submit_answer calls notify_partner('partner_answered' | 'reveal_ready')
-- for every item it touches. That is right for the daily question (one
-- item) but a five-question round sent up to ten pushes, with copy written
-- for the daily question. For items of a game round:
--   * 'game_turn'    once, when the caller has answered every item of it
--   * 'game_results' once, when every item of it is open
--   * 'game_started' points at the round, not its first item
-- All three carry the activity id (the app opens the round).

alter table public.notification_outbox drop constraint notification_outbox_kind_check;
alter table public.notification_outbox add constraint notification_outbox_kind_check check (kind in (
  'daily_ready', 'partner_answered', 'reveal_ready', 'partner_reacted', 'game_started',
  'game_turn', 'game_results', 'partner_joined', 'partner_left', 'anniversary', 'milestone',
  'gentle_reminder', 'premium_shared'));

create or replace function public.pref_allows(p_user uuid, p_kind text) returns boolean
language sql stable security definer set search_path = public as $$
  select case
    when p_kind in ('daily_ready') then coalesce(p.daily_question, true)
    when p_kind in ('partner_answered', 'reveal_ready', 'partner_reacted', 'game_started', 'game_turn', 'game_results')
      then coalesce(p.partner_activity, true)
    when p_kind in ('anniversary', 'milestone') then coalesce(p.milestones, true)
    when p_kind = 'gentle_reminder' then coalesce(p.gentle_reminder, false)
    else true
  end
  from (select 1) one left join notification_prefs p on p.user_id = p_user
$$;

create or replace function public.notify_partner(p_kind text, p_item uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_partner uuid := public.partner_id();
  v_activity uuid;
  v_kind activity_kind;
begin
  if p_item is not null then
    select a.id, a.kind into v_activity, v_kind
    from activity_items i join activities a on a.id = i.activity_id
    where i.id = p_item;
  end if;

  if v_kind = 'game' then
    if p_kind = 'game_started' then
      perform public.enqueue_notification(v_partner, 'game_started', v_activity, 'game_started:' || v_activity);
    elsif p_kind = 'partner_answered' then
      if not exists (
        select 1 from activity_items i
        where i.activity_id = v_activity
          and not exists (select 1 from answers x where x.item_id = i.id and x.user_id = auth.uid())
      ) then
        perform public.enqueue_notification(
          v_partner, 'game_turn', v_activity, 'game_turn:' || v_activity || ':' || auth.uid());
      end if;
    elsif p_kind = 'reveal_ready' then
      if not exists (
        select 1 from activity_items i where i.activity_id = v_activity and i.revealed_at is null
      ) then
        perform public.enqueue_notification(v_partner, 'game_results', v_activity, 'game_results:' || v_activity);
      end if;
    elsif p_kind = 'partner_reacted' then
      perform public.enqueue_notification(v_partner, p_kind, p_item, p_kind || ':' || p_item::text);
    end if;
    return;
  end if;

  perform public.enqueue_notification(
    v_partner, p_kind, p_item,
    p_kind || ':' || coalesce(p_item::text, public.my_couple_id()::text || ':' || now()::date::text));
end $$;

revoke execute on function public.notify_partner(text, uuid) from public, anon, authenticated;
revoke execute on function public.pref_allows(uuid, text) from public, anon, authenticated;
revoke execute on all functions in schema public from public, anon;
