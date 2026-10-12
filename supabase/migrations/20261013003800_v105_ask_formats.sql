-- 1.0.5 (23): "Kendi sorunu sor" can also be a Kaç Kalp? statement (hearts
-- 0–5) or a Sırala list (3–6 items to rank). Same answer formats, engines
-- and reveal as the games; the rest of ask_partner is unchanged.
create or replace function public.ask_partner(p_prompt text, p_format text DEFAULT 'text'::text, p_options jsonb DEFAULT NULL::jsonb, p_client_id uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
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
  v_labels_scale jsonb;
  v_answer_format text;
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
  if v_format in ('text', 'hearts') then
    if p_options is not null and jsonb_typeof(p_options) <> 'null' and p_options <> '[]'::jsonb then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
  elsif v_format in ('choice', 'binary', 'rank') then
    -- One check at a time: the array functions raise on anything but an array.
    if p_options is null or jsonb_typeof(p_options) <> 'array' then
      raise exception 'invalid_request' using errcode = '22023';
    end if;
    if jsonb_array_length(p_options) not between 2 and 6
       or (v_format in ('choice', 'binary') and jsonb_array_length(p_options) > 4)
       or (v_format = 'binary' and jsonb_array_length(p_options) <> 2)
       or (v_format = 'rank' and jsonb_array_length(p_options) < 3)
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
  -- Kaç Kalp? is the hearts scale (0–5) the game uses; Sırala is the
  -- ranking format. Same engines, the couple's own words.
  v_answer_format := case when v_format = 'hearts' then 'scale' else v_format end;
  if v_format = 'hearts' then
    v_labels_scale := jsonb_build_object('kind', 'hearts',
      'min', jsonb_build_object('tr', 'Hiç katılmıyorum', 'en', 'Not at all'),
      'max', jsonb_build_object('tr', 'Tamamen katılıyorum', 'en', 'Completely'));
  end if;
  insert into activity_items (activity_id, couple_id, position, question_id, pack_id, format, mode,
    allow_prediction, prompt, options, scale_labels, tone, presentation)
  values (v_activity, v_couple, 0, null, null, v_answer_format::answer_format, 'match', false,
    jsonb_build_object('tr', v_prompt, 'en', v_prompt), v_options, v_labels_scale, 'light', null)
  returning id into v_item;

  perform public.notify_partner('question_asked', v_item);
  return jsonb_build_object('activity_id', v_activity, 'item_id', v_item);
end $function$;
