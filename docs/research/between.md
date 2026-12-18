# Competitive teardown: Between

Source: 8 App Store marketing screenshots (`store-screenshots/between1–8.jpg`). These are marketing renders on an older Android frame with 2017-era data, so they show **intended positioning** more than the live UI. Anything marked *(inferred)* is not directly visible.

## 1. Positioning in one line
A **private messenger for two**, with a couple-themed utility drawer around it: anniversary counter, photo story/albums, shared calendar, notes. 3 of 8 screenshots sell chat and stickers. Chat is the product, the rest supports it.

## 2. Information architecture & navigation
- **Bottom bar, 5 slots:** Home · Photos · **[center action]** · Notifications · More (ss2, ss6).
- **Center action** is a raised, filled teal circle. Its icon reads like a chat bubble/sticker. *(Inferred:)* it opens the 1:1 chat, so the "action" slot is really a shortcut to the core screen.
- **Home** = full-bleed couple photo, both avatars, "Anniversary · N days left" headline, and a row of quick-entry icons (gallery, rings/special day, calendar, plus stickers on the photo).
- **More** *(inferred)* holds Calendar, Notes, Special Days and Settings. These open as pushed screens with a back arrow and a teal title (ss5, ss7, ss8), not as tabs.
- **Hierarchy:** chat > photos > everything else. Calendar and notes are two taps deep.
- **Onboarding:** not shown. *(Inferred from the data model:)* invite/pair your partner, set a relationship start date, add a profile photo/cover. The anniversary date is clearly a required setup input.

## 3. Visual system
- **Color:** a saturated teal/mint brand color (marketing background, FAB, active tab, links, "Today" label, selected date). Coral for weekend dates and holidays. Pastel candy colors for sticker chips (ss4). Many accents, no single dominant one.
- **Typography:** system sans (Roboto-like). Hierarchy comes from weight and size only: a bold count ("50 days left") over a small grey label. Notes use a large bold day numeral with a small weekday (ss8), the strongest typographic idea in the set.
- **Spacing:** dense, 2017 Material defaults. Hairline list dividers, grey section headers ("Our Special Days", month separators), small gutters. Utility screens feel like a settings list.
- **Cards:** few true cards. The Photos "Story" uses full-width image tiles with a centered date and title overlaid in white (ss6). Notes are date-gutter rows. Special Days is a single sheet plus a list.

## 4. Feature-by-feature
- **Chat (ss3–4):** bubbles with avatars, timestamps, voice/call icon, "+" attachment, a sticker key, and a circular gradient button *(inferred: GIF-selfie/camera)*. The sticker drawer has an animated mascot grid **and pre-labelled status chips** ("Good night!", "On my way", "Eating", "Working"). These are low-effort, one-tap presence signals, a clever micro-mechanic.
- **Special Day (ss5):** couple avatars + heart, "Anniversary", a big countdown, the origin date, then a **ladder of future milestones** (3, 4, 5, 6 years with days left). It ends with an "Add a special day" empty row with a "+" in a circle. A share icon is top-right *(inferred: share as image)*.
- **Photos (ss6):** a segmented control, **Story | Albums**. Story is a reverse-chron feed of dated, titled moments (photo-first, caption as overlay). Albums are *(inferred)* folder-based. The selling point is cloud backup ("changed your phone? still kept").
- **Calendar (ss7):** month grid with colored dots for events and holidays, a "Today" jump, list/grid toggle and "+". The day panel mixes **a holiday banner, a linked photo moment, and a timed event**. Photos, events and holidays are cross-linked on one date.
- **Notes (ss8):** date-grouped by month, "Shared note" tag with a person icon, emoji-heavy to-dos and resolutions. Basic shared notepad. *(Inferred:)* the "Shared" tag implies private notes also exist.

## 5. Loops, rewards, retention
- **Daily loop:** messaging. Open → chat → send sticker. There is no daily prompt or ritual visible. Retention rides on the communication habit.
- **Ambient reward:** the Home counter. Every open shows "N days" and makes the relationship feel like an accumulating asset.
- **Milestone ladder:** a future-pull mechanic that gives reasons to return on dates, plus *(inferred)* push reminders.
- **Archive lock-in:** photos, notes and dates accumulate. Switching cost grows with tenure (the "keep your photos" pitch is explicitly about this).
- **Premium surface:** sticker packs *(inferred: paid/IAP shop)*. Monetization is tied to expression volume, not to depth.

## 6. Strengths
- Relationship-age counter as an always-on, zero-effort emotional anchor.
- Date as the universal organizing key: story, calendar, notes and special days all hang off dates.
- Photo-first memory cards with an overlaid date and title. Memories read as *moments*, not files.
- Status chips: presence without composing a message.

## 7. Weaknesses, complexity, friction
- **Messenger competes with WhatsApp/iMessage.** Couples already have a chat. Between's core becomes a duplicate inbox.
- **Feature sprawl:** chat, photos, albums, calendar, notes, special days, notifications, stickers. Utility screens are buried and generic, with no point of view.
- **No mutual mechanic:** nothing requires *both* partners to contribute. The partner is passive in most features.
- **Visual noise:** teal + coral + pastel + mascots + emoji. Little hierarchy, dated density.
- **Center action is ambiguous.** The most prominent slot doesn't say what it does.

## 8. Potentially manipulative mechanics
- **Sticker upsell** inside the emotional act of messaging a partner. It monetizes affection.
- **Countdown anxiety:** "N days left" and reminder framing ("never, ever forget") play on fear of forgetting a date.
- **Data-hostage retention:** the archive becomes the reason to stay, rather than ongoing value *(inferred: export options not shown)*.
- **Notifications tab** encourages checking behaviour *(inferred)*.

---

## (a) Principles worth adopting in ATCHA
1. **The relationship is the hero object.** One persistent, calm anchor (days together, next milestone) on the Us screen. It earns attention without demanding action.
2. **Time is the spine.** Index everything (answers, predictions, memories, dates) by date so one timeline can hold all of it.
3. **Moments over files.** A memory is *date + title + one image or quote*, not an upload. Captions are part of the object.
4. **Anticipation beats obligation.** Show the next milestone as a gentle horizon, not a countdown alarm.
5. **Lowest-effort gesture should still feel personal.** Between's status chips → ATCHA equivalent: one-tap reactions on a revealed answer, not free chat.
6. **Cross-link on the date.** A day can show the question answered, a memory added and a planned date together. This adds richness without new tabs.
7. **Accumulation as reward, not as lock-in.** Make the archive visibly grow (streak-free) and keep it exportable.

## (b) What ATCHA must avoid
- **Becoming a messenger.** No chat tab, no compose box, no typing indicators. Interaction happens *through* questions, predictions and reveals.
- A center tab whose purpose is unclear. If ATCHA has a center action, it must say "Today's question" or similar.
- Feature sprawl via a "More" drawer that hides utilities. Ship fewer surfaces, each with a point of view.
- Monetizing expression (paid stickers or reactions). Monetize **depth** (content packs, game packs).
- Fear-framed reminders ("don't forget!"). Use invitation-framed ones ("3 weeks until your 2nd year").
- Mascots, pastel chips and multi-accent palettes that break the editorial voice.
- Passive single-player features. Every core surface should need both partners or reveal something between them.

## (c) Lessons for "Us" and the memories timeline (monochrome editorial)
- **Us header:** both initials/avatars in greyscale, then a large serif or tight grotesk numeral ("812"), a small caps label ("gün birlikte"), and a hairline rule. Burgundy appears only on the next-milestone line.
- **Milestone ladder, editorialized:** a quiet vertical list of upcoming anniversaries (1st, 1000th day, 3rd year) in tabular numerals. No colored badges. Past milestones collapse into the timeline.
- **Timeline entries borrow the Notes date-gutter:** a big day numeral + weekday in the left column, content on the right, month separators as small-caps headers. This is the strongest pattern to steal.
- **Mixed entry types on one spine:** memory (photo, B/W-desaturated by default), revealed daily answer (pull-quote typography), prediction result ("Ayşe 4/5 bildi"), planned date. Each type gets its own typographic treatment, not its own color.
- **Photo moments:** full-bleed image, date and title set below the image, not overlaid. This keeps the editorial calm and avoids the white-on-photo legibility issue.
- **Empty states:** one sentence + one action ("İlk anınızı ekleyin"). Seed the timeline automatically with the relationship start date and the first answered question, so it's never truly empty.
- **Calendar:** don't build a full month grid in v1. A list of upcoming dates within the timeline covers 90% of the need.
- **Reward:** when both partners add to the same day, mark the entry with a subtle burgundy hairline. Shared contribution is the visual reward, not confetti.
