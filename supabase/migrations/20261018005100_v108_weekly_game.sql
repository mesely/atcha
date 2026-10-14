-- Atcha HS 1.0.8 — Haftanın oyunu: every week one of three, in a fixed order,
-- the same for both partners:
--   Haftanın Düellosu  →  Haftanın Tahmin Oyunu  →  Haftanın Açık Artırması
-- The duel keeps its own tables (duel_matches). Tahmin and Açık Artırma are
-- played apart and revealed together: nothing of one partner's answer, and
-- never the true order of a Tahmin list, reaches the other before both have
-- answered. Lists carry their source and licence. Free for everyone.
begin;

create table if not exists public.weekly_lists (
  id text primary key check (id ~ '^[a-z0-9_]{2,40}$'),
  kind text not null check (kind in ('predict', 'auction')),
  title jsonb not null check (title ? 'tr'),
  subtitle jsonb,
  -- Ten items: [{id, label{lang}, value, fact_n?, fact_u?}]. predict: value = true rank
  -- (1 = first), fact_* = the measured number and its unit; auction: value = price in points.
  items jsonb not null check (jsonb_typeof(items) = 'array' and jsonb_array_length(items) = 10),
  budget integer check (budget is null or budget between 20 and 500),
  source jsonb not null,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  check ((kind = 'auction') = (budget is not null))
);
alter table public.weekly_lists enable row level security;
revoke all on public.weekly_lists from anon, authenticated;

create table if not exists public.weekly_runs (
  couple_id uuid not null references public.couples (id) on delete cascade,
  week date not null,
  kind text not null check (kind in ('predict', 'auction')),
  list_id text not null references public.weekly_lists (id),
  answers jsonb not null default '{}'::jsonb,   -- user id -> {"order":[ids]} | {"pick":[ids]}
  votes jsonb not null default '{}'::jsonb,     -- user id -> user id whose roster is better (auction)
  finished_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (couple_id, week)
);
alter table public.weekly_runs enable row level security;
revoke all on public.weekly_runs from anon, authenticated;

-- ─── which game this week ───────────────────────────────────────────────────
create or replace function public.weekly_game_kind(p_couple uuid, p_week date) returns text
language sql immutable as $$
  select (array['duel', 'predict', 'auction'])[1 + ((((p_week - date '2026-10-12') / 7) % 3) + 3) % 3]
$$;

-- The list of the week for a kind: lists this couple has not had come first,
-- in sort order, rotating with the week; stable for a couple and week.
create or replace function public.weekly_list_for(p_couple uuid, p_week date, p_kind text) returns text
language sql stable security definer set search_path = public as $$
  select coalesce(
    (select r.list_id from weekly_runs r where r.couple_id = p_couple and r.week = p_week),
    (select l.id
     from weekly_lists l
     left join (select list_id, max(week) as last_week from weekly_runs
                where couple_id = p_couple and week < p_week group by list_id) h on h.list_id = l.id
     where l.is_active and l.kind = p_kind
     order by h.last_week nulls first,
              (((row_number() over (order by l.sort_order, l.id) - 1
                 - ((p_week - date '2026-10-12') / 21)) % count(*) over ()) + count(*) over ()) % count(*) over (),
              l.sort_order, l.id
     limit 1))
$$;
revoke all on function public.weekly_game_kind(uuid, date), public.weekly_list_for(uuid, date, text)
  from public, anon, authenticated;

-- ─── what the caller may see ────────────────────────────────────────────────
create or replace function public.weekly_state(p_couple uuid, p_week date, p_uid uuid default auth.uid()) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_uid uuid := p_uid;
  v_kind text := public.weekly_game_kind(p_couple, p_week);
  v_list weekly_lists;
  r weekly_runs;
  v_members uuid[];
  v_both boolean;
  v_items jsonb;
  v_result jsonb := null;
  v_truth jsonb;
  v_scores jsonb;
  v_win text;
begin
  if v_kind = 'duel' then
    return jsonb_build_object('week', p_week, 'kind', 'duel');
  end if;
  select * into v_list from weekly_lists where id = public.weekly_list_for(p_couple, p_week, v_kind);
  if v_list.id is null then
    return jsonb_build_object('week', p_week, 'kind', v_kind, 'empty', true);
  end if;
  select * into r from weekly_runs where couple_id = p_couple and week = p_week;
  select array_agg(user_id order by user_id) into v_members
  from couple_members where couple_id = p_couple and left_at is null;
  v_both := r.couple_id is not null and (select count(*) from jsonb_object_keys(r.answers)) >= 2;

  -- Items in an order that is the same for the couple and carries no hint of the truth.
  select jsonb_agg(case when v_kind = 'auction'
                        then jsonb_build_object('id', e.i ->> 'id', 'label', e.i -> 'label', 'price', (e.i ->> 'value')::int)
                        else jsonb_build_object('id', e.i ->> 'id', 'label', e.i -> 'label') end
                   order by md5(p_couple::text || ':' || v_list.id || ':' || (e.i ->> 'id')))
  into v_items from jsonb_array_elements(v_list.items) e(i);

  if v_both then
    if v_kind = 'predict' then
      select jsonb_agg(e.i ->> 'id' order by (e.i ->> 'value')::int) into v_truth
      from jsonb_array_elements(v_list.items) e(i);
      select jsonb_object_agg(a.key, jsonb_build_object(
          'score', greatest(0, 100 - 2 * d.dist),
          'exact', d.exact))
      into v_scores
      from jsonb_each(r.answers) a,
      lateral (
        select coalesce(sum(abs(t.pos - g.pos)), 0)::int as dist,
               count(*) filter (where t.pos = g.pos)::int as exact
        from (select x.id, x.ord as pos from jsonb_array_elements_text(v_truth) with ordinality x(id, ord)) t
        join (select x.id, x.ord as pos from jsonb_array_elements_text(a.value -> 'order') with ordinality x(id, ord)) g
          on g.id = t.id) d;
      v_result := jsonb_build_object('truth', v_truth, 'scores', v_scores, 'answers', r.answers,
        'facts', (select coalesce(jsonb_object_agg(e.i ->> 'id', jsonb_build_object('n', e.i -> 'fact_n', 'u', e.i -> 'fact_u')), '{}'::jsonb)
                  from jsonb_array_elements(v_list.items) e(i) where e.i ? 'fact_n'));
    else
      v_win := case when (select count(*) from jsonb_object_keys(r.votes)) >= 2 then
        (select case when count(distinct value) = 1 then min(value) end from jsonb_each_text(r.votes)) end;
      v_result := jsonb_build_object(
        'rosters', r.answers,
        'totals', (select jsonb_object_agg(a.key, (select coalesce(sum((e.i ->> 'value')::int), 0)
                     from jsonb_array_elements(v_list.items) e(i)
                     where (e.i ->> 'id') in (select jsonb_array_elements_text(a.value -> 'pick'))))
                   from jsonb_each(r.answers) a),
        'votes_in', (select count(*) from jsonb_object_keys(r.votes)),
        'all_voted', (select count(*) from jsonb_object_keys(r.votes)) >= 2,
        'winner', v_win);
    end if;
  end if;

  return jsonb_build_object(
    'week', p_week, 'kind', v_kind,
    'list', jsonb_build_object('id', v_list.id, 'title', v_list.title, 'subtitle', v_list.subtitle,
                               'source', v_list.source, 'budget', v_list.budget, 'items', v_items),
    'members', to_jsonb(v_members),
    'my_answer', r.answers -> v_uid::text,
    'partner_answered', exists (select 1 from jsonb_object_keys(coalesce(r.answers, '{}'::jsonb)) k where k <> v_uid::text),
    'revealed', v_both,
    'result', v_result,
    'my_vote', r.votes ->> v_uid::text,
    'partner_voted', exists (select 1 from jsonb_object_keys(coalesce(r.votes, '{}'::jsonb)) k where k <> v_uid::text),
    'finished', r.finished_at is not null);
end $$;
revoke all on function public.weekly_state(uuid, date, uuid) from public, anon, authenticated;

create or replace function public.weekly_game() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  return public.weekly_state(v_couple, public.couple_week(v_couple));
end $$;

-- Answer once; the other partner sees only that you did, until both have.
create or replace function public.weekly_submit_at(v_uid uuid, v_couple uuid, v_week date, p_answer jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_kind text;
  v_list_id text;
  v_list weekly_lists;
  r weekly_runs;
  v_ids text[];
  v_given text[];
  v_cost integer;
begin
  if v_uid is null or v_couple is null or (select status from couples where id = v_couple) <> 'active'
     or not exists (select 1 from couple_members where couple_id = v_couple and user_id = v_uid and left_at is null) then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  v_kind := public.weekly_game_kind(v_couple, v_week);
  if v_kind = 'duel' then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  v_list_id := public.weekly_list_for(v_couple, v_week, v_kind);
  select * into v_list from weekly_lists where id = v_list_id;
  if v_list.id is null then
    raise exception 'no_content' using errcode = 'P0001';
  end if;
  select array_agg(i ->> 'id') into v_ids from jsonb_array_elements(v_list.items) i;

  if v_kind = 'predict' then
    if jsonb_typeof(p_answer -> 'order') is distinct from 'array' then
      raise exception 'invalid_answer' using errcode = '22023';
    end if;
    select array_agg(x) into v_given from jsonb_array_elements_text(p_answer -> 'order') x;
    if cardinality(v_given) <> 10 or (select count(distinct x) from unnest(v_given) x) <> 10
       or not (v_given <@ v_ids) then
      raise exception 'invalid_answer' using errcode = '22023';
    end if;
    p_answer := jsonb_build_object('order', to_jsonb(v_given));
  else
    if jsonb_typeof(p_answer -> 'pick') is distinct from 'array' then
      raise exception 'invalid_answer' using errcode = '22023';
    end if;
    select array_agg(x) into v_given from jsonb_array_elements_text(p_answer -> 'pick') x;
    if cardinality(v_given) <> 5 or (select count(distinct x) from unnest(v_given) x) <> 5
       or not (v_given <@ v_ids) then
      raise exception 'invalid_answer' using errcode = '22023';
    end if;
    select coalesce(sum((i ->> 'value')::int), 0) into v_cost
    from jsonb_array_elements(v_list.items) i where (i ->> 'id') = any (v_given);
    if v_cost > v_list.budget then
      raise exception 'over_budget' using errcode = 'P0001';
    end if;
    p_answer := jsonb_build_object('pick', to_jsonb(v_given));
  end if;

  insert into weekly_runs (couple_id, week, kind, list_id) values (v_couple, v_week, v_kind, v_list_id)
  on conflict (couple_id, week) do nothing;
  select * into r from weekly_runs where couple_id = v_couple and week = v_week for update;
  if r.answers ? v_uid::text then
    -- Sealed: one answer per person.
    return public.weekly_state(v_couple, v_week, v_uid);
  end if;
  update weekly_runs set answers = answers || jsonb_build_object(v_uid::text, p_answer), updated_at = now()
  where couple_id = v_couple and week = v_week
  returning * into r;
  if v_kind = 'predict' and (select count(*) from jsonb_object_keys(r.answers)) >= 2 then
    update weekly_runs set finished_at = now() where couple_id = v_couple and week = v_week;
  end if;
  return public.weekly_state(v_couple, v_week, v_uid);
end $$;

-- Açık Artırma: after both rosters are open, each votes for the better one.
create or replace function public.weekly_vote_at(v_uid uuid, v_couple uuid, v_week date, p_for uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  r weekly_runs;
begin
  if v_uid is null or v_couple is null or (select status from couples where id = v_couple) <> 'active'
     or not exists (select 1 from couple_members where couple_id = v_couple and user_id = v_uid and left_at is null) then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  select * into r from weekly_runs where couple_id = v_couple and week = v_week for update;
  if r.couple_id is null or r.kind <> 'auction' or (select count(*) from jsonb_object_keys(r.answers)) < 2 then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if not (r.answers ? p_for::text) then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if not (r.votes ? v_uid::text) then
    update weekly_runs set votes = votes || jsonb_build_object(v_uid::text, p_for::text), updated_at = now()
    where couple_id = v_couple and week = v_week returning * into r;
    if (select count(*) from jsonb_object_keys(r.votes)) >= 2 then
      update weekly_runs set finished_at = now() where couple_id = v_couple and week = v_week;
    end if;
  end if;
  return public.weekly_state(v_couple, v_week, v_uid);
end $$;

create or replace function public.weekly_game_submit(p_answer jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  return public.weekly_submit_at(auth.uid(), v_couple, public.couple_week(v_couple), p_answer);
end $$;

create or replace function public.weekly_game_vote(p_for uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  return public.weekly_vote_at(auth.uid(), v_couple, public.couple_week(v_couple), p_for);
end $$;

revoke all on function public.weekly_submit_at(uuid, uuid, date, jsonb), public.weekly_vote_at(uuid, uuid, date, uuid)
  from public, anon, authenticated;
revoke all on function public.weekly_game(), public.weekly_game_submit(jsonb), public.weekly_game_vote(uuid)
  from public, anon;
grant execute on function public.weekly_game(), public.weekly_game_submit(jsonb), public.weekly_game_vote(uuid)
  to authenticated;

commit;
