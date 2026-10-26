-- Start today over for ONE couple, as if the day had just begun.
--
-- Why: the 1.0.9 update brought new content (the Arzu and Cesur Gece packs,
-- the adult daily round). The day's three activities are created once per day
-- and never change, so the couple would only see the new content tomorrow.
-- This removes TODAY'S daily set for one couple; the app builds a fresh one
-- the next time Bugün opens. It changes no rule: the selection logic, the
-- no-repeat history of other days, answers, memories and games you started
-- yourselves are all left alone.
--
-- How (Supabase dashboard > SQL editor, nothing runs until you press Run):
--   1. Put the account's e-mail below.
--   2. Run the SELECT first and read it: it lists what would go.
--   3. Run the DELETE (the last statement) when it looks right.
--
-- What goes: today's daily question and the two daily rounds (quiz, game),
-- with the answers given to them today and their conversation. Nothing else.

-- 1. What would be removed (dry run)
with me as (
  select m.couple_id
  from auth.users u
  join public.couple_members m on m.user_id = u.id and m.left_at is null
  where u.email = 'slmnylmz2002@gmail.com'
), d as (
  select couple_id, public.couple_day(couple_id) as day from me
)
select a.id, a.kind, a.daily_slot, a.pack_id, a.game_type_id,
       (select count(*) from public.answers x
          join public.activity_items i on i.id = x.item_id
         where i.activity_id = a.id) as answers_given
from public.activities a
join d on d.couple_id = a.couple_id
where a.daily_pick_day = d.day or (a.kind = 'daily' and a.day = d.day)
order by a.created_at;

-- 2. The fresh start (run after reading the list above)
-- with me as (
--   select m.couple_id
--   from auth.users u
--   join public.couple_members m on m.user_id = u.id and m.left_at is null
--   where u.email = 'slmnylmz2002@gmail.com'
-- ), d as (
--   select couple_id, public.couple_day(couple_id) as day from me
-- )
-- delete from public.activities a
-- using d
-- where a.couple_id = d.couple_id
--   and (a.daily_pick_day = d.day or (a.kind = 'daily' and a.day = d.day));
