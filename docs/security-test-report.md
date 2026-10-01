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

## Open / accepted

| ID | Severity | Item |
|---|---|---|
| O-1 | Low | `normalize_invite_code` maps `0→O`, `1→I`, but neither letter is in the code alphabet, so the look-alike correction never helps and a mistyped `0/1` counts toward the rate limit. Product decision; not changed. |
| O-2 | Low | Joining a partner deletes the joiner's solo space (memories, older solo answers); only today's answer is carried over. Data loss by design; confirm with product. |
| O-3 | Low | Rate limit is per account. Mass sign-ups could parallelise guessing; hosted GoTrue needs signup rate limits/CAPTCHA. Codes have 40 bits and expire in 7 days. |
| O-4 | Low | Access JWTs stay valid until expiry (1 h) after sign-out/deletion. A deleted user's token can't create or read data (FK + membership, tested); keep JWT expiry short on hosted. |
| O-5 | Low | `track` has no per-user rate limit (analytics table growth). |
| O-6 | Low | `couples.relationship_start` is writable directly without `complete_onboarding`'s future-date check (integrity only). |
| O-7 | Info | `register_device` lets a caller take over a token they already hold (intended device hand-over); tokens are never readable by others. |
| O-8 | Info | The local stack has no Storage API; storage policies are verified at the SQL level as the Storage server evaluates them, not via uploads. |
| O-9 | Info | `get_today.open_count` is 0 whenever today has no item (`id <> NULL`). Functional. |

## Final run

```
tool/local_stack/start.sh && cd backend_test && dart test
00:32 +137: All tests passed!        # with supabase/seed.sql applied
00:28 +137: All tests passed!        # ATCHA_SKIP_SEED=1
```
