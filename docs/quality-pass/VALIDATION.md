# Quality pass validation — 2026-10-08

## Recovered production failure

The linked project is `fbjmfrfafdmpanbmjhlj`. At takeover its migration chain
ended at `20261005000200`. The committed simplification migration
`20261008000100` had not been deployed. `get_today_all`, discussion history,
activity reactions and message RPCs therefore did not exist on production.
The client fell back to the old question-only Today response; Discuss failed.

Before deployment: **63 answers, 2 memories, 15 media rows, 2 couples, 1
important date**. There was no discussion_messages table. No existing rows were
deleted. Migrations 001–004 are deployed. Post-deployment counts are identical: **63 answers, 2 memories, 15 media rows, 2 couples, 1 important date**. All **6/6 legacy reaction notes** are present in discussion_messages. Sanitized read-only evidence is saved in `evidence/`.

## Validation environment

Docker Desktop could not start (`no space left on device`). No user data or
source was removed. Only reproducible compiler caches were pruned.
A native isolated PostgreSQL 18.4 instance, official GoTrue 2.197.0 and official
PostgREST 16.4 ran the actual gateway, Auth, REST, JWT and RLS paths. Storage
schema/policies were present; its HTTP API was stubbed. Consequently six local
Storage HTTP tests are explicitly skipped, not counted as passes.

The full migrations + seed were also replayed into a separate fresh database.
Final backend suite after migration 004: **262 passed, 0 failed, 6
skipped**. Deno Edge suite: **86 passed, 0 failed**. Local storage skips are
supplemented by the hosted smoke below.

Full Flutter suite: **688 passed, 0 failed, 0 runner skips**, with the Linux reference golden group excluded explicitly. Analyzer: **0 issues**. Final changed-header checks and visual captures are recorded in REPORT.md.

Full Xcode's license is not accepted on this host. Flutter native hooks were
run through an `xcrun` wrapper selecting the already-installed Command Line
Tools. No license was accepted and the application was not restarted.

## Hosted smoke

`tool/deploy/quality_smoke.mjs` creates three isolated accounts in this invocation
and cleans only those accounts through the existing lifecycle. It never logs
credentials, user answers, captions or messages. Project identity is guarded.

**11 passed / 0 failed:** three Today activities in one request; stable shared
assignments; five quiz items; Discuss history; partner chat; multiple reactions;
partner memory/caption/photo visibility; actual signed photo download with SHA-256
verification; outsider photo denial; two-way memory comments; outsider
comment denial. Temporary accounts were cleaned.

## Notifications

Server resolves recipients. New users' daily reminders default on. Explicit
existing opt-outs remain unchanged. Slots are 10/12/14/16/18/20 in the couple's
zone, ending at 22:00. At 20:00 the same slot uses urgency copy; it does not add
an extra notification. Own answer cancels own pending reminders. Dispatch
rechecks preferences, membership, completion and expiration; uses a two-minute
lease and a five-attempt cap. Rapid message/reaction events are coalesced.

The existing four cron jobs were active, but Vault had **no cron secret**.
The function CRON_SECRET was safely rotated and the matching Vault secret plus
function URL installed. Private credentials are never committed.

**External blocker:** Firebase client configuration and
`FCM_SERVICE_ACCOUNT_JSON` are absent. Actual device delivery and OS permission
registration cannot be certified. The final push-dispatch deployment was confirmed. Its authenticated hosted smoke returns
`503 fcm_not_configured` before claiming, preserving the queue. Release builds
now compile registration on and accept only the public FIREBASE_* fields from
the ignored client env. They cannot initialize Firebase until those fields or
platform config files are supplied.

Android and iOS use scheduled urgent pushes. Neither ongoing Android countdowns
nor iOS Live Activities were added: there is no existing robust lifecycle to
validate without Firebase/device credentials. Reminder FCM TTL is zero, so
missed reminders are discarded instead of delivered in a backlog, per
[Firebase's lifespan documentation](https://firebase.google.com/docs/cloud-messaging/customize-messages/setting-message-lifespan).

## Visual and accessibility evidence

`quality_screens_test.dart` captures Today, Explore, Discuss, contextual chat,
Memories, memory detail, memory chat, Biz, guide, quiz and game in each theme.
Final captures cover both iPhone 15 (393 × 852) and compact Android (360 × 780), both themes, at 1× and 2× text. Each capture pass renders all eleven surfaces. GÜNEŞ uses the harness key `yellow` (the key `sun` silently selects red, so earlier mislabeled captures were discarded). Today has all three cards above
the phone's bottom navigation at normal text size; 2× text retains all three
choices in the scrollable page. The 145 contrast checks plus 3 daily-choice
checks passed (148 total). Tap targets retain the existing 48 px minimum.

The Linux reference golden suite is separate (`--exclude-tags golden`). Two
previously untagged pixel comparisons and eleven render-only tests now carry
that tag. Mac font differences were not used to regenerate Linux baselines.
Obsolete prediction/deck-score/old Biz timeline expectations were replaced with
current flow tests; they are not reported as platform differences.

## Performance

Memory pages are bounded to 30 with a stable date/id cursor. Visible photo URL
requests are batched; the UI caches them for 45 minutes and refreshes before
one-hour expiry. Feed image decoding is capped to the actual device-sized slot
(maximum 1440 px). Thread bootstrap is bounded to the newest 40 messages, with
stable timestamp/id paging, including equal timestamps across page boundaries. Loading older messages preserves the scroll anchor. Memory signing caches invalidate on account/couple changes, and a pending older-page response cannot restore data from a previous couple. Existing five-tab IndexedStack preserves state;
no per-tab-switch eager network fetch was introduced. These are bounded-work
improvements; no physical-device frame-time benchmark is claimed.

## Reproducibility and environmental failures

The first backend rerun exposed a test assumption that the newest fixture event
must appear in the first 500-row dispatch batch. Prior isolated runs had retained
more than 500 pending events. The check now consumes preceding batches and still
asserts exactly one claim plus a held lease. No production batch limit changed.

A subsequent run was interrupted by host disk exhaustion while copying Dart
compiler output; it is not counted as a passing run. Only reproducible compiler
caches were pruned. The final complete run passed 262/0/6.

The six local skips are four Storage API tests in phase4_test (member/outsider
object access; upload path constraints; access after unlink; avatar access) and
two avatar Storage API tests in phase5_test (upload/signing isolation; replacement,
clearing and account-deletion cleanup). The native isolated stack runs Storage
schema and policies but not its HTTP service. The hosted 11-check smoke verifies
real signed-photo download, partner access, outsider denial and contextual chat.
Actual Firebase delivery
remains blocked and is not counted as a smoke pass.

Temporary native stack recovery: `/tmp/atcha-db/env` selects the isolated gateway
on port 55421 and database on 55432. Use `ATCHA_STACK_ENV=/tmp/atcha-db/env dart test`
from backend_test while the native services are running. Do not rerun the initial
bootstrap against that existing database. A fresh-chain database `atcha_chain`
was independently replayed through 004 plus seed. These temporary services are
validation infrastructure, not production dependencies.
