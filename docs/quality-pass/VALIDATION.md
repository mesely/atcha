# Quality pass validation — 2026-10-08

## Recovered production failure

The linked project is `fbjmfrfafdmpanbmjhlj`. At takeover its migration chain
ended at `20261005000200`. The committed simplification migration
`20261008000100` had not been deployed. `get_today_all`, discussion history,
activity reactions and message RPCs therefore did not exist on production.
The client fell back to the old question-only Today response; Discuss failed.

Before deployment: **63 answers, 2 memories, 15 media rows, 2 couples, 1
important date**. There was no discussion_messages table. No existing rows were
deleted. Migrations 001–003 have now been deployed; 004 tracks dispatch outcomes.

## Validation environment

Docker Desktop could not start (`no space left on device`). No user data or
source was removed. Only reproducible compiler caches were pruned.
A native isolated PostgreSQL 18.4 instance, official GoTrue 2.197.0 and official
PostgREST 16.4 ran the actual gateway, Auth, REST, JWT and RLS paths. Storage
schema/policies were present; its HTTP API was stubbed. Consequently six local
storage/Edge HTTP tests are explicitly skipped, not counted as passes.

The full migrations + seed were also replayed into a separate fresh database.
Backend suite after conversation/reminder fixes: **262 passed, 0 failed, 6
skipped**. Deno Edge suite: **86 passed, 0 failed**. Local storage skips are
supplemented by the hosted smoke below.

Full Xcode's license is not accepted on this host. Flutter native hooks were
run through an `xcrun` wrapper selecting the already-installed Command Line
Tools. No license was accepted and the application was not restarted.

## Hosted smoke

`tool/deploy/quality_smoke.mjs` creates three isolated accounts in this invocation
and cleans only those accounts through the existing lifecycle. It never logs
credentials, user answers, captions or messages. Project identity is guarded.

**11 passed / 0 failed:** three Today activities in one request; stable shared
assignments; five quiz items; Discuss history; partner chat; multiple reactions;
partner memory/caption/photo visibility; actual signed photo download with byte
count verification; outsider photo denial; two-way memory comments; outsider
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
registration cannot be certified. The deployed dispatch returns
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
Initial render pass: 11/11 BORDO and 11/11 GÜNEŞ. Today has all three cards above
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
stable timestamp/id paging. Existing five-tab IndexedStack preserves state;
no per-tab-switch eager network fetch was introduced. These are bounded-work
improvements; no physical-device frame-time benchmark is claimed.
