#!/usr/bin/env python3
"""Builds supabase/migrations/20261015004100_v107_locales.sql from the live
function definitions (fns/*.sql) plus the additive schema changes."""
from pathlib import Path

S = Path(__file__).parent
F = S / 'fns'


def fn(name):
    return (F / f'{name}.sql').read_text().strip()


def patch(src, *pairs):
    for a, b in pairs:
        if a not in src:
            raise SystemExit(f'patch anchor not found:\n{a}')
        src = src.replace(a, b, 1)
    return src


header = r"""-- Atcha HS 1.0.7 — languages and cultural fit at the content-model level.
--
-- Additive only: no content is rewritten or removed.
--  * profiles / device_tokens speak the seven app languages (registry tags:
--    tr, en, es, pt-BR, de, fr, uk).
--  * `locales text[]` on questions, packs, guides, date ideas and duel
--    topics: null means the content works in every culture (it is shown in
--    the reader's language, falling back to English, then Turkish); a list
--    keeps culture-bound content (bayram, kız isteme…) to couples whose
--    languages are all in it.
--  * Shared activities stay one activity: items keep their full language map
--    and each partner reads it in their own language. Selection prefers
--    content written in every language the couple uses.
--  * duel_topics gain `options_i18n` (language → the 64 options, same order),
--    so a pick index means the same option in every language.

alter table public.profiles drop constraint if exists profiles_locale_check;
alter table public.profiles add constraint profiles_locale_check
  check (locale in ('tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk'));
alter table public.device_tokens drop constraint if exists device_tokens_locale_check;
alter table public.device_tokens add constraint device_tokens_locale_check
  check (locale in ('tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk'));

alter table public.questions add column if not exists locales text[];
alter table public.content_packs add column if not exists locales text[];
alter table public.guides add column if not exists locales text[];
alter table public.date_ideas add column if not exists locales text[];
alter table public.duel_topics add column if not exists locales text[];
alter table public.duel_topics add column if not exists options_i18n jsonb;

comment on column public.questions.locales is
  'null: every culture. Otherwise only couples whose languages are all listed (culture-bound content).';

-- The languages a couple reads in (each active member's profile language).
create or replace function public.couple_languages(p_couple uuid) returns text[]
language sql stable security definer set search_path = public as $$
  select coalesce(array_agg(distinct coalesce(p.locale, 'tr') order by coalesce(p.locale, 'tr')), array['tr'])
  from couple_members m join profiles p on p.id = m.user_id
  where m.couple_id = p_couple and m.left_at is null
$$;

-- Content may be shown to a couple reading in p_langs.
create or replace function public.content_fits(p_locales text[], p_langs text[]) returns boolean
language sql immutable as $$
  select p_locales is null or p_locales @> p_langs
$$;

-- The caller's own language (solo rounds, catalogues before pairing).
create or replace function public.my_language() returns text
language sql stable security definer set search_path = public as $$
  select coalesce((select locale from profiles where id = auth.uid()), 'tr')
$$;

revoke all on function public.couple_languages(uuid), public.my_language() from public, anon, authenticated;
"""

parts = [header]

# pick_daily_question: culture filter + content in the couple's languages first.
parts.append(patch(fn('pick_daily_question'),
    ("(select c.status from couples c where c.id = p_couple) as status",
     "(select c.status from couples c where c.id = p_couple) as status,\n           public.couple_languages(p_couple) as langs"),
    ("select q.id, q.pack_id, q.construct, q.daily_rank, coalesce(q.presentation, 'question'::presentation_kind) as kind",
     "select q.id, q.pack_id, q.construct, q.daily_rank, coalesce(q.presentation, 'question'::presentation_kind) as kind,\n           (q.prompt ?& ctx.langs) as has_lang"),
    ("where q.is_active and p.is_active and q.game_type_id is null and q.daily_rank is not null",
     "where q.is_active and p.is_active and q.game_type_id is null and q.daily_rank is not null\n      and public.content_fits(q.locales, ctx.langs) and public.content_fits(p.locales, ctx.langs)"),
    ("where e.daily_rank <= 14 and u.last_used is null",
     "where e.daily_rank <= 14 and u.last_used is null and e.has_lang"),
    ("order by u.last_used is not null,",
     "order by not e.has_lang,\n              u.last_used is not null,"),
))

# ensure_daily_rounds: packs with a full round in the couple's languages first.
parts.append(patch(fn('ensure_daily_rounds'),
    ("  v_flirty boolean := public.couple_allows_flirty(p_couple);\n",
     "  v_flirty boolean := public.couple_allows_flirty(p_couple);\n  v_langs text[] := public.couple_languages(p_couple);\n"),
    ("""      select q.pack_id
      from questions q join content_packs p on p.id = q.pack_id
      where q.game_type_id = g.id and q.is_active and p.is_active""",
     """      select q.pack_id, count(*) filter (where q.prompt ?& v_langs) as lang_n
      from questions q join content_packs p on p.id = q.pack_id
      where q.game_type_id = g.id and q.is_active and p.is_active
        and public.content_fits(q.locales, v_langs) and public.content_fits(p.locales, v_langs)"""),
    ("""    where g.is_active and g.category = v_slot
    order by
""",
     """    where g.is_active and g.category = v_slot
    order by
      (x.lang_n < g.round_size),
"""),
    ("""        select q.id, q.risk, (q.format = 'text') as is_text, u.uses, u.last_used,""",
     """        select q.id, q.risk, (q.format = 'text') as is_text, u.uses, u.last_used,
               not (q.prompt ?& v_langs) as no_lang,"""),
    ("""                                  order by public.season_rank(q.cultural_tags, v_day), (q.format = 'text'),""",
     """                                  order by not (q.prompt ?& v_langs), public.season_rank(q.cultural_tags, v_day), (q.format = 'text'),"""),
    ("""        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
          and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      ) r
      where r.risk is distinct from 'R2' or r.nth = 1
      order by r.season,""",
     """        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
          and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
          and public.content_fits(q.locales, v_langs)
      ) r
      where r.risk is distinct from 'R2' or r.nth = 1
      order by r.no_lang, r.season,"""),
))

# ensure_daily_picks (older daily games): same filter and preference.
parts.append(patch(fn('ensure_daily_picks'),
    ("  v_flirty boolean := public.couple_allows_flirty(p_couple);\n",
     "  v_flirty boolean := public.couple_allows_flirty(p_couple);\n  v_langs text[] := public.couple_languages(p_couple);\n"),
    ("""      where q.is_active and p.is_active and q.game_type_id = v_game.id
        and (not p.is_premium or v_premium)""",
     """      where q.is_active and p.is_active and q.game_type_id = v_game.id
        and public.content_fits(q.locales, v_langs) and public.content_fits(p.locales, v_langs)
        and (not p.is_premium or v_premium)"""),
    ("""    where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
      and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
    order by u.uses,""",
     """    where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack
      and ((q.tone <> 'flirty' and p.tone <> 'flirty') or v_flirty)
      and public.content_fits(q.locales, v_langs)
    order by not (q.prompt ?& v_langs), u.uses,"""),
))

# start_game: the round in the couple's languages first.
parts.append(patch(fn('start_game'),
    ("  v_day date;\n", "  v_day date;\n  v_langs text[];\n"),
    ("  v_day := public.couple_day(v_couple);\n", "  v_day := public.couple_day(v_couple);\n  v_langs := public.couple_languages(v_couple);\n"),
    ("""      select q.id, q.risk, u.uses, u.last_used, x.shuffle,""",
     """      select q.id, q.risk, u.uses, u.last_used, x.shuffle, not (q.prompt ?& v_langs) as no_lang,"""),
    ("""                                order by public.season_rank(q.cultural_tags, v_day), u.uses,""",
     """                                order by not (q.prompt ?& v_langs), public.season_rank(q.cultural_tags, v_day), u.uses,"""),
    ("""        and (p_pack is null or q.pack_id = p_pack)""",
     """        and (p_pack is null or q.pack_id = p_pack)
        and public.content_fits(q.locales, v_langs) and public.content_fits(p.locales, v_langs)"""),
    ("""    order by r.season, r.uses, r.last_used nulls first, r.shuffle""",
     """    order by r.no_lang, r.season, r.uses, r.last_used nulls first, r.shuffle"""),
))

# solo_round: one phone, the signed-in person's language.
parts.append(patch(fn('solo_round'),
    ("  v_game game_types;\n", "  v_game game_types;\n  v_langs text[] := array[public.my_language()];\n"),
    ("        select q.*, row_number() over (order by random()) as n",
     "        select q.*, row_number() over (order by not (q.prompt ?& v_langs), random()) as n"),
    ("          and q.tone <> 'flirty' and p.tone <> 'flirty' and q.risk is distinct from 'R2'",
     "          and q.tone <> 'flirty' and p.tone <> 'flirty' and q.risk is distinct from 'R2'\n          and public.content_fits(q.locales, v_langs) and public.content_fits(p.locales, v_langs)"),
))

# duel_week_topic: culture-bound topics only where they belong. A Turkish
# couple's eligible set is unchanged, so this week's rotation does not move.
parts.append(patch(fn('duel_week_topic'),
    ("    where t.is_active and (t.tone <> 'flirty' or public.couple_allows_flirty(p_couple))",
     "    where t.is_active and (t.tone <> 'flirty' or public.couple_allows_flirty(p_couple))\n      and public.content_fits(t.locales, public.couple_languages(p_couple))"),
))

parts.append(patch(fn('duel_match_json'),
    ("'options', to_jsonb(t.options))", "'options', to_jsonb(t.options), 'options_i18n', t.options_i18n)"),
))

parts.append(patch(fn('guide_catalog'),
    ("  v_flirty boolean;\n", "  v_flirty boolean;\n  v_langs text[];\n"),
    ("  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);\n",
     "  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);\n  v_langs := case when v_couple is null then array[public.my_language()] else public.couple_languages(v_couple) end;\n"),
    ("      where g.is_active and (g.tone <> 'flirty' or v_flirty)",
     "      where g.is_active and (g.tone <> 'flirty' or v_flirty) and public.content_fits(g.locales, v_langs)"),
))

parts.append(patch(fn('guide_of_the_day_raw'),
    ("    and g.id is distinct from p_skip",
     "    and g.id is distinct from p_skip\n    and public.content_fits(g.locales, public.couple_languages(p_couple))\n  order by not (g.title ?& public.couple_languages(p_couple)),"),
    ("  order by md5(", "    md5("),
))

parts.append(patch(fn('pack_catalog'),
    ("  v_flirty boolean;\n", "  v_flirty boolean;\n  v_langs text[];\n"),
    ("  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);\n",
     "  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);\n  v_langs := case when v_couple is null then array[public.my_language()] else public.couple_languages(v_couple) end;\n"),
    ("            where q.pack_id = p.id and q.is_active and g.is_active and (q.tone <> 'flirty' or v_flirty)) as questions,",
     "            where q.pack_id = p.id and q.is_active and g.is_active and (q.tone <> 'flirty' or v_flirty)\n              and public.content_fits(q.locales, v_langs)) as questions,"),
    ("            where gd.pack_id = p.id and gd.is_active and (gd.tone <> 'flirty' or v_flirty)) as guides,",
     "            where gd.pack_id = p.id and gd.is_active and (gd.tone <> 'flirty' or v_flirty)\n              and public.content_fits(gd.locales, v_langs)) as guides,"),
    ("              where q.pack_id = p.id and q.game_type_id = g.id and q.is_active and (q.tone <> 'flirty' or v_flirty)\n",
     "              where q.pack_id = p.id and q.game_type_id = g.id and q.is_active and (q.tone <> 'flirty' or v_flirty)\n                and public.content_fits(q.locales, v_langs)\n"),
    ("      where p.is_active and (p.tone <> 'flirty' or v_flirty) and (x.questions > 0 or x.guides > 0)",
     "      where p.is_active and (p.tone <> 'flirty' or v_flirty) and public.content_fits(p.locales, v_langs)\n        and (x.questions > 0 or x.guides > 0)"),
))

parts.append(patch(fn('play_catalog'),
    ("  v_flirty boolean;\n", "  v_flirty boolean;\n  v_langs text[];\n"),
    ("  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);\n",
     "  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);\n  v_langs := case when v_couple is null then array[public.my_language()] else public.couple_languages(v_couple) end;\n"),
    ("            where q.pack_id = p.id and q.game_type_id = g.id and q.is_active\n",
     "            where q.pack_id = p.id and q.game_type_id = g.id and q.is_active\n              and public.content_fits(q.locales, v_langs)\n"),
    ("          where p.is_active and (p.tone <> 'flirty' or v_flirty)\n",
     "          where p.is_active and (p.tone <> 'flirty' or v_flirty) and public.content_fits(p.locales, v_langs)\n"),
    ("'available', (select count(*) from date_ideas d where d.is_active and (not d.is_premium or v_premium)),",
     "'available', (select count(*) from date_ideas d where d.is_active and (not d.is_premium or v_premium)\n                     and public.content_fits(d.locales, v_langs)),"),
    ("'locked', (select count(*) from date_ideas d where d.is_active and d.is_premium and not v_premium)",
     "'locked', (select count(*) from date_ideas d where d.is_active and d.is_premium and not v_premium\n                  and public.content_fits(d.locales, v_langs))"),
))

out = '\n\n'.join(p if p.rstrip().endswith(';') else p.rstrip() + ';' for p in parts) + '\n'
Path('supabase/migrations/20261015004100_v107_locales.sql').write_text(out)
print('written', len(out))
