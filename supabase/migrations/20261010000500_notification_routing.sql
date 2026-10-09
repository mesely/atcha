-- Atcha HS 1.0.3 — notification routing contract and visible grouping.
--
-- Routing. A push used to carry only {kind, ref_id} and the app guessed the
-- screen from the kind. That guess was wrong for reactions on a round or a
-- guide (ref = the round's first item, opened as a lone question instead of
-- the round's conversation). The server now names the destination:
--   target_type  thread | memory_thread | memory | item | session |
--                guide_session | plan | important_date | us | today | premium
--   target_id    the exact resource (null for a section)
-- The app maps target_type to its own route table (never a raw route from
-- the payload) and every destination re-checks access, falling back to its
-- parent section when the resource is gone.
--
-- Grouping (what the phone shows, distinct from OS channels/categories):
--   group_key 'messages'        every message (conversation or memory) → one
--                               replacing card, with bundle_count = unopened
--                               messages pushed in the last 6 hours + this one
--   group_key 'act:<activity>'  question / quiz / game / guide events: one card
--                               per activity, the newest state replacing the
--                               older one ("cevapladı" → "açılmaya hazır")
--   null                        low-frequency kinds stay their own card
--                               (reminders keep their existing collapse key)

create or replace function public.notification_target(p_kind text, p_ref uuid,
  out target_type text, out target_id uuid, out group_key text)
language plpgsql stable security definer set search_path = public as $$
declare
  v_activity activities;
begin
  case
    when p_kind = 'discussion_message' then
      target_type := 'thread'; target_id := p_ref; group_key := 'messages';
    when p_kind = 'memory_message' then
      target_type := 'memory_thread'; target_id := p_ref; group_key := 'messages';
    when p_kind = 'memory_added' then
      target_type := 'memory'; target_id := p_ref;
    when p_kind in ('game_started', 'game_turn', 'game_results') then
      target_type := 'session'; target_id := p_ref; group_key := 'act:' || p_ref;
    when p_kind in ('guide_started', 'guide_turn', 'guide_results') then
      target_type := 'guide_session'; target_id := p_ref; group_key := 'act:' || p_ref;
    when p_kind in ('partner_answered', 'reveal_ready', 'partner_reacted', 'question_asked', 'question_answered') then
      select a.* into v_activity from activity_items i join activities a on a.id = i.activity_id where i.id = p_ref;
      if v_activity.id is null then
        target_type := 'today';
      elsif p_kind = 'partner_reacted' and v_activity.kind in ('game', 'guide') then
        -- A reaction lives on the round's / guide's conversation.
        target_type := 'thread'; target_id := v_activity.id;
      elsif v_activity.kind = 'game' then
        target_type := 'session'; target_id := v_activity.id;
      elsif v_activity.kind = 'guide' then
        target_type := 'guide_session'; target_id := v_activity.id;
      else
        target_type := 'item'; target_id := p_ref;
      end if;
      if v_activity.id is not null then group_key := 'act:' || v_activity.id; end if;
    when p_kind = 'date_plan_reminder' then
      target_type := 'plan'; target_id := p_ref;
    when p_kind = 'important_date' then
      target_type := 'important_date'; target_id := p_ref;
    when p_kind in ('anniversary', 'milestone', 'partner_joined', 'partner_left') then
      target_type := 'us';
    when p_kind = 'premium_shared' then
      target_type := 'premium';
    else
      target_type := 'today';
  end case;
end $$;
revoke all on function public.notification_target(text, uuid) from public, anon, authenticated;

-- Same claim as 20261008000300 (stale/sender/disabled/completed skips,
-- leases, attempts), returning the routing and grouping fields too.
drop function if exists public.claim_notifications(integer);
create function public.claim_notifications(p_limit integer default 100)
returns table(id bigint, user_id uuid, kind text, ref_id uuid, partner_name text, tokens jsonb,
              target_type text, target_id uuid, group_key text, bundle_count integer)
language plpgsql security definer set search_path=public as $$
#variable_conflict use_column
begin
 update notification_outbox o set sent_at=now(),claimed_until=null,delivery_status=case
 when o.expires_at<=now() or (o.kind<>'partner_left' and not exists(select 1 from couples c join couple_members m on m.couple_id=c.id
  where c.id=o.couple_id and c.status in ('solo','active') and m.user_id=o.user_id and m.left_at is null))
  or (o.kind<>'partner_left' and o.actor_id is not null and not exists(select 1 from couple_members where couple_id=o.couple_id and user_id=o.actor_id and left_at is null)) then 'skipped_stale'
 when o.actor_id=o.user_id then 'skipped_sender'
 when not public.pref_allows(o.user_id,o.kind) then 'skipped_disabled'
 when o.attempts>=5 then 'failed' else 'skipped_completed' end
 where o.sent_at is null and (o.expires_at<=now() or o.attempts>=5 or o.actor_id=o.user_id or not public.pref_allows(o.user_id,o.kind)
 or (o.kind<>'partner_left' and not exists(select 1 from couples c join couple_members m on m.couple_id=c.id where c.id=o.couple_id and c.status in ('solo','active') and m.user_id=o.user_id and m.left_at is null))
 or (o.kind<>'partner_left' and o.actor_id is not null and not exists(select 1 from couple_members where couple_id=o.couple_id and user_id=o.actor_id and left_at is null))
 or (o.kind in ('daily_ready','gentle_reminder','daily_urgent') and exists(select 1 from activities a join activity_items i on i.activity_id=a.id join answers x on x.item_id=i.id
  where a.couple_id=o.couple_id and a.kind='daily' and a.day=public.couple_day(o.couple_id) and x.user_id=o.user_id)));
 return query with batch as (select o.id from notification_outbox o where o.sent_at is null and o.deliver_after<=now()
  and (o.claimed_until is null or o.claimed_until<now()) order by o.created_at limit least(greatest(coalesce(p_limit,100),1),500) for update skip locked),
 upd as (update notification_outbox o set attempts=o.attempts+1,claimed_until=now()+interval '2 minutes' from batch where o.id=batch.id returning o.*)
 select u.id,u.user_id,u.kind,u.ref_id,
  (select p.display_name from profiles p where p.id=u.actor_id),
  (select coalesce(jsonb_agg(jsonb_build_object('token',t.token,'platform',t.platform,'locale',t.locale)),'[]'::jsonb) from device_tokens t where t.user_id=u.user_id),
  nt.target_type, nt.target_id, nt.group_key,
  case when nt.group_key='messages' then 1 + (select count(*)::integer from notification_outbox p
    where p.user_id=u.user_id and p.kind in ('discussion_message','memory_message') and p.id<>u.id
      and p.delivery_status='sent' and p.opened_at is null and p.sent_at>now()-interval '6 hours') else 1 end
 from upd u cross join lateral public.notification_target(u.kind,u.ref_id) nt;
end $$;
revoke all on function public.claim_notifications(integer) from public, anon, authenticated;
grant execute on function public.claim_notifications(integer) to service_role;
