-- Productization pass: types used by the migrations that follow.
--
-- Enum values live in their own migration on purpose: a value added with
-- ALTER TYPE … ADD VALUE cannot be used inside the transaction that added
-- it, and hosted migration runners wrap each file in one.
--
--   activity_kind      + 'guide'  (a guided activity, "Rehberler")
--                      + 'custom' (a one-off question one partner asks, premium)
--   reaction_kind      + 'laugh'  (a funny answer deserves more than a heart)
--   presentation_kind  how a daily item is framed on Today
--   guide_category     editorial grouping of guides
--   is_art_key()       the art vocabulary shared with the client's image map

alter type public.activity_kind add value if not exists 'guide';
alter type public.activity_kind add value if not exists 'custom';
alter type public.reaction_kind add value if not exists 'laugh';

-- question          an open question (the classic daily card)
-- prediction        answer for yourself, then guess your partner
-- would_you_rather  two options, one pick (binary)
-- check_in          how are you, on a 1–5 scale with labels
-- memory_prompt     a short memory you write down
-- tiny_challenge    do this together today; the answer is a short reflection
-- conversation      a slower question meant to be talked through
create type public.presentation_kind as enum (
  'question', 'prediction', 'would_you_rather', 'check_in', 'memory_prompt', 'tiny_challenge', 'conversation');

create type public.guide_category as enum (
  'conversation', 'appreciation', 'communication', 'trust', 'repair', 'ritual');

-- Keys the client maps to illustrations. Shared by date ideas, packs and
-- guides; a key outside this list is a typo, so constraints refuse it.
create or replace function public.is_art_key(p text) returns boolean
language sql immutable set search_path = pg_catalog as $$
  select coalesce(p = any (array[
    'coffee', 'tea', 'breakfast', 'cooking', 'pizza', 'dessert', 'wine', 'picnic', 'sunset', 'stars', 'moon',
    'beach', 'mountain', 'forest', 'bike', 'walk', 'train', 'car', 'map', 'museum', 'theatre', 'film', 'music',
    'dance', 'book', 'letter', 'camera', 'plant', 'candle', 'boardgame', 'puzzle', 'sport', 'bath', 'videocall',
    'gift', 'balloon', 'sparkles', 'home', 'tent', 'flower', 'palette', 'market']), false)
$$;

revoke execute on all functions in schema public from public, anon;
