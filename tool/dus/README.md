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

## What exists to feed it (checked, not assumed)

ÖSYM publishes **full 120-question booklets with the answer table inside the PDF** for 2013 Sonbahar, 2014 İlkbahar,
2014 Sonbahar, 2016, 2017, 2018, 2019, 2020 and 2021 (`sources.json`: nine files, 1080 questions, 10 of them
cancelled by ÖSYM). 2015 and 2023 onward are only the %10 releases (≈12 questions a session), 2012, 2013 İlkbahar
and 2022 are not found on the hosts reachable from the build environment. Booklets of 2013-2016 and 2020 contain
no pictures at all; 33 questions in the others have one (cropped by `figures.py` to a folder outside the repo).

## Two ways to fill it

**Reviewed** (pilot, expensive: ≈ $0.25 a question): author + explanation check + three blind passes by agents,
`assemble.py` → `ai_verified`. **Lean** (the one used for the whole bank, ≈ $15-20 in all): `generate.py` asks
Claude Sonnet 5.5 through the Batches API (half price) for the branch/topic/type/explanation of every ÖSYM question
(`explain`) and for four new similar questions per ÖSYM question, one per other answer letter (`new`); code checks
what comes back (letters, lengths, duplicates, statement combinations, letter cites); `finalize.py` writes
`official` (ÖSYM key) and `generated` rows and the SQL. No review pass: the owner accepted that. The whole run is
scripted for a local agent in `LOCAL_AGENT_PROMPT.md`; it needs `ANTHROPIC_API_KEY` on the owner's machine.

**No API key: `local.py`.** The same generation can run inside the owner's Claude Code session: `local.py next` cuts the
next chunks (one exam at a time, newest first, explanations then new questions), a sonnet subagent per chunk writes
its `*_out.json`, `local.py accept` validates and keeps what passes (same checks as `generate.py`, two attempts per
item), `local.py pdf` writes the booklets. Everything is resumable after a usage limit. `LOCAL_AGENT_PROMPT.md` drives
it. Measured on a real chunk: 49/50 explanations and 50/50 new questions accepted; ≈ 40k output tokens and ≈ 120k
cached tokens per subagent; about 64 chunks for the nine exams.

**Booklets (current goal, no database):** `make_pdfs.py` turns the same results into 120-question PDFs per exam —
`<year> DUS - Orijinal.pdf`, `- Varyant 1.pdf`, `- Varyant 2.pdf` (cover, TBT 1-40 + KBT 1-80 in two columns with the
pictures, answer key, short explanations). Variant slot n = a new similar question to the original's n with its answer
on another letter (`generate.py` writes two per text-only question); if none was made, the original's options moved so
the answer lands on the target letter (also for picture questions, same picture); else the slot says it could not be
made. `finalize.py`, the `official/generated` tiers and the Supabase migrations are the database route and are not
needed for the PDFs.

## The pipeline (reviewed way)

1. `fetch_osym.py sources.json ~/dus_pdfs` — download the listed ÖSYM PDFs (outside the repo; honest User-Agent).
2. `parse_booklet.py <pdf>` (two-column and one-column layouts, per-page test detection, key table) then
   `build_records.py` (joins the key, marks cancelled ones, applies `fixes.json`: the few layouts the parser cannot
   read, each with its reason) then `figures.py` (pictures really in the PDF). Check: every word of the question
   pages lands in a record (token-level coverage), 40 + 80 questions and keys per booklet.
3. `batches.py` cuts batches; agents (`prompts/`) do the rest, per batch of 20:
   - **author** (`author.md`): branch, topic, type, skill, difficulty, short explanation, key points, figure note;
   - **explanation check** (`explain_check.md`): a second reader checks every explanation against the question and
     key (accuracy, no option letters, length); a "fix" is applied and must pass a second check;
   - **three blind passes** (`blind.md`, three different models): they answer without the key; a pass that differs
     from the key is a dissent.
4. `assemble.py` joins everything into `questions.jsonl` and a report. `ready` needs: three agreeing blind passes, no
   hard flag (none/two correct, typo, picture missing), explanation checked, no open doubt about the key. A dissent is
   withdrawn (kept as `unsure` with its reason) only if two **fresh** blind passes agree with the key; otherwise the
   question stays a draft and is listed with the reason. Held questions are written without reviews.
5. `build_sql.py questions.jsonl > supabase/dus_content/<name>.sql` (adds the four variants), apply with psql /
   `supabase db query --linked -f`. Idempotent. `source_number` is TBT 1-40, KBT 41-120.

What "quality 100" means here: three independent model passes agree with ÖSYM's key and a second reader found the
explanation correct. It is machine verification, not a substitute for a dentist reading a sample.

Record (one JSON per line): `origin` (`osym`|`original`), `source` {kind, year, session, title, url, rights_note,
questions_in_exam, questions_available}, `source_number`, `branch_id`, `topic` (a title from `taxonomy.json`),
`question_type`, `skill`, `difficulty`, `stem`, `statements` (or null), `options` [{key,text}], `correct_key`,
`explanation`, `key_points`, `tags`, `has_figure`, `figure_note`, `key_initial`, `key_final`, `cancelled`, `notes`,
`reviews` [{reviewer, verdict, proposed_key, score, notes}]. A question that needs a figure says what it shows.

## Checks
```bash
python3 -m unittest -q tool/dus/test_variants      # run from tool/dus: python3 -m unittest -q test_variants
ATCHA_PGLITE=<path to @electric-sql/pglite> node tool/dus/verify_bank.mjs
```
