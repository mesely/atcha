-- Guides ("Rehberler"): short editorial activities a couple does together.
-- Structured conversations, appreciation, communication, trust, repair and
-- small rituals. Distinct from games: no scoring, a few calm steps.
--
--   guides            catalog. `steps` is the body: an array of 3–7 steps,
--                       read      {title?, body}            short text
--                       together  {title?, body, timer_seconds?}
--                                                          do or say this together; nothing stored
--                       answer    {title?, prompt, format, options?, scale_labels?}
--                                                          a private answer, revealed when both answered
--                     (1–4 answer steps; every text carries tr and en).
--                     `intro` is the public teaser shown on the card, like a
--                     pack description. The steps are the body.
--   activities        kind 'guide', guide_id, guide_steps (a snapshot of the
--                     steps at start, so history stays readable when content
--                     changes or premium lapses, exactly like activity_items
--                     snapshot questions). Editorial text only.
--   activity_items    one per answer step, position = the step's index. The
--                     existing answer / reveal / reaction engine and its RLS
--                     apply unchanged.
--
-- Premium bodies: the guides_read policy returns a premium guide only to a
-- premium couple (the questions_read rule), and a flirty one only when both
-- partners opted in (O-11). guide_catalog() and pack_catalog() hand out
-- metadata and counts only; get_guide() and start_guide() refuse with
-- premium_required / tone_not_enabled.

create or replace function public.guide_steps_valid(p jsonb) returns boolean
language plpgsql immutable set search_path = public as $$
declare
  s jsonb;
  v_answers integer := 0;
  v_format text;
  v_ok boolean;
begin
  if p is null or jsonb_typeof(p) <> 'array' then
    return false;
  end if;
  if jsonb_array_length(p) not between 3 and 7 then
    return false;
  end if;
  for s in select value from jsonb_array_elements(p) loop
    if jsonb_typeof(s) <> 'object' then
      return false;
    end if;
    if s ? 'title' and not coalesce(jsonb_typeof(s -> 'title') = 'object' and s -> 'title' ? 'tr' and s -> 'title' ? 'en', false) then
      return false;
    end if;
    case coalesce(s ->> 'kind', '')
      when 'read', 'together' then
        if not coalesce(jsonb_typeof(s -> 'body') = 'object' and s -> 'body' ? 'tr' and s -> 'body' ? 'en', false) then
          return false;
        end if;
        if s ? 'timer_seconds' and not coalesce(
             jsonb_typeof(s -> 'timer_seconds') = 'number' and (s ->> 'timer_seconds')::numeric between 10 and 900, false) then
          return false;
        end if;
      when 'answer' then
        v_answers := v_answers + 1;
        if not coalesce(jsonb_typeof(s -> 'prompt') = 'object' and s -> 'prompt' ? 'tr' and s -> 'prompt' ? 'en', false) then
          return false;
        end if;
        v_format := coalesce(s ->> 'format', '');
        if v_format = 'text' then
          v_ok := coalesce(jsonb_typeof(s -> 'options'), 'null') = 'null';
        elsif v_format in ('choice', 'binary') then
          -- Nested on purpose: SQL does not promise left-to-right AND, and
          -- the array functions raise on anything but an array.
          v_ok := coalesce(jsonb_typeof(s -> 'options'), '') = 'array';
          if v_ok then
            v_ok := jsonb_array_length(s -> 'options') between 2 and 6
              and (v_format <> 'binary' or jsonb_array_length(s -> 'options') = 2);
          end if;
          if v_ok then
            v_ok := not exists (
              select 1 from jsonb_array_elements(s -> 'options') o
              where not coalesce(jsonb_typeof(o) = 'object' and jsonb_typeof(o -> 'id') = 'string'
                                 and jsonb_typeof(o -> 'label') = 'object' and o -> 'label' ? 'tr' and o -> 'label' ? 'en', false));
          end if;
        elsif v_format = 'scale' then
          v_ok := coalesce(s -> 'scale_labels' -> 'min' ? 'tr' and s -> 'scale_labels' -> 'max' ? 'tr', false);
        else
          v_ok := false;
        end if;
        if not v_ok then
          return false;
        end if;
      else
        return false;
    end case;
  end loop;
  return v_answers between 1 and 4;
end $$;

create table public.guides (
  id text primary key check (id ~ '^[a-z0-9_]{2,60}$'),
  pack_id text references public.content_packs (id),
  category public.guide_category not null,
  title jsonb not null,
  subtitle jsonb not null,
  intro jsonb not null,
  minutes smallint not null check (minutes between 3 and 30),
  tone public.tone not null default 'light',
  is_premium boolean not null default false,
  art text not null check (public.is_art_key(art)),
  steps jsonb not null check (public.guide_steps_valid(steps)),
  sort_order smallint not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  check (title ? 'tr' and title ? 'en' and subtitle ? 'tr' and intro ? 'tr')
);
create index guides_pack on public.guides (pack_id) where is_active;

-- Mutual flirty consent of the caller's own couple, for policies (the
-- couple_allows_flirty(uuid) form is service-only). Tells the caller only
-- what get_session_state.flirty_enabled already says.
create or replace function public.my_couple_allows_flirty() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(public.couple_allows_flirty(public.my_couple_id()), false)
$$;

alter table public.guides enable row level security;
create policy guides_read on public.guides for select to authenticated
  using (
    is_active
    and (not is_premium or public.my_couple_is_premium())
    and (tone <> 'flirty' or public.my_couple_allows_flirty())
  );
revoke all on public.guides from anon;
revoke insert, update, delete, truncate, trigger, references on public.guides from authenticated;

alter table public.activities add column guide_id text references public.guides (id);
alter table public.activities add column guide_steps jsonb;
alter table public.activities add constraint activities_guide_check check ((kind = 'guide') = (guide_id is not null));
create index activities_couple_guide on public.activities (couple_id, guide_id) where guide_id is not null;

create or replace function public.guide_starts_per_day() returns integer
language sql immutable as $$ select 20 $$;

-- Steps with their index, as the client sees them.
create or replace function public.guide_steps_out(p_steps jsonb) returns jsonb
language sql immutable set search_path = public as $$
  select coalesce(jsonb_agg(s || jsonb_build_object('position', o - 1) order by o), '[]'::jsonb)
  from jsonb_array_elements(coalesce(p_steps, '[]'::jsonb)) with ordinality t(s, o)
$$;

-- ─────────────────────────────────────────────────────────────────────────────
-- Catalog: metadata and counts only. Flirty guides are left out entirely
-- until both partners opted in (a locked row would itself be a hint).
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.guide_catalog() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_premium boolean;
  v_flirty boolean;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_premium := coalesce(public.couple_is_premium(v_couple), false);
  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);
  return jsonb_build_object(
    'is_premium', v_premium,
    'guides', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id', g.id, 'pack_id', g.pack_id, 'category', g.category, 'title', g.title, 'subtitle', g.subtitle,
        'intro', g.intro, 'minutes', g.minutes, 'tone', g.tone, 'is_premium', g.is_premium,
        'locked', g.is_premium and not v_premium, 'art', g.art,
        'step_count', jsonb_array_length(g.steps),
        'answer_count', (select count(*) from jsonb_array_elements(g.steps) s where s ->> 'kind' = 'answer'),
        'active_session', (
          select a.id from activities a
          where a.couple_id = v_couple and a.guide_id = g.id and a.completed_at is null
          order by a.created_at desc limit 1),
        'completed_count', (
          select count(*) from activities a
          where a.couple_id = v_couple and a.guide_id = g.id and a.completed_at is not null)
      ) order by g.sort_order, g.id), '[]'::jsonb)
      from guides g
      where g.is_active and (g.tone <> 'flirty' or v_flirty)
    )
  );
end $$;

-- One guide with its steps, for a couple allowed to open it.
create or replace function public.get_guide(p_guide text) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_couple uuid := public.my_couple_id();
  v_g guides;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  select * into v_g from guides where id = p_guide and is_active;
  if v_g.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_g.tone = 'flirty' and not (v_couple is not null and public.couple_allows_flirty(v_couple)) then
    raise exception 'tone_not_enabled' using errcode = 'P0001';
  end if;
  if v_g.is_premium and not coalesce(public.couple_is_premium(v_couple), false) then
    raise exception 'premium_required' using errcode = 'P0001';
  end if;
  return jsonb_build_object(
    'id', v_g.id, 'pack_id', v_g.pack_id, 'category', v_g.category, 'title', v_g.title,
    'subtitle', v_g.subtitle, 'intro', v_g.intro, 'minutes', v_g.minutes, 'tone', v_g.tone,
    'is_premium', v_g.is_premium, 'art', v_g.art, 'steps', public.guide_steps_out(v_g.steps));
end $$;

-- Starts a guide for the caller's couple and returns the activity id.
-- Idempotent by p_client_id (claim_activity_key).
create or replace function public.start_guide(p_guide text, p_client_id uuid default null) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_g guides;
  v_activity uuid;
  v_step record;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_activity := public.claim_activity_key(p_client_id, v_couple, 'guide');
  if v_activity is not null then
    return v_activity;
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  select * into v_g from guides where id = p_guide and is_active;
  if v_g.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_g.tone = 'flirty' and not public.couple_allows_flirty(v_couple) then
    raise exception 'tone_not_enabled' using errcode = 'P0001';
  end if;
  if v_g.is_premium and not public.couple_is_premium(v_couple) then
    raise exception 'premium_required' using errcode = 'P0001';
  end if;
  if (
    select count(*) from activities
    where couple_id = v_couple and kind = 'guide'
      and (created_at at time zone (select timezone from couples where id = v_couple))::date = public.couple_day(v_couple)
  ) >= public.guide_starts_per_day() then
    raise exception 'rate_limited' using errcode = 'P0001';
  end if;

  insert into activities (couple_id, kind, guide_id, pack_id, client_id, created_by, guide_steps)
  values (v_couple, 'guide', v_g.id, v_g.pack_id, p_client_id, v_uid, public.guide_steps_out(v_g.steps))
  returning id into v_activity;

  for v_step in
    select s, (o - 1)::int as position
    from jsonb_array_elements(v_g.steps) with ordinality t(s, o)
    where s ->> 'kind' = 'answer'
    order by o
  loop
    insert into activity_items (activity_id, couple_id, position, question_id, pack_id, format, mode,
      allow_prediction, prompt, options, scale_labels, tone, presentation)
    values (v_activity, v_couple, v_step.position, null, v_g.pack_id, (v_step.s ->> 'format')::answer_format,
      'match', false, v_step.s -> 'prompt', nullif(v_step.s -> 'options', 'null'::jsonb),
      nullif(v_step.s -> 'scale_labels', 'null'::jsonb), v_g.tone, null);
  end loop;

  perform public.notify_partner(
    'guide_started', (select id from activity_items where activity_id = v_activity order by position limit 1));
  return v_activity;
end $$;

revoke execute on all functions in schema public from public, anon;
revoke execute on function public.guide_starts_per_day() from authenticated;
grant execute on function public.my_couple_allows_flirty() to authenticated;
grant execute on function public.guide_catalog() to authenticated;
grant execute on function public.get_guide(text) to authenticated;
grant execute on function public.start_guide(text, uuid) to authenticated;
