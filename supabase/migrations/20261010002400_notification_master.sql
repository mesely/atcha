-- W6: a master push switch preserves each existing category opt-out.
-- Inbox history stays independent of delivery. No preference row is reset.
begin;
alter table public.notification_prefs add column enabled boolean not null default true;
create or replace function public.pref_allows(p_user uuid,p_kind text) returns boolean
language sql stable security definer set search_path=public as $$
 select coalesce(p.enabled,true) and case
 when p_kind='daily_ready' then coalesce(p.daily_question,true)
 when p_kind in ('gentle_reminder','daily_urgent') then coalesce(p.daily_question,true) and coalesce(p.gentle_reminder,true)
 when p_kind in ('discussion_message','memory_message') then coalesce(p.messages,true) and (p_kind<>'memory_message' or coalesce(p.memories,true))
 when p_kind='memory_added' then coalesce(p.memories,true)
 when p_kind='partner_reacted' then coalesce(p.reactions,true)
 when p_kind in ('anniversary','milestone','important_date') then coalesce(p.milestones,true)
 when p_kind='date_plan_reminder' then coalesce(p.date_plans,true)
 when p_kind in ('game_nudge','guide_nudge','question_nudge','partner_answered','reveal_ready','game_started','game_turn','game_results','guide_started','guide_turn','guide_results','question_asked','question_answered') then coalesce(p.partner_activity,true)
 else true end from (select 1) x left join notification_prefs p on p.user_id=p_user
$$;
revoke all on function public.pref_allows(uuid,text) from public,anon,authenticated;
commit;
