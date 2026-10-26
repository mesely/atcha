# Bond stages: what to play next, and how far you have come

Build 40. Keşfet used to start with a list of quiz and game types; the topics came
below it and said nothing about the couple. The point of Atcha is the bond, so
the page now starts there.

## 1. The words

Not "level": a game word. Attachment research describes what makes a bond: a
partner who is curious about you, who is close, whom you trust, who is a secure
base to explore from, and a bond that has depth. Those are the five stages of a
topic, in this order:

| # | Turkish | English | Sense |
|---|---|---|---|
| 1 | Merak | Curiosity | you start asking each other |
| 2 | Yakınlık | Closeness | you know the small things |
| 3 | Güven | Trust | you say the harder ones |
| 4 | Güvenli üs | Secure base | each is a safe place for the other |
| 5 | Derin bağ | Deep bond | this topic is something you share |

The copy always names the **next** stage and how many questions are left:
"Güven aşamasına 5 soru kaldı". At the last stage: "Bu konuda en derin aşamadasınız".

## 2. What counts

A question counts for a topic when **both** of you answered it and it was opened
side by side (`activity_items.revealed_at is not null`). `topic_bonds()` returns
`[{pack_id, together}]` for the caller's couple; the app needs nothing else.

Stages begin at 0, 6, 16, 32 and 60 questions together. A small topic (12
game questions) scales down (never fewer than two more per stage, and the last
stage never beyond the topic's size), so every topic can be finished
(`TopicBond.thresholdsFor`). No extra questions were needed for this.

## 3. Where it shows

- **Keşfet, first card** ("Sıradaki adım"): one topic, its medallion, five pips, its
  stage, what is left, the game it will play and its length, and **Hemen oyna**
  (one tap starts that game in that topic; the plan's limits behave as before).
  The shuffle button suggests another topic at once.
- **The suggestion**: random but steady (one per 8 hours), weighted toward topics
  you have begun and that are close to their next stage; never a locked topic.
  After a round, the next suggestion is a *kindred* topic (`bondKin`: romantik →
  yakinlik, flortoz, ...), so one round leads to the next.
- **Topic covers** (Konular): the medallion, five pips and the stage name under
  each. The topic page carries the stage, the pips and what is left.
- **Under a result** (`NextBondCard`): "Devam edin · Sıradaki konu: ...", one tap.
- **Order**: the page is now: suggestion, topics, quick games, the deeper band.

## 4. Code

`lib/features/play/domain/topic_bond.dart` (stages, thresholds, `suggestBond`, the kin
table), `lib/features/play/presentation/hub/bond_blocks.dart` (BondHero, BondPips,
BondSummary, NextBondCard), `topicBondsProvider` (theme_providers.dart),
`supabase/migrations/20261027000300_v110_topic_bonds.sql` (checked on PGlite by
`tool/v109/verify_bonds.mjs`). An older server without the function shows every
topic at the first stage.

## 5. Starting the day over (one couple, one time)

The three daily activities are made once per day, so new content shows up the
next day. `tool/deploy/reset_today.sql` removes **today's** daily set for one
couple (an e-mail goes in; a dry-run SELECT first, the DELETE commented out), so
the app builds a fresh one the next time Bugün opens. It changes no rule.
