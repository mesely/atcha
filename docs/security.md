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
commits). The server only strips whitespace/dashes and uppercases; malformed
input is refused without a lookup but still counts (the server cannot tell a
typo from a probe). The app validates alphabet and length first, so honest
typos never reach the server. Acceptance locks the invite and the target
couple (one winner per code) and takes a per-joiner lock (one join per user
at a time). Invite rows are visible only to their creator.
*Tests:* `invite_attack_test`: *brute force…*, *normalization…*, *malformed
codes…*, *expired / cancelled / superseded / used code*, *concurrent
acceptance…*, *own invite*, *already connected*, *invite rows are private…*;
`race_test`: *one joiner accepting two invites at once…*.

**Premature reveal.** `answers` RLS returns the partner's row only when both
active members have answered (`is_item_revealed`). Status RPCs return booleans
only; `item_outcome`, reactions, timeline, insights, `insights_overview`,
`list_saved_items`, `saved_items` and export include an item only after
reveal (the definer RPCs re-check it per row). The "talk about it" follow-up
is not on `activity_items` at all; it is handed out by `get_today` and
`item_outcome` only after the reveal. Empty or malformed answers are rejected, so "answering with
nothing" cannot trigger a reveal. Answers cannot be edited after reveal and the
client cannot write `answers` or `activity_items.revealed_at` directly.
PostgREST embeds (`activity_items?select=*,answers(*)`, `!inner` filters,
nested `activities → activity_items → answers`) run each embedded relation
under its own RLS, row by row; `activity_items` holds only catalog snapshots
(prompt, options, presentation, …), nothing sealed. One deliberate exception
to "catalog": a custom question's prompt and options are written by the
asking partner. They are the question itself, meant to be read by both
before answering, never an answer.
*Tests:* `adversarial_test`: *PostgREST filters, or=, embeds never return the
sealed answer*, *embedded resources are filtered row by row…* (with positive
controls), *activity_items rows carry no partner-authored data…*, *RPCs never
return the sealed answer…*, *invalid / empty answers…*; `couple_flow_test`:
*A answers…*, *before reveal…*, *edit after reveal is rejected*;
`race_test`: *both partners answering at the same moment…*.

**Media enumeration.** Buckets are private; the app uses short-lived signed
URLs. `can_access_media_path` accepts exactly `<couple>/<memory>/<safe name>`
for a couple the caller belongs to, and for writes only into that couple's
memory. Photos carried over from a solo space keep their old prefix (a dead,
never-reused couple id); they are readable/deletable only through their exact
`memory_media` row, by active members of the couple that row belongs to now,
and never writable. Clients can only create rows under their own couple's
prefix and never update them, so the row rule grants nothing forgeable.
`memory_media.storage_path` and `profiles.avatar_path` are held to the same
shape, so traversal paths can't reach signing or the deletion janitor.
Replacing or clearing an avatar queues the old object for the janitor
(`profiles_avatar_replaced`); the path constraint means it can only ever be
the owner's own object.
*Tests (real Storage API over HTTP):* `phase4_test` *storage* group;
`phase5_test` *avatars* group (partner reads and signs, outsiders and
ex-partners cannot, no uploads into another folder, replaced and deleted
avatars are queued). *SQL level:* `sql_policy_test`: *cross-couple paths are denied…*, *traversal and
malformed names are denied*, *row-based media access needs an exact
memory_media row…*, *ex-members lose storage access immediately*;
`lifecycle_test`: *O-2 … its photo path stays readable by both partners and
by no one else*; `space_test`: *rejects …*; `adversarial_test`:
*avatar_path must point…*.

**Preference inference (flirty questions).** Whether one partner opted in
to flirty content is private until both have: consent lives in
`tone_consents` (own row readable only, scoped to the current couple), and
every path the partner can reach (profiles, `get_session_state`,
`play_catalog`, `start_game`, export, `HEAD` counts) shows only the mutual
result. Accepted residual: whoever opts in second sees flirty turn on, and so
learns the other had opted in. That is mutual consent by definition. A new
relationship starts from "no".
The same rule covers the Round 4 surface: `guide_catalog`, `get_guide`,
`start_guide`, the `guides` table and its `HEAD` counts, `pack_catalog`
(flirty packs and flirty-tone questions or guides inside other packs are not
counted) and the daily rotation all depend on the mutual result only.
*Tests:* `phase4_test` *O-11* group; `phase5_test` *O-11: a flirty guide…*,
*O-11: one-sided consent changes nothing…* (pack_catalog), *O-11: a flirty
daily item needs both partners…*; E2E `account_test` *O-11…*.

**Photo metadata.** Photos are re-encoded on the device and stripped of
EXIF/GPS/XMP and comments (`stripJpegMetadata`) before upload. The picker
asks for no extra metadata.
*Tests:* Flutter `jpeg_metadata_test`; E2E `memories_test` checks the stored
object's bytes.

**Entitlement spoofing.** `purchases` is service-role only and is written by
`verify-purchase` after store validation. Premium is recomputed in SQL on every
gated action (`couple_is_premium`, question RLS, guide RLS, `ask_partner`) and
is never a client flag. Premium guide bodies (`guides.steps`) follow the
question rule: the `guides_read` policy returns a premium guide only to a
premium couple; `guide_catalog` and `pack_catalog` return metadata and
counts; `get_guide`/`start_guide` answer `premium_required`. A guide a couple
started while premium keeps its step snapshot on their own activity, like a
question snapshot on `activity_items`.
*Tests:* `entitlement_test`: *clients cannot write purchases*, *expired
purchase → not premium*, *purchase by A → B sees…*; `games_test`: *premium
pack → premium_required*; `phase5_test`: *premium guide bodies are unreadable
for a free couple through every path*, *a started premium guide stays
readable after premium lapses…*, *premium only, and only with a partner*
(custom questions).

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
whitelisted scalar keys up to 64 characters (Round 4 adds six event names and
the `guide_id`/`presentation` keys, both catalog identifiers). Everything else is dropped, and
clients cannot read analytics. At most 300 events per user per rolling hour
(table growth / abuse); the excess is dropped silently.
*Tests:* `analytics_test`: *track keeps whitelisted scalar keys…*, *unknown
event names are dropped*, *track is capped…*, *clients cannot read
analytics*.

**Couple lifecycle data (joining).** Joining a partner closes the joiner's
solo space. Its memories, photo rows and important dates move into the
shared space (on a restore, both partners' solo spaces do). Today's answer
moves to the same question. Older unrevealed solo answers were never shared
and are discarded with the solo space, so nothing unshared becomes visible
to the new partner. Rows change couple only inside `carry_over_solo_space`
(service-only). `stamp_couple_row` is SECURITY INVOKER and freezes
`couple_id` for client roles.
*Tests:* `lifecycle_test`: *O-2: joining carries…* (5 tests), *O-2:
restoring a couple carries BOTH…*; `adversarial_test`: *moving a memory
into another couple is impossible*.

**Integrity of member-writable settings.** `couples.timezone` must be an
IANA zone. `couples.relationship_start` must fall in 1940-01-01 … tomorrow
in the couple's zone. Both are enforced by triggers on every write path.
*Tests:* `space_test`: *…valid timezone only*, *relationship_start: direct
writes follow the onboarding rule*.

**Replay.** `submit_answer`, `start_game`, `start_guide` and `ask_partner`
take a client `client_id`. A retry returns the current state without a second
write, and a `client_id` belonging to someone else (or to another kind of
activity) is refused with `invalid_request`. Activity keys are serialized per
key (`claim_activity_key`, advisory lock), so two racing taps get one
activity and never a raw `23505` (S-18). Used, cancelled and superseded invite
codes are dead.
*Tests:* `couple_flow_test`: *B answers → revealed; retry with the same
client_id is idempotent*; `games_test`: *…client_id retry is idempotent*;
`adversarial_test`: *idempotency keys cannot be used…*; `invite_attack_test`:
*a used code cannot be replayed*; `phase5_test`: *S-18…*, *idempotent by
client id, also when two taps race…* (guides), *idempotent and race-safe by
client id* (custom questions).

**Partner-written content (custom questions).** The only text one partner
writes for the other to read before answering. `ask_partner` is premium,
needs a linked partner, refuses `<`/`>` outright (no markup can reach any
renderer), strips control characters, folds whitespace, caps the prompt at
200 and options at 60 characters, and allows 10 per couple per day
(serialized per couple, so a burst can't slip past the count). Push copy for
it names the partner only, never the question.
*Tests:* `phase5_test` *custom questions* group.

**Saved reveals.** `saved_items` is couple-owned, readable only by active
members and only while the item is revealed, and written only by
`set_item_saved`, which accepts only a revealed item of the caller's own
couple (`not_found` otherwise, no oracle). It follows the couple's lifecycle:
gone for both at unlink, back on a restore by the same two people, never
visible to a new partner, purged with the couple.
*Tests:* `phase5_test` *saved reveals* group.

**Insights.** `insights_overview` reads only revealed items of the current
couple and outcomes through `item_outcome` (null for anything sealed), so a
sealed answer cannot move any number; prediction results are pooled for the
couple, so the numbers never rank one partner against the other.
*Tests:* `phase5_test` *sealed answers never move a number…*.

**Client compatibility.** New timeline row types are opt-in (`p_types`), so
app versions already installed, which drop unknown rows and read a short
page as the end of the history, keep paging correctly (N-03). New enum values
(`laugh`, presentation kinds, push kinds) degrade to "unknown, ignored" in
older builds.
*Tests:* `phase5_test` *N-03…*.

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
