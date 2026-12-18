# Agapé — Competitive Teardown

Source: 7 App Store marketing screenshots (`store-screenshots/agape1–7.png`). Marketing frames are staged; anything beyond what is rendered is marked **(inferred)**.

## 1. What the screenshots show

| # | Eyebrow | Shows |
|---|---------|-------|
| 1 | Brand | Press-quote headline, single 5-star review card, press logos |
| 2 | Daily question | Question modal + two answers as chat bubbles |
| 3 | Connections | List of people tagged by relationship (friend, partner, best friend) |
| 4 | Daily match | Two overlapping avatars, "today's match" + one name |
| 5 | Question algorithm | Per-relationship questions (partner = spicy, cousin = funny) |
| 6 | Scrapbook | Dated feed of photo/text posts with author + share |
| 7 | Download | Home: "Daily Agapé" hero card, primary CTA, chip row, notification badge |

## 2. Product structure

**Information architecture (inferred from frames 3, 4, 7):**
- Home = one daily hero card + horizontal shortcut chips (Drafts / Start a Convo / Wellness…, row overflows).
- Connections graph: many people, each with a relationship type that drives question selection.
- Scrapbook: chronological shared feed, grouped by date, mixed post types (photo, "gratitude" prompt).
- Notifications (bell + count badge) and a filter icon top-right — no tab bar visible; nav is likely hidden or below the fold.

**Onboarding:** not shown. Frame 3's "Add new connections" search implies invite/contact-based onboarding (inferred).

**Daily loop:** open → hero card → answer one question → see the other person's answer as chat → (optionally) continue chatting / post to scrapbook. "Daily match" rotates which connection you're paired with today (inferred).

**Partner interaction & reveal:** answers render as a two-bubble conversation. No lock/blur state, waiting state or "both answered" moment is shown — reveal mechanics are either absent or not marketed. Presentation frames the answer as the *start of a chat*, not a payoff.

**Game mechanics:** none visible. No prediction, scoring, streaks or levels shown. Engagement rests on question quality + personalization claim.

**Premium surfaces:** none visible. Empty states: none visible.

## 3. Visual system

- **Typography:** three voices.
  - Large transitional/book serif for marketing headlines and in-app screen titles ("Scrapbook", "Daily Agapé") — warm, editorial.
  - Small uppercase, widely tracked geometric sans for eyebrows/labels (category "LEARNING", "TODAY'S MATCH", "GRATITUDE").
  - Bold sans in dark navy for question text; regular sans for body.
  - The serif is reserved for *titles of places/rituals*, never for UI controls — a good discipline.
- **Color:** pale mint page, saturated organic blobs (orange, mustard, plum, teal, slate), pastel tinted cards (cream, lavender, ice blue), navy as the single "ink + action" color. Charming but busy; color carries no meaning.
- **Spacing:** generous outer margins, big rounded cards (~20–24pt radius), loose list rows with large circular avatars. Hero card has clear vertical rhythm: illustration → serif title → one-line description → pill CTA.
- **Card system:** (1) hero ritual card, (2) question modal with close + category tag, (3) chat bubble pair, (4) feed post card (media, caption, author chip, share), (5) list row (avatar, name, relation label).
- **Hierarchy:** one obvious primary action per screen (dark filled pill); secondary actions demoted to chips and icons. Category shown as emoji (chili, laughing face) or uppercase tag.

## 4. Emotional reward & retention

- Reward = reading something personal from someone you care about; scrapbook turns those moments into a keepsake.
- Retention levers: one question per day, rotating "match", notification badge, multiple relationships (more people = more daily triggers), drafts (lowers abandonment).
- Social proof leaned on hard (press logos, "2 million people") — trust-by-crowd rather than trust-by-privacy.

## 5. Assessment

**Strengths**
- Single daily ritual is the unmistakable center of home.
- Relationship-aware question selection is a real differentiator, and tagging tone (spicy / funny / learning) is legible at a glance.
- Answers framed as conversation makes the output feel human, not like a form.
- Serif ritual titles give the product a "journal", not "app", feeling.

**Weaknesses / friction**
- Couple focus is diluted (see below); partner is one row among cousins.
- No visible "both answered" moment — misses the strongest emotional beat in this category.
- Palette and blob shapes compete with content; tinted cards make hierarchy depend on hue.
- Chip row overflows off-screen — feature sprawl at the top level (Drafts, Convo, Wellness…).
- Scrapbook share icons suggest content leaves the private space.

**Unnecessary complexity**
- Multi-relationship graph + daily match + wellness + drafts + scrapbook + open chat = social network surface area for what is sold as "one question a day".

**Potentially manipulative mechanics**
- Red notification count on home (urgency).
- "Daily match" wording borrows dating-app vocabulary, creating novelty pressure.
- Heavy social proof on first screenshot (inferred to recur in onboarding/paywall).
- Spicy prompts surfaced in marketing to drive curiosity installs.

**Does friends/family dilute the couple focus?** Yes.
- Questions must be safe across relationships, so depth per relationship drops; the partner row becomes a filtered subset.
- Daily match means some days your partner is *not* today's person — the couple ritual is no longer guaranteed daily.
- Privacy expectations differ (cousin vs. partner); shared scrapbook blurs them.
- Growth upside (more invites) is real, but it trades intimacy for reach. ATCHA should not follow.

## 6. Lessons for ATCHA

### (a) Principles to adopt
1. **One ritual owns home.** A single hero card with one action; everything else is secondary and quieter.
2. **Tone is labeled before content.** Show the question's register (light / deep / spicy) before the user reads it, so vulnerability is opt-in.
3. **Answers become conversation, not data.** After reveal, frame both answers as a pair you respond to — invite a reply, not a score.
4. **Personalize by relationship context.** Use couple stage, past answers and pack history to pick the next question; say so quietly.
5. **Name rituals like places.** "Today's question", "Our timeline" as titled spaces gives weight and memorability.
6. **Keep moments.** Auto-collect revealed answers into the shared timeline so the daily loop accrues into a keepsake.
7. **Lower the cost of starting.** Drafts / save-for-later reduce abandoned answers on hard questions.

### (b) Avoid
- Expanding beyond the couple (friends, family, "connections") — kills the guaranteed daily partner ritual.
- Dating vocabulary ("match").
- Red unread counts and urgency badges; use a neutral dot or nothing.
- Color-as-decoration (blobs, multiple pastel card tints).
- Share-out affordances on private content by default.
- Open-ended chat that competes with WhatsApp; keep conversation anchored to a question/reveal.
- Hiding reveal mechanics — ATCHA's server-enforced mutual reveal is the moment Agapé lacks; make it the hero.
- Overflowing chip rows; cap secondary shortcuts at what fits.

### (c) Visual / interaction lessons (monochrome editorial)
- **Serif for rituals, sans for everything else.** Use a high-contrast serif (Turkish glyph-complete: ğ, ş, ı, İ) only for screen titles, the daily question, and reveal headlines; tracked uppercase sans for eyebrows; plain sans for body and controls.
- **Daily question in serif, large.** Agapé sets the question in bold sans; ATCHA should set it in serif at display size — the question *is* the editorial headline.
- **Eyebrow pattern:** tiny uppercase tracked label above every serif title (category, date, pack name). Cheap, high-structure. Watch Turkish uppercase (`i → İ`) via locale-aware casing.
- **Hierarchy by weight and space, not hue.** Replace tinted cards with white/near-black surfaces, hairline borders and spacing steps.
- **One filled black pill per screen** as primary action; secondary = outline or text. Burgundy reserved for one state only (e.g., "revealed" or partner's answer marker).
- **Answer pair layout:** mine left/light, partner right/inverse (black) — reuse Agapé's bubble contrast idea in pure monochrome; before reveal show a locked inverse block with "waiting for partner" state.
- **Category glyphs:** replace emoji with a small monochrome mark or word tag to stay restrained.
- **Feed cards:** date as serif section header, author chip, media, caption — no share icon by default.
- **Avatar pair motif** (two overlapping circles) is a good couple signifier for headers and reveal moments — in grayscale.
