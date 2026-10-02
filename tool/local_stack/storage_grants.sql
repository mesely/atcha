-- After the real Storage API has migrated the storage schema: the grants
-- hosted Supabase gives the API roles (its migrations skip them when it does
-- not install roles itself). Row access stays with the RLS policies on
-- storage.objects / storage.buckets.
grant usage on schema storage to anon, authenticated, service_role;
grant all on all tables in schema storage to anon, authenticated, service_role;
grant all on all sequences in schema storage to anon, authenticated, service_role;
grant execute on all functions in schema storage to anon, authenticated, service_role;
alter default privileges in schema storage grant all on tables to anon, authenticated, service_role;
