-- Atcha HS 1.2 — Neşter III: fewer, shorter, unforced games; "Bu akşam birlikte"; a forgiving rhythm.
-- docs/release-1.2/ATCHA_1.2_NESTER_3.md.
--
-- * Families that impose options retire: Yan Yana (predict), Sen Olsan Ne Yapardın? and Sırala. What stays
--   is open (Günün sorusu, Fark Ettim, Merdiven) or a genuine two-way pick (Hızlı Tur, Hangimiz, Hangi Bayrak?).
--   No round has five cards any more: Hızlı Tur 5 quick pairs, everything else 3 (Fark Ettim 2).
-- * The day: a warm-up game (Hızlı Tur, Hangimiz or Hangi Bayrak?), the day's question, and a small thing to do
--   together tonight (together_ideas). Any one of them done by both of you marks the day; all three make it a
--   full day. The game slot of the day is no longer created.
-- * Rhythm: days the two of you did something together. A single quiet day in between does not end it (habits
--   survive a missed day: Lally et al. 2010); the count is never shown as lost.
-- * Free plan: everything on Today is open; Atcha+ opens Keşfet.
-- * answer_echo only brings back answers one of you saved.
begin;

-- ─── families ───────────────────────────────────────────────────────────────────────────────────
update public.game_types set is_active = false where id in ('predict', 'what_would_you_do', 'sirala');
update public.game_types set category = 'quiz' where id = 'red_green';
update public.game_types set round_size = 4,
  subtitle = subtitle || '{"tr": "Dört hızlı ikilik. İlk aklına gelen en doğrusu.", "en": "Four quick pairs. Your first thought is the right one."}'::jsonb
  where id = 'hizli_tur';
update public.game_types set round_size = 3,
  subtitle = subtitle || '{"tr": "Üç soru: sen mi, o mu? İkiniz de seçersiniz, sonra yan yana bakarsınız.", "en": "Three questions: you or them? You both pick, then look side by side."}'::jsonb
  where id = 'who_more';
update public.game_types set round_size = 2,
  subtitle = subtitle || '{"tr": "İki kart. Onda fark ettiğin güzel bir şey ve bunun onun hakkında söyledikleri.", "en": "Two cards. Something good you noticed in them and what it says about them."}'::jsonb
  where id = 'fark_ettim';
update public.game_types set round_size = 3,
  subtitle = subtitle || '{"tr": "Üç basamak. Hafif başlar, her basamakta biraz daha derine iner. Acele yok.", "en": "Three steps. It starts light and goes a little deeper each time. No hurry."}'::jsonb
  where id = 'merdiven';
update public.game_types set round_size = 3 where id in ('red_green', 'bizim_quiz');

create or replace function public.daily_round_size(p_game text, p_slot text) returns integer
language sql immutable set search_path = public as $$
  select case when p_game = 'hizli_tur' then 4 else 3 end
$$;
revoke all on function public.daily_round_size(text, text) from public, anon, authenticated;

-- ─── the day's question: the first two weeks keep the weekday's theme too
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
    select q.id, q.pack_id, q.construct, coalesce(q.depth, 2) as depth, q.daily_rank, coalesce(q.presentation, 'question'::presentation_kind) as kind,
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
      -- Neşter III (third panel): the day's question keeps to what every couple lives too; the stage-of-life
      -- topics stay in Keşfet, and Uzak Mesafe's questions go to a long-distance couple only.
      and q.pack_id not in ('evlilik', 'dugun_nisan', 'kayin_aile', 'aile', 'gelenek_degerler', 'birlikte_yasam',
                            'bizim_evde', 'kariyer', 'para', 'para_hayat', 'onarim_baglanma')
      and (q.pack_id <> 'uzak_mesafe' or coalesce((select long_distance from couples where id = p_couple), false))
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
     -- Neşter III: the starter that carries the weekday's theme first (two per theme in the bank).
     order by not (e.construct = any(public.daily_arc((select day from ctx)))), e.daily_rank, e.id
     limit 1),
    (select e.id from eligible e left join usage u on u.question_id = e.id left join exposure ex on ex.pack_id=e.pack_id cross join ctx
     order by not e.has_lang,
              -- 1.1: only when the day's rounds cannot carry closeness: a question that does.
              ((select need from lim) and not (e.tier between 1 and (select ceiling from lim))),
              -- 1.2: not deeper than this couple's day allows, then unseen, then the weekday's function.
              e.depth > public.daily_depth_ceiling(p_couple, ctx.day),
              u.last_used is not null,
              not (e.construct = any(public.daily_arc(ctx.day))),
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

-- ─── two homes ─────────────────────────────────────────────────────────────────────────────────
-- "Ayrı evlerde yaşıyoruz" (Neşter III, third persona panel: an engaged couple and a student couple in the same
-- city but two homes kept getting ideas for one living room). Private per person, like the stage; the couple
-- counts as apart when either says so.
alter table public.relationship_preferences add column if not exists lives_apart boolean not null default false;

create or replace function public.set_lives_apart(p_apart boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  insert into relationship_preferences (user_id, lives_apart) values (auth.uid(), coalesce(p_apart, false))
  on conflict (user_id) do update set lives_apart = excluded.lives_apart, updated_at = now();
end $$;
revoke all on function public.set_lives_apart(boolean) from public, anon;
grant execute on function public.set_lives_apart(boolean) to authenticated;

create or replace function public.couple_lives_apart(p_couple uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(bool_or(r.lives_apart), false)
  from couple_members m join relationship_preferences r on r.user_id = m.user_id
  where m.couple_id = p_couple
$$;
revoke all on function public.couple_lives_apart(uuid) from public, anon, authenticated;

-- ─── together tonight ──────────────────────────────────────────────────────────────────────────
create table public.together_ideas (
  id text primary key check (id ~ '^tg_[a-z0-9_]{3,40}$'),
  title jsonb not null,
  body jsonb not null,
  minutes smallint not null check (minutes in (10, 20, 30, 45)),
  setting text not null check (setting in ('evde', 'disarida', 'uzaktan', 'her_yerde')),
  photo boolean not null default false,
  construct text,
  -- What it asks of you: talking (konus), doing (yap), photos (foto), going out (disari), a little flirty (flort).
  kind text not null default 'konus' check (kind in ('konus', 'yap', 'foto', 'disari', 'flort')),
  -- Can a long-distance couple do it on a call, as written?
  remote boolean not null default false,
  sort_order integer not null default 0,
  is_active boolean not null default true
);
alter table public.together_ideas enable row level security;
create policy together_ideas_read on public.together_ideas for select to authenticated using (is_active);
revoke all on public.together_ideas from anon;

create table public.daily_together (
  couple_id uuid not null references public.couples (id) on delete cascade,
  day date not null,
  idea_id text not null references public.together_ideas (id),
  swaps smallint not null default 0,
  done_at timestamptz,
  done_by uuid references auth.users (id) on delete set null,
  primary key (couple_id, day)
);
alter table public.daily_together enable row level security;
create policy daily_together_read on public.daily_together for select to authenticated
  using (public.is_couple_member(couple_id));
revoke all on public.daily_together from anon;
revoke insert, update, delete on public.daily_together from authenticated;

-- Today's idea for the couple (made once a day). Neşter III, after the first persona panel:
-- * a long-distance couple only gets what works on a call (remote); a couple under one roof never gets an
--   'uzaktan' one;
-- * flirty ideas only for a couple that opened flirty content, and they come on Friday and Saturday;
-- * variety: not the kind of idea of the last two days, at most one photo idea a week, not more than two
--   talking ones in a week (the day's question is already the talking part), a longer outing on the weekend;
-- * not one of the last 60 days', then a fixed shuffle of the couple and the day.
create or replace function public.pick_together(p_couple uuid, p_day date, p_not text default null,
                                                 p_seed integer default 0) returns text
language sql stable security definer set search_path = public as $$
  with c as (
    select coalesce(cp.long_distance, false) as far, public.couple_allows_flirty(p_couple) as flirty,
           extract(isodow from p_day)::int as dow, public.couple_lives_apart(p_couple) as apart
    from couples cp where cp.id = p_couple
  ), recent as (
    select t.kind, d.day from daily_together d join together_ideas t on t.id = d.idea_id
    where d.couple_id = p_couple and d.day between p_day - 13 and p_day - 1
  )
  select t.id from together_ideas t cross join c
  where t.is_active and t.id is distinct from p_not
    -- two homes in one city: weekday evenings are on the phone, the weekend is out or anywhere, never one
    -- living room
    and (case when c.far then t.remote
              when c.apart then (case when c.dow in (6, 7) then t.setting not in ('evde', 'uzaktan')
                                      -- a weeknight: on the phone, or a short meet-up anywhere; never a
                                      -- video dinner date (fifth panel: "we can actually meet")
                                      else (t.remote or t.setting = 'her_yerde')
                                           and not (t.setting = 'uzaktan' and t.kind = 'flort') end)
              else t.setting <> 'uzaktan' end)
    and (t.kind <> 'flort' or c.flirty)
    -- weekday evenings never send you out (fourth panel: a Tuesday chestnut walk in the cold)
    and (t.kind <> 'disari' or c.dow in (6, 7))
  order by exists (select 1 from daily_together d where d.couple_id = p_couple and d.idea_id = t.id
                   and d.day > p_day - 60),
           -- Saturday goes out; Friday is the flirty evening of a couple that opened it
           (c.dow = 6 and not c.far and t.kind <> 'disari'),
           (c.flirty and c.dow = 5 and t.kind <> 'flort'),
           -- the kind of the last two days waits
           exists (select 1 from recent r where r.kind = t.kind and r.day >= p_day - 2),
           -- photos once a fortnight, a talking idea once a week (the day's question is the talking part;
           -- second persona panel)
           (t.kind = 'foto' and exists (select 1 from recent r where r.kind = 'foto')),
           (t.kind = 'konus' and exists (select 1 from recent r where r.kind = 'konus' and r.day >= p_day - 6)),
           -- Saturday goes out (a long-distance couple: their call-date evening), weekday evenings stay in
           -- (third panel: dark, cold November evenings, children at home)
           (c.dow = 6 and not c.far and t.kind <> 'disari'),
           (c.dow not in (6, 7) and t.kind = 'disari'),
           -- a flirty evening on Friday (and a long-distance couple's Saturday), never on a weekday
           (t.kind = 'flort' and c.dow not in (5, 6)),
           (c.flirty and (c.dow = 5 or (c.far and c.dow = 6)) and t.kind <> 'flort'),
           (c.dow not in (6, 7) and t.minutes > 30),
           md5(p_couple::text || ':' || p_day::text || ':' || p_seed::text || ':' || t.id)
  limit 1
$$;
revoke all on function public.pick_together(uuid, date, text, integer) from public, anon, authenticated;

create or replace function public.ensure_daily_together(p_couple uuid, p_day date) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_idea text;
begin
  if (select status from couples where id = p_couple) is distinct from 'active' then
    return;
  end if;
  if exists (select 1 from daily_together where couple_id = p_couple and day = p_day) then
    return;
  end if;
  v_idea := public.pick_together(p_couple, p_day);
  if v_idea is null then
    return;
  end if;
  insert into daily_together (couple_id, day, idea_id) values (p_couple, p_day, v_idea)
  on conflict (couple_id, day) do nothing;
end $$;
revoke all on function public.ensure_daily_together(uuid, date) from public, anon, authenticated;

create or replace function public.together_json(p_couple uuid, p_day date) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', t.id, 'title', t.title, 'body', t.body, 'minutes', t.minutes, 'setting', t.setting,
    'photo', t.photo, 'kind', t.kind, 'remote', t.remote, 'done', d.done_at is not null, 'done_at', d.done_at,
    'done_by_me', d.done_by = auth.uid(), 'swaps_left', greatest(0, 2 - d.swaps))
  from daily_together d join together_ideas t on t.id = d.idea_id
  where d.couple_id = p_couple and d.day = p_day
$$;
revoke all on function public.together_json(uuid, date) from public, anon, authenticated;

-- "Yaptık" (or, with false, taking it back the same day). Either of you can mark it; it is one thing done
-- together.
create or replace function public.together_mark(p_done boolean default true) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_day date;
begin
  if v_couple is null then
    raise exception 'no_couple' using errcode = 'P0001';
  end if;
  v_day := public.couple_day(v_couple);
  perform public.ensure_daily_together(v_couple, v_day);
  update daily_together set
    done_at = case when p_done then coalesce(done_at, now()) end,
    done_by = case when p_done then coalesce(done_by, auth.uid()) end
  where couple_id = v_couple and day = v_day;
  return public.together_json(v_couple, v_day);
end $$;
revoke all on function public.together_mark(boolean) from public, anon;
grant execute on function public.together_mark(boolean) to authenticated;

-- "Başka bir fikir": twice a day, before it is done.
create or replace function public.together_swap() returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_day date;
  v_row daily_together;
  v_next text;
begin
  if v_couple is null then
    raise exception 'no_couple' using errcode = 'P0001';
  end if;
  v_day := public.couple_day(v_couple);
  perform public.ensure_daily_together(v_couple, v_day);
  select * into v_row from daily_together where couple_id = v_couple and day = v_day for update;
  if v_row.done_at is null and v_row.swaps < 2 then
    v_next := public.pick_together(v_couple, v_day, v_row.idea_id, v_row.swaps + 1);
    if v_next is not null then
      update daily_together set idea_id = v_next, swaps = swaps + 1 where couple_id = v_couple and day = v_day;
    end if;
  end if;
  return public.together_json(v_couple, v_day);
end $$;
revoke all on function public.together_swap() from public, anon;
grant execute on function public.together_swap() to authenticated;

-- ─── the day, the week, the rhythm ────────────────────────────────────────────────────────────
-- A day counts when the two of you both took part in something of it (a question, a round), or did the
-- evening's thing together.
create or replace function public.couple_day_joint(p_couple uuid, p_day date) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from daily_together d where d.couple_id = p_couple and d.day = p_day and d.done_at is not null)
      or exists (
        select 1 from activities a
        join activity_items i on i.activity_id = a.id
        join answers x on x.item_id = i.id
        where a.couple_id = p_couple and ((a.kind = 'daily' and a.day = p_day) or a.daily_pick_day = p_day)
        group by a.id having count(distinct x.user_id) = 2)
$$;
revoke all on function public.couple_day_joint(uuid, date) from public, anon, authenticated;

-- A full day: the question answered by both, the warm-up finished by both, the evening's thing done.
create or replace function public.couple_day_full(p_couple uuid, p_day date) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from daily_together d where d.couple_id = p_couple and d.day = p_day and d.done_at is not null)
     and exists (
        select 1 from activities a join activity_items i on i.activity_id = a.id join answers x on x.item_id = i.id
        where a.couple_id = p_couple and a.kind = 'daily' and a.day = p_day
        group by a.id having count(distinct x.user_id) = 2)
     and (not exists (select 1 from activities a where a.couple_id = p_couple and a.daily_pick_day = p_day
                      and a.daily_slot = 'quiz')
          or exists (
        select 1 from activities a join activity_items i on i.activity_id = a.id
        where a.couple_id = p_couple and a.daily_pick_day = p_day and a.daily_slot = 'quiz'
        group by a.id
        having count(*) * 2 <= (select count(*) from answers x join activity_items j on j.id = x.item_id
                                where j.activity_id = a.id)))
$$;
revoke all on function public.couple_day_full(uuid, date) from public, anon, authenticated;

create or replace function public.today_week_json(p_couple uuid, p_day date) returns jsonb
language sql stable security definer set search_path = public as $$
  with w as (
    select (p_day - (extract(isodow from p_day)::int - 1) + g)::date as d
    from generate_series(0, 6) g
  )
  select jsonb_build_object(
    'start', (select min(d) from w),
    'days', (select jsonb_agg(w.d <= p_day and public.couple_day_joint(p_couple, w.d) order by w.d) from w),
    'full', (select jsonb_agg(w.d <= p_day and public.couple_day_full(p_couple, w.d) order by w.d) from w))
$$;
revoke all on function public.today_week_json(uuid, date) from public, anon, authenticated;

-- Days in a row the two of you did something together. Today counts once it happens and never breaks the
-- run before it; one quiet day in between is forgiven, two end the run.
create or replace function public.couple_rhythm(p_couple uuid, p_day date) returns integer
language plpgsql stable security definer set search_path = public as $$
declare
  v_d date := p_day;
  v_n integer := 0;
  v_gap integer := 0;
begin
  if not public.couple_day_joint(p_couple, v_d) then
    v_d := v_d - 1;
  end if;
  while v_d > p_day - 400 loop
    if public.couple_day_joint(p_couple, v_d) then
      v_n := v_n + 1;
      v_gap := 0;
    else
      v_gap := v_gap + 1;
      exit when v_gap >= 2;
    end if;
    v_d := v_d - 1;
  end loop;
  return v_n;
end $$;
revoke all on function public.couple_rhythm(uuid, date) from public, anon, authenticated;

-- The days you did something together this month: a number that only grows, shown when the rhythm is
-- short (so two quiet days never look like a loss; the persona panel's anxious-avoidant couple).
create or replace function public.couple_month_days(p_couple uuid, p_day date) returns integer
language sql stable security definer set search_path = public as $$
  select count(*)::int from generate_series(date_trunc('month', p_day)::date, p_day, interval '1 day') g(d)
  where public.couple_day_joint(p_couple, g.d::date)
$$;
revoke all on function public.couple_month_days(uuid, date) from public, anon, authenticated;

create or replace function public.today_access(p_couple uuid, p_day date) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'state', public.couple_access(p_couple),
    'order', to_jsonb(public.daily_order(p_couple, p_day)),
    'free_slot', 'question',
    'free_slots', '["quiz", "question", "together"]'::jsonb,
    'locked', '[]'::jsonb,
    'preview_expires_at', (select preview_expires_at from couples where id = p_couple))
$$;
revoke all on function public.today_access(uuid, date) from public, anon, authenticated;

alter function public.get_today_all(text) rename to get_today_all_v120;
revoke all on function public.get_today_all_v120(text) from public, anon, authenticated;
create function public.get_today_all(p_timezone text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  j jsonb := public.get_today_all_v120(p_timezone);
  v_couple uuid := public.my_couple_id();
  v_day date;
begin
  if v_couple is null then
    return j;
  end if;
  v_day := public.couple_day(v_couple);
  perform public.ensure_daily_together(v_couple, v_day);
  return j || jsonb_build_object(
    'week', public.today_week_json(v_couple, v_day),
    'rhythm', public.couple_rhythm(v_couple, v_day),
    'month_days', public.couple_month_days(v_couple, v_day),
    'together', public.together_json(v_couple, v_day));
end $$;
revoke all on function public.get_today_all(text) from public, anon;
grant execute on function public.get_today_all(text) to authenticated;

-- ─── Geçmiş: only what you saved comes back ─────────────────────────────────────────────────────
create or replace function public.answer_echo() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'activity_id', a.id, 'item_id', i.id, 'day', a.day, 'prompt', i.prompt,
    'mine', m.value ->> 'text', 'partner', p.value ->> 'text')
  from activities a
  join activity_items i on i.activity_id = a.id
  join saved_items s on s.item_id = i.id and s.couple_id = a.couple_id
  join answers m on m.item_id = i.id and m.user_id = auth.uid()
  join answers p on p.item_id = i.id and p.user_id <> auth.uid()
  where a.couple_id = public.my_couple_id()
    and a.kind = 'daily'
    and a.day <= public.couple_day(a.couple_id) - 7
    and i.format::text = 'text'
    and (i.revealed_at is not null or public.is_item_revealed(i.id))
    and length(trim(coalesce(m.value ->> 'text', ''))) >= 3
    and length(trim(coalesce(p.value ->> 'text', ''))) >= 3
  order by md5(a.couple_id::text || ':' || public.couple_day(a.couple_id)::text || ':' || i.id::text)
  limit 1
$$;
revoke all on function public.answer_echo() from public, anon;
grant execute on function public.answer_echo() to authenticated;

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
  -- 1.2: the weekday's function (docs/release-1.2 §6) and how deep the day may go.
  -- 1.2 Bugün: the round is cut to daily_round_size (warm-up 3, encore 3); see the header.
  v_arc text[] := public.daily_arc(v_day);
  v_depth integer := public.daily_depth_ceiling(p_couple, v_day);
  v_far boolean := coalesce((select long_distance from couples where id = p_couple), false);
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

    -- Neşter III: the warm-up is now the day's only round, so closeness is three evenings a week
    -- (Wednesday, Friday, Saturday) for a couple that opened flirty content and one (Saturday) for a
    -- couple that did not; the other days keep to everyday topics.
    v_need := not v_has_intimacy and (case when v_flirty then extract(isodow from v_day)::int in (3, 5, 6)
                                            else extract(isodow from v_day)::int = 6 end);
    v_pack := null;
    select g.*, x.pack_id as pick_pack, x.tier as pick_tier into v_q
    from game_types g
    join public.daily_round_candidates(p_couple, v_day, v_slot) x on x.game_type_id = g.id
    where g.is_active and g.category = v_slot
      -- 1.2: Merdiven is chosen, never handed out; Fark Ettim is Thursday's (appreciation) round.
      and g.id <> 'merdiven'
      -- 1.2 Neşter III: the warm-up is a quick game (Hızlı Tur, Hangimiz, Hangi Bayrak?);
      -- Fark Ettim is written, so it lives in Keşfet.
      and g.id <> 'fark_ettim'
      -- Touch cards are for a couple under one roof (a long-distance one gets Uzak Mesafe's).
      and not (v_far and x.pack_id = 'dokunus')
      -- Neşter III (second panel): the warm-up keeps to topics every couple lives. The ones that assume a
      -- stage of life (marriage, a wedding, in-laws, a shared home, work, money) and repair stay in Keşfet.
      and x.pack_id not in ('evlilik', 'dugun_nisan', 'kayin_aile', 'aile', 'gelenek_degerler', 'birlikte_yasam',
                            'bizim_evde', 'kariyer', 'para', 'para_hayat', 'onarim_baglanma',
                            -- fourth panel: jealousy on a quiet evening starts arguments
                            'kiskanclik', 'sinirlar')
      -- Uzak Mesafe is for a long-distance couple only (third panel: a couple under one roof got it).
      and (v_far or x.pack_id <> 'uzak_mesafe')
    order by
      (x.lang_n < g.round_size),
      -- Neşter III: freshness first. A pack that cannot fill a round with unseen questions waits
      -- for the others, even on a closeness evening (a seen card never comes back while new ones wait).
      (x.fresh_n < g.round_size),
      -- Not yesterday's game, not this weekday's game of last week, and Hangi Bayrak? at most twice a
      -- week (the panel found it the longest).
      (g.id is not distinct from v_prev_game),
      exists (select 1 from activities a where a.couple_id = p_couple and a.daily_pick_day = v_day - 7
              and a.game_type_id = g.id and a.pack_id = x.pack_id),
      -- A topic waits ten days (third panel: Kıskançlık three times in three weeks).
      exists (select 1 from activities a where a.couple_id = p_couple and a.pack_id = x.pack_id
              and a.daily_slot is not null and a.daily_pick_day between v_day - 9 and v_day - 1),
      (g.id = 'red_green' and (select count(*) from activities a where a.couple_id = p_couple
         and a.game_type_id = 'red_green' and a.daily_pick_day between v_day - 6 and v_day - 1) >= 2),
      -- sixth panel: no game three times in a week (Hangimiz came every second day)
      ((select count(*) from activities a where a.couple_id = p_couple and a.daily_slot is not null
         and a.game_type_id = g.id and a.daily_pick_day between v_day - 6 and v_day - 1) >= 3),
      (v_need and not (x.tier between 1 and v_ceiling)),
      -- Not the same topic two days running (while another one can carry it) ...
      (v_need and x.pack_id is not distinct from v_prev_pack),
      -- Once the day has its closeness, the other round keeps to everyday topics.
      (not v_need and x.tier > 0),
      -- ... aim for the highest allowed rung, or one rung below on a step-down day,
      (v_need and ((x.tier >= v_ceiling) = v_step_down)),
      -- ... and not the same kind of closeness as yesterday's.
      (v_need and x.tier is not distinct from v_prev_tier),
      -- 1.2: a round that can carry the weekday's function comes first.
      -least(1.0, (select count(*) from questions q where q.is_active and q.game_type_id = g.id and q.pack_id = x.pack_id
                    and q.construct = any(v_arc))::numeric / g.round_size),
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
        select q.id, q.risk, (q.format = 'text') as is_text, coalesce(q.depth, 2) > v_depth as too_deep,
               not (q.construct = any(v_arc)) as off_arc, coalesce(u.uses, 0) as uses, u.last_used,
               not (q.prompt ?& v_langs) as no_lang,
               public.season_rank(q.cultural_tags, v_day) as season,
               md5(p_couple::text || ':' || v_day::text || ':' || q.id) as shuffle,
               row_number() over (partition by q.risk = 'R2'
                                  order by not (q.prompt ?& v_langs), coalesce(u.uses, 0) > 0, coalesce(q.depth, 2) > v_depth,
                                           not (q.construct = any(v_arc)), public.season_rank(q.cultural_tags, v_day), (q.format = 'text'),
                                           coalesce(u.uses, 0), u.last_used nulls first,
                                           md5(p_couple::text || ':' || v_day::text || ':' || q.id)) as nth
        from questions q join content_packs p on p.id = q.pack_id
        left join public.seen_questions(p_couple) u on u.question_id = q.id
        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
          and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
          and public.content_fits(q.locales, v_langs)
      ) r
      where r.risk is distinct from 'R2' or r.nth = 1
      order by r.no_lang, (r.uses > 0), r.too_deep, r.off_arc, r.season, r.is_text, r.uses, r.last_used nulls first, r.shuffle
      limit public.daily_round_size(v_game.id, v_slot)
    loop
      perform public.add_item(v_activity, p_couple, v_pos, v_q.id, v_game.mode, false);
      v_pos := v_pos + 1;
    end loop;
  end loop;
end $function$;
revoke execute on function public.ensure_daily_rounds(uuid, date) from public, anon, authenticated;

commit;
