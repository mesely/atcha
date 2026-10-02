-- Notifications for guides and custom questions; reaction pushes on
-- multi-item activities collapse to one per activity.
--
-- Same rule as game rounds (N-01): never one push per item.
--   guide   'guide_started'      once, when a partner starts a guide
--           'guide_turn'         once, when the caller has answered every
--                                answer step of it
--           'guide_results'      once, when every answer step is open
--           (all three carry the activity id)
--   custom  'question_asked'     to the partner who was asked (item id)
--           'question_answered'  to the asker, when the partner answers first
--                                (item id). Nothing when the asker answers
--                                their own question: the ask already pinged.
--           'reveal_ready'       the existing per-item push (item id)
--   game, guide  'partner_reacted'  at most one per activity, reacting
--                partner and couple day (ref: the first reacted item). A
--                five-item round no longer means five pushes.
-- Every new kind maps to the `partner_activity` preference. Copy lives in
-- supabase/functions/_shared/push_copy.ts.

alter table public.notification_outbox drop constraint notification_outbox_kind_check;
alter table public.notification_outbox add constraint notification_outbox_kind_check check (kind in (
  'daily_ready', 'partner_answered', 'reveal_ready', 'partner_reacted', 'game_started',
  'game_turn', 'game_results', 'guide_started', 'guide_turn', 'guide_results', 'question_asked',
  'question_answered', 'partner_joined', 'partner_left', 'anniversary', 'milestone',
  'gentle_reminder', 'premium_shared'));

create or replace function public.pref_allows(p_user uuid, p_kind text) returns boolean
language sql stable security definer set search_path = public as $$
  select case
    when p_kind in ('daily_ready') then coalesce(p.daily_question, true)
    when p_kind in ('partner_answered', 'reveal_ready', 'partner_reacted', 'game_started', 'game_turn',
                    'game_results', 'guide_started', 'guide_turn', 'guide_results', 'question_asked',
                    'question_answered')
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
  v_activity activities;
  v_prefix text;
begin
  if p_item is not null then
    select a.* into v_activity
    from activity_items i join activities a on a.id = i.activity_id
    where i.id = p_item;
  end if;

  if v_activity.kind in ('game', 'guide') then
    v_prefix := v_activity.kind::text;
    if p_kind in ('game_started', 'guide_started') then
      perform public.enqueue_notification(
        v_partner, v_prefix || '_started', v_activity.id, v_prefix || '_started:' || v_activity.id);
    elsif p_kind = 'partner_answered' then
      if not exists (
        select 1 from activity_items i
        where i.activity_id = v_activity.id
          and not exists (select 1 from answers x where x.item_id = i.id and x.user_id = auth.uid())
      ) then
        perform public.enqueue_notification(
          v_partner, v_prefix || '_turn', v_activity.id, v_prefix || '_turn:' || v_activity.id || ':' || auth.uid());
      end if;
    elsif p_kind = 'reveal_ready' then
      if not exists (
        select 1 from activity_items i where i.activity_id = v_activity.id and i.revealed_at is null
      ) then
        perform public.enqueue_notification(
          v_partner, v_prefix || '_results', v_activity.id, v_prefix || '_results:' || v_activity.id);
      end if;
    elsif p_kind = 'partner_reacted' then
      perform public.enqueue_notification(
        v_partner, 'partner_reacted', p_item,
        'partner_reacted:' || v_activity.id || ':' || auth.uid() || ':' || public.couple_day(v_activity.couple_id));
    end if;
    return;
  end if;

  if v_activity.kind = 'custom' then
    if p_kind = 'question_asked' then
      perform public.enqueue_notification(v_partner, 'question_asked', p_item, 'question_asked:' || p_item);
    elsif p_kind = 'partner_answered' then
      if v_activity.created_by is distinct from auth.uid() then
        perform public.enqueue_notification(v_partner, 'question_answered', p_item, 'question_answered:' || p_item);
      end if;
    elsif p_kind in ('reveal_ready', 'partner_reacted') then
      perform public.enqueue_notification(v_partner, p_kind, p_item, p_kind || ':' || p_item);
    end if;
    return;
  end if;

  perform public.enqueue_notification(
    v_partner, p_kind, p_item,
    p_kind || ':' || coalesce(p_item::text, public.my_couple_id()::text || ':' || now()::date::text));
end $$;

revoke execute on all functions in schema public from public, anon;
revoke execute on function public.notify_partner(text, uuid) from authenticated;
revoke execute on function public.pref_allows(uuid, text) from authenticated;
