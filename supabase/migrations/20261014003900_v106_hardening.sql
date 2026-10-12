-- Atcha HS 1.0.6
--  1. Kaç Kalp? is 1–5 hearts: a new answer of 0 is refused (old zeros stay).
--  2. Haftanın Düellosu: your partner's side for the open round shows as soon
--     as they pick (their photo on it), not only once both picked. The round
--     still moves only when both pick the same side.

create or replace function public.normalize_answer(p_format answer_format, p_options jsonb, p_value jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
declare
  v_text text;
  v_num numeric;
  v_ids text[];
begin
  if p_value is null or jsonb_typeof(p_value) <> 'object' then
    raise exception 'invalid_answer' using errcode = '22023';
  end if;
  case p_format
    when 'text' then
      if coalesce(jsonb_typeof(p_value -> 'text'), '') <> 'string' then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      v_text := btrim(regexp_replace(p_value ->> 'text', '[\u0000-\u0008\u000B\u000C\u000E-\u001F]', '', 'g'));
      if coalesce(char_length(v_text), 0) < 1 or char_length(v_text) > 1000 then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('text', v_text);
    when 'choice', 'binary' then
      if coalesce(jsonb_typeof(p_value -> 'choice'), '') <> 'string' or not exists (
        select 1 from jsonb_array_elements(p_options) o where o ->> 'id' = p_value ->> 'choice'
      ) then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('choice', p_value ->> 'choice');
    when 'scale' then
      if coalesce(jsonb_typeof(p_value -> 'scale'), '') <> 'number' then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      v_num := (p_value ->> 'scale')::numeric;
      -- 1–5 for every scale. Kaç Kalp? no longer has "Hiç" (0) since 1.0.6;
      -- zeros answered before stay as they are (this only checks new answers).
      if v_num < 1 or v_num > 5 or v_num <> trunc(v_num) then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('scale', v_num::int);
    when 'who' then
      if coalesce(p_value ->> 'who', '') not in ('me', 'partner') then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('who', p_value ->> 'who');
    when 'rank' then
      -- Every option exactly once, in the person's order.
      if coalesce(jsonb_typeof(p_value -> 'rank'), '') <> 'array' then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      select array_agg(e order by n) into v_ids
      from jsonb_array_elements_text(p_value -> 'rank') with ordinality r(e, n);
      if coalesce(cardinality(v_ids), 0) <> jsonb_array_length(p_options)
         or (select count(distinct e) from unnest(v_ids) e) <> cardinality(v_ids)
         or exists (select 1 from unnest(v_ids) e
                    where not exists (select 1 from jsonb_array_elements(p_options) o where o ->> 'id' = e)) then
        raise exception 'invalid_answer' using errcode = '22023';
      end if;
      return jsonb_build_object('rank', to_jsonb(v_ids));
  end case;
end $function$;

create or replace function public.duel_match_json(p_match public.duel_matches) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'week', p_match.week,
    'topic', (select jsonb_build_object('id', t.id, 'title', t.title, 'tone', t.tone, 'options', to_jsonb(t.options))
              from duel_topics t where t.id = p_match.topic_id),
    'state', p_match.state,
    'joined_me', auth.uid() = any(p_match.joined),
    'joined_partner', exists (select 1 from unnest(p_match.joined) j where j <> auth.uid()),
    'my_pick', p_match.picks ->> auth.uid()::text,
    'partner_picked', exists (select 1 from jsonb_object_keys(p_match.picks) k where k <> auth.uid()::text),
    'partner_pick', (select p_match.picks ->> k from jsonb_object_keys(p_match.picks) k
                     where k <> auth.uid()::text limit 1),
    'conflict', p_match.conflict,
    'finished', p_match.finished_at is not null)
$$;
revoke all on function public.duel_match_json(public.duel_matches) from public, anon, authenticated;
