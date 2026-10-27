-- Atcha HS 1.1 — measurement for "Konuşalım mı?": the app reports that a
-- conversation intention was saved (the name only; never the topic text).
--
-- The CHECK is extended from its own current definition, so every name other
-- migrations have added stays allowed.
begin;

do $$
declare
  v_def text;
begin
  select pg_get_constraintdef(c.oid) into v_def
  from pg_constraint c
  where c.conname = 'analytics_events_name_check' and c.conrelid = 'public.analytics_events'::regclass;
  if v_def is null then
    raise exception 'analytics_events_name_check not found';
  end if;
  if position('''talk_topic_created''' in v_def) = 0 then
    if position('''talk_topic_marked''::text' in v_def) = 0 then
      raise exception 'analytics_events_name_check has no talk_topic_marked to extend';
    end if;
    alter table public.analytics_events drop constraint analytics_events_name_check;
    execute 'alter table public.analytics_events add constraint analytics_events_name_check '
      || replace(v_def, '''talk_topic_marked''::text', '''talk_topic_marked''::text, ''talk_topic_created''::text');
  end if;
end $$;

commit;
