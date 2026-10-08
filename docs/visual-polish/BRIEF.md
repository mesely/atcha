You are taking over the CURRENT Atcha mobile application with NO prior conversational context.

This is the FINAL VISUAL / UX / BRANDING polish pass before delivering Atcha HS 1.0.2.

The product is already functionally close to complete.
Do NOT restart architecture.
Do NOT redo working backend systems unnecessarily.
Do NOT discard existing production data.
Do NOT stop after proposing a plan.

Your job is to:

1. Recover the exact current repository/product state.
2. Preserve the existing Atcha HS branding and launcher icon.
3. Redesign the weak visual areas with significantly higher polish.
4. Use Figma FIRST for the major Today redesign before implementing it in Flutter.
5. Fix navigation/iconography inconsistencies.
6. Modernize Discuss, Memories and Biz where they still feel dated.
7. Make the GÜNEŞ theme genuinely light and warm rather than brown-heavy.
8. Run full quality validation.
9. Deliver the final signed Atcha HS 1.0.2 APK.
10. Commit and push everything.

Do not stop to ask routine questions.
Implement autonomously.

======================================================================
0. RECOVER CURRENT STATE FIRST
======================================================================

Before modifying anything inspect:

git status -sb
git diff --stat
git diff
git log --oneline --decorate -30
git branch --show-current
git remote -v

Then inspect:

- current Today implementation
- current Explore implementation
- Discuss/history
- contextual chat
- Memories
- Biz
- bottom navigation
- BORDO theme
- GÜNEŞ theme
- typography
- app icon configuration
- display name
- Android/iOS/Web branding
- current tests
- current release/version
- canonical progress/readiness docs
- Figma/design-system integration if present

Known previous reported state, VERIFY IT:

- branch:
  claude/funny-davinci-32y33k

- previous commit:
  745a0e4

- previous release:
  1.0.2+3

- existing intended display name:
  Atcha HS

- intended icon source:
  ~/Downloads/atcha_hs_icon.jpg

Do not trust this blindly.
Verify actual source/config/build state.

======================================================================
1. BRANDING MUST REMAIN ATCHA HS
======================================================================

The user-visible app name MUST remain:

Atcha HS

Verify and preserve this across:

ANDROID:
- launcher label

IOS:
- CFBundleDisplayName / app display name

WEB:
- app title / manifest where relevant

IN-APP:
- visible product branding where appropriate

Do NOT rename internal package/application identifiers.

Preserve the existing production package identity.

======================================================================
2. PRESERVE / VERIFY THE ATCHA HS ICON
======================================================================

The intended launcher icon is based on:

~/Downloads/atcha_hs_icon.jpg

Verify that the current app uses this artwork consistently.

Check:

- Android launcher icons
- Android adaptive icon
- iOS AppIcon catalog
- Web/PWA icon if applicable
- splash/startup branding where appropriate

Do NOT replace it with another logo.

Do NOT regenerate the couple faces.

If icon preprocessing is technically needed:
- safe crop
- remove accidental outer white margin
- adaptive-icon-safe padding

that is allowed.

But preserve the visible couple artwork.

At the end verify the built APK actually contains the intended icon.

======================================================================
3. TODAY IS THE FACE OF THE APP
======================================================================

Today is the most important screen in the whole application.

Treat Today as the flagship visual experience.

It should be the screen that makes someone immediately think:

“This app feels premium, intimate and thoughtfully designed.”

The current Today is functionally correct but visually not ambitious enough.

Redesign it seriously.

Do NOT merely tweak padding and card radius.

======================================================================
4. DESIGN TODAY IN FIGMA FIRST
======================================================================

Before Flutter implementation:

create/refine the Today screen in Figma.

Use the current Atcha design system as the base.

Design at minimum:

- Today main screen
- Günün Sorusu card
- Bugünün Quiz'i card
- Bugünün Oyunu card
- completed state
- partial-completion state
- partner-waiting state if relevant

Create versions for:

BORDO
GÜNEŞ

The design must use realistic current content,
not lorem ipsum.

The Figma design must then become the implementation reference.

Do not leave the Figma work as an unused mockup.

Implement it faithfully in Flutter.

======================================================================
5. TODAY VISUAL DIRECTION
======================================================================

Today must feel:

- romantic
- premium
- modern
- emotionally warm
- visually layered
- calm
- polished
- distinctive

NOT:

- dashboard-like
- three generic Flutter cards
- productivity checklist
- cluttered
- emoji-heavy
- overly flat

Expected hierarchy:

top relationship context / subtle welcome
↓
Günün Sorusu
↓
Bugünün Quiz'i
↓
Bugünün Oyunu

All three should remain visible/selectable.

Use stronger product storytelling.

======================================================================
6. TODAY COMPONENT DIFFERENTIATION
======================================================================

The three daily blocks should feel related but not identical.

Do NOT render:

three same cards
with only text/icon changed.

Instead use controlled differentiation.

Example direction:

Günün Sorusu:
- emotional/editorial
- visually calm
- larger text emphasis

Bugünün Quiz'i:
- more structured
- subtle multi-step preview
- playful but clean

Bugünün Oyunu:
- slightly more energetic
- stronger visual motif
- still cohesive with Today

They should clearly belong to the same app.

======================================================================
7. MODERN DESIGN PRINCIPLES
======================================================================

Apply deliberately:

- strong visual hierarchy
- generous spacing
- fewer competing visual elements
- fewer borders
- fewer arbitrary colors
- consistent radii
- consistent surface elevation
- deliberate contrast
- clear affordance
- minimum tap complexity
- Fitts's Law
- Hick–Hyman Law
- progressive disclosure
- recognition over recall

Do not create novelty through clutter.

======================================================================
8. BOTTOM NAV ICONS — SIMPLIFY
======================================================================

The current bottom navigation icons for:

- Bugün
- Keşfet
- Anılar

are visually too complex.

Replace them with simpler, cleaner icons.

Keep:

Konuş
Biz

if they already look good.

Preferred icon language:

- single-stroke or clean glyph
- minimal detail
- instantly recognizable
- visually balanced
- same optical weight across all five tabs

Avoid decorative mini-illustrations in bottom nav.

Examples of conceptual directions:

Bugün:
simple sun / spark / day mark

Keşfet:
simple compass / sparkle / discover mark

Anılar:
simple photo / frame / memory mark

Use the project's existing icon system where possible.

Do not mix unrelated icon families.

======================================================================
9. EXPLORE — KEEP THE STRUCTURE, REDUCE VISUAL NOISE
======================================================================

Explore is already strong structurally.

Do not redesign it from scratch.

But fix visual inconsistency.

Current issue:

cards/items in the same row use too many different colors.

This creates visual fatigue.

Within the same row / same content family:

use a coherent color family.

Do NOT randomly alternate:

red
yellow
green
blue
purple

for adjacent cards.

Prefer:

one semantic/accent family per row/section.

Use variation through:

- illustration
- icon
- typography
- subtle tonal difference

rather than completely changing color per card.

======================================================================
10. EXPLORE COLOR RHYTHM
======================================================================

Each Explore row should visually read as one category.

For example:

Quiz row:
one shared warm accent family

Games row:
one shared complementary family

Guides row:
another restrained family

Keep colors theme-aware.

Do not make every card visually demand equal attention.

======================================================================
11. DISCUSS OVERVIEW IS CURRENTLY VISUALLY WEAK
======================================================================

The internal chat/thread experience is reportedly mostly okay.

Do NOT unnecessarily rebuild the working message UI.

The weak part is the DISCUSS OVERVIEW / entry experience.

Current problems include:

- dated-looking filter/tab UI
- "Tümü / Sorular / Quiz / Oyunlar" feels visually old
- poor hierarchy
- overly thin / awkward composer treatment
- contextual conversation requires too much separation from the activity

Redesign the Discuss overview.

======================================================================
12. DISCUSS FILTERS / TABS
======================================================================

The current:

Tümü
Sorular
Quiz
Oyunlar

control should be modernized.

Do NOT use an old-looking heavy tab bar.

Use a compact modern pattern such as:

- segmented pill control
- horizontally scrollable soft chips
- compact filtering surface

Keep the number of filters small.

Visual hierarchy:

history content first
filter control second

not vice versa.

======================================================================
13. DISCUSSION SHOULD LIVE WITH THE CONTENT
======================================================================

A major product requirement:

Users should NOT be forced to visit a completely separate "Konuş" experience
just to continue discussing an activity.

For:

- question
- quiz
- game
- memory

the contextual conversation should also be reachable directly below the
activity/result.

Example:

question/result
↓
partner answers/reveal
↓
reactions
↓
conversation thread
↓
composer

The Discuss tab still remains useful as the GLOBAL HISTORY / inbox-style
overview.

But contextual conversation belongs naturally underneath the content that
started it.

Implement this consistently.

======================================================================
14. REMOVE AWKWARD "X İLE KONUŞ..." COPY
======================================================================

The composer currently contains awkward copy like:

“Emre ile konuş...”
or
“X ile konuş...”

Remove this wording.

There is no need to repeat the partner name inside the message field.

Use something simple such as:

“Mesaj yaz...”

or:

“Bir şey söyle...”

Choose whichever fits Atcha tone best.

======================================================================
15. CHAT COMPOSER NEEDS MORE VISUAL WEIGHT
======================================================================

The current composer is reportedly too thin and visually weak.

Make it modern and touch-friendly.

Requirements:

- sufficiently tall tap/input area
- comfortable horizontal padding
- theme-aware surface
- clear send affordance
- rounded but not cartoonish
- keyboard-safe
- visually integrated with the thread

Target mobile interaction height approximately:

48–56 logical pixels

where appropriate.

Do not make it look like a 1px outlined text field from an old form.

======================================================================
16. MEMORIES CURRENTLY FEEL DATED
======================================================================

The Memories/Anılar design reportedly feels like an older mobile app.

Modernize it.

Do not only change colors.

Think about:

- image-led hierarchy
- full-width or near-full-width media
- fewer boxed cards
- softer separation
- modern spacing
- subtle metadata
- better timeline rhythm
- more emotional visual presence

Avoid:

2010-style card feed
thick borders
tiny images in boxes
heavy shadows
busy separators

======================================================================
17. MEMORIES DESIGN DIRECTION
======================================================================

Prefer:

photo
↓
subtle metadata
↓
caption
↓
reaction/discussion affordance

rather than:

large card container
inside another card
inside a list

Let photos breathe.

Use gentle theme surfaces behind content.

======================================================================
18. MEMORY DISCUSSION SHOULD FEEL NATIVE
======================================================================

Memory comments/conversation should visually match the contextual chat used
elsewhere.

Do not build another visual language.

Reuse:

- composer
- bubbles
- reactions
- spacing
- typography

where appropriate.

======================================================================
19. BIZ — FIX DUPLICATED PROFILE VISUALS
======================================================================

The Biz screen currently shows profile/avatar visuals in TWO places:

- profile icons/avatars at the top-right
- profile icons/avatars again in the center/main content

This is redundant.

Fix it.

There should be ONE clear primary representation of the couple.

Do not show duplicate avatar clusters on the same screen.

Choose the stronger composition.

Preferred principle:

If the central relationship hero already shows both people clearly,
remove/reduce the duplicate top-right profile representation.

If top-right profile access is needed functionally:
replace it with a simple settings/profile affordance rather than repeating both
avatars.

The goal:

no duplicate visual identity.

======================================================================
20. BIZ SHOULD FEEL LIKE RELATIONSHIP HOME
======================================================================

Biz should communicate:

“our relationship”

not:

“profile/dashboard/settings.”

Use:

- relationship identity
- days together
- upcoming dates
- memories preview if appropriate
- relationship preferences/settings entry

Keep it emotionally calm.

Avoid excessive admin/UI chrome.

======================================================================
21. REMOVE REDUNDANT PROFILE UI
======================================================================

Audit all Biz header/profile affordances.

Do not show the same information twice:

- couple avatars
- names
- relationship status
- profile access

Consolidate.

Use progressive disclosure for account/settings.

======================================================================
22. GÜNEŞ THEME IS TOO BROWN IN PLACES
======================================================================

The GÜNEŞ theme should fundamentally be a LIGHT theme.

Some current surfaces reportedly use overly dark/brown tones.

Fix them.

The desired GÜNEŞ palette should center on:

- ivory
- warm cream
- champagne
- light honey
- soft apricot
- warm peach
- pale golden accents

Dark brown should be used sparingly, mainly for:

- text
- small contrast accents
- specific separators

NOT as large dominant surfaces.

======================================================================
23. GÜNEŞ LIGHTNESS TARGET
======================================================================

A screenshot of GÜNEŞ should immediately read as:

light
warm
sunny
soft

not:

brown
sepia
dark caramel
muddy orange

Audit every major screen under GÜNEŞ:

Today
Explore
Discuss
Memories
Biz
Guides
Quiz/Game
Result screens

======================================================================
24. BORDO THEME
======================================================================

Preserve the stronger premium BORDO identity.

Do not lighten everything.

BORDO can remain:

- wine
- deep burgundy
- rose
- champagne contrast
- soft blush surfaces

But avoid large harsh black/brown areas unless intentionally needed.

======================================================================
25. CROSS-SCREEN DESIGN CONSISTENCY
======================================================================

After the requested screens are fixed, audit the rest of the app.

If another screen clearly falls below the new visual bar:

fix it too.

Look especially for:

- generic pure white cards
- old Material defaults
- outdated tab bars
- inconsistent button heights
- excessive emoji
- inconsistent corner radii
- inconsistent padding
- repeated profile/avatar information
- heavy borders
- too many colors
- overly brown GÜNEŞ surfaces

Do not leave obvious weak screens simply because they were not explicitly
listed.

======================================================================
26. KEEP THE GOOD PARTS
======================================================================

Do not redesign working high-quality sections just to create churn.

Preserve good:

- contextual chat internals
- reveal logic
- Explore information architecture
- backend behavior
- notification infrastructure
- round mechanics
- data model

This pass is about visual/product refinement.

======================================================================
27. DO NOT BREAK FUNCTIONAL REQUIREMENTS
======================================================================

Preserve:

Today:
- 1 question
- 1 quiz
- 1 game
- all visible together
- free ordering

Rounds:
- 5 related items
- auto-next
- previous
- skip
- auto-finish where appropriate

Explore:
- independent from Today

Discuss:
- legacy + new history

Memories:
- comments/discussion

Notifications:
- existing intended system

Data preservation:
- no user data loss

======================================================================
28. NOTIFICATION STATUS
======================================================================

The previous agent reported notification infrastructure implemented, but real
device delivery remains blocked by missing:

- Firebase client configuration
- FCM_SERVICE_ACCOUNT_JSON

Do NOT pretend real push delivery works if those are still absent.

Preserve the notification implementation.

Verify it still compiles/tests.

If Firebase configuration is now available:
wire it correctly.

If not:
report it clearly as the only notification-delivery blocker.

Do not remove notification features merely because credentials are missing.

======================================================================
29. FIGMA → FLUTTER FIDELITY
======================================================================

For the major Today redesign:

compare the final Flutter implementation against the Figma design.

Check:

- hierarchy
- spacing
- card proportions
- color tokens
- type sizes
- icon size
- imagery
- completion states

Do not create a beautiful Figma mockup and then implement a simplified version.

======================================================================
30. REAL SCREEN REVIEW
======================================================================

Render and inspect actual screens.

At minimum:

Today — BORDO
Today — GÜNEŞ

Explore — BORDO
Explore — GÜNEŞ

Discuss overview
Discuss content + contextual conversation

Memories list
Memory detail/discussion

Biz

Guides

Do not rely only on widget tests.

======================================================================
31. MODERNITY REVIEW
======================================================================

Ask explicitly:

“Does any screen still feel like a 2010–2018 mobile UI?”

Look for:

- heavy boxed card feeds
- thin form fields
- outdated tabs
- excessive outlines
- tiny icons
- unnecessary labels
- large blank white cards
- emoji-as-interface
- too many adjacent colors

Fix justified issues.

======================================================================
32. HCI / TAP REDUCTION REVIEW
======================================================================

Verify that this visual polish did not add friction.

Common actions should remain:

quick
obvious
few taps

Apply:

Fitts's Law
Hick–Hyman
recognition over recall
strong defaults
progressive disclosure

Do not add decorative interaction steps.

======================================================================
33. PERFORMANCE
======================================================================

Do not regress performance.

Check:

- Today scroll/load
- tab switching
- Explore scrolling
- Discuss list
- chat
- Memories images
- theme switching

Avoid:

- unnecessarily heavy blur
- giant shadow layers
- excessive image decoding
- repeated layout work
- animated decorations on every card

Prefer cheap visual polish.

======================================================================
34. ACCESSIBILITY
======================================================================

Check:

- contrast
- tap targets
- text scaling
- semantic labels
- navigation icon clarity
- selected states

Do not sacrifice usability for aesthetics.

======================================================================
35. TESTS
======================================================================

Run the complete relevant current test matrix.

At minimum:

Flutter analyze

Flutter unit/widget tests

backend tests

Edge Function tests

hosted smoke if environment allows

navigation tests

Today tests

Discuss tests

Memories tests

theme tests

notification logic tests

screen render/golden tests where appropriate

Report exact:

passed
failed
skipped

Do not hide failures behind “probably old tests”.

======================================================================
36. VISUAL REGRESSION CHECKS
======================================================================

Add/update targeted visual tests/screenshots for:

Today BORDO
Today GÜNEŞ
Explore
Discuss overview
Memories
Biz

Do not blindly regenerate goldens if the UI is broken.

Inspect before accepting.

======================================================================
37. BRANDING VERIFICATION BEFORE RELEASE
======================================================================

Before building final APK verify:

Display name:
Atcha HS

Icon:
the Atcha HS couple icon based on
~/Downloads/atcha_hs_icon.jpg

Package/applicationId:
must remain existing production package

No old launcher icon should remain.

No old display name should remain in launcher-visible surfaces.

======================================================================
38. VERSION
======================================================================

The requested final user-facing release is:

Atcha HS 1.0.2

Inspect current:

versionName
versionCode

Do NOT accidentally downgrade versionCode.

If versionName is already 1.0.2:
keep 1.0.2 unless repository/release constraints require otherwise.

Increment versionCode as necessary for a new APK.

Example concept:

1.0.2+4

if +3 was the previous APK.

Do not guess.
Inspect actual project state.

======================================================================
39. SIGNING
======================================================================

Use the EXISTING production signing key.

Do NOT generate a new key.

Verify:

same applicationId
same certificate
higher versionCode

so the APK can update the previous release in place.

======================================================================
40. BUILD FINAL APK
======================================================================

After all visual and functional validation:

build a fresh signed production APK.

Keep canonical output.

Also make a convenient copy such as:

~/Desktop/Atcha-HS-1.0.2.apk

if filesystem/environment permits.

======================================================================
41. INSPECT THE APK
======================================================================

Verify the actual binary:

- app name = Atcha HS
- correct couple icon
- versionName = 1.0.2
- versionCode correct
- production package unchanged
- signature valid
- production Supabase URL
- no localhost endpoint
- no dev sign-in bypass
- no service-role key

Do not rely only on source files.

======================================================================
42. INSTALL / LAUNCH SMOKE IF POSSIBLE
======================================================================

If emulator/device access exists:

install the release APK.

Verify:

- launcher name
- launcher icon
- startup
- Today
- Explore
- Discuss
- Memories
- Biz
- theme switching
- contextual conversation

If device installation is unavailable:
say so explicitly.

======================================================================
43. DATA SAFETY
======================================================================

Do not reset production.

Do not delete:

- answers
- memories
- media
- messages
- predictions
- important dates
- couple relation
- premium entitlement

This task is primarily visual/UX.

Use additive changes only if backend changes become necessary.

======================================================================
44. GIT
======================================================================

Use logical commits.

Do NOT use destructive commands:

git reset --hard
git clean
git restore .
git checkout .

At the end:

commit
push

Verify:

git status -sb
git rev-parse HEAD
git rev-parse @{u}

HEAD must match upstream.

======================================================================
45. FINAL DESIGN CRITIC
======================================================================

Before release, run independent design/product critiques if agent tooling
supports them.

At minimum:

A. Today flagship-screen critic
B. Mobile UX critic
C. Visual consistency critic
D. GÜNEŞ theme critic
E. Discuss/Memory modernity critic
F. Accessibility critic

Ask specifically:

“Does Today now look like the flagship screen of a premium relationship app?”

“Does any screen still feel visually dated?”

“Does GÜNEŞ still look brown instead of light?”

“Are the bottom-nav icons optically simple and consistent?”

“Does Biz unnecessarily repeat the couple profile?”

Fix all justified P0/P1 findings.

======================================================================
46. FINAL REPORT
======================================================================

Report in this structure:

A. BRANDING

- Atcha HS name verified
- icon source verified
- Android icon
- iOS icon
- Web icon if relevant
- package ID unchanged

B. TODAY

- Figma work completed
- Flutter implementation
- major design improvements
- BORDO result
- GÜNEŞ result

C. NAVIGATION

- old vs new icons
- Bugün icon
- Keşfet icon
- Anılar icon
- consistency review

D. EXPLORE

- same-row color simplification
- preserved structure
- visual-noise changes

E. DISCUSS

- overview redesign
- filter redesign
- contextual conversation below activity
- composer redesign
- removed “X ile konuş...” wording

F. MEMORIES

- feed redesign
- modernity improvements
- contextual discussion

G. BIZ

- duplicate profile/avatar issue
- what was removed
- final single primary couple representation
- Upcoming / relationship-home improvements

H. GÜNEŞ

- overly brown surfaces fixed
- final light palette summary

I. CROSS-SCREEN POLISH

- other pages updated
- old/dated patterns removed

J. TESTS

Exact table:

suite | passed | failed | skipped

Explain every non-zero failure/skip.

K. NOTIFICATIONS

- implementation preserved
- real-device delivery status
- Firebase/config blocker if still present

L. APK

Mandatory:

Canonical APK path:
...

Convenience APK path:
...

versionName:
1.0.2

versionCode:
...

size:
...

applicationId:
...

signed:
yes/no

same release certificate:
yes/no

update-in-place compatible:
yes/no

M. GIT

branch:
...

commit:
...

upstream:
...

push:
confirmed/not confirmed

N. REMAINING ISSUES

Separate:

BLOCKING
NON-BLOCKING
OPTIONAL DESIGN ASSET

======================================================================
47. RELEASE THRESHOLD
======================================================================

Do NOT call this complete just because an APK builds.

The final threshold is:

- Atcha HS name correct
- Atcha HS icon correct
- Today visually flagship-quality
- bottom navigation simplified
- Explore color rhythm calmer
- Discuss overview modern
- contextual chat integrated below content
- chat composer modernized
- Memories modernized
- Biz duplicate profile visuals removed
- GÜNEŞ genuinely light
- no obviously dated screen remains
- functional requirements preserved
- tests meaningfully green
- signed APK inspected
- GitHub pushed

If something fails this threshold:
fix it before final delivery whenever technically possible.

Start now.

FIRST ACTION:
recover repository state, verify current Atcha HS icon/name configuration, then
open the current Today screen implementation and design its improved Figma
version before changing Flutter.