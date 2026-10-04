# Content audit tools

`supabase/seed.sql` remains the live source of truth. No application schema or
consent/rotation code is changed by this refresh.

Safe read-only checks:

```sh
python3 tool/content/audit.py
python3 tool/content/validate.py
```

Regenerate final evidence from the current seed and the frozen baseline:

```sh
python3 tool/content/report.py
python3 tool/screenshots/gen_seed_fixtures.py
```

`before.json` and `content_audit_before.json` are historical evidence. Never
refresh them to make a comparison pass. `editorial_decisions_final.json`
records every original row, including metadata, while the numerical report
counts questions, guides and date ideas as primary items. Guide steps and
follow-ups are not counted twice.

`verify_seed.py` applies the seed twice **only** inside the named local
`supabase_db_atcha-verification` container, checks every source column against
its database row, and compares complete catalog hashes. It does not recreate
or reset a database. Run it after the verification stack is available.

`refresh_existing.py`, `expand_today.py`, `expand_games.py`,
`expand_guides_dates.py`, `complete_rounds.py` and the critic/polish scripts are
one-time editorial transcripts of this refresh. Do not rerun them against
an already expanded catalog; they are retained for review, not as ongoing
content generation or database deployment commands. Make subsequent edits
in the current seed, then run validation, fixture generation and reporting.

The original research note and the final documentation explain source limits,
voice choices and semantic-duplicate decisions. Similarity candidates are
heuristics; independent editorial review provides the concept-level check.
