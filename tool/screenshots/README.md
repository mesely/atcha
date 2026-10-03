# Screenshot harness

Renders every major screen and state of the **real app** (`AtchaApp`, its
router, its providers) against in-memory fakes, on realistic devices, into
PNGs plus labeled contact sheets. It exists for the visual-critic loop:
change a screen, re-render its surface, look at the sheet.

- Tests: `screens_test/` (outside `test/`, so plain `flutter test` skips it).
- Output: `screenshots/` (gitignored, never committed).
- Scripts: `tool/screenshots/`.

## Run it

```sh
tool/screenshots/run.sh                      # every surface, phone devices (~2 min)
tool/screenshots/run.sh today                # one surface (~25 s incl. compile)
tool/screenshots/run.sh today answer         # several
SCREENS_DEVICES=full tool/screenshots/run.sh # all five devices
tool/screenshots/run.sh rounds -- --plain-name predict   # filter states
```

### The full sweep (all five devices, both themes)

```sh
tool/screenshots/sweep.sh                    # both themes, every surface, five devices
SWEEP_THEMES=yellow tool/screenshots/sweep.sh today
```

One `flutter test` process per surface, each under a timeout
(`SWEEP_TIMEOUT`, default 900 s); a surface that times out is retried one
device at a time. Every batch is a row in `screenshots/_sweep.md` (and
`screenshots/yellow/_sweep.md`): result, tests passed/failed, PNGs, time.
Exits non-zero if any batch failed or timed out. (Running every surface on
every device in one process grew until it stalled; batching fixed that.)

`run.sh` removes the surface's previous PNGs (unless you filter), runs
`flutter test --no-pub screens_test/<surface>_screens_test.dart`, then builds
the sheets. Plain `flutter test screens_test` (or one file) works too; then
run `python3 tool/screenshots/contact_sheet.py [surfaces…]` yourself.

Surfaces: `auth`, `onboarding`, `couple`, `today`, `answer`, `play`,
`rounds`, `us`, `memories`, `dates`, `premium`, `settings`, `global`. A file
`screens_test/<surface>_screens_test.dart` declares `surface('<surface>')`.

### Settings (environment variables or `--dart-define`)

| Variable | Values | Default |
|---|---|---|
| `SCREENS_DEVICES` | `phone` (iPhone 15 + Android 360), `full` (all five), or ids `iphone15,pixel8,android_small,web_narrow,web_desktop` | `phone` |
| `SCREENS_BRIGHTNESS` | `light`, `dark` (platform brightness) | `light` |
| `SCREENS_TEXT_SCALE` | e.g. `1.3`, `2` | `1` |
| `SCREENS_CHROME` | `0` to skip the painted status bar / home indicator | `1` |
| `SCREENS_OUT` | output directory | `<repo>/screenshots` |
| `SCREENS_CONCURRENCY` | `flutter test --concurrency` for `run.sh` | flutter's default |

### Devices

| id | logical size | real density | PNG scale | platform | safe area |
|---|---|---|---|---|---|
| `iphone15` | 393×852 | @3 | @2 | iOS | 59 top / 34 bottom, Dynamic Island |
| `pixel8` | 412×915 | @2.625 | @2 | Android | 32 / 24, punch hole |
| `android_small` | 360×780 | @2 | @2 | Android | 24 / 16 |
| `web_narrow` | 600×960 | @1 | @1 | macOS (browser) | none |
| `web_desktop` | 1440×900 | @1 | @1 | macOS (browser) | none |

Layout uses the logical size and the safe-area insets exactly as a phone
reports them; the status bar (frozen time 20:40, signal, battery) and the
home indicator are painted onto the PNG afterwards, in light or dark glyphs
picked from what the app drew underneath. They never affect layout, and
they make collisions with the system UI obvious.

## Output

```
screenshots/
  <surface>/<state>__<device>.png    the render
  <surface>/<state>__<device>.json   sidecar: route, note, size, problem
  _sheets/<surface>.png              phone contact sheet (+ <surface>-2.png …)
  _sheets/<surface>-web.png          browser sheet, full device set only
  index.md                           every PNG with route, note, problems
```

Phone sheets have four columns of 360 px wide shots and at most 12 shots
per page, so one image shows 8–12 screens legibly; a state's devices sit
next to each other. Browser sheets put one state per row: the 600 px
window in one column, the desktop in the other three. Each label shows the
state, the device and the note. A state whose render threw (an overflow, a
missing tap target, a provider reaching Supabase) gets a **red label and
frame** and its first error line, and the test fails, but the PNG is still
written so you can see what went wrong. Full-page shots are cut on the
sheet; the PNG has the whole page.

## How it works

- **The real app.** Each shot pumps `ProviderScope(overrides, AtchaApp())`.
  The session decides where the router lands (welcome, onboarding, Today),
  then the harness navigates by **route**: tabs and entry routes with
  `go`, everything else `push`ed over its tab (so back buttons are real).
  Screens are never referenced by widget type, so rebuilding a screen does
  not touch the harness.
- **`ScreenWorld`** (`screens_test/support/world.dart`) holds every fake
  (the ones in `test/fakes/`) pre-filled with one couple, **Selin & Emre**,
  on a frozen evening (Saturday 24 October 2026, 20:40): 18 months of
  history, the real seed corpus (`test/fakes/seed_content.dart`, generated
  from `supabase/seed.sql`) for questions, the seven game families, packs
  and all 41 date ideas, memories with photos, important dates. Builders
  live in `test/fakes/showcase_fixtures.dart` (`Showcase`).
  `supabaseClientProvider` is overridden to throw, so a provider without a
  fake fails loudly instead of calling the network.
- **Fonts** come from the app's `FontManifest.json` (every family in
  pubspec, package icon fonts included), so a new typeface or icon set
  appears in renders with no harness change.
- **Photos.** Signed URLs point at `https://fixtures.atcha.test/photos/…`,
  served from `screens_test/fixtures/photos/` by an `HttpOverrides`; the
  harness waits for image decoding before capturing.
- **Writing PNGs** goes through the golden machinery: `matchesGoldenFile`
  with a comparator that writes instead of comparing (no `--update-goldens`,
  never fails on pixels). Real shadows are on.
- **Settling.** After each navigation and tap, frames run until nothing
  animates (max 2.5 s, since skeletons never stop) and images are decoded.
  Riverpod retries are off, so error states stay errors.

## Add a state

```dart
shot(
  'partner_answered_composer',              // snake_case, unique per surface
  note: 'Emre answered; you start yours.',  // shown on the sheet
  world: () => ScreenWorld.couple()         // the backend for this state
    ..today.payload = Showcase.todayPayload(
      item: Showcase.dailyItemJson(partner: true),
    ),
  at: Routes.today,                         // a route, never a widget
  act: (s) => s.tapText(s.t.todayAnswer),   // optional interaction
  fullPage: false,                          // true: scroll height (≤ ~4 screens)
  devices: {'iphone15'},                    // optional subset
);
```

`ShotContext` (`s`): `tapText(text, last:, settle:)`, `tapLabel(semantics)`,
`tap(finder)`, `type(text, field:)`, `scrollTo(finder)` (builds lazy
lists), `unfocus()`, `go/push(route)`, `pump(d)`, `settle()`, `world`
(change fakes mid-shot, e.g. `s.world.store.emit(...)`), `t` (Turkish
strings). Find things by **l10n strings** (`s.t.settingsUnlink`) or by
fixture data (an option label), not by literal copy or widget types, so a
copy edit or a rebuilt widget doesn't break the shot. `settle: false` keeps
toasts on screen.

World helpers: `ScreenWorld.couple() / .solo() / .signedOut() / .fresh()`,
`premium(byPartner:)`, `onboardingAt(step)`, `pendingInviteCode(code)`,
`draft(itemId, value)`, `queueAnswer(itemId, value, hold:, failure:)`,
`pickPhotos([...])`, `beforeLaunch` (seed caches), `online = false`,
`now = …`, plus every fake's own knobs (`today.gate`, `us.failure`,
`play.catalogFailure`, `dates.fetchFailure`, `sessions.fetchGate`, …).

**New repository or platform seam?** Add its fake to `ScreenWorld` and to
`ScreenWorld.overrides()`. **New surface?** Create
`screens_test/<surface>_screens_test.dart` with `surface('<surface>', …)`.
**A shot broke after a redesign?** Usually a tap target: the failure says
"Nothing on screen matches …"; point the `act` at the new l10n string.
States the app lacks are listed in `tool/screenshots/TODO.md`.

## The critic loop

1. A screen agent changes a surface, then runs
   `tool/screenshots/run.sh <surface>` (add `SCREENS_DEVICES=full` before
   hand-off to check web widths).
2. The critic reads `screenshots/_sheets/<surface>.png` (and `-2`, `-3` …),
   opening a single PNG for detail. `screenshots/index.md` maps every file to
   its route and note; red labels are broken renders, not design notes.
3. The critic writes findings per `surface/state`; the screen agent fixes,
   re-renders the same surface and repeats. `global` puts every loading,
   error, empty, offline and toast state side by side on one device to keep
   those patterns consistent.

## Fixtures

- `test/fakes/seed_content.dart`: generated, do not edit; re-run
  `python3 tool/screenshots/gen_seed_fixtures.py` after the seed changes.
- `screens_test/fixtures/photos/` (7 JPEGs, each ≤ 150 KB):
  `sunset_sea`, `mountains`, `city_lights`, `beach` are generated by
  `tool/screenshots/make_photo_fixtures.py` (numpy + Pillow, no third-party
  content). `coffee` (CC0, Rachel Michetti / Pikolo Espresso Bar), `cat`
  (scikit-image `chelsea`, CC0, Stefan van der Walt) and `stars` (NASA Hubble
  Deep Field, public domain) are scikit-image sample data. To rebuild:
  `pip install scikit-image` (or `SKIMAGE_WHEEL=<downloaded wheel>`), then run
  the script.

## Timing

Full phone set (13 surfaces, ~180 states, 365 PNGs) ≈ 2 minutes on 4 shared
cores, compile included; one surface ≈ 20–30 s, most of it compiling. Each
state costs about a second per device.
