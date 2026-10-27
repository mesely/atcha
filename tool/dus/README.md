# DUS question bank (private study use)

A bank of DUS (dental specialty exam) questions in Atcha's Supabase, classified so games like the ones in
`docs`/screenshots (a 1-v-1 **Düello** with a per-question timer, **Salla Gelsin**: a wheel of branches picks the
round) can be built on it later. It is **not** content of the couples app: the tables are private (RLS on, no
grants for `anon`/`authenticated`); only the service role reads and writes. Nothing here is shipped in the app.

Rights: official questions (ÖSYM) are copyrighted by ÖSYM. They are kept here for the owner's private study only;
PDFs stay out of git (see `fetch_osym.py`), and before any store release the official rows are deleted
(`delete from dus_questions where origin <> 'original'`; variants go with them by `on delete cascade`).

## What is in the database (`supabase/migrations/20261029001000_dus_question_bank.sql`)

| table | holds |
|---|---|
| `dus_branches` | the 16 branches (8 TBT, 8 KBT) with the exam's question counts and the 15 labels of the wheel |
| `dus_topics` | topics per branch, loaded from `taxonomy.json` |
| `dus_game_formats` | the formats the bank feeds: `duel_1v1`, `wheel_spin`, `solo_practice`, `mock_exam` |
| `dus_sources` | where questions came from (`osym_full`, `osym_partial`, `original`), year, session, url, rights note |
| `dus_questions` | the questions: type, skill, difficulty, stem, statements (I/II/III), options, key, explanation, status, quality |
| `dus_question_reviews` | every review pass (`ai:<name>` or `expert:<name>`) with the key the reviewer reached blind |
| `dus_questions_playable` | the view games read: ready questions, and the variants of ready ones |

Question types: `single_choice`, `negative_stem`, `statement_combo`, `case_vignette`, `image_based`.

### Quality bar (`ready`)
A new question is a `draft`. Review passes move it: three independent agreeing passes → `ai_verified` (100),
one agreeing expert pass → `expert_approved` (100); any disagreement sends it back to `draft` and it stays out of
`dus_questions_playable` until resolved. An official question also keeps `key_initial` and `key_final` apart
(ÖSYM changes some keys after the objections: use the final one).

### Variants
Each source question gets up to four variants: **the same question with the right answer on another letter** (its own
options in a new order; wording never changes, so a variant is right exactly when its source is). Made by
`variants.py`, never by hand; a question whose options refer to each other ("A ve B", "hepsi") gets none.

## The pipeline

1. `fetch_osym.py sources.json ~/dus_pdfs` — download the listed ÖSYM PDFs (outside the repo).
2. extract text (`pdftotext -layout`) and parse each booklet into the record below (`questions.jsonl`).
3. classify: `branch_id`, `topic` (a title from `taxonomy.json`), `question_type`, `skill`, `difficulty`.
4. write the short explanation and `key_points`; cross-check the key against the booklet's answer table.
5. review passes (independent, blind to our key) into `reviews`.
6. `build_sql.py questions.jsonl > supabase/dus_content/001_<name>.sql` (adds the variants), apply with psql /
   `supabase db query --linked -f`. Idempotent.

Record (one JSON per line): `origin` (`osym`|`original`), `source` {kind, year, session, title, url, rights_note,
questions_in_exam, questions_available}, `source_number`, `branch_id`, `topic`, `question_type`, `skill`,
`difficulty`, `stem`, `statements` (or null), `options` [{key,text}], `correct_key`, `explanation`, `key_points`,
`tags`, `has_figure`, `figure_note`, `key_initial`, `key_final`, `cancelled`, `reviews` [{reviewer, verdict,
proposed_key, score, notes}]. A question that needs a figure says what the figure shows (`figure_note`).

## Checks
```bash
python3 -m unittest -q tool/dus/test_variants      # run from tool/dus: python3 -m unittest -q test_variants
ATCHA_PGLITE=<path to @electric-sql/pglite> node tool/dus/verify_bank.mjs
```
