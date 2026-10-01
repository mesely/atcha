-- Content catalog: data-driven game engine.
--
--   game_types   — interaction families (Would You Rather, Hangimiz Daha...).
--                   `mode` decides how two answers are compared:
--                     match   : both answer about themselves; reveal shows
--                               whether you chose the same thing.
--                     predict : each answers about themselves AND predicts the
--                               partner's answer.
--                     who     : each picks "me" / "partner" ("Hangimiz daha...").
--   content_packs — topics (Eğlenceli, Derin, Para...). Premium is per pack.
--   questions     — belong to a pack and a game type (or the daily pool).
--
-- New games, packs and questions are rows, not code. Localized text is stored
-- as {"tr": "...", "en": "..."} maps so new locales need no schema change.

create type public.answer_format as enum ('text', 'choice', 'binary', 'scale', 'who');
create type public.compare_mode as enum ('match', 'predict', 'who');
create type public.tone as enum ('light', 'deep', 'flirty');

create table public.game_types (
  id text primary key check (id ~ '^[a-z0-9_]{2,40}$'),
  title jsonb not null,
  subtitle jsonb not null,
  mode public.compare_mode not null,
  round_size smallint not null default 5 check (round_size between 1 and 20),
  sort_order smallint not null default 0,
  is_active boolean not null default true
);

create table public.content_packs (
  id text primary key check (id ~ '^[a-z0-9_]{2,40}$'),
  title jsonb not null,
  description jsonb not null,
  tone public.tone not null default 'light',
  is_premium boolean not null default false,
  sort_order smallint not null default 0,
  is_active boolean not null default true
);

create table public.questions (
  id text primary key check (id ~ '^[a-z0-9_]{2,60}$'),
  pack_id text not null references public.content_packs (id),
  -- null = daily pool only
  game_type_id text references public.game_types (id),
  format public.answer_format not null,
  prompt jsonb not null,
  -- [{ "id": "a", "label": {"tr": "...", "en": "..."} }, ...]
  options jsonb,
  -- For scale: {"min": {"tr": ...}, "max": {"tr": ...}}
  scale_labels jsonb,
  tone public.tone not null default 'light',
  daily_rank integer,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  check (
    (format in ('choice', 'binary') and jsonb_typeof(options) = 'array'
      and jsonb_array_length(options) between 2 and 6
      and (format <> 'binary' or jsonb_array_length(options) = 2))
    or (format not in ('choice', 'binary') and options is null)
  ),
  check (prompt ? 'tr')
);

create index questions_pack_game on public.questions (pack_id, game_type_id) where is_active;
create index questions_daily on public.questions (daily_rank) where is_active and game_type_id is null;

create table public.date_ideas (
  id text primary key check (id ~ '^[a-z0-9_]{2,60}$'),
  title jsonb not null,
  body jsonb not null,
  -- Filter facets, e.g. {evde, ucretsiz, kisa, romantik}
  tags text[] not null default '{}',
  budget smallint not null default 0 check (budget between 0 and 2),
  is_premium boolean not null default false,
  sort_order smallint not null default 0,
  is_active boolean not null default true
);

create index date_ideas_tags on public.date_ideas using gin (tags);

-- Premium check bound to the caller's own couple (safe for policies).
create or replace function public.my_couple_is_premium() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(public.couple_is_premium(public.my_couple_id()), false)
$$;
revoke execute on function public.couple_is_premium(uuid) from authenticated;

-- Both partners must opt in before flirty content is ever served.
create or replace function public.couple_allows_flirty(p_couple uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select count(*) = 2 and bool_and(p.allow_flirty)
  from couple_members m join profiles p on p.id = m.user_id
  where m.couple_id = p_couple and m.left_at is null
$$;
revoke execute on function public.couple_allows_flirty(uuid) from public, anon, authenticated;

alter table public.game_types enable row level security;
alter table public.content_packs enable row level security;
alter table public.questions enable row level security;
alter table public.date_ideas enable row level security;

-- Catalog metadata is public to signed-in users (needed to render locked rows).
create policy game_types_read on public.game_types for select to authenticated using (is_active);
create policy packs_read on public.content_packs for select to authenticated using (is_active);
-- Premium question bodies are only readable by premium couples.
create policy questions_read on public.questions for select to authenticated
  using (
    is_active and (
      not exists (select 1 from public.content_packs p where p.id = pack_id and p.is_premium)
      or public.my_couple_is_premium()
    )
  );
create policy date_ideas_read on public.date_ideas for select to authenticated
  using (is_active and (not is_premium or public.my_couple_is_premium()));

revoke all on public.game_types, public.content_packs, public.questions, public.date_ideas from anon;
revoke insert, update, delete on public.game_types, public.content_packs, public.questions, public.date_ideas from authenticated;
