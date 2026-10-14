#!/usr/bin/env python3
"""Builds supabase/migrations/20261018004900_v108_no_repeat.sql from the 1.0.7
function bodies: every selector reads one shared history (couple + each
member's earlier couples) and prefers unseen questions before reusing."""
import re, pathlib
root = pathlib.Path(__file__).resolve().parents[2]
src = (root / 'supabase/migrations/20261015004100_v107_locales.sql').read_text()

def fn(name):
    m = re.search(r'CREATE OR REPLACE FUNCTION public\.%s\(.*?\n\$function\$;\n|CREATE OR REPLACE FUNCTION public\.%s\(.*?\nend \$function\$;\n' % (name, name), src, re.S)
    # take from header to the first closing $function$ delimiter
    start = src.index('CREATE OR REPLACE FUNCTION public.%s(' % name)
    end = src.index('$function$;', src.index('AS $function$', start)) + len('$function$;')
    return src[start:end]

def sub1(text, old, new):
    assert text.count(old) == 1, (old, text.count(old))
    return text.replace(old, new)

head = '''-- Atcha HS 1.0.8: the same question does not come back to the same people
-- until the pool is used up (daily, quizzes, games, Keşfet, Kaç Kalp, Sırala,
-- duel topics). Root cause on production: small packs (the flirty one is 10-15
-- questions) were picked again and again for a round while their questions
-- were already seen, and history stopped at the couple, so a person who joined
-- a new couple started over. Content ids and old answers are untouched.
begin;

-- One history: this couple's items, plus what each current member answered in
-- earlier couples. Newest use per question; internal only.
create or replace function public.seen_questions(p_couple uuid)
returns table (question_id text, uses integer, last_used timestamptz)
language sql stable security definer set search_path to 'public' as $$
  select s.question_id, sum(s.uses)::integer, max(s.last_used)
  from (
    select i.question_id, count(*) as uses, max(i.created_at) as last_used
    from activity_items i where i.couple_id = p_couple group by i.question_id
    union all
    select i.question_id, count(*), max(a.created_at)
    from couple_members m
    join answers a on a.user_id = m.user_id
    join activity_items i on i.id = a.item_id
    where m.couple_id = p_couple and m.left_at is null and i.couple_id <> p_couple
    group by i.question_id
  ) s
  group by s.question_id
$$;
revoke all on function public.seen_questions(uuid) from public, anon, authenticated;

'''

# --- pick_daily_question
d = fn('pick_daily_question')
d = sub1(d, '''  ), usage as (
    select i.question_id, max(i.created_at) as last_used
    from activity_items i join activities a on a.id = i.activity_id
    where a.couple_id = p_couple and a.kind = 'daily'
    group by i.question_id
  ), exposure as (''', '''  ), usage as (
    select s.question_id, s.last_used from public.seen_questions(p_couple) s
  ), exposure as (''')

# --- ensure_daily_rounds
r = fn('ensure_daily_rounds')
r = sub1(r, '''      select q.pack_id, count(*) filter (where q.prompt ?& v_langs) as lang_n
      from questions q join content_packs p on p.id = q.pack_id
''', '''      select q.pack_id, count(*) filter (where q.prompt ?& v_langs) as lang_n,
             count(*) filter (where sq.question_id is null and q.risk is distinct from 'R2') as fresh_n
      from questions q join content_packs p on p.id = q.pack_id
      left join public.seen_questions(p_couple) sq on sq.question_id = q.id
''')
r = sub1(r, '''    order by
      (x.lang_n < g.round_size),
      (case when v_slot''', '''    order by
      (x.lang_n < g.round_size),
      -- A pack that cannot fill a round with unseen questions waits for the others.
      (x.fresh_n < g.round_size),
      (case when v_slot''')
r = sub1(r, '''      (select max(a.created_at) from activities a
        where a.couple_id = p_couple and a.game_type_id = g.id and a.pack_id = x.pack_id) nulls first,''',
 '''      (select max(a.created_at) from activities a
        where a.couple_id = p_couple and a.game_type_id = g.id and a.pack_id = x.pack_id) nulls first,''')
r = sub1(r, '''      order by r.no_lang, r.season, r.is_text, r.uses, r.last_used nulls first, r.shuffle''', '''      order by r.no_lang, (r.uses > 0), r.season, r.is_text, r.uses, r.last_used nulls first, r.shuffle''')
r = sub1(r, '''order by not (q.prompt ?& v_langs), public.season_rank(q.cultural_tags, v_day), (q.format = 'text'),
                                           u.uses, u.last_used nulls first,''', '''order by not (q.prompt ?& v_langs), coalesce(u.uses, 0) > 0, public.season_rank(q.cultural_tags, v_day), (q.format = 'text'),
                                           coalesce(u.uses, 0), u.last_used nulls first,''')
r = sub1(r, '''        select q.id, q.risk, (q.format = 'text') as is_text, u.uses, u.last_used,''',
 '''        select q.id, q.risk, (q.format = 'text') as is_text, coalesce(u.uses, 0) as uses, u.last_used,''')
r = sub1(r, '''        left join lateral (
          select count(*) as uses, max(i.created_at) as last_used
          from activity_items i where i.couple_id = p_couple and i.question_id = q.id
        ) u on true
        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack''', '''        left join public.seen_questions(p_couple) u on u.question_id = q.id
        where q.is_active and q.game_type_id = v_game.id and q.pack_id = v_pack''')

# --- start_game (Keşfet)
g = fn('start_game')
g = sub1(g, '''      select q.id, q.risk, u.uses, u.last_used, x.shuffle, not (q.prompt ?& v_langs) as no_lang,''',
 '''      select q.id, q.risk, coalesce(u.uses, 0) as uses, u.last_used, x.shuffle, not (q.prompt ?& v_langs) as no_lang,''')
g = sub1(g, '''      left join lateral (
        select count(*) as uses, max(i.created_at) as last_used
        from activity_items i where i.couple_id = v_couple and i.question_id = q.id
      ) u on true
      cross join lateral (select random() as shuffle) x''', '''      left join public.seen_questions(v_couple) u on u.question_id = q.id
      cross join lateral (select random() as shuffle) x''')
g = sub1(g, '''order by not (q.prompt ?& v_langs), public.season_rank(q.cultural_tags, v_day), u.uses,''',
         '''order by not (q.prompt ?& v_langs), coalesce(u.uses, 0) > 0, public.season_rank(q.cultural_tags, v_day), coalesce(u.uses, 0),''')
g = sub1(g, '''order by r.no_lang, r.season, r.uses, r.last_used nulls first, r.shuffle''', '''order by r.no_lang, (r.uses > 0), r.season, r.uses, r.last_used nulls first, r.shuffle''')

# --- ensure_daily_picks
k = fn('ensure_daily_picks')
k = sub1(k, '''             (select count(*) from activity_items i where i.couple_id = p_couple and i.question_id = q.id) as uses
      from questions q join content_packs p on p.id = q.pack_id''', '''             coalesce(sq.uses, 0) as uses
      from questions q join content_packs p on p.id = q.pack_id
      left join public.seen_questions(p_couple) sq on sq.question_id = q.id''')
k = sub1(k, '''    left join lateral (
      select count(*) as uses, max(i.created_at) as last_used
      from activity_items i where i.couple_id = p_couple and i.question_id = q.id
    ) u on true''', '''    left join public.seen_questions(p_couple) u on u.question_id = q.id''')
k = sub1(k, 'order by not (q.prompt ?& v_langs), u.uses, u.last_used nulls first, random()',
         'order by not (q.prompt ?& v_langs), coalesce(u.uses, 0), u.last_used nulls first, random()')

INT = "and (not p.requires_intimate or public.couple_allows_intimate(%s))"
d = sub1(d, "      and (not p.is_premium or public.couple_is_premium(p_couple))\n", "      and (not p.is_premium or public.couple_is_premium(p_couple))\n      " + INT % 'p_couple' + "\n")
r = sub1(r, "        and (not p.is_premium or v_premium)\n", "        and (not p.is_premium or v_premium)\n        " + INT % 'p_couple' + "\n")
k = sub1(k, "        and (not p.is_premium or v_premium)\n", "        and (not p.is_premium or v_premium)\n        " + INT % 'p_couple' + "\n")
g = sub1(g, "        and (not p.is_premium or v_premium)\n", "        and (not p.is_premium or v_premium)\n        " + INT % 'v_couple' + "\n")
g = sub1(g, "    if v_pack.tone = 'flirty' and not public.couple_allows_flirty(v_couple) then\n      raise exception 'tone_not_enabled' using errcode = 'P0001';\n    end if;",
         "    if v_pack.tone = 'flirty' and not public.couple_allows_flirty(v_couple) then\n      raise exception 'tone_not_enabled' using errcode = 'P0001';\n    end if;\n    if v_pack.requires_intimate and not public.couple_allows_intimate(v_couple) then\n      raise exception 'tone_not_enabled' using errcode = 'P0001';\n    end if;")
pc = fn('pack_catalog')
pc = sub1(pc, "  v_flirty boolean;\n", "  v_flirty boolean;\n  v_intimate boolean;\n")
pc = sub1(pc, "  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);\n", "  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);\n  v_intimate := v_couple is not null and public.couple_allows_intimate(v_couple);\n")
pc = sub1(pc, "where p.is_active and (p.tone <> 'flirty' or v_flirty) and", "where p.is_active and (p.tone <> 'flirty' or v_flirty) and (not p.requires_intimate or v_intimate) and")
pl = fn('play_catalog')
pl = sub1(pl, "  v_flirty boolean;\n", "  v_flirty boolean;\n  v_intimate boolean;\n")
pl = sub1(pl, "  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);\n", "  v_flirty := v_couple is not null and public.couple_allows_flirty(v_couple);\n  v_intimate := v_couple is not null and public.couple_allows_intimate(v_couple);\n")
pl = sub1(pl, "where p.is_active and (p.tone <> 'flirty' or v_flirty) and", "where p.is_active and (p.tone <> 'flirty' or v_flirty) and (not p.requires_intimate or v_intimate) and")
duel = '''CREATE OR REPLACE FUNCTION public.duel_week_topic(p_couple uuid, p_week date)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  -- Topics this couple has not had come first, in the usual rotation order;
  -- once all were played, the one played longest ago. Stable for a given
  -- couple and week: only weeks before p_week count, and a match that
  -- already exists for this week keeps its topic.
  select coalesce(
    (select m.topic_id from duel_matches m where m.couple_id = p_couple and m.week = p_week limit 1),
    (select t.id
     from duel_topics t
     left join (select topic_id, max(week) as last_week from duel_matches
                where couple_id = p_couple and week < p_week group by topic_id) h on h.topic_id = t.id
     where t.is_active and (t.tone <> 'flirty' or public.couple_allows_flirty(p_couple))
       and public.content_fits(t.locales, public.couple_languages(p_couple))
     order by h.last_week nulls first,
              (((row_number() over (order by t.sort_order, t.id) - 1
                 - ((p_week - date '2026-10-12') / 7)) % count(*) over ()) + count(*) over ()) % count(*) over (),
              t.sort_order, t.id
     limit 1))
$function$;
'''
out = head + d + '\n\n' + r + '\n\n' + k + '\n\n' + g + '\n\n' + pc + '\n\n' + pl + '\n\n' + duel + '\ncommit;\n'
(root / 'supabase/migrations/20261018004900_v108_no_repeat.sql').write_text(out)
print(len(out))
