-- 1.0.5 (23): "Hilal'i davet et" on the weekly duel. One more kind on the
-- existing notification pipeline (outbox → inbox + push-dispatch), never a
-- second one. At most one invitation per person every 10 minutes, checked
-- here (the app's disabled button is only a mirror of this).

alter table public.notification_outbox drop constraint notification_outbox_kind_check;
alter table public.notification_outbox add constraint notification_outbox_kind_check check (kind in (
 'game_nudge','guide_nudge','question_nudge','duel_invite','daily_ready','partner_answered','reveal_ready','partner_reacted','game_started','game_turn','game_results',
 'guide_started','guide_turn','guide_results','question_asked','question_answered','partner_joined','partner_left',
 'anniversary','milestone','gentle_reminder','daily_urgent','premium_shared','discussion_message','memory_added',
 'memory_message','date_plan_reminder','important_date','weekly_report'));

create table if not exists public.duel_invites (
  user_id uuid primary key references auth.users (id) on delete cascade,
  sent_at timestamptz not null
);
alter table public.duel_invites enable row level security;
revoke all on public.duel_invites from anon, authenticated;

create or replace function public.duel_invite() returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_partner uuid := public.partner_id();
  v_last timestamptz;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or v_partner is null
     or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  perform pg_advisory_xact_lock(hashtextextended(v_uid::text || ':duel_invite', 0));
  select sent_at into v_last from duel_invites where user_id = v_uid;
  if v_last > now() - interval '10 minutes' then
    return jsonb_build_object('sent', false, 'available_at', v_last + interval '10 minutes');
  end if;
  insert into duel_invites (user_id, sent_at) values (v_uid, now())
  on conflict (user_id) do update set sent_at = excluded.sent_at;
  if public.pref_allows(v_partner, 'duel_invite') then
    -- The reference is the couple: there is one duel a week per couple.
    perform public.enqueue_notification(v_partner, 'duel_invite', v_couple,
      'duel_invite:' || v_uid || ':' || floor(extract(epoch from now()) / 600)::bigint);
  end if;
  return jsonb_build_object('sent', true, 'available_at', now() + interval '10 minutes');
end $$;
revoke all on function public.duel_invite() from public, anon;
grant execute on function public.duel_invite() to authenticated;

-- Partner-activity preference covers it, like a nudge.
create or replace function public.pref_allows(p_user uuid, p_kind text)
 returns boolean
 language sql
 stable security definer
 set search_path to 'public'
as $function$
 select coalesce(p.enabled,true) and case
 when p_kind='daily_ready' then coalesce(p.daily_question,true)
 when p_kind in ('gentle_reminder','daily_urgent') then coalesce(p.daily_question,true) and coalesce(p.gentle_reminder,true)
 when p_kind in ('discussion_message','memory_message') then coalesce(p.messages,true) and (p_kind<>'memory_message' or coalesce(p.memories,true))
 when p_kind='memory_added' then coalesce(p.memories,true)
 when p_kind='partner_reacted' then coalesce(p.reactions,true)
 when p_kind in ('anniversary','milestone','important_date') then coalesce(p.milestones,true)
 when p_kind='date_plan_reminder' then coalesce(p.date_plans,true)
 when p_kind in ('game_nudge','guide_nudge','question_nudge','duel_invite','partner_answered','reveal_ready','game_started','game_turn','game_results','guide_started','guide_turn','guide_results','question_asked','question_answered') then coalesce(p.partner_activity,true)
 else true end from (select 1) x left join notification_prefs p on p.user_id=p_user
$function$;

-- In the inbox's activity section.
create or replace function public.inbox_section(p_kind text)
 returns text
 language sql
 immutable
 set search_path to 'public'
as $function$
  select case
    when p_kind in ('discussion_message','memory_message') then 'messages'
    when p_kind in ('weekly_report','game_nudge','guide_nudge','question_nudge','duel_invite','partner_answered','reveal_ready',
                    'partner_reacted','game_started','game_turn','game_results','guide_started',
                    'guide_turn','guide_results','question_asked','question_answered','memory_added',
                    'partner_joined','premium_shared') then 'activity'
    when p_kind in ('date_plan_reminder','important_date','anniversary','milestone') then 'dates'
  end
$function$;

-- Opens the duel.
create or replace function public.notification_target(p_kind text, p_ref uuid, out target_type text, out target_id uuid, out group_key text)
 returns record
 language plpgsql
 stable security definer
 set search_path to 'public'
as $function$
declare
  v_activity activities;
begin
  case
    when p_kind='weekly_report' then
      target_type:='weekly_report'; target_id:=p_ref; group_key:='week:'||p_ref;
    when p_kind = 'duel_invite' then
      target_type := 'duel'; target_id := p_ref;
    when p_kind = 'discussion_message' then
      target_type := 'thread'; target_id := p_ref; group_key := 'messages';
    when p_kind = 'memory_message' then
      target_type := 'memory_thread'; target_id := p_ref; group_key := 'messages';
    when p_kind = 'memory_added' then
      target_type := 'memory'; target_id := p_ref;
    when p_kind in ('game_nudge','game_started', 'game_turn', 'game_results') then
      target_type := 'session'; target_id := p_ref; group_key := 'act:' || p_ref;
    when p_kind in ('guide_nudge','guide_started', 'guide_turn', 'guide_results') then
      target_type := 'guide_session'; target_id := p_ref; group_key := 'act:' || p_ref;
    when p_kind in ('question_nudge','partner_answered', 'reveal_ready', 'partner_reacted', 'question_asked', 'question_answered') then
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
end $function$;
