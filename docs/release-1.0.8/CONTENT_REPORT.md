# Atcha HS 1.0.8 — content report

## What the audit found (live catalogue, read-only export, 1,760 rows)

`tool/v108/audit_content.py` over the production catalogue (6 formats, 7
languages):

| Finding | Count | What was done |
|---|---:|---|
| Near-duplicate questions | 8 pairs | 3 retired (`tot_uzak_mesafe_01`, `tot_uzak_mesafe_02`, `v103_takdir_minnet_01`: set inactive); the other 5 pairs are different enough in meaning/options to stay |
| Turkey-only rows with no English | 18 rows | English prompt written for 5 (`v105_sy_gelenek_*`), English option labels for 28 options (`fixes.json`); other languages stay as before for these Turkey-specific rows |
| Missing option labels in some language | 62 | Reported; the English ones above are fixed, the rest are the same Turkey-only rows (not translated on purpose) |
| Tone / risk marks not matching the pack rule | 194 | Reported only; no wording changed and the marks are not enforced by the app |
| Over-long option | 1 | Reported |
| Untranslated copies (same text in all languages) | 545 rows | Not touched (proper nouns and short labels dominate); listed for 1.0.9 |

Nothing was deleted from production: retired rows are `is_active = false` so
history (answers, rounds) keeps pointing at them.

## What was added

**276 new questions**, all 7 languages, tagged with game, pack, tone, risk and
(for the intimacy pack) construct. In the migration chain: 2,038 questions
total, 2,033 active.

| Game | New | Notes |
|---|---:|---|
| Kaç Kalp? (`kac_kalp`) | 59 | Future, money & life, career, plus the intimacy pack's own rows |
| Tahmin (`predict`) | 44 | Partner-focused predictions |
| Sırala (`sirala`) | 42 | Ranking, no right answer |
| Ne yapardın? (`what_would_you_do`) | 40 | Situations (family, tradition, social life) |
| Hangimiz daha? (`who_more`) | 34 | |
| Hızlı tur (`hizli_tur`) | 20 | |
| Bu mu şu mu (`this_or_that`) | 20 | |
| Kırmızı-yeşil (`red_green`) | 11 | Boundaries / yes-no-maybe |
| Daily pool | 6 | |

- **Yakınlık (intimacy) pack — 58 questions** across Kaç Kalp, Sırala, Ne
  yapardın, Tahmin, Hangimiz daha, Hızlı tur, Bu mu şu mu, Kırmızı-yeşil. Written
  to be warm, explicit about consent and comfort, never graphic; no body-part
  vocabulary, no performance framing, no pressure. All rows have
  `requires_intimate = true`: they are served only when **both** partners
  switched the pack on in Settings (`allow_intimate` per person; the consent
  never travels with a person to a new couple). Art: its own pack scene in both
  themes (Gemini).
- **No question is shared between games.** The same idea is written once, in
  the format that suits it; `build_content.py --dups` checks the new rows
  against the whole live catalogue (exact and near-duplicate) and fails the
  build on a hit.

## Weekly game & duel topics

- **Weekly game (Haftanın oyunu)**: Düello → Tahmin → Açık Artırma, rotating
  by ISO week. 10 lists: 6 Tahmin ("rank these"), 4 Açık Artırma (price items
  with an imaginary budget). Relational by request: films, series, things couples
  do, dates, food; the "who cares" geography lists (highest mountains, etc.) were
  removed. Every list stores its source (Wikidata CC0 / Netflix Tudum open TSV /
  Wikipedia) and the measured number, shown after the reveal.
- **Düello topics: 24 in total**, 9 of them from open data with source and
  figure on the result screen. Film titles are resolved by label in Wikidata
  (CC0); no posters, no scraped data from Letterboxd, TikTok or Instagram.
- **Auction fits the rotation** (budget in points, no money). It is the third
  week of the cycle.

## No-repeat guarantee (the fix for "the same question again")

Root cause (`20261018004900_v108_no_repeat.sql`): small packs (the flirty one
had 10–15 questions) were picked again and again for a round while their
questions had already been seen, and the history stopped at the couple, so a
person who joined a new couple started over. Fix:

- `seen_questions(couple)`: everything the couple was served, **plus what each
  current member answered in earlier couples**, with use count and last use;
- every picker (daily, Keşfet quizzes, games, Kaç Kalp, Sırala, duel topics)
  orders by "never used first, then least used, then oldest used", not at random;
- the pack choice for a round prefers packs not yet used in that round and with
  the fewest used questions;
- ids and old answers are untouched.

Measured with `tool/v108/repeat_sim.mjs` (one couple, 60 days, all flows,
PGlite): of 675 questions served, **273 were repeats before** (game 135 of 300,
quiz 138 of 300; the daily question had none) and **0 after** (the 1.0.7
baseline is reproduced with `ATCHA_MAX_MIGRATION=20261017004800`).

## Counts to keep

- Questions: 2,038 (276 new in 1.0.8).
- Languages: tr, en, es, pt-BR, de, fr, uk — complete for every new row.
