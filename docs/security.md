# ATCHA security model

**The couple is the security boundary.** Couple A must never read or change
Couple B's data, and a partner's answer must never be readable before both
partners answered. Both rules live in Postgres (RLS + `security definer` RPCs),
never in the client. Every mitigation below is proven by a test in
`backend_test/` (file: test name); findings and fixes are logged in
`docs/security-test-report.md`. Failures block release.

## Building blocks

- Every couple-owned row carries `couple_id`. Policies call
  `is_couple_member(couple_id)`, which checks only *active* membership
  (`left_at is null`). Leaving ends access to everything at once; a new couple
  always gets a new id.
- Clients write only `memories`, `memory_media` (insert/delete),
  `important_dates`, whitelisted columns of `profiles`/`couples`,
  `notification_prefs`, `device_tokens`. Everything else is an RPC that
  re-checks membership, or service-role only.
- `anon` and PUBLIC hold no EXECUTE on any function and no table rights;
  TRUNCATE/TRIGGER/REFERENCES are revoked from client roles.

## Threats

**Cross-couple IDOR.** Guessing or reusing another couple's ids. RLS filters
every select; item/activity RPCs answer `not_found` for "missing" and "not
yours" alike, so ids cannot be probed. Ownership columns are stamped by
triggers (`created_by`, immutable `couple_id`), so rows cannot be planted in or
moved into another couple.
*Tests:* `adversarial_test`: *every table filtered by Couple A ids* (B-couple
user, unlinked user, anon), *mutating RPCs → not_found*, *read RPCs → null /
empty*, *inserts carrying another couple's id are rejected*, *moving a memory
into another couple is impossible*; `lifecycle_test`: *leave_couple…*, *a third
user…*.

**Invite hijacking.** Codes are 8 characters from a 32-symbol alphabet (40
bits), single-use, superseded on re-issue, expire after 7 days. More than 10
failed lookups per hour → `rate_limited`; failures are persisted even though
the call fails (returned with HTTP 400 instead of raised, so the transaction
commits). Acceptance locks the invite and the target couple: one winner.
Invite rows are visible only to their creator.
*Tests:* `invite_attack_test`: *brute force…*, *expired / cancelled /
superseded / used code*, *concurrent acceptance…*, *own invite*, *already
connected*, *invite rows are private…*.

**Premature reveal.** `answers` RLS returns the partner's row only when both
active members have answered (`is_item_revealed`). Status RPCs return booleans
only; `item_outcome`, reactions, timeline, insights and export include an item
only after reveal. Empty or malformed answers are rejected, so "answering with
nothing" cannot trigger a reveal. Answers cannot be edited after reveal and the
client cannot write `answers` or `activity_items.revealed_at` directly.
*Tests:* `adversarial_test`: *PostgREST filters, or=, embeds never return the
sealed answer*, *RPCs never return the sealed answer…*, *invalid / empty
answers…*; `couple_flow_test`: *A answers…*, *before reveal…*, *edit after
reveal is rejected*; `race_test`: *both partners answering at the same
moment…*.

**Media enumeration.** Buckets are private; the app uses short-lived signed
URLs. `can_access_media_path` accepts exactly `<couple>/<memory>/<safe name>`
for a couple the caller belongs to, and for writes only into that couple's
memory. `memory_media.storage_path` and `profiles.avatar_path` are held to the
same shape, so traversal paths can't reach signing or the deletion janitor.
*Tests:* `sql_policy_test`: *cross-couple paths are denied…*, *traversal and
malformed names are denied*, *ex-members lose storage access immediately*;
`space_test`: *rejects …*; `adversarial_test`: *avatar_path must point…*.

**Entitlement spoofing.** `purchases` is service-role only and is written by
`verify-purchase` after store validation. Premium is recomputed in SQL on every
gated action (`couple_is_premium`, question RLS) and is never a client flag.
*Tests:* `entitlement_test`: *clients cannot write purchases*, *expired
purchase → not premium*, *purchase by A → B sees…*; `games_test`: *premium
pack → premium_required*.

**Session theft.** GoTrue issues short-lived HS256 JWTs. PostgREST rejects
tampered, re-signed, `alg:none` and expired tokens. After account deletion, a
still-valid token can neither read nor create couple data. The edge functions
validate JWTs with `auth.getUser`. Open: tokens live up to their expiry (keep
it short on hosted).
*Tests:* `adversarial_test`: *forged, tampered and expired JWTs are rejected*;
`lifecycle_test`: *delete_my_account…*.

**Unsafe deep links.** `/i/<code>` only pre-fills a code. The server
normalizes it, `preview_invite` shows the inviter's name before the user
confirms, and acceptance is an explicit, rate-limited RPC. Notification links
carry opaque ids only, and every id is re-authorized server-side (see IDOR).
*Tests:* `couple_flow_test`: *preview_invite shows only the inviter name*;
`invite_attack_test`: *anonymous callers cannot preview or accept*.

**Sensitive logs.** The push outbox stores `kind` + ids. Copy is rendered by
`push-dispatch` from `kind` and the partner's first name, never from answers.
Error messages are stable codes, never row content.
*Tests:* `analytics_test`: *notification outbox stores kind + ids only*;
`adversarial_test`: *…still work for the service role* (claimed batch has no
answer text).

**Analytics leakage.** `track` accepts a closed set of event names and
whitelisted scalar keys up to 64 characters. Everything else is dropped, and
clients cannot read analytics.
*Tests:* `analytics_test`: *track keeps whitelisted scalar keys…*, *unknown
event names are dropped*, *clients cannot read analytics*.

**Replay.** `submit_answer` and `start_game` take a client `client_id`. A
retry returns the current state without a second write, and a `client_id`
belonging to someone else is refused. Used, cancelled and superseded invite
codes are dead.
*Tests:* `couple_flow_test`: *B answers → revealed; retry with the same
client_id is idempotent*; `games_test`: *…client_id retry is idempotent*;
`adversarial_test`: *idempotency keys cannot be used…*; `invite_attack_test`:
*a used code cannot be replayed*.

## Availability

Couple timezones are validated, because one bad zone used to abort the hourly
notification job for every couple. Parallel first launches share one solo
couple. *Tests:* `space_test`: *…valid timezone only*; `race_test`: *parallel
first launches…*.

## Contract note

`preview_invite` and `accept_invite` return `jsonb` with the documented
`[{…}]` shape. Their failures arrive as HTTP 400 with
`{code:'P0001', message:<code>}`, so clients see the same `PostgrestException`
as for any raised error.
