<h1 align="center">Atcha</h1>

<p align="center">
  <em>A quiet app for two: one question a day, answered apart and opened together.</em>
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.47-5B1D3A?style=flat-square&logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.13-5B1D3A?style=flat-square&logo=dart&logoColor=white">
  <img alt="Supabase" src="https://img.shields.io/badge/Supabase-Postgres%20%2B%20RLS-5B1D3A?style=flat-square&logo=supabase&logoColor=white">
  <img alt="State" src="https://img.shields.io/badge/State-Riverpod%203-5B1D3A?style=flat-square">
  <img alt="Platforms" src="https://img.shields.io/badge/iOS%20%C2%B7%20Android-1.4.0-E0A02B?style=flat-square">
</p>

<p align="center">
  <img alt="Atcha: the question of the day, the two envelopes and the finished day, in both looks" src="docs/media/hero.webp" width="100%">
</p>

> **Co-authorship and disclosure.** Atcha is the work of one person and an AI model, and this is stated first so that
> nobody has to infer it.
>
> | Who | What |
> | :-- | :-- |
> | **Mehmet Selman Yılmaz** | The product: what it is for, what goes in and what comes out, the design direction, the couple the characters are drawn from, testing on real phones, every release decision. |
> | **Claude (Anthropic)** | Most of the code, SQL, tests and documentation, and the drafts of the Turkish content, written to that direction and revised after review. |
> | **Gemini (Google)** | The character illustrations and object art, generated from the author's briefs, then selected and cut out. |
>
> More than four in five commits carry a `Co-Authored-By: Claude` line, and some are authored by the model outright; the
> history is left as it was. The content scores mentioned below come from model reviewers, not from a user study.

---

## Contents

- [The app](#the-app) · [The day](#the-day) · [Warm-ups and journeys](#warm-ups-and-journeys) · [What stays](#what-stays)
- [Design](#design) · [Architecture](#architecture) · [Types that do the work](#types-that-do-the-work)
- [Engineering notes](#engineering-notes) · [Object pooling](#object-pooling-and-what-is-used-instead) · [Security](#security)
- [Verification](#verification) · [Running it](#running-it) · [Project layout](#project-layout)

---

## The app

Two phones, one couple. Each partner answers the day's question alone. Neither can read the other's answer until both
have written one; then each sees their own answer first, the partner's under it, and a conversation can start
from there.

<p align="center">
  <img alt="Two envelopes open: your own answer first, then your partner's" src="docs/media/reveal.gif" width="300">
</p>

That single rule shapes the whole product. It is not a courtesy of the interface: the database refuses to hand the row
over any earlier ([how](#the-reveal-rule-lives-in-the-database)).

The interface is Turkish, so the screens below are too.

## The day

One card holds the day and walks through it: a short warm-up, the question, the two answers.

<p align="center">
  <img alt="One card, your own words, then both answers" src="docs/media/day.webp" width="100%">
</p>

| State | What the card says |
| :-- | :-- |
| Nobody answered | The warm-up first, the question in a lighter ink beneath it |
| You answered | Your words, still yours to edit |
| Both answered | Two envelopes and one button |
| Opened | Both answers, reactions, and the way into the conversation |

## Warm-ups and journeys

A warm-up never asks for an essay. **Merdiven** has you put four things in order, **Fark Ettim** has you give your partner
one to five hearts, and the two results open next to each other. A **Yolculuk** happens away from the screen: one of you
imitates, retells or plays a part out loud, and the phone only asks afterwards how it went.

<p align="center">
  <img alt="Merdiven: four options climb the ladder" src="docs/media/ladder.gif" width="32%">
  <img alt="Fark Ettim: hearts for the other" src="docs/media/hearts.gif" width="32%">
  <img alt="A spoken journey: prepare, speak, reflect" src="docs/media/journey.gif" width="32%">
</p>

<p align="center"><sub>Merdiven &nbsp;·&nbsp; Fark Ettim &nbsp;·&nbsp; a spoken journey</sub></p>

**Keşfet** keeps the topics. Every suggestion can say why it was picked, and a topic shows how far the two of you have
come in it, as a stage rather than a score.

<p align="center">
  <img alt="Explore, a topic, a result" src="docs/media/explore.webp" width="100%">
</p>

## What stays

<p align="center">
  <img alt="Memories, the time capsule and the couple's own page" src="docs/media/keep.webp" width="100%">
</p>

---

## Design

Two looks over one layout: **Bordo** for the evening, **Güneş** for the day.

<p align="center">
  <img alt="The same screen in Bordo and Güneş" src="docs/media/themes.webp" width="100%">
</p>

| Principle | Where to see it |
| :-- | :-- |
| **Space** | One card on a day, with the canvas left empty around it |
| **Emphasis** | One filled button per screen; every other action is a line of text |
| **Emotion** | The same two characters react to what the screen is about, and never sit on top of the words |
| **Geometry** | Arch, circle and paper card; the same three shapes carry every scene |
| **Contrast** | Dark ink on paper, paper on wine; the pairs are computed by `tool/design/contrast.py` |
| **Unity** | Colour, type and spacing come from one token set, in both looks |
| **Hierarchy** | Serif for what is said, sans for what is done, small capitals for where you are |
| **Rhythm** | The same step from header to card to action on every tab |
| **Theme** | Washi tape, stitching and envelopes: things two people keep in a box |

Text scales to 200 %, and the widget tests lay the main screens out at that size on a small phone.

---

## Architecture

```mermaid
%%{init: {"theme": "base", "themeVariables": {"primaryColor": "#F7E9DC", "primaryTextColor": "#3A0F22", "primaryBorderColor": "#5B1D3A", "lineColor": "#8A5A6C", "clusterBkg": "#FFF8EC", "clusterBorder": "#E0A02B", "edgeLabelBackground": "#FFF8EC"}}}%%
flowchart TB
  subgraph phone["Phone · Flutter"]
    UI["presentation<br/>screens, widgets"] --> N["Riverpod providers"]
    N --> R["data<br/>repositories"]
    N --> D["domain<br/>immutable models, pure rules"]
    R --> O["Outbox<br/>persistent, idempotent writes"]
  end
  subgraph supabase["Supabase"]
    RPC["RPCs<br/>validate and decide"] --> PG[("Postgres<br/>row-level security")]
    PG --> P["couple_pulse<br/>'something changed'"]
    PG --> CRON["pg_cron"] --> E["Edge Functions<br/>push, media cleanup"]
  end
  R -- read --> PG
  O -- write --> RPC
  P -- "Realtime · topic only" --> N
  E -- FCM --> phone
```

| Area | Decision | Why |
| :-- | :-- | :-- |
| Backend | Postgres with row-level security | "Visible only when both rows exist" is one policy in SQL and a fragile convention anywhere else |
| Shared state | Server decides, client asks | Two phones act on the same row; if either decided, they could disagree |
| State | Riverpod 3, no code generation | Every repository is a provider, so a test swaps the backend with one override |
| Features | `data` / `domain` / `presentation` per feature | Pure rules stay testable without a widget or a network |
| Realtime | Signals carry a topic, never content | The phone re-reads through the same policies, so a channel has nothing to leak |

### The reveal rule lives in the database

```sql
create policy answers_read on public.answers for select to authenticated
  using (
    public.is_couple_member(couple_id)
    and (user_id = auth.uid() or public.is_item_revealed(item_id))
  );
```

A modified client, a replayed request or a bug in a widget all meet the same answer: no row.

---

## Types that do the work

**Sealed hierarchies.** An answer is text, a choice, a scale, a rank or a person. `AnswerValue` is sealed, so a screen that
forgets one of them does not compile. `AppFailure` is sealed for the same reason: raw exception text never reaches a
screen, because the only way out of the data layer is a failure that has a sentence.

```dart
sealed class AnswerValue { … }
final class TextAnswer   extends AnswerValue { … }
final class RankAnswer   extends AnswerValue { … }
```

**Interfaces where the world is.** Repositories, Realtime sources and the clock are interfaces or providers. The app gets
the Supabase version, the tests get an in-memory one, and a build without a backend gets a silent one
(`SilentPulseSource`) that keeps the feature working without live updates.

**Encapsulated lifetimes.** `BroadcastChannels` is the only class that opens a phone-to-phone channel. A screen asks for a
stream; it can neither open a channel twice nor close one that another screen still uses.

---

## Engineering notes

**Writes survive everything.** An answer goes into a persistent queue before it goes to the network. The queue retries with
exponential backoff (2 s doubling, capped at 5 min), survives a restart, and stops on a refusal that a retry cannot fix.
Each entry carries its own id and the server ignores a repeated one, so a double tap, a retry and a lost reply all end in
one answer.

**Races are settled by a lock, not by luck.** Functions that create something for a couple take a transaction-level advisory
lock or a `for update` row lock first. Two phones tapping at once get one game, one round, one result.

**Measured before changed.** The conversation list was the largest consumer of database time in production. Both causes were
the shape of the query, not a missing index: one helper ran twice per row, and one ran per row when once per call was
enough. Same output, about three times faster (≈ 500 ms to ≈ 170 ms for the busiest couple). The method is in
[`docs/ENGINEERING.md`](docs/ENGINEERING.md).

**Content is tested like code.** Questions, warm-ups and journeys are rows with rules: no repeats across games, no commands,
no banned wording, every one scored by a calibrated panel of model reviewers and dropped below the bar. The rules run in CI.

### Object pooling, and what is used instead

There is **no general object pool** in Atcha, on purpose. A pool pays off when many short-lived objects are created every
frame, as in a match-three board. Here the profiler shows no such path, Dart's young-generation collector is built for
small widgets that die quickly, and a pool would only add state that can go stale.

The idea behind pooling, *keep the expensive thing and reuse it*, is used where something really is expensive:

| Expensive thing | What is reused | Where |
| :-- | :-- | :-- |
| Glows, blurred light and grain behind every screen | Painted once into a GPU image per look and size; at most six are kept, the least recently used is disposed | `design/components/backdrop.dart` |
| Decoded artwork | Six fixed decode widths, so neighbouring sizes share one bitmap (flyweight) | `design/art/atcha_artwork.dart` |
| Photos | Decoded at display size, kept in a 180 MB image cache, keyed by storage path rather than by expiring URL | `main.dart`, `features/memories` |
| Realtime channels | One per name, counted listeners, removed with the last one | `core/realtime/broadcast_channels.dart` |
| Long lists | Built lazily, so a row and its art exist only near the viewport | `*.builder` lists and slivers |
| Still layers under moving ones | `RepaintBoundary`, so an animation repaints itself and not the page | reveal, dock, celebrations |

---

## Security

- **The couple is the boundary.** Every shared row carries its couple, and the policies check *active* membership. Functions
  derive the couple from the session and never accept one from the client.
- **Nothing is executable by default.** `anon` can call none of the functions; internal helpers are revoked from clients.
- **"Missing" and "not yours" look the same.** Both answer `not_found`, so ids cannot be probed.
- **Analytics is a closed list.** Event names and property keys are whitelisted on both sides; what people write is never sent.
- **Photos lose their metadata** (location included) on the phone, before upload.
- **One feature is private to two accounts.** It sits behind a server-side allowlist enforced on the table itself, and its
  content is not in this repository; a clone builds and passes its tests with placeholder data.

The threat model, with the test behind each claim, is in [`docs/security.md`](docs/security.md).

---

## Verification

| Layer | What runs | Where |
| :-- | :-- | :-- |
| App | 1,927 unit, widget and golden tests | `flutter test` |
| Pixels | Goldens in both looks, on small and large phones and at 200 % text | same run, on macOS |
| Database | Every migration applied in order on PGlite, then the functions exercised as different users | `tool/v*/verify*.mjs` |
| Edge Functions | Type check, lint and tests on Deno | `supabase/functions` |
| Content | Rules over every line that ships | `tool/v120/build_q4.py --check` and the verifiers |
| Attacks | Cross-couple access, invite guessing, races, early reveal | `backend_test`, against a local stack (not part of CI) |

CI runs all but the pixel comparison and the last row on every push, without a single secret.

The pictures on this page are made the same way: stills are the goldens the suite compares, and the animations are captured
frame by frame from the real widgets.

```bash
flutter test --no-pub tool/readme/capture_test.dart   # frames
python3 tool/readme/compose.py                        # docs/media
```

---

## Running it

Flutter 3.47.5 or newer.

```bash
flutter pub get
flutter test
```

The app needs a Supabase project: apply `supabase/migrations`, then pass the public values.

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon key>
```

Release builds go through `tool/deploy/build_clients.sh`, which refuses a service-role key. A complete local backend is
described in [`tool/local_stack/README.md`](tool/local_stack/README.md), and the state of notifications on iOS in
[`docs/ios-notifications.md`](docs/ios-notifications.md).

---

## Project layout

```
lib/
  app/          entry, router, environment
  core/         outbox, realtime, analytics, clock, error mapping
  design/       tokens, type, components, art: the only place a colour lives
  features/     one folder per feature: data, domain, presentation
  l10n/         Turkish template and generated localizations
supabase/
  migrations/   schema, policies and functions, in order
  functions/    Deno edge functions
test/           unit, widget and golden tests, with in-memory fakes
backend_test/   integration and adversarial tests over HTTP
tool/           content builders, verifiers, deployment, this page's media
docs/           architecture, security, design system, research, release notes
```

| | |
| :-- | --: |
| Dart in `lib`, without generated code | ≈ 111,000 lines |
| Migrations | 144 |
| Journeys | 162 |
| Releases so far | [`CHANGELOG.md`](CHANGELOG.md) |

<sub>Inter and Fraunces are used under the SIL Open Font License; some small objects are Microsoft Fluent Emoji (MIT). Atcha is a personal project; no licence is granted for the
code, the content or the illustrations.</sub>
