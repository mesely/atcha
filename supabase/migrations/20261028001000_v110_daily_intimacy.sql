-- Atcha HS 1.1 — every day has something about closeness in it.
--
-- Product rule: each couple's day (the question, the quiz round and the game round)
-- contains at least one intimacy-related activity — affection, flirtation, desire — at a
-- level both partners have agreed to. Nothing is added to the 3-slot model (widgets, the
-- widget snapshot, the push badge and the constraints all count three things): the quiz or
-- the game round is the one that carries it, and the daily question carries it only when
-- neither round can.
--
--   content_packs.intimacy_tier   0 none · 1 affection / closeness (nothing explicit, no
--                                 consent needed) · 2 flirty (flirty switch on) · 3 adult
--                                 (both partners opted in: requires_intimate)
--
-- Ladder by consent (daily_intimacy_ceiling): both opted in -> up to tier 3, else flirty on
-- -> tier 2, else tier 1; a relationship younger than 14 days (relationship_start) stays at
-- tier 2 at most. The ladder is a ceiling, not a target: the day's pick aims for the top rung
-- on two days in three and steps one rung down on the third, never takes the same topic two
-- days running while another can carry it, and falls back to a lower rung by itself when the
-- top one has no unseen questions left. Adult content is part of the rhythm, not the whole.
--
-- Picking order inside a round (ensure_daily_rounds): language, then the intimacy tier as a
-- hard preference *before* freshness (a repeat beats a day without it), then yesterday's
-- topic last, then freshness, the rung and the older keys. Which of the two rounds carries
-- the closeness is decided per couple and day (the one with unseen closeness questions wins
-- when the other has none).
--
-- Also here: the Thursday "prediction" presentation is gone (no weekday maps to it; the 30
-- items stay in the pool as plain questions), and on the free plan the one open round is the
-- one that carries the day's closeness (daily_free_slot).
begin;

alter table public.content_packs
  add column if not exists intimacy_tier smallint not null default 0;
alter table public.content_packs drop constraint if exists content_packs_intimacy_tier_check;
alter table public.content_packs add constraint content_packs_intimacy_tier_check
  check (intimacy_tier between 0 and 3
         -- adult content never reaches a couple without the mutual opt-in
         and (intimacy_tier < 3 or requires_intimate)
         -- the flirty rung only ever shows when the flirty switch is on
         and (intimacy_tier <> 2 or tone = 'flirty'));

update public.content_packs set intimacy_tier = 3 where id in ('yakinlik', 'arzu', 'cesur_gece');
update public.content_packs set intimacy_tier = 2 where id = 'flortoz';
update public.content_packs set intimacy_tier = 1 where id = 'romantik';

-- ─────────────────────────────────────────────────────────────────────────────
-- Thursday: no more "prediction" presentation.
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.daily_presentation_for(p_day date) returns public.presentation_kind
language sql immutable set search_path = public as $$
  select (array['check_in', 'question', 'would_you_rather', 'question', 'tiny_challenge', 'memory_prompt',
                'conversation']::public.presentation_kind[])[extract(isodow from p_day)::int]
$$;

-- The 30 prediction-kind items stay usable, as plain questions.
update public.questions set presentation = 'question' where presentation = 'prediction';

-- Two daily rows still framed a guess ("öbürü tahmin etsin", "komik bir tahmin"): the
-- guess-your-partner mechanic is gone from the product, so they say what they mean now.
-- Guarded on the old text, so a row that was already edited is left alone.
update public.questions set prompt = prompt || $j${
  "tr": "Bugün ikinizin de sevdiği bir filmden birer replik paylaşın ve o sahneyi birlikte hatırlayın. Sonra yaz: Hangi filmi seçtin?",
  "en": "Today share a line each from a film you both love and remember the scene together. Then write: Which film did you choose?",
  "es": "Hoy compartan cada uno una frase de una película que los dos disfrutan y recuerden juntos la escena. Después escribe: ¿qué película elegiste?",
  "pt-BR": "Hoje cada um compartilha uma fala de um filme que os dois curtem, e vocês lembram a cena juntos. Depois escreva: que filme você escolheu?"
}$j$::jsonb
where id = 'd_243'
  and prompt ->> 'tr' = 'Bugün ikinizin de bildiği bir filmden birer replik yazın; öbürü tahmin etsin. Sonra yaz: Hangi filmi seçtin?';
update public.questions set prompt = prompt || $j${
  "tr": "İlk zamanlarda benim hakkımda yanıldığın komik bir şey neydi?",
  "en": "What did you funnily get wrong about me early on?",
  "es": "¿Qué impresión equivocada y graciosa tuviste de mí al principio?",
  "pt-BR": "Que impressão errada e engraçada você teve de mim no começo?"
}$j$::jsonb
where id = 'd_225'
  and prompt ->> 'tr' = 'İlk zamanlarda benim hakkımda yaptığın komik bir tahmin neydi?';

-- ─────────────────────────────────────────────────────────────────────────────
-- Helpers (internal)
-- ─────────────────────────────────────────────────────────────────────────────

-- The highest rung of closeness this couple's day may reach.
create or replace function public.daily_intimacy_ceiling(p_couple uuid, p_day date) returns integer
language sql stable security definer set search_path = public as $$
  select least(
    case
      when public.couple_allows_flirty(p_couple) and public.couple_allows_intimate(p_couple) then 3
      when public.couple_allows_flirty(p_couple) then 2
      else 1
    end,
    -- a relationship younger than two weeks stays below the adult rung
    case when coalesce((select p_day - c.relationship_start < 14 from couples c where c.id = p_couple), false)
         then 2 else 3 end)
$$;

-- Every (game family, topic) that can fill a round for this couple on this day, with how
-- many of its questions are in the couple's language and how many are still unseen. One
-- place for the eligibility rules (language, Atcha+, consent, intimacy ceiling).
create or replace function public.daily_round_candidates(p_couple uuid, p_day date, p_category text default null)
returns table (game_type_id text, pack_id text, tier integer, lang_n bigint, fresh_n bigint)
language sql stable security definer set search_path = public as $$
  -- materialized: the couple's facts are read once, not once per question row
  with ctx as materialized (
    select public.couple_languages(p_couple) as langs,
           coalesce(public.couple_is_premium(p_couple), false) as premium,
           public.couple_allows_flirty(p_couple) as flirty,
           public.couple_allows_intimate(p_couple) as intimate,
           public.daily_intimacy_ceiling(p_couple, p_day) as ceiling
  )
  select g.id::text, q.pack_id::text, p.intimacy_tier::integer,
         count(*) filter (where q.prompt ?& ctx.langs),
         count(*) filter (where sq.question_id is null and q.risk is distinct from 'R2')
  from ctx
  cross join game_types g
  join questions q on q.game_type_id = g.id
  join content_packs p on p.id = q.pack_id
  left join public.seen_questions(p_couple) sq on sq.question_id = q.id
  where g.is_active and (p_category is null or g.category = p_category)
    and q.is_active and p.is_active
    and public.content_fits(q.locales, ctx.langs) and public.content_fits(p.locales, ctx.langs)
    and (not p.is_premium or ctx.premium)
    and (not p.requires_intimate or ctx.intimate)
    and ((q.tone <> 'flirty' and p.tone <> 'flirty') or ctx.flirty)
    and p.intimacy_tier <= ctx.ceiling
  group by g.id, g.round_size, q.pack_id, p.intimacy_tier
  having count(*) filter (where q.risk is distinct from 'R2')
         + least(count(*) filter (where q.risk = 'R2'), 1) >= g.round_size
$$;

-- Whether the day's quiz/game rounds can carry an intimacy item for this couple at all.
create or replace function public.daily_rounds_can_carry_intimacy(p_couple uuid, p_day date) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.daily_round_candidates(p_couple, p_day) c
    where c.tier between 1 and public.daily_intimacy_ceiling(p_couple, p_day))
$$;

revoke execute on function public.daily_intimacy_ceiling(uuid, date),
  public.daily_round_candidates(uuid, date, text),
  public.daily_rounds_can_carry_intimacy(uuid, date) from public, anon, authenticated;

-- ─────────────────────────────────────────────────────────────────────────────
-- The day's quiz and game: one of them is the intimacy round.
-- ─────────────────────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.ensure_daily_rounds(p_couple uuid, p_day date DEFAULT NULL::date)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_day date := coalesce(p_day, public.couple_day(p_couple));
  v_flirty boolean := public.couple_allows_flirty(p_couple);
  v_langs text[] := public.couple_languages(p_couple);
  v_ceiling integer := public.daily_intimacy_ceiling(p_couple, v_day);
  v_slot text;
  v_prev_game text;
  v_game game_types;
  v_pack text;
  v_activity uuid;
  v_q record;
  v_pos integer;
  -- The round that carries the day's intimacy item (quiz or game, decided per couple and day
  -- so it does not move in step with the topic rotation); the other one, processed second,
  -- keeps to everyday topics unless this one could not carry it.
  v_intimacy_slot text := case when abs(hashtextextended(p_couple::text || ':' || v_day::text, 111)) % 2 = 0
                               then 'game' else 'quiz' end;
  v_has_intimacy boolean;
  v_need boolean;
  v_prev_pack text;
  v_prev_tier integer;
  -- One day in three steps down from the highest rung the couple allows (a rhythm, not a
  -- ladder to climb every day); the others aim for the top.
  v_step_down boolean := abs(hashtextextended(p_couple::text || ':' || v_day::text, 110)) % 3 = 0;
begin
  if (select status from couples where id = p_couple) is distinct from 'active' then
    return;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('daily_rounds:' || p_couple::text || ':' || v_day::text, 0));

  -- Whichever of the two rounds still has unseen closeness questions carries it today: the
  -- hash decides only while both do (the quiz and the game draw on different families, and
  -- one side must not run dry while the other still has fresh rounds).
  if not exists (select 1 from public.daily_round_candidates(p_couple, v_day, v_intimacy_slot) c
                 join game_types g on g.id = c.game_type_id
                 where c.tier between 1 and v_ceiling and c.fresh_n >= g.round_size)
     and exists (select 1 from public.daily_round_candidates(p_couple, v_day,
                   case when v_intimacy_slot = 'quiz' then 'game' else 'quiz' end) c
                 join game_types g on g.id = c.game_type_id
                 where c.tier between 1 and v_ceiling and c.fresh_n >= g.round_size) then
    v_intimacy_slot := case when v_intimacy_slot = 'quiz' then 'game' else 'quiz' end;
  end if;

  -- Already carried today (a round made earlier in the day, or by an older server)?
  select exists (
    select 1 from activities a join content_packs p on p.id = a.pack_id
    where a.couple_id = p_couple and a.daily_pick_day = v_day and a.daily_slot is not null
      and p.intimacy_tier > 0) into v_has_intimacy;

  -- The last intimacy round of the previous two days: its topic and its rung.
  select a.pack_id, p.intimacy_tier into v_prev_pack, v_prev_tier
  from activities a join content_packs p on p.id = a.pack_id
  where a.couple_id = p_couple and a.daily_slot is not null
    and a.daily_pick_day between v_day - 2 and v_day - 1 and p.intimacy_tier > 0
  order by a.daily_pick_day desc, a.created_at desc limit 1;

  foreach v_slot in array (case when v_intimacy_slot = 'quiz' then array['quiz', 'game'] else array['game', 'quiz'] end) loop
    if exists (select 1 from activities where couple_id = p_couple and daily_pick_day = v_day
               and daily_slot = v_slot) then
      continue;
    end if;
    select a.game_type_id into v_prev_game
    from activities a
    where a.couple_id = p_couple and a.daily_slot = v_slot and a.daily_pick_day < v_day
    order by a.daily_pick_day desc limit 1;

    v_need := not v_has_intimacy;
    v_pack := null;
    select g.*, x.pack_id as pick_pack, x.tier as pick_tier into v_q
    from game_types g
    join public.daily_round_candidates(p_couple, v_day, v_slot) x on x.game_type_id = g.id
    where g.is_active and g.category = v_slot
    order by
      (x.lang_n < g.round_size),
      -- 1.1: the day's intimacy item before freshness: a topic whose questions were all seen
      -- still beats a day without it (the repeat-allowed fallback).
      (v_need and not (x.tier between 1 and v_ceiling)),
      -- Not the same topic two days running (while another one can carry it) ...
      (v_need and x.pack_id is not distinct from v_prev_pack),
      -- A pack that cannot fill a round with unseen questions waits for the others.
      (x.fresh_n < g.round_size),
      -- Once the day has its closeness, the other round keeps to everyday topics.
      (not v_need and x.tier > 0),
      -- ... aim for the highest allowed rung, or one rung below on a step-down day,
      (v_need and ((x.tier >= v_ceiling) = v_step_down)),
      -- ... and not the same kind of closeness as yesterday's.
      (v_need and x.tier is not distinct from v_prev_tier),
      (x.pack_id in ('onarim_baglanma','takdir_minnet','iyi_haber') and exists (
        select 1 from activities a join activity_items i on i.activity_id=a.id
        where a.couple_id=p_couple and coalesce(a.day,a.daily_pick_day)>=v_day-6
          and coalesce(a.day,a.daily_pick_day)<=v_day and i.question_id like 'v103_%')),
      (g.id is not distinct from v_prev_game),
      (select count(*) from activities a where a.couple_id=p_couple and a.pack_id=x.pack_id
        and a.daily_pick_day>=v_day-14 and a.daily_pick_day<v_day)
        -0.35*public.preference_affinity(p_couple,x.pack_id,null,v_day),
      (select max(a.created_at) from activities a
        where a.couple_id = p_couple and a.game_type_id = g.id and a.pack_id = x.pack_id) nulls first,
      md5(p_couple::text || ':' || v_day::text || ':' || v_slot || ':' || g.id || ':' || x.pack_id)
    limit 1;
    if not found then
      continue;
    end if;
    select * into v_game from game_types where id = v_q.id;
    v_pack := v_q.pick_pack;
    if v_q.pick_tier > 0 then
      v_has_intimacy := true;
    end if;

    insert into activities (couple_id, kind, game_type_id, pack_id, daily_pick_day, daily_slot)
    values (p_couple, 'game', v_game.id, v_pack, v_day, v_slot)
    returning id into v_activity;

    v_pos := 0;
    for v_q in
      select r.id from (
        select q.id, q.risk, (q.format = 'text') as is_text, coalesce(u.uses, 0) as uses, u.last_used,
               not (q.prompt ?& v_langs) as no_lang,
               public.season_rank(q.cultural_tags, v_day) as season,
               md5(p_couple::text || ':' || v_day::text || ':' || q.id) as shuffle,
               row_number() over (partition by q.risk = 'R2'
                                  order by not (q.prompt ?& v_langs), coalesce(u.uses, 0) > 0, public.season_rank(q.cultural_tags, v_day), (q.format = 'text'),
                                           coalesce(u.uses, 0), u.last_used nulls first,
                                           md5(p_couple::text || ':' || v_day::text || ':' || q.id)) as nth
        from questions q join content_packs p on p.id = q.pack_id
        left join public.seen_questions(p_couple) u on u.question_id = q.id
        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
          and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
          and public.content_fits(q.locales, v_langs)
      ) r
      where r.risk is distinct from 'R2' or r.nth = 1
      order by r.no_lang, (r.uses > 0), r.season, r.is_text, r.uses, r.last_used nulls first, r.shuffle
      limit v_game.round_size
    loop
      perform public.add_item(v_activity, p_couple, v_pos, v_q.id, v_game.mode, false);
      v_pos := v_pos + 1;
    end loop;
  end loop;
end $function$;

-- ─────────────────────────────────────────────────────────────────────────────
-- The daily question: the 1.0.8 rule plus the ceiling, and — only when neither the quiz
-- nor the game can carry the day's closeness — a preference for a question that does.
-- ─────────────────────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.pick_daily_question(p_couple uuid, p_day date DEFAULT NULL::date)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with ctx as (
    select coalesce(p_day, public.couple_day(p_couple)) as day,
           (select c.status from couples c where c.id = p_couple) as status,
           public.couple_languages(p_couple) as langs
  ), lim as (
    select public.daily_intimacy_ceiling(p_couple, ctx.day) as ceiling,
           (ctx.status = 'active'
             and not public.daily_rounds_can_carry_intimacy(p_couple, ctx.day)) as need
    from ctx
  ), eligible as (
    select q.id, q.pack_id, q.construct, q.daily_rank, coalesce(q.presentation, 'question'::presentation_kind) as kind,
           (q.prompt ?& ctx.langs) as has_lang, p.intimacy_tier as tier
    from questions q
    join content_packs p on p.id = q.pack_id
    cross join ctx
    cross join lim
    where q.is_active and p.is_active and q.game_type_id is null and q.daily_rank is not null
      and public.content_fits(q.locales, ctx.langs) and public.content_fits(p.locales, ctx.langs)
      and (not p.is_premium or public.couple_is_premium(p_couple))
      and (not p.requires_intimate or public.couple_allows_intimate(p_couple))
      and (q.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
      and p.intimacy_tier <= lim.ceiling
      and (coalesce(q.presentation, 'question'::presentation_kind) <> 'tiny_challenge' or ctx.status = 'active')
      -- A question the couple skipped or marked "not for us" does not come back.
      and not exists (select 1 from question_skips s where s.couple_id = p_couple and s.question_id = q.id)
  ), usage as (
    select s.question_id, s.last_used from public.seen_questions(p_couple) s
  ), exposure as (
    select q.pack_id, count(*) filter (where a.day >= (select day from ctx)-14) as recent_uses
    from activities a join activity_items i on i.activity_id=a.id join questions q on q.id=i.question_id
    where a.couple_id=p_couple and a.kind='daily' and a.day < (select day from ctx)
    group by q.pack_id
  )
  select coalesce(
    (select e.id from eligible e left join usage u on u.question_id = e.id
     where e.daily_rank <= 14 and u.last_used is null and e.has_lang
       and not (select need from lim)
     order by e.daily_rank, e.id
     limit 1),
    (select e.id from eligible e left join usage u on u.question_id = e.id left join exposure ex on ex.pack_id=e.pack_id cross join ctx
     order by not e.has_lang,
              -- 1.1: only when the day's rounds cannot carry closeness: a question that does.
              ((select need from lim) and not (e.tier between 1 and (select ceiling from lim))),
              u.last_used is not null,
              -- Recent small packs cannot displace the older curated catalog for a week.
              (e.id like 'v103_%' and exists (
                select 1 from activities a join activity_items i on i.activity_id=a.id
                where a.couple_id=p_couple and a.day>=ctx.day-6 and a.day<ctx.day
                  and i.question_id like 'v103_%')),
              e.kind <> public.daily_presentation_for(ctx.day),
              e.kind <> 'question',
              -- Affinity breaks near ties; it cannot outweigh a full extra recent exposure.
              coalesce(ex.recent_uses,0)-0.35*public.preference_affinity(p_couple,e.pack_id,e.construct,ctx.day),
              u.last_used nulls first, e.daily_rank, e.id
     limit 1))
$function$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Free plan: its one open experience of the day.
--
-- Before: the first slot of daily_order that exists, and daily_order is the fixed list
-- quiz, game, question (v105): the free experience was always the quiz round. With the
-- closeness carried by one of the two rounds (either one, decided per couple and day), a
-- free couple reached it on about every second day, and the daily question — which only
-- carries it as a fallback — never.
-- Now: when the open slot would be a quiz/game round, it is the round that carries the
-- day's closeness (a day without one keeps the old pick). The number of open experiences
-- stays one and the daily question stays closed on the free plan, exactly as before; what
-- changes is which round is the free one: the closeness round every day, the everyday round
-- never. Pricing is untouched; the content mix of the free day is not.
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.daily_free_slot(p_couple uuid, p_day date) returns text
language sql stable security definer set search_path = public as $$
  with first_open as (
    select s from unnest(public.daily_order(p_couple, p_day)) with ordinality o(s, n)
    where (s = 'question' and exists (select 1 from activities a where a.couple_id = p_couple and a.kind = 'daily' and a.day = p_day))
       or (s <> 'question' and exists (select 1 from activities a where a.couple_id = p_couple
                                       and a.daily_pick_day = p_day and a.daily_slot = s))
    order by n limit 1
  ), closeness as (
    select o.s from unnest(public.daily_order(p_couple, p_day)) with ordinality o(s, n)
    where s <> 'question' and exists (
      select 1 from activities a join content_packs p on p.id = a.pack_id
      where a.couple_id = p_couple and a.daily_pick_day = p_day and a.daily_slot = s and p.intimacy_tier > 0)
    order by n limit 1
  )
  select case when f.s <> 'question' and c.s is not null then c.s else f.s end
  from first_open f left join closeness c on true
$$;
revoke all on function public.daily_free_slot(uuid, date) from public, anon, authenticated;

commit;
