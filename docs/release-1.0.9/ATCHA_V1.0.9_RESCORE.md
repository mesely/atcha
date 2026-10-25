# Atcha 1.0.9: what shipped, the rescore, and what moves to 1.1

Date: 25 Oct 2026. Branch `claude/atcha-1.0.8`, build 1.0.9 (33).
Method: the same rubric, weights and renormalisation as
`ATCHA_V1.0.9_COMPETITIVE_AUDIT.md` §8–§10. Paired is unchanged (17 screenshots,
same scores). Atcha is scored on the **implemented** app: widget renders, goldens,
tests and the production schema. It was **not** measured in the field: no device
run against the couple's data, no 14-day outcome checks (§27.3 of the audit is
still to be run). Scores are judgement, rounded, and 2–3 points is noise.

## 1. What shipped

**Core loop (Bugün).**
- One focal paper: the next undone thing, with both partners' faces and a check
  each; finished items collapse; the question is no longer last.
- Partner state is a first-class object: left face = you, right = partner,
  check = answered, dashed ring = not yet, glow = here now.
- **Günün hâli**: five one-tap states, an optional need, one-tap replies
  (Buradayım / Bu akşam / ♥). Ambient, optional, gone at midnight, no reminders.
- **Şu an buradayız**: Realtime Presence only (one channel per couple, foreground
  only, nothing stored, no last-seen). Coarse: "Hilal şu an burada", and which
  shared thing is open. A device switch ("Buradayken göster") turns it off both
  ways. **Birlikte açın**: when you are both on the same sealed item one tap
  reveals it on both phones; the broadcast carries no content.
- **Optional note on an answer** (Kaç Kalp, Quiz, O mu Bu mu, Green/Red Flag,
  every choice-based round, and the daily question). The note is a column of
  `answers`, so it stays behind the existing reveal rule: not in RLS reads, not in
  any JSON builder, not in a push body, until both have answered. After the
  reveal it sits under each person's answer and seeds the thread.
- **Bu akşam konuşalım**: on a revealed thread, one tap carries it to tonight
  (max three open; only revealed things; never carries an answer). It shows on
  Bugün and pinned in Konuş; "Konuştuk" closes it. An iOS local reminder fires at
  the couple's usual hour while one is open.

**Konuş.** Rows carry context: tinted thumbnail, full title, the last line said
("Sen: …"), both faces, an unread dot. Pins above the history: **Bu akşam** and
**Sıra sende**. Filters include Okunmamış. Threads announce presence and show
"X şu an burada".

**Keşfet.** A title and a lead line; "Kısa bir şey" first (quick quizzes and
rounds), then topics, then a band of its own, **Birlikte vaktiniz varsa** (weekly
game, journeys, date ideas, capsule, year, saved), then Ask. Layer 3 stays out of
the core loop and Bugün offers one deep entry only once the day is done: the
anniversary week → time capsule, 20 Dec–15 Jan → Bizim yılımız, a weekend or
evening → Keşfet's deep band.

**Biz.** The empty first-screen band is gone; Biz flows and shows the together
strip (faces, here-now). Geçmiş is **not** merged into Biz: it stays its own tab.

**Notifications as a scarce channel (server).**
- Quiet kinds (`game_started` and similar) are inbox-only; nothing is pushed to
  someone who is in the app right now; turns and results from one sitting are
  bundled; medium/low pushes cap at 3 a day; Günün hâli is at most one quiet push a
  day; the ritual reminder follows the hour the person actually answers.
- New skip reasons are recorded (`skipped_quiet`, `_present`, `_bundled`,
  `_budget`), so the effect is measurable.

**iOS without a paid Apple account.** Not a dependency. iOS gets: Realtime
presence, refresh-on-open, the inbox, an app-icon badge for what waits for you,
local reminders (ritual hour, tonight). Android keeps remote push.

## 2. Custom art

New for 1.0.9, generated with Gemini in the owner's browser, in both themes,
keyed and registered through the existing pipeline (`tool/v108/art/build_art.py`,
sources in `art_sources/v109/`):

| Asset | Where |
|---|---|
| `tonight` (frosted moon beside a candle) | Bugün tonight card, Konuş "Bu akşam" |
| `time_together` (frosted hourglass and an old key) | Keşfet "Birlikte vaktiniz varsa" |

Mood states are painted spheres (code, both themes, no asset). Everything else
reuses the existing glass-object library. Remaining generic spots (some
Material-style icons on small list rows) are standard functional icons by
design; the prominent decorative slots now use Atcha's own art.

## 3. Data

One additive migration, `20261025005700_v109_core.sql`, applied to production on
25 Oct 2026 (after PGlite, and a read-only check that every existing outbox kind,
delivery status and analytics event name fits the new constraints):
`answers.note`; `daily_moods`, `talk_topics` (couple RLS, writes only through
RPCs); `set_answer_note`, `set_daily_mood`, `reply_daily_mood`, `mark_talk_topic`,
`finish_talk_topic`, `konus_pins`; wrappers over `get_today_all`, `discussion_row`,
`discussion_history`, `claim_notifications`; push budget functions;
`notification_prefs.reminder_auto`. `submit_answer` keeps its old signature in
effect (`p_note` defaults to null), so 1.0.8 phones keep working. `push-dispatch`
was redeployed. No existing row was changed.

## 4. Rescore

### UI/UX (22 criteria, weights as in §8, rows 10 and 21 left out)

| Criterion | W | Paired | Atcha 1.0.8 | **Atcha 1.0.9** |
|---|---:|---:|---:|---:|
| Partner presence and shared state | 8 | 82 | 55 | **74** |
| Creating and sustaining conversation | 8 | 80 | 68 | **76** |
| Daily return reason and habit UX | 8 | 80 | 60 | **66** |
| Mutuality and reciprocity | 6 | 74 | 74 | **76** |
| IA and navigation clarity | 6 | 76 | 64 | **67** |
| Visual hierarchy and scannability | 6 | 74 | 68 | **76** |
| Emotional warmth | 5 | 72 | 68 | **74** |
| Feature coherence vs overload | 5 | 68 | 52 | **62** |
| Imagery and illustration | 5 | 80 | 64 | **67** |
| Progression and reward feedback | 4 | 72 | 68 | **72** |
| Cognitive load, progressive disclosure | 4 | 68 | 72 | **74** |
| Information scent | 4 | 64 | 62 | **68** |
| Brand distinctiveness | 4 | 68 | 80 | 80 |
| Private, personal feel | 3 | 66 | 74 | 74 |
| Colour system, contrast | 3 | 76 | 62 | 62 |
| Typography and rhythm | 3 | 74 | 80 | 80 |
| Polish and consistency | 3 | 77 | 75 | **76** |
| Fitts, one-handed use | 3 | 74 | 76 | 76 |
| Screen economy and density | 3 | 66 | 60 | **66** |
| Accessibility | 2 | 62 | 82 | 82 |
| **Weighted** | | **74** | **67** | **72** |

### Design principles (average of the 20 in §9)

| | Paired | Atcha 1.0.8 | **Atcha 1.0.9** |
|---|---:|---:|---:|
| Average | 73 | 73 | **75** |

Movers: hierarchy 72→78 (a real focal), balance 66→72, emphasis 70→76,
discoverability 58→66, emotional design 70→74, whitespace 66→70. Contrast barely
moved (64→66): family-tinted paper was not built.

### Product (weights as in §10)

| Dimension | W | Paired | Atcha 1.0.8 | **Atcha 1.0.9** |
|---|---:|---:|---:|---:|
| Relationship value | 16 | 74 | 70 | **76** |
| Retention / daily loop | 14 | 80 | 58 | **64** |
| Partner interaction and presence | 12 | 78 | 62 | **78** |
| Content quality and depth | 12 | 80 | 70 | 70 |
| Feature coherence | 9 | 68 | 50 | **60** |
| Long-term usefulness | 9 | 66 | 72 | 72 |
| Emotional resonance | 8 | 74 | 68 | **74** |
| Personalisation, cultural fit | 7 | 60 | 80 | 80 |
| Differentiation | 6 | 60 | 66 | **72** |
| Trust, privacy, fairness | 4 | 55 | 80 | 80 |
| Polish and reliability | 3 | 80 | 70 | 70 |
| **Weighted** | | **72** | **66** | **72** |

### Overall (45 % UI/UX + 55 % product)

| | Paired | Atcha 1.0.8 | **Atcha 1.0.9** |
|---|---:|---:|---:|
| UI/UX | 74 | 67 | **72** |
| Design principles | 73 | 73 | **75** |
| Product | 72 | 66 | **72** |
| **Overall** | **73** | **66** | **72** |

**Honest reading.** Atcha is no longer clearly behind: product is level, design
principles lead, UI/UX trails by about two points, overall by one. The audit
projected 74 / 73 / 73. This lands slightly under because three projected
contributors were set aside by decision (Geçmiş merge, family-tinted paper,
iOS remote push) and one is unproven (the retention mechanism).

**Where Atcha wins:** privacy and fairness (+25), cultural fit and seven
languages (+20), accessibility (+20), brand (+12), sealed reveal with a sealed
note (Paired has no equivalent), context-carrying conversation (a thread knows
what each of you answered, what you noted and what you saved for tonight),
presence that is deliberately coarse and opt-out, long-term history.

**Where Paired wins:** retention strength (a streak is a stronger hook than a
no-loss rhythm, by design), content breadth and expert framing, figure-ground
colour contrast, human imagery (faces and photos carry warmth better than glass
objects), and iOS reach (remote push and widget, which Atcha will not have).

## 5. Verification

- `flutter analyze`: no issues.
- Full suite: 1,244 passed; the only failures are the two `v108_test` year-share
  cases, which **fail on the pre-1.0.9 commit too** (pre-existing, not touched).
- Intentional golden changes (design improved, representative renders inspected):
  Bugün (22), answer (15), Keşfet (8 incl. the new hourglass art), Biz (11),
  Settings (1).
- Stale assertions updated for the intentional layout: `v107_lock_test` (removed
  round card), Biz compact-phone ("Yaklaşan" may now peek), Bugün menu and parity
  tests.
- New tests: `test/features/together/together_test.dart` (state, tonight topics,
  presence stack, mood strip, note sheet, "Konuştuk").
- Server: PGlite v105/v108/v109 (note sealing in RLS and payloads, mood RLS, tonight
  only for revealed items, push budget); Deno 99.
- Not done: no device or simulator run against production, no Android/iOS
  builds or installs this round, no 14-day outcome measurement.

## 6. Deferred to 1.1

1. **Küçük jest**: a small act or thoughtful suggestion derived from the
   partner's own answers. Deferred for interpretation and personalisation
   complexity.
2. **Relationship intelligence and memory continuity**: past answer → later
   insight → relevant suggestion → action → new shared memory. Possibly the main
   long-term differentiator; needs its own consent and product decision.
3. Family-tinted paper and semantic art per game family (the contrast gap).
4. Outcome measurement: re-run the audit's read-only queries 14 days after both
   phones have 1.0.9; recruit 5–10 beta couples before any pruning.
5. "Then versus now" re-asks; screen lock.
6. Surface cross-navigation between Geçmiş, Biz and Konuş (links, not a merge).
7. Verify the 1.0.8/1.0.9 install and push-token refresh on both phones.

Not planned: Günün karesi (rejected), paid-Apple push, streaks or loss framing.

## 7. Known issues

- Pre-existing: `v108_test` "year: cards, a share that carries only figures".
- The Gemini share dialog was opened by mistake during asset download; no link
  was kept or sent, and the dialog was closed (an unused link may exist in the
  owner's Gemini account; it can be deleted under Shared links).
