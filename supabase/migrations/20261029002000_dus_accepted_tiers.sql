-- DUS bank: two more tiers for content that is accepted without a review pass.
--   official  an ÖSYM question: the key is ÖSYM's own (the explanation is the bank's, written once)
--   generated a question written by a model for study (accepted by the owner without a review pass)
-- `ready` (what games read) is true for them as it is for reviewed questions; quality_score stays what it
-- says: 100 only where reviews or ÖSYM's key stand behind it, lower for generated ones.
begin;

alter table public.dus_questions drop constraint if exists dus_questions_status_check;
alter table public.dus_questions add constraint dus_questions_status_check
  check (status in ('draft', 'ai_verified', 'expert_approved', 'official', 'generated', 'rejected', 'cancelled'));

drop view if exists public.dus_questions_playable;
alter table public.dus_questions drop column if exists ready;
alter table public.dus_questions add column ready boolean generated always as (
  not cancelled
  and verification_disagreements = 0
  and (
    status in ('official', 'generated')
    or (status in ('ai_verified', 'expert_approved') and quality_score >= 100)
  )
) stored;
create index if not exists dus_questions_ready_idx on public.dus_questions (branch_id) where ready;

create or replace view public.dus_questions_playable with (security_invoker = true) as
select q.*
from public.dus_questions q
left join public.dus_questions p on p.id = q.parent_id
where not q.cancelled
  and ((q.origin <> 'variant' and q.ready) or (q.origin = 'variant' and p.ready));
revoke all on public.dus_questions_playable from anon, authenticated;

commit;
