# Final content verification — 4 October 2026

| Check | Result |
|---|---|
| Final catalog validator | PASS |
| Exact final recount against frozen baseline | PASS; 1,124 active primary items |
| Final SQL seed, applied twice | PASS; all source columns in all five catalog tables match |
| Complete catalog hash after both applications | Identical: `02c5bb34a62d4e5e5de2ce59dfce74001c1b82f439ae811e91971b60c9a0e1bd` |
| Flutter analysis | No issues |
| Backend integration suite | 232 passed, 0 failed |
| Deno check, lint, format | PASS |
| Deno tests | 86 passed, 0 failed |
| Targeted play, packs, guides and Today Flutter tests | 64 passed, 0 failed |
| Complete Linux x86_64 content-only reference suite | 897 passed, 0 failed; exit 0 |

## Linux reference evidence and scope

The complete passing Linux run used a separate copy of the committed application state with the **exact final seed and regenerated fixture** overlaid. It ran every test, including golden references. This isolates the requested content changes from unrelated uncommitted authentication, application and artwork changes. Neither the original working tree nor its visual references were altered.

A separate full run including the unrelated working-tree changes reached 499 passes and 13 golden failures before a container out-of-memory event killed a test subprocess. The container reported `OOMKilled=true`; the remaining runner was stopped. This is an incomplete run, not a full-suite result. The observed mismatches are the active paywall and 12 Us-screen references. Those references pass in the content-only control. No references were re-recorded to conceal the unrelated changes. An earlier interrupted mixed run is likewise excluded from final suite totals. macOS golden mismatch counts are not used as the Linux reference verdict.

Machine-readable results: `tool/content/test_verification.json`. Durable local logs are in ignored `tool/.stack/content_verification/`: `flutter-content-control.log`, `control-exit.log`, `flutter-targeted.log`, `backend.log`, `deno.log`, `analyze.log`, and the incomplete `flutter-linux.log`.

## Catalog checks

The validator verifies unique IDs, every old ID, inactive retirement, TR/EN JSON structure, format and option consistency, scale endpoints, tone eligibility, all offered game/pack full rounds, at least 30 free items per Today format, guide structure and answer steps, art keys, date tags, budgets and distance facets. The existing two-person flirty consent engine is unchanged. Meaning alignment, natural Turkish and conceptual duplicates were reviewed editorially, including the separate independent critic; structural validation does not pretend to prove language quality.

`tool/content/seed_verification.json` records both database applications. Final seed SHA-256: `e48a81455afe0a38d71dbb8663a03b27155f265b57a3be7846b6999184c4d4a0`. SQL assertions passed both times; every seeded source value was compared against its database row, including inactive content. No reset or production deployment occurred.

The final lottery duplicate was rewritten as an event-ticket preference question; the generated fixture, exact recount, database verification, targeted tests and passing complete Linux control all include this final wording. The per-ID editorial ledger and duplicate decisions are committed alongside the report.
