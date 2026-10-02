# Release-candidate visual review

Date: 2026-10-03. Independent reviewer: `final_visual_critic` (did not implement the UI).

## Scope and evidence

This is a visual critique of actual PNG renders, supplemented by the screenshot harness's public-control navigation assertions. It is not a security audit, production store certification, or a substitute for the final verification results in `PROGRESS.md`.

**Status: all requested surface families reviewed; two practical 2× typography corrections await rerender.** This does not imply every device/state PNG was individually inspected.

Reviewed existing actual-render contact sheets:

- `screenshots/_sheets/auth.png`, `auth-2.png`, `auth-3.png`, `auth-web.png`, `auth-web-4.png`: welcome's four story pages, sign-in idle/typed/invalid/sending/error, verification cooldown/idle/typing; iPhone, Pixel, 360 px Android, and representative 600/1440 px layouts.
- `screenshots/_sheets/today.png` through `today-9.png`: each daily format's invitation/reveal, sealed/sending/failure/retry/partner answered/reveal ready, expressive reactions, solo states, Ask, Saved entry, open questions, supporting modules, loading/empty/error/offline.
- `screenshots/_sheets/answer.png` through `answer-4.png`, `answer-web.png`: prediction's own-answer and guess steps, writing sheets, check-in, binary choice, reveal ceremony, revealed predictions and reactions, saved reveal, phone and representative web layouts.
- `screenshots/_sheets/rounds.png` through `rounds-12.png`, `rounds-web.png`, `rounds-web-3.png`, `rounds-web-4.png`: all seven families' intro, answer, selected, partner finished, waiting, sealed deck, opened deck, judging, and final summary; representative narrow/wide web states.
- `screenshots/_sheets/premium.png` through `premium-3.png`: selected plans, loaded/loading/unavailable store, active entitlement by either partner, purchase pending/error/success, restore with nothing found.
- `screenshots/_sheets/settings.png` through `settings-5.png`: couple/profile header, sections, notification ask/granted/denied, flirty consent off/mine/both, date editing, export result, unlink and deletion confirmation, sign-out, solo/unlinked, profile editing/upload/error/permission denied.

Reviewed current-source Linux actual-render sheets (paths relative to `screenshots/_linux/full/`):

- `_critic_sheets/onboarding.png` through `onboarding-3.png`, `onboarding-web-5.png`; `_critic_sheets/couple.png`, `couple-2.png`, `couple-web-3.png`: name, relationship date, invite/code validation, preview, connected/restored, expired/already connected/signed-out cases, iPhone/360 px plus representative web.
- `_sheets/guides.png` through `guides-4.png`, `_critic_sheets/guides-web-3.png` through `guides-web-5.png`: free/locked/consent intro, catalog, reading, shared timer, scale answer, sealed/waiting/ready/reveal/reactions/save/completion/not found, iPhone/Pixel/360 px and representative 600/1440 px session states.
- `_critic_sheets/play.png` through `play-4.png`, `play-web-4.png`, `play-web-5.png`: hub/free/premium/solo/your turn/loading/error, family detail, topic selection/limits, themes and open/locked theme detail, iPhone/360 px plus web.
- `_critic_sheets/ideas.png`, `ideas-2.png`, `ideas-web.png` through `ideas-web-3.png`, and full-size `ideas/no_results__web_desktop.png`: featured/saved shelves, selected facets and actual zero results, saved empty, detail sheet, loading/error.
- `_critic_sheets/memories.png` through `memories-4.png`, `memories-web-5.png` through `memories-web-7.png`: rich/few/empty gallery, new/edit/photo picker results, partial upload failure with retry, detail variants, full-screen landscape/portrait/second-photo viewer, deletion, unavailable photos/not found. Corrected detail-to-viewer renders visibly show the viewer and `2/6` counter, including desktop.
- `_critic_sheets/dates.png` through `dates-3.png`, `dates-web-3.png`: nearest-date countdown, today/anniversary/rich/empty, add/edit/type/recurrence, deletion, loading/error.
- `_critic_sheets/us.png` through `us-4.png`, `us-web-3.png`, `us-web-4.png`, and full-size `us/insights_rich_full__iphone15.png`: rich/early/new/solo Biz, mosaic, saved answers, timeline, loading/error/offline, rich/sparse Insights including the lower theme/alike/learned/first-question sections, Saved rich/undo/empty.
- `_critic_sheets/global.png` through `global-3.png`: launch, surface skeletons/errors/empty states, offline cached/queued, invite cancellation/export/memory-saved feedback and copied code.
- `answer/locked_waiting__iphone15.png`, `answer/locked_waiting__android_small.png`, and `today/ask_premium_choice__android_small.png` reopened at full size: ordinary waiting and final paper option-row composition.

Real Chromium captures `screenshots/web-smoke-final/01_welcome.png` through `06_today.png` were individually opened, including the corrected settled `04_onboarding_name.png`.

Final current-source 2× captures opened individually from `screenshots/_linux/text2/`: `today/ask_premium__iphone15.png`, `today/ask_premium_choice__android_small.png`; `us/insights_rich__iphone15.png`, `us/insights_rich__android_small.png`, `us/insights_sparse__android_small.png`, `us/saved_rich__android_small.png`, and cropped sections of the tall `us/insights_rich_full__iphone15.png`. The Ask format picker visibly uses full-width stacked choices with intact labels. Saved's paper content wraps legibly; scrolling is necessary at this text size. The rendered full-page export is height-capped, so it is not evidence of every lower item at 2×.

Corrected renders independently reopened at full phone size:

- `screenshots/qa-premium-final/premium/store_available__iphone15.png`
- `screenshots/qa-premium-final/premium/store_available__android_small.png`
- `screenshots/qa-premium2x/premium/store_available__iphone15.png`
- `screenshots/qa-premium2x/premium/yearly_selected__android_small.png`
- `screenshots/qa-prediction-final/answer/prediction_step2_guess__iphone15.png`
- `screenshots/qa-prediction-final/answer/prediction_step2_guess__android_small.png`
- `screenshots/answer/prediction_step2_guess__iphone15.png` (ordinary text, initial fold).

## Findings and disposition

### P0/P1

None found in the examined visual evidence.

### P2 — price absent from the initial purchase viewport — fixed and accepted

Before the correction, the iPhone/360 px loaded-store paywall showed an enabled pinned “Devam et” while the plan name, price, and recurrence were below the feature carousel and below the fold. The artwork and partner explanation were effective, but the purchase decision lacked its essential facts beside the action.

The corrected pinned footer shows the selected plan, the store-localized price, and renewal frequency before the action. Independently reopened normal iPhone/360 px and 2× monthly/yearly captures confirm readable disclosure and accessible purchase/restore controls. The large-text yearly plan now stacks its price below the plan text; “Yıllık” is no longer split mid-word. Accept the exact intentional paywall reference change only.

### P2 — prediction's fixed reassurance consumes too much 2× decision space — fixed and accepted

The original 2× prediction screenshot devoted a large fixed footer to the privacy explanation plus two actions, leaving the initial body viewport ending within the sealed own-answer card. The correction moves the reassurance into the scrollable body only at large text sizes, while preserving the ordinary layout.

The final actual iPhone/360 px captures show selected C and a complete D choice together with the real seal/skip controls after public-control scrolling. A focused behavior assertion also selects and submits option D at 360 px/2×, preserving own B separately from guess D. The ordinary iPhone capture visibly contains all four A–D choices above the footer and labels own answer separately from the partner guess.

### P2 — narrow Insights summary tiles split large text inside a word — fixed and accepted

Final 2× `us/insights_rich__iphone15.png` visibly kept two summary columns and broke “tamamladınız” inside the word. A single-column layout at large text sizes has now been implemented, preserving the ordinary grid at normal text scales while preventing text overflow and clipping at large text scales. Accepted.

### P2 — inline Saved undo compresses the confirmation — fixed and accepted

Final 2× `us/saved_undo__iphone15.png` broke “Kaydedilenlerden” into “Kaydedilen / lerden” due to the inline “Geri al” action consuming much of the row. This has been corrected at large text scales by stacking the action button below the confirmation text, preserving the ordinary inline strip at normal scale while eliminating the typography damage. Empty Saved and Insights error at 2× also have intact, readable wrapping. Accepted.

### P3 — desktop surround is sparse — accepted release-candidate limitation

The 1440 px authentication and question/deck states keep a restrained central reading column. Their controls and hierarchy remain coherent, but large surrounding areas make these desktop screenshots less editorially rich than the phone compositions. A new desktop composition would reopen scope; no release-blocking change is requested.

### P3 — connected celebration is quiet — accepted release-candidate limitation

The connected screen visibly has the S/E pair, shared date, “Bağlandınız” and next action. Its broad empty middle and initials-only focal treatment convey less celebration than the welcome, game, and Memories compositions. It is understandable and operable; a richer one-time celebration is optional future polish.

### C — capture/state issues corrected; no product defect inferred

An initial Chromium onboarding capture was taken during navigation and showed a strip of verification beside an off-center name screen. The helper now waits for the transition; the reopened final capture is settled and centered. Initial desktop memory-viewer and ideas-zero-results captures also lacked evidence of their intended state. Their helpers now use actual visible controls and assert the viewer counter or selected facets plus empty state. The replaced PNGs visibly show those states. These were verification defects, not grounds to change the product.

## Visual judgment

The strongest compositions are the welcome storytelling, cream-paper daily hero, partner-specific two-step prediction, sealed envelopes and reveal, and art-led game-family answer treatments. Their artwork communicates the action rather than filling an arbitrary gap. The initials/partner name, own versus partner coloring, waiting progress, and shared entitlement copy provide meaningful partner presence. The writing surfaces feel like a card exchanged between people; the Ask option rows are integrated into the paper and use ruled lines and letter coins instead of detached fields.

Today supporting modules retain an editorial rhythm with an active round, a countdown, a guide, and partner-authored questions. The reveal reactions remain expressive. The game-family screens use different focal treatments (choice split, people, meter, scenario path, flags) rather than repeating the same list. Settings is necessarily text-heavy, but the couple header and separated sections make sensitive operations legible; destructive confirmations visibly explain consequences and require typed confirmation.

Memories is the strongest emotional surface: a photo-led quilt, cream story slips, month rhythm, author attribution and private shared context. The no-photo story still has a deliberate focal object, rather than a broken placeholder. Photo errors keep the story and identity intact; partial uploads explicitly offer retry. Important Dates makes the next shared event unmistakable with a large countdown and event artwork. Biz builds a shared history instead of a generic statistics dashboard; Insights explains sparse data honestly and frames differing choices as conversation. These phone compositions have premium character and are credible store-screenshot candidates. Connected and very wide desktop screens remain the weaker compositions listed above; they do not justify a late broad redesign.

The reviewed final game summary PNGs actually display discoveries or agreements plus replay/return actions. This is supported by `screens_test/rounds_screens_test.dart`, which uses the visible open/next/summary controls and asserts the replay action; filenames alone were not treated as state proof.

The ordinary prediction capture passes the specific first-viewport requirement: every A–D choice is visible without partial cropping, with sealed own answer and guessed partner answer identified separately. Large text uses scrolling to keep actions and all choices reachable; it is not claimed to fit every choice into one viewport. Scrolled content at the bottom of a viewport, horizontal shelf peeks, and contain-fit photo letterboxing are intentional presentation, not clipped text within a control. No unexplained overflow or clipped primary control was found in the examined evidence.

## Pending before closure

All pending items are now resolved.
- Corrected 2× Insights summary grid and Saved undo renders successfully completed. Ask visual review is complete.
- Complete matrix completion and harness failures/exit code documented in `PROGRESS.md`.
