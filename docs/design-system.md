# ATCHA design system

Editorial, intimate, calm. 90–95% monochrome; burgundy is a scarce signal.
Binding for every screen. Feature code never uses raw values.

## Principles in practice

- **One focal point per screen.** Size, isolation and the single black (inverse) surface carry emphasis. Burgundy is reserved for the emotional peak of a screen (reveal, partner connected, a prediction hit, a milestone numeral, the selected reaction) — at most one accent element visible at a time.
- **Type carries hierarchy.** Serif (Instrument Serif) for the ritual: questions, screen titles, big numerals, revealed answers. Sans (Instrument Sans) for everything functional.
- **Partners are told apart by position, never by color.** You = left / first, partner = right / second. Your avatar is filled (inverse); the partner's is outlined.
- **Whitespace is structure.** Prefer spacing and hairlines to boxes. No nested cards.
- **Borders over shadows.** Shadows only on floating layers (sheets, dialogs, toasts).

## Color tokens (`AtchaColors` ThemeExtension)

| Token | Light | Dark | Use |
|---|---|---|---|
| background.primary | `#FAFAF8` | `#0B0B0A` | Scaffold |
| background.secondary | `#F2F1EE` | `#141413` | Grouped areas, skeleton base |
| surface.primary | `#FFFFFF` | `#161615` | Cards |
| surface.secondary | `#F4F3F0` | `#1D1D1C` | Inputs, chips, quiet fills |
| surface.elevated | `#FFFFFF` | `#222221` | Sheets, dialogs |
| surface.inverse | `#121212` | `#F2F1EE` | The single hero / reveal-ready card, primary button |
| text.primary | `#121212` | `#F2F1EE` | |
| text.secondary | `#4D4D4A` | `#B4B3AE` | Supporting copy (≥ 7:1 light) |
| text.tertiary | `#6E6E6A` | `#8D8C87` | Meta, captions (≥ 4.5:1) |
| text.onInverse | `#FAFAF8` | `#121212` | Text on inverse surfaces |
| text.onInverseSecondary | `#A9A9A4` | `#4D4D4A` | |
| border.subtle | `#E7E6E2` | `#2A2A28` | Hairlines, card outlines |
| border.strong | `#121212` | `#F2F1EE` | Focus, selected outline |
| accent.primary | `#7A1F2E` (oxblood) | `#C0566A` | Peaks only (see above) |
| accent.subtle | `#F4E9EA` | `#2A1519` | Very rare tint behind an accent element |
| success | `#2E6A4E` | `#6FB592` | Always with icon/text |
| warning | `#8A6416` | `#D2A54D` | Always with icon/text |
| error | `#B3261E` | `#F2867E` | Always with icon/text |
| scrim | `#121212` @ 40% | `#000000` @ 60% | Behind sheets |

Information never relies on color alone (icons, text, shape always accompany it).

## Typography (`AtchaType`)

| Style | Font | Size/Line | Weight | Tracking | Use |
|---|---|---|---|---|---|
| display | Instrument Serif | 40/44 | 400 | -0.6 | Hero question on Today, reveal headline, big moments |
| numeral | Instrument Serif | 56/56 | 400 | -1.0 | Day counts, scores |
| headline | Instrument Serif | 30/34 | 400 | -0.3 | Screen titles |
| quote | Instrument Serif | 24/30 | 400 | -0.2 | Revealed answers (pull-quotes), memory titles |
| title | Instrument Sans | 18/24 | 600 | -0.1 | Card titles, section heads |
| body | Instrument Sans | 16/24 | 400 | 0 | Body text, inputs |
| bodyStrong | Instrument Sans | 16/24 | 600 | 0 | |
| bodySmall | Instrument Sans | 14/20 | 400 | 0 | Secondary copy |
| label | Instrument Sans | 15/20 | 600 | 0.1 | Buttons |
| eyebrow | Instrument Sans | 11/14 | 600 | 1.4, UPPERCASE via `trUpper()` | Register/category labels (BUGÜN · DERİN) |
| caption | Instrument Sans | 12/16 | 500 | 0.2 | Meta |

- Readable measure: text blocks max **560 dp** wide (`AtchaSpace.readable`), centered on tablets.
- Dynamic type: all styles scale with `MediaQuery.textScaler`; layouts must survive 2.0× (wrap, no fixed heights on text containers). Display styles may clamp to 1.6× to avoid absurd sizes.
- Turkish uppercase: always `trUpper()` (i→İ, ı→I). Never `toUpperCase()`.

## Spacing (`AtchaSpace`) — 4-pt scale

`xs 4 · sm 8 · md 12 · lg 16 · xl 24 · x2l 32 · x3l 48 · x4l 64`. Screen gutter = **24 (xl)**. Section gap = 32–48. Nothing outside this scale.

## Radius (`AtchaRadius`)

`sm 10` (chips, small controls) · `md 16` (inputs, list cards, tiles) · `lg 28` (hero cards, sheets top) · `pill` (buttons, segmented control). Avatars are circles.

## Elevation

None on cards (1 px `border.subtle`). Floating layers: `0 12 32 rgba(0,0,0,0.08)` light / none + border in dark.

## Motion (`AtchaMotion`)

| Token | Duration | Curve |
|---|---|---|
| fast | 140 ms | easeOut |
| base | 240 ms | `Cubic(0.2, 0, 0, 1)` (emphasized) |
| slow | 420 ms | emphasized |
| reveal | 900 ms total (stagger 180 ms) | emphasized decelerate |

- Press feedback: scale 0.98 + darken within `fast`. Every tap acknowledges within 100 ms.
- Page transitions: platform defaults (Cupertino on iOS, fade-through on Android) — Jakob's law.
- Signature reveal: placeholder lines dissolve → your quote fades up (8 dp) → partner quote fades up 180 ms later → one burgundy hairline draws under the pair → `HapticFeedback.mediumImpact`.
- `MediaQuery.disableAnimations` / reduced motion → crossfades only, durations ≤ 120 ms, no translation.
- No confetti, bounce, or perpetual animation.

## Touch & layout

- Minimum hit target **48×48 dp**; primary buttons **56 dp** tall, full-width within the gutter, placed in the bottom thumb zone.
- One primary (filled inverse) button per screen. Secondary = outlined; tertiary = text.
- Bottom navigation: 3 destinations (Bugün / Oyna / Biz) with icon + label, 64 dp tall plus safe area.

## Components (`lib/design/components/`)

`AtchaButton` (primary/secondary/tertiary/destructive; default/pressed/focused/disabled/loading), `AtchaIconButton`, `AtchaCard`, `HeroCard` (inverse variant), `Eyebrow`, `QuestionCard`, `AnswerQuote`, `LockedAnswer` (placeholder lines), `RevealPair`, `ReactionBar`, `AtchaTextField`, `AtchaTextArea` (counter), `ChoiceOption` (selectable row), `ScalePicker`, `AtchaChip` (filter/selected), `SegmentedControl`, `AtchaBottomSheet`, `AtchaDialog` (destructive confirm), `AtchaNavBar`, `AtchaAvatar` (filled/outlined, image or initials), `CoupleMark` (two overlapping avatars), `ProgressDots` (n of m), `StepProgress` (onboarding), `CountBadge`, `EmptyState`, `ErrorState`, `Skeleton`, `OfflineBanner`, `StatusLine` (sending/sent/waiting/failed with icon), `MediaTile`, `DateGutter` (big day numeral + month), `MilestoneEntry`, `SectionHeader`, `AtchaListTile`, `AtchaSwitchTile`, `Toast`.

## Implementation notes

Import everything from `package:atcha/design/design.dart`. In widgets: `context.colors`, `context.type`, `context.l10n`, `context.motion` (= `AtchaMotion.of`, reduced when the OS disables animations). Icons only through `AtchaIcons` (Lucide, 300 weight); icons beside text use `AtchaIcons.scaled(context, size)` (grows with text, capped at 1.5×).

- **Interaction primitive.** Every control is built on `AtchaPressable`, which provides the 48 dp minimum, one semantics node (label, tap and focus actions), Enter/Space activation, a focus ring drawn 3 dp outside the control, and press feedback on pointer-down (scale 0.98 and a tint). Reduced motion turns the scale off.
- **Buttons.** `AtchaButton(.primary|.secondary|.tertiary|.destructive)(label, onPressed, {icon, loading, expand, compact})`. Inside a `HeroCard` the palette flips automatically (the primary becomes a light pill).
- **Cards.**
  - `QuestionCard(eyebrow: [...], prompt, {body, footer, inverse, hero, accentHairline})`.
  - The hero prompt follows the measure: 40 on a standard phone, easing toward 30 on compact phones.
  - `HeroCard(child)` is the inverse surface. `AtchaCard(child, {onPressed})`.
  - `Eyebrow(text)` / `Eyebrow.parts([...])` is always `trUpper`.
- **Answers.**
  - `AnswerQuote(side, text)`.
  - `LockedAnswer(side, {answered})`: filled soft bars = written but hidden; a dotted rule = not written yet.
  - `RevealPair(you, yourAnswer, partner, partnerAnswer, {animate, accentRule, onRevealed})`: stacked with the partner indented on phones, side by side from 560 dp. Set `accentRule: false` once a selected reaction becomes the screen's accent.
- **Reactions.** `ReactionBar(selected, onChanged, {partnerName, partnerReaction})`. `AtchaReaction.apiValue` is the `react` RPC value. The layout adapts: 4 across, then 2×2, then one per row, so labels never break mid-word.
- **Inputs.**
  - `AtchaTextField(...)`, `AtchaTextArea(controller, maxLength, ...)` (grows, counts characters).
  - `ChoiceOption(label, selected, onPressed, {detail})`, `ScalePicker(value, onChanged, minLabel, maxLabel)`.
  - `AtchaChip`, `SegmentedControl<T>(segments, selected, onChanged)`, `AtchaSwitch`.
- **Navigation.**
  - `AtchaNavBar(destinations, currentIndex, onSelected)`: labels capped at 1.3×.
  - `AtchaIconButton`, `StepProgress(current, total)`, `ProgressDots(index, total)`.
- **Overlays.** `showAtchaBottomSheet(context, builder:, title:)`, `showAtchaConfirm(context, ..., destructive:, typedConfirmation:)` → `Future<bool>`, and `Toast.show(context, message, kind:)`.
- **Feedback.**
  - `StatusLine(kind, {onRetry})`, `OfflineBanner(visible)`.
  - `EmptyState(title, message, {actionLabel, onAction})`, `ErrorState(message, onRetry, {compact})`.
  - `Skeleton(child)` with `SkeletonBox` / `SkeletonBox.lines(n)`.
  - `CountBadge(count)` / `CountBadge.dot()`: neutral, never red.
- **Lists and time.**
  - `SectionHeader`, `AtchaListTile`, `AtchaSwitchTile`, `MediaTile`.
  - `AtchaAvatar(name, {role, image})`, `CoupleMark(yourName, {partnerName, onPressed})`.
  - `DateGutter(date)`, `MilestoneEntry(numeral, label, {quote, quoteAttribution, accent})`.
- **Deviation.** Skeleton bars use `border.subtle` in light mode. On `background.primary`, `background.secondary` is too close to read as a placeholder.
- **Visual regression.** `test/design/component_gallery_test.dart` renders every component (light and dark, 2.0× text, small and large devices) to `test/goldens/` with the real fonts. Regenerate with `flutter test --update-goldens test/design`.
