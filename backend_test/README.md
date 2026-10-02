# ATCHA backend tests

Integration and adversarial security tests for the Supabase backend
(`supabase/migrations`). They run over HTTP against the local stack with real
GoTrue user JWTs, exactly like the app does. Security failures here are release
blockers.

## Running

```sh
tool/local_stack/start.sh            # fresh DB + GoTrue + PostgREST on :54321
cd backend_test
dart pub get
dart test                            # all files, one at a time (dart_test.yaml)
dart test test/adversarial_test.dart # one file
```

`start.sh` applies `supabase/seed.sql` when present; `ATCHA_SKIP_SEED=1
tool/local_stack/start.sh` skips it. The tests do not depend on the seed: each
run upserts its own catalog (game types, packs, daily/premium questions, all
ids prefixed `t_`, including one daily item per format and three guides) and signs up fresh users (`t_<run>_…@atcha.test`), so runs
can repeat without a restart. `ATCHA_STACK_ENV` overrides the env file path
(default `../tool/.stack/env`).

## What talks to what

| Path | Used for |
|---|---|
| `supabase` client per user (`signUp` → JWT) | RPCs and table access as that user |
| raw HTTP (`restCall`) | PostgREST tricks the SDK hides: `or=`, embeds, `HEAD` counts, forged JWTs, anon |
| service-role client | what edge functions do (insert `purchases`, service-only RPCs) |
| superuser Postgres (`Db`) | fixtures, time travel (expire invites, age ended couples), asserting hidden rows |
| role-switched SQL (`asUser`) | storage policies / privileges as `authenticated` + `request.jwt.claims`, always rolled back |

## Files

| File | Covers |
|---|---|
| `couple_flow_test.dart` | signup → solo → invite → link → answer → sealed until both answer → reveal, idempotent retry, edit rules, reactions, opened, prediction judging, timeline, insights, export |
| `games_test.dart` | free limit 2/day, premium packs, client_id idempotency, predict mode, outcomes hit/close/miss (choice, scale, text), `get_session`, `list_sessions` |
| `space_test.dart` | memories CRUD, `memory_media` path shape, 10/memory and 50/couple photo limits, important dates, couple/profile column whitelists, timezone and `relationship_start` validation, `timeline` (at, id) cursor |
| `entitlement_test.dart` | partner-shared premium, expiry/refund, premium follows purchaser, purchase spoofing |
| `lifecycle_test.dart` | leave, 30-day restore, third user, `delete_my_account`, export scoping, solo carry-over (today's answer; memories, photos incl. storage access, dates; restore carries both solo spaces) |
| `invite_attack_test.dart` | brute-force rate limit, own/used/expired/cancelled/superseded codes, concurrent acceptance, invite privacy |
| `adversarial_test.dart` | Couple B / unlinked user / anon vs Couple A: every table, every RPC, direct writes, reveal tricks, forged JWTs, service-only functions |
| `sql_policy_test.dart` | `can_access_media_path`, avatars, `storage.objects` policies, TRUNCATE, default function privileges |
| `analytics_test.dart` | `track` whitelist and per-user hourly cap, outbox has no content |
| `race_test.dart` | simultaneous answers, parallel first launch, one joiner accepting two invites at once |
| `phase4_test.dart` | O-11 private flirty opt-in, `play_catalog`, saved date ideas, export, per-round notifications, real Storage API uploads |
| `phase5_test.dart` | Round 4: daily formats and the weekday rotation, guides (catalog, premium bodies, O-11, sessions, pushes, keys), custom questions, saved reveals (isolation, lifecycle, races), reactions on every item kind, `insights_overview` (sealed answers never count), `pack_catalog`, date idea art, privileges, S-18, N-03, avatars over the real Storage API |

Findings and fixes: `docs/security-test-report.md`. Threat model:
`docs/security.md`.
