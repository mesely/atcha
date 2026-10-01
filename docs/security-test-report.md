# Security test report — backend

Suite: `backend_test/` (`dart test`, real GoTrue JWTs over the local stack).
Baseline on the unmodified migrations: **112 passed, 17 failed**. Every
failure traced to a defect below; S-08 and S-10 were found afterwards and
each was confirmed failing before its fix. Final run: see the bottom.

## Defects found and fixed

| ID | Severity | Finding | Fix | Test(s) |
|---|---|---|---|---|
| S-01 | **High** | Invite brute-force limit never triggered: `preview_invite`/`accept_invite` inserted the failed `invite_attempts` row and then raised, so the whole request rolled back and the counter stayed at 0. Unlimited code guessing → joining a stranger's space. The `expired` status update was rolled back the same way. | Failures return through `invite_failure()`: sets `response.status = 400` and returns `{code:'P0001', message:<code>}`. PostgREST commits, the body is byte-identical to a raised error. Both RPCs now `returns jsonb` with the same `[{…}]` success shape (wire contract unchanged). `core.sql` | `invite_attack_test`: *brute force…rate_limited*, *expired code → invite_expired* |
| S-02 | Medium | `normalize_answer` accepted `{}` / missing keys for text, scale and who (`NULL <> 'string'` is not true) → an empty answer counted and **revealed the partner's sealed answer** without answering. | `coalesce` on every type/key check; scale range checked as numeric before cast. `activities.sql` | `adversarial_test`: *invalid / empty answers cannot be used to trigger the reveal* |
| S-03 | Medium | `couples.timezone` (member-writable) and `get_today(p_timezone)` took any string. An unknown zone breaks `couple_day()` for that couple and aborts `enqueue_scheduled_notifications()` for **every** couple (observed: one test couple stopped the job for all). | `is_valid_timezone()` + `couples_timezone_check` trigger; `ensure_couple` falls back to `Europe/Istanbul`. `core.sql` | `space_test`: *valid timezone only*, *bogus timezone falls back*; `adversarial_test`: *still work for the service role* |
| S-04 | Medium | `memory_media.storage_path` checked with a prefix `LIKE`: accepted `../` traversal, extra segments, any extension. The path is signed for download and handed to the service-role media janitor for deletion. | Anchored regex `^<couple>/<memory>/[A-Za-z0-9_-]{8,64}\.(jpg\|jpeg\|png\|webp\|heic)$`, same as the storage policy. `space.sql` | `space_test`: *rejects path traversal / extra segment / bad extension / short file name / trailing junk / backslash traversal* |
| S-05 | Medium | Every RPC was executable **without a session**: Postgres grants EXECUTE to PUBLIC and `revoke … from anon` does not remove that (anon ∈ PUBLIC). | `revoke execute on all functions … from public, anon` + global default-privilege revoke. `account.sql` | `adversarial_test`: *anon cannot execute any RPC*; `sql_policy_test`: *functions created by later migrations…* |
| S-06 | Low | `is_item_revealed(uuid)` answered for any couple's item (reveal-state oracle). | Returns false unless the caller is a member of the item's couple. `activities.sql` | `adversarial_test`: *read RPCs → null / empty* |
| S-07 | Low | `anon`/`authenticated` held TRUNCATE (bypasses RLS), TRIGGER, REFERENCES on all tables. Not reachable via PostgREST today; one SQL path away from wiping every couple. | Revoked, plus default privileges. `account.sql` | `sql_policy_test`: *TRUNCATE / TRIGGER / REFERENCES…* |
| S-08 | Low | `profiles.avatar_path` was free text: a user could point it at the partner's avatar object; `delete_my_account` then queued that object for service-role deletion. | Check constraint: `<own uid>/<safe name>.(jpg\|jpeg\|png\|webp)`. `core.sql` | `adversarial_test`: *avatar_path must point at the owner's own avatars folder* |
| S-09 | Low | `my_entitlement` returned `purchased_by_me: null` without a purchase, and a purchaser without a current couple looked non-premium (double-purchase prompt). | Reads the caller's and current partner's purchases; booleans coalesced. `entitlements.sql` | `entitlement_test`: *no purchase…*, *premium follows the purchaser…* |
| S-10 | Low | Parallel first launches raced in `ensure_couple` → raw `23505 couple_members_one_active_per_user` to the client (start-up failure, leaks schema names). | Per-user `pg_advisory_xact_lock` + re-check. `core.sql` | `race_test`: *parallel first launches…* |
| T-01 | Info | `start.sh` never returned when its output was piped (the `auth serve` subshell held stdout). | `exec` + redirects; `ATCHA_SKIP_SEED=1` to skip the seed. `tool/local_stack/start.sh` | every run |

## Verified as holding (no change needed)

Cross-couple reads of all 21 couple/user tables and views return nothing for a
B-couple user, an unlinked user and anon; every item/activity RPC with A's ids
returns `not_found`/`null`; direct writes to RPC-only tables are refused;
`memories.couple_id`/`created_by` cannot be moved or spoofed; sealed answers do
not leak through `or=`, `not.`, JSON-path filters, embeds, `HEAD` counts,
`item_outcome`, reactions, timeline, insights, export, `get_session`,
`list_sessions`; forged/tampered/`alg:none`/expired JWTs → 401; all
service-only functions refuse `authenticated`; concurrent invite acceptance has
one winner; simultaneous answers reveal exactly once; leave/delete remove all
access immediately; push outbox and analytics carry no content.

## Round 2 — open items closed, new surface reviewed (2026-10-01)

Each new test was run against the pre-change migrations (commit `d0fcd16`):
14 failed there, and all pass after the fixes. The embed/RLS proofs pass on
both, as they should, because they prove existing guarantees.

| ID | Severity | Finding | Fix | Test(s) |
|---|---|---|---|---|
| O-1 → S-11 | Low | `normalize_invite_code` mapped `0→O`, `1→I`. Neither letter is in the alphabet, so the "correction" never helped, and every look-alike typo burned a rate-limit attempt. | Server: strip whitespace/dashes, uppercase, nothing else. `is_well_formed_invite_code()` refuses malformed input before the lookup. Such input **still counts** toward the limit: the server can't tell a typo from a probe, and counting costs honest users nothing because the app validates first. App: `isWellFormedInviteCode`/`inviteCodeForbiddenChars` (`couple/domain/invite.dart`). `JoinFlow.preview` fails locally with `JoinProblem.malformed` (no request). The code field explains a 0/O/1/I as it is typed and disables "Daveti gör". `core.sql` | `invite_attack_test`: *normalization…*, *a real code still works…*, *malformed codes are refused…*; Flutter `invite_logic_test`, `join_flow_test`: *something that cannot be a code fails locally…*, `connect_screen_test`: *a 0/O/1/I typo is explained instantly and never sent* |
| O-2 → S-12 | Low (data loss) | Joining deleted the joiner's solo memories, photos and dates. A restore also deleted **both** partners' solo spaces. | Lead decision implemented: `carry_over_solo_space(from, to)` (service-only) moves memories, `memory_media` rows and important dates into the shared space. It also keeps an onboarding `relationship_start` when the shared couple has none. A restore carries both solo spaces and both today's answers. Older unrevealed solo answers are discarded with the solo space. Photos keep their storage path; `can_access_media_path` grants read/delete of a non-current-prefix path only via its exact `memory_media` row and that row's *current* couple, never write. `stamp_couple_row` became SECURITY INVOKER, so `couple_id` stays frozen for client roles and only the definer function can move rows. `core.sql`, `space.sql`, `storage.sql` | `lifecycle_test`: *O-2: joining carries…* (5 tests: ownership moved, both partners see memory/photo/date, photo readable by both and **not** by another couple or an unlinked user, no uploads under the dead prefix, older solo answers gone and not visible, outsider sees nothing, deletion queues the real path, ending the couple removes access), *O-2: restoring a couple carries BOTH…*; `sql_policy_test`: *row-based media access needs an exact memory_media row…*; `adversarial_test`: *moving a memory into another couple is impossible* (still holds) |
| S-13 | Low | Found during O-2 review: the same user accepting two invites concurrently locked two different target couples. The loser hit the active-membership unique index, and the client got a raw `23505 couple_members_one_active_per_user` (leaks schema names; same class as S-10). No content was split, because the loser rolled back. | `accept_invite` takes the per-user advisory lock (same key as `ensure_couple`). The loser now sees `already_connected`. `core.sql` | `race_test`: *one joiner accepting two invites at once…* (confirmed failing before the fix) |
| O-5 → S-14 | Low | `track` had no per-user limit (analytics table growth). | At most 300 events per user per rolling hour, excess dropped silently; index `analytics_events (user_id, created_at desc)`. `account.sql` | `analytics_test`: *track is capped at 300…* |
| O-6 → S-15 | Low | `couples.relationship_start` was member-writable without `complete_onboarding`'s future-date check. That check also used the server's `current_date`, not the couple's zone. | Trigger `couples_relationship_start_check`: 1940-01-01 … tomorrow in the couple's timezone (`local_day()`, falls back for an invalid zone because triggers fire by name). `complete_onboarding` uses the same rule. `core.sql`, `account.sql` | `space_test`: *relationship_start: direct writes follow the onboarding rule (O-6)* |
| O-9 → S-16 | Info | `get_today.open_count` was 0 whenever today had no item (`id <> NULL`). | Counts earlier unrevealed days (same window as `open_items`). `activities.sql` | `couple_flow_test`: *open_count counts earlier open days, also when today has no item (O-9)* |
| F-01 | Feature | Judging UI needed the similarity of the partner's guess about me. | `item_outcome.partner_prediction_similarity` (text items, revealed only; both texts are already visible to the caller then). Flutter shows "Otomatik karşılaştırma · yaklaşık: <word>" above the verdict buttons, never a number. | `games_test`: *text prediction…*, *similarity hints exist only for text items, and only after reveal*; `couple_flow_test`: *daily text prediction…*; Flutter `answer_screen_test`: *judging a partner's free-text guess…* |
| F-02 | Correctness | `timeline` paged by `at` only. Rows sharing an instant (every memory of a day is at 12:00 UTC) were skipped or repeated across pages, and the client widened requests to compensate. | `timeline(p_before, p_before_id, p_limit)` with an `(at, id)` keyset matching `order by at desc, id`. The 2-argument call shape still works. The client passes the last row's `(at, id)`; the widening and "step past" requests are removed. `space.sql`, `us_repository.dart`, `us_providers.dart` | `space_test`: *timeline pages by (at, id)…*; Flutter `us_providers_test`: *entries sharing one instant…* (one request per page), *the cursor is the last row's (at, id)* |

### Adversarial review of the surface added since round 1 (verified as holding)

- **`activity_items` before reveal:** columns are catalog snapshots only (`prompt`, `options`, `scale_labels`, `tone`, `pack_id`, `question_id`, `format`, `mode`, `allow_prediction`, `revealed_at`, ids, `created_at`). A test pins the column set, so a new column has to be reviewed. Neither `reactions`, `item_views` nor `prediction_verdicts` can exist before reveal (the RPCs require it).
- **PostgREST embedding (proved):** `activity_items?select=id,answers(…)` returns the caller's own row and not the partner's sealed row (positive control on the same query). The same holds for nested `activities → activity_items → answers/reactions/prediction_verdicts/item_views`, and for an own answer → its item → sibling answers. `answers!inner` with a filter on the sealed text is not an existence oracle (0 rows, `HEAD` count `*/0`). Ordering by the sealed value returns only visible rows. After reveal the same embed returns both rows.
- **Direct selects used by Today/Answer/Us** (`activity_items`, `answers`, `reactions`, `content_packs`, `game_types`, `profiles`): all RLS-scoped as above. `content_packs`/`game_types` are public catalog metadata, and premium question bodies stay gated in `questions`. `profiles` returns only self and the current partner.
- **`jobs.sql`:** `claim_media_deletions`, `complete_media_deletions` and `invoke_edge_function` are denied to `authenticated` (existing tests) and granted to `service_role` only. `on_purchase_activated` is trigger-only on the service-only `purchases` table, deduplicated per purchase. Its outbox row carries `kind` + the purchase id only.
- **New functions** (`carry_over_solo_space`, `check_relationship_start`, `local_day`, `is_well_formed_invite_code`): the first two are not executable by clients (tested). The last two are pure helpers. `anon` holds EXECUTE on nothing (tested over all functions).

## Open / accepted

| ID | Severity | Item |
|---|---|---|
| O-3 | Low | Rate limit is per account. Mass sign-ups could parallelise guessing; hosted GoTrue needs signup rate limits/CAPTCHA. Codes have 40 bits and expire in 7 days. |
| O-4 | Low | Access JWTs stay valid until expiry (1 h) after sign-out/deletion. A deleted user's token can't create or read data (FK + membership, tested); keep JWT expiry short on hosted. |
| O-7 | Info | `register_device` lets a caller take over a token they already hold (intended device hand-over); tokens are never readable by others. |
| O-8 | Info | The local stack has no Storage API; storage policies are verified at the SQL level as the Storage server evaluates them, not via uploads. |
| O-10 | Info | A carried photo's `storage_path` still names the joiner's former solo couple id (dead, never reused, grants nothing). Orphaned objects a solo user uploaded without ever creating a row stay in the bucket (as before; no row → nobody can read them). |
| O-11 | Info | `profiles.allow_flirty` of the partner is readable (documented in `get_session_state`): a partner learns the other opted in before they do. Product choice; revisit if opt-in should be private until mutual. |

## Final run

```
tool/local_stack/start.sh && cd backend_test && dart test
00:32 +157: All tests passed!        # with supabase/seed.sql applied
00:32 +157: All tests passed!        # ATCHA_SKIP_SEED=1
```
