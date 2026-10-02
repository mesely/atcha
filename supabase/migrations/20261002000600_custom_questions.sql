-- Custom questions ("Kendi sorunu sor", premium): one partner writes a
-- question, both answer, the usual mutual reveal applies.
--
--   activities      kind 'custom', created_by = the asker.
--   activity_items  one item. Its prompt is written by the asker and shown
--                   to both partners by design: it is the question, never an
--                   answer, so nothing sealed lives on activity_items.
--
-- Rules (ask_partner):
--   * a linked partner (partner_required) and a premium couple (premium_required);
--   * prompt 3–200 characters after trimming, control characters removed,
--     line breaks folded to spaces, no '<' or '>' (no HTML of any kind);
--   * format text, or choice with 2–4 options, or binary with exactly 2;
--     options 1–60 characters, distinct, same character rules;
--   * at most 10 per couple per couple day (rate_limited), serialized per
--     couple so a burst cannot slip past the count;
--   * idempotent by p_client_id (claim_activity_key);
--   * invalid input of any kind is invalid_request.
-- Returns {activity_id, item_id}.

create or replace function public.custom_questions_per_day() returns integer
language sql immutable as $$ select 10 $$;

-- Trims, removes control characters, folds whitespace runs to one space.
create or replace function public.clean_user_line(p text) returns text
language sql immutable set search_path = pg_catalog as $$
  select btrim(regexp_replace(regexp_replace(coalesce(p, ''), '[\u0000-\u001F\u007F]', ' ', 'g'), '\s+', ' ', 'g'))
$$;

create or replace function public.ask_partner(
  p_prompt text, p_format text default 'text', p_options jsonb default null, p_client_id uuid default null
) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_couple uuid := public.my_couple_id();
  v_activity uuid;
  v_item uuid;
  v_prompt text := public.clean_user_line(p_prompt);
  v_format text := coalesce(p_format, 'text');
  v_options jsonb;
  v_labels text[];
  v_count integer;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  v_activity := public.claim_activity_key(p_client_id, v_couple, 'custom');
  if v_activity is not null then
    return jsonb_build_object('activity_id', v_activity,
      'item_id', (select id from activity_items where activity_id = v_activity and position = 0));
  end if;
  if v_couple is null or (select status from couples where id = v_couple) <> 'active' then
    raise exception 'partner_required' using errcode = 'P0001';
  end if;
  if not public.couple_is_premium(v_couple) then
    raise exception 'premium_required' using errcode = 'P0001';
  end if;

  if char_length(v_prompt) not between 3 and 200 or v_prompt ~ '[<>]' then
    raise exception 'invalid_request' using errcode = '22023';
  end if;
  if v_format = 'text' then
    if p_options is not null and jsonb_typeof(p_options) <> 'null' and p_options <> '[]'::jsonb then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
  elsif v_format in ('choice', 'binary') then
    -- One check at a time: the array functions raise on anything but an array.
    if p_options is null or jsonb_typeof(p_options) <> 'array' then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    if jsonb_array_length(p_options) not between 2 and 4
       or (v_format = 'binary' and jsonb_array_length(p_options) <> 2)
       or exists (select 1 from jsonb_array_elements(p_options) o where jsonb_typeof(o) <> 'string') then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    select array_agg(public.clean_user_line(o) order by n) into v_labels
    from jsonb_array_elements_text(p_options) with ordinality t(o, n);
    if exists (select 1 from unnest(v_labels) l where char_length(l) not between 1 and 60 or l ~ '[<>]')
       or (select count(distinct lower(l)) from unnest(v_labels) l) <> array_length(v_labels, 1) then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    select jsonb_agg(jsonb_build_object('id', chr(96 + n::int), 'label', jsonb_build_object('tr', l, 'en', l)) order by n)
    into v_options
    from unnest(v_labels) with ordinality t(l, n);
  else
    raise exception 'invalid_request' using errcode = '22023';
  end if;

  perform pg_advisory_xact_lock(hashtextextended('ask_partner:' || v_couple::text, 0));
  select count(*) into v_count from activities
  where couple_id = v_couple and kind = 'custom'
    and (created_at at time zone (select timezone from couples where id = v_couple))::date = public.couple_day(v_couple);
  if v_count >= public.custom_questions_per_day() then
    raise exception 'rate_limited' using errcode = 'P0001';
  end if;

  insert into activities (couple_id, kind, client_id, created_by)
  values (v_couple, 'custom', p_client_id, v_uid)
  returning id into v_activity;
  -- The asker's own words, under both locale keys: it reads the same in either.
  insert into activity_items (activity_id, couple_id, position, question_id, pack_id, format, mode,
    allow_prediction, prompt, options, scale_labels, tone, presentation)
  values (v_activity, v_couple, 0, null, null, v_format::answer_format, 'match', false,
    jsonb_build_object('tr', v_prompt, 'en', v_prompt), v_options, null, 'light', null)
  returning id into v_item;

  perform public.notify_partner('question_asked', v_item);
  return jsonb_build_object('activity_id', v_activity, 'item_id', v_item);
end $$;

revoke execute on all functions in schema public from public, anon;
revoke execute on function public.custom_questions_per_day() from authenticated;
grant execute on function public.ask_partner(text, text, jsonb, uuid) to authenticated;
