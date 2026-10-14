// Shared PGlite harness (every migration, stand-ins for Supabase schemas).
// ATCHA_MAX_MIGRATION=<14-digit version> stops after that migration.
import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
const base = process.env.ATCHA_PGLITE ?? '@electric-sql/pglite';
const { PGlite } = await import(base.startsWith('@') ? base : path.join(base, 'dist/index.js'));
const { pg_trgm } = await import(base.startsWith('@') ? `${base}/contrib/pg_trgm` : path.join(base, 'dist/contrib/pg_trgm.js'));
export const repo = path.resolve(new URL('../..', import.meta.url).pathname);
// pg_trgm loads only with a data directory (not in memory).
const dataDir = await fs.mkdtemp(path.join(os.tmpdir(), 'atcha-v105-'));
export const db = new PGlite(dataDir, { extensions: { pg_trgm } });

await db.exec(`
create role anon; create role authenticated; create role service_role; create role authenticator;
create schema auth; create schema storage; create schema extensions; create schema cron; create schema net; create schema vault;
create table auth.users (id uuid primary key, email text, raw_user_meta_data jsonb default '{}', created_at timestamptz default now(),
  deleted_at timestamptz, is_anonymous boolean default false, last_sign_in_at timestamptz, email_confirmed_at timestamptz,
  phone text, raw_app_meta_data jsonb default '{}');
create function auth.uid() returns uuid language sql stable as $$select nullif(current_setting('request.jwt.claim.sub',true),'')::uuid$$;
create function auth.role() returns text language sql stable as $$select 'authenticated'::text$$;
create function auth.jwt() returns jsonb language sql stable as $$select '{}'::jsonb$$;
create table storage.buckets (id text primary key, name text, public boolean default false, file_size_limit bigint, allowed_mime_types text[]);
create table storage.objects (id uuid primary key default gen_random_uuid(), bucket_id text, name text, owner uuid, created_at timestamptz default now(), metadata jsonb);
alter table storage.objects enable row level security;
create function storage.foldername(name text) returns text[] language sql immutable as $$select string_to_array(name,'/')$$;
create function storage.filename(name text) returns text language sql immutable as $$select (string_to_array(name,'/'))[array_length(string_to_array(name,'/'),1)]$$;
create table cron.job (jobid bigserial primary key, jobname text, schedule text, command text);
create function cron.schedule(n text, s text, c text) returns bigint language sql as $$insert into cron.job(jobname,schedule,command) values(n,s,c) returning jobid$$;
create function cron.unschedule(n text) returns boolean language sql as $$delete from cron.job where jobname=n returning true$$;
create function net.http_post(url text, body jsonb default '{}', params jsonb default '{}', headers jsonb default '{}', timeout_milliseconds int default 1000) returns bigint language sql as $$select 1::bigint$$;
create table vault.secrets (id uuid primary key default gen_random_uuid(), name text unique, secret text);
create view vault.decrypted_secrets as select id, name, secret as decrypted_secret from vault.secrets;
create function vault.create_secret(s text, n text, d text default null) returns uuid language sql as $$insert into vault.secrets(name,secret) values(n,s) returning id$$;
create function extensions.gen_random_bytes(n int) returns bytea language sql volatile as $$select decode(substr(md5(random()::text)||md5(random()::text)||md5(random()::text)||md5(random()::text),1,n*2),'hex')$$;
create publication supabase_realtime;`);

const dir = path.join(repo, 'supabase/migrations');
let seeded = false;
const upTo = process.env.ATCHA_MAX_MIGRATION ?? '99999999999999';
for (const f of (await fs.readdir(dir)).filter((f) => f.endsWith('.sql') && f.slice(0, 14) <= upTo).sort()) {
  if (!seeded && f >= '20261012003100') {
    await db.exec(await fs.readFile(path.join(repo, 'supabase/seed.sql'), 'utf8'));
    seeded = true;
  }
  const sql = (await fs.readFile(path.join(dir, f), 'utf8'))
    .replace(/create extension if not exists (pgcrypto|pg_net|pg_cron)( with schema extensions)?;/g, '');
  await db.exec(sql);
}

