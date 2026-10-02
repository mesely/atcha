# Product audit — concept vs build (2026-10-02, before the productization pass)

Source of the concept: `prompt.md`. Source of the build: the code at commit
`9dc171b`, plus rendered goldens of every screen (`test/features/*/goldens`).

Legend for "UI quality": **0** missing · **1** wireframe (text in rectangles,
generic controls, no imagery) · **2** functional but plain · **3** good ·
**4** finished.

| Concept (prompt.md) | Backend | UI | UI quality | Missing interaction | Missing visual layer | Action |
|---|---|---|---|---|---|---|
| Visual identity | n/a | monochrome tokens, Instrument Serif/Sans everywhere | 1 | n/a | Burgundy palette, typography, icons, imagery, depth, motion are all missing | **Rebuild the design system**: wine palette, Inter, Phosphor, art assets, motion primitives |
| Welcome / onboarding story | n/a | one screen with the logo + 2 buttons, then forms | 1 | There is no story of how the daily loop works | No illustration or emotional imagery | Story carousel with original art, then auth |
| Sign-in / OTP | GoTrue | plain forms | 2 | ok | Brand presence | Restyle and add a branded backdrop |
| Partner connection | invites, preview, accept | tabs + a code box | 2 | ok | No sense of two people joining; own-code message styled as an error | Pair visual (two circles), share card, a celebration moment on connect |
| Today: daily ritual | `get_today`, reveal RLS, reactions, notes | card + button, 7 states | 1–2 | No reveal ceremony, no conversation starter, no "save" | Paper card, avatars, anticipation, reveal motion | **Hero redesign** with reveal ceremony, reactions, a talk prompt, save |
| Today: rotation of daily formats | daily pool is 59 text / 6 choice / 5 scale; `activity_items.allow_prediction` exists | renders formats generically | 1 | Every day looks the same | Format identity (WYR, check-in, prediction, memory prompt) | Backend: add daily formats + `presentation` kind. UI: per-kind hero |
| Today: supporting modules | open games, important dates, memories | "2 açık soru" link only | 1 | There is no "what else can we do" | — | Modules: game turn waiting, upcoming date, "on this day", a guide suggestion |
| Play: game families (8 in the concept, 7 seeded with 356 questions) | `play_catalog`, `start_game`, `get_session` | one family list; every round is the same composer | 1 | No per-family interaction; no family identity | Icons, art, color worlds, transitions | **Distinct round UIs** per family (WYR split, This/That swipe, Who-more avatars, red/green flags, predict two-step) |
| Play: results | `item_outcome`, judge, reactions | list of rows | 1–2 | No reveal, no per-item reactions | Reveal motion, celebration, avatars | Results as a card-by-card reveal deck + summary |
| Content packs discovery (16 packs) | packs exist; only listed inside a game | none | 0 | No browsing by theme | — | **Theme browser** (pack cards with art) → pick a game for the theme |
| Guided relationship content | none | none | 0 | — | — | **New**: guides (conversations, appreciation, repair, rituals) built on the activity engine |
| Post-reveal conversation layer | `react(kind, note)` (4 kinds + note) | reaction bar on Today only | 2 | No talk prompt; no save; no reactions in games | — | Talk prompts, save reveal (new table), reactions on game items |
| Saved answers | none | none | 0 | — | — | **New** `saved_items` (couple-scoped, revealed only) → shown in Biz |
| Biz: couple space | `timeline`, `insights`, milestones | day counter + text list | 1–2 | Not a "story"; memories are rows | Photos, editorial layout, milestones as moments | **Editorial history**: hero, upcoming, memories gallery, insights, saved, timeline |
| Insights | `insights(month)` counts, top pack, same-choice, predictions | 4 text lines | 1 | — | Visual stat moments | Richer descriptive insights (per theme agree/surprise, learned count) + visuals |
| Memories | full CRUD, storage, EXIF strip, signed URLs | editor/detail functional | 2 | No photo viewer, no gallery | Photo-led layout, transitions | Gallery grid, full-screen viewer (pinch/swipe), editorial detail |
| Important dates | table + RPC-free RLS writes | list + sheet | 2 | ok | Calendar visuals, countdown, iconography | Countdown hero, grouped months, kind art |
| Date ideas (41) | tags, budget, saved | chips + text cards | 1 | ok | No imagery, no icons | Category art (3D objects), varied cards, saved shelf |
| Premium | verified purchases, coordinator | checklist + plan rows | 1 | ok | No value storytelling | Real paywall: hero art, feature previews, plan cards, trust/legal |
| Settings | prefs, consent, export, unlink, delete | list | 2 | No avatar upload (backend + storage policy exist) | Profile/couple header, icons | Header with avatars (upload), grouped sections |
| Partner avatars | `profiles.avatar_path` + `avatars` bucket policies | initials only; "Sen" initial bug | 1 | Can't set a photo | — | Avatar upload + signed display everywhere |
| Notifications | outbox, push routing, prefs | prefs list, first-reveal prompt | 2 | ok | Prompt art | Restyle |
| Custom questions (premium in concept) | none | none | 0 | — | — | Stretch: "Kendi sorunu sor" (if time allows) |
| Empty / loading / error states | n/a | EmptyState with text | 1 | — | Illustration | Art-backed empty states everywhere |
| Motion / haptics | n/a | minimal | 1 | — | — | flutter_animate primitives, haptics on meaningful moments, reduced-motion support |
| Web layout | n/a | stretched phone column | 1 | — | — | Max widths, wide-screen layouts for galleries/hubs |

## What is already good and must not regress

The security model (couple boundary, reveal RLS, O-11 private flirty consent,
storage isolation, signed URLs, EXIF stripping, server-verified purchases,
queued launch purchases, entitlement refresh, export isolation, typed
confirmations), the offline outbox, the analytics whitelist, the Turkish
copy rules, and the test suites (582 Flutter, 178 backend, 85 Deno, 17 E2E).
