-- Atcha HS 1.0.3 — activation notifies the partner once per shared activity.
--
-- 20261010001300 sent "<kind>_started" on each partner's first answer, so the
-- partner who opened and answered a round first was later told it "started"
-- when the other joined. Activation is now the first persisted answer by
-- anyone in the activity; later progress uses _turn / _results only.
-- Forward-only: no data change, same signature and grants.
begin;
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
      -- start_game/start_guide only allocate a snapshot, not participation.
      return;
    elsif v_activity.completed_at is null and p_kind in ('partner_answered','reveal_ready')
      -- Activation is one event per shared activity: the first persisted
      -- answer by anyone. A partner who already answered needs no "started".
      and (select count(*) from answers x join activity_items i on i.id=x.item_id where i.activity_id=v_activity.id and x.user_id=auth.uid())=1
      and not exists (select 1 from answers x join activity_items i on i.id=x.item_id
                      where i.activity_id=v_activity.id and x.user_id is distinct from auth.uid()) then
      perform public.enqueue_notification(
        v_partner, v_prefix || '_started', v_activity.id, v_prefix || '_started:' || v_activity.id || ':' || auth.uid());
    end if;
    if p_kind = 'partner_answered' then
      if (select count(*) from answers x join activity_items i on i.id=x.item_id where i.activity_id=v_activity.id and x.user_id=auth.uid()) > 1 and not exists (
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
commit;
