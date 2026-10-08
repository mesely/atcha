# Atcha quality pass — 2026-10-08

The app changes and production backend are implemented. The release APK uses
version **1.0.2+3**. **Firebase configuration is the remaining external blocker:**
the server lacks `FCM_SERVICE_ACCOUNT_JSON`, and the client lacks Firebase app
configuration. Notification delivery to a real device is not certified.

## A. Today

Exactly three compact invitations share the initial phone viewport at normal
text size: the main question, a five-item quiz, and a five-item game. Quiz and
game can open before the question, in any order. Both partners receive stable
server assignments for their couple/day. Own-answer, partner-answer and completed
states remain distinct. The question uses blush paper in BORDO and cream in GÜNEŞ;
quiz and game use existing Atcha artwork and quiet themed surfaces. At 2× text,
all three remain available through scrolling.

![Today in both themes](today-themes.jpg)

## B. Explore

Removed content-count badges, the duplicate theme-selection shelf and the daily
pending queue. Explore keeps quiz/game families, guides, ideas and asking a
question. It does not gate or replace Today. Current catalog fixtures now follow
the deployed five-family taxonomy rather than the old merged families.

## C. Round UX

Structured answers auto-advance after 230 ms. Text answers submit explicitly.
Previous restores the selected/typed answer and permits an edit before reveal.
Skip advances without forging an answer. A round with unanswered items asks once
whether to finish with skips; an all-answered round completes immediately without
an extra confirmation. Skips are stored separately and never reveal a partner's
unanswered-to item. Offline answers retain the existing durable outbox.

## D. Discuss

**Root cause:** production stopped at migration `20261005000200`; committed
`20261008000100_simplify.sql` was not deployed. Today’s combined RPC, discussion
RPCs/tables and multiple-emoji reactions were therefore missing.

Deployed 001–004, secured contextual messaging and retries, and connected the
client to activity/memory discussions. History supports both existing and new
activities. All **6 legacy reaction notes migrated to messages** without deleting
their originals. The initial thread reads the newest 40 messages; older pages
use timestamp/id cursors. Refresh retains older loaded pages even when many
messages share one timestamp. Loading older messages preserves reading position.
Failed sends remain visible and retry with the same client id; sent messages do
not retry. Emoji mutations roll back on failure; multiple distinct emoji remain
supported.

## E. Memories

The gallery reads 30 rows per page with a stable date/id cursor. Covers use
bounded decoding and batched URL signing, cached for 45 minutes against a one-hour
URL lifetime. Cache entries invalidate across account/couple changes, and stale
page responses cannot restore a previous couple's data. Memory detail includes
shared comments using the same contextual chat system. Photo, title, caption,
creator and date remain intact. Warm theme surfaces replace stark white paper.
Existing production memories and media counts are unchanged.

## F. Biz

Kept avatars, the shared day count and Upcoming. Removed the distant anniversary
countdown from the hero. Upcoming uses small month chips and date typography;
large repetitive rendered emoji objects are removed. The memory and Premium links
use existing Atcha artwork; settings and insights use the icon system. Large-text
section actions move below their headings to avoid splitting a heading mid-word.

## G. Notifications

Server-side recipients cover partner answers, contextual messages, new memories,
memory comments, reactions and important dates. Preferences include daily
reminders, partner answers, messages, memories, reactions and important days.
New-user reminders default on; existing explicit opt-outs are retained.

Unanswered users receive idempotent two-hour slots at 10/12/14/16/18/20 in their
couple timezone. The 20:00 slot enters the final-four-hours urgency state before
the daily question expires at midnight. Own answering cancels own pending
reminders; partner answering does not. Dispatch rechecks membership, preferences,
completion and expiry, uses leases and bounded retries, and distinguishes sent,
no-token, invalid-token and failed outcomes. Reminder TTL is zero to prevent
late backlogs. Deep links include daily question, activity threads and guide sessions,
memory detail and memory comments. Explicit sign-out revokes/rotates the device
token.

Four existing cron jobs are active. Their missing Vault secret/function URL
wiring is repaired. The deployed dispatcher’s authenticated hosted check returns
**503 `fcm_not_configured` before claiming**, preserving pending notifications.

Android and iOS both use scheduled urgent pushes. No persistent Android countdown
or iOS Live Activity was added; an existing robust lifecycle/device configuration
was unavailable for safe validation. OS permission, real delivery and dismissal
on physical devices remain unverified pending Firebase credentials. The APK has
registration compiled on but cannot initialize Firebase without its public app
configuration. This is not a fully verified push release.

## H. Visual assets

Reused existing question/family, shared-history, memory, Premium and Important
Days artwork. No assets were regenerated or deleted. [Inventory](../ASSET_INVENTORY.md)
records usage decisions and existing files. [Asset gaps](../ASSET_GAPS.md) lists
one P1 guide introduction concept and one P2 memory-conversation concept, with
sizes, aspect ratios, transparency, both themes and motion guidance. No P0 asset
is missing. User-selected reaction emoji remain intentional.

## I. Performance

Bounded memory reads (500 → 30), thread bootstrap (300 → 40), stable paging,
batched visible-photo signing, cached URLs, device-sized image decoding and
preserved tab state reduce work. Today loads question/quiz/game in one RPC.
Round submissions retain local state and avoid a per-item full reload. No new
physical-device frame-time benchmark or measured FPS claim is made.

## J. Data safety

Production before/after: **63 answers, 2 memories, 15 media rows, 2 couples,
1 important date**, unchanged. Six existing note messages are migrated, originals
retained. Existing predictions are preserved; premium and relationship lifecycle
contracts remain in the backend regression suite. All production migrations are
additive/replacing functions rather than resets or table truncations. No existing
user/couple was used for smoke mutations. Three temporary smoke accounts and their
newly created data were cleaned through the existing account lifecycle.

## K. Tests

| Final check | Passed | Failed | Skipped |
|---|---:|---:|---:|
| Flutter current unit/widget suite | 688 | 0 | 0 |
| Backend through migration 004 | 262 | 0 | 6 |
| Deno Edge suite | 86 | 0 | 0 |
| Hosted production smoke | 11 | 0 | 0 |
| Final screen captures: 11 surfaces × 2 phones × 2 themes × 2 text scales | 88 | 0 | 0 |
| Focused final header/accessibility checks | 21 | 0 | 0 |

Analyzer: **0 issues**. The 145 contrast tests are included in the Flutter count.
The six backend skips require real Storage HTTP: four phase4 object/path/unlink/
avatar access checks and two phase5 avatar upload/cleanup checks. Hosted smoke
supplements photo/chat paths, but does not certify every skipped avatar lifecycle.
Linux reference goldens are explicitly excluded on this Mac and not counted as
passes. The final complete suites have no remaining product-test failures.
A disk-exhausted run and an incorrect test-file invocation were corrected and
rerun; neither is represented as a passing verification.

Details and reproduction commands: [VALIDATION.md](VALIDATION.md).

## L. Production

Project `fbjmfrfafdmpanbmjhlj`: migrations **20261008000100, 00200, 00300, 00400**
are installed. Final **push-dispatch** function deployment is confirmed. All four
cron jobs and both Vault wiring entries are present. Hosted smoke **11/11** tests
Today, stable assignment, quiz size, history, partner chat, multiple reactions,
memory/photo metadata, real signed photo download, outsider photo denial,
two-way memory comments and outsider chat denial. A separate fresh database
replayed the complete migration chain through 004 and seed.

Sanitized production evidence is in [evidence](evidence/production-status.json).

## M. APK

Artifact: `build/app/outputs/flutter-apk/app-release.apk`.
Package `app.atcha.atcha`, version **1.0.2+3**. Final size **79,076,622 bytes (79.08 MB)**. SHA-256,
certificate fingerprint and verification status are recorded in
[evidence/release-apk.json](evidence/release-apk.json). Existing release keystore
is retained; no signing key was created. Release byte inspection checks the
production backend and absence of local/test sign-in markers or service-role
credentials. Physical-device install and Firebase delivery remain unverified.

## N. Git and checkpoint

Canonical branch: **claude/funny-davinci-32y33k**, remote `origin` / `mesely/atcha`.
Backend commit **8ca6d56** is pushed. Client release commit: **ef2cb08**.
The following documentation checkpoint records these results; final remote HEAD
is verified equal to local HEAD after push. `PROGRESS.md` carries the remaining
Firebase configuration/device-verification steps. No force push or history rewrite.

Visual review: [BORDO](review-red.jpg), [GÜNEŞ](review-yellow.jpg).
