# Atcha HS 1.0.8 — performance

Measured in **profile mode** on the Android emulator `atcha_api35` (API 35,
arm64, software GPU = SwiftShader) against the local Docker test stack
(`tool/local_stack/docker.sh start`, seeded couple, 10.0.2.2). **No physical
Android phone was connected**, so nothing here is a real-device number: the
emulator renders in software, so frame times are pessimistic and only
comparisons between two builds are meaningful. Server numbers are from a real
Postgres 15 (Docker) with a synthetic busy couple (120 activities, 720
messages), not from production (a production timing query was not allowed from
this session).

## Cold start (profile, authenticated, warm disk)

| Metric | Before (1.0.7 code) | After |
|---|---|---|
| `am start -W` TotalTime (splash window up) | 2.2 – 2.9 s (5 runs) | see below |
| First Flutter frame with content | ≈ 4.2 s (screen capture every 0.3 s) | see below |
| Bugün cards on screen | ≈ 5.4 s (5 runs: 5.36 – 6.13 s, ± 0.5 s polling) | see below |
| Memory (PSS, after sign-in and Bugün) | 163 MB total (Java 12 MB, native 40 MB, code 31 MB) | see below |

The 1.0.7 notes measured the same emulator at 3.3 – 5.5 s; the numbers agree.
`Supabase.initialize` does not wait for the network (the stored session is set
at once), so the time before the first frame is the platform start plus the
Dart isolate, not a request.

## What the first seconds ask the server (Kong access log, one cold start)

Before: 15 requests — `get_session_state`, `my_entitlement` ×2, `inbox_unread_count`,
`my_inbox`, `weekly_overview` ×3, `get_today_all`, two avatar links (sign + get ×2),
and a profile `PATCH` (time zone). Two of them were pure repeats:

- `my_entitlement` asked again whenever the session object was refreshed (name,
  photo, time zone) although only user and couple decide the answer.
- `weekly_overview` was read three times at start because the widget sync and
  Biz's own provider both depend on Today's payload and on two pulses, and the
  widget sync read it at once.

## Fixes (top three) and their effect

1. **Entitlement ignores session refreshes** (`entitlement_repository.dart`):
   watches only user id and couple id. One request fewer at start; also no
   flicker of locks when the session refreshes.
2. **The widget sync reads the week after the app has started**
   (`widget_sync.dart`): the week's numbers only matter to the home-screen
   snapshot, so the listener attaches after the 8-second quiet period that
   already guards drawing. Today's request goes first; `weekly_overview` drops
   from 3 requests to 1 at start (Biz still reads it itself when opened).
3. **Bugün round cards never leave their second line bare** and the summary line
   has a fallback (cosmetic, but it removes a layout jump when a round could not
   be prepared).

Measured after: see "After" column above and the request list below.

## Conversation history (`discussion_history`, reference 139 – 171 ms in production)

Local Postgres 15, synthetic couple with 120 activities and 720 messages, 30
rows returned:

| Part | Cost |
|---|---|
| Set-based selection (which 30 rows, newest first) | 1.2 ms |
| 30 × `discussion_row` (summary, last message, counts, answers, reactions, progress, recency) | ≈ 45 ms (≈ 1.5 ms per row) |
| of which `activity_progress` / `activity_recency` / `item_answers_json` | ≈ 0.35 ms each per row |

The set-based part is already negligible; the cost is the per-row helpers. I
tried collapsing the five separate message scans in `discussion_row` into one
aggregate (output verified identical on 120 rows) and it made **no measurable
difference** (38 – 42 ms before, 37 – 40 ms after), so it was not shipped. The
real lever would be storing "last event" on the activity row (a trigger-kept
column), which is a schema change and is left for a later release.

## Scroll smoothness

Not measurable on this setup: Android's frame statistics (`gfxinfo`,
SurfaceFlinger latency) report nothing for a Flutter `SurfaceView` on the
software-rendered emulator. Needs a physical phone with a profile build and the
DevTools timeline. Listed in PROGRESS.md for the first real-device session.

## Home-screen widgets

The drawing rules are unchanged from 1.0.7 (30/31): nothing is drawn in the
first 8 seconds, only widget kinds that are on the home screen are drawn, and
only when what they show changed (a signature per kind). 1.0.8 adds that the
week's numbers are not even requested before those 8 seconds. Not run on a real
phone (none connected); the emulator's launcher widgets were not added in this
session.
