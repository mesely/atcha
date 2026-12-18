# Competitive teardown: Paired

Source: 8 App Store marketing screenshots (`store-screenshots/paired1-8.png`). These are **marketing composites**, not raw UI: device frames, hero cards lifted out of the frame, staged demo data ("Jessica & Mark"). Anything beyond what is visible is marked *(inferred)*.

## 1. What the screenshots show

| # | Theme | Visible surface |
|---|---|---|
| 1 | Social proof | Photo collage of couples, user-count claim |
| 2 | Memories | Daily-style question + both partners' answers as chat bubbles, reactions |
| 3 | Habit | "Journey" path: Day 1-5 nodes (Quiz / Exercise / Question / Game) |
| 4 | Secret missions | Dark modal "Mission complete!", codename card with a covert act |
| 5 | Goals | Quiz result: two partner satisfaction gauges + per-statement "strength area" |
| 6 | Games | Prediction game, podium scores, "X won!", answer-about-partner vs actual |
| 7 | Couple space | Paired avatars, "Together for" Y/M/D counter, special dates list |
| 8 | Testimonials | Star ratings, quotes, couple avatars |

## 2. Structure and navigation *(mostly inferred)*

- **IA:** content is organised by *activity type* (Question, Quiz, Exercise, Game, Mission) and wrapped in multi-day **Journeys** by theme (e.g. intimacy). A **Couple profile** holds dates and an Activity tab.
- **Navigation:** back/close chevrons and overflow (`...`) on detail screens suggest push/modal stacks; no tab bar is visible in any shot. A bottom tab bar (Today / Journeys / Us) is likely but unconfirmed.
- **Onboarding:** not shown. Pairing via invite is implied by dual avatars everywhere.
- **Premium:** not shown in screenshots. The themed Journeys (esp. sex-life content) look like the obvious paywall *(inferred)*.
- **Empty states:** not shown. The "0 Months 0 Days" counter in #7 hints at an unfinished/zero state that reads awkwardly.

## 3. Visual system

- **Color:** saturated violet marketing background; in-app a lavender wash with **partner-coded colors** (partner A = violet, partner B = salmon/coral). Green for success/"Today", red for wrong guess. Many hues at once.
- **Typography:** rounded geometric sans, heavy weight for titles, navy/ink body text. Friendly, not editorial. Headlines short (2-5 words).
- **Cards:** large radius (~16-20pt), soft shadows, pastel fills; a "hero card" is popped out of the device to make the focal object obvious.
- **Hierarchy per screen:** small type chip ("Quiz", "Game", "Journey") -> big title -> result/answers -> secondary action. Consistent and readable.
- **Spacing:** generous outer padding, tight inner card padding; sections separated by bold section labels ("Your answers", "Your Special Dates").
- **Illustration:** flat cartoon couples, trophies, gift boxes, cakes. Decorative heart/sparkle density is high.

## 4. Mechanics

- **Daily loop:** one activity per day along a Journey path; completed days get a check + "Day N" tag and both partners' avatars as a completion stamp.
- **Partner interaction:** asynchronous. Each partner answers alone; answers appear side by side, attributed by avatar and color. Emoji reactions on the partner's answer ("Add a reaction", "reacted with ♥").
- **Reveal:** answers are shown together after both respond *(inferred; no locked state shown)*. Reveal is framed as conversation (chat bubbles), not a scoreboard - except in games.
- **Prediction game:** "your answer about partner" vs "partner's answer about you", tick/cross per item, cumulative score, podium + winner banner.
- **Quizzes:** per-partner gauge scores and labelled statements ("Strength area") - turns answers into a light diagnostic.
- **Missions:** covert real-world tasks done for the partner, with a playful codename and a completion modal. Moves the app off-screen.
- **Couple space:** relationship-duration counter, shared dates with "Added by X", countdown chips ("in 1 year", "Today").

## 5. Emotional reward and retention

- Rewards: seeing the partner's words, reactions, winning, completion checks, gauges, anniversary celebration.
- Retention: daily journey progression (streak-like), sunk progress on multi-day paths, partner-dependency (your progress needs theirs), date reminders, social proof.

## 6. Assessment

**Strengths**
- One clear focal object per screen; type chip + title is a reusable, scannable pattern.
- Partner attribution is instant (avatar + color) - you never wonder whose answer it is.
- Answers rendered as dialogue reframe data as conversation.
- Variety of formats (question/quiz/game/mission) under one consistent card grammar.
- Missions convert in-app engagement into real-world care.

**Weaknesses / unnecessary complexity**
- Too many formats and labels (Journey, Quiz, Exercise, Game, Mission, Strength area) - concept load is high.
- Color is doing too much: partner colors, status colors, pastel fills and illustration compete.
- Cartoon illustration and confetti tone feel generic and juvenile for mature couples.
- Gauges and "satisfaction" scores over-quantify feelings; low numbers could sting.

**Friction**
- Multi-day Journeys stall when one partner lapses; no visible recovery path.
- Partner-dependent progress makes one partner the blocker *(inferred)*.

**Potentially manipulative mechanics**
- Winner podium / "X won!" makes a partner a loser on knowledge of each other.
- Day-N paths are streak mechanics in disguise; guilt when broken.
- Sensitive themes (sex life) likely paywalled - monetising insecurity *(inferred)*.
- Huge user-count + 5-star walls are standard but pressure-based.
- Satisfaction scores can be used against each other in conflict.

## 7. Principles worth adopting in ATCHA (the why)

1. **Answer alone, read together.** Independent answering protects honesty; joint reading creates the moment. ATCHA's server-enforced mutual reveal is the stronger version - keep it as the core loop.
2. **The answer is a conversation starter, not a data point.** Present revealed answers as dialogue, followed by a lightweight response (one reaction or one reply), not a score.
3. **Attribution must be instantaneous.** Each partner needs one fixed, low-cost identifier (initial/avatar + position), used identically everywhere.
4. **One object per screen.** Every screen has one focal card; everything else is subordinate.
5. **A small, consistent card grammar across formats.** Type label -> prompt -> both answers -> one action. New content packs plug into the same skeleton.
6. **Prediction is about curiosity, not winning.** Show matches and surprises; celebrate the *gap* ("you didn't know this") as discovery.
7. **Off-screen acts count.** Occasional prompts that end in a real-world gesture make the app serve the relationship rather than itself.
8. **Time is shared property.** Duration, dates and memories belong to "us"; show who added what, quietly.

## 8. What ATCHA must avoid

- Winner/loser framing, podiums, per-partner scoreboards.
- Numeric "satisfaction" or health scores of the relationship.
- Visible streaks and day-N chains that punish a missed day; no guilt copy.
- Paywalling emotionally sensitive or conflict-resolution content in a way that exploits anxiety.
- Format sprawl: more than ~3 activity types visible at once.
- Cartoon couples, confetti, heart/sparkle decoration, multi-hue status colors.
- Zero-state counters ("0 Months 0 Days") - hide or rephrase instead.
- Social-proof-heavy, inflated marketing tone.

## 9. Visual/interaction lessons for a monochrome editorial product

- **Partner coding without color:** distinguish partners by side (left/right), weight, or a filled vs outlined initial mark; reserve burgundy for *one* state only (e.g. "revealed" / mutual moment), never per-partner.
- **Type chip -> title pattern:** small uppercase tracked label in grey + large serif or high-contrast display title. Hierarchy from size and weight, not hue.
- **Reveal as a typographic event:** locked state = grey rule/placeholder lines of the partner's answer length; reveal = both answers set as facing quotations, editorial pull-quote style.
- **Prediction result:** show "your guess" and "their answer" stacked; match marked with a thin rule or a single burgundy dot, mismatch left neutral - no red X.
- **Progress without streaks:** a quiet index ("12 questions answered together") or an archive grid of past days, filled vs hollow, never a broken chain.
- **Hero card emphasis:** where Paired uses shadow + pop-out, use contrast inversion (black card on white) or a heavier border for the single active card.
- **Dates/timeline:** typographic date blocks (large numeral, small month) like an editorial index; "Today" marked in burgundy, everything else grey.
- **Reactions:** one restrained response row (a few word-based or glyph responses), monochrome; the partner's reaction shown as small text, not an emoji badge.
- **Missions equivalent:** present as a plain card with a single sentence and "done" - mystery comes from copy and the hidden-until-done framing, not from illustration.
- **Empty states:** a single sentence + one action, set like a magazine caption; never a cartoon.
