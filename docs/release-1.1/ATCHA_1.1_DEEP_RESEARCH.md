# ATCHA 1.1 — Deep product, relationship-science and design research

## 0. Owner review decisions (26 Oct 2026) — these supersede the text below

The product owner reviewed this document on 26 October 2026 and gave five binding decisions. **Where any sentence below disagrees with them, the decisions win.** The text below was edited to match; the few places that still name a removed item (struck lines, errata, research background, the references list) are deliberate. IDs and numbers (A1–A9, I1–I6, M1–M11, D1–D11, section numbers) were **not** renumbered: A4, A5 and M6 are retired, not reused. Where a scoring or priority table lost its A4/A5 rows, the other rows and ranks were **not** recomputed.

**The five decisions**

1. **No KADES and no crisis-resource cards.** KADES is removed everywhere. All crisis-resource cards (112 / ALO 183 / ŞÖNİM cards), the "Resource card" component and "Hızlı çık" as part of the monthly flow are removed from the plan.
2. **A4 is removed** (Safety surface and private route: the on-device "private note" valve, module M6 "Private note", and the step that asks privately about felt pressure and routes to a resource card).
3. **A5 is removed** (Screen lock and app-switcher blur).
4. **Atcha never commands.** No "put your phones upside down" (*Telefonları ters çevirin*), no rules, no timers, no "pause rule", no imperative instructions inside the app copy. Every user-facing phrase is an invitation (*… ister misiniz?*, *isterseniz*, *bir an bulabilirsiniz*). The "phones down" idea disappears entirely: the monthly flow's conversation step is an open invitation to talk; the success event is *both tap **Yaptık** after talking*, with no claim about phones; positioning sentences (§15.1, §43, §47) no longer say "phones-down" or "put the phone down".
5. **New design decisions (additive).** (a) The brand pair **Hilo & Selo** (drawn after the owners; hand-made carved-wood-and-yarn puppet style; flat chroma-key backgrounds so they can be cut out) appears on every suitable screen — topics, Keşfet, Konuş, games, list rows, results, empty states and the tab bar — in scenes that include hugging and kissing, with **at least as many avatar assets as 1.0.9 had (24 love scenes + 32 medallions + 2 portraits)**. (b) An **original asset system**: no Material icons, no Phosphor icons, no Microsoft Fluent Emoji objects, no stock or Flutter-ready asset packs, nothing that feels AI-generated; custom thread-line icons and paper-cut objects. (c) A visual direction called **"Atölye"**: wine felt canvas, cream paper cards, stitched dashed borders, washi tape, paper-cut shadows, hue-coded tabs (saffron = Bugün, çini/teal = Keşfet, rose = Konuş, kraft = Geçmiş, nar = Biz). Design scorecards for it are **honest predictions from mock-ups, not measurements**. The design board is [`design-v2/ATCHA_1.1_DESIGN_BOARD.html`](design-v2/ATCHA_1.1_DESIGN_BOARD.html).

**Removed / Changed / Added**

| | Item | What happened | Where in this document |
|---|---|---|---|
| Removed | KADES; crisis-resource cards (112 · ALO 183 · ŞÖNİM); the "Resource card" component; "Hızlı çık" as part of the flow | deleted from the plan | §23.7, §33.3–§33.4, §40.3, §41 |
| Removed | **A4** Safety surface and private route; module **M6** Private note (on-device evaluation, withdrawal choice, private line after low hearts) | deleted; struck in the register | §1, §36, §39, §42, §44 |
| Removed | **A5** Screen lock and app-switcher blur | deleted; struck in the register | §1, §36, §39, §42 |
| Removed | "Phones down", *Telefonları ters çevirin*, the pause rule, step timings | deleted | §21, §23, §28, §43, §47 |
| Changed | Monthly flow: the conversation step | an open invitation to talk; every line an invitation; success = both tap **Yaptık** after talking | §21–§23, §34 |
| Changed | Must-add register | five → **three** (A1, A2, A3) | §1, §36 |
| Changed | Gate G1 (legal and clinical) | stays; no longer coupled to A4 ("no A1 without it"); the advocate read of Q-S1 goes with the private note | §1.1, §33, §42, §44 |
| Changed | Positioning sentences and the one-paragraph summary | no phones-down, no safety-surface or lock claims | §15.1, §43, §47 |
| Changed | Monthly question bank | private-safety items removed; canonical pool 39 → 37; candidates 117 → 112; constructs 15 → 14 | §22, `ATCHA_1.1_QUESTION_BANK.md` |
| Changed | Characters policy | "scarce art" → the pair on every suitable screen | §14, §16.1, §40 |
| Unchanged (1.0.x current state) | Settings → "Destek ve güvenlik" lists 112, ALO 183, KADES and "Hızlı çık" | stated as fact; owner: remove KADES and resource cards (see the change inventory) | §2.2, §10.1, §33.3 |
| Added | Hilo & Selo on every suitable screen, at least 24 love scenes + 32 medallions + 2 portraits | design decision 5(a) | §16.1, §40 |
| Added | Original asset system (thread-line icons, paper-cut objects; no icon or emoji packs) | design decision 5(b) | `ATCHA_1.1_ASSET_SYSTEM.md` |
| Added | "Atölye" visual direction with hue-coded tabs; scorecards are predictions | design decision 5(c) | §40, design board |

**Pointers.** [`ATCHA_1.1_CHANGE_INVENTORY.md`](ATCHA_1.1_CHANGE_INVENTORY.md) (what the review removed, changed and added, file by file) · [`ATCHA_1.1_ASSET_SYSTEM.md`](ATCHA_1.1_ASSET_SYSTEM.md) (the original asset system) · [`design-v2/ATCHA_1.1_DESIGN_BOARD.html`](design-v2/ATCHA_1.1_DESIGN_BOARD.html) (the Atölye design board). The first two are written separately from this edit.

**How to read the audits.** §10–§16 describe the 1.0.9 look as it was (the clay pair, the "mascot wallpaper" risk, Material utility icons). Their *recommendations* for 1.1 ("scarce art", "1.1 does not redesign") are superseded by decision 5. Wherever the text below says "clay pair", it means the 1.0.9 look; the 1.1 pair is wood-and-yarn.

---

| | |
|---|---|
| **Status** | Research and planning only. **Nothing was implemented.** For product-manager review; implementation waits for that review. |
| **Date** | 26 October 2026 |
| **Repository** | `claude/atcha-1.0.8`, HEAD `8d30c13` (build 1.0.9+41). The only change made by this phase is **documentation under `docs/release-1.1/`**. |
| **Scope kept** | No application, Flutter or backend code changed; no migration; no production data written (read-only aggregate queries and seed-content export only); no deployment; no notification changed; no UI component changed. |
| **Companion documents** | `ATCHA_1.1_QUESTION_BANK.md` · `ATCHA_1.1_RECOMMENDATION_SYSTEM.md` · `ATCHA_1.1_DESIGN_STRATEGY.md` · `ATCHA_1.1_REFERENCES.md` (612 Crossref-resolved DOIs) · `concepts/ATCHA_1.1_CONCEPT_BOARD.html` (static concept mock-ups) · `research-notes/` (the seven passes' working notes) · `ATCHA_1.1_CHANGE_INVENTORY.md` · `ATCHA_1.1_ASSET_SYSTEM.md` · `design-v2/ATCHA_1.1_DESIGN_BOARD.html` (Atölye design board and assets) · `README.md` (index) |
| **Figma (new, concepts only)** | https://www.figma.com/design/GJpakTgk3p1Q7kDGqDkJrs — every frame labelled "CONCEPT — NOT IMPLEMENTED" (see §41 for what is and is not in it) |
| **Evidence tags** | **[S]** scientific evidence · **[P]** Paired evidence · **[A]** Atcha implementation · **[U]** Atcha usage (N = 1) · **[C]** cultural evidence · **[I]** inference; supplementary *[M]* market/company/store/press and *[L]* law/regulation/platform text (§3.3). Confidence: HIGH / MEDIUM / LOW. **✔** = existence and bibliographic details checked (Crossref or primary page; §45). |
| **Reading order for a busy reader** | §0 → §1 → §21–§24 → §36–§39 → §42–§44 → §46–§47 |

## Contents

0. [Owner review decisions (26 Oct 2026)](#0-owner-review-decisions-26-oct-2026--these-supersede-the-text-below)
1. [Executive verdict](#1-executive-verdict)
2. [Current Atcha state (code truth, build 1.0.9+41)](#2-current-atcha-state-code-truth-build-10941)
3. [Methodology](#3-methodology)
4. [Evidence limitations (read before relying on any number)](#4-evidence-limitations-read-before-relying-on-any-number)
5. [Relationship science (what supports Atcha, and what does not)](#5-relationship-science-what-supports-atcha-and-what-does-not)
6. [Turkish context: family, gender roles, safety, religion, money, language](#6-turkish-context-family-gender-roles-safety-religion-money-language)
7. [Turkish Gen Z couples and digital life](#7-turkish-gen-z-couples-and-digital-life)
8. [Paired deep analysis](#8-paired-deep-analysis)
9. [Broader competitive landscape](#9-broader-competitive-landscape)
10. [Latest Atcha UI audit (build 1.0.9+41)](#10-latest-atcha-ui-audit-build-10941)
11. [Design principles audit](#11-design-principles-audit)
12. [HCI audit](#12-hci-audit)
13. [Craftsmanship audit](#13-craftsmanship-audit)
14. [Art direction audit](#14-art-direction-audit)
15. [Brand audit](#15-brand-audit)
16. [Avatar and character research](#16-avatar-and-character-research)
17. [Current question bank audit](#17-current-question-bank-audit)
18. [Evidence-based question design](#18-evidence-based-question-design)
19. [Content depth model](#19-content-depth-model)
20. [Progressive depth strategy](#20-progressive-depth-strategy)
21. [Monthly Review — concept](#21-monthly-review--concept)
22. [Monthly Review question bank — summary](#22-monthly-review-question-bank--summary)
23. [Monthly Review — UX flow](#23-monthly-review--ux-flow)
24. [Monthly artifact (the "Kartpostal")](#24-monthly-artifact-the-kartpostal)
25. [Broader reward system](#25-broader-reward-system)
26. [Ethical gamification](#26-ethical-gamification)
27. [Retention and habit model](#27-retention-and-habit-model)
28. [Temporal product model](#28-temporal-product-model)
29. [Daily, weekly, monthly and occasional rhythm (operational view)](#29-daily-weekly-monthly-and-occasional-rhythm-operational-view)
30. [Recommendation algorithm research](#30-recommendation-algorithm-research)
31. [Relationship intelligence ("memory continuity")](#31-relationship-intelligence-memory-continuity)
32. [Küçük jest](#32-küçük-jest)
33. [Privacy and safety](#33-privacy-and-safety)
34. [Analytics and experimentation](#34-analytics-and-experimentation)
35. [Monetization implications](#35-monetization-implications)
36. [The must-add (three after owner review)](#36-the-must-add-three-after-owner-review)
37. [The five must-improve](#37-the-five-must-improve)
38. [The five do-not-build](#38-the-five-do-not-build)
39. [Pareto frontier and the priority formula](#39-pareto-frontier-and-the-priority-formula)
40. [1.1 design strategy](#40-11-design-strategy)
41. [Figma concepts](#41-figma-concepts)
42. [Prioritised roadmap](#42-prioritised-roadmap)
43. [The 1.1 release thesis](#43-the-11-release-thesis)
44. [Definition of done](#44-definition-of-done)
45. [Sources and verification](#45-sources-and-verification)
46. [Final scorecard](#46-final-scorecard)
47. [Final strategic verdict](#47-final-strategic-verdict)

---

## 1. Executive verdict

**Atcha 1.0.9 is a distinctive, warm, unusually restrained product whose design and ethics are ahead of its proof.** Its identity is real (wine canvas, ivory paper, serif, one clay pair); its engine is sound (a sealed reveal enforced by row-level security); its no-score, no-guilt, no-ads stance is a genuine differentiator in a category that monetises streaks and sells vanity statistics. But it has **no outcome evidence at all** (production holds one couple, one of whom builds the app), **no expert review** (all 2,267 questions are `editorial`; construct labels follow the game format, not the item), and **a few privacy and safety gaps that matter** (a stale data export, special-category exposure, default-on presence, adult packs that sit near store-policy lines).

**The strategic finding.** Atcha produces **days** — a question, a quiz, a round, a conversation. It does not produce **a month, a season or a year**, and the slow time scales are where (a) the structured, evidence-backed couple programmes live, (b) memory and meaning live, and (c) an *activity-counting* competitor structurally cannot follow. The one existing monthly mechanism ("Bu ay nasılız?") has **zero completions** and no reveal, no reminder, no event and no artifact.

**The recommendation: build 1.1 around one idea.**

> **Bu Ay Biz** — a monthly ritual that gives two people a reason to talk: eight private minutes → an independent reveal presented as *two vantage points, never a verdict* → one topic they choose → an open invitation to talk → both tap **Yaptık** after they have talked — and a **Kartpostal**, a card made only of their own words and one small promise, kept in Biz as the story of their months.

**Around it, two supports:** **content governance** — re-tag from content, a reviewer slot that can be truthfully filled, a depth ladder, controlling-behaviour framing (**I1/I6**); and an **explainable, consented, rule-based next step** (**I2**). Plus a small **Bugün reorder** (**I5**) and **Küçük jest v1** built only from wishes the partner said aloud (**A3**).

**What the evidence supports, honestly.** Every piece of the review has *partial* support (private-then-joint structure: OurRelationship, 300 couples; strengths-first check-ups: Marriage Checkup; appreciation, capitalization and stress-communication literatures; independent answering). **The assembled, self-guided, monthly, asynchronous format is untested**, and no study examines an asynchronous simultaneous-reveal couple app. The review is a **reasoned synthesis to be tested** with an 8-couple design-partner cohort, **not** an evidence-based protocol, and nothing in the product may say otherwise.

**Fresh scores (no earlier score reused).** On pure visual design Atcha and Paired are in the **same band** — **76.8 (69–83) vs 69.4 (62–76)**, +3.3 once the two criteria the owner chose to optimise (restraint, accessibility) are removed. Atcha's edge is identity, warmth, labelling and trust; Paired's is colour-coding, IA simplicity, breadth and reach. **Do not claim "better designed than Paired"**; the defensible claim is *more honest, warmer, more distinctive*. Amateurism risk is **comparable** (29.7 vs 31.5, both ±10).

**What the research found that the PM may not expect** (§2.4, §17, §33):
- The earlier six research reports are **ChatGPT-generated**, assume **984 questions** (production has **2,267**) and a **plan around iOS push/WidgetKit** that an owner constraint makes inapplicable.
- **Evidence labels are mis-assigned:** 69% of predict/guess items are tagged *empathic accuracy*; the best-evidenced packs are the **smallest** (18–19 items) while play, with no evidence, is the largest.
- **83% of questions are depth ≤ 2**; depth also encodes sexual intensity.
- **Controlling-behaviour items** (phone passwords, clothing, location) appear as balanced options without a healthy-norm anchor.
- **Bond-stage names** (*Güvenli üs, Derin bağ*) read as relationship quality; they should say "explored together".
- **Paired's "36%"** is a rounded cross-sectional estimate with **13 new-user respondents** and no control group.
- A **direct Turkish competitor** (*Tomurcuk*, launched 8 Oct 2026) already ships a compatibility score, a horoscope, a wilting pet and streaks — Atcha's no-score stance is a differentiator, not a handicap.
- A **forgiving "Ritminiz: N gün" counter and "en uzun seriniz"** already exist in Takvimimiz and the year page.

**Three must-add:** Bu Ay Biz (with Then-vs-now) · Kartpostal · Küçük jest v1. *(The first draft had five; the safety route and the screen lock were removed by owner decision, 26 Oct 2026.)*
**Five must-improve:** Bugün question-first · Content governance · Biz as a story · Depth ladder and rebalance · Explainable next step.
**Five do-not-build:** relationship score / compatibility / "uyum" · loss-framed streaks · AI "coach" / inferred labels · partner surveillance · virtual currency, pets, leaderboards.

**Gates before any of it.** A Turkish privacy lawyer (special-category basis for intimacy and stress data, cross-border mechanism for the Supabase region, retention) and a clinician (a read of every monthly and R2 item) must sign off; the screenshot harness (70+ failing states) and a real-device pass must be green; an 8-couple cohort must meet its thresholds.

**Confidence.** HIGH on the content and code findings (programmatic); MEDIUM on the design scores (renders, not a live device) and on the Turkish profile; **LOW on any claim that a 1.1 feature will change retention or relationship outcomes.** The research could not use web search for any agent (backend error), Figma stopped at the Starter-plan limits after the monthly-review frames, and no user research was done.

### 1.1 Decisions requested from the product manager

| # | Decision | Recommendation |
|---|---|---|
| D1 | Commission the legal and clinical gate (G1) | **Yes, first.** Nothing in A1 ships without it |
| D2 | Approve A1 (Bu Ay Biz) as the 1.1.0 centrepiece | **Yes**, subject to D1 |
| D3 | Recruit an 8-couple design-partner cohort from outside the builder's circle | **Yes** |
| D4 | Test the name *Bu Ay Biz* and the avoid-list (*ay sonu*, *aybaşı*) with native speakers | **Yes**, 10 readers aged 18–30 |
| D5 | Fund a 3-vignette Kartpostal art pilot; ship the typographic v0 first | **Yes** |
| D6 | **Presence default** ("Şu an buradayız"): make it opt-in for both partners | **Yes** (safety review) |
| D7 | **Adult packs** (Arzu, Cesur Gece): hold expansion; clinician and sexual-health review; store-policy check | **Hold** |
| D8 | **iOS account** (push and widget): owner decision outside 1.1 scope | Decide separately |
| D9 | Brand-pair representation (man + woman): record as a decision, revisit with user feedback and legal advice | **Record it** |
| D10 | A private optional *global* heart ("genel olarak ne kadar mutluydum?") | **Leave out** (one step toward a score) |
| D11 | **Window anchor:** the last five days of the calendar month (your frame) as the default, with the monthly anniversary (*aylık dönüm*) as an optional, couple-chosen anchor | **Confirm** — no evidence separates the two; the calendar frame needs no start date and fits "Ekim ayınızı değerlendirin" (§21.5) |

## 2. Current Atcha state (code truth, build 1.0.9+41)

**Sources.** The code and migrations at HEAD `8d30c13` (branch `claude/atcha-1.0.8`, 26 Oct 2026); an independent code-inventory pass (every claim below checked against files, not documents); read-only production counts (§4); and the earlier planning documents, read for *claims*, not *truth* (46 contradictions between them are catalogued in the research appendix; the ten that matter are in §2.4).

### 2.1 What Atcha is today

A Turkish-first couples app (Flutter + Riverpod + go_router; Supabase Postgres/RLS/edge functions; seven UI languages: tr, en, es, pt-BR, de, fr, uk; 333 Dart files, 104 migrations, 6 edge functions, ~1,780 localisation keys). Five tabs — **Bugün · Keşfet · Konuş · Geçmiş · Biz**. Its engine is *one* mechanism: `activities → activity_items → answers` with a **sealed reveal enforced by row-level security** (the partner's answer row, and an optional 280-character note, is invisible until both have answered). Everything — the daily question, quizzes, games, guides, weekly game — runs on it, and every result opens a thread.

**The 1.0.9 line (builds 33–41)** delivered: the conversation-first loop; sealed notes; a coarse presence channel; a notification budget; a complete visual redesign ("editorial intimacy": wine canvas, ivory paper, serif titles, **Hilo and Selo** as the one brand pair); 2,267 active questions; adult packs under mutual opt-in; and **bond stages** (five stars per topic, driving a "next step" suggestion on Keşfet).

### 2.2 Implemented, partial, dormant, absent (condensed)

| Area | Status | Notes (code truth) |
|---|---|---|
| Daily ritual: question + quiz + game | **Implemented** | `pick_daily_question`, `ensure_daily_rounds`; one question skip a day; starter sequence of the first 14 ranked questions |
| Sealed reveal, notes, reactions, threads, Dürt nudge | **Implemented** | RLS-enforced; double-tap hearts; emoji reactions on messages |
| Game families | **Implemented** (9 active; `guess` retired) | predict, who_more, kac_kalp, hizli_tur, bizim_quiz (built from the couple's own history), this_or_that, red_green, what_would_you_do, sirala |
| Weekly game, duel, time capsule, year page | **Implemented**; usage zero or seasonal | duel 24 topics × 64 options; capsule ≤1000 chars + 1 photo, sealed 30 days–2 years; year page visible 20 Dec–15 Jan |
| Guides ("Yolculuklar" in the UI) | **Implemented**: 44 single-session guides | the 3 multi-day `journeys` in the DB have **no client code** |
| Memories, important dates, calendar | **Implemented** | ≤10 photos per memory, metadata stripped; "1 yıl önce bugün"; calendar shows **"Ritminiz: N gün"** (consecutive joint days; forgiving) and the year page "en uzun seriniz" |
| Topic bond stages | **Implemented** (b40–41) | thresholds 6/16/32/60 scaled by topic size; `topic_bonds()` counts revealed items per pack |
| Günün hâli (mood) | **Dormant** (retired from UI in b35; server, tables, RPCs, push kinds alive) | 1 mood row ever; no UI can write one now |
| "Bu akşam konuşalım" | **Dormant** (retired from UI in b36; server alive) | 1 topic ever |
| Presence "Şu an buradayız" | **Implemented** | Realtime Presence, foreground-only, nothing stored, per-device switch (default on) |
| **Monthly check-in "Bu ay nasılız?"** | **Implemented, never completed in production** | 5 themes × 0–5 hearts, partner's hearts sealed until both fill, 6-month history; lives inside the weekly screen; "skip this month" is device-local; **no analytics event, no push, no artifact, no reveal moment** |
| Monthly review screen / artifact / badges | **Absent** | no table, RPC or screen; no badge, XP, level or trophy anywhere |
| Recommendation logic | **Partial** | rule-based: `preference_affinity` (soft −0.35 tie-breaker, returns 0 every 3rd day of the year), no-repeat, starter sequence, season, flirty-slot alternation, bond `suggestBond`; **`depth`, `risk`, `target_effect`, `follow_up` are not used in selection or rendered**; conversation starters are three static strings |
| Explainability | **Partial** | ⓘ "Bu soru neden burada?" = a construct blurb + one citation; no reviewer line (none exists); not shown before answering |
| Expert review | **Schema only** | `review_level/reviewed_by/reviewed_at` exist; `reviewed_at` never set; every question is `editorial` |
| Safety | **Partial** | one screen: Settings → "Destek ve güvenlik" (TR: 112, ALO 183, KADES; region-based; "Hızlı çık"; private report; no partner notification) *(owner: remove KADES and resource cards; see change inventory)*; 18+ and terms gate at onboarding; **no in-flow route and no keyword detection of any kind** (none planned for 1.1) |
| Notifications | **Implemented, mature** | outbox + budgets (≤3 medium/low pushes per couple-day), bundling, skip-if-present, habit reminder at the couple's real answering hour; **no server quiet-hours gate** for partner events; iPhone = local daily reminder only; Android = FCM |
| Widgets | **Android implemented; iOS code only** | iOS target absent from the Xcode project; needs the paid Apple account (owner decision "will not change") |
| Analytics | **Thin** | 78 closed event names; **31 declared events are never emitted**; `question_id` never sent; no events for check-in, capsule, year, weekly game, duel, bond, recommendations; `experiment_arm` never called |
| Data rights | **Partial** | delete account and unlink exist; `export_my_data()` is **stale** (omits messages, notes, moods, check-ins, capsules, runs, preferences, `allow_intimate`); no retention job for events, outbox, messages |
| Monetisation | **Implemented** | Atcha+ ₺119,99 / ₺699,99; couple entitlement; free = one of Today's three playable + 2 game rounds/day |
| Orphans | cleanup candidates | routes `/open`, `/settings/notifications`, `/settings/profile`; widgets `InsightsTeaser`, `MemoriesStrip`, `SavedTeaser`; `placeholder_screens.dart`; an **untracked 137 MB BERT model** in `assets/models/` (feature shelved 11 Oct) |

### 2.3 Canonical status table of 1.1 candidates

| Concept | Status today | 1.1 stance |
|---|---|---|
| Monthly review | Partial (hearts check-in, unused) | **NEW — "Bu Ay Biz" replaces it** |
| Monthly keepsake / artifact | Absent | **NEW — Kartpostal** |
| Küçük jest | Absent (deferred) | **NEW v1 — from explicit requests only** |
| Then-vs-now | Absent (deferred) | **NEW — inside the quarterly review** |
| Recommendation + explanation | Partial | **IMPROVE — rule-based, explainable** |
| Evidence / reviewer layer | Schema only | **IMPROVE — re-tag + reviewer slot** |
| Biz as a story | Partial (hub) | **IMPROVE** |
| Bugün ordering | Implemented | **IMPROVE** |
| Colour coding by area | Partial (`AtchaHue` on section rules and medallion tints) | **IMPROVE (P2)** |
| Mood history, relationship score, compatibility %, BERT text analysis | Rejected / shelved | **DO NOT BUILD** |
| Loss-framed streak, virtual economy, partner surveillance, AI "coach" | Rejected | **DO NOT BUILD** |
| iOS remote push / widget | Blocked externally | **Owner decision; out of 1.1 scope** |

*Rows for A4 and A5 removed after owner review (26 Oct 2026); other rows unchanged.*

### 2.4 Statements in earlier documents that no longer match the code (the ten that matter)

1. The six earlier research reports (and the PM's own earlier brief) work from **"~984 questions"**. Production holds **2,267 active** (the 984 pre-dates the 480-question Turkish culture pack).
2. They plan around **"no widget, no streak"**. Android widgets shipped in 1.0.3–1.0.7; a forgiving rhythm shipped in 1.0.7; a "Ritminiz: N gün" counter exists on the calendar.
3. They assume **iOS push, WidgetKit and TestFlight** are P0/P1. A standing owner constraint (no paid Apple account) makes that plan inapplicable.
4. **Five North Star definitions** exist across the reports; the repo adopted **W3C** (joint reveals on ≥ 3 separate days in the last 7) with **no numeric target recorded anywhere**.
5. The 1.0.9 audit lists **Günün hâli and Bu akşam konuşalım as shipped scope**; both were removed from the UI in builds 35–36. The retention thesis of 1.0.9 changed after its rescore.
6. **Günün karesi** is "deferred to 1.1" in one document and "rejected" in another.
7. The earlier **"Atcha 72/71/71 vs Paired 73/73/74"**, **"79–82"**, **"76 vs 69"**, **"77 overall"** scores come from **four self-built rubrics that cannot be compared**; they are *not* a trend. This document does not use any of them.
8. The research protocol says high-intensity sexual content is **blocked by constraint**; build 38 shipped two adult packs (Arzu, Cesur Gece; 120 questions, R2 asks "at most one per round") under mutual opt-in, with **no expert review** (§17, §33).
9. `docs/design-direction.md` still says three tabs; the app has five.
10. `PROGRESS.md` lists builds 34–41 at the **end** of the file; the top of the file stops at build 33.

### 2.5 Previously deferred ideas — decision table

(Origin, reason, and status are from the earlier documents; **Evidence now / Value / Effort / Decision** are this phase's judgement. Value and effort: H/M/L. "Research" = not decidable without evidence this phase could not obtain.)

| Idea | Origin | Why deferred | Evidence now | Value | Effort | **Decision** |
|---|---|---|---|---|---|---|
| **Küçük jest** (small act derived from the partner's answers) | 1.0.9 audit §19.5; RESCORE §6.1 | interpretation and personalisation complexity | gratitude "find-remind-bind" and capitalization literature [S]; no study of app-suggested gestures; inference from free text is the risky part | H | M | **Build v1 from *explicit requests* only (P2); no inference** (§32) |
| **Relationship intelligence / memory continuity** | RESCORE §6.2 | "needs its own consent and product decision" | KVKK profiling and special-category risk [L]; no benefit evidence | M | L | **Reframe as "Hafıza": the couple's *own words* returned (rules, consented). Research further for anything inferential** (§31) |
| ~~**Screen lock**~~ | audit L328/999; RESCORE §6.5 | no spec | Paired has it [P 9211]; standard privacy expectation | M | S | ~~Build (P1)~~ **Removed by owner decision, 26 Oct 2026 (A5)** |
| **Then-vs-now re-asks** | audit §19 (58/100); RESCORE §6.5 | v1.0.9 scope | longitudinal self-report is a standard design; answers are not versioned today | M-H | S-M | **Build inside the quarterly review (P2)** |
| **Günün karesi** (sealed daily photo pair) | audit §19.6 (64/100, "first to cut") | lowest evidence; photo privacy | none for couples | L-M | M-L | **Reject** |
| **Family-tinted paper / semantic colour** | audit §21; RESCORE §6.3 | "contrast gap" | Paired's colour coding is a real scan-speed advantage [P]; `AtchaHue` (seven hues) already exists since b35–36 | M | S | **Improve (P2)**: carry `AtchaHue` onto papers and rows (partly overtaken by b35) |
| **Merge Geçmiş into Biz** | audit §18.4 | manager kept five tabs | five tabs mirror Paired | – | – | **Keep separate; add cross-links and the Kartpostal shelf in Biz** |
| **Mood history / charts** | audit §24 ("v1.1+, if ever") | sensitive | no benefit evidence; health-adjacent under KVKK | L | M | **Do not build** |
| **Günün hâli (mood) revival** | built b33, removed b35 | "homework"; low use | 1 row ever | L-M | S (server exists) | **Research further**; keep dormant until month-scale data exist |
| **"Bu akşam konuşalım" revival** | built b33, removed b36 | removed from UI | 1 topic ever | M | S (server exists) | **Re-use the server mechanism to *schedule the monthly conversation* (P1)**, not as a standalone feature |
| **iOS remote push + widget** | audit header; RESCORE | no paid Apple account | platform docs; iOS retention matters [M] | H | external | **Owner decision; out of 1.1 scope** (cost is account fee + effort, not research) |
| **Streak with loss framing** | audit §19.1; RESCORE | contradicts owner decision | Silverman & Barasch 2023 ✔ shows broken streaks lower later engagement [S], but the answer is *no loss state*, not repair-sales | – | – | **Do not build** (§26) |
| **BERT / on-device text similarity; AI narrative** | PROGRESS 11 Oct; audit §24 | consent, accuracy (negation 0.88 "similar"), +130 MB | accuracy defect documented; special-category data | – | L | **Do not build**; delete the untracked 137 MB model |
| **Weekly "uyum" bars** | PROGRESS 11–13 Oct | removed after 2 days | agreement ≠ compatibility [P: Sened 2017; Simpson 2003] | – | – | **Reject (confirmed)** |
| **Expert review badges** | uzman protocol; all six reports | no reviewer | **zero** reviews recorded; every item `editorial` | H (trust) | M | **Advisory slot first (P1); no badge before ≥ 1 reviewed subset** (§33) |
| **Share cards with attribution** | report 1; WS9 | privacy; no measurement | Agapé "160,000 installs" is a university release about one TikTok [M]; causal weight unverified | M | S-M | **P2, consented lines only** |
| **Journeys (multi-day)** | PROGRESS 1.1; schema exists | content cost | 3 DB rows; no client; guides used 4× | L-M | M | **Research further**; do not build |
| **Seasonal events engine** | PROGRESS | unclear | season tags already bias selection | L | M | **Defer** |
| **"Aklımdasın" one-tap signal** | reports 1, 5, 6 | obligation risk | Widgetable "Miss you"; ethics concern | M | M | **Research further**; never with counters |
| **Voice/video, full chat, stickers** | reports 1, 5; synthesis | WhatsApp overlap | – | L | L | **Reject** |
| **Hard paywall, weekly plan, lifetime, breakup penalties** | reports 1, 5 | brand | – | – | – | **Reject (carried)** |
| **RevenueCat; PostHog** | reports 5, 6 | KVKK foreign transfer; cost | – | – | – | **Keep not adopted** |
| **A/B tests of onboarding or push** | report 6 | traffic | ≈170 couples/arm needed (standard power calculation) | – | – | **Defer** until traffic |
| **Adaptive reminder timing (bandit)** | report 3 | premature | – | – | – | **Defer** |
| **Outcome measurement + 5–10 beta couples** | audit §27.3; RESCORE §6.4 | not yet run | N = 1 | H | S | **P0** (§34) |
| **Item-level "Bilimsel temel" screen** | report 2 | needs ledger | ledger exists (44 sources, all DOIs resolve); item links wrong (§17) | M | M | **P1 after re-tag** |
| **Controlled efficacy study; Turkish outcome scale** | report 2 | scale + sample | no Turkish validation checked here | H (credibility) | L | **Research further** |
| **Semantic near-duplicate detection** | report 5 | repetition complaints | production audit found **6 near-duplicate pairs in 2,267** | L | S | **Reject as unnecessary**; the programmatic check suffices |
| **Adult content expansion** | build 38 | – | no review; R2 present (§17) | – | – | **Hold; re-audit with a sexual-health reviewer before any expansion** |

## 3. Methodology

### 3.1 What this phase was (and was not)

A **research and planning phase**. No application code, Flutter implementation, backend code, migration, production data, deployment, notification, UI component or feature was created or changed. The repository's working tree was clean throughout (the only untracked path, `assets/models/`, pre-dates this phase). The deliverable is documentation plus a *new, separately labelled* Figma file.

### 3.2 Sources used and how each was handled

| Source | How used | Safeguard |
|---|---|---|
| **Repository** (code, migrations, docs, PROGRESS) | Reconstructing current state; counting; checking that prior documents match code | Code is treated as truth, docs as claims (several stale statements are logged in §2.4) |
| **Paired screenshots** (17, `~/Desktop/paired_ss`) | Re-inspected one by one | Only what is visible is credited |
| **Atcha build 41 renders** (harness, scratch folder outside the repo) | UI audit | Fixture data; stale states flagged; not a live device |
| **Atcha build 34 real-iPhone screenshots** (24 files, owner-supplied) | Real-device grounding | Pre-dates builds 35–41 |
| **Production database, read-only** | Aggregate counts and *seed content* (questions, packs, evidence ledger, event names). Every statement ran inside `begin transaction read only … commit`. No answer text, message text, memory, photo or name was selected | Result sizes small; one couple exists; see §4 |
| **Peer-reviewed literature, standards, official sources** | Verified one by one (see §3.3) | Existence, authorship, year, venue checked against Crossref (DOI/metadata) or the primary page; claims about *what a paper shows* are labelled by how they were checked |
| **Web research by 7 parallel research agents** | Relationship science, attachment and measures, Turkish context, Gen Z digital relationships, competitive landscape, gameful design and retention ethics, recommender/privacy/analytics | Agents' notes were treated as *leads*, not facts: the citations I rely on were re-verified, and unverified items are labelled |
| **Prior ChatGPT "deep research" reports (6)** in `docs/research/deep-research-2026-10/` | Reading prior conclusions and the deferred-ideas list | Every URL in them carries `?utm_source=chatgpt.com`: they are *model-generated reviews*, not human-verified literature reviews |

### 3.3 Evidence hierarchy and tags

| Tag | Meaning |
|---|---|
| **[S]** | **Scientific evidence** — peer-reviewed publications, meta-analyses, validated measures; existence verified (✔), the *claim* is as the paper states it |
| **[P]** | **Paired evidence** — Paired screenshots (referenced by filename or number), Paired's own pages and support articles, and the one peer-reviewed Paired evaluation |
| **[A]** | **Atcha implementation** — code, migrations, content as shipped in production, and renders of the current build |
| **[U]** | **Atcha usage** — read-only aggregate usage of the one production couple (N = 1, builder-confounded) |
| **[C]** | **Cultural evidence** — Turkish official statistics, Turkish studies and Turkish-language community sources. Within §6–§7 these are refined as **[TR]** (evidence from Turkey, with tier T1–T4), **[INT→TR]** (international evidence extrapolated to Turkey) and **[INF]** (inference) |
| **[I]** | **Inference or design judgement** by the author |
| *[M]* | *Supplementary:* market, company, store listing, press or vendor claim (Tier 4; never a scientific claim) |
| *[L]* | *Supplementary:* law, regulation or platform-policy text, read but **not legal advice** |

Confidence: **HIGH** = replicated or primary-source-confirmed and directly applicable; **MEDIUM** = supported but indirect (different population or setting), or one strong source; **LOW** = single weak source, extrapolation, or my judgement.

**Tier discipline:** (1) meta-analyses, RCTs, systematic reviews and regulator texts; (2) well-designed primary studies; (3) reviews, practitioner research, institutional pages; (4) vendor blogs, press, store pages, app reviews. Tier-4 evidence is never used for a recommendation without a Tier-1–3 anchor or an explicit LOW label.

**Turkish evidence rule.** Every Turkish-context claim is tagged one of: *Turkish evidence* (a Turkish sample or Turkish official statistic), *international evidence extrapolated* (a foreign sample the claim is applied to Turkey), or *inference*.

### 3.4 Verification actually performed

- **44 of 44** DOIs in the production evidence ledger resolve (Crossref) to a work whose title, first author, year and venue match the ledger entry (one year off by a publication-date convention). This verifies *identity and existence*; it does **not** verify that the one-line "shows / limits" summaries in the ledger are faithful, which was spot-checked only.
- **A further set** of references used in this document (measures, interventions, response formats, peak–end rule, partner phubbing, and others) was resolved against Crossref by title/author/year; each is marked ✔ in §45.
- **Production content export**: 2,267 active questions analysed programmatically and read by hand in samples (§17).
- **Screens**: 17 Paired screenshots, 15 Atcha build-41 harness states and 3 build-34 device captures were each opened and read; the other harness PNGs (~230) were inventoried by file name only, not individually viewed.

### 3.5 Scoring discipline

- Weights fixed *before* scores.
- Every score is a **point estimate with a range**; ±6–8 points is "same band".
- No earlier audit score is reused; where an earlier document reported one, I note only that it is not used.
- Each scorecard also reports **a robustness view** (equal weights; excluding the criteria the owner chose to optimise).
- A score without evidence is not given; it is marked **INSUFFICIENT EVIDENCE**.

### 3.6 Decision-making method

Candidates for 1.1 were scored on a **transparent weighted formula** (§39): relationship value 30, evidence confidence 20, ethical retention potential 15, differentiation 15, feasibility 10, safety/privacy fit 10 (each 0–5 → 0–100), minus 3 points per risk level (0–5). Dependent or component candidates are merged into their parent so they cannot be counted twice. A **Pareto frontier** of benefit against cost shows which candidates are never dominated.

## 4. Evidence limitations (read before relying on any number)

1. **Production = one couple.** 2 profiles, 11 couple rows, exactly **1 couple with two members**, 22 days of data (created 5 Oct 2026). One partner builds the app. Usage findings are *leak-finding*, never estimates. Any claim that a 1.1 feature "will raise retention" would be **unsupported**; every such claim in this document is a hypothesis with a measurement plan.
2. **No live device pass of build 41.** The phone screen was off during capture; renders come from a harness with fixture data and stale states. On-device motion, performance, haptics and real-photo density are unobserved this phase.
3. **Paired judged from 17 static screenshots** (iOS, English UI, Turkish store region). Onboarding, reveal, notifications, widgets and the paywall plan page were not seen.
4. **Prior research reports are model-generated** and contain unsourced figures; they are used for *direction*, not *evidence*.
5. **Content scores are editorial** (§17.3, question-bank rubric): they rank items against each other, not against external validity.
6. **No user research was performed**: no interviews, no usability tests, no card sorts. Turkish "naturalness" and Gen Z claims are my reading plus the literature, and are flagged as hypotheses to test with native speakers.
7. **Legal and clinical review was not obtained.** KVKK, App Store/Play, consumer-law and clinical-safety statements in §33 are research summaries, not legal or clinical advice.
8. **Competitor facts** are public-store data and company statements with dates; widget internals, push cadence and onboarding flows of competitors are unverified.
9. **Relationship science limits.** Most relationship research is observational, WEIRD-sample, heterosexual-couple-weighted, and short-term; effect sizes are small to moderate; digital-intervention meta-analyses show high heterogeneity and risk-of-bias problems. *Nothing in this document supports telling a user that Atcha improves their relationship.*
10. **Research tooling failed for the agents.** Web search and web fetch returned a backend error on every call for all seven research agents; they pulled sources from the Crossref, PubMed, OpenAlex, Europe PMC and Open Library APIs, from direct HTTP fetches of public pages, and (the competitor and Turkish passes) from the built-in browser and, for the competitor pass, Apple's public iTunes feeds. **Reddit and Ekşi Sözlük were blocked and not bypassed; Google Play reviews were not pulled.** Several sources were therefore read at abstract level only; each reference list says which.
11. **Figma stopped at the Starter plan's limits.** The plan allows three pages and the MCP tool-call cap was reached after about fourteen calls: **the monthly-review frames (M1–M11) are in Figma; everything else is specified in documents** (§41), plus a static HTML concept board.
12. **Process disclosure.** During early API requests two research agents briefly placed the account email address in the *User-Agent* header sent to Crossref, PubMed, OpenAlex and Europe PMC. Both removed it as soon as they noticed; no other personal data was sent. Earlier verification calls by the lead analyst used a placeholder contact address; the final bibliography check (§45, `ATCHA_1.1_REFERENCES.md`) sent only a generic tool name and no contact address.
13. **Single-author synthesis.** The recommendations are one analyst's judgement over verified inputs; the roadmap should be challenged by the product manager and, for content safety, by a Turkish clinician.

## 5. Relationship science (what supports Atcha, and what does not)

**How this was done.** Two research passes (core constructs; attachment, measures and sequencing) matched every reference against Crossref (authors, year, title, journal, DOI) and read the abstract of 152 of 170 core references (the other 18 are tagged *bibliographic only* and are leaned on only for what their titles state); every effect size quoted comes from an abstract that was read. **Web search and fetch tools failed all session**, so sources were pulled from the Crossref, PubMed, OpenAlex and Europe PMC APIs. I independently re-resolved the 44 DOIs of Atcha's own evidence ledger and a further set (§3.4).

**Reading rule for every number.** Most effect sizes are correlations from self-report, mostly cross-sectional, in **Western, mostly heterosexual, often volunteer samples**. **None of the intervention trials found was run in Türkiye.** Treat effect sizes as illustrations, not forecasts. *Nothing here supports telling a user that Atcha improves their relationship.*

### 5.1 Twelve conclusions that shape the plan

1. **Responsiveness, not disclosure alone, is the mechanism.** Closeness grows when one partner discloses and the other responds with understanding, validation and care (Laurenceau et al. 1998; Reis 2007). *Every reveal needs a response affordance* (§18.5) and the monthly review exists to create a **conversation**, not a data point.
2. **Agreement is not compatibility; never reward matching.** Couple similarity explained **< 0.5%** of satisfaction variance after actor and partner effects in three national samples (Dyrenforth et al. 2010); actual similarity does not predict attraction in *existing* relationships (Montoya et al. 2008); machine learning could not predict pair-specific romantic desire from > 100 pre-meeting traits (Joel et al. 2017).
3. **"How well do you know me" is a weak signal and can hurt.** Empathic accuracy correlates *r* = .13 with satisfaction (Sened et al. 2017); accuracy about threatening thoughts lowered closeness (Simpson et al. 2003); asking beats imagining (Eyal et al. 2018).
4. **Positive sharing is the safest, best-supported content lane:** good-news sharing with active-constructive responses (Gable et al. 2004, 2006), specific *other-praising* appreciation (Algoe et al. 2010, 2016), novel shared activity (Aron et al. 2000). Effects are small to moderate; *forced gratitude can misfire* when the partner is low in responsiveness (Algoe & Zhaoyang 2016).
5. **Gottman-derived numbers are not safe in copy.** The 5:1 ratio, ">90% divorce prediction" and "86% vs 33% turning toward" are institute claims; the peer-reviewed prediction work is small-sample and its accuracy **drops precipitously on cross-validation** (Heyman & Slep 2001); a positivity-manipulation experiment found no main effect (Gottman & Tabares 2018). Use the *ideas* (gentle start-up, repair, appreciation), never the numbers.
6. **Structured check-ins with feedback are among the best-supported brief couple interventions** (Marriage Checkup; Cordova 2014; Trillingsgaard 2016; Doss et al. 2022) — **annual or twice-yearly, therapist-led**. A 21-minute neutral-observer reappraisal preserved marital quality in one RCT (Finkel et al. 2013; no independent replication found). **A monthly self-guided cadence is untested.**
7. **No score, no prediction.** In 43 longitudinal studies, relationship-specific self-reports explained up to 45% of satisfaction variance at baseline but up to 18% at study end, and **change was largely unpredictable**; actor reports predicted 2–4× more than partner reports (Joel et al. 2020).
8. **Stress communication and dyadic coping are the strongest context lever** (72 samples, *r* = .45; Falconier et al. 2015), and outside stress amplifies reactivity to everyday events (Neff & Karney 2009): *ask about outside stress before relationship topics.* Turkish samples exist but are small and cross-sectional.
9. **Sexual communication: quality beats frequency** (*r* = .43 with relationship satisfaction vs .31 for frequency; Mallory 2022); disclosing *dislikes* was tied to worse outcomes unless the partner was seen as responsive (cross-sectional) — support for **mutual opt-in, likes-first prompts, no frequency counters**.
10. **Recalled history is biased** (Karney & Coombs 2000): *stored originals* are stronger evidence than prompted recall — the case for the Kartpostal and *Then vs now* built from their own words.
11. **Rewards and streaks carry motivational risk** (expected tangible rewards undermined intrinsic motivation across 128 studies; Deci et al. 1999 — adjacent evidence): informational recognition (a memento) beats contingent rewards.
12. **Treat every effect size as a hypothesis to test in Atcha with controls.** Pre/post-only designs overstate effects (d = .35 vs .06 controlled in lower-income samples; Hawkins & Erickson 2015).

### 5.2 Attachment: use the theory to organise *functions*, never to classify *people*

- Adult attachment is **dimensional (anxiety, avoidance), relationship-specific and fluctuates within a person**; a static "style" label is unsupportable and categorical types are contested. **No validation exists that attachment can be inferred from answer behaviour** (interview vs self-report converge at *r* ≈ .09) — **so Atcha must never infer it, even internally** (§38 N3).
- **Organise the bank by function:** safe haven, secure base, responsiveness/appreciation, repair, autonomy/space, shared meaning (rituals, memories, activities). The ritual literature supports shared-meaning items (Crespo et al. 2008; Fiese et al. 2002); shared activities help only when **both** partners are dedicated and responsive (Girme et al. 2014).
- **Personalise by explicit choice** ("Bu ay neye ihtiyacımız var?"), never by latency, skip rate, wording or sentiment.
- **Licences:** the ECR/ECR-R are free for non-commercial research but **not for commercial purposes without permission**; treat the ECR-RS alike until cleared. Atcha does not need them.
- **Language guardrails:** never explain a conflict by attachment ("you were triggered because you're anxious"); never imply equivalence to therapy; write *"research on couples suggests"*, not *"attachment science proves"*.
- **Depth is worth offering:** people **underestimate** how connecting deep talk is (Kardas, Kumar & Epley 2022; mostly strangers) — but vulnerability can backfire if the expresser doubts the reassurance (Lemay & Clark 2008), so depth stays **opt-in, tiered and skippable** (§19).

### 5.3 Independent answering, order and framing (the design science behind the monthly review)

| Question | What the evidence says | Design consequence |
|---|---|---|
| Why answer before seeing the partner? | Exposure to others' answers raises agreement and confidence, **not accuracy** (Lorenz et al. 2011); a spouse's presence raises agreement (Zipp & Toth 2002) | **Sealed reveal is well founded**; edits only before reveal; never show partner content on the compose screen |
| Does independence remove bias? | No: **the partner is the third party who will read it** (impression management; Tourangeau & Yan 2007) | **A private lane and skippable items in every review**; say what will be revealed *before* answering |
| Does question order matter? | Preceding specific questions can shift general judgments (assimilation/contrast; Schwarz, Strack & Mai 1991) — size on relationship items unknown | **Fixed order and block position, identical every month and for every couple**; hearts before recall prompts (inference) |
| Is any full sequence supported (positive memory → appreciation → perspective → difficulty → repair → future)? | **No direct test of the sequence, of positive-first vs negative-first, or of monthly vs other cadences**; components each have partial support | Label it internally a **reasoned synthesis**; use descriptive step names; time-box difficulty; **never end on an unresolved difficulty** |
| How should differences be shown? | Partner judgments track each other only moderately (*r* = .47; Fletcher & Kerr 2010); **perspective-getting beats perspective-taking** | **"Two vantage points"**; no mismatch/gap/concern wording; an optional symmetric curiosity prompt |
| How should a hard topic open? | Softening **tone** keeps a partner engaged; **indirectness** does not produce change; direct strategies predicted change at 12 months (Overall et al. 2009; McNulty & Russell 2010) | A **specific, owned statement** ("Bu ay … yaşadım; ihtiyacım …"), never "we need to talk" |
| What can a 1–5 heart mean? | One person's appraisal of one named construct, comparable only to their own earlier answer; numeric labels and cultures shift answers (Schwarz 1991; Harzing 2006); small changes can be noise (Turkish CSI-4 test–retest .71) | **Words not numerals; no total, average, zone or arrow; within-person trend only, on request** |

### 5.4 What is **not** known (the honest list)

- **Product-specific causality**: no study tests an asynchronous, simultaneous-reveal, two-phone question format; the reveal rule is a design inference.
- **Cadence**: monthly reflection is untested.
- **Emoji/reaction evidence** in couples: essentially absent.
- **Culture**: Turkish-specific evidence is small and cross-sectional; nothing found on money or sexual communication in Türkiye; **no Turkish adaptation was found** of the Perceived Partner Responsiveness, Dyadic Coping or Inclusion-of-Other measures (gaps, not proof of absence).
- **LGBTQ+ and non-married couples**: only bibliographic-level references; the evidence base is overwhelmingly heterosexual couples.
- **Replication**: capitalization, self-expansion experiments and the Finkel reappraisal trial lack large independent preregistered replications.

### 5.5 Which constructs are product, which are research-only, and which must never become a score

Legend: **P** = useful *in the product* as a conversation prompt with a response path; **R** = useful *only for research* (the cohort, a later controlled study); **✖** = **must never be reduced to a score or label**, in the product or in analytics shown to anyone. "Heart" means the one-to-five frequency item of §23.2, which reveals *positions in words*, never a number.

| Construct | P | R | ✖ | Why |
|---|:-:|:-:|:-:|---|
| Perceived partner responsiveness (felt) | ✔ (a heart; response chips) | scale (PPRS) | ✔ | the mechanism; a score on it would rate the partner |
| Attachment security / anxiety / avoidance | ✖ as a label; **functions** (safe haven, secure base) as prompts | ECR-R (licence needed) | ✔ | dimensional, relationship-specific, fluctuating; no validated inference from behaviour |
| Emotional intimacy, self-disclosure | ✔ (invitations, tiered depth) | — | ✔ | disclosure helps only when met with responsiveness |
| Trust | ✔ (as a topic) | scale | ✔ | a number would weaponise a fragile thing |
| Commitment | ✔ ("what are we ready for") | investment model | ✔ | a number invites a verdict |
| Appreciation, gratitude | ✔ (the best-supported lane) | — | ✔ | counting thanks turns it into a chore |
| Capitalization (good news) | ✔ | — | ✔ | the response is the point |
| Conflict and repair | ✔ (repair, never "conflict health") | observational coding | ✔ | no ratio, no prediction (§5.1 #5, #7) |
| Autonomy, space | ✔ | — | ✔ | difference is not failure |
| Support and support matching ("what kind helps") | ✔ | — | ✔ | received support can backfire; ask the *kind* |
| Communal / dyadic coping | ✔ ("outside stress" first) | DCI | ✔ | strongest context lever; never rate the partner's coping |
| Self-expansion, novelty | ✔ (date ideas, shared tasks) | — | — | a safe, enjoyable lane; do not promise long-run effects |
| Relationship-maintenance behaviours (small gestures) | ✔ (Küçük jest, explicit wishes only) | — | ✔ | a gesture counted is a gesture cheapened |
| Shared rituals, shared meaning, positive memories | ✔ (Kartpostal, Geçmiş) | — | ✔ | meaning, not achievement |
| Physical affection (non-sexual) | ✔ (gentle, optional) | — | ✔ | — |
| Sexual intimacy "where appropriate" | ✔ **only** with both partners' opt-in, never a default | — | ✔ | special-category data; no performance or frequency scoring |
| Practical coordination, household load | ✔ ("kim hatırlıyor?") | — | ✔ | name the load; never rank the partners |
| Financial stress | ✔ with both partners' opt-in | — | ✔ | high Turkish salience (§6); sensitive |
| Family and social context | ✔ (a "family map", bilateral) | — | ✔ | a third voice, not a verdict |
| Digital boundaries, phubbing, social-media behaviour | ✔ (norm conversations) | scales | ✔ | monitoring is the commonest digital abuse; never rate a partner's use |
| Jealousy | ✔ **only** with a healthy-norm anchor | scales | ✔ | control is violence in official instruments (§6.4) |
| Empathic accuracy ("how well do you know me") | ✖ | lab tasks | ✔ | weak and can hurt closeness (§5.1 #3) |
| Relationship satisfaction (CSI-4 / İDİ-4) | ✖ | **the cohort's outcome measure** | ✔ | a "health score" is the product Atcha refuses to be |
| Compatibility / similarity | ✖ | — | ✔ | agreement ≠ compatibility (§5.1 #2) |

**Reading.** Almost every construct earns a place as a **prompt**; **none** earns a score. The only things measured with numbers are **research instruments in the consented cohort** (İDİ-4 as an outcome, never shown to the couple) and **product-health counts** (§34).

## 6. Turkish context: family, gender roles, safety, religion, money, language

**Evidence and limits.** A dedicated pass (26 Oct 2026) used official statistics (TÜİK), peer-reviewed Turkish studies and press coverage of surveys. Labels: **[TR]** Turkish evidence (T1 peer-reviewed · T3 survey/official · T4 community pages, vocabulary only) · **[INT→TR]** international evidence extrapolated · **[INF]** inference. **Web search was unavailable to the agent** (backend error), so it worked through publisher pages in the browser pane; **PDFs were unreadable** (the full Hacettepe 2014 report, KONDA and KHAS decks), so those are cited through official bulletins or journalism. **No expert was consulted; nothing here is legal, clinical or medical advice.** **Overall confidence: MEDIUM** — HIGH where the source is an official statistic, **LOW** for anything about what Turkish *couples under 30* do (most national numbers are ever-married, all ages).

> **Standing caveat.** TÜİK's *Türkiye Aile Yapısı Araştırması* (TAYA 2021) percentages about marriage, ceremonies and divorce describe **ever-married people of all ages**. They mix grandparents' and parents' cohorts with today's 25-year-olds. Read them as "what Turkish society has done", not "what Atcha's user's generation does".

### 6.1 Ten things a Turkish couples-content writer should know

1. **Family is a normal, variable third voice — "arranged vs love" is the wrong binary.** Ever-married people, last marriage (TAYA 2021): *görücü usulü + own consent* 46.1% · *own decision + family consent* 34.9% · *görücü usulü, own view not asked* 10.7% · *kaçma/kaçırılma* 5.3% · *own decision against family* 2.7% [TR, T3]. Education moves this sharply (71.7% of the tertiary-educated chose themselves *with* family consent vs 10.3% with no schooling). In Turkish emerging adults, **parental approval raised willingness to marry in both a secular and a conservative sample** (Güvensoy & Erdem 2023, three studies, hypothetical vignettes) [TR, T1]. → Write *aile onayı* as a spectrum (informed · consulted · seeking consent · veto), never villain, never ritual default.
2. **Marriage is later, and divorce is front-loaded.** 2025 (TÜİK, 24 Feb 2026): 552,237 marriages, 193,793 divorces; mean first-marriage age **28.5 (men) / 26.0 (women)**; **34.0% of divorces fall in the first five years**; among 15–24-year-olds **96.8% of men and 88.9% of women have never married** [TR, T3]. → The *sevgili* phase is long, and the first years of marriage (in-laws, money, housework) deserve their own content.
3. **Attitudes are more egalitarian than the division of labour.** Time use 2025: women 15+ spend **4h03 a day on household and family care, men 0h58**; employed women 2h38, employed men 0h47 [TR, T3]. Yet 82.6% say women's work is valuable and 93–95% report joint decisions on holidays, eating out and relatives (TAYA) [TR, T3]. The category includes childcare, so the gap is partly parenting [INF]. → "Iş bölümü" prompts must separate *what we think is fair*, *who actually does it this week*, and *who notices it needs doing* — the reveal mechanic is well suited to showing that difference.
4. **Money is the most common stated strain and a marriage barrier.** Married people reporting "frequently or always": spending 5.6%, inadequate income 4.9%; among those not planning to marry within three years, 11.9% cite income (men 22.5% income + 11.2% job insecurity). Youth (15–24) unemployment 15.3%, NEET 23.3% (women 30.9%); 52.0% of employed youth satisfied with earnings [TR, T3]. A 2022 urban survey (KHAS, press coverage only): 48% of women vs 19% of men had **no bank account of their own** [TR, T3–T4].
5. **The in-law relationship is two-sided.** A qualitative study of 16 mothers found supportive mothers-in-law *more* common than destructive ones; "elders' interference" is the **second** divorce reason for men (11.0%) but not in women's top three; women married under 18 report more mother-in-law rejection [TR, T1 + T3]. The claim "kayınvalide is the main divorce cause" is **not supported nationally**. → Bilateral prompts, include *destek* as well as *karışma*, never script the "kötü kayınvalide".
6. **Young women face the highest exposure to violence, and most tell no professional.** 2024 national survey (18,275 women 15–59): last-12-month exposure was **highest at 15–24 in every type** (psychological 15.2%, digital 7.3%, stalking 5.8%, economic 4.6%, physical 3.8%, sexual 1.8%); **47.7% told no one** about the latest partner violence, and the commonest confidant (31.8%) was a woman in her own family [TR, T3]. → Safety design is part of the content job (§33).
7. **Religion is a spectrum and a privacy category.** KONDA uses a 3-cluster and a 9-cluster lifestyle typology, not a binary; self-described *dindar* fell 55% → 51% between 2008 and 2018 (journalism on KONDA); a 2011 World Values Survey analysis found **traditional gender-role beliefs predicted conservative sexual attitudes more strongly than religiosity** [TR, T1–T3]. Under KVKK art. 6 religion/belief and sexual life are special-category data (§33).
8. **Intimacy content: old, thin evidence; a real legal flag.** A 2015 national survey shows a **gender double standard on premarital and extramarital sex that women also endorse** (Savaş & Yol 2023); no representative data on sexual communication among 18–30 couples was found [TR, T1]. → Frame as *yakınlık*, mutual opt-in, no moral valence, no marital-status expectation (§17, §33).
9. **Language carries class and register.** Natural: warm **sen**; *sevgilin*, *eşin*; kinship terms (*kayınvalide, görümce, elti, bacanak, yenge*). Translationese is noticed instantly (§6.7) [INF, needs a native copy review].
10. **The things you cannot see in the data.** No Turkish data was found on bayram visiting, *kız isteme* among under-35s, rent and co-residence, long-distance couples, or partner-monitoring and location-sharing norms (§6.8). **Do not state any of them in product copy.**

### 6.2 Family, in-laws and rituals — what it means for Atcha

- **Ritual vocabulary is the strongest official source** (TAYA 2021, ever-married, all ages): *kız isteme* 89.9% · *söz kesme* 86.1% · *nişan* 81.8% · *kına gecesi* 84.4% · *düğün* 87.7% · *çeyiz serme* 60.3% · *başlık* 13.3% · *evlilik sözleşmesi* 1.4%. **No data on whether under-35s still do these in the same proportions** [TR, T3].
- **Differentiation of self** (family-of-origin autonomy) tracks marital adjustment in a 113-couple Turkish sample (Işık et al. 2020), but **the Turkish adult validation did not support the English item structure** (46 items → a revised 20-item four-factor model). → If Atcha ever borrows differentiation-style items, **write them natively and do not assume the English structure works** [TR, T1].
- **Kağıtçıbaşı's "autonomous-related self"** (autonomy *and* relatedness coexist) fits "close to parents, expecting autonomy in the couple" [TR, T1, older; INF on fit]. This is the right frame for the *aileler* topic (§7.1 finding 12).
- **Content moves:** a "family map" topic without a verdict (*"Ailen seni ne kadar tanıyor?", "Onay gelmezse biz ne yaparız?"*); bilateral in-law prompts (any sex); an optional, ritual-neutral *isteme / söz / nişan* pack (who speaks, who is invited, which parts we keep or skip) — **not a default step**, and **no başlık content at all**; a *bayram ve aile ritmi* pack with neutral options (where, how many visits, who calls, who cooks, who pays for gifts, what is non-negotiable, *"ailem yok / farklı şehirdeyiz"* options).

### 6.3 Gender roles and household

- Tasks by sex (TAYA, tasks done by a household member): childcare women 94.4%, laundry/dishes 85.6%, cooking/cleaning 85.4% [TR, T3]; 35.8% say a woman's primary duty is childcare and housework; 83.1% say children should care for parents in old age; 66.9% say a working child should contribute financially to parents [TR, T3].
- **Do not assume** that "traditional" attitudes are uniform (82.6% and 35.8% can be held by the same people), that attitudes predict who does the dishes, that all women want paid work or all men reject housework, or that the provider expectation falls only on men (men cite income and job security as reasons not to marry).
- **Content moves:** *"evdeki görünmeyen işler"* and *"kim hatırlıyor?"* rather than "erkekler/kadınlar"; a care-work prompt (parents, siblings, children, partner's family); in money prompts the sub-topic *"kendi hesabın var mı / ortak hesap"*.

### 6.4 Safety facts that shape the design

- **Prevalence is not comparable across surveys, so Atcha says nothing about trends.** 2024: lifetime psychological 28.2%, economic 18.3%, physical 12.8% (all women 15–59, citizens, *any* perpetrator). 2014 (Hacettepe): lifetime physical and/or sexual **partner** violence 38% of ever-partnered women. Different populations and perpetrators: **do not tell users that violence has "fallen" or "risen"** [TR, T3]. KONDA's 2025 report (press coverage) gives different figures again (physical 26%, digital 14%); **use as direction only**.
- **Control is violence in the official instruments** — psychological, economic, digital and stalking behaviours are all measured as violence. Partners/ex-partners were 15.7% of digital-violence perpetrators and 32.1% of stalking perpetrators in 2024; jealousy is named as a reason for partner violence, more by the youngest women [TR, T3].
- **Turkish evidence on jealousy norms and partner monitoring is mostly measurement studies on students; there is no prevalence or norm data** on location sharing, password sharing or phone checking in couples. **LOW confidence; do not assert norms** [TR, T1; INF].
- **Resources (official)** *(background only — not used in the plan after owner review, 26 Oct 2026: Atcha ships no resource cards and no KADES reference)*: **112** (emergency) · **ALO 183** (Sosyal Destek / Şiddetle Mücadele Hattı; 7/24, free, WhatsApp line, sign-language video line) · ŞÖNİM centres in 81 provinces · Law 6284 protective orders (up to six months, renewable; free to apply). **Whether and how Law 6284 covers unmarried, non-cohabiting dating partners is a legal question** (the Ministry page names spouses, children, family members under one roof, stalking victims and separated persons) [TR, T3; INF]. **Verify every number, name and availability on the day before it goes into an app.**
- **Gaps:** official framing is built around women, children and family members; **no equivalent was found for male or LGBTI+ victims** (the UN CEDAW recommendations quoted on UN Women's page ask for a multilingual 24/7 hotline and protection for lesbian, bisexual and transgender women). An expert must advise on resources for non-heterosexual users.
- **Design consequences** (detailed in §33; the first draft's "discreet persistent help entry" was dropped after owner review, 26 Oct 2026): neutral push text; reveal and answers **never** presented as compulsory; a "güven ve kontrol" thread with healthy-norm anchors; **no in-product prevalence figures**; any future location sharing opt-in per person, revocable, no history.

### 6.5 Religion and belief

- Offer religion/belief only as an **optional, partner-declared "values" topic** with options that include *Dindar* · *Dine saygılı ama pratik yapmıyorum* · *İnançsız* · *Kararsız* · *Konuşmak istemiyorum*, kept **outside any compatibility logic** (there is none in Atcha; §47).
- **Do not infer it from answers, and consider not storing it as a structured field at all** (special-category; §33.2).
- **Do not assume** that religion means conservative on every topic, that secular means autonomous from family, that "religious" means Sunni-Hanafi (Alevi, Christian, Jewish, deist, atheist users exist), or that belief difference is the commonest source of conflict (**no Turkish couple-level evidence found**). Avoid taking sides on *imam nikâhı*, headscarf, alcohol, fasting or gender segregation. **Evidence: LOW–MEDIUM.**

### 6.6 Economics, housing, military service, distance

- **Verified:** youth labour data above; in 2024, 15–24-year-olds moved between provinces for education (448,826), to start/find work (102,660) and as dependants (79,831); higher-education net enrolment 46.3% (women 53.0%) [TR, T3]. So **university-city separation is a common stage of life**, but TÜİK does not say how many *couples* it affects [INF].
- **Parental support is a norm** (TAYA: 83.1% / 66.9% above) — "helping parents" is a real money topic.
- **Military service** remains a life-stage event for young men in a couple (about six months, or one month plus a large *bedelli* fee). **Fees and rules change; the agent could not read the MSB pages and relied on secondary sites — re-check msb.gov.tr before any in-app text.** No Turkish study of military service and couple outcomes was found [INF].
- **Long distance:** no Turkish study found; structural drivers are real (study, first jobs, military service, emigration) [INF].
- **Not verified at all:** rent inflation, home-ownership, share of 25–34-year-olds living with parents, marriage loans. **State none in content.**
- **Content moves:** soft entry to harder (spending style, saving, *borç* → who pays what, helping parents, *bedelli*/wedding costs, *ev/kira ortak mı*); offer both dual-income and single-income framings; *mesafe* and *askerlik/atama/yurt dışı* scenario prompts as **optional packs, not defaults**.

### 6.7 Language and register (all idiomatic judgements are [INF] — need a native Gen Z copy review)

| Area | Natural | Translationese / avoid |
|---|---|---|
| The other person | *sevgilim, sevgilin, eşim, birlikteyiz, çıkıyoruz* (Turkish *o* is gender-neutral) | "partnerim" as default (clinical/foreign to many), gendered *kız/erkek arkadaşım*, *"ilişkiye girmek"* (can read as a sexual euphemism) |
| Address | warm **sen**, short sentences, light humour | formal *siz* (feels like a bank or a survey): *"Kendinizi ne sıklıkla duyulmuş hissediyorsunuz?"* → natural: *"Seni gerçekten dinlediğini en son ne zaman hissettin?"* |
| Engagement | *söz, nişan, evlenme teklifi, düğün* (young); *kız isteme, söz kesme, kına gecesi* (family-facing) | *"evlilik teklifi"* (calqued) |
| Family | *kayınvalide, kayınpeder, kayınlar* (collective), *görümce, elti, bacanak, yenge, aile büyükleri, bayramlaşmak* | *"kayınlarım"* for one person; *"ailenle sınır koy"* (therapy-speak) → *"Ailenle aranızda nasıl bir denge istiyorsun?"* |
| Money | *ev/kira, kira yükü, ortak hesap, borç, harcama alışkanlığı, bu ay sıkışığız* | *"mali uyumluluk", "finansal şeffaflık"* |
| Conflict/control | *trip atmak, hesap sormak, kıskanmak, surat asmak, küsmek, barışmak* (vocabulary seen in community discourse [T4]) | *"sınır ihlali", "duygusal emek", "sevgi dilleri"* (self-help register); *toksik, red flag, gaslighting* — sparingly, explain once |
| Intimacy | *yakınlık, mahrem, konfor alanı* | clinical *cinsellik / cinsel yaşam*; *"seks"* in default copy |
| **Monthly anniversary** | ***ay dönümü / yıl dönümü*** are established words; commercial gift and message sites publish *ay dönümü mesajları*; one community entry describes the custom as "kept in the early months, mostly dropped from the 30s on" | — |

> **What this does and does not support for *Bu Ay Biz* (§21.3).** The *vocabulary* of the monthly anniversary exists and is commercially used [T4]. **How common it is, and among whom, is unverified** — one forum entry and gift-site pages are not prevalence. The monthly window therefore defaults to **the last five days of the calendar month** (§21.5) and offers *aylık dönüm* only as an **optional anchor the couple can choose**; the product **must not describe the custom as "culturally native" or "widely marked"**, and the test is whether couples in the cohort accept it (D4, §22). **Naming caution:** *ay sonu* and *aybaşı* collide with salary and menstrual meanings (§21).

### 6.8 Gaps (explicit) and where an expert is required

**Not verified:** under-35 split of the TAYA mate-choice and ritual items · *kız isteme / söz / nişan / başlık / çeyiz* among under-35s · bayram visiting patterns · *aylık dönüm* prevalence · *"aile görmesin"* privacy practices · partner-monitoring and location-sharing norms · housing, rent, co-residence, marriage loans, "Aile Yılı" policy context · long-distance couples · whether TNSA 2018 had an IPV module · a 2024 partner-only prevalence figure and any methodological critique · KONDA religiosity numbers in KONDA's own tables · MSB fees in primary text · KVKK primary text and Board guidance (read via a republished statute and law-firm summaries) · Apple and Google age-rating rules · the purpose of the "Gelincik Hattı" listed on the Ministry page.

**A real Turkish domain expert is needed for** (in priority order): (1) **IPV/coercive control and healthy-norm content framing** — a women's-organisation practitioner or a social worker experienced in violence-against-women services, plus an advocate for LGBTI+ and male victims; (2) **a KVKK data-protection lawyer** — special categories, explicit consent, cross-border transfer, retention; (3) **a Turkish systemic couple/family therapist** — in-law and family-of-origin content, translation of attachment and conflict items, scale licensing; (4) **a sexologist/sexuality educator working in Turkish contexts** — the intimacy pack; (5) **a family sociologist/demographer** — cohort-adjusting TAYA; (6) **a native Gen Z copy editor** — register and translationese; (7) **a religion-neutral facilitator** — belief-adjacent prompts; (8) **a digital-safety/stalkerware expert** — monitoring, shared devices, notification design; (9) **a consumer-finance researcher** — inflation, rent, *borç*, helping parents.

### 6.9 What Atcha takes from this section

1. **Ship nothing that depends on an unverified Turkish "norm"** — family rituals, bayram patterns and *aylık dönüm* are *optional topics and test hypotheses*, not defaults.
2. **Put the labour gap and the family voice into the topic packs** with neutral, partner-symmetric wording (§19–§20), and — in the monthly review — only as the **both-partners-opt-in** items on household load and on money/family pressure (`lod_01`, `ext_03`, `ext_07` in the Question Bank).
3. **Treat violence statistics as design requirements, not content** — no numbers in-product (§33).
4. **Hold the translationese line**: every new item is written natively in Turkish first and reviewed by a native reader (§18).

## 7. Turkish Gen Z couples and digital life

**Evidence and limits.** A dedicated pass (26 Oct 2026) used official statistics, peer-reviewed literature and Turkish-storefront App Store reviews. Labels: **[TR]** Turkish evidence · **[INT→TR]** international evidence extrapolated · **[INF]** inference. **No representative Turkish survey of young couples' digital practices was found**; the Turkish couple-technology studies located are small, cross-sectional and often 80%+ women; **Ekşi Sözlük and Reddit were bot-walled and not bypassed** (so no forum language); GWI, Ipsos, Kantar, SODEV and Ministry of Youth data were not found; some TÜİK/KONDA figures reach me through press coverage and are flagged. **Overall confidence in the profile: MEDIUM.** Tier-4 language (App Store reviews) shows vocabulary and pain points, **never prevalence**.

### 7.1 Twelve findings that matter for Atcha

1. **WhatsApp and Instagram are the couple's real infrastructure** — WhatsApp 88.6%, YouTube 72.9%, Instagram 68.1% of individuals (TÜİK 2025) [TR]. Atcha does not replace chat; it should be **the one place that is not a chat** and export cleanly to WhatsApp and Stories.
2. **Reply-time expectations are real and violating them hurts**; people expect *faster* replies during conflict (Huang & Yao 2023) [INT→TR]. The reveal-when-both-answered mechanic is structurally good because it removes "seen" signals — **it must never add them** (no latency, "who answered first", last-seen, typing).
3. **Partner phubbing is a small-to-moderate negative correlate of satisfaction** (meta-analytic *rz* = −0.22, 52 studies); two Turkish unmarried-young-adult studies agree; the *perception* of being phubbed matters more than the behaviour [TR + INT]. Atcha must not be a phubbing source — **notification etiquette (few, neutral, batched pushes) is what follows from it**.
4. **Monitoring is the dominant, normalised form of digital abuse** (control/monitoring ≈ 63% vs 24% direct aggression in a 16-study meta-analysis; an Ankara sample agrees). **Turkish users of couple-status apps explicitly ask for partner "aktiflik/çevrimiçi" status *and* report fights over it** [Tier 4]. Default: **no presence, no last-seen, no location, no activity analytics visible to the partner** — which bears directly on Atcha's *default-on* presence (§33.3).
5. **Turkish couple demand sits in widgets, status utilities and games, not Q&A apps** (TR-storefront ratings: Widgetable 20,331; Love8 1,374 vs Paired 133, Between 280, SumOne 161 — none of the three has a Turkish UI) [Tier-4 proxy]. **Turkish language and ₺ per-couple pricing are table stakes.**
6. **Marriage is late and conditional, so the *sevgili* phase is long.** First-marriage age 28.5 (men) / 26.0 (women); 96.8% of men and 88.9% of women aged 15–24 have never married (TÜİK 2025); youth cite "too early", career, uncertainty and money (KONDA 2025) [TR]. **Serve multi-year dating, not only newlyweds** (the stage buckets and `ctx_*` items do).
7. **Youth mood is anxious; hope has fallen** (life satisfaction 70.8% → 53.6% 2017–2025; "hopeful about the future" 66.6% → 44.5%; NEET 23.3%; Habitat 2026, TÜİK) [TR]. **Tone: warm, light, never relentlessly upbeat or achievement-oriented.**
8. **Therapy vocabulary is mainstream, but *labelling the partner* is the harm vector.** Love languages lack strong support for their core assumptions but resonate because they name needs (Impett et al. 2024); "concept creep" and "weaponised therapy-speak" warn against diagnosing a partner. **Use needs and boundaries language about oneself; never assign attachment styles, "narsist", "gaslighting" or scores to the partner.**
9. **AI-written content: the penalty is the label, not the quality.** AI replies made people feel *more* heard until they learned it was AI (Yin et al. 2024; Hohenstein et al. 2023); Turkish 16–24s are heavy gen-AI users (64.9% in 2026), so they will not be shocked — but intimate text that *speaks as the partner* is where authenticity breaks. **No ghost-written messages to the partner; credit "Atcha ekibi" for curation honestly.**
10. **Couple apps decay fast.** Median 30-day retention of 3.3% across 93 mental-health apps (Baumel et al. 2019 ✔); habit formation took 18–254 days and **one missed day did not materially matter** (Lally et al. 2010 ✔) — an argument for forgiving rhythm, **weekly cadence primary**. Turkish reviews: content drought ("300 günden fazladır soru gelmiyor"), unreliable notifications, per-user pricing, **fear of a partner deleting the app, lost memories after a break-up** [Tier 4].
11. **Students are the cost-squeezed core** (dorm places ₺240k–624k a year in Ankara; 1+1 rents average ₺22k a month; youth unemployment 15.3%) and **many couples are likely long-distance within Türkiye** (448,826 young people moved for education in 2024) [INF]. The free tier must be genuinely useful.
12. **Family is a background constraint, not a stated veto** (KONDA 2025: family permission is rarely a stated reason for not marrying; Kağıtçıbaşı's *autonomous-related self*: autonomy and relatedness coexist) [TR]. **"Aileler" is a legitimate topic framed as a joint project**; do not assume one value system.

### 7.2 A qualitative profile (built only from the evidence above)

Lives in WhatsApp and Instagram (plus TikTok/YouTube for the youngest) · a **long, unmarried relationship phase** · **economically pinched and less hopeful** · wants intimacy and closeness from commitment but holds idealised expectations · **torn between autonomy and family expectation** · dislikes being phubbed · **surveillance is part of the repertoire** (and control is the commonest digital-abuse form) · prefers async messaging · heavy AI user, suspicious of AI personas in dating apps · fluent in English-derived relationship vocabulary (situationship, ghosting, "kırmızı/yeşil/bej bayrak"), humorous with flags, mixed on therapy-speak · **price- and paywall-sensitive** · heterogeneous by lifestyle (modern ↔ conservative clusters).

### 7.3 Vocabulary and register (hypotheses to test with native speakers)

- Reviews use **sevgilim, eşim, kocam, erkek arkadaşım**; *"partner"* does not appear in the snippets — **consistent with the §17 F9 hypothesis** that *partnerin* reads as a psychology-blog calque. **Default *sevgilin*; offer *eşin* / *partnerin* at onboarding.**
- Press and slang: situationship, ghosting, breadcrumbing, love bombing, talking stage, FWB, benching, slow burn; **kırmızı/yeşil/bej bayrak**; "sosyal sadakatsizlik" (liking a photo, a follow request). Terms in reviews: mavi tik, aktiflik, çevrimiçi, ss bildirimi, widget.
- **Mistranslation destroys intimacy and gets quoted** ("herkesin sevgilisi" result for *my* partner; Couple Tree, 1★, 2025). Write natively; keep loanwords to a minimum.
- **Bej bayrak** (a harmless quirk) is a natural, light, self-labelling register — for humour about oneself, **never partner evaluation**.

### 7.4 Design implications (and where they land in the plan)

| Area | Implication | Plan |
|---|---|---|
| **Notifications** | ≤ 1 batched notification a day by default; **quiet hours 23:00–09:00 on by default** (Atcha has **no server-side night gate for partner events**, §2); no "partner is waiting" copy; neutral lock-screen text; **reliability beats volume** | §29, A1 pushes ≤ 2 per window; quiet-hours gap logged for P1 |
| **Response-time pressure** | Windows in days; show "ikiniz de yanıtlayınca açılır", never elapsed time; **never display latency stats**; skip without notifying the partner; "partner hasn't answered" is a normal state | §23, §34 (no "who finished first") |
| **Privacy** | No last-seen, online status, location, read receipts, partner usage analytics, screenshot alerts; private-until-both-reveal; **one-tap pause; full export and a "sessiz arşiv" on break-up**; no "your partner left" alarm | §33; **I-hygiene: export + presence default** |
| **Intimacy content** | Opt-in, age-gated, discreet; neutral notification text | §17, §33 |
| **Tone** | Warm, lightly humorous, low-pressure; no achievement or optimisation language | §15, §21 |
| **Labels** | Needs and boundaries in the first person; two-sided lists; never label the partner | §5.2, §38 N3 |
| **Content runway** | > 365 unique prompts per theme-year; announce refresh dates; **long expressive answers wanted** ("destan yazmak isterim") | §17, §20 |
| **Clean exit** | Export both people's answers; "sessiz arşiv" instead of hard delete | §33.3 |
| **Solo value on day 1** | Own notes, saved answers; **WhatsApp invite link**; do not gate value on both downloading | exists (solo Bugün) |

### 7.5 Twelve topic seeds with evidence behind them

1. Message expectations and reply-time norms · 2. Phone and screen rules (meals, night, together) · 3. Social-media boundaries: likes, follows, DMs — *"benim için önemli / senin için önemli"* · 4. Sharing the relationship publicly and differences in visibility · 5. Location sharing: trust or surveillance? · 6. What do we call this, and what are we ready for? · 7. Money, rent, who pays, housing plans · 8. Families: expectations, how much to share · 9. A shared-activities menu, with a zero-budget version · 10. Repair after a fight: in writing or face to face? · 11. Need for alone time vs shared time (autonomy–relatedness) · 12. Small quirks / *bej bayrak* (light humour).

*Topics 3 and 5 sit next to the `sinirlar`/`kiskanclik` packs where the §17 F5 framing gap exists — author them with healthy-norm follow-ups.*

### 7.6 Gaps and how to close them

3–5 opt-in in-app micro-polls once beta users exist (read receipts, location, soft-launching); user interviews for the "talking stage"; an A/B on voice-first answers; testing AI-authorship disclosure for *prompts* (untested anywhere); obtaining the original KONDA barometer (paywalled; some percentages came via press).

## 8. Paired deep analysis

**Evidence base for this section.** All 17 screenshots `IMG_9196`–`IMG_9212` (iPhone, 1170×2532, app v26.42.0, build 14948, captured 25–26 Oct 2026, Turkish App Store region, English UI) were opened one by one for this phase. Nothing here is credited to Paired that is not visible in them or stated in a source tagged below. Not seen at all: onboarding, the answer flow, the reveal, push notifications, the paywall plan page, widgets, Journeys. Those are **INSUFFICIENT EVIDENCE**, not "absent".

### 8.1 Screen inventory (re-done from the images, not from earlier summaries)

| # | File | Screen | What is actually on it | Atcha counterpart |
|---|---|---|---|---|
| 1 | 9196 | Home (top) | "Daily Activities" rail: filled check then hollow circles beside three pastel cards; both partners' photos with check badges on a completed quiz; streak flame pill; dashed "add widget" tile | Bugün |
| 2 | 9197 | Home (scrolled) | "Recommended Packs: for you and Hilal", two-column stacked-deck cards with stock animal/object photos, crown on every card, sticky "Try Paired Premium" banner colliding with the header | Keşfet "Sıradaki adım" / Konular |
| 3 | 9198 | Explore | Five category circles (Questions, Games, Packs, Quizzes, Secret Missions), "Activities by area" cards (Communication, Conflict, Sex & Intimacy, LGBTQ+, Connection…) | Keşfet |
| 4 | 9199 | Explore (scrolled) | Life-stage cards ("Newly dating", "Loving long distance"), "Paired experts" carousel with named portraits | none (Atcha has "Neden soruyoruz?" only) |
| 5 | 9200 | Area: Communication | Full-bleed cream header with a definition paragraph; All / Unanswered / Answered; rows with outlined type chip (Quiz / Game / Question); **titles cut at 10–12 characters** ("Calm Discus…", "What's som…"); crown on every row | Konu sayfası |
| 6 | 9201 | Games | Five rows titled "You or me?…" distinguishable only by thumbnail; crown on every row | Oyunlar |
| 7 | 9202 | Packs | Stacked-card thumbnails, "Recharge Yo…", "Protect Your…"; crown on every row | Konu paketleri |
| 8 | 9203 | Secret Missions | The entire feature is a paywall stub: "Unlock secret missions every week…", "Start your 7-day free trial" | Haftanın oyunu / (Küçük jest planned) |
| 9 | 9204 | Workbooks upsell | Three PDF workbooks, ~~₺1499,97~~ ₺999,99, "33% OFF", one-time payment, "View sample pages" | none, by decision |
| 10 | 9205 | Tips | Same expert portrait on every row, crowns, truncated titles | none |
| 11 | 9206 | Discuss (inbox) | Chips All / Your turn / Unread / Chat (1) / partner; rows with type chip, **full multi-line title**, last line said ("Hilal: …" / "You: …"), date, both faces with checks, unread dot + "1 new message" | Konuş |
| 12 | 9207 | Activity chat | Two-colour bubbles (lilac mine, pink partner), "Unread" divider, plain composer; bookmark / share / close | Konuş thread |
| 13 | 9208 | Timeline | Dismissible prompt card ("A time you achieved a goal with Hilal · Add a memory"), year header, two-column photo grid with date chips and captions, FAB | Geçmiş |
| 14 | 9209 | Us (top) | Photo avatar pair, "Together since…", "0 years · 4 months · 25 days", "Still in sync after 14,700,000 heartbeats" | Biz |
| 15 | 9210 | Us (lower) | Blurred premium **Insights** with "Unlock Relationship Insights"; Activity per partner (27/27 completed, streak 24/24, couple games won –/–); Special Dates | Biz |
| 16 | 9211 | Settings (top) | About you / About your relationship; Subscription; Store (gift cards); Personalized topics, Notifications, Add widget, Appearance & haptics, Language, **Screen lock** | Ayarlar |
| 17 | 9212 | Settings (bottom) | Support, Copy Paired ID, Clear cache, **Crisis helplines**, Legal, Instagram / TikTok / YouTube, Log out | Ayarlar |

### 8.2 What the screens establish [P]

1. **Same five-tab skeleton as Atcha** (Home / Explore / Discuss / Timeline / Us ↔ Bugün / Keşfet / Konuş / Geçmiş / Biz). Atcha's architecture is a deliberate mirror; its differentiation is therefore in *what happens inside* each tab, not in the map.
2. **The free surface is a catalogue of locked things.** In screens 5–10 every row carries a crown. Secret Missions has no free state at all (screen 8). The design consequence: browsing is easy and *doing* is gated; trust is spent on the first tap.
3. **Information scent fails in lists.** "You or me?…" appears five times in one list (screen 6), titles cut at ~11 characters (screens 5, 7, 10). This is the cheapest, most visible craft defect in the corpus and the clearest place Atcha is already better (full titles, last-line previews).
4. **The Discuss inbox (screen 11) is Paired's best screen.** One row carries: what it was, what was said last and by whom, both partners' state, and unread. It is the template for "conversation as the product", and Atcha adopted it in 1.0.9.
5. **Colour is information.** Pastel header bands per area, peach/periwinkle/lilac cards per type, outlined chips on dark rows: type recognised pre-attentively. Atcha's single wine hue cannot do this (see §10).
6. **The streak is the retention spine and it is per person, shown per partner** (screen 15: 24/24). It converts "we did it together" into a counter that *can be lost*. Atcha rejected this on purpose (§26).
7. **Authority is staged, not substantiated, on these screens.** Expert portraits (screen 4) and "designed by leading experts" (screen 10) are trust devices; the same face repeats on every tip (screen 10), which reads as stock. Item-level provenance is not visible. [Earlier research: reviewer/DOI provenance not verified.]
8. **Safety exists as a settings row** (Crisis helplines, screen 17) but not as a moment in the flow (not observable).
9. **Premium pressure at three scales:** a sticky banner (2), per-row crowns (5–10), a stand-alone paid product (workbooks, 9) priced ₺999.99 in Turkey.
10. **The "heartbeats" line (screen 14)** is a computed vanity statistic ("14,700,000 heartbeats" for 4 months 25 days ≈ 146 days × ~100k beats × 1; i.e. one heart, not two). It is charming and meaningless; it is exactly the kind of "number that is not about us" Atcha should not copy.

### 8.3 Paired's inferred loop (labelled inference) [I]

`Cue` (daily push; widget) → `Action` (one activity, ≤5 min; free tier allows one per day per earlier developer response) → `Reward` (partner's answer appears; both photos with checks; streak +1) → `Investment` (timeline memories, special dates, insights teaser, streak value) → next cue. Three consequences matter for Atcha:

- The loop is **activity-count-shaped** (27 activities, 24-day streak). It rewards *doing*, not *talking*; the conversation lives one tab over (Discuss).
- The reveal is the emotional peak; the streak is the habit scaffold; the paywall is placed on *breadth*, not on the loop.
- The couple in the screenshots kept a 24-day Paired streak over the same weeks they used Atcha (Atcha usage data, §17.6): **the competitor is occupying the same evening slot**. Atcha's answer cannot be "more activities".

### 8.4 Evidence on Paired's effectiveness (verified from the full text by the competitor pass) [P]

The only peer-reviewed evaluation is **Aicken, Gabb, Di Martino, Witney & Lucassen (2025), "A digital intervention to enhance couple relationships, the Paired app: mixed methods evaluation", *JMIR mHealth and uHealth* 13:e55433**. What it is, and is not:

- **No control group, no randomisation.** Three strands in the first three months after launch (Oct–Dec 2020, when the app was free): in-app surveys (only **440 of 3,717** unique participants completed the baseline and all three surveys), a 30-item web survey (**n = 745**) and **20 interviews**. The outcome is a **custom 0–10 measure** developed for the study.
- **Headline:** relationship-quality score **7.03 for users of more than three months vs 5.19 for new users** ("35.5% higher"); **only 13 respondents were new users**. 64.3% (330/513) of those using it more than a month agreed the relationship felt stronger. Dose-response: more frequent and longer use went with higher scores.
- **Authors' limits:** small scale; self-selected, more open to relationship care and more digitally literate; regular users over-represented; findings framed as **proof of concept pending a randomised trial**; mostly US/UK; race, income and religion not collected.
- **"36%" is a rounded version of the same cross-sectional estimate**, first published in a **March 2021 press release** ("more than 4,400 users"); the paper itself contains no "4,400" and analyses 3,717 / 440 / 745 / 20. Paired's FAQ restates it as "4,400 couples" and "proven to work". **"Improves relationships by 36%" implies within-couple change the design cannot show.**
- **Independence:** the Open University funded the study; the paper discloses that Paired had earlier given a modest sum to the university for a small survey and that one author (Gabb) was seconded, unremunerated, as Paired's Chief Relationships Officer. *Academically conducted, not arm's-length; the weakest link is design, not honesty.*
- **Streaks:** the same paper found **partner-visible streaks** read as a commitment signal and "just cause more problems" for some couples (e.g., 27 days against 2).
- **Wider evidence:** an independent 2025 meta-analysis restricted to randomised trials found 15 eligible digital couple interventions, a moderate pooled effect (*g* ≈ .42 across 6 studies) and high heterogeneity (Kernová et al. 2025 ✔). **Paired and Agapé's studies have no control arms, so they would not have met its inclusion criteria.**

### 8.5 Steal / adapt / reject (design level)

| Idea in Paired | Verdict | Atcha form |
|---|---|---|
| Inbox row = what + last line + both states | **Already adopted** (1.0.9) | keep; add monthly "Ay Sonu" row type |
| Pastel colour coding by type/area | **Adapt, not copy** | extend the existing `AtchaHue` family (seven semantic hues, already on section rules and medallion tints) onto papers and rows, always with a word or shape; never pastel-on-navy |
| Per-area header band with a one-line definition | **Adopt** | topic page header already planned; add "why this area matters" in plain words |
| Per-partner parallel stats (27 / 27) | **Adapt carefully** | show *joint* counts only ("14 gün birlikte cevapladınız"); no side-by-side personal comparison |
| Streak | **Reject** | Birlikte Ritim (forgiving) already; no loss states |
| Crown on every row | **Reject** | none |
| Named experts | **Adapt (honest authority)** | an advisory line only when real review exists; "Neden bunu soruyoruz?" first |
| Heartbeats vanity stat | **Reject** | a real "Ay Kartpostalı" instead (§24) |
| ~~Screen lock~~ | ~~Adopt (P1)~~ **Not adopted** (owner decision, 26 Oct 2026) | removed from the plan |
| ~~Crisis helplines in Settings~~ | ~~Adopt and improve~~ **Not adopted** (owner decision, 26 Oct 2026) | no safety surface, private route or resource cards in 1.1 |

### 8.6 Why Paired's questions feel "chosen by experts" — and how Atcha can earn a truthful version

**Evidence base.** What is *visible* in the screenshots (an area header with a definition, outlined type chips, a "Paired experts" carousel, repeated portraits, titles) and what Paired states *first-hand* (its FAQ, `/experts`, support and press pages, read by the competitor pass [P]). **What is not visible: the wording of questions in flow, their sequencing, follow-ups and progression** — marked *insufficient evidence*, not "absent".

| Element | What makes it feel expert-chosen (Paired) | Evidence | Atcha today | An honest Atcha equivalent |
|---|---|---|---|---|
| **Wording** | plain, second-person, specific | insufficient (titles only) | idiomatic, specific, sometimes long (§17 F9) | native Turkish, ≤ 90 characters, an episode not an opinion (§18.4) |
| **Sequencing** | packs of **6–11 questions** with an order | press hands-on (2023, not re-verified) | no per-couple sequence beyond a starter list | the monthly's fixed order; a **"Tam size göre"** slate (§30) |
| **Emotional depth** | areas range from "Connection" to "Sex & Intimacy" and "Conflict" | 9198 | `depth` conflated with intensity (§17 F3) | the three-axis depth ladder (§19) |
| **Context** | life-stage cards ("Newly dating", "Loving long distance") | 9199 | stage buckets exist; not a surface | an **entry route** by life context (§19.4) |
| **Introductions** | a **definition paragraph** at the top of each area | 9200 | topic pages without a "why this area" line | **"Bu alan ne için?"** — one honest line |
| **Thematic framing** | named areas (Communication, Conflict, Connection, Meaning & growth) | 9198 | packs by theme and game format | **needs-based** areas with a hue (§10.7, §19.4) |
| **Granularity** | type chips (Quiz / Game / Question) and "Unanswered / Answered" filters | 9200 | formats visible; no "Unanswered" | duration chips; "açık konu" as an invitation, not a nag |
| **Follow-ups** | a "why this helps" line on daily questions; a Discuss thread | first-party support | `followup_type` stored on every item but **never rendered** (§18.1) | render **response chips** from `followup_type` (§18.5) |
| **Progression** | not observable | insufficient | bond stars; depth unused by the selector | depth gated by bond stage as **invitations** (§19.2) |
| **Topic taxonomy** | area × type × expert filters | first-party | theme packs | one primary axis (need) + time as a filter (§19.4) |
| **Expert attribution** | a bench of **17 named people with credentials**, "expert reviewed by" bylines on magazine articles, an Explore filter by expert; the FAQ says every item is "written, edited and reviewed by our content team" — i.e. **attribution is at library level, not per item** | first-party | none; **no expert, no reviewer** | **say nothing until true**; fill a reviewer slot *first*, then a "reviewed by" line (§33.5) |
| **Educational framing** | expert tips and articles; "designed by leading experts" | 9205 | none | "Neden bunu soruyoruz?" in **tiers** (*araştırmaya dayalı bir fikir* / *oyun — bir iddia yok*), with limits |
| **Post-answer interpretation** | an AI "Weekly Insights" layer (premium; "backed by expert-validated frameworks") | first-party support (2025-05-09) | none, by decision | **no AI verdict about the relationship** (§38 N3); a human prompt to talk |

**The root of the "expert feel" [I].** Not the questions' content, which no screenshot shows, but **four visible devices**: a *named taxonomy*, a *definition at the top of each area*, *a face and a credential*, and *a "why this helps" line*. **Three of the four can be earned truthfully by Atcha now** (taxonomy, definitions, a real "why we ask"); **the fourth — a face and a credential — cannot be faked** and the same repeated portrait is, on Paired's own screens, what reads as stock (§8.2 point 7).

**How Atcha questions can feel more authored, thoughtful and evidence-informed — without becoming therapist-speak.** (1) *Specificity over abstraction* ("son ne zaman…"); (2) *one idea per item*; (3) *a visible reason, in plain words, with its limit*; (4) *a response path after the reveal*; (5) *construct names stay internal* — the question says what a person would say; (6) *less random*: a stated reason for the order (§30.5); (7) *less AI-generated*: native authoring and a human read of every new item (§44), and **honest credit to "Atcha ekibi"** rather than an invented bench.

## 9. Broader competitive landscape

**Evidence.** A dedicated pass (26 Oct 2026) read first-party pages, Apple's public iTunes lookup and customer-review feeds (US store; the feed returns written reviews only, capped at the 500 most recent), the JMIR full text and press. **Limits that matter:** web search and fetch tools failed for the whole session, so Google was read in the built-in browser and public endpoints by plain HTTP; **Reddit could not be read**; **Google Play reviews were not pulled**; review "theme counts" are keyword counts over *written* reviews (which skew to extremes) and are approximate upper bounds. Paired's retention, pairing rate and subscriber numbers are **not public**. Competitor-authored "review" blogs are marketing and were used only when cross-checked.

### 9.1 The field in one table (snapshot 26 Oct 2026; iOS US ratings in parentheses)

| Product | Loop | Periodic review? | Badges/score? | Price (indicative) | Science claim | Biggest weakness (evidence) |
|---|---|---|---|---|---|---|
| **Paired** (209,762) | Daily question, sealed reveal, quizzes, games, packs, Journeys, Secret Missions | Weekly AI Insights (premium); monthly quizzes **unverified** | Streaks (no badges) | Free 1/day; US ≈ $14.99/mo, $40–80/yr | "36%" (weak design) | Billing/paywall trust; repeats; one-sided when the partner is absent |
| **Agapé** (26,246) | One question a day with a chosen person | No | Points | $19.99–99.99/yr; lifetime $199.99 | Rochester pilot n = 405, single-arm | Free-use claim vs invite/pay gate |
| **Evergreen** (54,691) | Today: questions, quizzes, lessons, check-ins | Weekly check-ins (often stale) | Points, streak, plant growth | $9.99–69.99 | "Research-based" unverified | Free-tier cuts; content ends |
| **SumOne** (18,551) | Daily question + EggMon character | Monthly emotion report (hard to find) | Pebbles, certificate | $5.99/mo | None | Ads, bugs; users **mourned** a removed "Summary of Hearts" |
| **Cozy Couples** (46,500) | Mood, notes, pet/bonsai | None | Stars | ≈ $30–40/yr | None | **Paywalled old diary and photos (2026 backlash)** |
| **Couple Joy** (39,624) | Widgets, journal, questions | None | Streak | $12.99–39.99; repair $0.99+ | None | Thin free tier; AI imagery disliked |
| **Lovewick** (1,934) | Card library, date ideas, memories | No (feed as recap) | Goal unlocks | $29.99/yr | **Public works-cited page** | Free tier cut 10 → 1 per day |
| **Between** (21,247) | Private messenger + archive | No | Characters | $2.99/mo | None | Photo-loss events |
| **Lasting** (24,983) | Guided sessions | No | No | $11.99–89.99 | "94%" unverified | Stagnant app |
| **Gottman Decks / Assessment** | Cards; a paid $45 assessment | **Assessment + professional "Relationship Checkup"** | Overall satisfaction score | Free / $45 | Gottman research | No loop; clinical, paid |
| **Connected** (104, launched 15 Mar 2026) | Daily question, assessments, AI | **Weekly check-in, monthly report, 0–100 Connection Score, year in review** (claimed) | Score | Premium | "Validated scales" (claimed) | **No independent user evidence; "AI-generated slop" complaints** |
| **Mellow / Bloom** (0 / 9) | Mood check-ins; shared journal | "Relationship Wrapped" weekly/monthly (premium); monthly recap | – | – | – | New; unproven |
| **Official** | Mood, Q&A, dates | Mood check-ins | – | – | – | **Shut down May 2025** |
| **Tomurcuk** (4; launched 8 Oct 2026, **Turkish**) | 8 pm shared question, tests with a **compatibility score**, weekly horoscope, pet that wilts, chat, streaks, widget | Weekly horoscope score | Pet, seeds | unverified | None | New; **same mechanic and language as Atcha** |
| **Codeway "Couples"** (Turkish company, English app) | Expert-written daily questions, quizzes | No | No | $2.99–4.99/week | – | 30 of 44 US written reviews one-star: paywalls, billing surprises |
| **Widgetable / noteit / Better Half counter** (TR: 20,331 / 19,475 / 12,788) | Widget, counter, presence | No | Pets | ₺99.99/mo | None | Ads, grind, diamonds |

### 9.2 What users do and do not ask for (periodic reviews, mementos, scores)

- **Demand is for looking back and for a next step, not for a number.** Evidence of users asking for history, summaries, strengths and "what to try"; **no evidence of users asking for a relationship health score** — mainstream apps do not show one (Connected's 0–100 is new and unevidenced).
- **Insight features fail in two ways.** *No next action* ("it should move from insight to action", Paired 1★, 2026-03) and *perceived blame* ("blamed me for every single issue", Paired 3★, 2025-08; "used as a platform to criticize", 3★, 2026-04). **Partner-asymmetric disagreement surfaced in a shared recap is a conflict starter.** The monthly review (§21–§24) is built against both.
- **Look-back is a core love and the most dangerous asset.** Cozy Couples' 2026 paywall on old diary and photos drew the loudest backlash; Between lost years of photos; Official shut down; one Paired reviewer used the app as a memorial archive after their partner died. **A keepsake strategy must rest on durability and never hold a couple's own history hostage.**
- **Streaks work for some and burn others.** Paired's own study found partner-visible streaks read as commitment signals; competitors **monetise streak repair** ($0.99–3.99) — "paying to repair a streak" is the most-resented pattern; pets that punish absence are being relaunched (Tomurcuk's bud wilts) after SumOne users described guilt.
- **Comparative scoring on sensitive topics causes quarrels** (a Couple Joy 4/5 vs 5/5 argument, 2026-07; Evergreen quiz answers, 2-star 2024-07; a Paired 1★ calling rate-your-partner items "torture" without follow-up). *Any number that can make one partner look less committed than the other is risky.*

### 9.3 Common category weaknesses (and where Atcha already stands)

| Weakness | Evidence | Atcha today |
|---|---|---|
| Partner does not join or stops | Paired "if your partner doesn't do it, it's nothing you can do" (1★, 2026-05) | Solo-first Bugün; solo rounds; waiting-room value (**strength**) |
| Free tier shrinks after adoption | Lovewick, Evergreen, Paired, Agapé, Cozy — the single most reliable source of 1★ reviews | One of Today's three playable + 2 rounds/day; **7 of 12 topics show a lock on the free plan** (watch it) |
| Paywall/billing resentment | ≈ 61% of Paired's 1–2★ reviews mention money; ≈ 30% billing/cancel/trial | Honest paywall; price from store; no weekly plan |
| Repeats / content runs out | Paired "same 10 questions reworded" (1★, 2025-07) | No-repeat selector (**strength**); 2,267 items |
| Shallow or cringe questions, unwanted AI | "cosmo quiz" (1★); "AI slop" | No AI; native-register pass advised (§17 F9) |
| Notification spam / indiscretion | bystander-visible sex push copy; upsell pings; unreliable delivery | Name-only push copy; budget (**strength**); iOS push absent |
| Safety and consent | abuse-resource criticism (1★, 2026-10); toggles ignored; pronoun errors | Mutual intimacy opt-in (**strength**); safety screen exists (§33) |
| Data loss and history hostage | Between photo loss; Cozy history lock; Official shutdown | History is free; **export is stale** (§33.3) |

### 9.4 Turkey

- **Question-reveal apps barely register by rating count** (Paired 133, Agapé 104, SumOne 161, Between 280, Couple Joy 573), while **presence/counter apps dominate** (Widgetable 20,331; noteit 19,475; Better Half 12,788; Love Days 7,708). Paired is **English, French and German only**: 209,762 US ratings against 133 in Türkiye.
- **The window is closing.** *Tomurcuk* (launched 8 Oct 2026; Turkish/English; "made for Turkish couples") already ships a sealed 8 pm question, a **compatibility score**, a weekly horoscope, a wilting pet and streaks. *Astrology and compatibility scores are the Turkish incumbent's angle; Atcha's no-score, no-guilt stance is therefore a real differentiator, not a handicap.*

### 9.5 Ten opportunities Atcha can own (from the pass) and how this plan answers them

| # | Opportunity | Where in this plan |
|---|---|---|
| 1 | Turkish-native depth where question-reveal apps barely register | §6, §17, §19 |
| 2 | **An action-first monthly review**: strengths first, one shared conversation, one small mission; identical text for both; no AI blame; no number | **A1 (§21–§23)** |
| 3 | **A keepsake guarantee**: never lock a couple's own history; export; defined unpair/death/shutdown behaviour | **A2 (§24)**, §35 |
| 4 | Solo-start with a warm partner on-ramp | exists; keep |
| 5 | A stable, honest free tier and visible pricing | §35 |
| 6 | **Traceable science**: "reviewed by" bylines, per-item citations at the moment of use (Lovewick's works-cited model), a plain "what we know / don't know" page | I1 (§37) |
| 7 | Consent-aware intimacy that works; discreet lock-screen copy | §33 |
| 8 | Real progression instead of a wide library | §19–§20 |
| 9 | A shared, forgiving rhythm; credit for depth | §26–§27 |
| 10 | A time capsule and year-in-review as a free-to-keep ritual (2026 entrants copy it; quality can set the bar) | A2 |

### 9.6 Five things competitors do that Atcha should **not** copy

1. **Monetising loss aversion** (paid streak repair; premium-only recovery; weekly plans; pets that wilt).
2. **Shrinking the free tier after adoption; hiding price until after sign-up; viral invite gates.**
3. **Holding memories hostage or risking them.**
4. **Unverifiable science and AI theatre** (headline percentages from self-run surveys; "improve by 36%" from a cross-sectional study; AI "doctor" personas; AI verdicts without provenance).
5. **Comparative scoring and indiscreet nudges** (partner-visible streak comparison; winner/loser games on sensitive topics; compatibility percentages; explicit push copy on the lock screen).

## 10. Latest Atcha UI audit (build 1.0.9+41)

**Evidence.** (a) Fresh renders of the real app against the screenshot harness (`tool/screenshots/run.sh today play rounds answer us memories settings quality onboarding`, written to a scratch folder outside the repo; iPhone 15 and small-Android frames; fixtures use a demo couple, so photos appear as initials and photo tiles as placeholders). (b) The owner's real-iPhone screenshots of build 34 (`IMG_9215`–`IMG_9238`, 26 Oct 02:40) for photos, real data and the pre-clay look. (c) Code and release notes. **Not available:** a live capture of build 41 (the phone's screen was off; `devicectl` can capture but not wake or navigate), so on-device motion, haptics, performance and real-photo density of build 41 are *not* observed in this phase [limitation, §4]. **Harness health: 70+ of ~300 scripted states fail** in this run (stale `tapText` steps such as `prediction_step2_guess`, `predict_second_step`, `guess_second_step`) because builds 39–41 changed the UI under them; the failing states still produce a PNG, but the visual-regression net is currently *down* for the prediction family [observed; not fixed — code was not touched].

### 10.1 Screen-by-screen reading

| Screen | What works | What does not | Severity |
|---|---|---|---|
| **Bugün** (solo, `solo`) | Value before partner: the day's question is answerable alone; a quiet card lists three useful things (share invite, save a date idea, add start date). Serif greeting + ivory focal paper. Dashed ring for the absent partner is a precise, non-nagging cue | Large empty lower half; the "Bu soruyu geç" link competes with the CTA in weight | Low |
| **Bugün** (partner answered) | "Emre cevapladı, sıra sende" is the right sentence; one focal object | Under the card ≈ 40% of the screen is a floating clay figure and nothing else; the day feels "done" before it starts | Low–Med |
| **Bugün** (complete) | "Bugünün sohbeti · Üçünü de bitirdiniz. Asıl güzel kısım şimdi: cevaplarınız üzerine konuşmak" + "Yarın sizi yeni bir soru bekliyor" is the best copy in the app and a correct hand-off to conversation | Three finished rows underneath repeat the pair of faces ×3 (visual echo) | Low |
| **Reveal / result** (daily) | Two answer papers with a candle bloom between two overlapping circles; "ℹ︎" for *Neden bunu soruyoruz?*; conversation starters as chips ("Neden bunu seçtin?", "Bunu bilmiyordum.", "Bu bana bir şey hatırlattı…") | Chips are generic; they do not use the *content* of the two answers; the composer is below a large empty zone | Med |
| **Result** (rank quiz) | Honest, simple "En çok … konusunda ayrıştınız" line instead of a score | The two-column rank grid is dense (8 cards + two checkmarks); on small Android the second column wraps | Med |
| **Keşfet** | Hero "Sıradaki adım" driven by the **bond star** (a *next action*, not a catalogue); "Konular" circles with 1-star "Merak" stage; "Kısa bir şey" before "Birlikte vaktiniz varsa" is a correct effort ordering | Nine sections on one scroll (hero, Konular, Kısa bir şey, vaktiniz varsa, Yolculuklar, Buluşma fikirleri, Zaman kapsülü, Kendi sorunu sor, free-plan note). On a free plan **7 of 12 topics wear lock badges** (screen "Konular") — the same "catalogue of locked things" pattern as Paired, at lower volume | Med |
| **Konular** (topics) | Clay-pair medallions, stars sorted by bond; full titles, no truncation | Medallions differ by prop and tint only; at a glance they are the same two faces ×12 | Med |
| **Konuş** | Row = what + last line + both faces + unread; "Henüz konuşmadınız" is honest | With few rows the screen is two items and a large figure; header art sits right of the "tonight" pin and competes with it | Low |
| **Geçmiş** | Camera-roll grid with date plates and serif text tiles; prompt card for the blank page ("Belki ilk kez ailesiyle tanıştığın gün?") | Harness shows placeholder photo tiles; real-photo density unverified for b41 | n/a |
| **Biz** | Serif names, large day count, hero couple, "Yaklaşan" dates, entries to Geçmiş / Zaman kapsülü / Takvimimiz / Atcha+ | **Biz is a navigation hub, not a relationship-history surface.** ≈ 35% of the first screen is empty ground; nothing here says *what happened between you this month*; the existing monthly check-in is not on it at all | **High** (strategic) |
| **Ayarlar** | Honest, complete: language, notifications (per kind + reminder hour), presence switch ("Buradayken göster"), data export, delete account, support and safety | Long; "Destek ve güvenlik" lists 112, ALO 183, KADES and "Hızlı çık" *(owner: remove KADES and resource cards; see change inventory)* | Low |
| **Onboarding / connect** | One-step "Şimdi ikinizi bağlayalım": code + link + "Şimdilik geç"; progress bars; hero pair | Code in a pale card nearly equal to the CTA below it; invite expiry stated ("31 Ekim'e kadar geçerli") – good | Low |

### 10.2 The strategic reading

1. **Atcha has a recognisable identity at last** (wine ground, serif, ivory paper, one clay pair). It is the most important design asset it owns (§15).
2. **The product stops being visible at the edges of the day.** Bugün ends at "come back tomorrow"; Konuş is a log; Geçmiş is photos; Biz is a hub. Nothing accumulates into a **sense of a shared story over months** — the thing that makes people stay for two years (Between's lesson; Atcha's own `history` tab exists but is photo-led). This is the design gap the monthly review and its artifact are meant to fill (§21–§24).
3. **Colour carries information, but lightly.** Atcha already has a semantic hue system (`AtchaHue`: daily, play, deep, memories, journey, talk, shared; `AtchaHueTone` = ink, tint, paper, deepInk) used for section rules and the **tints behind topic medallions** (§2). What it does *not* yet do is carry the hue onto **papers, rows and result screens**, so the five tabs, nine Keşfet sections and result pages still read mostly by luminance and prop. Paired's pastel coding remains a real advantage in scan speed [S: Paired 9200–9202]. Atcha rightly refused pastel-on-navy; the gap is **extending its own quiet hue family one layer further** (§10.5, I3).
4. **Repetition is the main art risk** (§14): the same two faces appear 3–5 times per screen flow (avatars + hero + closure + footer + chips).

### 10.3 Fresh scorecard — Paired vs Atcha (design only)

Method: 12 criteria, weights fixed *before* scoring, each score a **point estimate with a plausible range**. Paired is judged **only on the 17 static screenshots**; Atcha on harness renders + build-34 device captures + code. Neither product was driven live in this phase, so both ranges are wide (±6–8). **No score from earlier audits is reused.** Arithmetic is exact (weights sum to 100).

| Criterion | W | Paired | Atcha b41 | Δ |
|---|---:|---|---|---:|
| Hierarchy and focal clarity | 10 | 76 (68–82) | 78 (70–84) | +2 |
| Colour system, figure-ground, content-type coding | 8 | 80 (74–85) | 68 (60–74) | **−12** |
| Typography and rhythm | 8 | 74 (68–80) | 80 (74–86) | +6 |
| Illustration and imagery: quality, humanity | 10 | 68 (60–74) | 74 (66–80) | +6 |
| Brand distinctiveness and coherence | 9 | 70 (62–76) | 80 (72–86) | +10 |
| Information scent and labelling | 8 | 55 (46–62) | 74 (66–80) | +19 |
| IA and navigation | 8 | 76 (70–82) | 68 (60–75) | **−8** |
| Partner presence and mutuality | 9 | 80 (74–86) | 78 (70–84) | −2 |
| Emotional tone and intimacy | 8 | 68 (60–74) | 78 (70–84) | +10 |
| Craft and polish (states, edges, motion) | 8 | 74 (66–80) | 76 (68–83) | +2 |
| Restraint and ethical UX | 7 | 45 (35–55) | 88 (82–93) | +43 |
| Accessibility, localization, inclusivity | 7 | 60 (50–68) | 82 (74–88) | +22 |
| **Weighted total** | 100 | **69.4 (61.7–75.8)** | **76.8 (69.1–82.9)** | **+7.4** |
| Same, *excluding* the two values-driven rows (restraint; accessibility) | 86 | 72.2 (64.8–78.2) | 75.5 (67.7–81.7) | +3.3 |
| Equal weights, 12 rows | – | 68.8 | 77.0 | +8.2 |

**Honest reading.** On *pure visual design* the two are **in the same band**; Atcha's edge is identity, warmth, labelling and typography; Paired's edge is colour coding and IA simplicity. Atcha's headline lead (+7) comes **mostly from restraint, accessibility and trust**, which the owner chose to optimise; ranges overlap everywhere except restraint and information scent. **Do not claim "better designed than Paired".** The defensible claim is "more honest, warmer, more distinctive; level on craft; behind on colour-coding and breadth."

### 10.4 Amateurism-risk score (higher = riskier; 0–100)

Defined as the probability-weighted presence of signals that make a first-time viewer think *"hobby project"* within five minutes. Seven components, weights fixed first.

| Component | W | Paired | Atcha |
|---|---:|---:|---:|
| Visual provenance consistency (one art family) | 20 | 25 | 35 |
| Dead / empty / unfinished states | 15 | 20 | 32 |
| Truncation, overflow, stock or generic imagery | 15 | 55 | 18 |
| Trust signals (named experts, privacy, support) | 15 | 20 | 40 |
| Feature polish across flows (seen vs unseen) | 15 | 25 | 38 |
| Performance and jank | 10 | 25 | 25 |
| Commercial-pressure feel (reads as cheap/pushy) | 10 | 60 | 10 |
| **Weighted** | 100 | **31.5 (21–42)** | **29.7 (20–42)** |

Atcha's residual risks, in order: (1) **trust signals** — no named advisor, no reviewed-by line, one-builder QA; (2) **provenance** — remaining glass-object game art and Material utility icons beside the clay pair; (3) **empty states** (Bugün after the day; Biz); (4) a visual-regression harness that is currently failing for the prediction family. Paired's: truncation, stock pet photography, repeated expert portrait, and aggressive paywall feel.

### 10.5 Category-leading gap list (what separates "very good" from "the best in the category")

1. **A signature moment worth showing a friend.** Atcha has a good reveal; it has no *artifact* (§24).
2. **A visible sense of accumulated history** at the product's edges (Biz) rather than in a tab.
3. **Carry the existing `AtchaHue` family one layer further** (onto papers, list rows and result headers, always with a word or shape) so Keşfet, Konular and results scan pre-attentively.
4. **Human warmth beyond one pair**: real photos at the right moments (Geçmiş, Biz hero optionally the couple's own photo), plus an authored set of *Hilo & Selo in season* vignettes for the monthly card.
5. **Evidence of expertise that is real:** a named advisory reviewer, "reviewed by" lines, and the item-level evidence view (§33, honest authority).
6. **Real-device proof:** measured on a release build, an Android low-end phone and a small iPhone; a live regression net.
7. **Surface presence off-app:** iOS widget (needs the paid Apple account — owner decision), Android widget exists; share cards with attribution (§25).
8. **Onboarding that delivers the first mutual reveal inside two minutes** (instrumented, §34).
9. ~~A safety surface that is more than a settings row~~ — removed by owner decision, 26 Oct 2026.
10. **Sound and haptic identity** (tokens exist; a deliberate "reveal chord" would be the sonic logo).

### 10.6 Fresh score in the requested 21-criterion format

Same discipline as §10.3 (fresh scores, ranges, no earlier number reused). Paired from the 17 static screenshots; Atcha from build-41 renders, build-34 device captures and code. **Rows marked *L* are low confidence because one side was not observed.** There is deliberately no total: the headline rows are *Overall UI/UX* and *Product experience*, and they are **not** averages of the rows above them.

| # | Criterion | Paired | Atcha b41 | Δ | Conf. | Basis |
|---|---|---|---|---:|:-:|---|
| 1 | Pure visual | 70 (62–77) | 77 (70–83) | +7 | M | §10.3 weighted totals 69.4 / 76.8 |
| 2 | Art direction | 65 (58–72) | 80 (72–86) | +15 | M | §14 rubric (12 dimensions) |
| 3 | Composition | 74 (67–80) | 76 (68–82) | +2 | M | Atcha: large empty lower halves on Bugün and Biz; Paired: dense lists, banner collision |
| 4 | Hierarchy | 76 (68–82) | 78 (70–84) | +2 | M | §10.3 |
| 5 | Typography | 74 (68–80) | 80 (74–86) | +6 | M | serif for felt words, Inter for reading; Paired truncates titles |
| 6 | Colour | 80 (74–85) | 68 (60–74) | **−12** | M | Paired's pastel type-coding scans faster; `AtchaHue` exists but stops at rules and tints |
| 7 | Imagery | 68 (60–74) | 74 (66–80) | +6 | M | clay pair vs stock animal photos and vector spot art |
| 8 | Spacing | 70 (62–77) | 76 (68–82) | +6 | M | 24 dp gutter, 32 dp section gaps respected; Paired crowds |
| 9 | Craftsmanship | 74 (66–80) | 76 (68–83) | +2 | M | §13; element rubric gives 75 / 71 |
| 10 | Brand | 68 (60–75) | 76 (70–82) | +8 | M | §15 (includes the promise-vs-proof penalty) |
| 11 | Human warmth | 66 (58–73) | 80 (72–86) | +14 | M | handmade clay vs vector stickers and stock |
| 12 | Premium polish | 62 (54–70) | 74 (66–80) | +12 | M | crowns on every row, sticky upsell and truncation read as pressure |
| 13 | Interaction UX | 72 (60–82) | 76 (68–83) | +4 | **L** | Paired flows not seen; Atcha b41 not driven live |
| 14 | IA | 76 (70–82) | 68 (60–75) | **−8** | M | Atcha Keşfet has nine sections; Biz is a hub |
| 15 | Discoverability | 72 (64–79) | 66 (58–73) | −6 | M | Paired's circles + area cards expose breadth quickly |
| 16 | Emotional UX | 68 (60–74) | 78 (70–84) | +10 | M | closure copy, candle bloom; Paired's "heartbeats" line is vanity |
| 17 | Partner-state UX | 80 (74–86) | 78 (70–84) | −2 | M | both strong; Paired: check badges, "Your turn"; Atcha: dashed ring, "sıra sende" |
| 18 | Accessibility | 60 (50–68) | 82 (74–88) | +22 | M | Atcha: enforced contrast tests, 2× text, 48 dp; Paired: low-contrast disc, truncation, VoiceOver unseen |
| 19 | Performance perception | 70 (55–82) | 74 (64–82) | +4 | **L** | Paired unobserved; Atcha measured on one iPhone 12 profile build, not low-end Android |
| 20 | **Overall UI/UX** | **70 (63–76)** | **76 (69–82)** | **+6** | M | judgement over rows 1–19 |
| 21 | **Product experience** (loop, breadth, reach, proof) | **76 (68–82)** | **66 (58–73)** | **−10** | L–M | Paired: breadth, a streak spine, public evaluation, 200k+ ratings; Atcha: one couple of proof, thinner breadth, better conversation |

**Reading.** Clear Atcha leads (≥ 8 points, ranges barely overlapping): **art direction, human warmth, premium polish, emotional UX, accessibility, brand**. Clear Paired leads: **colour, IA, product experience**. Everything else is inside the overlap — **do not claim a win**. The two product rows are the strategic ones: Atcha is *nicer to be in* and *less proven and less broad*.

### 10.7 Category navigation: Paired's circles vs Atcha's medallions

**What Paired shows (IMG_9198, Explore).** A horizontal row of **five flat discs** — Questions, Games, Packs, Quizzes, Secret Missions — each a pastel ground (lilac, cream, salmon, peach, deep navy) with **one spot object** (speech bubble, trophy, cards, bulb, eyes) and a one-word label beneath. Measured on the screenshot: disc ≈ **56 pt** across (≈ 14% of screen width), pitch ≈ 80 pt (gap ≈ 24 pt), **four and a half** visible — the fifth is cropped by the screen edge, which doubles as a scroll cue — label ≈ 15 pt regular. Below it is a *second* taxonomy: "Activities by area" cards (Communication, Conflict, Sex & Intimacy, LGBTQ+, Connection, Meaning & growth) with a one-line promise and a right-aligned illustration. So Paired has **two parallel category systems**: *format* (discs) and *theme* (cards).

**Why the discs work [I; design reasoning, not tested].** (1) A disc is a compact *figure* on a dark ground, comfortably above a 44 pt target (Fitts). (2) Equal size, equal pitch and a one-line label make the row read as a **set** (similarity and proximity) in a single glance. (3) **Hue and silhouette** differ per disc, so the type is recognised *before* the label is read (pre-attentive coding). (4) Five items sit inside a comfortable Hick range. (5) The clipped fifth disc invites scrolling without an arrow. **Where they fail:** the *Secret Missions* disc is dark navy on dark navy (weak figure/ground) and its label wraps and is clipped; discs name *formats* while people think in *needs*, hence the second taxonomy; and every item behind the discs wears a crown (§8.2).

**What Atcha shows (render `home_free_full`, iPhone 15; Keşfet "Konular").** A row of **round clay medallions** ≈ **70 pt** (±5, measured on the render) — a rim, the **same two faces** with a different prop, a tint from `AtchaHue`, the full topic name beneath, then a **stage word and a five-star row** ("Merak ★☆☆☆☆"). **Three and a half** visible, sorted by bond progress; titles are never truncated; a single hero "Sıradaki adım" above makes one recommended action.

| Dimension | Paired discs | Atcha medallions | Verdict |
|---|---|---|---|
| Size and target | ≈ 56 pt | ≈ 70 pt | Atcha matches (larger) |
| Spacing | pitch ≈ 80 pt, gap ≈ 24 pt | pitch ≈ 110 pt | Paired denser, Atcha calmer |
| Label | one noun, one line, one clipped | full name, never truncated, + stage word | **Atcha beats** |
| Colour | five distinct pastel grounds | seven quiet semantic hues, light tints | **Paired beats** on scan speed |
| Pre-attentive identity | disc colour + silhouette | prop + tint, but the *same faces ×N* | Paired beats; Atcha's repetition is its art risk (§14) |
| Number visible | 4.5 | 3.5 | Paired shows more breadth |
| Information scent | what *kind* of thing | what *topic* + how far you have explored it | **Atcha beats** (the star means "explored together", not quality) |
| Grouping | two taxonomies side by side | one taxonomy + a hero | Atcha simpler |

**Verdict.** Atcha **matches** the disc's affordance, **beats** it on label honesty and on what the progress marker means, and **still needs development** on pre-attentive differentiation. **Do not copy circles or pastel grounds.** Carry the existing `AtchaHue` family one layer further (a tint ring plus a word, §10.5 gap 3), let the **prop carry the identity** (an object-first medallion; faces only on the hero), show about four, and **do not add a second taxonomy**. Confidence MEDIUM (screens, not user tests).

## 11. Design principles audit

Twenty principles scored for **both products** (0–100; Atcha ±6, Paired ±8 because only static screens exist). Atcha is build 41. Evidence basis: Render = what appears on screen, Code = code/docs (code alone never earns a high score).

| Principle | Atcha | Paired | Evidence and note (Atcha) · Paired (screens cited) |
|---|---:|---:|---|
| Hierarchy (one focal object per screen) | 80 | 76 | Render: Bugün paper; Konuş pin; Keşfet hero. Biz has none beyond the count · *Paired:* Home daily rail and Discuss rows have a clear focus; Explore and Packs lists have none |
| Balance | 72 | 70 | Render: Bugün/Biz lower halves empty; art floats · *Paired:* dense lists; sticky banner crowds the header (9197) |
| Contrast (text/ground) | 82 | 74 | Code: enforced contrast tests; Render: paper-on-wine strong; glass cards weaker · *Paired:* light text on deep navy is strong; the dark "Secret Missions" disc nearly vanishes (9198) |
| Emphasis | 76 | 74 | serif for felt words; CTA weight consistent · *Paired:* pastel bands and outlined chips direct the eye |
| Proportion and scale | 78 | 72 | pageTitle 30/36; consistent · *Paired:* circles and cards consistent |
| Rhythm (vertical) | 74 | 70 | 32 dp gaps after b34; Keşfet long · *Paired:* regular cards, but crown rows repeat |
| Repetition / consistency | 78 | 72 | components reused; art repeats too much · *Paired:* one illustration family, but the same crown and expert portrait repeat |
| Variety | 60 | 78 | one canvas hue with seven light semantic hues, two faces; low variety by design · *Paired:* pastel type families give genuine variety |
| Unity | 86 | 72 | one world, one pair, one paper · *Paired:* cohesive purple world; stock animal photos break it (9197) |
| Whitespace | 72 | 64 | generous, sometimes empty · *Paired:* tight; rows and banner compete |
| Proximity / grouping | 80 | 76 | Konuş rows, Keşfet bands · *Paired:* area cards and type chips group well |
| Alignment | 82 | 70 | 24 dp gutter respected in renders · *Paired:* truncated titles and colliding sticky banner (9197, 9200) |
| Affordance | 78 | 74 | cards are tappable; chips look tappable; "Bu soruyu geç" plain text link · *Paired:* cards, chips, FAB look tappable |
| Feedback | 78 | 74 | reveal ceremony, haptics (C); presence · *Paired:* check badges on both photos, unread dots |
| Constraints / error prevention | 80 | 66 | one answer, seal, "Bu soruyu geç" is safe · *Paired:* paywall stubs and crowns block doing (9203, 9204) |
| Mapping (nav ↔ meaning) | 70 | 74 | "Biz" vs "Geçmiş" boundary blurry · *Paired:* five tabs with clear verbs |
| Visibility of system status | 76 | 78 | dashed ring, "sıra sende", waiting copy · *Paired:* "Your turn", "Unanswered", check badges (9196, 9206) |
| Recognition over recall | 80 | 62 | full titles, last-line previews · *Paired:* titles cut at 10–12 characters; five identical "You or me?…" rows (9200, 9201) |
| Aesthetic–usability | 82 | 74 | strong, with the usual halo risk · *Paired:* attractive, with the usual halo |
| Emotional design | 82 | 66 | closure copy, candle bloom, clay warmth · *Paired:* friendly but generic; the "heartbeats" line is vanity (9209) |
| **Average** | **77.3 (±6)** | **71.8 (±8)** | Paired judged **only from 17 static screenshots**; Atcha from renders and code (code alone never earns a high score) |

## 12. HCI audit

Nielsen's ten heuristics (build 41, expert review, no user testing — **limitation**; Paired rated from static screens, so flows such as errors and recovery are *not observed*):

| Heuristic | Atcha (1 best … 5 worst) | Paired | Note (Atcha) · *Paired (static screens only)* |
|---|---:|---:|---|
| 1 Visibility of system status | 2 | 2 | partner state is first-class; no progress for the monthly (does not exist yet) · *check badges, "Your turn", unread* |
| 2 Match with the real world | 1 | 3 | Turkish idiom, cultural references; "Biz/Geçmiş" naming still two words for one idea · *English UI in a Turkish storefront; "Sex & Intimacy" is plain* |
| 3 User control and freedom | 2 | 3 | "Bu soruyu geç", edit/delete messages; no undo on reveal (by design) · *Secret Missions is a paywall stub; no free state* |
| 4 Consistency and standards | 2 | 2 | five-tab map is standard; sheets and chips consistent · *same five-tab skeleton* |
| 5 Error prevention | 2 | 3 | sealed answer, confirmation for rank · *not observable beyond paywall copy* |
| 6 Recognition rather than recall | 1 | 4 |  · *titles cut at 10–12 characters; five identical "You or me?…" rows* |
| 7 Flexibility and efficiency | 3 | 2 | no shortcuts/search in Keşfet; no widget on iOS · *search icon, All / Unanswered / Answered filters, widget tile* |
| 8 Aesthetic and minimalist design | 3 | 3 | Keşfet nine sections; Settings long · *dense Explore; sticky banner* |
| 9 Help users recognise, diagnose, recover from errors | 3 | 3 | offline/error states exist; failed harness states show test debt · *not observed (flows unseen)* |
| 10 Help and documentation | 3 | 3 | "Neden bunu soruyoruz?" exists; evidence line coverage limited by F2 · *crisis helplines in Settings; expert portraits (staged)* |

Laws and effects, applied:

- **Hick's law** (choice time grows with options): Keşfet exposes ~25 entry points above the fold-and-a-half. Mitigated by the "Sıradaki adım" hero (a single recommended action). The monthly review must have **one** entry and **one** primary action per step.
- **Fitts's law**: bottom nav and primary CTAs are thumb-reach; 48 dp targets enforced (C).
- **Miller's 7±2 / chunking**: the five-item game rounds respect it; the monthly review should serve **≤ 8 items in ≤ 4 chunks**.
- **Peak–end rule** (Kahneman et al. 1993; people judge an experience by its peak and its end): Atcha's peak is the reveal; its *end* is "Yarın sizi yeni bir soru bekliyor" — good daily end. The monthly review's end must be the **artifact**, not a form-submit screen (§23–§24).
- **Goal-gradient / endowed progress**: bond stars use it legitimately (visible next step). It must never become a streak-style loss.
- **Zeigarnik effect** (unfinished tasks are remembered): exploited by Paired's "Unanswered" filter; Atcha uses "open topic tonight" — keep to *invitations*, not nags.
- **Norman's gulfs**: gulf of evaluation is small on reveal; **large on "what does the monthly heart mean?"** — the existing hearts check-in fails here (hearts 0–5 of five abstract themes, no anchors, no reveal ceremony).

### 12.1 The remaining principles you asked about — judged on what appears on screen

Scores 0–100 (Atcha ±6, Paired ±8). **A principle is not scored high because the code intends it**; accessibility for Atcha rests on enforced contrast tests *and* renders, for Paired on screens only.

| Principle | Atcha | Paired | What is on screen |
|---|---:|---:|---|
| Hick–Hyman (choice count) | 68 | 66 | Keşfet exposes ~25 entry points; the hero tames it. Paired Explore: five discs + six area cards + rails + banner |
| Fitts (target size, reach) | 78 | 76 | bottom nav and CTAs in thumb zone, 48 dp; Paired discs ≈ 56 pt, FAB |
| Gestalt: proximity | 80 | 76 | Konuş rows, Keşfet bands; Paired area cards |
| Gestalt: similarity | 74 | 80 | Paired's pastel types; Atcha's medallions are similar by *repetition*, not by meaning |
| Gestalt: common region | 76 | 78 | paper and glass cards; Paired's card rows |
| Figure / ground | 80 | 70 | ivory paper on wine is strong; Paired's navy disc on navy fails |
| Recognition over recall | 80 | 62 | full titles and last-line previews vs truncated, repeated titles |
| Progressive disclosure | 74 | 66 | topics → "Tümü", "Neden bunu soruyoruz?" sheet; Paired reveals the paywall at the first tap |
| Information scent | 74 | 55 | §10.3 |
| Cognitive load | 72 | 66 | Atcha Keşfet long; Paired lists dense |
| Feedback | 78 | 74 | reveal ceremony, haptics (code-confirmed); check badges |
| State visibility | 78 | 78 | both show whose turn it is |
| Error prevention | 80 | 66 | one answer, seal, safe skip vs gated actions |
| Recovery | 70 | n.o. | Atcha: edit/delete messages, offline states; Paired not observed |
| User control | 78 | 62 | skip is safe; Paired has paywall stubs with no free state |
| Affordance | 78 | 74 | tappable cards and chips; Atcha's "Bu soruyu geç" is a plain link |
| Accessibility | 82 | 60 | 2× text layouts, contrast gates, 48 dp; Paired: one near-invisible disc, truncation, VoiceOver unseen |

*n.o. = not observed.* The HCI score for both products is **an expert review, not a usability test**; the monthly review must be tested with real couples before any of this is trusted (§44).

## 13. Craftsmanship audit

**Strengths (C/R).** Motion tokens with reduced-motion end states; staged 1 s reveal with two haptics; lit-edge painter (single light source); backdrop painted once per size and look — measured on an iPhone 12 (profile build): raster time per frame 21–30 ms → 2–3 ms; frames over 16.7 ms while scrolling the four tabs 70–95% → 0 (1.0.9 appendix, owner-run); enforced contrast tests, 2× text layouts; 48 dp targets; disk-cached faces with fade-in; private by construction (sealed notes under RLS).

**Weaknesses.**

- **Test net down for one family** (§10 harness note): craftsmanship is *verified by tests*; 70+ failing screenshot states mean the next change can regress silently.
- **Empty states carry the brand pair but little function** (Bugün after the day, Biz).
- **Residual non-family art/icons** in settings and utility rows (documented as intentional).
- **One-builder QA**, one phone family measured; Android low-end and release build unmeasured.
- **Real-device build-41 pass outstanding** (this phase could not capture).

**Craft score (render-based, not on-device): 76 (68–83).** On-device re-measurement after 1.1 is a Definition-of-Done gate (§44).

### 13.1 Craftsmanship rubric (the "zanaat" test)

Element-by-element, **render-observed**; where something can only be seen live, it is marked *n.o.* (not observed) and Atcha's score is capped at 80 because it rests on code and release notes. 0–100, ±8.

| Element | Atcha | Paired | Evidence |
|---|---:|---:|---|
| Spacing consistency | 78 | 72 | 24 dp gutter, 32 dp section gaps (b34+) in Atcha renders; Paired's sticky banner collides with the header (9197) |
| Optical alignment | 74 | 70 | Atcha: the "Bu soruyu geç" link competes with the CTA; Paired: tight but aligned |
| Typography | 80 | 74 | Fraunces for felt words, Inter for reading; Paired truncates (9200, 9205) |
| Line-height | 78 | 72 | |
| Icon alignment | 70 | 74 | Atcha: Material utility icons beside the clay pair; Paired: one icon family |
| Radius system | 80 | 76 | |
| Stroke weights | 72 | 74 | Atcha: hairline lit-edge vs Material icon strokes |
| Shadows and light | 84 | 70 | one light source (lit-edge painter) vs flat |
| Asset crops | 72 | 62 | Atcha: close crops risk the uncanny; Paired: clipped label, stock photos |
| Image quality | 76 | 68 | |
| Micro-spacing | 72 | 68 | |
| Baseline alignment | 76 | 72 | |
| Component state quality | 76 | 72 | |
| Empty states | 62 | 68 | Atcha: large empty ground carrying only art (Bugün after the day, Biz) |
| Animation polish | 80 (code) | n.o. | staged 1 s reveal, reduced-motion end states |
| Visual transitions | 74 (code) | n.o. | |
| Loading states | 72 (code) | n.o. | disk-cached faces with fade-in |

**Unweighted mean of the render-observed rows:** Atcha **75**, Paired **71**. §10.3 scores craft at 76 / 74 because it also counts states and motion that this phase could not see; the difference is inside the ranges. **The subtle "indie" gaps this rubric reveals in Atcha** are (1) empty states that carry art but no function, (2) mixed icon families, (3) close clay crops, and (4) a broken visual-regression net.

## 14. Art direction audit

**What it is now.** A wine/ivory world lit from the upper left; **Hilo and Selo** as claymation-style figures (identical faces by lock, outfits follow the concept — `ATCHA_ART_BIBLE`, `ATCHA_PAIR_PLACEMENT`), Gemini-generated and keyed through a repeatable pipeline; older 3D glass objects for game families; Fraunces serif for words that are meant to be felt; Inter for everything read.

**Judgement [I].**
- **Strong:** one palette, one light, one pair; the clay vignettes are warm and *specific* (a couple under a blanket with a phone; reading on a rug; pinky-promise). They feel handmade, which is rare in the category (Paired: vector sticker people; Between: photos; Widgetable: cartoons).
- **Risks:** (1) **mascot wallpaper** — the same two faces on nearly every screen blunts delight over months (the Duolingo lesson: Duo works because the character *acts* and *changes*, not because it is everywhere); (2) **uncanny/plastic** reading in some close crops — judge with real devices; (3) **representation** — the fixed pair is a man and a woman. That is a deliberate brand decision and consistent with the Turkish market; it is a **market-size and inclusion consideration, not a recommendation** (Paired has an LGBTQ+ area; in Turkey the legal/store-policy risk differs); (4) **pipeline fragility** — art depends on a browser chat model and hand-tuned keying (GrabCut + polygon hints); a monthly artifact multiplies the number of assets (12 months × 2 themes). **Decision needed before any monthly scene art is commissioned.**
- **Opportunity:** a *small authored vignette set* (12 seasons/moods × 2 themes) drawn in the same clay language, used **only** on the monthly card and the year shelf — scarce, therefore special (§24, §16).

> **Owner review (26 Oct 2026) — superseded:** decision 5(a) replaces "scarce, therefore special" with the pair on every suitable screen (§0, §16.1). The vignette set stays, in the wood-and-yarn language.

**Art direction score: Atcha 80 (72–86); Paired 65 (58–72).**

### 14.1 Art-direction rubric (be strict)

| Dimension | Atcha | Paired | Note |
|---|---:|---:|---|
| Coherent visual world | 86 | 76 | one palette, one light, one pair vs a cohesive purple world broken by stock photos |
| Human warmth | 82 | 68 | |
| Relationship imagery | 80 | 68 | couples *doing* things vs abstract spot objects (lips, bandaged heart, chilis) |
| Character system | 78 | 56 | a locked pair vs no recurring characters except a repeated expert portrait |
| Photography | 66 | 60 | real photos only in Geçmiş (b34); Paired's stock animal photos on pack cards |
| Materiality | 84 | 52 | clay and a lit edge vs flat vector |
| Semantic colours | 68 | 82 | the gap named in §10.5 |
| Illustration discipline | 76 | 74 | Atcha: glass-object game art still sits beside the clay |
| Authored feel | 84 | 68 | |
| Originality | 82 | 60 | |
| Restraint | 90 | 48 | no crowns, no confetti, no count-ups |
| Maturity | 80 | 72 | |
| **Unweighted mean** | **80** | **65** | headline scores 80 (72–86) and 65 (58–72) |

**Strictest reading.** Atcha's art is *ahead* of Paired's and *behind* what a 90+ product shows in two places: **semantic colour** and **photography** (real faces at the right moments), and it risks **mascot wallpaper** (§14, above). Paired's art is competent and generic; its restraint score is the lowest on the sheet because the screens spend the user's trust on crowns.

## 15. Brand audit

| Dimension | Reading | Score |
|---|---|---:|
| Name and sound | "Atcha" is short, soft, easy; Turkish "Hâ" echo; no meaning conflict found [I] | 78 |
| Positioning | "Birlikte" ritual app for couples; private; Turkish-first | 80 |
| Voice | Turkish, calm, second-person plural ("Cevaplarınız birlikte açılır"), no exclamation spam | 86 |
| Visual identity | wine + ivory + serif + clay pair | 82 |
| Promise vs proof | promises warmth and privacy; **no outcome evidence, no named expertise** | 60 |
| Differentiation vs Paired | restraint, privacy, cultural fit, art; *not* breadth or expertise | 76 |
| Trust architecture | sealed reveal, data export/delete, no ads, honest paywall; missing: reviewed-by | 72 |
| **Brand strength** | | **76 (70–82)** |

**Brand risk:** the **promise that outruns the proof**. "Scientific" or "expert" claims are *not currently supportable* (all content `editorial`). The brand's safest, strongest position for 1.1 is **honest warmth**: "we are careful, we are private, we tell you why we ask — and we say what we do not know."

### 15.1 What the brand should own (architecture)

| Element | Proposal for 1.1 | Evidence / reasoning |
|---|---|---|
| **Brand promise** | *"İkiniz için sakin, özel, dürüst bir yer."* — a calm, private, honest place for the two of you. Longer: *Atcha gives two people a reason to talk, and a place to remember it.* | the only promise §46's evidence can defend: no outcome claim, no expertise claim |
| **Emotional territory** | tenderness · curiosity · calm trust (not excitement, competition or anxiety) | §26 ethics test; §10 emotional-UX reading |
| **Product personality** | a thoughtful friend who sets the table and then leaves the room: warm, direct, adult, quietly funny, never pushy | voice audit (§15.3); the closure copy is the best line in the app |
| **Visual character** | wine canvas · ivory paper · serif for felt words · one clay pair that *acts* · one light source *(the 1.0.9 character; the 1.1 direction is Atölye, §0)* | §14; §40 |
| **Verbal character** | native Turkish, specific, short, non-therapeutic, non-corporate, no exclamation spam; "sen" for the person, "siz" for the couple | §6.7, §15.3 |
| **What Atcha is not** | a test, a score, a coach, a points game, a messenger, a surveillance tool, an "expert-approved" product (until a real review exists), a pet | §38 do-not-build |
| **Differentiators** | (1) its most important moment is **a conversation between the two of them**; (2) **honest** — no score, no streak that can be lost, no fake authority; (3) **Turkish-native**; (4) **private by construction**; (5) **made by hand** | §47 |
| **Brand principles** | **Warm first, honest always** · **Say why you ask** · **Make room to talk** (the best moment is the conversation, not the screen) · **Be specific, not clever** · **Keep what they made** | §40.2 |
| **Brand anti-patterns** | "İlişkiniz 84/100" · "Partnerin seni bekliyor!" · crowns or locks on care · a mascot that is sad · stock "experts" · translationese · confetti on intimacy | §25–§26, §33.5 |

### 15.2 Are *editorial intimacy* and *handcrafted intimacy* still the right directions?

**Verdict: both hold, but they do different jobs, and a third word is missing.** [I; MEDIUM]

- **Editorial intimacy is the stronger *system*.** It is the grammar of layout and voice — serif for the words that are meant to be felt, paper that holds one object, restraint, calm hierarchy. It carries every new 1.1 surface (the reveal, the conversation card, the Kartpostal v0) **without art**, which matters because art is Atcha's scarcest resource (§14).
- **Handcrafted intimacy is the stronger *signature*.** It is the material grammar — clay, a lit edge, objects. It is what makes a screenshot recognisable, but it is also the source of the **mascot-wallpaper** risk when it is used everywhere. Use it where something *happens* (a vignette, an empty state), not as wallpaper. *(Owner review, 26 Oct 2026: the owner chose the pair on every suitable screen over scarcity; see §0.)*
- **What neither word says is *honest*.** The category's most visible trust failure is pressure (crowns, streaks, scores). Atcha's real position is *calm honesty*. **Proposal:** keep both as design directions, with **honesty as the tone that governs them**; test whether the Turkish rendering of "editorial" (editoryal) reads as cold to 18–30-year-olds before it appears in any copy.
- **Challenge accepted, not upheld:** the evidence in the final screens does **not** support replacing either direction; it supports *narrowing the use of the second*.

### 15.3 Verbal system: good Atcha, bad Atcha

Calm, direct, adult, specific. The test for every line: *would a thoughtful Turkish friend say this?* All Turkish below is a **draft for a native copy review**.

| Moment | Good Atcha | Bad Atcha (why) |
|---|---|---|
| Daily prompt | "Bu hafta seni en çok ne güldürdü?" | "Bugün partnerinle bağını güçlendirmeye hazır mısın? 💞" (marketing, calque, pressure) |
| Waiting | "Cevaplarınız ikiniz de bitirince açılır." | "Partnerin seni bekliyor! Onu hayal kırıklığına uğratma." (guilt) |
| A difference at reveal | "Burada farklı yerlerde duruyorsunuz." | "Uyumsuzluk tespit edildi: %40 eşleşme." (score, verdict) |
| Skipping | "Şimdi değil — sorun yok." | "Bu soruyu geçmek ilişkine zarar verebilir." (fear) |
| Why we ask | "Bunu soruyoruz çünkü … Araştırmaya dayalı bir fikir; klinik bir ölçek değil." | "Uzmanlarımız onayladı!" (fake authority, when no expert exists) |
| End of the month | "Kasım'ı konuştunuz. İşte kartınız." | "Tebrikler! 5. Ay rozetini kazandınız! 🏆" (game) |
| A missed day | (nothing) | "3 gündür cevap vermedin! Serini kaybetme." (loss) |

**Rules for writers.** Use *sevgilin* (or *eşin* after marriage), not *partnerin*, by default; write the second person to a *person* and the second-person plural to the *couple*; no exclamation marks except where a person would really exclaim; one idea per line; a number only when it is a date or a count of *things made*, never a rating of people.

### 15.4 Turkish naturalness, in brief

§17 F9 found the corpus idiomatic and specific (halay, kına, bayram sabahı, kız isteme), with **two issues**: the *partnerin* / *sevgilin* / *eşin* mix, and some long scenario items that read like translated vignettes. The test: *"Bu ay algılanan partner duyarlılığın nasıldı?"* is the failure mode; the human version is *"Bu ay anlaşıldığını hissettin mi?"*. Construct names stay internal; the question speaks like a person. A **native read by two 18–30 readers** is a gate for every new item (§44).

## 16. Avatar and character research

**Question.** Should Atcha add user avatars (custom characters) or extend the Hilo & Selo brand pair?

**Evidence (labelled).**
- **Mascots and persistent characters** raise brand recall and emotional bonding when they *act* in context rather than decorate (Duolingo's Duo is the standard example; company case studies [M] — not peer-reviewed). People respond socially to media agents and persistent characters [I; background]; the risk is a *felt obligation* to the character (**virtual-pet guilt** — SumOne users described it, and *Tomurcuk*'s bud now wilts), which Atcha explicitly rejected (§38).
- **User-made avatars** (Bitmoji, Zepeto) raise self-expression and sharing; they need an asset pipeline an order of magnitude larger and create moderation and consistency problems; Atcha's identity depends on *one locked pair* (`ATCHA_ART_BIBLE` §11).
- **Photos beat avatars for couple identity**: the couple's own faces already anchor Bugün, Konuş and Biz (real-device b34), and Paired's own Timeline/Us screens show photos carrying the emotional weight [S: 9208–9209].
- **Uncanny-valley risk** [I; background]: stylised clay avoids it better than semi-photoreal; close crops of Hilo/Selo should stay stylised.

**Recommendation for 1.1 (documentation-level):**
1. **Do not build custom avatars.** Keep Hilo & Selo as *narrators and stage characters*, never as "your" avatars.
2. **Let the pair act.** A small authored set of **monthly vignettes** (12 + a few mood poses) where the pair is *doing the month* (autumn walk, kitchen at night, long-distance call) — used on the Ay Kartpostalı and the year shelf (and, by owner decision 5(a) of 26 Oct 2026, the pair also appears on every other suitable screen; see §0 and §16.1).
3. **Keep the couple's real faces as identity** and offer, optionally, the couple's own photo on the Biz hero (a per-device opt-in).
4. **Decide representation consciously** (one-line product decision recorded in the Art Bible): fixed man+woman pair now; revisit with real user feedback and legal advice before expanding.
5. **Never**: pets, care mechanics, currency, "your character is sad".

### 16.1 The character roster (how many, which roles, when)

*Inspired by* **It Takes Two** (the 2021 co-op game that turns the couple into hand-made dolls) for **tactile silhouette, physical materiality, imperfection and expressive faces** — *not* for its characters, plot or look.

| Question | Recommendation | Reasoning |
|---|---|---|
| **How many recurring characters?** | **Two: Hilo and Selo. No third.** | a third (a coach, a pet, a mascot) turns the app into a relationship *with the app* (§38 N5) |
| **Roles** | **Stage characters and narrators of ritual states**: waiting, reveal, empty states, the month's vignette — and, by owner decision 5(a) (26 Oct 2026), a companion on every suitable screen, in scenes that include hugging and kissing. **Never "you", never a judge, never a coach.** | the pair *acts*; users keep their own faces |
| **Names** | Hilo (woman) and Selo (man) are the brand pair's names. **Product copy addresses the couple, not the characters.** | avoids "Hilo is disappointed" |
| **When they appear** | **Superseded by owner decision 5(a), 26 Oct 2026:** on every suitable screen — topics, Keşfet, Konuş, games, list rows, results, empty states and the tab bar; scenes include hugging and kissing; **never** in notifications; asset volume at least that of 1.0.9 (24 love scenes + 32 medallions + 2 portraits) | the owner chose warmth and recognition over scarcity; the §14 wallpaper risk is managed by the variety of scenes, not by rationing |
| **When photos replace them** | Geçmiş and Konuş identity (the couple's own faces); an **optional** couple photo on the Biz hero (per-device opt-in) | real faces carry the emotional weight (§16 evidence) |
| **When sculptural objects replace them** | Topic medallions (the prop leads, §10.7); **some Kartpostal months** (two mugs, a blanket, a candle, a window) where a figure would imply presence; date ideas | objects are warmer than faces at small sizes and cheaper to make |
| **If an avatar system is not improving the product** | **Say so: custom avatars are not**; the fixed pair does the job | §16 evidence |
| **Not now, not without evidence** | alternative pairs, same-sex pairs, mood-reactive poses | a brand-representation decision to record (§1.1 D9), not to make in this phase |

## 17. Current question bank audit

**Method.** The audit is *programmatic first, editorial second.* A read-only export of `public.questions`, `public.content_packs`, `public.game_types` and `public.evidence_sources` was taken from production inside a `begin transaction read only … commit` block. These tables are the product's own seed content, not user data; no answer, message or memory was selected. The export was analysed in Python (counts, exact and near-duplicate detection by token Jaccard ≥ 0.7, template/opening analysis, metadata cross-tabs) and then **read by hand**: about 330 Turkish prompts were sampled across every pack, every depth level, every construct, and every item matching a controlling-behaviour lexicon (89 hits, all read). Judgements below that are editorial are labelled [I]; counts are [A].

### 17.1 What is in the bank (production, 26 Oct 2026) [A]

| Fact | Value |
|---|---|
| Active questions | **2,267** (5 inactive) in 28 packs; 1,257 free-pack, 1,010 Atcha+-pack |
| Formats | binary 665, choice 576, text 423, scale 264, who 234, rank 105 |
| Games (game_type_id) | daily-only pool 466; predict 399; this_or_that 337; what_would_you_do 248; who_more 234; red_green 173; kac_kalp 159; hizli_tur 111; sirala 105; guess 35 |
| Tone | light 1,453; deep 556; flirty 258 |
| Risk | R0 1,493; R1 655; **R2 119**; R3 0 (R3 cannot be active by constraint) |
| Depth (1–5) | **1: 908 · 2: 939 · 3: 349 · 4: 71 · 5: 0** |
| Review level | **`editorial` for all 2,267**; `reviewed_by` set on 35 (“Atcha content candidate”) |
| Languages present in `prompt` | tr 2,267 · en 2,134 · es 1,811 · pt-BR 1,811 · de 1,269 · fr 1,269 · uk 1,269; 456 items are tr-only by `locales` |
| Evidence ledger | 44 `evidence_sources` rows (grade A 5 · B 33 · C 6), of which **11 are linked to any question** |
| Average Turkish prompt length | 53 characters (median 52; max 140; 85 items under 25) |
| Exact duplicate prompts | 1 pair (`wyr_flortoz_03` / `_07`: "Hangisi seni daha çok heyecanlandırır?") |
| Near duplicates (Jaccard ≥ 0.7) | 5 further pairs ("Çay mı, kahve mi?" ↔ "Kahve mi, çay mı?"; "Bir fısıltı mı, bir bakış mı?" ↔ "Fısıltı mı, bakış mı?"; two "important things for an evening" rank prompts; two "control for a night" items) |

**Reading.** The bank is *not* redundant and *not* thin. It is large, varied and carefully worded. The weaknesses are about **what the metadata claims**, **how deep it goes**, and **a few safety-framing gaps**.

### 17.2 Findings

**F1. The strongest-evidenced constructs have the smallest packs [A].** The three packs that map most directly onto the best-supported mechanisms — `takdir_minnet` (appreciation/gratitude), `iyi_haber` (capitalization), `onarim_baglanma` (repair) — hold **18, 18 and 19 items**, against 150 in `eglenceli` (play) and 162 in `gunluk`. Construct counts tell the same story: appreciation 54, capitalization 55, repair 64 versus play 496 and shared_meaning 431. Two of the highest-volume constructs (`play`, `shared_meaning`; 931 items = 41% of the bank) carry **no evidence ids at all**. The bank's volume is inversely related to its evidence strength. [I] This is the natural result of building content for engagement first; it is also the cleanest 1.1 rebalancing lever (§20).

**F2. Construct labels follow the game format, not the item [A].** 299 of the 434 `predict`/`guess` items (69%) are labelled `empathic_accuracy`, including "Kafanı dağıtmak için ilk neye başvurursun?" and "Günde kaç bardak çay ya da kahve içersin?". 194 of 234 `who_more` items are `play`. Evidence ids are then attached **by construct** (260 items cite `sened_2017` and `simpson_2003`). A prediction about tea consumption does not exercise the empathic-accuracy phenomenon those papers study (accuracy about a partner's *thoughts and feelings*), and `sened_2017` in fact warns against treating accuracy as a goal. If "Neden bunu soruyoruz?" is shown to users as-is it **over-claims** [I]. Fix is a re-tag by *item content*, with `evidence_ids` only where the item exercises the construct, and an explicit "this is playful; no claim" tier for the rest.

**F3. "Depth" conflates vulnerability with sexual intensity [A].** `arzu` and `cesur_gece` are 100% depth 3 (60 + 60 items) because intimacy intensity was encoded in the depth field. Excluding the 258 flirty items, only **289 of the remaining 2,009 items (14%) are depth ≥ 3**, and **none are depth 5**. Packs where couples might *grow* (derin 36%, sinirlar 38%, kıskançlık 39%) are the deepest; the daily/fun/romantic/memories packs are 0–5% depth ≥ 3. There is no per-item ladder (prerequisites, "earns the right to ask"), only a number [I].

**F4. Governance level is uniformly `editorial` [A].** All 2,267 items are `review_level = editorial`; none is `science`, `clinical` or `safety`. 35 carry `reviewed_by`. The earlier plan (six-pass pipeline with dyadic cognitive testing; expert roles) is not reflected in the data. **Atcha must not display "uzman incelemesi" anywhere until this changes** (honest authority, §5, §33).

**F5. Controlling-behaviour items are present without a healthy-norm anchor [A/I].** A lexicon scan (location, phone, password, clothing, social-media checking, “control”) hit 89 items; all were read. The majority are benign (e.g., "Konumu sadece yolculuk bitene kadar, karşılıklı isteyerek paylaşmak" is a *consent-framed* red/green item). A small set is a genuine concern because the options **present monitoring or control as one equal choice** with no framing of the healthy norm:

- `sinirlar` / predict: *"Partnerin kıyafetine karışsa tepkin ne olur?"* with an option *"Kararın bende olduğunu söylerim"*.
- `sinirlar` / predict: *"Telefonunun şifresini bilmem sana nasıl gelir?"* with options that treat password-sharing as a matter of taste.
- `sinirlar` / red_green: *"Sevgilinin story'lerine kimlerin baktığını tek tek kontrol etmek"* and *"Telefon şifresini bilmek ama izinsiz açmamak"* (the latter reads as a green flag).
- `cesur_gece` flirty (R1–R2): "control for a night" items (consensual power exchange) are correctly gated behind both partners' opt-in, but the sibling item *"Hoşuna gitmeyen bir şeyi 'bir kere deneyelim' diye ısrar etmek"* is a **red-flag item inside the same pack**, which is good practice; the pack needs a consent-first framing line, not removal.

Recommended: not deletion but (a) re-classify these to a `boundary_negotiation` tag, (b) add a **healthy-norm follow-up** to the result screen ("Sınırlar iki tarafın da rahat olduğu yerde kurulur; biri diğerini denetlemek zorunda hissediyorsa bu konuşmaya değer"), (c) never serve them as the *daily* question or in a first-month sequence, (d) route them through the `safety` review level with a Turkish clinician reviewer once one exists. This is the single most important content-safety item in this audit because **coercive control is normalised by balanced-option framing** [I; supported by the IPV literature the earlier report cites, to be re-verified in §33].

**F5b. `R3` is structurally excluded [A]**, which is correct; but a *private* route does not exist for a person who recognises their own situation in an item (§33) *(owner review, 26 Oct 2026: no private route or resource cards will be added in 1.1; healthy-norm framing is the response)*.

**F6. Mis-tagged constructs are common outside predict items [A/I]** (examples from the sample): "Aramızdaki çekimi ilk ne zaman fark ettin?" is `sexual_communication` (it is appreciation/capitalization); "Yakın bir arkadaşınla baş başa yemeğe çıkmak." in a jealousy pack is `responsiveness` at depth 4/R2; house-arrangement scenarios in `bizim_evde` are `repair`. Sexual communication has **161 of 184 items with no evidence ids** although the evidence ledger contains `mallory_2022` and `montesi_2011`.

**F7. Orphan prompts that cannot stand alone [A/I]:** "Hayatta öncelikler." (rank), "Ortak bir hayatta hangisi?" (this_or_that) read as titles; their meaning is in the options. Fine inside a game; poor if surfaced as a notification, a search result, or the daily-question card.

**F8. Language coverage is uneven [A].** Seven languages are advertised; **1,269 items (56%) exist in all seven**, 1,811 (80%) in five (tr, en, es, pt-BR + (the ones with `locales` null)), and de/fr/uk lack the later additions. English is missing on 133 active items. For a Turkish-first product this is acceptable; as a claim ("7 dil") it is partly true.

**F9. Register and naturalness are strong; two small issues [I].** Turkish is idiomatic, contemporary, humorous and specific (halay, kına, takı töreni, sarma tabağı, kandil, bayram sabahı, hayat pahalılığı, kız isteme). A native-register pass is still advisable for two reasons: *"partnerin"* (83 items) alongside *"sevgilin"* (66) and *"eşin"* (4) mixes registers — Gen Z Turkish speakers mostly say *sevgilim/sevgilin* for dating and *eşim* only after marriage, while *"partner"* reads as a psychology-blog calque; and some long scenario items (≥110 characters) read like translated vignettes. **Hypothesis, to be tested with 8–10 native speakers aged 18–30**, not a finding.

**F10. Negative-valence share is low, positive framing is dominant [A/I].** A rough lexical flag finds ~6% conflict/negative-scenario items against ~20% affect-positive; the bulk is neutral preference play. That is good for retention and safety; it **under-serves repair and difficult-conversation practice**, which is where digital interventions with the strongest evidence (OurRelationship-type programmes, Doss 2016; Kernová 2025) concentrate [S].

**F11. Cultural tagging is a real asset [A].** `kok_aile` 206 items, `para` 111, `dugun` 51, `misafir` 45, `bayram` 37, `gelenek` 29, `mahremiyet` 25. This is a differentiator no competitor in the corpus has (Paired has no Turkish localisation, [P] earlier research). It is **under-exploited** because the tag does not feed selection (§30).

### 17.3 Quality rubric (editorial; ±6 points)

| Dimension (weight) | Score | Why |
|---|---:|---|
| Construct validity and evidence traceability (20) | 8 | Labels follow format (F2); 56% unlinked; all `editorial` |
| Depth range and progression (15) | 7 | 83% depth ≤ 2; no depth 5; depth field conflated (F3) |
| Conversation potential (15) | 11 | Text items and follow-up types (curiosity 1,552) are strong; choice-only items yield little talk (usage §17.6) |
| Turkish naturalness and register (15) | 12 | Idiomatic; mild partner/sevgili mixing (F9) |
| Emotional safety and coercion-awareness (15) | 9 | R3 excluded, flirty gated; balanced-option controlling items (F5) |
| Diversity and non-redundancy (10) | 8 | Few dups; template clusters ("Hangimiz bir…" 25, "Bu hafta…" 18) are benign |
| Stage and context fit (10) | 6 | Cultural tags strong; no explicit stage/long-distance per-item metadata driving selection |
| **Total** | **61 / 100** | *Strong raw material, weak governance.* |

### 17.4 What to do about it (documentation-level recommendations; nothing was changed)

1. **Re-tag, do not rewrite.** An item-level pass assigning `construct`, `evidence_ids` and `depth` from *content*, with a mandatory "no claim (playful)" label. Expected effort: one editor, ~2 working days for 2,267 items with the triage script as first pass.
2. **A `depth_ladder` field** separate from `intensity`: `{vulnerability 1–5, prerequisite_depth, can_open_with}`; leave sexual intensity in `intensity`.
3. **A "boundary-negotiation" safety tag** and healthy-norm follow-ups (F5).
4. **Grow the small high-evidence packs first:** `takdir_minnet`, `iyi_haber`, `onarim_baglanma` to ≥ 60 each (~120 new items) before adding anything to `eglenceli`/`gunluk`.
5. **Native-register read** (F9) and an **English/de/fr/uk completeness** decision.
6. **Link all 44 evidence sources** where they genuinely apply (33 are unlinked), and add **item-level limits text** to "Neden bunu soruyoruz?" (the ledger already has `limits`).
7. **Do not surface "uzman onaylı" in any UI** until at least `review_level='science'` is true for a defined subset.

### 17.5 Content that most belongs in a monthly review (what the bank lacks)

The bank has **no relationship-satisfaction, commitment, shared-time-quality, fairness/load, felt-security or digital-distraction items** (§22). Monthly reflection is a different instrument from a daily prompt and needs its own pool.

### 17.6 Usage evidence (read-only, aggregate counts only) — and its limits [U]

**Production reality: 2 profiles, 11 couple rows, exactly 1 couple with two active members** (created 5 Oct 2026; 22 days of data), one partner being the app's builder. Everything below is *leak-finding for one couple*, not an estimate of anything. Counts only; no content was read.

- 4,040 analytics events; 992 answers; 519 discussion messages; 18 memories; 0 `answers.note` (shipped 25–26 Oct; too early to read); 1 mood set; 1 "bu akşam konuşalım" topic (marked and done 25 Oct); **0 monthly check-in rows** (the existing hearts-based "Bu ay nasılız?", shipped in 1.0.5, has never been completed in production; October is not over, and it lives deep in the Biz → week page).
- Answers per day by the two partners (Istanbul days): steady-state 10–16 each on most days, peaks of 60–70 on build/QA days (9–12 Oct) and 21 each on 26 Oct. **26 Oct had 142 discussion messages (94 + 48)** — a conversation burst on the day builds 38–41 were installed and discussed: builder-confounded, treated as QA, not use.
- Push volume last 8 days by outcome (counts): `discussion_message` sent 36, skipped_stale 15, skipped_present 13; `game_started` skipped_stale 18; `game_results` sent 17; `game_turn` sent 14; `gentle_reminder` sent 11; `weekly_report` sent 4; new budget outcomes (`skipped_quiet`, `skipped_bundled`, `skipped_present`) are firing. The 1.0.9 push budget is observably working.
- Consistent with the 20-day audit (1.0.9, §5): the **daily question is the item that becomes conversation** (3/3 two-sided threads in phase 2) but is skipped most (3/10 days); initiation is lopsided (≈75% of first answers by one partner).
- What this does **not** show: any effect of 1.0.9 mechanics, anything about a second couple, retention, or a monthly-review need. **The honest conclusion is that Atcha has no outcome evidence at all beyond one couple and must treat every 1.1 feature as a hypothesis with a measurement plan (§34).**

### 17.7 The usage case study, dimension by dimension (what could and could not be read)

**Two periods, kept apart.** *Builder/QA period:* 5–15 Oct (peaks of 60–70 answers a day on 9–12 Oct) and the install-and-discuss burst on 26 Oct (142 messages). *Steady state:* **16–25 Oct** — nine active days, **270 answers**, 10–36 a day. One of the two people builds the app. Everything is *leak-finding*, not an estimate.

| Dimension asked for | What the read-only aggregates show | Reading |
|---|---|---|
| **Feature adoption** | 181 activity rows: games 145, daily 30, guides 4, custom 2; 18 memories; **1** mood; **1** talk topic (marked done); **0** monthly check-ins; capsule and year page **0**; 51 item views | the day and the game are used; **every slow-time feature is unused** (§28) |
| **Frequency** | answers on 21 of 22 days since 5 Oct; 9 of 10 days in the steady window | a stable daily habit for one couple |
| **Partner reciprocity** | both partners answer 10–16 a day in steady state; ≈ 75% of *first* answers come from one partner (1.0.9 audit) | symmetric volume, lopsided initiation |
| **Discussion generation** | 519 messages; ≈ 60% of threads two-sided in steady state, 3.8 messages a thread; the daily question is the item that reliably becomes talk (3/3) | the conversation is where the value is (§27) |
| **Response latency** *(new in this phase)* | of **144** items answered by both partners in the steady window: median gap between the two answers **≈ 25 minutes** (p25 ≈ 15 min, p75 ≈ 6.1 h, p90 ≈ 11 h); **15%** within 10 minutes, **29%** more than 6 hours | most reveals wait *minutes to hours*, not days: a monthly window of 7 days is generous; the sealed-reveal mechanic is not the bottleneck |
| **Session rhythm / time of day** | **64%** of the 270 steady-state answers fall between 18:00 and 22:59, **peaking 19:00–19:59 (110 answers)**; a late-night tail (01:00) is builder behaviour | one evening slot; a reminder at the couple's learned hour is the right cue (§27.3) |
| **Unused features** | monthly check-in, time capsule, year page, mood, custom prompts, talk topic (1) | the slow scales and the optional features |
| **Revisit** | `item_views` counts first opens only; no per-session or revisit event | **cannot be read** (§34.8) |
| **Notification conversion** | 8-day delivery outcomes only (§17.6); *opens are not attributable*, and the iPhone path is local reminders only | **cannot be read** (§34.8) |

**Do not over-read this.** N = 1 couple, one builder, 22 days, built-in test traffic. It supports *where to look* (the question, the conversation, the missing slow scales), never *what will happen* with strangers.

## 18. Evidence-based question design

> **CONCEPT — NOT IMPLEMENTED.** Rules for authoring and tagging questions in 1.1+. No content was changed.

### 18.1 The mechanism to design for

The best-supported account of how a shared question can help a couple is the **interpersonal process model of intimacy**: closeness grows when one partner **discloses** something and the other responds in a way the discloser experiences as **understanding, validating and caring** (*perceived partner responsiveness*; Reis & Shaver 1988; daily-diary test in Laurenceau, Barrett & Pietromonaco 1998 [S ✔]). Disclosure alone is weakly related to closeness; **disclosure that is met with perceived responsiveness** is what carries the effect. Collins & Miller's meta-analysis [S ✔] finds that people who disclose are liked more and like those they disclose to more, which fits a reveal-and-respond loop, but it is about *liking*, not about long-run satisfaction in established couples.

**Consequence for Atcha [I].** The unit of design is not *the question*; it is the **question + the reveal + the first response**. Atcha already has the reveal (sealed, simultaneous) and a thread; what it lacks is **response scaffolding**: today the three conversation starters are static strings (code truth, §2), `followup_type` is stored on every one of the 2,267 items (1,933 are not `none`) but **never rendered**.

### 18.2 What the evidence supports, construct by construct

| Construct | What it supports | Design rule | Evidence (verified ✔ = existence checked in this phase) | Limits |
|---|---|---|---|---|
| **Perceived responsiveness** | Felt understanding/validation/care predicts satisfaction; partly *constructed* by the perceiver (projection) | Ask about *felt* experience; never score who "listened"; give response prompts after reveal | Laurenceau 1998 ✔; Lemay, Clark & Feeney 2007 ✔ | Observational; perception ≠ partner's behaviour |
| **Capitalization** (sharing good news) | Sharing positive events with an *active-constructive* responder raises relationship well-being beyond the event itself | After a positive reveal, offer an **active-constructive** prompt ("Bunu bana biraz daha anlat") | Gable et al. 2004 ✔, 2006 ✔; Reis et al. 2010 ✔ | Mostly Western samples; effect sizes small–moderate |
| **Gratitude / appreciation** | Everyday gratitude "booster shot"; gratitude predicts relationship maintenance | Frequent, small, specific appreciation prompts; avoid forced thanks | Algoe, Gable & Maisel 2010 ✔; Algoe 2012 ✔; Gordon et al. 2012 ✔ | Diary studies; correlational |
| **Shared novelty / self-expansion** | Doing novel, mildly arousing things together raises relationship quality in the short term | Date ideas and novel shared tasks; do not promise long-run effects | Aron et al. 2000 ✔ | Mostly lab/short-term manipulations |
| **Curiosity** | Question-asking and follow-up questions increase liking | Prefer open "tell me more" follow-ups to closed ones | Huang et al. 2017 ✔; Kashdan & Roberts 2004 (ledger) | Mostly first-meeting designs |
| **Play** | Adult playfulness relates to satisfaction | Keep a play tier; do not claim it as intervention | Aune & Wong 2002 (ledger); Proyer et al. 2019 (ledger) | Correlational |
| **Support in stress** | Support helps when it is *responsive* and often when it is "invisible"; received support can backfire | Ask what *kind* of support helps; avoid "he should have…" items | Bolger, Zuckerman & Kessler 2000 ✔; Maisel & Gable 2009 (ledger); Bodenmann 2005 ✔ | Diary and lab; Western |
| **Repair and conflict** | Repair attempts and gentle start-ups matter; the "5:1 ratio" and divorce-prediction claims are contested | Teach *repair*, never rate "conflict health"; no ratio, no prediction | Gottman & Levenson 1992 ✔, 2000 ✔; Driver & Gottman 2004 (ledger); Fincham 2004 (ledger) | Observational; prediction claims are not cross-validated (the earlier report flags Heyman & Slep) |
| **Empathic accuracy** | Higher accuracy is *not* uniformly better; on relationship-threatening content it can hurt closeness | Never build "how well do you know me" scores; use "surprise" framing | Sened et al. 2017 (A); Simpson, Oriña & Ickes 2003 (ledger) | Lab tasks |
| **Digital-intervention format** | Structured programmes with stages outperform loose engagement; heterogeneity is high | Prefer *staged sequences* (the monthly review) to endless prompts | Kernová et al. 2025 (A); Doss et al. 2016 (A); Roddy et al. 2020 ✔ | Distressed or help-seeking samples; ≈ 8 h programmes, not 1-minute prompts |

### 18.3 What does **not** transfer

- **The "36 questions" effect** was shown in a short lab session with strangers (Aron et al. 1997 [S ✔]); it does not show lasting change in established couples. Do not borrow its claim.
- **Agapé's "80% reported improvement"** (Rochester pilot, 405 couples) and **Paired's "35.5% higher quality"** (JMIR 2025, observational) are **company-adjacent, non-randomised** results; both are useful as *signals that engagement correlates with outcomes*, neither supports a causal claim for Atcha.
- **Gottman ratios and bid percentages** are practitioner heuristics; the earlier research itself marks them unverified. Use the *ideas* (turning toward, gentle start-up, repair) without numbers.

### 18.4 Authoring checklist (every new item)

1. **One construct, content-derived** — tag from the item's *content*, never from the game format.
2. **Experience over opinion** — a concrete episode ("son ne zaman…") beats a generalisation.
3. **Symmetric** — both partners can answer it; no item that asks one partner to evaluate the other's character.
4. **A response path** — set `followup_type` and have the UI render its chip (§18.5).
5. **Declared depth and risk** — `depth` (vulnerability 1–5, §19), `risk` R0–R3, `intensity` for sexual content (separate axis).
6. **Controlling-behaviour test** — if an option makes monitoring, restriction or coercion one of equal choices, add a healthy-norm follow-up or rewrite (§17 F5).
7. **Cultural tag** — `kok_aile`, `para`, `misafir`, `bayram`… so selection can use it.
8. **Write natively in each language**, never translate idioms; Turkish register is *sevgilin/sevgilim*, not *partnerin*, unless the couple is married (*eşin*).
9. **Length ≤ 90 characters** for the prompt, with the nuance in the options; a prompt must make sense *alone* (notification, share, search).
10. **Evidence honesty** — attach an `evidence_id` only if the item *exercises* the cited construct; otherwise label **"oyun — bir iddia yok"**.

### 18.5 Response scaffolding after reveal (what to render)

| `followup_type` | When | Chip texts (Turkish, draft) |
|---|---|---|
| `curiosity` | answers differ or one is open text | "Bunu biraz daha anlatır mısın?" · "Bu seni neden çağırdı?" |
| `validate` | emotional or hard content | "Bunu duymak iyi geldi." · "Seni anlıyorum; bunu böyle yaşadığını bilmiyordum." |
| `capitalize` | positive content | "Bunu bana biraz daha anlat 🙂" · "En çok neresini sevdin?" |
| `action` | needs or preferences | "Bunu bu hafta birlikte nasıl yapabiliriz?" · "Bir tanesini deneyelim mi?" |
| `none` | pure play | no chips |

Selection rule: chips are chosen from `followup_type` and whether the two answers **match or differ** (matching → capitalize; differing → curiosity), never from a judgement of *which answer is better*. **Hypothesis to test**, not a finding: *active-constructive chips increase the share of two-sided threads* (usage baseline: 60% two-sided in steady state, 3.8 messages per thread; [U], one couple).

### 18.6 Seven-language consequences (translation vs transcreation)

Atcha advertises seven UI languages (tr, en, es, pt-BR, de, fr, uk); **1,269 of 2,267 active items (56%) exist in all seven, 456 are Turkish-only** (§17 F8) [A]. A question architecture that survives translation needs these rules:

1. **Write the Turkish and the English natively, then transcreate — do not translate idioms.** A construct is carried by a *situation* ("son ne zaman…"), not by a wordplay.
2. **Flag items that need transcreation, not translation**, with a `transcreate` marker at authoring time: anything built on *kına, bayram, kız isteme, kayın-*, *aylık dönüm*, a Turkish proverb, or a Turkish honorific. The flag decides whether the item ships in other languages at all.
3. **The five frequency anchors are not interchangeable across languages.** *Hiç · Nadiren · Ara sıra · Sık sık · Hemen hep* must be re-derived per language (never/rarely/sometimes/often/almost always is *close*, not identical); test the anchors with five native readers per language before the monthly review ships there.
4. **Register tables per language** (the *sevgilin / eşin / partnerin* problem has equivalents: *tu/vous*, *du/Sie*, *você/tu*, *ти/ви*).
5. **Length budget.** German, Portuguese and French run ≈ 20–30% longer; the 90-character rule (§18.4) applies to the *longest* language, and every monthly screen is tested at 2× text.
6. **Intimacy content is not a translation job.** The adult packs depend on a language's norms, **store-policy ratings** and law (§33); ship them per language only after a native sexual-health read.
7. **Numerals stay hidden** in the monthly review (words under hearts), which removes one source of cross-language drift.
8. **The Kartpostal's date and month formats** and the *"5. ay"* ordinal are localised, not concatenated.
9. **Money/family items** (`ext_03`, `ext_07`) are Turkish-first and **ship in other languages only after a transcreation review**.
10. **Authoring flow:** write → native review → clinician review (R2 items) → back-translation spot check of ten items per language → ship. *Cost: roughly doubles the per-item effort in a new language — an estimate, not a measurement.*

## 19. Content depth model

**Problem.** Today `depth` (1–5) mixes two different things: *emotional vulnerability* and *sexual intensity* (the adult packs are 100% depth 3). It is also unused by the selector. A depth model must answer: *what is it safe, and valuable, to ask this couple now?*

### 19.1 Three separate axes

| Axis | Values | Meaning | Gate |
|---|---|---|---|
| **Vulnerability depth** (D) | D1 play · D2 personal story · D3 meaningful (values, family, needs) · D4 vulnerable (fears, hurts, conflict, money and family boundaries) · D5 foundational (major life decisions, losses) | How much the answerer exposes | **Bond stage** + explicit "derin" tone consent |
| **Risk** (R) | R0–R3 (existing) | Potential to harm if mishandled (conflict, coercion adjacency, trauma, sexual pressure) | R2 ≤ 1 per round (exists); R3 never as exercise (exists) |
| **Intensity** (I) | low · medium · high | Sexual explicitness | **Mutual `allow_intimate`** (exists) |

### 19.2 Depth gates tied to the existing bond stages

| Bond stage (stars) | Max served depth | Typical shape |
|---|---|---|
| ★ Merak | D2 | preferences, stories, play |
| ★★ Yakınlık | D3 | values, small needs, family basics |
| ★★★ Güven | D4 with "deep" tone on | hurts, fears, boundaries — **one per round**, with a response chip |
| ★★★★ Güvenli üs | D4 | as above + guided conversations |
| ★★★★★ Derin bağ | D4 + guided D5 | D5 **only** inside a facilitated flow (Bu Ay Biz topic or a guide), never as a random daily |

Rules: (a) **no jump of more than one depth level above the couple's median of their last ten revealed items**; (b) after a skip, "bize uygun değil" or an unanswered 48 hours at D≥3, the next item is **one level lower**; (c) D5 never appears in a notification, a widget or a share image; (d) the stage unlock is *invitation*, not reward: no "you unlocked Derin" confetti.

### 19.3 Where the bank stands vs where it needs to go [A + I]

| Depth (non-flirty items, n = 2,009) | Now | Proposed share of the bank |
|---|---:|---:|
| D1 | 908 − 46 = 862 (43%) | 25% |
| D2 | 939 − 81 = 858 (43%) | 35% |
| D3 | 349 − 131 = 218 (11%) | 26% |
| D4 | 71 (4%) | 12% |
| D5 | 0 | 2% (guided only) |

The proposed shares are an **editorial policy**, not an optimum. Getting there takes a **re-tag pass** (many items now at D2 are really D3) **plus roughly +300 new non-flirty D3–D4 items** over 1.1–1.3, concentrated in appreciation, capitalization, repair, support and fairness (the best-evidenced constructs, now the smallest packs, §17 F1), each with a response chip, clinician-reviewed.

### 19.4 How packs should be organised

Atcha's 28 packs are **theme-led**; Paired shows **format circles plus area cards plus life-stage cards**. Six candidate axes, judged on evidence and on Atcha's own usage:

| Axis | Strength | Weakness | Role in 1.1 |
|---|---|---|---|
| **Relationship need** (appreciation, support, repair, fairness, closeness, play) | maps onto the best-evidenced constructs (§18.2); how couples *talk* about what they want | needs a re-tag (§17 F2) | **Primary axis** for packs and for the Keşfet hue family |
| **Time available** (2 · 10 · 30 · 60+ min) | the user's real constraint tonight (§19.5); Atcha already orders "Kısa bir şey" before "vaktiniz varsa" | not a topic | **A filter on top**, not a shelf |
| **Depth** | safety and pacing (§19.2) | feels like a leaderboard if shown | **A gate, never a browse axis** |
| **Life context / transition** (yeni sevgili, uzak mesafe, birlikte yaşam, söz/nişan, kayın/aileler) | high Turkish relevance (§6); the stage a person is actually in | small audience per stage | **An entry route**, shown once, then remembered |
| **Emotion / tone** (hafif, tatlı, derin, cesur) | easy to feel | subjective; invites mood inference | **A chip** the couple sets (explicit), not inferred |
| **Relationship stage by days** | cold-start (§30) | can feel like a timer | **Invisible default** for ordering, not a label |

**The "expert-pack feel"** that Paired communicates comes from *named areas, a definition paragraph at the top of each area, and a visible author* (screens 9199, 9200). Atcha can earn a truthful version: a one-line **"Bu alan ne için?"** definition per area, the "Neden bunu soruyoruz?" tier line, and a reviewer line **only when a real review exists** (§33.5).

### 19.5 Session design: 2, 10, 30 and 60+ minutes

| Time together | What the couple is offered (today → 1.1) | Where it surfaces | Note |
|---|---|---|---|
| **2 minutes** | the daily question; a quick reaction; "Günün hâli" | Bugün | the minimum ritual; **question first** (I5) |
| **≤ 5–10 minutes** | one game round; a "Kısa bir şey" activity; a Journey step (≈ 5 min, 4 steps) | Keşfet "Kısa bir şey", Yolculuklar | already time-ordered |
| **30 minutes** | **Bu Ay Biz** (≈ 8 min in-app, then a ≈ 15–20 min conversation); a topic pack as a guided talk | Keşfet hero in the window | the monthly ritual lives here |
| **60+ minutes** | a date idea; the time capsule; Bizim yılımız; a long Journey | Keşfet "Buluşma fikirleri", Biz | mostly **off the screen** |

**Make duration obvious.** Every card carries an honest duration chip (*2 dk · 5 dk · 20 dk · bir akşam*), and the Keşfet slate (§40.4 C) gains an **optional** "Bu akşam ne kadar vaktiniz var?" selector that *filters*, never nags. **Hypothesis (LOW confidence, to test):** a visible duration intent increases the share of Keşfet visits that end in a started activity. There is no couple-app evidence for it; the nearest support is general choice-overload and effort-estimation research.

## 20. Progressive depth strategy

A couple's first three months should feel like **getting to know each other slowly**, not a questionnaire that escalates on a timer.

| Window | What the couple meets | Why |
|---|---|---|
| **Days 1–7** | Starter sequence (existing first 14 ranked questions), play and preference games, D1–D2, one appreciation item | fast first reveal; success before risk |
| **Weeks 2–4** | D2–D3, family-basics and "ev" topics, first "iyi haber" item, weekly game | build the habit of *responding* (chips) |
| **Month 1 end** | **First Bu Ay Biz** (light "Tanışma ayı" variant) | teaches the monthly ritual early, safely |
| **Months 2–3** | D3, first repair and support items (low-risk framing), shared-novelty date idea | the constructs with the best evidence start to appear |
| **Month 3** | **Then vs now** appears in the review | first look-back |
| **Months 4–6** | D4 under the gate (one per round), guided conversations | trust has accumulated |
| **Month 6+** | Rotating pool by interests, bond stage and the couple's own monthly *requests* | personalisation from **explicit** signals only |

**Never:** a timer that unlocks "deeper" content on schedule; a depth badge; a depth leaderboard; D4–D5 in a notification; sexual intensity inferred from depth.

**Interaction with the monthly review.** The review is itself the **safest place for D4**: private first, independent reveal, an open invitation to talk, and an exit. A hard topic that appears *there* has a structure the random daily does not.

### 20.1 Progression without "levels"

The brief asks whether Atcha needs progression at all. **It needs the *sense* of a growing shared space, not a ladder.** Four forms considered:

| Form | Verdict | Why |
|---|---|---|
| **"Relationship Level 27"** or any rank | **Reject** | gamifies a relationship's worth; invites comparison and shame (§25–§26) |
| **"Birlikte keşfettikleriniz"** — a plain list of *what you have explored together* (topics, games, Journeys) | **Keep and relabel the bond stars** | information, not rank; "explored together" says coverage, not maturity |
| **Progressively opening conversation spaces** (depth gates as *invitations*, §19.2) | **Keep** | pacing for safety; never a badge, never a timer |
| **The monthly cards** accumulating in Biz | **Core** | the visible progression is *a story*, not a number |

**Alternatives researched and set aside:** per-topic mastery bars, "anticipation" drops, seasonal unlocks (all variable or scarcity-based, §26). *Subtle progression can create curiosity and anticipation without cheapening intimacy only if it describes what the couple has **done**, never what they have **become**.*

## 21. Monthly Review — concept

> **CONCEPT — NOT IMPLEMENTED.** Everything in §21–§24 is a design proposal for product-manager review. No code, schema, content or notification was created or changed.

### 21.1 The job it does

Atcha today produces **days**: a question, a quiz, a round, a conversation. It does not produce **a month**. A couple that has used Atcha for ten weeks has ~500 answers and no sense of *what the last month was like for each of them*, *where they stood in different places*, or *what they decided to do about it*. The one existing mechanism — the hearts-based **"Bu ay nasılız?"** (1.0.5) — has **0 completions in production**, no reveal moment, no reminder, no event, and a device-local skip; it sits inside the weekly page (§2, §17.6).

**The Monthly Review is a facilitated conversation that happens outside the app.** The app prepares it (private reflection), brackets it (independent reveal, one topic, an open invitation to talk), and remembers it (a keepsake). *Time in the app is not the goal; a real conversation is.* The success event is **both partners tapping "Yaptık"** after they have talked.

### 21.2 What the evidence does and does not support (honest authority)

| Design element | Closest evidence | Strength | Limit |
|---|---|---|---|
| **Private work first, then a joint conversation** | *OurRelationship*: in each section partners work separately, then talk together; 300 couples, satisfaction *d* = 0.69 vs wait-list (Doss et al. 2016 ✔) | MEDIUM-HIGH for *distressed* couples | ≈ 8 h with coach calls; stage order was never varied; **expect far smaller effects from a monthly 30-minute ritual** |
| **A structured check-in with strengths first and couple-generated options** | *Marriage Checkup*: 215 couples, intimacy *d* .20–.55, distress *d* .11–.39 (Cordova et al. 2014); Danish adaptation (Trillingsgaard et al. 2016) | MEDIUM (annual, therapist-led) | A self-guided analogue is **untested** |
| **Assessment + feedback alone** | RELATE trial (182 couples): no satisfaction effect without a facilitated conversation (Halford et al. 2017) | MEDIUM | Argues for the *conversation*, not the ratings, as the active ingredient |
| **Independent answers before a simultaneous reveal** | Exposure to others' answers raises agreement and confidence, not accuracy (Lorenz et al. 2011); a spouse's presence raises agreement (Zipp & Toth 2002) | HIGH that exposure changes answers | The partner is still an *audience*; independence does not remove impression management → private and skippable items |
| **Appreciation first, specific, other-praising** | Algoe et al. 2010, 2016; Gordon et al. 2012 | MEDIUM | Forced gratitude can backfire when responsiveness is low |
| **Asking about outside stress before relationship topics** | Dyadic coping *r* = .45 with satisfaction (72 samples; Falconier et al. 2015); outside stress amplifies reactivity (Neff & Karney 2009) | MEDIUM-HIGH (associational) | Strongest evidence is cross-sectional |
| **Month boundary / personal landmark** | Temporal landmarks raise goal pursuit (Dai, Milkman & Riis 2014) | LOW-MEDIUM (not couples) | **No study compares weekly, monthly, annual** |
| **A keepsake rather than a reward** | Expected tangible rewards undermined intrinsic motivation across 128 studies (Deci et al. 1999) — adjacent evidence | MEDIUM (adjacent) | Not couple-specific |
| **Built from original words, not recollection** | Recalled history is biased (Karney & Coombs 2000) | MEDIUM | – |

**Bottom line to tell the PM, and never to tell users otherwise:** every piece has partial support; the **assembled, self-guided, monthly, asynchronous format is untested**, and no study examines an asynchronous simultaneous-reveal couple app. The review is a **reasoned synthesis** and a **hypothesis to test** (§34), not an evidence-based protocol. The copy says: *"Araştırmaya dayalı bir fikir; klinik bir ölçek ya da terapi değil."*

### 21.3 Name

Working name **"Bu Ay Biz"** (parallel to the existing "Bu hafta biz", §2) for the ritual and **"Kartpostal"** for the keepsake (§24).

Turkish naming checks [I — to be tested with native speakers]:
- **"Ay sonu"** collides with *ay sonunu getirmek* (making ends meet); it would import money stress. **Do not use.**
- **"Aybaşı"** is also a euphemism for menstruation. **Do not use.**
- **"Aylık"** evokes the *aylık dönüm* (monthly anniversary). The *vocabulary* is established and commercially used, but **how widely young couples mark it is unverified** (§6.7: one community entry and gift-site pages, Tier 4); "Bu Ay Biz" therefore offers that day only as an **optional anchor the couple can choose**, to be tested with the cohort.
- Alternatives to test: "Ayın Konuşması", "Ay Notu", "Bu Ay Nasıldık?" (past tense = reflection).

### 21.4 Design principles (non-negotiable)

1. **Private first.** Everyone answers alone before anything is shared.
2. **Independent reveal.** Nobody sees the other's answers until both have completed (the sealed-reveal pattern already exists).
3. **Two vantage points, not a verdict.** The reveal says *"Bu ayı biraz farklı yaşamış olabilirsiniz"* and shows both positions side by side; there is **no "mismatch", "gap", "disagreement score", red/green or "area of concern"**. **Agreement is not compatibility** (couple similarity explained < 0.5% of satisfaction variance; Dyrenforth et al. 2010).
4. **No score, no grade, no mean, no summed "health".** A heart is *one person's appraisal of one named construct this month*, comparable only to their own earlier answer; change in relationship quality is largely unpredictable from self-report (Joel et al. 2020).
5. **Out of the app.** The primary invitation is to talk to each other; the app gets out of the way.
6. **Nothing is mandatory; a skip is invisible.** An unanswered item simply does not appear; the app never says that a partner skipped something.
7. **Sensitive topics need both partners' opt-in** (money/family; the intimacy layer reuses the existing mutual consent).
8. **Honest authority.** Every item can answer "Neden bunu soruyoruz?" with a truthfully tiered one-liner; the review states it is not clinical.
9. **Invitation, never instruction.** Every sentence the app speaks in this flow is an invitation (*"… ister misiniz?"*, *"isterseniz"*, *"bir an bulabilirsiniz"*): no commands, no rules, no timers, no instructions about phones (owner decision, 26 Oct 2026).
10. **Scarce and calm.** One review per month; ≤ 2 content-free pushes per window inside the existing budget; **no timers, no "partner is waiting" pings** during reflection.
11. **Memory, not achievement.** The output is a keepsake of *their words*.
12. **Fixed structure.** Item order and block positions are identical every month and for every couple (no per-user reordering or experiments) so their own trend stays interpretable.

### 21.5 Cadence and timing

| Option | Pro | Con | Verdict |
|---|---|---|---|
| **Last five days of the calendar month (+ two days' grace)** — *the product manager's frame* | Shared and simple; works without a start date; fits the natural sentence *"Ekim ayınızı değerlendirin"*; a calendar landmark of the "fresh start" kind (Dai, Milkman & Riis 2014 ✔, not tested on couples) | Overlaps pay-day and money stress ("ay sonu" connotes *making ends meet*, §6.7); impersonal | **Default.** The couple can postpone within the window or move the anchor |
| **Monthly anniversary day (`aylık dönüm`) ±3 days** | Familiar vocabulary (prevalence unverified, §6.7); uses the start date already stored; a *personal* landmark (personal landmarks work too: Peetz & Wilson 2013 ✔) | Needs a start date; married couples may not mark it; unknown how many keep the custom | **Optional anchor** ("Aylık dönümümüzde olsun"), one tap in settings; **test acceptance in the cohort** |
| Rolling 30 days from the last review | Even spacing | No shared anchor | Fallback for couples who miss a window |

Window: **opens on the first of the last five days (day 0) and stays open through day 7** (that is, two days into the next month); closes quietly (no "you missed it"; no carry-over guilt). A **"Bu ay yoğunduk"** light version (3 items, no conversation step) is always offered. *Monthly is a defensible but unproven cadence*: annual and twice-yearly check-ups are the tested analogues.

### 21.6 Who it is for (stage and context variants)

- **First 8 weeks:** "Tanışma ayı" — warmer, no repair or family items; "what I'm enjoying learning about you".
- **Established dating / engaged / married:** full pool; **family, money and load** items (high Turkish salience, §6) only with both opt-ins.
- **Long distance:** the invitation to talk becomes an invitation to a call (cameras optional, perhaps on a walk); items on contact rhythm and felt presence (§22).
- **Intimacy layer** (both opted in): one optional closeness item; otherwise it never appears.

### 21.7 What it is not

Not a relationship health score. Not a compatibility test. Not therapy. Not a report card on the partner. Not a surveillance of the partner (nothing about the partner's behaviour is inferred). Not a gate on any other feature. Not a streak.

## 22. Monthly Review question bank — summary

Full pool, schema, scoring and the worked fifth-month example are in **`docs/release-1.1/ATCHA_1.1_QUESTION_BANK.md`**. Summary:

- **Constructs covered (14):** felt understanding/responsiveness; appreciation; shared time and novelty; everyday support and stress; conflict and repair; affection and closeness (optional); autonomy and togetherness; load and fairness; family, money and work pressures; digital presence; meaning and shared plans; play; open reflection and closure; stage/context (new, long-distance, engaged/married). *(The first draft's 15th construct, private safety, was removed by owner decision, 26 Oct 2026.)*
- **Candidates:** 112 authored in natural Turkish (117 in the first draft; the five private-safety items were removed after owner review, 26 Oct 2026); **curated canonical pool: 37**.
- **Per item:** wording, type, construct, time horizon, depth, valence, stage fit, long-distance fit, evidence strength, why useful, follow-up, rotation cadence, and 0–100 scores (scientific relevance, conversation potential, insight value, Turkish Gen Z naturalness, emotional safety, repeatability, novelty, overall).
- **Serving rule:** 3 fixed anchors → appreciation → best moment → outside stress → 1 rotating → 1 word (8 items, ≈ 6 min); then wish + offer after the conversation. ~30% new items each month; a trend on three stable anchors that **never becomes a score** and is shown **only on request**.
- **Not in the pool, PM decision:** a **private optional global heart** ("genel olarak ilişkimizde ne kadar mutluydum?"), visible only to its author and never summed. It would let a person see their own trend privately; it also moves one step toward a score, so it is **left out by default**.

### 24.5 Which form? Badge, stamp, card, magazine spread, polaroid, seal, medallion

| Form | Meaning in two years | Fits Atcha's identity | Anti-game | Asset burden | Verdict |
|---|:-:|:-:|:-:|:-:|---|
| **Conventional badge / trophy** | low (reads as a game) | no | no | low | **Reject** |
| **Medallion** | medium | partly (the topic medallions already exist) | partly (still an "achievement" shape) | medium | only as the **corner stamp** |
| **Seal / stamp** | medium | yes (editorial) | yes if it carries a month, not a number | low | **Use as the card's corner mark** |
| **Polaroid** | high | partly (photos are Geçmiş's job; invites mixing the two) | yes | medium | **Reserve** for an *optional* photo on the back |
| **Card (postcard)** | **high** — it is a letter to ourselves | **yes** (paper, serif, clay) | **yes** | medium (typographic v0 costs none) | **Recommended** |
| **Mini magazine spread** | high | yes (editorial intimacy) | yes | high | **Use for the Year Book**, not monthly |

**Badge aesthetics, if a mark is shown.** An **editorial stamp in ink** (the month in serif, no numerals of achievement), a single colour from `AtchaHue`, **no metallic, no gold, no rarity tiers, no animation beyond the card turning**, and **never a "new!" dot**. The mark identifies *when*, never *how well*.

## 23. Monthly Review — UX flow

**Entry.** After the day's three items are done, the "Bugünün sohbeti" closure card (the best screen in the app, §10) gains a quiet second line *when a window is open*: **"Bu Ay Biz hazır — 6 dakika, ayrı ayrı."** It never replaces the daily ritual and never appears while the daily is unfinished. A one-screen explainer (first time only) states the contract: *private → both done → reveal → an invitation to talk → keepsake*, and offers the **topic menu** (money/family and intimacy are off until *both* turn them on).

### 23.1 The five-day experience

| Day | What happens | In-app time | Push (inside the existing budget) |
|---|---|---|---|
| **D0** (the first of the last five days, or the couple's chosen anniversary anchor) | Entry line after the daily; **private reflection** (§23.2) | ~6 min | none |
| **D0–D1** | Waiting state: "Hilal ayrı ayrı dolduruyor"; optional ★ on any item; **no display of who finished first** | 0 | at most **one** neutral notice to the second person ("Bu Ay Biz'de sıra sende") |
| **D1–D2** | **Independent reveal** the moment both are done (§23.3) | ~4 min | reveal-ready (existing kind) |
| **D2–D4** | **Choose one topic**, pick a time if they like (reusing the existing, currently hidden "tonight" server mechanism, §2), then an open invitation to talk (§23.5) | 1 min in, 0 during | none |
| **D3–D5** | Each partner taps **Yaptık** *privately*; wish + offer + optional line; **Kartpostal** created when both have tapped | ~2 min | none |
| D7 | Window closes silently | 0 | none |

### 23.2 Private reflection (≈ 6 minutes, 8 items, fixed order)

1. **Three anchor hearts**, always the same, in this order: felt understanding → quality of shared time → felt supported when stressed. *(Hearts come before any recall prompt so they are not coloured by freshly primed memories; a reasoned choice, evidence weak.)*
2. **One appreciation** (open): something specific they noticed and never said.
3. **One best moment / good news** (open).
4. **One outside-stress item** (open or choice): *asked before relationship topics*.
5. **One rotating item** (heart or choice) from a construct not used in the previous two months, or a context variant.
6. **One word.**

Rating semantics (all five-point; the hearts art stays but every point has **words, with numerals hidden**):

- *Experience items* use **frequency of felt experience this month**: **Hiç · Nadiren · Ara sıra · Sık sık · Hemen hep**; first-person feelings, **never** judgements of the partner. (Numeric endpoints change how people answer — Schwarz et al. 1991; acquiescence and extremity vary by culture and language — Harzing 2006 — so levels are **never compared across people, languages or countries**; only a person's own trend is defensible.)
- A rating is *a place to stand*, not a measure. The reveal never subtracts, averages, ranks or colours.
- Every item has **Atla** and **Bunu paylaşma** (answer but do not reveal). Neither shows the partner anything.

### 23.3 Reveal (the emotional peak)

Reuses the reveal ceremony (two circles, candle bloom, staged 1 s). **Fixed, warm-first order:** **word** → **appreciation** → **best moment** → **hearts as two vantage points** → **outside stress** (only what both chose to share) → **★ topics**.

- Heading: **"Bu ayı biraz farklı yaşamış olabilirsiniz."** (a stance, shown whether or not they differ).
- Hearts: two markers on a shared line, no numbers. ≥ 2 steps apart → a thin dotted bridge and **"Burada farklı yerlerde duruyorsunuz"** with an optional symmetric chip **"Senin tarafında nasıldı?"**; close → **"Burada yakın duruyorsunuz."** Neither is good or bad. A small line: *"Aynı ayı iki bakıştan gördünüz."*
- Open answers side by side as papers (the existing answer-paper component), same visual weight.
- Differences are **never** presented as accuracy of mind-reading; **perspective-getting (asking) beats perspective-taking (guessing)** (Eyal et al. 2018) — which is exactly what the conversation does.

### 23.4 Choose the conversation

The app proposes **two topics** by a *visible* rule (the widest distance where both shared, and a ★), the couple taps one or **"Başka bir şey"**; the partner who chooses second can switch. *"Seçim sizin."* — the choice is theirs; no recommendation from inference.

### 23.5 The conversation card (an invitation to talk)

One screen, large type, calm art; a conversation that usually takes **15–20 minutes** (a planning estimate, never shown as a countdown). It is structured on speaker–listener / reflective listening (structured couple education; Markman et al.), an appreciation-first warm-up, a specific *owned* statement, and an **if–then plan** — and **every line is an invitation, never a command**: no rules, no timers, no instruction about phones (owner decision, 26 Oct 2026). The screen opens with an open invitation (*"Hazır olduğunuzda, bu ay üzerine biraz konuşmak ister misiniz?"*) and offers three things they *may* do:

1. **Takdir** — *"İsterseniz önce birbirinize 'Bu ay sende en çok … beğendim' diyebilirsiniz."*
2. **Taşıdığım** — *"Sırayla 'Bu ay … taşıdım; ihtiyacım …' diye paylaşmak ister misiniz? Dinleyen, çözmeye çalışmadan 'Şunu duydum: … Doğru mu?' diyebilir."*
3. **Tek bir dilek, if–then** — *"Bir dilek bırakmak ister misiniz? 'Eğer … olursa, … yaparız.'"* (implementation intentions)

*Erratum (owner review, 26 Oct 2026): the first draft's line "Telefonları ters çevirin." and its fourth step (a 20-minute pause pattern for when things get tense) were deleted; the step durations ("1 dk each", "2 dk each") were dropped with them.*

Copy rules: *"Çözmek zorunda değilsiniz. Sadece birbirinizi duyun."* **Soften the tone, not the directness** — direct strategies predicted change at 12 months where indirect ones did not (Overall et al. 2009); a hard topic is opened with a *specific, owned* statement ("Bu ay … yaşadım; ihtiyacım …"), never with "we need to talk". The review never opens with a hard topic and **never ends on an unresolved difficulty** (the card ends on a wish, then a keepsake). The screen shows one button, **Yaptık** — always available, *"Ne kadar sürdüyse."* — no timer, no verification, no minimum.

### 23.6 After the conversation

- Each partner taps **Yaptık privately**; **neither sees whether the other has**. (No "who finished first", no nag.)
- **One wish and one offer each** (`opn_12`, `opn_13`): the small things they said aloud, as an if–then, written down so they are not lost.
- **An optional one line each** — private by default, with a per-line toggle **"Kartpostala eklensin."**
- When **both** have tapped, the **Kartpostal** appears (§24).
- The **wishes feed Küçük jest** (§32) *only as wishes the partner was told aloud*, with three small ways to honour it. Nothing is inferred.

### 23.7 Edge cases

| Case | Behaviour |
|---|---|
| Partner never finishes | Window closes at D7; your answers are kept (never revealed); next month starts clean |
| One partner skips many items | The reveal shows only what both answered; no "X skipped" text |
| A partner would rather not open a topic | Money/family and intimacy items never appear unless **both** opted in; neither sees who did not |
| Long distance | Invitation variant: a call, cameras optional |
| Different time zones | Window evaluated by the couple's existing Istanbul-day rule |
| iOS without remote push | In-app inbox + the existing local reminder at the couple's usual hour |
| Presence feature off | No change; reveal works asynchronously |
| Very low hearts across the board (self) | Nothing different happens: no private line, no card, no event; the reveal works as usual (a system never reads ratings, §34.2) |

*Owner review (26 Oct 2026): the "private note answered Evet" row and the resource line after low hearts were removed with A4; the app does not detect, route or react to a person's answers.*

### 23.8 Discoverability: hero, banner, dismissal, deadline and urgency

**The rule:** the monthly review is *offered*, never *chased*. Nothing appears before the window; during it the surface follows how the couple actually behaves.

| Question | Decision | Why |
|---|---|---|
| **Before the window** | Nothing — no teaser, no "X days to go" | a countdown is urgency by another name (§26.3 test 4) |
| **Bugün** | one quiet closure line *after* the daily is done: "Bu Ay Biz hazır — 6 dakika, ayrı ayrı." | does not compete with the day's ritual; reuses the existing `InboxRow` grammar |
| **Keşfet: hero or banner?** | **Hero** (a full card at the top, replacing "Sıradaki adım" for the window) for couples with both members active in the last 14 days; **a one-line banner** for everyone else and after a dismissal | the review *is* the next step for an active couple; a banner respects couples who are away or only one-sided |
| **Dismissal** | "Şimdi değil" hides it for the day; **"Bu ay olmasın"** hides it for the month, **leaves no trace and does not tell the partner**, and one neutral inbox row remains | autonomy with no penalty (§26.3 test 1) |
| **Progress** | a step counter *inside* the flow only ("Soru 3 / 8"); **no** cross-day progress ring, no "X of 2 done" for the couple | no hidden score, no who-finished-first |
| **Deadline** | stated once, as a **fact in the explainer** ("2 Aralık'a kadar açık"); never as a countdown or a badge | information, not pressure |
| **Urgency copy** | forbidden: "kaçırma", "son 2 gün", "partnerin bekliyor" | fails the no-guilt test |
| **Notifications** | **≤ 2 per window**, both neutral and content-free: one when the window opens (at the couple's usual hour) and one "sıra sende" to the second partner; **none** about a missed review | trust over volume (§29.2) |
| **Missed month** | the window closes silently; Biz shows no hole; next month starts clean | forgiveness (§27.4) |

**What we lose.** A countdown and a red badge would probably raise completion; we choose not to, and the cohort (§34.5) will tell us whether quiet discoverability is enough. **Confidence: MEDIUM** (the pattern follows the ethics rules; the completion effect is unknown).

## 24. Monthly artifact (the "Kartpostal")

**Why not a badge.** A badge says *you achieved something*; it invites chasing, comparison and loss, and contingent rewards can erode the motivation they are meant to build (Deci et al. 1999, adjacent evidence). What a couple wants in two years is *to remember how it was*. The artifact is therefore **a postcard from us to us**, made only of **their words**, built from **what they actually wrote at the time** (not later recollection, which is biased; Karney & Coombs 2000), with **seasonal, authored** art, never graded.

### 24.1 What is on it

| Side | Content | Source and consent |
|---|---|---|
| **Front** | A Hilo & Selo vignette for the month (hand-made wood-and-yarn style, §0; season/theme-driven, **not** outcome-driven), month name in serif | authored art; chosen by calendar month and the topic's theme |
| **Back, top** | *"Kasım · 5. ay"* (if a start date exists) and date range | system |
| **Back, middle** | The **two single words** ("Yoğun" · "Tatlı") in two hands | each person's word, shown only if they ticked *Kartpostala eklensin* |
| **Back, bottom** | *"Konuştuğunuz: Ortak sorumluluklar"* and **the small promise** *"Pazar akşamı 10 dakikalık hafta planı"* | the chosen topic; each partner's own wish they chose to include |
| **Corner stamp** | A quiet seal with the month (no numbers) | decorative |

There is **no score, no count of answers, no streak, no rarity, no comparison**. If one partner declines to include a line, the card simply omits it.

### 24.2 Where it lives

- **Biz** gains a **"Kartpostallarımız"** shelf: the cards stacked as a loose deck, newest on top; tap to fan. **There are no empty slots**: a month with no review leaves *no hole*.
- **Geçmiş** keeps its camera roll; the postcard is *linked* from the month header (a cross-link, not a merge; the 1.0.9 decision).
- **Bizim yılımız** (20 Dec–15 Jan, exists) becomes the **year of cards** + a letter assembled from their own words; Atcha+ can export or print it (§35).
- **Share:** an optional image *with only consented lines* and the Atcha mark.

### 24.3 What would make it feel like relationship history

A fixed physical metaphor (a card), the couple's *own words*, **seasonal art that changes**, a real date, and the fact that it **accumulates silently**. What would ruin it: points, levels, "Perfect month!", confetti, an animation that rewards speed, any card that implies a judgement about the relationship.

### 24.4 Art and asset implications (flagged, not built)

12 month vignettes × 2 themes (≈ 24 assets) + a few stamp variants. Because the art pipeline depends on a browser-chat generator and hand keying (§14), **ship a typographic v0 first** (beautiful without art; concepts K1–K3 in `concepts/ATCHA_1.1_CONCEPT_BOARD.html` specify it — they are **not** in Figma, §41) and **commission 3 vignettes as a pilot** before committing to twelve.

## 25. Broader reward system

> **CONCEPT — NOT IMPLEMENTED.** A proposal for how Atcha may recognise a couple without turning care into a game.

### 25.1 The distinction that decides everything

**Informational recognition** tells you something true about what you did together ("14 gün birlikte cevapladınız", a postcard of your own words). **Contingent reward** pays you for a behaviour (points, badges, levels, currency, rarity). The self-determination literature finds that *expected, tangible, contingent* rewards can undermine the intrinsic motivation they are meant to build (Deci, Koestner & Ryan 1999, 128 studies — **adjacent evidence, not couple-specific**), while informational feedback that supports competence does not. For a couple, the "behaviour" being rewarded is *caring for each other*; paying for it risks teaching both partners that the act is for the reward. **Atcha therefore recognises; it does not reward.**

### 25.2 What the system contains

| Mechanism | Status | Verdict | Form |
|---|---|---|---|
| **Kartpostal** (monthly keepsake) | proposed (A2) | **Core** | their own words and a promise; no count, no rarity |
| **Kartpostallarımız / Bizim yılımız** (accumulating archive) | proposed + exists | **Core** | no empty slots; free to keep |
| **Milestones as dates** ("100. gün", "1 yıl önce bugün", anniversaries) | exists | Keep | text rows in Geçmiş; *derived, none asked* |
| **Bond stars per topic** | exists (b40–41) | Keep, **relabel** | "explored together" coverage, not relationship maturity; no confetti when a star arrives |
| **Birlikte ritim** ("Bu hafta N gün birlikte cevapladınız") | exists | Keep | forgiving, counts togetherness not misses; no push |
| **"Ritminiz: N gün"** (calendar) and **"en uzun seriniz"** (year page) | exists | Keep **forgiving**, **reword** | no loss UI exists; avoid the word *seri* (streak) for a *record*; consider "en uzun ritminiz" |
| **The reveal ceremony** (candle bloom, staged 1 s) | exists | Keep | the emotional reward is the partner's answer, not a prize |
| **Küçük jest "Fark ettin mi?"** | proposed | Keep | a thank-you the giver may or may not trigger |
| **Share card** (consented lines only) | proposed (P2) | Optional | never a score; never private content |
| **Badges, XP, levels, trophies, leaderboards** | absent | **Do not add** | no code for them exists; keep it that way |
| **Virtual currency, pets, loot, rarity, "perfect month"** | absent | **Do not add** | §38 N5 |

### 25.3 Rules for any future recognition

1. It must be **true, specific and about *us*** (their words, their dates), not generic ("Level 3 Couple!").
2. It must **never compare** the two partners, or the couple with other couples.
3. It must **never be lost, expire, or be sold back**; absence leaves no hole.
4. It must **never appear as an interruption** that asks for attention to be monetised or shared.
5. It must be **free to keep and export**: a couple's history is never held hostage (the single most resented pattern in the category — Cozy Couples' 2026 paywall on old diary and photos; Between's photo losses).
6. It may be **delightful** (a settle, a bloom, a line in serif) but **not variable** — no random rewards, no slot-machine reveals.

### 25.4 A principled reward taxonomy (what deserves a memento)

Six kinds of *recognition* a couple might receive, and the healthy "achievements" the product manager's list suggests, mapped to a form. **A memento is a record; none is a prize.**

| Kind | What it recognises | Form | Memento? |
|---|---|---|---|
| **Participation** — *both showed up* | "ikiniz de cevapladınız" | the reveal itself; a joint count in text ("14 gün birlikte cevapladınız") | **No** — the reveal is the reward |
| **Curiosity** — *explored something new together* | a topic or game tried for the first time | the bond star (relabelled "explored together") | A star, no celebration |
| **Shared experience** — *did something together* | a date idea done; a Journey finished | a line in Geçmiş and one entry on the month's card | **Yes**, as a memory, not a badge |
| **Reflection** — *looked back and talked* | the monthly review completed by both | **the Kartpostal** | **Yes** — the core memento |
| **Appreciation** — *said thank-you* | an appreciation line the giver chose to share | a line on the card (consented) | **Yes**, their own words |
| **History** — *time and ritual* | milestones (100. gün, 1 yıl önce bugün), the forgiving rhythm | dates in Geçmiş; "Ritminiz: N gün" | Dates, not rewards |

**The healthy "achievements" in the brief, mapped:** *both participated* → the reveal; *completed the monthly reflection* → Kartpostal; *appreciated each other* → a line on the card; *tried something new* → a star and a Geçmiş line; *returned to a difficult conversation* → **no recognition at all** (a hard conversation must never be turned into points; the safe form is the quiet "Yaptık"); *created shared memories* → Geçmiş; *completed a journey* → a line on the card; *maintained a mutual ritual* → the forgiving rhythm line. **"75% of answers matched" is not an achievement** (agreement ≠ compatibility, §38 N1).

**Collection in Biz.** The deck is **our shared history, not a game inventory**: no empty slots, no rarity, no counts, no sorting by "best" (§24.2).

## 26. Ethical gamification

### 26.1 Position

**Atcha is *gameful* where play is the point (games, quizzes, the weekly duel) and *non-gamified* where care is the point (reveal, conversation, monthly ritual, keepsake).** The two are kept apart: no game mechanic crosses into the ritual, and no ritual outcome becomes a game score.

### 26.2 The evidence that shapes it

| Mechanism | Evidence | Consequence |
|---|---|---|
| **Gamification in general** | Effects are **small, front-loaded and decay**: g = .25 on behaviour (Sailer & Homner 2020 ✔), g = .42 on physical activity falling to .15 about 14 weeks after the intervention ended (Mazeas et al. 2022 ✔), **no added benefit of gamification elements for depression apps** (Six et al. 2021 ✔), an effect that dips after about four weeks (Rodrigues et al. 2022 ✔). **No trial of a gamified couples app was found** | Do not rely on game loops for retention; transfer to couples is **LOW** confidence |
| **Streaks can raise usage** | Highlighting a student's streak raised platform use in a 60,000-pupil RCT (Aulagnon et al. 2025 ✔); the tested message *celebrated* consecutive effort, it did not threaten loss | The honest counter-evidence: streaks work on usage. Atcha declines them because the relationship cost is plausible (next row) and usage is not its goal |
| **Streaks and their breaks** | In seven studies, highlighting **intact** logged streaks increased later engagement relative to highlighting **broken** ones; the effect was larger when people blamed themselves for the break and smaller when a break could be "repaired" (Silverman & Barasch, *Journal of Consumer Research* 49(6):1095–1117, 2023 ✔, abstract read) | A streak both motivates and punishes. The lesson is *not* "sell repair"; it is **do not create a counter that can break**. Atcha's rhythm counts togetherness and cannot be lost |
| **Partner-visible streaks** | Read as commitment signals and "cause more problems" for some couples (27 days vs 2; Aicken et al. 2025 interviews) | **No per-partner counters, ever** |
| **Notifications** | Batching to three a day improved well-being, while **no** notifications raised anxiety (Fitz et al. 2019 ✔); a higher push frequency raised uninstalls in a 17,500-user experiment (Wohllebe et al. 2021 ✔); event-anchored cues build automaticity while time-based reminders support repetition but hinder habit formation (Stawarz et al. 2015 ✔) | Few, batched, couple-set, neutral text; one reminder at the couple's learned hour |
| **Contingent rewards** | Undermine intrinsic motivation (Deci et al. 1999, adjacent) | Recognition, not reward |
| **Habit formation** | Automaticity took **18–254 days**; **missing one day did not materially affect it** (Lally et al. 2010 ✔; online 2009) | Forgive gaps; design for the long run |
| **App engagement decay** | Median 30-day retention 3.3% across 93 mental-health apps (Baumel et al. 2019); pooled dropout 43% in app-based interventions for chronic disease (Meyerowitz-Katz et al. 2020 ✔) | Do not promise retention; measure honestly |
| **Comparative scoring on sensitive topics** | Reviews describe quarrels over 4/5 vs 5/5, winner-loser games, rate-your-partner items without follow-up | **No winners, no scores on people** |
| **Digital couple programmes** | Pooled g = 0.42 over six poolable RCTs, I² = 65.75%, most at "some concerns" or high risk of bias (Kernová et al. 2025 ✔); the strongest are **time-limited, goal-directed arcs** (OurRelationship d = 0.69; Doss et al. 2016 ✔); an automated coach did about as well as a human one (d = 0.40 vs 0.46; Le et al. 2023 ✔) | Structure beats a content library plus streaks: the monthly arc, not another counter |
| **Nudges** | Modest, uncertain, sometimes backfire; dark patterns are prevalent in commercial interfaces | Pull not push; couple-set cadence; no asymmetric nudges |

### 26.3 The ethics test (apply to every proposed mechanic)

A feature that **fails any one** of these does not ship.

1. **Autonomy:** can the person decline, skip or pause with no penalty and no trace?
2. **Honesty:** would we be comfortable explaining the mechanic to the couple's face, in plain Turkish?
3. **No loss:** is there any state in which something the couple has is lost, reset, hidden or sold back?
4. **No guilt:** does any copy count what was missed, name who has not done something, or use urgency or scarcity?
5. **No comparison:** between partners, between couples, between months ("best month")?
6. **No variability:** are rewards unpredictable (a slot-machine pattern)?
7. **Fair money:** is any safety, conversation or history gated?
8. **Symmetry:** do both partners see the same thing?
9. **Reversibility:** can it be switched off without data loss?
10. **Evidence:** is there any evidence it helps *couples* (not only engagement)? If not, it ships as an experiment with a measurement plan.

### 26.4 Applied to Atcha today and to 1.1

| Mechanic | Passes? | Note |
|---|---|---|
| Sealed reveal | ✔ | the best mechanic in the product |
| Dürt (nudge) | ✔ with caps | 6 h cooldown, 2 a day, neutral copy; keep |
| Birlikte ritim | ✔ | counts togetherness; no push |
| "Ritminiz: N gün" / "en uzun seriniz" | ✔ but wording | forgiving; reword *seri* |
| Bond stars | ✔ | relabel as coverage; no celebration animation |
| **Bu Ay Biz** | ✔ | private, skippable, no score, no "who finished first", ends in a keepsake |
| **Kartpostal** | ✔ | no count, no rarity, no loss, free to keep |
| Streak with repair | ✘ | rejected |
| Points, XP, levels | ✘ | rejected |
| Virtual pet | ✘ | rejected (virtual-pet guilt; Tomurcuk's wilting bud) |

## 27. Retention and habit model

### 27.1 What "retention" should mean for Atcha

**Reasons to return that do not rely on guilt, loss or scarcity.** Not "time in app", not "days in a row". The north star stays **meaningful mutual interaction** (W3C today; reciprocal post-reveal exchange as a candidate), with the monthly **M-Done** as the slow-scale signal (§34).

**The hierarchy.**

| Level | Measure | Notes |
|---|---|---|
| **North star** | **meaningful mutual couple interaction** — today **W3C** (a joint reveal on ≥ 3 separate days in 7); candidate: the *reciprocal post-reveal exchange* (L5, §34.9) | what the product is for |
| **Secondary** | **return frequency** (couple-active weeks; D7/D30) · **ritual adoption** (M-Done; the forgiving rhythm) · **conversation depth** (two-sided thread share; D3+ items answered) · **feature discovery** (share of couples using ≥ 3 areas) · **engaged minutes** | each is *descriptive* until validated |
| **Never a goal** | minutes in app, sessions per day, streak length, push open rate | **a 20-minute monthly conversation outranks 60 minutes of tapping**; longer sessions count only when they carry value |

### 27.2 Five honest reasons to come back

| Layer | Reason | Mechanism | Evidence |
|---|---|---|---|
| **Moment** | *Curiosity about the partner's answer* | the sealed reveal | the Paired evaluation's interviews: curiosity pulled couples back and a "neutral" app made hard topics easier to raise (Aicken et al. 2025) |
| **Day** | *A small shared ritual at a chosen time* | the daily slot; one reminder at the couple's learned hour | usage: **64% of 270 answers on the nine active days 16–25 Oct fell between 18:00 and 22:59, peaking 19:00–19:59** [U, N = 1]; couples picked a regular time (interviews) |
| **Week** | *Togetherness made visible, gently* | Birlikte ritim; weekly game | forgiving habits (Lally et al. 2010 ✔) |
| **Month** | *Taking stock, and a conversation worth having* | **Bu Ay Biz** | structured check-ins are the best-supported brief couple intervention — at annual cadence; **monthly is untested** (§5). Temporal landmarks raise goal pursuit (Dai et al. 2014 ✔), but an *anticipated* landmark can lower continued effort unless people are reminded of what they already did (Koo, Dai & Song 2019 ✔) — hence the **lookback of real shared moments** at the start of the review |
| **Year** | *The story of us* | Kartpostal deck, Bizim yılımız, time capsule | recalled history is biased; stored originals are the honest source (Karney & Coombs 2000) |

### 27.3 Cues and friction

- **One reminder**, at the couple's learned answering hour, inside the existing budget (≤ 3 medium/low pushes per couple-day); **no reminder about a missed day**.
- **Quiet hours** (23:00–09:00 by default) for partner events — **a gap today** (§2).
- **iOS** relies on local reminders and the in-app inbox; **Android** has remote push and three widgets.
- **Solo first:** value before the partner joins (exists).
- **Friction removed:** the monthly review needs no setup after the first explainer; the entry is one line after the daily.

### 27.4 Forgiveness (design for gaps)

A missed day, a missed week and a missed month **leave no trace**: the rhythm counts togetherness, the monthly window closes silently, the postcard deck has no empty slots, and a returning couple sees *what they have*, not *what they missed*. **A returning couple after a long gap is welcomed, not caught up** — a single warm line, no backlog.

### 27.5 What will be measured, and what will not be optimised

Measured: W3C; M-Eligible → M-Done; card return; notification opt-outs; unpairs; "bize uygun değil". **Not optimised:** minutes in app; sessions per day; streak length; push open rate as a goal; time-to-first-screen-after-push. A metric that can be improved by making a couple feel worse is a guardrail, not a goal.

### 27.6 What the 20-day usage shows, and cannot show [U]

One couple, builder-confounded: a two-minute **evening** ritual; the daily question is the item that becomes conversation (3/3 two-sided) and is skipped most; initiation is lopsided (≈ 75% of first answers by one partner); the same couple kept a **24-day Paired streak** over the same weeks. **Conclusion for design:** do not try to out-habit Paired with *more activities*; **offer a different kind of moment** — the monthly conversation — that an activity counter cannot.

### 27.7 The return loop, and where it leaks (against the one couple's usage)

The loop to design for: **partner action → curiosity → open → short action → mutual reveal → conversation → emotional value → memory/learning → more relevant future content → return.** Read against the usage in §17.7 [U, N = 1]:

| Stage | What exists today | Evidence of a leak | 1.1 response |
|---|---|---|---|
| Partner action → curiosity | partner-answered and reveal-ready pushes, bundled and budgeted | the budget is working (§17.6); *opens are unmeasured* | keep; measure opens (§34.8) |
| Open → short action | daily question, quiz, game: 2–5 minutes | **the question is skipped most (7 of 10 days) although it is the only item that becomes talk** | **I5: question first** |
| Mutual reveal | sealed, staged, with haptics | latency median ≈ 25 min; 29% > 6 h — *not* the bottleneck | keep; never add "seen" signals |
| Conversation | thread with static chips; `followup_type` stored but never rendered | chips are generic; ≈ 60% two-sided | **render response scaffolding (§18.5)** |
| Emotional value | — | **unmeasured**; no post-conversation signal | the monthly "Yaptık" + optional line (A1) |
| Memory / learning | Geçmiş photos; capsule and year **unused**; answers are not resurfaced | **the loop is open here**: nothing returns the conversation to the couple later | **Kartpostal and Bizim yılımız (A2)** |
| More relevant content | bond-driven "Sıradaki adım" | cannot explain itself; no `question_id` in events | **I2: explainable next step; I1: re-tag** |
| Return | W3C; one evening reminder | initiation lopsided (≈ 75/25) | no guilt nudge; the monthly gives a *shared* reason to return |

**The single biggest leak is the middle of the loop's end**: a good conversation happens and then *nothing remembers it*. That is the product opportunity the monthly review and its keepsake address.

## 28. Temporal product model

> **CONCEPT — NOT IMPLEMENTED.** A proposed time architecture for 1.1+, using only mechanisms that exist or are proposed elsewhere in this document.

Atcha today has two time scales that work (the **moment**: reveal, reaction, presence; and the **day**: three items and a closure) and one that is half-built (the **week**: *Bu hafta biz*, the weekly game, Birlikte Ritim). It has **no month, no season and no accumulating year** except a December page and a time capsule that has zero uses. A couple's relationship lives at all of these scales, and the felt value of a relationship app in year two is mostly at the *slow* ones.

**The model: one job per time scale.**

| Scale | Job | Who the app is | Where it happens | Primary artifact | Emotional register |
|---|---|---|---|---|---|
| **Moment** | *Be with each other right now* | A quiet room | in-app, seconds | the reveal; a reaction; "şu an buradayız"; Günün hâli | surprise, tenderness |
| **Day** | *Stay in touch cheaply* | A prompt and a hand-off | in-app 2–5 min → **chat/real life** | "Bugünün sohbeti" closure | light, curious, playful |
| **Week** | *Play and have time together* | A shared game and a gentle rhythm | in-app + a plan | weekly game; Birlikte Ritim line | fun, togetherness |
| **Month** | *Look back, hear each other, choose one small change* | A facilitator that then steps away | **mostly outside the app** (15–20 min conversation) | **Kartpostal** | reflective, honest, kind |
| **Quarter** | *See what changed* | A mirror held by the couple's own words | in-app, 3 min | "Then vs now" inside the month | gently surprising |
| **Year** | *Tell the story of us* | An editor of what they already made | in-app + optional print | **Bizim yılımız** (12 cards + a letter) | warm, proud |
| **Occasion** | *Mark what matters* | A reminder with a suggestion | in-app → real life | anniversary week, birthdays, bayram, long-distance reunions | ceremonial |
| **Transition** | *Navigate a change* | A topic pack and a conversation guide | in-app + life | existing packs: Söz/Nişan/Düğün, Birlikte Yaşam, Kayın/Aileler | practical, tender |

### 28.1 Why this is the right shape [I, with evidence anchors]

- **Different time scales do different psychological work.** Daily micro-interactions maintain *felt responsiveness* (diary evidence behind the responsiveness literature, e.g., Laurenceau 1998 [S]); weekly shared novelty maintains *self-expansion* (Aron et al. 2000 [S]); monthly structured reflection is the shape of the programmes with the strongest digital-intervention evidence — staged, guided, with a defined conversation (Doss et al. 2016; Kernová et al. 2025 [S], §5).
- **Retention at slow scales is a different retention**: it is *meaning*, not *habit*. Habit needs low friction and cues; meaning needs memory and a sense of progress in a story. The month and year layers are where Atcha can offer something Paired's *activity counter* structurally cannot.
- **Out-of-app by design at the month scale** answers the Duolingo-style critique that engagement metrics reward screen time: *the success event is two people talking.*

### 28.2 Rules of the time model

1. **One cadence, one mechanism.** Do not stack a streak, a badge and a review on the same scale.
2. **Never convert a slow scale into a daily obligation.** The monthly review is *not* a daily task; no countdown, no "X days left" copy.
3. **Skipping a scale costs nothing.** No hole, no loss, no guilt copy, anywhere.
4. **The notification budget is shared across scales** (existing: ≤ 3 medium/low pushes a day; quiet hours; at most one mood push). The monthly adds **≤ 2 pushes per window**, both neutral and content-free.
5. **iOS without remote push** is the design constraint for every slow ritual: in-app inbox, app-icon badge, and the existing local reminder at the couple's usual hour (§2).
6. **Each scale has an honest end.** The day ends with "Yarın sizi yeni bir soru bekliyor"; the month ends with a card; the year ends with a letter. *Peak–end* rule: the end is designed, not accidental.


### 28.3 The long-term moat: what is hard to replace after 1 month, 6 months, 2 years

[I; MEDIUM] Ranked by **how well each asset defends the product at the two-year horizon**, and by whether the switching cost is **positive** (value the couple would lose) or **hostage-taking** (a lock we may not build, §25.3 rule 5).

| Rank | Asset | 1 month | 6 months | 2 years | Kind of switching cost |
|---:|---|:-:|:-:|:-:|---|
| 1 | **The Kartpostal deck and the year book** (24 cards + a letter in their own words) | – | medium | **very high** | positive, emotional; free and exportable |
| 2 | **The conversation archive** (answers and threads, sealed history) | low | medium | high | positive — *if* it can be exported and read back as a story |
| 3 | **Trust and privacy reputation** (sealed reveal, no ads) | medium | high | high | non-transferable; earned slowly |
| 4 | **Shared memories and photos** (Geçmiş, time capsule) | low | medium | high | positive only with **free export**; otherwise hostage-taking |
| 5 | **Ritual** (a daily evening slot, the monthly conversation) | medium | medium | medium (decays) | habit; fragile |
| 6 | **Personalised sequencing from explicit choices** | low | medium | medium | modest |
| 7 | **Recommendation intelligence** | none | low | low–medium (needs ≥ 1,000 couples, §30.6) | speculative |
| 8 | **Content volume** | high | low | low | copyable |

**Reading.** The durable moat is *what the couple has made* — **cards, archive, trust** — not what Atcha has written (content) or inferred (a recommender). Rank 1 is also the one that cannot exist in an activity-counting competitor. **A moat made of hostage-taking is not one we may build:** every asset above must stay free to keep and export.

## 29. Daily, weekly, monthly and occasional rhythm (operational view)

| Cadence | What exists (b41) | What 1.1 proposes | Time asked | Notification | Never |
|---|---|---|---|---|---|
| **Daily** | Question + quiz + game; closure; mood; presence; "Bu akşam konuşalım" | Reorder so the *question* leads when the couple has completed the lighter items on most days (usage: the question is skipped 7 of 10 days but is the only item that reliably becomes talk, [U]); keep closure as is | 2–5 min | ≤ 1 reminder at the couple's usual hour; partner-turn pushes bundled | A streak with loss; more items; more pushes |
| **Weekly** | *Bu hafta biz*; weekly game/duel; Birlikte Ritim | Move the existing monthly hearts check-in out of the week page (it has 0 completions) into the monthly ritual; keep the week page for *rhythm*, not scoring | 0–10 min | weekly report already exists (neutral) | Weekly "score" |
| **Monthly** | "Bu ay nasılız?" (0 uses) | **Bu Ay Biz** (§21–§24): private → reveal → talk → Yaptık → **Kartpostal** | ≈ 8 min in-app + 15–20 min offline | ≤ 2 content-free pushes per window | Number, grade, mean; guilt on a missed month |
| **Quarterly** | none | **Then vs now** inside months 3/6/9/12: one open item that looks back | +2 min | none | Any comparison of the *two partners* |
| **Yearly** | *Bizim yılımız* (20 Dec–15 Jan, 0 uses so far) | Year = the couple's 12 cards + a letter assembled from their own words; Plus can print/export | 5–10 min | one invitation | An "achievement" summary; ranking of months |
| **Occasional** | important dates; time capsule; anniversary week | the monthly window is the last five days of the month (*aylık dönüm* is an optional anchor the couple can choose); bayram and Ramazan prompts remain topic-level (not push); long-distance reunion prompt | – | existing anniversary pushes | Commercial pushes tied to occasions |

### 29.1 What "success" looks like at each cadence (measurable, ethical)

| Cadence | Primary signal | Guardrail |
|---|---|---|
| Daily | **W3C** (existing north star: couples with ≥ 3 days of a joint reveal in 7 days) | opt-outs of notifications; daily skips |
| Weekly | Share of couples with ≥ 1 *two-sided* conversation per week | pushes/user/day |
| Monthly | **M-Done**: share of eligible couples where **both tap "Yaptık"** within the window | "not for us" flags; unpairs |
| Quarterly | Completion of the look-back item | – |
| Yearly | Cards viewed after creation (return to the shelf) | – |

Hypothesis (not a finding): couples with a completed month are retained at higher D60 than comparable couples without one. It can only be **associational** at Atcha's scale, and must be reported that way (§34).

### 29.2 Notification policy (what deserves an interruption)

**Principle: optimise for trust, not opens.** Evidence: batching smartphone notifications to about three a day improved well-being while *no* notifications raised anxiety (Fitz et al. 2019 ✔); a higher push frequency raised uninstalls (Wohllebe et al. 2021 ✔); event-anchored cues build automaticity while time-based reminders support repetition but hinder habit formation (Stawarz et al. 2015 ✔); Apple's guidance is not to repeat notifications for the same thing and to keep sensitive content out of them [L]. The 1.0.9 push budget (≤ 3 medium/low pushes a couple-day, quiet hours, bundling) is **observably working** (§17.6) [A].

| Category | Interrupt? | Batch / limit | Control | Copy rule |
|---|---|---|---|---|
| **Partner revealed or answered** ("sıra sende", reveal ready) | **Yes** — the partner's act is the point of the app | bundled when several | per-kind switch | content-free, no latency, no "who first" |
| **Discussion message** | Yes when the other is not present | `skipped_present` / `skipped_stale` already suppress | per-kind switch | no message text on the lock screen |
| **Game turn / results** | Yes, once | bundled (`skipped_bundled`) | per-kind switch | neutral |
| **Gentle reminder** (the daily) | Only at **the couple's learned hour**, **once a day** | one | reminder hour in Settings | invitation, not loss |
| **Monthly review** | **≤ 2 per window** (opens; "sıra sende" to the second partner) | hard cap | per-kind switch | content-free; **never** about a missed window |
| **Anniversary / important dates** | Yes, rarely | by date | switch | warm, specific |
| **Weekly report** | No interruption — inbox | weekly | switch | neutral |
| **Mood** | At most one a day | — | switch | optional |

**Quiet hours** (23:00–09:00 by default) must apply to *partner events* as well — today there is **no server-side night gate** for them (§2), logged as a P0 hygiene check (§42). **Never:** "partner is waiting", counts of what was missed, scarcity, a streak at risk.

## 30. Recommendation algorithm research

> **CONCEPT — NOT IMPLEMENTED.** Architecture and evidence for a 1.1 recommender; the full specification is in `docs/release-1.1/ATCHA_1.1_RECOMMENDATION_SYSTEM.md`.

### 30.1 Verdict

**Build a transparent, rule-driven, content-metadata recommender with explicit preferences now. Do not build collaborative filtering, matrix factorisation, deep models, reinforcement learning, per-couple bandits or any text/LLM profiling.** The reasons are arithmetic, evidence and law, in that order:

- **Arithmetic [calc].** At ~1,000 active couples, ~2,000 items and ~5 offers per couple per week, each item is offered ≈ 2.5 times a week (≈ 30 times in 12 weeks). Telling a 50% mutual-answer rate from 60% needs ≈ 387 exposures per arm; 30% vs 35% needs ≈ 1,376. **Item-level learning is impossible**; family-level learning (≈ 40 families, ≈ 1,500 offers each in 12 weeks) becomes possible around **1,000 couples**, not 200. Atcha has **one couple**.
- **Evidence.** Tuned simple baselines match or beat newer neural recommenders (Ferrari Dacrema et al. 2019: of 18 recent neural methods only 7 were reproducible and 6 of those were beaten by simple heuristics; Rendle et al. 2019, 2020); baselines beat collaborative filtering for a new user's first ratings (Kluver & Konstan 2014); personalisation adds only small effects in health-behaviour apps (tailoring *r* = .074, Noar et al. 2007; *d* = .14, Lustria et al. 2013; not a significant moderator in a 2026 app meta-analysis). Transfer to couple prompts is an assumption; strength LOW–MEDIUM.
- **Law and ethics.** Inference of vulnerability, attachment, mental state or orientation is both feasible from behavioural traces (Kosinski et al. 2013) and the thing a regulator treats as special-category (WP29 WP251; §33). **Stated beats observed; first-party beats inferred; couple-scoped beats cross-couple; counts beat content.**

### 30.2 The recommender in one paragraph

A single stateless ranking function takes **(a)** a couple-state record (language(s), coarse stage bucket, long-distance flag, ≤ 6 chosen interests, a *pace* setting, each partner's consent tier per sensitive topic, bond stage per topic, hidden items, offered/answered/revealed history) and **(b)** the content catalogue (`construct`, `depth`, `risk`, `tone`, `cultural_tags`, `followup_type`, `concept_id` for near-duplicate clusters). It applies **hard eligibility rules**, scores the survivors with **visible weights**, builds a **slate of three** (comfort / standard / stretch), reserves **one exploration slot** with its probability logged, and emits **reason codes** that become the "Neden bu?" copy. Everything it reads is **explicitly stated by the couple or a first-party count**; nothing is inferred about a person.

*The full specification — the six options compared (rule-based, content-based, embeddings, collaborative filtering, bandits, hybrid), the item and couple feature representation, cold start for day 1 / week 1 / month 1 / an established couple, diversity, novelty and depth control, couple-level personalisation, privacy, explainability, the feedback loop and the evaluation metrics — is in `ATCHA_1.1_RECOMMENDATION_SYSTEM.md` (§2.1, §4.1, §5, §5.6, §6, §10.1).*

### 30.3 What exists today vs what changes

| Today (§2) | 1.1 |
|---|---|
| `preference_affinity`: a soft −0.35 tie-breaker (returns 0 every 3rd day of the year); no-repeat; starter sequence; season; flirty-slot alternation; bond `suggestBond` (hash-seeded, re-roll on "başka öner") | **Hard eligibility** (consent, risk, depth gate, language, no-repeat by `concept_id`), **transparent score**, **a slate of three** with a visible reason, **"Daha az göster"**, **"What Atcha uses"** panel |
| `depth`, `risk`, `target_effect`, `follow_up` stored, **not used** (apart from ≤ 1 R2 per round) | Used: depth gate by bond stage; response chips by `followup_type`; coverage by `construct` |
| No exposure log; `game_started` carries `game_type` + `pack_id` only | `slate_offered` / `prompt_selected` with algorithm version and probability; pack-class only for sensitive packs |
| 3 static conversation starters | Response chips from `followup_type` (§18.5) |
| Bond-stage names *Merak → Yakınlık → Güven → Güvenli üs → Derin bağ* | Re-label as **"explored together"** coverage, not relationship maturity (§19) |

### 30.4 Dyadic rules (what makes a couple recommender different)

1. **Eligibility uses the least-misery rule** (minimum comfort across partners); **ranking may use average preference** (group-recommendation literature: Masthoff; Jameson & Smyth).
2. **Information-leak rule.** The recommender never uses partner A's *unrevealed* answer content, or timing beyond "completed", to choose what B sees next.
3. **Opt-out asymmetry.** If one partner has not enabled a sensitive pack the other is never told who declined; copy: *"Bu şu an ikiniz için uygun değil."*
4. **Symmetry.** The reason shown to A and to B is identical and computed only from couple-level or mutually visible facts.
5. **No "partner inactive" nudges, no read receipts, no compliance dashboards** (abusers exploit ordinary tools; Freed et al. 2018; Woodlock 2017).

### 30.5 Explanations ("Neden bu?")

Allowed *because*-sources, in order: **(i)** the couple's explicit choices ("ikiniz Seyahat'i seçtiniz"); **(ii)** first-party actions they know are visible ("son iki soruyu birlikte cevapladınız"); **(iii)** generic editorial reasons ("yeni başlayanlar için yumuşak bir giriş"). **Never**: inferred states ("gergin görünüyorsunuz"), either partner's private signals (skip, hide, unrevealed answer), comparison with other couples, off-app data, anything about the partner's behaviour that could read as blame. Consumers accept information flows that are stated and in-context and reject inferred or out-of-context ones (Kim, Barasz & John 2018). **Do not A/B explanation wording for engagement** (that optimises persuasion, not transparency); test comprehension and perceived intrusiveness with cognitive interviews.

### 30.6 Staging (gates are judgement anchored on the arithmetic)

| Stage | Approach | Gate |
|---|---|---|
| **S0 (1.1)** | Eligibility + depth ladder + slate of 3 + cooldowns + explicit onboarding preferences + near-duplicate suppression + logging with propensities | none |
| S1 | Shrunken family-level popularity prior; embedding similarity for "more like this" and diversity | ≥ ~300 active couples, ≥ 4 weeks of events |
| S2 | Micro-randomised slate/pace variants; Thompson sampling over 20–40 families | ≥ ~1,000 couples, ≥ 8–12 weeks, a **validated** reward (reciprocal exchange + sampled "felt understood") |
| S3 | Contextual bandit on coarse self-declared context | ≥ ~10,000 couples |
| **Never** | CF/MF/deep/RL, lookalikes, text or LLM profiling, inferred traits | – |

## 31. Relationship intelligence ("memory continuity")

**The deferred idea.** *past answer → later insight → relevant suggestion → action → new shared memory*, "possibly the main long-term differentiator" (1.0.9 RESCORE §6.2).

**Verdict: yes to the memory, no to the intelligence.** The valuable half is *the couple's own words returned to them at a good moment*; the risky half is any system that *interprets* them. Atcha should therefore call this **"Hafıza"** and build only what needs no inference:

| Tier | What | Consent | Examples |
|---|---|---|---|
| **A — Counts and recency** | Rules over first-party counts | account terms | bond stars; "Geçen yıl bugün" (exists); coverage; "son 28 günde …" |
| **B — Resurfacing the couple's own words** | Show *their* revealed answers and cards again | **both opt in**; snooze and "never" controls; post-reveal material only; **nothing resurfaces after a pause, a status change or an unpair** | quarterly *Then vs now*; Kartpostal deck; year letter |
| **C — Interpretation** | Any label, score, insight or suggestion *inferred* from content | not offered | **Do not build** (§38 N1, N3) |

Why not C: Atcha has **no outcome evidence**, **no expert review**, and special-category exposure (§33); recalled history is **biased** (Karney & Coombs 2000), so stored originals are the honest source; **change in relationship quality is largely unpredictable from self-report** (Joel et al. 2020), so an "insight" about trajectory would be noise with authority. The earlier shelved BERT view scored a negated sentence 0.88 "similar" — the failure mode is real.

**Data note.** No versioning is needed for Tier B: answers are immutable after reveal (a design property of the sealed-reveal rules). `answers.note` and the monthly rows are new, couple-scoped, and deletable per partner.

## 32. Küçük jest

> **CONCEPT — NOT IMPLEMENTED.** The deferred idea ("a small act or thoughtful suggestion derived from the partner's own answers") is redefined here so that **nothing is derived**.

### 32.1 Principle

A *jest* must come from something **the partner said aloud and chose to put in the app**. Atcha never decides what a person "wants" from their free text.

### 32.2 Three explicit sources only

| Source | Example | Visible to the giver because |
|---|---|---|
| **A wish** written after the monthly conversation (`opn_12`) | *"Cumartesi sabahı birlikte kahve"* | the partner wrote it **and said it aloud** in the conversation |
| **A revealed preference** the couple both saw | *Zor zamanda en çok hangisi iyi gelir? → "Sadece dinlemesi"* (`sup_03`), *bana en iyi gelen yakınlık → "Elimi tutması"* (`aff_03`), *beni en çok ne sevindirdi → "Bir jest"* (`apr_07`) | revealed to both |
| **A card the person writes for themselves and chooses to share** (*"Beni sevgili hissettiren küçük şeyler"*) | up to five short lines | the author shared it |

### 32.3 The experience

1. **One card a month** (two for long-distance couples) appears for the *giver* after the monthly conversation, in Biz or under the closure card: *"Kerem'in bu ay istediği: 'Cumartesi sabahı birlikte kahve'. Küçük bir yol:"* — **[Cumartesi 09:30'a hatırlat] · [Bir not bırak] · [Birlikte planla]**.
2. The **requester sees nothing** until and unless the giver chooses to say so.
3. When the giver taps **Yaptım**, a second choice: **"Haber ver"** or **"Sessiz kalsın"**. *Support is often more effective when it is not announced* (invisible support; Bolger, Zuckerman & Kessler 2000 ✔; received support can backfire, Maisel & Gable 2009).
4. If the giver tells, the receiver gets a quiet *"Fark ettin mi?"* with **one tap to say thanks** — the *find–remind–bind* function of gratitude (Algoe 2012 ✔; Algoe, Gable & Maisel 2010 ✔).
5. A line for the giver: *"Küçük şeyler, beklediğinizden fazla anlam taşıyabilir."* — **recipients value small kindnesses more than givers expect** (Kumar & Epley 2023 ✔; experiments, not couples-in-an-app).

### 32.4 Guardrails

- **No counters, streaks, "gesture score", or comparison**; no reminder to the requester about a gesture not done; **a "not done" state is never displayed**.
- Intimate wishes require the intimacy layer (both opted in); the recipient can **decline silently** with *"Bu bana göre değil."*
- **Forced gratitude can misfire** when the partner is low in responsiveness (Algoe & Zhaoyang 2016): the thank-you is optional and unprompted.
- **Never** from free text: no NLP, no templates "from their answers". The earlier plan of ~100 templates × 7 languages is **not needed** — the wish *is* the template.

### 32.5 Evidence and measurement

- **Evidence is indirect**: gratitude and responsiveness (above), implementation intentions (an if–then wish is the treatment; Gollwitzer & Sheeran 2006), goal support (Rusbult et al. 2009, ledger). No study tests app-mediated gestures in couples. **Strength LOW–MEDIUM.**
- **Measure** by intent (what/when) and a **24–48 h micro-survey to each partner separately**, optional, one tap; log concordance; **never display "you didn't"** (§34.4–§34.5).
- **Legal** (§33): wishes are the author's own data; data entered *by A about B* is avoided by design (open legal question 6).

### 32.6 Cost and sequencing

Small build (one table, three RPCs, one card, one reminder); depends on A1 (needs one month of wishes). **P2.**

## 33. Privacy and safety

> **Research, not legal or clinical advice.** Law and policy statements were read from official texts by the research pass (KVKK pages and Guide, Official Gazette, EU texts and judgments, Apple and Google policies); where a reading is partial it is marked. **A Turkish privacy lawyer must settle the questions in §33.6 before 1.1 ships**, and **a clinician must read every monthly and R2 item (gate G1).**

### 33.1 The legal frame that matters for Atcha (Türkiye first)

| Topic | What the sources say | Why it matters here |
|---|---|---|
| **Special-category data (KVKK Art. 6)** | Closed list includes **health** and **"cinsel hayat" (sexual life)**, religion/beliefs, dress, biometric/genetic and others. **Art. 6(3) as replaced by Law 7499 (in force 1 June 2024)** permits processing only on listed grounds; for a consumer app that **effectively means explicit consent**. Contract necessity and legitimate interest are **not** available for special categories. | Some Atcha data — the intimacy packs, stress and wellbeing answers, faith- and culture-tagged content, partner-relationship details — **may be special-category** |
| **KVKK Guide No. 51 (Feb 2025)** | "Cinsel hayat" read as a person's sexual activities or relationships; "health" covers physical, **mental and social** state; the list cannot be extended by analogy; explicit consent must be specific, informed, free, withdrawable; blanket consent invalid | Whether *general romantic* content counts is **open** (§33.6 Q1) |
| **Inference and behavioural traces** | WP29 WP251 (2017): profiling can create special-category data by inference; **CJEU C-184/20 (2022)** and **C-252/21 (2023)**: data that *allows* sensitive information to be revealed is special-category. **Norway fined Grindr NOK 65M** (upheld 21 Oct 2025), holding that *the fact of using the app* was special-category | **Engaging with an intimacy pack may itself be sensitive**; never infer traits (§38 N3) |
| **Cross-border (KVKK Art. 9, new regime from 1 June 2024)** | Transfer needs an adequacy decision, or **appropriate safeguards** (Board standard contract notified within **five business days**, BCRs, authorised undertaking), or narrow exceptions. As of 26 Oct 2026 **no adequacy decisions** had been issued | The Supabase project is in **eu-west-1**; **whether a valid transfer mechanism is in place is not evidenced anywhere in the repo** |
| **Rights (Art. 11) and duties** | Information duty (Art. 10); rights include access, correction, deletion, and objection to automated-only results; **no GDPR-style data-portability right**; breach notice read by the Board as **72 hours**; deletion/destruction when the reason ends (Art. 7) | The stale `export_my_data()` is a **transparency and trust** defect (and stores expect in-app deletion), more than a statutory one *(counsel to confirm)*; **no retention jobs** exist for events, outbox or messages |
| **Registry (VERBIS)** | Exemptions from Board decisions; **2025/1572** (Gazette 1 Oct 2025, read by OCR — verify) exempts controllers whose *main activity is special-category processing* only below 10 employees and 10M TL | Probably exempt as a small controller; **confirm**; exemption does not remove other duties |
| **Board "adequate measures" (2018/10)** | Written policy, staff confidentiality, access control, encrypted storage, logging, security tests, two-factor for remote access | A checklist a 1–3 person team can satisfy; currently **not documented** |
| **Store policies** | **Apple** 5.1.1(i) privacy policy and consent; **5.1.1(v)** in-app account deletion; **5.1.2(i)** disclose and obtain explicit permission before sharing personal data with third parties *including third-party AI*; **4.5.4** push must not carry sensitive personal information; **1.1.4** no overtly sexual material. **Google Play** user-data, in-app and web deletion, and **Sexual Content** policy (no sexually gratifying content; educational/artistic exemptions) | Push copy is already name-only (good); the **adult packs (Arzu, Cesur Gece)** carry **store-rejection risk** if their copy, art or notifications read as gratifying rather than relational (§33.5) |

### 33.2 What the code does well today [A]

- **The sealed reveal is enforced by RLS**, not the client; answer *notes* are sealed with the answer.
- **The couple is the security boundary**; leaving revokes access instantly; consent never travels to a new couple.
- **Analytics is content-free**; widget snapshots are a closed schema; **push copy carries only the partner's first name**; crash reports are scrubbed.
- **Photos** are re-encoded with all metadata (including location) stripped; private buckets with signed URLs.
- **Presence** is foreground-only and stores nothing; **intimacy consent** is mutual (`allow_intimate`, default off; both must opt in); R3 cannot be active; **18+ and terms** are accepted before onboarding completes.
- **Deletion and unlink flows** exist (typed confirmation; unlink restorable within 30 days; daily purge of ended couples).

### 33.3 What it does not do yet (and what to do)

| Gap | Severity | Action (research-level; nothing was changed) |
|---|---|---|
| **No lawyer-confirmed basis for special-category data.** `allow_intimate` is a boolean toggle; it is not evidently a *granular, informed, separately-documented explicit consent*. Flirty light content is **default-on** (owner decision) | High | Counsel decides whether the toggle is explicit consent or needs a consent text separate from the information notice (2026/347 title), evidence of consent, and withdrawal handling |
| **`question_id` written server-side with skip events** (`question_skipped`, `content_not_for_us`) — including for adult packs | High | Log **pack class only** for `requires_intimate` and R2 items; a separate short-retention (e.g. 90 days) store for sensitive-pack events |
| **No KVKK information notice found in the app** (`KVKK` appears only in a code comment); legal pages are hosted externally | Medium | Verify the hosted texts; add an in-app *aydınlatma* link at onboarding and at the intimacy opt-in |
| **Cross-border mechanism not evidenced** (Supabase eu-west-1) | Medium–High | Counsel selects the Art. 9 mechanism; keep the standard-contract file and the 5-business-day notification record |
| **`export_my_data()` stale** | Medium | Bring it up to date (messages, notes, moods, check-ins, capsules, runs, preferences, intimacy consent) |
| **No retention schedule** for events, outbox, messages | Medium | Define and automate purge |
| **Presence is on by default** (per-device switch) | Medium | Safety review: make it **opt-in for both partners** (abusers exploit ordinary tools — Freed et al. 2018; Woodlock 2017) |
| **Dürt (nudge)** can pressure a partner | Low–Medium | Existing caps (6 h cooldown, 2/day) are good; keep neutral copy; never escalate |
| **Existing Settings → "Destek ve güvenlik"** lists 112, ALO 183, KADES and "Hızlı çık" (current state, 1.0.x) | – | *Owner: remove KADES and resource cards; see change inventory.* No new safety or lock work in 1.1 |

### 33.4 Safety principles for the monthly review (and the rest of the app)

**Principles.** **Stated beats observed. No detection. Nothing is commanded.** *(Owner review, 26 Oct 2026: the private-note valve, the resource cards, "Hızlı çık" in the flow and the in-flow safety route went with A4. What remains are principles about what Atcha never does.)*

1. **No detection of abuse, coercion or distress, ever.** Atcha never classifies a person from behaviour and never reacts to a rating or an answer; it does not read them.
2. **No visible change for the partner.** The reveal is never silently hidden, delayed or altered because of anything about a person's answers; a visible change in the partner's experience can itself escalate risk. (The earlier science note's suggestion to hide the reveal when a partner reports fear or coercion is **not** adopted; there is no private signal for it to react to.)
3. **No partner monitoring surface** — no last-seen, no read receipts beyond what exists, no completion dashboards, no "your partner has not finished" pressure copy (the waiting state says *"ayrı ayrı dolduruyor"* and shows no timer).
4. **Healthy-norm follow-ups** on boundary items (§17 F5) and the **`boundary_negotiation` tag**: balanced options that treat monitoring or control as equal choices **do not appear** without a norm-setting line.
5. **Never randomise** safety messaging, consent flows or deletion UX.
6. **Violence, coercive control and self-harm are never couple *exercises*** (earlier report 2; R3 cannot be active).

### 33.5 Honest authority: what Atcha may and may not say

**May say:** *"Araştırmaya dayalı bir fikir."* · *"Bu soru neden burada?"* with the real construct and the real citation, and **its limits** · *"Klinik bir ölçek ya da terapi değil."* · *"Bu cevabı kimse görmez."* (only where true) · *"Bunu bilmiyoruz"* where it is true.

**May not say (until the evidence exists):** "uzman onaylı" / "reviewed by" (none recorded) · "bilimsel olarak kanıtlanmış" · "terapi" · **any %-improvement, compatibility or "uyum" number** · "Atcha ilişkinizi güçlendirir" · "5:1" or any Gottman-branded number (institute claims; the cited prediction work collapses on cross-validation; Heyman & Slep 2001) · "36%" or any figure from uncontrolled pre/post data (Paired's own figure is a cross-sectional estimate with 13 new-user respondents; pre/post designs overstate effects — Hawkins & Erickson 2015) · attachment-style labels · "streaks keep relationships strong".

**The 15 claims to avoid** are catalogued in the science note §7 and adopted here as the **copy and store-listing blocklist**.

### 33.6 Questions for counsel and clinicians

*(Selected from 22 in the privacy note; the full list is in the research appendix.)*

1. **Scope of "cinsel hayat"** — does romantic or intimacy content reach special-category; is *the fact of using* an intimacy pack special-category (Grindr; C-184/20)?
2. **Health** — does stress/wellbeing content make answers "health data" (Guide 51: mental and social state)?
3. **Faith and culture tags** (kandil, bayram, kız isteme…) — special-category when linked to a person?
4. **Lawful basis** — is explicit consent the only basis for sensitive packs; how to structure it (granular, per partner, separate from the notice)?
5. **General personalisation** — Art. 5(2)(c) vs (f) vs consent; does the Board's view mirror C-252/21 ("objectively indispensable")?
6. **Partner-as-third-party** — data entered by A about B (not used by design); B's status as a data subject.
7. **Roles** between Atcha, Supabase and any vendor; joint responsibility.
8. **Cross-border** — Supabase eu-west-1, standard-contract module, 5-business-day notification.
9. **VERBIS** — is "main activity" special-category processing; thresholds.
10. **Co-created data and deletion** — what survives when one partner deletes a shared thread; retention after a break-up.
11. **Automated decision** — does personalised ordering or the monthly review fall under Art. 11(1)(g)?
12. **Content law and store policy** — the adult packs vs Apple 1.1.4 / Google sexual-content policy; age gate design.
13. **Compelled disclosure** — can threads be demanded in divorce proceedings (Civil Code Arts. 161, 162, 166)? Retention that minimises exposure.
14. **Push as commercial message** — separate consent under the e-commerce law?
15. **Research ethics** — disclosure and review for a design-partner cohort with micro-surveys.
- ~~**Q-S1 (clinician/advocate)**~~ — removed by owner decision, 26 Oct 2026 (it concerned the private-note valve).
- **Q-S2 (clinician)** — review of every R2 item and every monthly item before release.
- **Q-S3 (sexual-health reviewer)** — re-audit of Arzu and Cesur Gece (consent framing, "bir kere deneyelim" ısrar items, power-exchange items) before any expansion.

## 34. Analytics and experimentation

> **CONCEPT — NOT IMPLEMENTED.** A measurement plan for 1.1. Nothing was added to the event list, the database or the client.

### 34.1 Where measurement stands (code truth) [A]

- First-party only: client → RPC `track` → `analytics_events`. A **closed list of 78 event names**; properties filtered through a whitelist of scalars; 300 events per user per hour; no third-party SDK; Crashlytics only (type and stack, never content). Server writers add `pair_completed`, `joint_reveal`, `first_joint_reveal`, `starter_answer_submitted`, and (inside `skip_daily_question`) `question_skipped` and `content_not_for_us` **with `question_id`**.
- **Dashboards exist in SQL only** (schema `analytics`, not exposed to REST): `couple_daily_facts`, `w3c_weekly`, `funnel`, `pair_retention` (d1/d7/d30 single-week buckets), `push_funnel`, `paywall_funnel`; a weekly report script returns nine numbers and three guardrails.
- **North Star: W3C** — couples with a joint reveal on **≥ 3 separate days in the last 7**. **No numeric target is recorded anywhere** and five competing definitions survive in the earlier reports (§2.4).
- **Gaps that matter for 1.1:** 31 of the 78 declared events are **never emitted** (invite-link, permission, widget, rhythm, share, unpair, mood, talk-topic, safety, paywall-viewed, and others); **`question_id` is never sent** from the client; **no events** for the monthly check-in, capsule, year, weekly game, duel, bond stages or recommendations; the experiment mechanism (`experiment_arm`) **is never called**; no monthly cohort view; the iPhone push funnel is empty by construction (local reminders only).

### 34.2 Principles

1. **Counts and timestamps, never content.** No rating value, word, request, note, topic text or free text enters analytics. This is a product promise *and* the safest reading of KVKK special-category data (§33).
2. **Never log which sensitive question a couple saw.** For `requires_intimate` packs and `R2` items, log **pack-level counts only** (no `question_id`): "this couple answered an intimate-pack question" can itself be sexual-life information. *(Legal confirmation required, §33.)*
3. **The unit is the couple**, and the quantity of interest is *mutual* interaction (the North Star already is).
4. **Measure the off-app success event by self-report.** The monthly review's success is a conversation between the two of them; the only honest measure is **both partners tapping "Yaptık" after talking**.
5. **No inference from low ratings.** The review's ratings are not read by any system; a low rating triggers nothing — no card, no routing and **no event at all**.
6. **Associational, not causal.** At this scale every comparison is descriptive; claims are worded that way (§34.6).

### 34.3 New events for the monthly review (proposed; closed-list additions)

| Event | When | Properties (whitelisted scalars only) | Notes |
|---|---|---|---|
| `monthly_invite_seen` | entry line shown | `variant` (full / light / new / ld), `source` (closure / biz) | denominators |
| `monthly_started` | first private item answered | `variant` | |
| `monthly_completed` | last private item submitted | `count` (items answered), `variant` | **not** values |
| `monthly_partner_completed` | server: second completion | – | couple-level |
| `monthly_reveal_viewed` | reveal opened | `step` | |
| `monthly_topic_chosen` | conversation topic tapped | `category` (construct group, not item id) | |
| `monthly_conversation_started` | conversation card opened | – | |
| `monthly_done_tapped` | "Yaptık" | `count` (1 or 2 partners so far) | **M-Done = both** |
| `monthly_card_created` | Kartpostal created | – | |
| `monthly_card_viewed` | opened again later | `days_bucket` | return-to-shelf signal |
| `monthly_item_skipped` | an item skipped | `count` | aggregate only |
| `monthly_window_closed` | window ended | `status` (completed / partial / none) | |

Also **emit the 31 declared-but-silent events that 1.1 depends on**: `invite_link_opened`, `notification_permission_*`, `unpair_completed`, `content_reported`, `partner_blocked`, `paywall_viewed`, `share_card_*`.

### 34.4 Metrics

| Metric | Definition | Use |
|---|---|---|
| **W3C** (existing) | couples with joint reveals on ≥ 3 separate days in 7 | north star; **record a baseline before setting any target** |
| **M-Eligible** | couples with both members active in the 14 days before a window opens | denominator |
| **M-Start / M-Complete** | share of eligible couples where ≥ 1 / both partners completed the private reflection | funnel |
| **M-Reveal** | share where the reveal was viewed by both | funnel |
| **M-Done** | share where **both** tapped "Yaptık" within the window | **the monthly north star** |
| **Time-to-reveal** | median from first partner done to reveal | latency |
| **Card return** | cards viewed again ≥ 7 days after creation | memory value |
| **Guardrails** | notification opt-outs; unpairs within 14 days after a window; `content_not_for_us`/reports; partner-asymmetry (one partner completes ≥ 3 windows alone) | harm watch |

### 34.5 Experiments: what is honestly possible

- **Today:** one couple. **No A/B test is valid.** A two-arm test to detect a lift in partner-join from 50% to 65% needs ≈ 170 couples per arm (standard power calculation, 80% power, α = 0.05; earlier report 6).
- **Therefore for 1.1:** (1) a **design-partner cohort of 8 couples** (not for statistics): 4 dating (2–12 months), 2 engaged or married, **2 long-distance**; recruited from outside the builder's circle; **2 reviews each over ≈ 8 weeks**; weekly 10-minute check-ins; semi-structured interviews after each review; consent in plain Turkish; no compensation that creates obligation to complete. (2) **Within-couple before/after** descriptions (conversation count, two-sided thread share before vs after a review) — descriptive only. (3) **Sequential rollout** (feature flag per couple) so that, when traffic exists, randomisation is possible without rebuilding.
- **Power reality** (couple as the unit, α = .05, power .8; normal approximation): the minimum detectable difference on a 30–50% rate is **≈ 18–20 points at 100 couples per arm, ≈ 11.5–12.5 at 250, ≈ 8–9 at 500, ≈ 6 at 1,000, ≈ 4 at 2,500**; typical product effects (1–3 points) are invisible below several thousand per arm, and underpowered "significant" results overstate effects (Gelman & Carlin 2014; Button et al. 2013). **A holdout of 100 couples (MDE ≈ 19 points) gives direction and sanity, not significance.**
- **Prefer within-couple (micro-randomised) designs** for presentation questions (the same couple randomly sees one of two eligible layouts across months), with cluster-robust or actor–partner analysis because partners are not independent. **Never randomise** consent flows, safety messaging, deletion UX, anything that withholds help, or exposure to sensitive content.
- **The measurement is also an intervention.** Asking about intentions raises subsequent behaviour slightly (d ≈ .24 across 116 tests; Wood et al. 2016), and implementation intentions ("when X, I will Y") have a medium-to-large effect on goal attainment (d ≈ .65; Gollwitzer & Sheeran 2006). The monthly *if–then wish* is therefore **the treatment, not a measure**; report it as such.
- **Validate before trusting a proxy.** No published study validates thread count, reply latency or reciprocity as markers of conversation quality in couple apps. **Sample 5–10% of reveals for a one-item post-hoc question** ("this made us talk about something that mattered", 1–5, each partner separately, 24–72 h later) and accept a proxy only if it ranks well on held-out couples.
- **Pre-registration is premature**, but write a **one-page analysis plan** before the cohort starts: questions, success thresholds (below), stopping rules.
- **Success thresholds for the cohort** (to *decide whether to continue*, not to prove an effect): ≥ 6 of 8 couples complete a review; ≥ 5 of 8 both tap "Yaptık"; ≥ 5 of 8 say (interview) the conversation was **"worth having"**; **0** couples report that a review item caused harm or a fight they would not have had; ≥ 4 of 8 open a Kartpostal again unprompted.
- **Outcome instruments for a later controlled study** (not for 1.1): candidate relationship-quality measures with existing literature — **Couples Satisfaction Index** (Funk & Rogge 2007 ✔; **Turkish İDİ-4**, Özdemir & Sağkal 2021: n = 670, one factor, α = .93, test–retest .71; the Rogge lab states the CSI is free for clinical and research use, and a commercial app was not addressed, so *email the lab*), **Relationship Assessment Scale** (Hendrick 1988 ✔; Turkish adaptation Çelik 2014, α = .87) and a 9-item **Turkish Relationship Quality Scale** (Anayurt & Yalçın 2025). No Turkish adaptation of the Perceived Partner Responsiveness, Dyadic Coping or Inclusion-of-Other-in-the-Self measures was found (a gap, not proof of absence). **Licensing must be cleared before any commercial use**, and **none is used in product analytics**.

### 34.6 Reporting rules

- Say "couples who completed a review were more likely to be active at D60" — **never** "reviews improve retention" or "improve relationships".
- Show ranges and *n*; with *n* < 30 couples show counts, not percentages.
- Keep the guardrail table next to every headline number.

### 34.7 Data hygiene needed before the measurement is trusted

1. **Fix `export_my_data()`** (stale: omits messages, notes, moods, check-ins, capsules, runs, preferences, intimacy consent) — a KVKK data-access obligation, not a feature.
2. **Retention schedule** for `analytics_events`, `notification_outbox`, `discussion_messages` (no purge job exists today; only `invite_attempts` expires).
3. **Make the check-in measurable now**: its skip is device-local; its completion is only a row count.
4. **Cohort views**: monthly cohort retention, bond-stage progression, a per-window funnel.
5. **A "content impression" log at pack level** (not question level for intimate packs).

### 34.8 Questions Atcha cannot answer today, and the telemetry they need

**Conceptual requirements only — nothing was implemented or emitted.** All names are proposals for the closed list; none contains content; sensitive packs log **pack class only** (§34.7 item 5).

| Question the PM will ask | Why it cannot be answered now | What would answer it (proposed) |
|---|---|---|
| **How many *meaningful* days or sessions are there?** | W3C counts joint reveals, not value; no session concept | a derived, server-side `meaningful_day` per couple (joint reveal **and** a two-sided exchange within 24 h) — no new client event |
| **Where do people abandon a question?** | `question_id` is never sent; no open→answer timing; skip only for the daily | `item_opened` and `answer_started` with `question_id` (non-intimate packs) + the existing skip events |
| **Does a reveal become a conversation?** | the join exists in the database but is not reported | a view joining `joint_reveal` to `discussion_messages` within 48 h, by pack and construct |
| **Do people accept the recommendation?** | no recommendation events; the suggester cannot say why | `suggestion_shown {reason_code, slot}`, `suggestion_taken`, `suggestion_dismissed` ("Daha az göster") |
| **Do couples complete the monthly review?** | the existing check-in is device-local and has no events | `monthly_started`, `monthly_private_done`, `monthly_revealed`, `monthly_done` (§34.3) |
| **Did anything happen in the real world?** | nothing measures off-app action | **"Yaptık" is the proxy** (self-reported by both); later an optional "wish kept" tap — never inferred |
| **Do notifications lead to action?** | delivery outcomes are counted; opens are not attributable | `push_opened {kind}` from the tap payload (no content) |
| **Do couples return to what they made?** | `item_views` counts first opens only | `card_viewed {age_days}` for Kartpostal and year book |
| **How fast is the first mutual reveal after onboarding?** | partly: `first_joint_reveal` exists | a per-couple funnel view from `pair_completed` to `first_joint_reveal` |
| **Is a given item good?** | no item-level signal and 31 of 78 declared events are never emitted | pack- and construct-level only until ≥ 290 exposures per item (§34.9) |

### 34.9 The content metric: *conversation potential*

**Definition.** For a pack, construct or (later) item: **the probability that, after both partners have revealed, a two-sided exchange starts within 24 hours** — at least one message from *each* partner in the thread — or a "bu akşam konuşalım" mark is followed by one within 72 hours.

| Proxy | Label validity | Use |
|---|---|---|
| Thread created (any message) | **weak** — one-sided chatter counts | secondary |
| **Two-sided thread (≥ 1 message each)** | **best available**, unvalidated | **the primary proxy** |
| Message count | *higher is not better* (long threads can be conflict) | **capped** at 6 messages per thread |
| Optional note length | weak, self-selected | descriptive only |
| "Talk later" mark | measures *intent* | a flag, not an outcome |
| "Yaptık" after a conversation task | strong **for the monthly only** | the monthly's own measure |

**Guardrails — do not optimise toward longer conflict.** (1) credit is capped; (2) **R2/R3 and controlling-behaviour items are never ranked by this metric**; (3) it is always read beside `content_not_for_us` and skip rates; (4) no per-item ranking below **≈ 290 exposures per item** (the sample that gives ±5 points on a 25% base rate), so at Atcha's scale it is a **pack/construct** signal; (5) validate against a **one-item post-hoc question** on 5–10% of reveals ("bu bizi önemli bir şey konuşturdu", each partner separately). **Current baseline:** about 60% two-sided threads at 3.8 messages a thread, for one couple [U, N = 1].

## 35. Monetization implications

> Design constraints and hypotheses, **not forecasts**. Atcha has no conversion data: 14 `premium_viewed` events, all from the builder; no external paying user. Everything below is *what the 1.1 design implies for money*, to be tested.

### 35.1 Current position [A]

- **Atcha+** (one subscription covers the couple): ₺119,99 / month; ₺699,99 / year with a 7-day trial (App Store and Play, prices from the store). Premium follows the buyer; cancelling never deletes data (`docs/monetization.md`).
- **Free plan:** the daily ritual and two game rounds a day; **1,010 of 2,267 active questions (45%) sit in premium packs**; on the free Keşfet **7 of 12 topic medallions show a lock** (§10).
- **Decisions already recorded:** no hard paywall before the first mutual reveal; no ads inside emotional actions; "biriniz alır, ikiniz kullanırsınız"; show monthly and annual together (prior research, `docs/research/deep-research-2026-10/1` and `5`, model-generated; direction only).
- **Competitor anchors (store data, 9 Oct 2026, [M]):** Paired in Turkey: annual ≈ ₺1,299.99–3,999.99, monthly ≈ ₺159.99–599.99, plus a PDF workbook bundle at ₺999.99 (one-time) [S: IMG_9204]. Agapé annual ≈ ₺399.99–2,299.99. Widgetable monthly ≈ ₺99.99. Atcha+ sits at the low end of the visible range.

### 35.2 Principles for 1.1

1. **Never charge for the *moment of connection* or for *safety*.** The monthly review, the Kartpostal and the existing support screen are **free for every couple**. A paywalled conversation is a broken promise in a product whose claim is warmth.
2. **Charge for breadth, depth content and keepsake export** — things that deepen a relationship the couple already values.
3. **No scarcity tricks.** No "only one review free", no blurred insights (Paired's pattern at IMG_9210), no countdown offers.
4. **Honest pre-purchase preview.** A free couple can see what the Plus version of a keepsake would look like (a sample, not a lock).
5. **The first month is free for everyone.** The Kartpostal is the best *advertisement* Atcha owns; it should reach every couple.

### 35.3 What 1.1 implies

| Feature | Free | Atcha+ (hypothesis to test) | Rationale / risk |
|---|---|---|---|
| **Bu Ay Biz** (review, reveal, conversation card) | **Everything** | — | The north-star event; gating it kills the loop |
| **Kartpostal** (digital card, deck in Biz, share image) | Every month's card | **Year Book**: the 12 cards + a letter as a print-ready PDF (and optional printed book via a third party) at year-end | Keepsake export is *purchased after attachment*, the cleanest willingness-to-pay moment; needs the year-end window (20 Dec–15 Jan) to test |
| **Küçük jest v1** | Free (it is an act of care) | — | Gating care converts the app into a vending machine |
| **Then vs now** (quarterly) | Free | — | Part of the review |
| **Deeper topic packs, journeys, weekly games** | existing split | existing split | Unchanged; the depth ladder (§20) may reshuffle which packs are free (see below) |
| **Recommendations** | Free ("Sıradaki adım") | Plus unlocks the *packs* recommended, not the recommendation | Explainable and free; never "the best recommendation is behind a paywall" |

*Rows for A4 and A5 removed after owner review (26 Oct 2026); other rows unchanged.*

**Re-balancing hint from the content audit (§17).** The best-evidenced and *safest* mechanisms (`takdir_minnet`, `iyi_haber`, `onarim_baglanma`) are **already free packs**; keep them free as they grow. The highest-controlling-risk packs (`sinirlar`, `kiskanclik`) are split (free/premium); a paywall in front of *boundary* content creates a perverse incentive to lead with it for conversion. Decide pack gating by **risk and value**, not by conversion.

### 35.4 Experiments (after the first month of data exists)

| Hypothesis | Test | Metric | Needs |
|---|---|---|---|
| **H-M1** A couple that completes one Bu Ay Biz is more likely to be active at D60 | Associational comparison (non-causal) | D60 active-couple rate | ≥ 40 eligible couples |
| **H-M2** The Year Book at year-end converts at ≥ 2% of active couples | Single price point test at ₺199–349 one-time vs Plus bundle | conversion; refunds | ≥ 200 active couples in Dec–Jan; **unlikely at current scale** |
| **H-M3** Showing the 12-card deck as a *sample* before Plus does not reduce free-user trust | Survey (3 questions) + opt-out of push | trust; unpair rate | beta couples |

### 35.5 Ethical red lines for monetisation (carried from the do-not-build list)

No ads in or after any reflection screen. No upsell inside the review. No price shown on a card. No dark-pattern cancel flow. No selling or sharing of any content, aggregate or otherwise. No "premium-only safety". No inferring who in the couple is "willing to pay".

### 35.6 Cost side [I]

New runtime cost of 1.1 is **small**: one RPC set, one table family, ~10 analytics events, a push kind or two, optional asset storage for ≤ 24 vignettes. The dominant cost is **people**: art commissioning/keying, a Turkish clinician and native-speaker review, and QA on real devices. That cost, not infrastructure, bounds the roadmap.

## 36. The must-add (three after owner review)

Chosen by the **transparent eleven-dimension model** in §39 (components merged into their parent so nothing is counted twice), then checked against dependencies and five weight sets. *Each is a concept for PM review. Order = priority.*

| # | Must-add | One-line description | Why it makes the cut | Priority (§39) | Confidence | Depends on |
|---|---|---|---|--:|---|---|
| **A1** | **Bu Ay Biz** — monthly review (includes the quarterly *Then vs now* and the intimacy-layer item) | Private reflection → independent reveal → one topic → an open invitation to talk → both tap **Yaptık** after talking → optional line | The only feature that moves the *relationship event* out of the app; **#1 of the adds under all five weight sets**; the existing check-in has 0 completions | **≈ 60** | MEDIUM on the design, **LOW** on any effect on retention or relationships | measurement (a gate); a clinician read of the monthly items |
| **A2** | **Kartpostal** — the monthly keepsake and the *Kartpostallarımız* shelf in Biz | A postcard of their own words and a small promise, with a seasonal Hilo & Selo vignette | Turns months into a **story** (the gap §10 named); memory, not achievement; the best advertisement Atcha can own | **≈ 60** | MEDIUM (mechanism-level support only) | A1; a typographic v0 ships first, an art pilot of 3 vignettes next |
| **A3** | **Küçük jest v1** — from *explicit* requests only | The requests each partner wrote after the conversation become a doable small act for the *other*, with three ways to honour it | Closes the loop from insight to action; resolves the deferred idea **without** inferring anything; Kumar & Epley 2023 ✔ finds recipients value small kindnesses *more* than givers expect | **≈ 55** | LOW–MEDIUM | A1 (needs one month of requests) |

~~A4 Safety surface and private route~~ — removed by owner decision, 26 Oct 2026

~~A5 Screen lock~~ — removed by owner decision, 26 Oct 2026

**Not in the three on purpose:** *outcome measurement and the 8-couple design-partner cohort* (a **gate**, not a feature: P0, §44); *share cards* (privacy risk, P2); *the seasonal art set* (after the 3-vignette pilot); *the iOS widget* (blocked by an owner decision about the paid Apple account); *an ML recommender* (no data, §30).

## 37. The five must-improve

Each card: **current problem → evidence → root cause → desired state → expected value → design direction → product direction → priority.** Order = priority (ties broken by scientific support). Tags per §3.3.

### I5 · Bugün: the question first, then the lighter items

| | |
|---|---|
| **Current problem** | The day ends with three items; the one that most often **becomes a conversation** (the question) is the one **most often skipped** — skipped on 7 of 10 days in the 20-day audit and completed together on 3 of 10. |
| **Evidence** | [U, N = 1] the daily question produced 3 of 3 two-sided threads in the phase studied; steady-state answers cluster in one evening slot (64% between 18:00 and 22:59) so the lighter items absorb it (§17.7). [A] the "Bu soruyu geç" link competes with the CTA in weight (§10.1). [P] Paired orders Home by pastel cards, not by value. Confidence **MEDIUM** (one couple, a clear mechanism). |
| **Root cause** | Ordering follows *effort*, not *value*: the quiz and game are lighter, so they use the evening; the hand-off to conversation arrives only after all three. |
| **Desired state** | When a couple has completed the lighter items on most recent days but skipped the question, **the question leads**; the closure stays; skipping stays one safe tap; no guilt copy. |
| **Expected value** | More days with a two-sided thread (the north-star neighbour W3C and the conversation rate); no new content. |
| **Design direction** | The question paper is the single focal object; the lighter items become a quiet row beneath; the skip link keeps its place but loses weight; the candle-bloom reveal is untouched. |
| **Product direction** | A local ordering rule over the last ten days; measure "days both answered the question" and the two-sided thread share; **revert if skips rise**. |
| **Priority** | **P0** — effort S; no gate beyond an outcome check. (score ≈ 65, §39) |

### I1 · Content governance: re-tag, safety framing and a reviewer slot (merges the controlling-behaviour pass and the advisory workflow)

| | |
|---|---|
| **Current problem** | **Construct labels follow the game format, not the item** (299 of 434 predict/guess items, 69%, are tagged *empathic accuracy*); **all 2,267 items are `editorial`**; controlling-behaviour items (phone, password, clothing, location) appear as **equal-weight choices**; only **11 of 44** ledger sources are linked to any question; "Neden bunu soruyoruz?" would over-claim if shown as-is. |
| **Evidence** | [A] §17 F1–F5 (programmatic, production export, 26 Oct 2026). [S] empathic accuracy is *not* uniformly good (Sened et al. 2017; Simpson, Oriña & Ickes 2003 ✔). [P] Paired's "expert" feel is *staged*, not substantiated (§8.2 point 7) — a trap to avoid, not copy. [L] KVKK special-category exposure (§33). Confidence **HIGH** on the findings, **MEDIUM** on the fix. |
| **Root cause** | Content was authored per game and tagged by format; there is no content-derived tagging step and **no reviewer role**, so no honest "reviewed" claim is possible. |
| **Desired state** | Every item carries a content-derived construct, an honest tier line, a depth and a risk; boundary items carry a **healthy-norm follow-up**; evidence links appear only where the item *exercises* the construct; a **named reviewer slot** is filled *before* any "reviewed by" line. |
| **Expected value** | Truthful authority (the brand's real asset), safer content, and a sound base for the monthly pool and the recommender. |
| **Design direction** | "Neden bunu soruyoruz?" with tier lines (*Araştırmaya dayalı bir fikir* / *Oyun — bir iddia yok*); a healthy-norm chip on boundary items; no "uzman onaylı". |
| **Product direction** | A **re-tag pass, not a rewrite**; `depth_ladder`; an advisory-review field; a reviewer (clinician) engaged; **no production content was changed in this phase**. |
| **Priority** | **P1** — effort M; gated by a reviewer. (score ≈ 60, §39) |

### I4 · Biz as a relationship story

| | |
|---|---|
| **Current problem** | Biz is a **navigation hub, not a relationship-history surface**: ≈ 35% of the first screen is empty ground, nothing says what happened between the couple this month, and the existing monthly check-in is not on it. |
| **Evidence** | [A] §10.1 (severity: High, strategic). [U] the slow-time features are unused: capsule 0, year page 0, check-in 0 (§17.7). [P] Paired's Us shows vanity statistics ("heartbeats") and blurred locked Insights (screens 9209–9210). Between's lesson: memory is what keeps couples (§9). Confidence **MEDIUM**. |
| **Root cause** | Biz was built as a settings-and-links hub; **there is no accumulating object** to put on it. |
| **Desired state** | Names and day count → **the month's Kartpostal** → the **Kartpostallarımız deck** (no empty slots) → Yaklaşan → links. |
| **Expected value** | A visible sense of a shared story; a reason to return that does not rely on habit; the product's edge made visible. |
| **Design direction** | The hero shrinks; the card takes the empty third; the deck fans on tap; no counts, no rarity, no "best month". |
| **Product direction** | Depends on A1/A2; until then a typographic recap of **explicit** things (memories added, topics explored together) is a low-risk bridge. |
| **Priority** | **P1 (after A1)** — effort M. (score ≈ 55, §39) |

### I6 · Depth ladder and rebalancing (merges the native-register pass)

| | |
|---|---|
| **Current problem** | `depth` conflates **vulnerability with sexual intensity** (the adult packs are 100% depth 3); **83%** of items are depth ≤ 2 (non-flirty: D1 43%, D2 43%, D3 11%, D4 4%); the three **best-evidenced** packs are the smallest; depth is not used by the selector; the register mixes *partnerin / sevgilin / eşin*. |
| **Evidence** | [A] §17 F1, F3, F9, §19.3. [S] appreciation, capitalization, repair and support have the strongest couple evidence (§18.2). [P] Paired's area pages open with a definition and a visible author (§8.1 9200). Confidence **HIGH** on the diagnosis, **MEDIUM** on the proposed shares (an editorial policy, not an optimum). |
| **Root cause** | Volume was driven by play; depth was set per pack at authoring and never consumed. |
| **Desired state** | Three separate axes (vulnerability · risk · intensity); depth **gated by bond stage** with a one-level rule; **≈ +300 D3–D4 items** in the best-evidenced constructs, each with a response chip; a native-register pass. |
| **Expected value** | More conversation at depth, safer progression, an honest "explored together". |
| **Design direction** | Depth is **never shown as a level or badge**; stage unlocks are *invitations*; a "Bu alan ne için?" line per area. |
| **Product direction** | Selector consumes depth; authoring + clinician read; D5 only inside facilitated flows. |
| **Priority** | **P2** — effort L (content). (score ≈ 55, §39) |

### I2 · A rule-based, explainable next step in Keşfet

| | |
|---|---|
| **Current problem** | The bond-driven "Sıradaki adım" exists but **cannot say why, cannot be corrected and is not measured**. |
| **Evidence** | [A] §2, §30.3 (heuristic; no reason codes; no exposure log; `question_id` never sent). [S] explanations and scrutability raise trust, and stated, in-context data flows are accepted where inferred ones are not (Kim, Barasz & John 2018 ✔; Tintarev & Masthoff 2012 ✔). [U] no data. Confidence **MEDIUM-LOW** (adjacent evidence). |
| **Root cause** | The heuristic was written to order content, not to be accountable for it. |
| **Desired state** | "**Çünkü …**" from allowed sources only (the couple's explicit choices and shared actions), "**Daha az göster**", a "What Atcha uses" list, and a logged exposure. |
| **Expected value** | Trust and correctability; measurable acceptance; the foundation for personalisation **without profiling**. |
| **Design direction** | A small reason line plus a sheet; never creepy phrasing; never a trait. |
| **Product direction** | Reason codes (§30.5); counsel check on profiling (§33.6 Q5); I1 first. |
| **Priority** | **P1 (after I1)** — effort M. (score ≈ 50, §39) |

**Below the line (P1/P2):** family-tinted colour coding (I3), the screenshot-harness repair and a real-device pass (a **gate**, §44), colour and IA polish.

## 38. The five do-not-build

Each has a **reason that survives a commercial argument** and a **trigger that would reopen it**.

| # | Do not build | Why not | Reopen only if |
|---|---|---|---|
| **N1** | **A relationship score, compatibility %, "uyum", or any aggregate of the two partners' answers** (including a revived BERT/"uyum" view) | Agreement ≠ compatibility (Sened 2017; Simpson 2003); a low number can be used as a weapon; the earlier "uyum" bars were removed after 2 days; the shelved model scored a negated sentence 0.88 "similar"; scores ≈ 0 on the §39 model | never, absent a validated instrument and an ethics review |
| **N2** | **Loss-framed streaks, streak-repair sales, freeze economies** | Silverman & Barasch (2023) ✔ show that highlighting a *broken* streak lowers later engagement, more so when the person blames themselves — an argument for *not having a counter that can break*; the forgiving rhythm already exists. *(The counter-evidence is real: highlighting an intact streak raised usage in a 60,000-pupil trial, Aulagnon et al. 2025 ✔ — Atcha declines because partner-visible streaks read as commitment signals, Aicken et al. 2025 ✔, and usage is not its goal.)* | a measured retention need *and* a no-loss design |
| **N3** | **AI "coach", diagnostic or attachment-style labels, inferred vulnerability** | Fake expertise; special-category risk under KVKK; zero expert review exists; the app must not secretly infer *who is anxious* | a licensed clinical partner, explicit opt-in, a regulatory review |
| **N4** | **Partner surveillance: last-seen, location, "activity feed", read receipts beyond what exists** | Coercive-control adjacency; the presence feature is deliberately coarse and foreground-only | never |
| **N5** | **Virtual currency, pets, leaderboards, "points for talking"** | Converts care into a game; invites guilt; rejected in three earlier documents; no evidence it helps couples; gamification effects are small and decay (§26.2) | never |

**Also rejected or parked:** an ML recommender (no data; ≈ 170 couples per arm for even a simple test — §30.6); a full messenger, voice/video, stickers; mood history and charts; Günün karesi; a hard paywall; ads in emotional actions.

## 39. Pareto frontier and the priority formula

### 39.1 The model (eleven dimensions)

Every candidate is scored **0–5 on eleven dimensions** — seven that add benefit, four that add cost. *The scores are my judgement from §10–§35; they are shown so the product manager can change any of them.*

| Side | Dimension | Question it answers | Weight |
|---|---|---|--:|
| Benefit | **RV** Relationship value | does it help two people connect, talk or remember? | .25 |
| Benefit | **RT** Retention value (ethical) | does it give a reason to return that does not rely on guilt, loss or scarcity? | .12 |
| Benefit | **DF** Differentiation | does it separate Atcha from Paired and the field? | .12 |
| Benefit | **FQ** Frequency | how often does it touch a couple? | .06 |
| Benefit | **SS** Scientific support | how strong is the evidence that the mechanism works? | .15 |
| Benefit | **UE** User evidence | Atcha usage, Paired reviews, Turkish demand | .08 |
| Benefit | **SF** Strategic fit | does it serve the 1.1 thesis (§43)? | .22 |
| Cost | **EE** Engineering effort | build effort (5 = largest) | .30 |
| Cost | **DC** Design / content effort (content burden) | art, copy, items, review (5 = largest) | .20 |
| Cost | **PR** Privacy and safety risk | harm potential if mishandled (5 = highest) | .35 |
| Cost | **MB** Maintenance burden | ongoing cost (5 = largest) | .15 |

`Priority = 20 × B − 6 × C`, where **B** is the weighted benefit (0–5) and **C** the weighted cost (0–5). Priorities are **displayed rounded to the nearest 5; a difference of 5 or less is a tie.** Gates and rejected ideas are scored for transparency.

### 39.2 Scores

| ID | Candidate | RV | RT | DF | FQ | SS | UE | SF | EE | DC | PR | MB | B | C | **Priority** |
|---|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| I5 | Bugün question-first | 4 | 3 | 2 | 5 | 3 | 4 | 4 | 1 | 1 | 1 | 1 | 3.5 | 1.0 | **≈ 65** |
| A1 | Bu Ay Biz (with Then-vs-now) | 5 | 4 | 5 | 2 | 3 | 2 | 5 | 4 | 4 | 3 | 3 | 4.2 | 3.5 | **≈ 60** |
| A2 | Kartpostal + shelf | 4 | 4 | 5 | 1 | 2 | 3 | 5 | 3 | 4 | 2 | 3 | 3.8 | 2.9 | **≈ 60** |
| I1 | Content governance (re-tag, safety framing, reviewer) | 3 | 1 | 3 | 4 | 5 | 3 | 5 | 2 | 4 | 1 | 3 | 3.6 | 2.2 | **≈ 60** |
| I4 | Biz as a story | 4 | 3 | 4 | 3 | 2 | 3 | 4 | 3 | 3 | 1 | 2 | 3.4 | 2.1 | **≈ 55** |
| A3 | Küçük jest v1 (explicit only) | 4 | 3 | 4 | 3 | 3 | 2 | 4 | 3 | 3 | 3 | 2 | 3.5 | 2.9 | **≈ 55** |
| I6 | Depth ladder + rebalance | 4 | 2 | 3 | 4 | 4 | 3 | 4 | 3 | 5 | 2 | 3 | 3.6 | 3.0 | **≈ 55** |
| I2 | Explainable next step | 3 | 3 | 3 | 4 | 3 | 3 | 4 | 3 | 2 | 2 | 3 | 3.3 | 2.5 | **≈ 50** |
| M1 | Outcome measurement + 8-couple cohort (gate) | 2 | 1 | 1 | 1 | 4 | 5 | 5 | 3 | 2 | 2 | 2 | 2.9 | 2.3 | **≈ 45** |
| A7 | iOS widget (blocked by owner decision) | 3 | 4 | 2 | 5 | 1 | 4 | 3 | 4 | 2 | 3 | 3 | 2.9 | 3.1 | **≈ 40** |
| I3 | AtchaHue onto papers and rows | 2 | 1 | 3 | 5 | 1 | 3 | 3 | 2 | 2 | 1 | 2 | 2.3 | 1.6 | **≈ 35** |
| H1 | Harness repair + real-device pass (gate) | 1 | 0 | 1 | 1 | 1 | 4 | 5 | 3 | 1 | 0 | 3 | 2.0 | 1.6 | **≈ 30** |
| A9 | Seasonal art set (12 × 2) | 2 | 2 | 4 | 1 | 1 | 2 | 3 | 2 | 5 | 1 | 3 | 2.2 | 2.4 | **≈ 30** |
| A8 | Share cards (consented lines) | 2 | 3 | 3 | 1 | 1 | 3 | 3 | 2 | 3 | 4 | 2 | 2.3 | 2.9 | **≈ 30** |
| X1 | ML / collaborative-filtering recommender | 3 | 3 | 3 | 4 | 2 | 1 | 2 | 5 | 3 | 5 | 5 | 2.5 | 4.6 | **≈ 25** |
| X2 | Relationship score / compatibility % | 1 | 3 | 2 | 2 | 0 | 2 | 0 | 3 | 2 | 5 | 3 | 1.1 | 3.5 | **≈ 0** |

*M1 and H1 are **gates** (P0 by definition, §44), not features. X1 and X2 are **rejected**; their scores show why.*

*Rows for A4 and A5 removed after owner review (26 Oct 2026); other rows unchanged.*

### 39.3 Sensitivity (rank within class under five weight sets)

Weight sets: **base**; **equal** (each benefit 1/7, each cost 1/4); **evidence-heavy** (SS .30, UE .12); **safety-heavy** (PR .55 of cost); **impact-heavy** (RV .40).

| Candidate | base | equal | evidence | safety | impact |
|---|:-:|:-:|:-:|:-:|:-:|
| A1 Bu Ay Biz | 1 | 1 | 1 | 1 | 1 |
| A2 Kartpostal | 2 | 2 | 3 | 2 | 2 |
| A3 Küçük jest v1 | 3 | 3 | 4 | 3 | 3 |
| I5 Bugün question-first | 1 | 1 | 1 | 1 | 1 |
| I1 Governance | 2 | 2 | 2 | 2 | 4 |
| I4 Biz story | 3 | 3 | 4 | 3 | 2 |
| I6 Depth ladder | 4 | 5 | 3 | 4 | 3 |
| I2 Explainable step | 5 | 4 | 5 | 5 | 5 |

**Reading.** A1 (among the adds) and I5 (among the improves) are first under all five sets. A2, A3, I1 and I4 are stable within one place. **I6 and I2 move by up to two places** — judgement calls the PM should challenge.

*Rows for A4 and A5 removed after owner review (26 Oct 2026); other rows unchanged. The ranks shown were not recomputed.*

### 39.4 Pareto frontier (benefit against cost)

A candidate is on the frontier if no other has **higher-or-equal B and lower-or-equal C** (one strictly). On the base weights:

**Frontier: A1 (Bu Ay Biz) · A2 (Kartpostal) · I5 (Bugün question-first) · I1 (content governance).**

*I5 is the cheap, never-dominated item that should ship first; I1 is the cheapest route to honest authority; A2 and A1 are the high-value end.* Everything else is **dominated** on this model and stays only for **sequencing** (A3 needs a month of A1 data; I4 needs A2) or because it is a **gate** (M1, H1).

### 39.5 Opportunity map: quick wins, core investments, big bets, defer, reject

X = cost **C** (effort and risk); Y = benefit **B**. Cell edges: benefit High ≥ 3.4, Medium 2.4–3.4, Low < 2.4; cost Low ≤ 1.7, Medium 1.7–3.1, High > 3.1.

| | **Low cost** | **Medium cost** | **High cost** |
|---|---|---|---|
| **High benefit** | **QUICK WIN:** **I5** Bugün question-first | **CORE 1.1 INVESTMENTS:** **I1** governance · **A2** Kartpostal · **I4** Biz as a story · **A3** Küçük jest v1 · **I6** depth ladder | **BIG BET:** **A1** Bu Ay Biz |
| **Medium benefit** | – | **SHOULD, sequenced:** **I2** explainable step · M1 cohort *(gate)* · A7 iOS widget *(blocked)* | **REJECT:** **X1** ML recommender |
| **Low benefit** | hygiene: I3 hue on papers · H1 harness repair *(gate)* | **DEFER:** A8 share cards · A9 seasonal art set | **REJECT:** **X2** relationship score; the other do-not-builds |

**Reading.** One quick win (I5) should ship first; the **core 1.1 investments cluster around memory and honesty** (A2, I1, I4); **A1 is the single big bet** and is worth its cost only because it unlocks A2, A3 and Then-vs-now. The P-tiers in §42 add *sequencing* to this picture.

*Rows for A4 and A5 removed after owner review (26 Oct 2026); other rows unchanged.*

## 40. 1.1 design strategy

> **CONCEPT — NOT IMPLEMENTED.** The long form is `docs/release-1.1/ATCHA_1.1_DESIGN_STRATEGY.md`. Nothing here changes the existing design system or any component.

### 40.1 Stance

**Keep the identity; add one layer of memory and one layer of meaning.** The wine canvas, ivory paper, serif for felt words, the clay pair and the lit-edge nav are the most valuable assets Atcha owns (§15). *(Owner review, 26 Oct 2026: the first draft said 1.1 would not redesign them; the owner replaced that with the **Atölye** direction — §0 and the design board. This paragraph describes the starting point.)* 1.1 adds (a) **a place where months accumulate** (Kartpostal, Biz), (b) **a quiet colour layer** that tells you where you are, and (c) **one ritual screen family** (Bu Ay Biz) built from existing components.

### 40.2 Principles

1. **One focal object per screen** (kept). The monthly review has one question, one choice, one button per step.
2. **Warm first, honest always.** Appreciation and good news precede difficulty; no screen implies a verdict.
3. **Words over numbers.** Hearts carry frequency words; the reveal shows positions, not values.
4. **The pair lives on every suitable screen** (owner decision 5(a), 26 Oct 2026). Hilo & Selo appear on topics, Keşfet, Konuş, games, list rows, results, empty states and the tab bar; the monthly flow stays calm because its scenes are quiet and its type plentiful.
5. **Colour is a place, not a decoration** (`AtchaHue`): extend it from section rules and medallion tints to **papers, rows and result headers**, always with a word or shape.
6. **Calm motion.** The reveal's 1 s stagger and candle bloom stay; **no confetti, no speed rewards, no count-ups**; reduced motion jumps to the end state.
7. **Invitation, never instruction** (owner decision 4): every user-facing sentence is an invitation (*… ister misiniz?*, *isterseniz*); no rules, no timers, no instructions about phones.
8. **Both themes, seven languages, 2× text** for every new surface (existing gates).
9. **Original assets only** (owner decision 5(b)): custom thread-line icons and paper-cut objects; no Material or Phosphor icons, no Microsoft Fluent Emoji objects, no stock or Flutter-ready asset packs, nothing that feels AI-generated.
10. **Atölye** (owner decision 5(c)): wine felt canvas, cream paper cards, stitched dashed borders, washi tape, paper-cut shadows; tabs are hue-coded — saffron = Bugün, çini/teal = Keşfet, rose = Konuş, kraft = Geçmiş, nar = Biz. Scorecards for it are predictions from mock-ups, not measurements.

### 40.3 New components (all from existing primitives)

| Component | Built from | Notes |
|---|---|---|
| **Heart-with-words item** | existing answer card + `Kaç Kalp` hearts | words under each heart, numerals hidden; "Atla", "Bunu paylaşma" |
| **Two-marker line** (reveal) | line + two circles (filled = you, ring = partner) | no numbers; dotted bridge when ≥ 2 apart; announces words to screen readers ("sen: sık sık; Kerem: nadiren") |
| **Closure-card line** | `InboxRow` grammar | "Bu Ay Biz hazır — 6 dakika, ayrı ayrı" |
| **Conversation card** | `PaperCard` + one button | calm, large type, an ordered list of invitations |
| **Kartpostal** (front/back, typographic v0) | `PaperCard`, serif, the lit-edge painter | cream/ivory paper; **no** gold; month in Fraunces |
| **Kartpostallarımız deck** | stacked cards with small rotation | tap to fan; no empty slots |
| **Reason line ("Neden bu?")** | small text + sheet | allowed sources only (§30.5) |

### 40.4 Keşfet: three structures considered (concept wireframes)

*Figma could not be extended past the monthly review (§41); these are specified as wireframes.*

```
A · One next step            B · Areas (hue-coded)            C · Tonight (a slate of three)
┌────────────────────┐       ┌────────────────────┐           ┌────────────────────┐
│ Keşfet             │       │ Keşfet             │           │ Keşfet             │
│ ┌────────────────┐ │       │ [Sıradaki adım]    │           │ Bu akşam ne dersiniz?│
│ │ Sıradaki adım  │ │       │ ┌──┐┌──┐┌──┐┌──┐   │           │ ┌────┐┌────┐┌────┐ │
│ │ Aileler …  ★   │ │       │ │▇▇││▇▇││▇▇││▇▇│   │           │ │Hafif││Tam ││Biraz│ │
│ │ [Hemen oyna →] │ │       │ │İlt││Pr ││Ail││Br│   │           │ │ ... ││size││derin│ │
│ └────────────────┘ │       │ └──┘└──┘└──┘└──┘   │           │ │     ││göre││     │ │
│ Konular · Kısa …   │       │ hue per area, words │           │ └────┘└────┘└────┘ │
│ (as today, tidier) │       │ + stars underneath  │           │ Neden bu? · Daha az  │
└────────────────────┘       └────────────────────┘           └────────────────────┘
```

| | A | B | C |
|---|---|---|---|
| Idea | One focal next step; the rest as today but shorter | A grid of relationship areas in the `AtchaHue` family with stars; browse-first | A slate of three (comfort / standard / stretch) with a reason line |
| Strength | Lowest change; leans on the bond hero | Strongest scan speed; answers the colour-coding gap (Paired's advantage) | Makes the *choice* an explicit signal; fits the recommender (§30); no "feed" |
| Risk | Keşfet stays long (nine sections) | Becomes a catalogue; encourages browsing over doing | Needs the recommender; three choices can feel like homework |
| **Verdict** | **Keep as the base** | **Adopt the hue coding, not the grid** | **Adopt the slate inside the hero** (A + C) |

### 40.5 Biz as a story

A reordering, not a redesign: **names and day count → the month's Kartpostal (or its typographic v0) → Kartpostallarımız deck → Yaklaşan → links**. The hero couple remains but shrinks; the empty ~35% of the first screen becomes the card. The existing monthly hearts card **leaves the week page** and is replaced by the ritual.

### 40.6 Art plan

1. **Typographic Kartpostal v0** ships with A1 (no art).
2. **Pilot: 3 vignettes** (Kasım, Aralık, Ocak) in the Atölye wood-and-yarn language; judge on real devices.
3. If the pilot holds: 12 months × 2 themes (≈ 24 assets) + stamps, drawn **by calendar month and season, never by outcome**.
4. Keep the pair fixed (man + woman; **a brand decision to record, not to change here**) and let it *act* in the vignette — and, by owner decision 5(a), appear on every suitable screen, with at least as many assets as 1.0.9 (24 love scenes + 32 medallions + 2 portraits).
5. **Never** custom avatars, pets, mood-reactive characters.
6. Assets follow the original asset system (`ATCHA_1.1_ASSET_SYSTEM.md`): flat chroma-key backgrounds so every figure can be cut out; custom thread-line icons and paper-cut objects.

### 40.7 What the design must never do (the bright lines)

No score or total; no red/green on couples; no confetti; no count-ups; no "streak"; no "perfect month"; no partner-visible progress comparison; no crown or lock on safety, reveal, conversation or keepsake.

### 40.8 The 1.1 product hierarchy

Six layers, from the daily loop to the slowest memory. **Each layer has one job; only the last reads the others, and only from what the couple chose to put there.**

| Layer | Job | What lives here (b41 → 1.1) | Cadence |
|---|---|---|---|
| **1 · Core loop** | stay in touch cheaply and turn an answer into a conversation | Bugün (question → sealed reveal → "Bugünün sohbeti") and Konuş — *I5 puts the question first* | daily |
| **2 · Discovery** | offer the right next small thing | Keşfet: an **explainable** "Sıradaki adım" (I2), topics with `AtchaHue`, "Kısa bir şey" / "vaktiniz varsa", Journeys, date ideas, an optional "Bu akşam" slate | any time |
| **3 · Rituals** | do one meaningful thing on a rhythm | weekly game; **Bu Ay Biz** (A1); anniversary moments | weekly · monthly |
| **4 · Deep time** | mark long arcs | Zaman kapsülü, **Bizim yılımız** (the year of cards + a letter), long Journeys | quarterly · yearly |
| **5 · History** | keep the story | Geçmiş (photos, memories) and **Biz as a story** (I4): the Kartpostal deck, milestones | accumulating |
| **6 · Intelligence** | pick the next step from **explicit** signals only | rule-based, consented, explainable (§30); **Küçük jest** from stated wishes (A3); no inference, no labels | continuous, silent |

```
 answers + conversations ──► Discovery chooses the next small thing (from choices the couple made)
         ▲                                   │
         │                                   ▼
   Core loop (daily) ◄──── Rituals harvest the month's best ──► Kartpostal
         ▲                                   │
         └──────── Intelligence reads only what the couple chose to keep ◄── History · Deep time
```

**How they connect:** the core loop produces answers and conversations; discovery uses the couple's *own choices* to offer what comes next; the monthly ritual harvests the best of the month into a keepsake; deep time and history accumulate keepsakes; intelligence reads **only what the couple chose to put there** to propose the next step — which returns them to the core loop. **No layer scores the relationship.**

### 40.9 Screen architecture: do the five tabs remain correct?

**Verdict: yes, keep the five tabs (Bugün · Keşfet · Konuş · Geçmiş · Biz); change what is *inside* Keşfet and Biz.** Confidence **MEDIUM**.

| Option | Evidence | Verdict |
|---|---|---|
| **Keep five tabs; reorder Biz as a story; Keşfet = one next step + hue coding + optional slate** | Atcha's map mirrors Paired's (§8.2 point 1), so differentiation lives *inside* the tabs; the gap named in §10 is Biz, not the map | **Recommended** |
| Merge Geçmiş into Biz ("Biz" = story + photos; four tabs) | the Geçmiş/Biz boundary is blurry (mapping score 70, §11); but no usage evidence that the split hurts; a Biz that already holds a card deck may absorb it | **Revisit after one season of Kartpostal data** |
| A sixth tab for the monthly review | the review is occasional; a permanent tab would advertise it daily and invite pressure | **Reject** |
| Replace Keşfet by a "Tonight" feed | makes the *choice* the signal, but needs the recommender and risks a "feed" | **Adopt the slate inside the Keşfet hero**, not as a tab (§40.4) |
| Radical re-architecture (conversation as the home tab) | Atcha's own data says conversation is where value is (§27.7); no test of a different map exists | **Research further**; needs a prototype test with the cohort |

### 40.10 The design-freedom test (no sacred details, but no novelty for its own sake)

For 1.1 *nothing is sacred* — colours, cards, navigation, avatar strategy, type scale, illustration style. **Every major design recommendation must answer four questions:**

| Recommendation | What problem does it solve? | What evidence supports it? | Why is it better? | What do we lose? |
|---|---|---|---|---|
| **Biz as a story** (card first, deck) | Biz is a hub with ≈ 35% empty ground and no sense of a shared story (§10.1) | [A] renders; [P] Paired's Us is vanity stats; slow-time features unused [U] | it gives the empty space a meaning that *accumulates* | the quick-links hierarchy (they move lower) |
| **`AtchaHue` onto papers, rows and result headers** | Keşfet and results scan by luminance and prop; Paired's colour coding is faster (§10.6, −12) | [P] 9198–9202; [A] the hue system already exists | the same quiet family does more work, with a word or shape | some of the one-world calm; a contrast-test burden |
| **A scarce, authored vignette set** (12 × 2) used only on the card and year shelf *(superseded by owner decision 5(a), 26 Oct 2026: the pair appears on every suitable screen)* | the pair is repeated 3–5 times per flow (mascot wallpaper, §14) | [I] the Duolingo lesson: a character that *acts* beats one that is everywhere | scarcity makes the art special | asset cost and pipeline risk (§24.4) |
| **Keşfet: one next step + optional slate** | nine sections; a catalogue feel | [A] §10.1; [S] Hick; [P] Paired's catalogue of locked things | one focal action; the choice becomes a signal | breadth at a glance |
| **No custom avatars** | an avatar system would not improve the product | §16 | keeps the pair, the photos and the objects each in their job | self-expression |
| **Typographic Kartpostal first** | art is the scarcest resource | §24.4 | ships without art and still feels authored | the delight of a vignette until the pilot |
| **Calm reveal; no confetti** | the product must not reward speed | §26 | trust | a "wow" moment that games produce |

## 41. Figma concepts

**File:** *Atcha 1.1 — Product & Design Research (CONCEPTS, NOT IMPLEMENTED)* — `https://www.figma.com/design/GJpakTgk3p1Q7kDGqDkJrs` (a **new** file; no production design file was opened or changed). Every frame carries a **"CONCEPT — NOT IMPLEMENTED"** ribbon.

**What exists (page *B · Monthly review and Kartpostal*, section *01 Monthly review flow*):** eleven 390 × 844 frames in the app's real tokens (wine gradient, ivory/blush paper, Fraunces serif, Inter, the five-tab capsule):

| # | Frame | Shows |
|---|---|---|
| M1 | Closure + entry | the closure card with the new quiet line **"Bu Ay Biz hazır — 6 dakika, ayrı ayrı."** |
| M2 | Explainer | the four-step contract and the not-clinical line |
| M3 | Private heart item | five **words** (no numerals), "Neden bunu soruyoruz?", Atla, Bunu paylaşma |
| M4 | Open item | best moment, "yalnızca ikiniz de bitirince açılır" |
| M5 | One word | the single-word screen |
| M6 | ~~Private note~~ | removed by owner decision, 26 Oct 2026 — the Figma frame is out of date and is not to be built |
| M7 | Waiting | no countdown, no who-finished-first |
| M8 | Reveal | the word, two vantage-point lines with two markers each, no numbers |
| M9 | Choose a topic | two proposals, "Seçim sizin" *(the Figma frame still reads "Siz seçin")* |
| M10 | Conversation card | the steps and **Yaptık** *(the Figma frame still shows "Telefonları ters çevirin" and the pause rule; both were deleted by owner decision on 26 Oct 2026 — out of date)* |
| M11 | After the conversation | wish and offer, an optional line, **per-line consent for the Kartpostal** |

**Known mismatches with the final design (§23, written after these frames were built):** M3/M4 show step counters "3/8" and "1/8" from an earlier order — the final order places the **three anchor hearts first**, then appreciation, best moment, outside stress, one rotating item, one word; **M8 reads "Burası konuşmaya değer"**, which the final design replaces with **"Burada farklı yerlerde duruyorsunuz"** and removes the word "konuşmaya değer"; M6, M9 and M10 are superseded by the owner review (26 Oct 2026, see their rows); M11 wording is otherwise current.

**What could not be built, and why.** The Figma **Starter plan** allows **three pages** and the MCP **tool-call limit was reached** after about fourteen calls. The following are therefore specified in this document and in the wireframes above, **not in Figma**: the Kartpostal front/back and typographic v0, the Biz deck, the Year Book (§24, `K1–K5` were written and rolled back by the limit), the three Keşfet structures (§40.4), the recommendation surfaces (§30.5), Küçük jest (§32), the character and vignette system (§16, §40.6), the design-system extensions (§40.3), and the decision matrices (§36–§39, §42). Rebuilding those frames needs a plan with more pages and MCP calls, or a later session after the limit resets.


**What was created but left empty.** Page *A · Read me and decisions*, page *C · Explore, recommendation, safety, system* and section *02 Kartpostal and Biz shelf* exist as **empty placeholders**; nothing in them should be read as a design.

### 41.1 The requested Figma structure vs what exists

The brief asked for nine pages (00 Principles … 08 Alternative directions). The **Starter plan allows three**, so the structure was compressed, and the rest lives in documents and in a static concept board (`docs/release-1.1/concepts/ATCHA_1.1_CONCEPT_BOARD.html`, every block labelled **CONCEPT — NOT IMPLEMENTED**; it renders in any browser).

| Requested page | Where it is |
|---|---|
| 00 Principles | §40.2 (document) |
| 01 Current audit | §10–§16 (document); renders kept outside the repository |
| **02 Monthly review** | **Figma page B, section 01 (M1–M11)** and the concept board |
| 03 Recommendation / personalisation | concept board (the Keşfet slate, "Neden bu?", Küçük jest) and §30.5 |
| 04 Explore concepts | §40.4 wireframes and the concept board's slate |
| 05 Us / collection | concept board (Biz deck, Kartpostallarımız, Year Book) |
| 06 Avatar / character | §16.1 (roster) |
| 07 Badge / artifact | §24, §24.5 and the concept board's K1–K3 |
| 08 Alternative directions | §41.2 (evaluated on paper) |

### 41.2 Alternative directions, evaluated on paper

The brief asked for **2–3 meaningfully different directions** on the highest-impact uncertain surfaces, scored on one rubric. Because Figma stopped after the monthly flow, these are **wireframe- and mock-up-level judgements**: *visual quality is a prediction*, and **nothing has been tested with users**. Scores 1–5 (5 best); totals are unweighted and shown only to compare options *within a surface*.

**Keşfet** (wireframes in §40.4)

| Criterion | A · One next step | B · Areas (hue-coded grid) | C · Tonight (slate of three) |
|---|:-:|:-:|:-:|
| Clarity | 4 | 4 | 3 |
| Relationship value | 3 | 2 | 4 |
| HCI | 4 | 4 | 3 |
| Visual quality (predicted) | 3 | 4 | 3 |
| Brand fit | 5 | 3 | 4 |
| Novelty | 2 | 2 | 4 |
| Feasibility | 5 | 4 | 3 |
| Scalability | 4 | 3 | 4 |
| Accessibility | 4 | 3 | 4 |
| **Total / 45** | **34** | **29** | **32** |

**Recommendation:** **A as the base, C's slate inside the hero, B's hue coding but not its grid** (§40.4).

**Biz**

| Criterion | A · Hub (today) | B · Story-first (card + deck) | C · Photo-first (couple photo + timeline) |
|---|:-:|:-:|:-:|
| Clarity | 3 | 4 | 4 |
| Relationship value | 2 | 5 | 4 |
| HCI | 3 | 4 | 3 |
| Visual quality (predicted) | 3 | 4 | 4 |
| Brand fit | 3 | 5 | 3 |
| Novelty | 1 | 4 | 3 |
| Feasibility | 5 | 3 | 3 |
| Scalability | 3 | 4 | 3 |
| Accessibility | 4 | 4 | 3 |
| **Total / 45** | **27** | **37** | **30** |

**Recommendation:** **B** (I4); an optional couple photo on the hero is a per-device opt-in (§16.1).

**Kartpostal form** (§24.5)

| Criterion | Typographic v0 | Vignette card | Polaroid-style photo card | Medallion badge |
|---|:-:|:-:|:-:|:-:|
| Clarity | 5 | 4 | 4 | 4 |
| Relationship value | 4 | 5 | 4 | 2 |
| HCI | 4 | 4 | 4 | 4 |
| Visual quality (predicted) | 3 | 5 | 4 | 3 |
| Brand fit | 4 | 5 | 3 | 2 |
| Novelty | 2 | 4 | 3 | 2 |
| Feasibility | 5 | 2 | 3 | 4 |
| Scalability | 5 | 3 | 3 | 4 |
| Accessibility | 5 | 4 | 3 | 4 |
| **Total / 45** | **37** | **36** | **31** | **29** |

**Recommendation:** **typographic v0 now, the vignette card after the 3-vignette pilot** (§40.6); the medallion survives only as the corner stamp.

**Characters** (§16.1)

| Criterion | Custom avatars | Fixed pair as stage characters | Photos only | Objects only |
|---|:-:|:-:|:-:|:-:|
| Clarity | 3 | 4 | 5 | 4 |
| Relationship value | 2 | 4 | 4 | 3 |
| HCI | 3 | 4 | 4 | 4 |
| Visual quality (predicted) | 3 | 5 | 3 | 4 |
| Brand fit | 2 | 5 | 3 | 4 |
| Novelty | 3 | 3 | 2 | 3 |
| Feasibility | 1 | 4 | 5 | 4 |
| Scalability | 2 | 3 | 5 | 4 |
| Accessibility | 3 | 4 | 4 | 5 |
| **Total / 45** | **22** | **36** | **35** | **35** |

**Recommendation:** the **fixed pair for moments, the couple's photos for identity, objects where a figure would imply presence** — each in its own job; custom avatars score last. *(Owner decision 5(a), 26 Oct 2026, widens "for moments" to every suitable screen.)*

## 42. Prioritised roadmap

**Legend.** P0 = gate or hygiene that must precede any 1.1 feature · P1 = the 1.1.0 release · P2 = fast follow · **R** = research further · **X** = reject. Effort: S ≤ days · M ≈ 1–2 weeks · L > 2 weeks of focused work (an estimate for planning, not a commitment).

| Tier | Item | Depends on | Effort | Gate to ship |
|---|---|---|---|---|
| **P0** | **G1 Legal and clinical gate**: counsel on §33.6 Q1–Q5, Q8; clinician read of every monthly/R2 item | – | external | no A1 without it |
| **P0** | **H1 Harness repair + real-device release pass** (70+ failing screenshot states; build-41 on-device check) | – | S–M | gate for everything visual |
| **P0** | **I1a Controlling-behaviour framing** (the P0 slice of I1: content only — tag + healthy-norm follow-ups; never daily) | – | S | clinician spot-check |
| **P0** | **Data hygiene:** update `export_my_data()`; retention schedule; pack-class-only logging for sensitive packs; emit the declared-but-silent events; check quiet hours | – | M | counsel (retention) |
| **P0** | **M1 Design-partner cohort** (8 couples, 2 long-distance): recruit; one-page analysis plan | – | S (setup) | consent text in Turkish |
| **P0** | **I5 Bugün question-first** | – | S | outcome check on days both answered |
| **P1** | **A1 Bu Ay Biz** (full / light / new / long-distance variants; topic opt-ins; 37-item pool; typographic Kartpostal v0) | G1, events | L | cohort thresholds (§34.5) |
| **P1** | **I4 Biz as a story** (deck shelf; check-in leaves the week page) | A1 | M | – |
| **P1** | **I1 Content governance** (re-tag constructs; evidence links; `depth_ladder`; advisory-review slot; "Neden bunu soruyoruz?" tiers) | – | M | a reviewer **before** any "reviewed by" line |
| **P1** | **I2 Explainable next step** (reason codes; "Daha az göster"; "What Atcha uses"; exposure log) | I1 | M | counsel (profiling Q5) |
| **P2** | **A2 Kartpostal art**: 3-vignette pilot → full set | A1, art pilot | M–L | judge on device |
| **P2** | **A3 Küçük jest v1** (explicit wishes only) | A1 (≥ 1 month of wishes) | M | cohort feedback |
| **P2** | **Then vs now** (month 3, 6, 9, 12) | A1 | S | – |
| **P2** | **I6 Depth ladder and rebalance** (+ ~300 D3–D4 items; native-register pass) | I1, reviewer | L | clinician for D4 |
| **P2** | **I3 `AtchaHue` onto papers and rows** | – | S–M | contrast tests |
| **P2** | **Year Book export** (Atcha+) before 20 Dec | A2 | M | counsel (data) |
| **P2** | **A8 Share cards** (consented lines only) | A2, cohort | S–M | privacy review |
| **R** | Expert advisory board; Turkish psychometrics/outcome study (İDİ-4 licence); presence redesign (opt-in); ML recommender (≥ 1,000 couples); journeys; mood; "Aklımdasın"; **iOS push/widget** (owner decision); representation of the brand pair | – | – | – |
| **X** | The five do-not-build (§38) + messenger, voice/video, Günün karesi, hard paywall, ads in emotional actions | – | – | – |

**Sequencing logic.** (1) Gates and hygiene first — they are cheap and they protect everything after. (2) **A1 before A2/A3/Then-vs-now**: all three consume a month of data. (3) **I1 before I2**: an explanation is only as honest as the tags beneath it. (4) The Year Book needs A2 and **must land before the 20 Dec–15 Jan window** to be testable; if not, defer a year.

*Rows for A4 and A5 removed after owner review (26 Oct 2026); other rows unchanged.*

### 42.1 Build order and the risky dependencies

**Recommended order** (foundation → content → ritual → surfaces → intelligence → measurement), *only if the gates pass*:

1. **Foundation (P0):** the legal and clinical gate (G1); the screenshot-harness repair and a real-device pass (H1); data hygiene (`export_my_data`, retention, quiet hours, the silent events); the design-partner cohort and its analysis plan (M1); **I5** (Bugün question-first) as the first visible win.
2. **Content model:** the re-tag and the healthy-norm pass (I1a, then I1); the 37-item monthly pool read by a clinician and two native readers; the `depth_ladder` field.
3. **The monthly ritual:** **A1** with a typographic Kartpostal v0, once G1 has passed.
4. **Surfaces that consume a month of data:** I4 (Biz as a story), A2's art pilot, **A3** (needs one month of wishes), Then vs now.
5. **Personalisation:** I2 (the explainable next step) **after** I1 — an explanation is only as honest as the tags beneath it; the "Bu akşam" slate only after I2 is measured.
6. **Analytics throughout** (not last): the events of §34.3 and §34.8 must be live *before* the cohort starts, or the cohort is wasted.

**The risky dependencies, in order of damage:**

| Risk | Why it is dangerous | Mitigation |
|---|---|---|
| **A1 without the legal/clinical gate** | an unsafe item or a KVKK breach on the most sensitive feature | hard gate; no ship without it |
| **A1 before measurement is live** | a ritual with no evidence of whether it works | the analysis plan is written *before* the cohort; events emitted and read |
| **I2 before I1** | explaining a recommendation with mis-labelled tags is dishonest | I1 first |
| **A3 before a month of A1 data** | nothing to build wishes from; temptation to infer | wait; explicit wishes only |
| **Art before the pilot** | 24 assets on a fragile pipeline | typographic v0 first; 3-vignette pilot |
| **Harness still red** | the next change regresses silently | H1 is a gate for everything visual |
| **One-builder QA and one couple of evidence** | every result is a hypothesis | recruit outside the builder's circle |

## 43. The 1.1 release thesis

> **1.1 is the release where Atcha stops being a daily game and becomes the place a couple keeps their story — and it does that by giving two people a reason to talk.**
> One month, eight private minutes, one conversation the app invites them to have, and a card they keep.

**In one paragraph.** Atcha 1.1 gives a couple what no activity-counting app can: **a month, and then a story**. Once a month the app asks each of them — privately, in eight short screens — how the month felt, shows the two answers side by side as *two vantage points* rather than a verdict, proposes one thing to talk about, and then **invites them to talk about it**. When both have talked, it makes a postcard out of their own words and a small promise, and keeps it with the others in Biz. Around that one idea sit the things that make it honest: content that says what it does and does not know, and a next-step suggestion that can say *why*. It adds no score, no streak that can be lost and no guilt, and it does not pretend to have more evidence than it has.

**Three strategic pillars.**

| Pillar | What it means | What delivers it |
|---|---|---|
| **1 · Meaning over activity** | the most important moment is a conversation between the two of them and ends in something kept | A1 Bu Ay Biz, A3 Küçük jest v1, I5 question-first |
| **2 · A story that is theirs** | months accumulate into a keepsake that is free to keep and export | A2 Kartpostal, I4 Biz as a story, the year book |
| **3 · Honest care** | private by construction, no score, no guilt, authority only when real | I1 governance, I2 explainable next step, the gates |

Four sentences the release must be able to defend: (1) *It is the only couples app whose most important moment is a conversation the two of them have — the app only invites it.* (2) *It never scores a relationship, never guilts a missed day, never holds a couple's history hostage.* (3) *It tells you why it asks — and says what it does not know.* (4) *It is made for Turkish couples, in their words.*

## 44. Definition of done

**A feature is done only if every gate in its row passes.** Gates are verifiable by someone other than the builder.

| Gate | A1 Bu Ay Biz | I1 Governance | I2 Explainable step | All |
|---|---|---|---|---|
| **Legal/clinical sign-off** recorded (counsel, clinician) | ✔ | ✔ (reviewer named, scope stated) | ✔ (profiling) | – |
| **No-score / no-guilt audit**: no total, average, red/green, streak, loss copy, "who first", timer; reviewed screen by screen | ✔ | – | ✔ | ✔ |
| **Privacy audit**: no content in events; sensitive packs pack-class-only; retention defined; export current | ✔ | – | ✔ | ✔ |
| **Content audit**: Turkish native read by ≥ 2 readers aged 18–30; MQM-lite sample; R2 items clinician-read; evidence claims item-level | ✔ | ✔ | – | – |
| **Real-device pass** (iPhone small + a low-end Android; **both themes; 7 languages; 2× text; reduced motion**) with the repaired screenshot harness green | ✔ | – | ✔ | ✔ |
| **Performance**: raster median ≤ 4 ms on the profile device; no slow frames scrolling Bugün/Biz | ✔ | – | ✔ | ✔ |
| **Notifications**: ≤ 2 content-free pushes per window; inside the existing budget; quiet-hours behaviour defined | ✔ | – | – | ✔ |
| **Measurement live**: events emitted, dashboards read, guardrails defined (§34); analysis plan written *before* the cohort | ✔ | – | ✔ | ✔ |
| **Cohort thresholds** (8 couples): ≥ 6 complete; ≥ 5 both tap Yaptık; ≥ 5 say it was worth having; **0 report harm**; ≥ 4 reopen a card | ✔ | – | – | – |
| **Honest copy**: no "uzman onaylı", no percentages, no attachment labels; the §33.5 blocklist passes | ✔ | ✔ | ✔ | ✔ |
| **Rollback**: a feature flag per couple; the review can be switched off without data loss | ✔ | – | ✔ | ✔ |

*Rows for A4 and A5 removed after owner review (26 Oct 2026); other rows unchanged. (In this table: the A4 column.)*

**The release is done when** every P0 gate has passed, A1 has passed its row, the cohort thresholds were met, the screenshot harness and an on-device pass are green, and the PM has reviewed the §43 sentences against the build in hand.

## 45. Sources and verification

**How to read this section.** Every source used in this document is listed here, grouped by kind. Three different things are called "verified", and they are not the same:

- **✔ (identity).** The DOI was resolved in Crossref in this phase (26 Oct 2026) and returned a work whose first author and year match the in-text citation. This proves the paper **exists and is the one cited**; it does **not** prove that every sentence attributed to it is correct. Effect sizes quoted in this document come from abstracts or full texts that the research passes read (§3); the 18 core science references that were only bibliographically checked are leaned on only for what their titles state.
- **(ledger).** One of the **44** sources in Atcha's own production `evidence_sources` table (grade A 5 · B 33 · C 6), read-only on 26 Oct 2026. All 44 DOIs resolve to the cited work. This verifies the ledger's **citations**; whether its one-line "shows / limits" summaries are faithful was only spot-checked.
- **[W] / [T] (page or text read).** An official page, statute or store listing was opened on 26 Oct 2026 (or the date given). Press coverage of a survey is marked as such; a PDF that could not be read is cited through the bulletin or journalism that reports it.

**Not verified, by design:** nothing here was reviewed by a lawyer, clinician, or domain expert; Tier-4 pages (forums, store reviews, vendor blogs) are used for vocabulary and complaints only, never for prevalence; competitor-stated percentages are the competitor's claim.

### 45.1 Peer-reviewed and scholarly works (143, all ✔; 44 of them are the production ledger)

Alphabetical by first author. Formatting is generated from Crossref metadata (print year where Crossref has one).

- Acevedo, B.P., Aron, A. (2009). Does a Long-Term Relationship Kill Romantic Love? *Review of General Psychology* 13(1):59-65. https://doi.org/10.1037/a0014226 ✔ *(ledger)*
- Agnew, C.R., Van Lange, P.A.M., Rusbult, C.E., Langston, C.A. (1998). Cognitive interdependence: Commitment and the mental representation of close relationships. *Journal of Personality and Social Psychology* 74(4):939-954. https://doi.org/10.1037/0022-3514.74.4.939 ✔ *(ledger)*
- Aicken, C., Gabb, J., Di Martino, S., Witney, T., Lucassen, M. (2025). Exploring the Potential of a Digital Intervention to Enhance Couple Relationships (the Paired App): Mixed Methods Evaluation. *JMIR mHealth and uHealth* 13:e55433. https://doi.org/10.2196/55433 ✔
- Alea, N., Bluck, S. (2007). I'll keep you in mind: the intimacy function of autobiographical memory. *Applied Cognitive Psychology* 21(8):1091-1111. https://doi.org/10.1002/acp.1316 ✔ *(ledger)*
- Algoe, S.B., Gable, S.L., Maisel, N.C. (2010). It's the little things: Everyday gratitude as a booster shot for romantic relationships. *Personal Relationships* 17(2):217-233. https://doi.org/10.1111/j.1475-6811.2010.01273.x ✔ *(ledger)*
- Algoe, S.B. (2012). Find, Remind, and Bind: The Functions of Gratitude in Everyday Relationships. *Social and Personality Psychology Compass* 6(6):455-469. https://doi.org/10.1111/j.1751-9004.2012.00439.x ✔ *(ledger)*
- Algoe, S.B., Kurtz, L.E., Hilaire, N.M. (2016). Putting the “You” in “Thank You”. *Social Psychological and Personality Science* 7(7):658-666. https://doi.org/10.1177/1948550616651681 ✔
- Anayurt, A., Yalçın, İ. (2025). Turkish Adaptation of Relationship Quality Scale: Validity and Reliability Study. *Psikiyatride Güncel Yaklaşımlar* 17(Supplement 1):167-177. https://doi.org/10.18863/pgy.1651950 ✔
- Aron, A., Melinat, E., Aron, E.N., Vallone, R.D., Bator, R.J. (1997). The Experimental Generation of Interpersonal Closeness: A Procedure and Some Preliminary Findings. *Personality and Social Psychology Bulletin* 23(4):363-377. https://doi.org/10.1177/0146167297234003 ✔ *(ledger)*
- Aron, A., Norman, C.C., Aron, E.N., McKenna, C., Heyman, R.E. (2000). Couples' shared participation in novel and arousing activities and experienced relationship quality. *Journal of Personality and Social Psychology* 78(2):273-284. https://doi.org/10.1037/0022-3514.78.2.273 ✔ *(ledger)*
- Aulagnon, R., Cristia, J., Cueto, S., Malamud, O. (2025). Streaks to Success? The Effects of Highlighting Streaks on Student Effort and Learning.  https://doi.org/10.3386/w34173 ✔
- Aune, K.S., Wong, N.C.H. (2002). Antecedents and Consequences of Adult Play in Romantic Relationships. *Personal Relationships* 9(3):279-286. https://doi.org/10.1111/1475-6811.00019 ✔ *(ledger)*
- Baumel, A., Muench, F., Edan, S., Kane, J.M. (2019). Objective User Engagement With Mental Health Apps: Systematic Search and Panel-Based Usage Analysis. *Journal of Medical Internet Research* 21(9):e14567. https://doi.org/10.2196/14567 ✔
- Berdichevsky, D., Neuenschwander, E. (1999). Toward an ethics of persuasive technology. *Communications of the ACM* 42(5):51-58. https://doi.org/10.1145/301353.301410 ✔
- Bodenmann, G. (2005). Dyadic Coping and Its Significance for Marital Functioning. *Couples coping with stress: Emerging perspectives on dyadic coping.* :33-49. https://doi.org/10.1037/11031-002 ✔
- Bolger, N., Zuckerman, A., Kessler, R.C. (2000). Invisible support and adjustment to stress. *Journal of Personality and Social Psychology* 79(6):953-961. https://doi.org/10.1037/0022-3514.79.6.953 ✔
- Bryant, C.M., Conger, R.D., Meehan, J.M. (2001). The Influence of In‐Laws on Change in Marital Success. *Journal of Marriage and Family* 63(3):614-626. https://doi.org/10.1111/j.1741-3737.2001.00614.x ✔ *(ledger)*
- Button, K.S., Ioannidis, J.P.A., Mokrysz, C., Nosek, B.A., Flint, J., Robinson, E.S.J., et al. (2013). Power failure: why small sample size undermines the reliability of neuroscience. *Nature Reviews Neuroscience* 14(5):365-376. https://doi.org/10.1038/nrn3475 ✔
- Byers, E.S. (2005). Relationship satisfaction and sexual satisfaction: A longitudinal study of individuals in long‐term relationships. *The Journal of Sex Research* 42(2):113-118. https://doi.org/10.1080/00224490509552264 ✔ *(ledger)*
- Carlson, D.L., Miller, A.J., Sassler, S., Hanson, S. (2016). The Gendered Division of Housework and Couples' Sexual Relationships: A Reexamination. *Journal of Marriage and Family* 78(4):975-995. https://doi.org/10.1111/jomf.12313 ✔ *(ledger)*
- Çelik, E. (2014). Adaptation of Relationship Assessment Scale to Turkish Culture: Study of Validity and Reliability. *International Journal of Psychology and Educational Studies* 1(1):1-7. https://doi.org/10.17220/ijpes.2014.01.001 ✔
- Cevheroğlu, B.A., Tutarel-Kışlak, Ş. (2023). Spouse and mother-in-law rejection and marital adjustment of Turkish women with child and adult marriage. *Journal of Social and Personal Relationships* 40(5):1554-1578. https://doi.org/10.1177/02654075221129833 ✔
- Collins, N.L., Miller, L.C. (1994). Self-disclosure and liking: A meta-analytic review. *Psychological Bulletin* 116(3):457-475. https://doi.org/10.1037/0033-2909.116.3.457 ✔ *(ledger)*
- Cordova, J.V., Fleming, C.J.E., Morrill, M.I., Hawrilenko, M., Sollenberger, J.W., Harp, A.G., et al. (2014). The Marriage Checkup: A randomized controlled trial of annual relationship health checkups. *Journal of Consulting and Clinical Psychology* 82(4):592-604. https://doi.org/10.1037/a0037097 ✔
- Crespo, C., Davide, I.N., Costa, M.E., Fletcher, G.J.O. (2008). Family rituals in married couples: Links with attachment, relationship quality, and closeness. *Personal Relationships* 15(2):191-203. https://doi.org/10.1111/j.1475-6811.2008.00193.x ✔ *(ledger)*
- Crystal Jiang, L., Hancock, J.T. (2013). Absence Makes the Communication Grow Fonder: Geographic Separation, Interpersonal Media, and Intimacy in Dating Relationships. *Journal of Communication* 63(3):556-577. https://doi.org/10.1111/jcom.12029 ✔ *(ledger)*
- Dai, H., Milkman, K.L., Riis, J. (2014). The Fresh Start Effect: Temporal Landmarks Motivate Aspirational Behavior. *Management Science* 60(10):2563-2582. https://doi.org/10.1287/mnsc.2014.1901 ✔
- Dandurand, C., Lafontaine, M.F. (2014). Jealousy and Couple Satisfaction: A Romantic Attachment Perspective. *Marriage &amp; Family Review* 50(2):154-173. https://doi.org/10.1080/01494929.2013.879549 ✔ *(ledger)*
- Deci, E.L., Koestner, R., Ryan, R.M. (1999). A meta-analytic review of experiments examining the effects of extrinsic rewards on intrinsic motivation. *Psychological Bulletin* 125(6):627-668. https://doi.org/10.1037/0033-2909.125.6.627 ✔
- Dew, J., Britt, S., Huston, S. (2012). Examining the Relationship Between Financial Issues and Divorce. *Family Relations* 61(4):615-628. https://doi.org/10.1111/j.1741-3729.2012.00715.x ✔ *(ledger)*
- Doss, B.D., Cicila, L.N., Georgia, E.J., Roddy, M.K., Nowlan, K.M., Benson, L.A., et al. (2016). A randomized controlled trial of the web-based OurRelationship program: Effects on relationship and individual functioning. *Journal of Consulting and Clinical Psychology* 84(4):285-296. https://doi.org/10.1037/ccp0000063 ✔ *(ledger)*
- Doss, B.D., Roddy, M.K., Wiebe, S.A., Johnson, S.M. (2022). A review of the research during 2010–2019 on evidence‐based treatments for couple relationship distress. *Journal of Marital and Family Therapy* 48(1):283-306. https://doi.org/10.1111/jmft.12552 ✔
- Driver, J.L., Gottman, J.M. (2004). Daily Marital Interactions and Positive Affect During Marital Conflict Among Newlywed Couples. *Family Process* 43(3):301-314. https://doi.org/10.1111/j.1545-5300.2004.00024.x ✔ *(ledger)*
- Dyrenforth, P.S., Kashy, D.A., Donnellan, M.B., Lucas, R.E. (2010). Predicting relationship and life satisfaction from personality in nationally representative samples from three countries: The relative importance of actor, partner, and similarity effects. *Journal of Personality and Social Psychology* 99(4):690-702. https://doi.org/10.1037/a0020385 ✔
- Eyal, T., Steffel, M., Epley, N. (2018). Perspective mistaking: Accurately understanding the mind of another requires getting perspective, not taking perspective. *Journal of Personality and Social Psychology* 114(4):547-571. https://doi.org/10.1037/pspa0000115 ✔
- F&inodot;ş&inodot;loğlu, H., Demir, A. (2000). Brief Report. Applicability of the Dyadic Adjustment Scale for Measurement of Marital Quality with Turkish Couples. *European Journal of Psychological Assessment* 16(3):214-218. https://doi.org/10.1027//1015-5759.16.3.214 ✔
- Falconier, M.K., Jackson, J.B., Hilpert, P., Bodenmann, G. (2015). Dyadic coping and relationship satisfaction: A meta-analysis. *Clinical Psychology Review* 42:28-46. https://doi.org/10.1016/j.cpr.2015.07.002 ✔
- Feeney, B.C. (2004). A Secure Base: Responsive Support of Goal Strivings and Exploration in Adult Intimate Relationships. *Journal of Personality and Social Psychology* 87(5):631-648. https://doi.org/10.1037/0022-3514.87.5.631 ✔ *(ledger)*
- Ferrari Dacrema, M., Cremonesi, P., Jannach, D. (2019). Are we really making much progress? A worrying analysis of recent neural recommendation approaches. *Proceedings of the 13th ACM Conference on Recommender Systems* :101-109. https://doi.org/10.1145/3298689.3347058 ✔
- Fiese, B.H., Tomcho, T.J., Douglas, M., Josephs, K., Poltrock, S., Baker, T. (2002). A review of 50 years of research on naturally occurring family routines and rituals: Cause for celebration? *Journal of Family Psychology* 16(4):381-390. https://doi.org/10.1037/0893-3200.16.4.381 ✔ *(ledger)*
- Fincham, F.D., Beach, S.R.H., Davila, J. (2004). Forgiveness and Conflict Resolution in Marriage. *Journal of Family Psychology* 18(1):72-81. https://doi.org/10.1037/0893-3200.18.1.72 ✔ *(ledger)*
- Finkel, E.J., Slotter, E.B., Luchies, L.B., Walton, G.M., Gross, J.J. (2013). A Brief Intervention to Promote Conflict Reappraisal Preserves Marital Quality Over Time. *Psychological Science* 24(8):1595-1601. https://doi.org/10.1177/0956797612474938 ✔
- Fitz, N., Kushlev, K., Jagannathan, R., Lewis, T., Paliwal, D., Ariely, D. (2019). Batching smartphone notifications can improve well-being. *Computers in Human Behavior* 101:84-94. https://doi.org/10.1016/j.chb.2019.07.016 ✔
- Fletcher, G.J.O., Kerr, P.S.G. (2010). Through the eyes of love: Reality and illusion in intimate relationships. *Psychological Bulletin* 136(4):627-658. https://doi.org/10.1037/a0019792 ✔
- Freed, D., Palmer, J., Minchala, D., Levy, K., Ristenpart, T., Dell, N. (2018). “A Stalker's Paradise”. *Proceedings of the 2018 CHI Conference on Human Factors in Computing Systems* :1-13. https://doi.org/10.1145/3173574.3174241 ✔
- Funk, J.L., Rogge, R.D. (2007). Testing the ruler with item response theory: Increasing precision of measurement for relationship satisfaction with the Couples Satisfaction Index. *Journal of Family Psychology* 21(4):572-583. https://doi.org/10.1037/0893-3200.21.4.572 ✔
- Gable, S.L., Reis, H.T., Impett, E.A., Asher, E.R. (2004). What Do You Do When Things Go Right? The Intrapersonal and Interpersonal Benefits of Sharing Positive Events. *Journal of Personality and Social Psychology* 87(2):228-245. https://doi.org/10.1037/0022-3514.87.2.228 ✔ *(ledger)*
- Gable, S.L., Reis, H.T. (2010). Good News! Capitalizing on Positive Events in an Interpersonal Context. *Advances in Experimental Social Psychology* :195-257. https://doi.org/10.1016/s0065-2601(10)42004-3 ✔
- Gaunt, R. (2006). Couple Similarity and Marital Satisfaction: Are Similar Spouses Happier? *Journal of Personality* 74(5):1401-1420. https://doi.org/10.1111/j.1467-6494.2006.00414.x ✔ *(ledger)*
- Gelman, A., Carlin, J. (2014). Beyond Power Calculations. *Perspectives on Psychological Science* 9(6):641-651. https://doi.org/10.1177/1745691614551642 ✔
- Girme, Y.U., Overall, N.C., Faingataa, S. (2014). “Date nights” take two: The maintenance function of shared relationship activities. *Personal Relationships* 21(1):125-149. https://doi.org/10.1111/pere.12020 ✔
- Gollwitzer, P.M., Sheeran, P. (2006). Implementation Intentions and Goal Achievement: A Meta‐analysis of Effects and Processes. *Advances in Experimental Social Psychology* :69-119. https://doi.org/10.1016/s0065-2601(06)38002-1 ✔
- Gordon, A.M., Impett, E.A., Kogan, A., Oveis, C., Keltner, D. (2012). To have and to hold: Gratitude promotes relationship maintenance in intimate bonds. *Journal of Personality and Social Psychology* 103(2):257-274. https://doi.org/10.1037/a0028723 ✔ *(ledger)*
- Gottman, J.M., Levenson, R.W. (1992). Marital processes predictive of later dissolution: Behavior, physiology, and health. *Journal of Personality and Social Psychology* 63(2):221-233. https://doi.org/10.1037/0022-3514.63.2.221 ✔
- Gottman, J.M., Coan, J., Carrere, S., Swanson, C. (1998). Predicting Marital Happiness and Stability from Newlywed Interactions. *Journal of Marriage and the Family* 60(1):5. https://doi.org/10.2307/353438 ✔ *(ledger)*
- Gottman, J.M., Tabares, A. (2018). The Effects of Briefly Interrupting Marital Conflict. *Journal of Marital and Family Therapy* 44(1):61-72. https://doi.org/10.1111/jmft.12243 ✔
- Guvensoy, I., Erdem, G. (2023). The effects of ideal standards and parental approval on mate choice among emerging adults. *Journal of Social and Personal Relationships* 40(1):174-200. https://doi.org/10.1177/02654075221114029 ✔
- Halford, W.K., Rahimullah, R.H., Wilson, K.L., Occhipinti, S., Busby, D.M., Larson, J. (2017). Four year effects of couple relationship education on low and high satisfaction couples: A randomized clinical trial. *Journal of Consulting and Clinical Psychology* 85(5):495-507. https://doi.org/10.1037/ccp0000181 ✔
- Hansen, P.G., Jespersen, A.M. (2013). Nudge and the Manipulation of Choice. *European Journal of Risk Regulation* 4(1):3-28. https://doi.org/10.1017/s1867299x00002762 ✔
- Hanus, M.D., Fox, J. (2015). Assessing the effects of gamification in the classroom: A longitudinal study on intrinsic motivation, social comparison, satisfaction, effort, and academic performance. *Computers &amp; Education* 80:152-161. https://doi.org/10.1016/j.compedu.2014.08.019 ✔
- Harzing, A.W. (2006). Response Styles in Cross-national Survey Research. *International Journal of Cross Cultural Management* 6(2):243-266. https://doi.org/10.1177/1470595806066332 ✔
- Hawkins, A.J., Erickson, S.E. (2015). Is couple and relationship education effective for lower income participants? A meta-analytic study. *Journal of Family Psychology* 29(1):59-68. https://doi.org/10.1037/fam0000045 ✔
- Hazan, C., Shaver, P. (1987). Romantic love conceptualized as an attachment process. *Journal of Personality and Social Psychology* 52(3):511-524. https://doi.org/10.1037/0022-3514.52.3.511 ✔ *(ledger)*
- Hendrick, S.S. (1988). A Generic Measure of Relationship Satisfaction. *Journal of Marriage and the Family* 50(1):93. https://doi.org/10.2307/352430 ✔
- Heyman, R.E., Slep, A.M.S. (2001). The Hazards of Predicting Divorce Without Crossvalidation. *Journal of Marriage and Family* 63(2):473-479. https://doi.org/10.1111/j.1741-3737.2001.00473.x ✔
- Hohenstein, J., Kizilcec, R.F., DiFranzo, D., Aghajari, Z., Mieczkowski, H., Levy, K., et al. (2023). Artificial intelligence in communication impacts language and social relationships. *Scientific Reports* 13(1). https://doi.org/10.1038/s41598-023-30938-9 ✔
- Huang, K., Yeomans, M., Brooks, A.W., Minson, J., Gino, F. (2017). It doesn’t hurt to ask: Question-asking increases liking. *Journal of Personality and Social Psychology* 113(3):430-452. https://doi.org/10.1037/pspi0000097 ✔
- Huang, Q., Yao, S. (2024). No response? Chronemic expectancy violation and relational turbulence in technologically-mediated romantic relational conflict. *Journal of Social and Personal Relationships* 41(5):1183-1206. https://doi.org/10.1177/02654075231213824 ✔
- Impett, E.A., Park, H.G., Muise, A. (2024). Popular Psychology Through a Scientific Lens: Evaluating Love Languages From a Relationship Science Perspective. *Current Directions in Psychological Science* 33(2):87-92. https://doi.org/10.1177/09637214231217663 ✔
- Işık, E., Özbiler, Ş., Schweer-Collins, M.L., Rodríguez-González, M. (2020). Differentiation of Self Predicts Life Satisfaction through Marital Adjustment. *The American Journal of Family Therapy* 48(3):235-249. https://doi.org/10.1080/01926187.2020.1732248 ✔
- Joel, S., Eastwick, P.W., Finkel, E.J. (2017). Is Romantic Desire Predictable? Machine Learning Applied to Initial Romantic Attraction. *Psychological Science* 28(10):1478-1489. https://doi.org/10.1177/0956797617714580 ✔
- Joel, S., Eastwick, P.W., Allison, C.J., Arriaga, X.B., Baker, Z.G., Bar-Kalifa, E., et al. (2020). Machine learning uncovers the most robust self-report predictors of relationship quality across 43 longitudinal couples studies. *Proceedings of the National Academy of Sciences* 117(32):19061-19071. https://doi.org/10.1073/pnas.1917036117 ✔
- Kagitcibasi, C., Ataca, B. (2005). Value of Children and Family Change: A Three‐Decade Portrait From Turkey. *Applied Psychology* 54(3):317-337. https://doi.org/10.1111/j.1464-0597.2005.00213.x ✔
- Kahneman, D., Fredrickson, B.L., Schreiber, C.A., Redelmeier, D.A. (1993). When More Pain Is Preferred to Less: Adding a Better End. *Psychological Science* 4(6):401-405. https://doi.org/10.1111/j.1467-9280.1993.tb00589.x ✔
- Karaman, N., Alagöz, R., Fi̇dan, A. (2022). TÜRKİYE’DE CİNSİYET ROLLERİ, DİN, VE EŞCİNSELLİK VE EVLİLİK ÖNCESİ CİNSEL İLİŞKİYE KARŞI TUTUMLAR. *Pamukkale University Journal of Social Sciences Institute*. https://doi.org/10.30794/pausbed.1019296 ✔
- Kardas, M., Kumar, A., Epley, N. (2022). Overly shallow?: Miscalibrated expectations create a barrier to deeper conversation. *Journal of Personality and Social Psychology* 122(3):367-398. https://doi.org/10.1037/pspa0000281 ✔
- Karney, B.R., Bradbury, T.N. (1995). The longitudinal course of marital quality and stability: A review of theory, methods, and research. *Psychological Bulletin* 118(1):3-34. https://doi.org/10.1037//0033-2909.118.1.3 ✔ *(ledger)*
- Karney, B.R., Coombs, R.H. (2000). Memory Bias in Long-Term Close Relationships: Consistency or Improvement? *Personality and Social Psychology Bulletin* 26(8):959-970. https://doi.org/10.1177/01461672002610006 ✔
- Kashdan, T.B., Roberts, J.E. (2004). Trait and State Curiosity in the Genesis of Intimacy: Differentiation From Related Constructs. *Journal of Social and Clinical Psychology* 23(6):792-816. https://doi.org/10.1521/jscp.23.6.792.54800 ✔ *(ledger)*
- Kernová, L., Halamová, J., Deriglazov, D. (2025). Effectiveness of digital interventions on relationship satisfaction among couples: a systematic review and meta-analysis. *BMC Psychology* 13(1). https://doi.org/10.1186/s40359-025-03444-y ✔ *(ledger)*
- Kim, T.W., Werbach, K. (2016). More than just a game: ethical issues in gamification. *Ethics and Information Technology* 18(2):157-173. https://doi.org/10.1007/s10676-016-9401-5 ✔
- Kim, T., Barasz, K., John, L.K. (2019). Why Am I Seeing This Ad? The Effect of Ad Transparency on Ad Effectiveness. *Journal of Consumer Research* 45(5):906-932. https://doi.org/10.1093/jcr/ucy039 ✔
- Kluver, D., Konstan, J.A. (2014). Evaluating recommender behavior for new users. *Proceedings of the 8th ACM Conference on Recommender systems* :121-128. https://doi.org/10.1145/2645710.2645742 ✔
- Koo, M., Dai, H., Song, C.E. (2019). How Anticipated Temporal Landmarks Undermine Motivation for Continued Goal Pursuit. *Academy of Management Proceedings* 2019(1):11222. https://doi.org/10.5465/ambpp.2019.11222abstract ✔
- Koo, M., Dai, H., Mai, K.M., Song, C.E. (2020). Anticipated temporal landmarks undermine motivation for continued goal pursuit. *Organizational Behavior and Human Decision Processes* 161:142-157. https://doi.org/10.1016/j.obhdp.2020.06.002 ✔
- Kosinski, M., Stillwell, D., Graepel, T. (2013). Private traits and attributes are predictable from digital records of human behavior. *Proceedings of the National Academy of Sciences* 110(15):5802-5805. https://doi.org/10.1073/pnas.1218772110 ✔
- Kumar, A., Epley, N. (2023). A little good goes an unexpectedly long way: Underestimating the positive impact of kindness on recipients. *Journal of Experimental Psychology: General* 152(1):236-252. https://doi.org/10.1037/xge0001271 ✔
- Kumashiro, M., Rusbult, C.E., Finkel, E.J. (2008). Navigating personal and relational concerns: The quest for equilibrium. *Journal of Personality and Social Psychology* 95(1):94-110. https://doi.org/10.1037/0022-3514.95.1.94 ✔ *(ledger)*
- Lally, P., van Jaarsveld, C.H.M., Potts, H.W.W., Wardle, J. (2010). How are habits formed: Modelling habit formation in the real world. *European Journal of Social Psychology* 40(6):998-1009. https://doi.org/10.1002/ejsp.674 ✔
- Laurenceau, J.P., Barrett, L.F., Pietromonaco, P.R. (1998). Intimacy as an interpersonal process: The importance of self-disclosure, partner disclosure, and perceived partner responsiveness in interpersonal exchanges. *Journal of Personality and Social Psychology* 74(5):1238-1251. https://doi.org/10.1037/0022-3514.74.5.1238 ✔ *(ledger)*
- Le, Y., Roddy, M.K., Rothman, K., Salivar, E.G., Guttman, S., Doss, B.D. (2023). A randomized controlled trial of the online OurRelationship program with varying levels of coach support. *Internet Interventions* 34:100661. https://doi.org/10.1016/j.invent.2023.100661 ✔
- Lemay, E.P., Clark, M.S., Feeney, B.C. (2007). Projection of responsiveness to needs and the construction of satisfying communal relationships. *Journal of Personality and Social Psychology* 92(5):834-853. https://doi.org/10.1037/0022-3514.92.5.834 ✔
- Lemay, E.P., Clark, M.S. (2008). "Walking on eggshells": How expressing relationship insecurities perpetuates them. *Journal of Personality and Social Psychology* 95(2):420-441. https://doi.org/10.1037/0022-3514.95.2.420 ✔
- Lorenz, J., Rauhut, H., Schweitzer, F., Helbing, D. (2011). How social influence can undermine the wisdom of crowd effect. *Proceedings of the National Academy of Sciences* 108(22):9020-9025. https://doi.org/10.1073/pnas.1008636108 ✔
- Lustria, M.L.A., Noar, S.M., Cortese, J., Van Stee, S.K., Glueckauf, R.L., Lee, J. (2013). A Meta-Analysis of Web-Delivered Tailored Health Behavior Change Interventions. *Journal of Health Communication* 18(9):1039-1069. https://doi.org/10.1080/10810730.2013.768727 ✔
- Maisel, N.C., Gable, S.L. (2009). The Paradox of Received Social Support. *Psychological Science* 20(8):928-932. https://doi.org/10.1111/j.1467-9280.2009.02388.x ✔ *(ledger)*
- Mallory, A.B. (2022). Dimensions of couples’ sexual communication, relationship satisfaction, and sexual satisfaction: A meta-analysis. *Journal of Family Psychology* 36(3):358-371. https://doi.org/10.1037/fam0000946 ✔ *(ledger)*
- Mazeas, A., Duclos, M., Pereira, B., Chalabaev, A. (2022). Evaluating the Effectiveness of Gamification on Physical Activity: Systematic Review and Meta-analysis of Randomized Controlled Trials. *Journal of Medical Internet Research* 24(1):e26779. https://doi.org/10.2196/26779 ✔
- McNulty, J.K., Russell, V.M. (2010). When “negative” behaviors are positive: A contextual analysis of the long-term effects of problem-solving behaviors on changes in relationship satisfaction. *Journal of Personality and Social Psychology* 98(4):587-604. https://doi.org/10.1037/a0017479 ✔
- Mekler, E.D., Brühlmann, F., Tuch, A.N., Opwis, K. (2017). Towards understanding the effects of individual gamification elements on intrinsic motivation and performance. *Computers in Human Behavior* 71:525-534. https://doi.org/10.1016/j.chb.2015.08.048 ✔
- Meyerowitz-Katz, G., Ravi, S., Arnolda, L., Feng, X., Maberly, G., Astell-Burt, T. (2020). Rates of Attrition and Dropout in App-Based Interventions for Chronic Disease: Systematic Review and Meta-Analysis. *Journal of Medical Internet Research* 22(9):e20283. https://doi.org/10.2196/20283 ✔
- Montesi, J.L., Fauber, R.L., Gordon, E.A., Heimberg, R.G. (2011). The specific importance of communicating about sex to couples’ sexual and overall relationship satisfaction. *Journal of Social and Personal Relationships* 28(5):591-609. https://doi.org/10.1177/0265407510386833 ✔ *(ledger)*
- Montoya, R.M., Horton, R.S., Kirchner, J. (2008). Is actual similarity necessary for attraction? A meta-analysis of actual and perceived similarity. *Journal of Social and Personal Relationships* 25(6):889-922. https://doi.org/10.1177/0265407508096700 ✔
- Neff, L.A., Karney, B.R. (2009). Stress and reactivity to daily relationship experiences: How stress hinders adaptive processes in marriage. *Journal of Personality and Social Psychology* 97(3):435-450. https://doi.org/10.1037/a0015663 ✔
- Noar, S.M., Benac, C.N., Harris, M.S. (2007). Does tailoring matter? Meta-analytic review of tailored print health behavior change interventions. *Psychological Bulletin* 133(4):673-693. https://doi.org/10.1037/0033-2909.133.4.673 ✔
- Öselemiş, F.E., Türkdoğan, T. (2024). Kök Aile İşlevselliği, Benlik Ayrımlaşması ve İlişki Doyumu: Nişanlı ve Evli Bireylerde Bir Aracılık Modeli. *Pamukkale University Journal of Education*. https://doi.org/10.9779/pauefd.1427211 ✔ *(ledger)*
- Overall, N.C., Fletcher, G.J.O., Simpson, J.A., Sibley, C.G. (2009). Regulating partners in intimate relationships: The costs and benefits of different communication strategies. *Journal of Personality and Social Psychology* 96(3):620-639. https://doi.org/10.1037/a0012961 ✔
- Özdemi̇r, Y., Sağkal, A.S. (2021). İlişki Doyum İndeksi (İDİ-4): Türkçe’ye Uyarlama, Geçerlik ve Güvenirlik Çalışması. *Celal Bayar Üniversitesi Sosyal Bilimler Dergisi*. https://doi.org/10.18026/cbayarsos.854797 ✔
- Papp, L.M., Cummings, E.M., Goeke‐Morey, M.C. (2009). For Richer, for Poorer: Money as a Topic of Marital Conflict in the Home. *Family Relations* 58(1):91-103. https://doi.org/10.1111/j.1741-3729.2008.00537.x ✔ *(ledger)*
- Peetz, J., Wilson, A.E. (2013). The post-birthday world: Consequences of temporal landmarks for temporal self-appraisal and motivation. *Journal of Personality and Social Psychology* 104(2):249-266. https://doi.org/10.1037/a0030477 ✔
- Proyer, R.T., Brauer, K., Wolf, A., Chick, G. (2019). Adult playfulness and relationship satisfaction: An APIM analysis of romantic couples. *Journal of Research in Personality* 79:40-48. https://doi.org/10.1016/j.jrp.2019.02.001 ✔ *(ledger)*
- Reis, H.T. (2007). Steps toward the ripening of relationship science. *Personal Relationships* 14(1):1-23. https://doi.org/10.1111/j.1475-6811.2006.00139.x ✔
- Reis, H.T., Smith, S.M., Carmichael, C.L., Caprariello, P.A., Tsai, F.F., Rodrigues, A., et al. (2010). Are you happy for me? How sharing positive events with others provides personal and interpersonal benefits. *Journal of Personality and Social Psychology* 99(2):311-329. https://doi.org/10.1037/a0018344 ✔ *(ledger)*
- Rendle, S., Krichene, W., Zhang, L., Anderson, J. (2020). Neural Collaborative Filtering vs. Matrix Factorization Revisited. *Fourteenth ACM Conference on Recommender Systems* :240-248. https://doi.org/10.1145/3383313.3412488 ✔
- Roberts, J.A., David, M.E. (2016). My life has become a major distraction from my cell phone: Partner phubbing and relationship satisfaction among romantic partners. *Computers in Human Behavior* 54:134-141. https://doi.org/10.1016/j.chb.2015.07.058 ✔
- Roddy, M.K., Stamatis, C.A., Rothman, K., Doss, B.D. (2020). Mechanisms of change in a brief, online relationship intervention. *Journal of Family Psychology* 34(1):57-67. https://doi.org/10.1037/fam0000569 ✔
- Rodrigues, L., Pereira, F.D., Toda, A.M., Palomino, P.T., Pessoa, M., Carvalho, L.S.G., et al. (2022). Gamification suffers from the novelty effect but benefits from the familiarization effect: Findings from a longitudinal study. *International Journal of Educational Technology in Higher Education* 19(1). https://doi.org/10.1186/s41239-021-00314-6 ✔
- Rusbult, C.E., Finkel, E.J., Kumashiro, M. (2009). The Michelangelo Phenomenon. *Current Directions in Psychological Science* 18(6):305-309. https://doi.org/10.1111/j.1467-8721.2009.01657.x ✔ *(ledger)*
- Sailer, M., Homner, L. (2020). The Gamification of Learning: a Meta-analysis. *Educational Psychology Review* 32(1):77-112. https://doi.org/10.1007/s10648-019-09498-w ✔
- Savas, G., Yol, F. (2023). Contradicting Perceptions of Women’s and Men’s Sexuality: Evidence of Gender Double Standards in Türkiye. *Sexuality &amp; Culture* 27(5):1661-1678. https://doi.org/10.1007/s12119-023-10083-1 ✔
- Schwarz, N., Knauper, B., Hippler, H.J., Noelle-Neumann, E., Clark, L. (1991). Rating Scales: Numeric Values May Change the Meaning of Scale Labels. *Public Opinion Quarterly* 55(4):570. https://doi.org/10.1086/269282 ✔
- Schwarz, N., Strack, F., Mai, H.P. (1991). Assimilation and Contrast Effects in Part-Whole Question Sequences: A Conversational Logic Analysis. *Public Opinion Quarterly* 55(1):3. https://doi.org/10.1086/269239 ✔
- Sened, H., Lavidor, M., Lazarus, G., Bar-Kalifa, E., Rafaeli, E., Ickes, W. (2017). Empathic accuracy and relationship satisfaction: A meta-analytic review. *Journal of Family Psychology* 31(6):742-752. https://doi.org/10.1037/fam0000320 ✔ *(ledger)*
- Silverman, J., Barasch, A. (2023). On or Off Track: How (Broken) Streaks Affect Consumer Decisions. *Journal of Consumer Research* 49(6):1095-1117. https://doi.org/10.1093/jcr/ucac029 ✔
- Simpson, J.A., Oriña, M.M., Ickes, W. (2003). When Accuracy Hurts, and When It Helps: A Test of the Empathic Accuracy Model in Marital Interactions. *Journal of Personality and Social Psychology* 85(5):881-893. https://doi.org/10.1037/0022-3514.85.5.881 ✔ *(ledger)*
- Six, S.G., Byrne, K.A., Tibbett, T.P., Pericot-Valverde, I. (2021). Examining the Effectiveness of Gamification in Mental Health Apps for Depression: Systematic Review and Meta-analysis. *JMIR Mental Health* 8(11):e32199. https://doi.org/10.2196/32199 ✔
- Slatcher, R.B., Pennebaker, J.W. (2006). How Do I Love Thee? Let Me Count the Words. *Psychological Science* 17(8):660-664. https://doi.org/10.1111/j.1467-9280.2006.01762.x ✔
- Slatcher, R.B. (2010). When Harry and Sally met Dick and Jane: Creating closeness between couples. *Personal Relationships* 17(2):279-297. https://doi.org/10.1111/j.1475-6811.2010.01276.x ✔ *(ledger)*
- Sprecher, S., Hendrick, S.S. (2004). Self-Disclosure in Intimate Relationships: Associations with Individual and Relationship Characteristics Over Time. *Journal of Social and Clinical Psychology* 23(6):857-877. https://doi.org/10.1521/jscp.23.6.857.54803 ✔ *(ledger)*
- Stanley, S.M., Rhoades, G.K., Markman, H.J. (2006). Sliding Versus Deciding: Inertia and the Premarital Cohabitation Effect*. *Family Relations* 55(4):499-509. https://doi.org/10.1111/j.1741-3729.2006.00418.x ✔ *(ledger)*
- Stawarz, K., Cox, A.L., Blandford, A. (2015). Beyond Self-Tracking and Reminders. *Proceedings of the 33rd Annual ACM Conference on Human Factors in Computing Systems* :2653-2662. https://doi.org/10.1145/2702123.2702230 ✔
- Tao, Y., Viberg, O., Baker, R.S., Kizilcec, R.F. (2024). Cultural bias and cultural alignment of large language models. *PNAS Nexus* 3(9). https://doi.org/10.1093/pnasnexus/pgae346 ✔
- Tintarev, N., Masthoff, J. (2012). Evaluating the effectiveness of explanations for recommender systems. *User Modeling and User-Adapted Interaction* 22(4-5):399-439. https://doi.org/10.1007/s11257-011-9117-5 ✔
- Tourangeau, R., Yan, T. (2007). Sensitive questions in surveys. *Psychological Bulletin* 133(5):859-883. https://doi.org/10.1037/0033-2909.133.5.859 ✔
- Trillingsgaard, T., Fentz, H.N., Hawrilenko, M., Cordova, J.V. (2016). A randomized controlled trial of the Marriage Checkup adapted for private practice. *Journal of Consulting and Clinical Psychology* 84(12):1145-1152. https://doi.org/10.1037/ccp0000141 ✔
- Tunca, A., Durmuş, E. (2024). An investigation of mother-in-law’s role in the family system in Turkish culture: a phenomenological study. *Current Psychology* 43(11):10247-10263. https://doi.org/10.1007/s12144-023-05165-0 ✔
- Uçar, S., Demir, İ. (2023). Exploring Romantic Relationship Patterns among Turkish Emerging Adults: A Grounded Theory Study. *Emerging Adulthood* 11(1):88-102. https://doi.org/10.1177/21676968221094751 ✔
- Wohllebe, A., Hübner, D.S., Radtke, U., Podruzsik, S. (2021). Mobile apps in retail: Effect of push notification frequency on app user behavior. *Innovative Marketing* 17(2):102-111. https://doi.org/10.21511/im.17(2).2021.10 ✔
- Wood, W., Rünger, D. (2016). Psychology of Habit. *Annual Review of Psychology* 67(1):289-314. https://doi.org/10.1146/annurev-psych-122414-033417 ✔
- Woodlock, D. (2017). The Abuse of Technology in Domestic Violence and Stalking. *Violence Against Women* 23(5):584-602. https://doi.org/10.1177/1077801216646277 ✔
- Yin, Y., Jia, N., Wakslak, C.J. (2024). AI can help people feel heard, but an AI label diminishes this impact. *Proceedings of the National Academy of Sciences* 121(14). https://doi.org/10.1073/pnas.2319112121 ✔
- Yusuf, S., Boyacı, M., İlhan, T., Aldemir, A. (2018). Adaptation of the Differentiation of Self Inventory Short Form (DSI-SF) to Turkish: Validity and Reliability Study. *Bartın Üniversitesi Eğitim Fakültesi Dergisi* 7(2):365-380. https://doi.org/10.14686/buefad.364196 ✔
- Zipp, J.F., Toth, J. (2002). She Said, He Said, They Said. *Public Opinion Quarterly* 66(2):177-208. https://doi.org/10.1086/340028 ✔

**Bibliographic only (no DOI to resolve):**

- Reis, H. T., & Shaver, P. (1988). Intimacy as an interpersonal process. In S. Duck (Ed.), *Handbook of Personal Relationships* (pp. 367–389). Wiley. *(book chapter; cited for the perceived-partner-responsiveness model)*
- Rendle, S., Zhang, L., & Koren, Y. (2019). On the difficulty of evaluating baselines: a study on recommender systems. arXiv:1905.01395. *(preprint; its 2020 RecSys companion above is ✔)*

### 45.2 Turkish official statistics, surveys and reports

All opened on 26 Oct 2026 unless marked; **TAYA percentages are for ever-married people of all ages** (§6).

- TÜİK, *Evlenme ve Boşanma İstatistikleri, 2025*, 24 Feb 2026. https://veriportali.tuik.gov.tr/tr/press/58165 [W]
- TÜİK, *Türkiye Aile Yapısı Araştırması (TAYA) 2021*, 1 Apr 2022. https://veriportali.tuik.gov.tr/tr/press/45813 [W]
- TÜİK, *Zaman Kullanım Araştırması 2025*, 26 Jun 2026. https://veriportali.tuik.gov.tr/tr/press/62065 [W]
- TÜİK, *İstatistiklerle Gençlik 2025*, 14 May 2026. https://veriportali.tuik.gov.tr/tr/press/58017 [W]
- TÜİK, *Hanehalkı Bilişim Teknolojileri (BT) Kullanım Araştırması, 2025* https://veriportali.tuik.gov.tr/tr/press/53925 [W]; TÜİK, *Yapay Zeka İstatistikleri, 2026* (2 Oct 2026), as reported by Anadolu Ajansı https://www.aa.com.tr/tr/bilim-teknoloji/turkiyede-uretken-yapay-zeka-kullandigini-beyan-edenlerin-orani-iki-katina-cikarak-yuzde-37-6-oldu/4075769 [press coverage]
- TÜİK / Marmara Üniversitesi / T.C. Aile ve Sosyal Hizmetler Bakanlığı, *Türkiye Kadına Yönelik Şiddet Araştırması 2024*, 7 Oct 2025 (field 18 Nov 2024–31 Jan 2025; 18,275 women 15–59). https://veriportali.tuik.gov.tr/tr/press/57940 ; https://www.aile.gov.tr/haberler/turkiyede-kadina-yonelik-siddet-arastirmasi-tamamlandi/ [W]
- Hacettepe University Institute of Population Studies, *National Research on Domestic Violence Against Women in Turkey* (2014): landing page https://hips.hacettepe.edu.tr/en/national_research_on_domestic_violence_against_wom-315 and UN Women Data Hub, Türkiye, https://data.unwomen.org/node/668 (figures via the Data Hub; the full report PDF was not readable) [W]
- T.C. Aile ve Sosyal Hizmetler Bakanlığı, *Şiddete Maruz Kalındığında* https://aile.gov.tr/ksgm/siddete-maruz-kalindiginda/ ; ALO 183 https://alo183.aile.gov.tr/alo183pages/alo-183-hizmeti/ ; T.C. İçişleri Bakanlığı, KADES https://www.icisleri.gov.tr/kadin-destek-uygulamasi-kades [W] — **verify every number and availability again before it is shown in an app**
- TÜİK, *İşgücü İstatistikleri, Temmuz 2026* https://veriportali.tuik.gov.tr/tr/press/57999 [snippet only]
- MSB, bedelli askerlik duyurusu (1 Jul–31 Dec 2026) https://www.msb.gov.tr/Askeralma/Duyuru/67032f65cc024348b8cf3fea86c95128 [title only — page text did not render; fee and 6-month figures rest on secondary sites and **must be re-checked**]
- KONDA / Borusan, *Toplumsal Cinsiyete Dayalı Şiddet: Algı ve Tutum Değişimleri Raporu* (2025), as reported by T24, 25 Nov 2025 https://t24.com.tr/gundem/konda-dan-toplumsal-cinsiyet-raporu-genc-kadinlar-donusumun-oncusu,1278886 [press coverage only]
- Kadir Has Üniversitesi TCKÇAM, *Türkiye'de Toplumsal Cinsiyet ve Kadın Algısı Araştırması 2022*, via BBC Türkçe, 29 Mar 2022 https://www.bbc.com/turkce/haberler-turkiye-60912028 [press coverage only]
- KONDA, *Gençlik Raporu* (2019; summary only) https://kontent.konda.com.tr/report/YToyOntzOjE6InIiO3M6MzoiMTQxIjtzOjE6InMiO3M6MzoiNjM2Ijt9/preview ; Birgün on KONDA's 2008–2018 change report https://www.birgun.net/haber/konda-nin-toplumsal-degisim-raporu-yayinlandi-ateist-orani-artti-dindar-orani-azaldi-242188 [journalism]
- KONDA, *Mayıs'25 Barometresi-164: Türkiye'de Evliliğin Demografisi* (30 May 2025; summary page, full report paywalled) https://kontent.konda.com.tr/report/YToyOntzOjE6InIiO3M6MzoiMTk3IjtzOjE6InMiO3M6NDoiMTE4NSI7fQ/preview ; percentages via Olay Medya, 17 Jul 2025 (n = 1,757; secondary, unverified against the original) [press coverage]
- Habitat Derneği & Infakto RW, *Türkiye'de Gençlerin İyi Olma Raporu* (6th ed., Mar 2026; n = 1,403, ages 18–29), via T24 https://t24.com.tr/gundem/arastirma-turkiyede-genclerin-umutlari-azaliyor-kaygilari-cogaliyor,1311086 ; Türkiye Yeşilay Cemiyeti, *Türkiye Sosyal Medya Araştırma Raporu* (31 Mar 2026) via Haberler.com ; Kepios / We Are Social, *Digital 2026: Turkey* https://datareportal.com/reports/digital-2026-turkey ; Pew Research Center, *Dating and Relationships in the Digital Age* (8 May 2020; US) ; OdaTV (Sep 2026, citing Nefes/Endeksa) on dorm and rent prices [press coverage; Tier 3–4]

### 45.3 Law, regulation and platform policy (read on 26 Oct 2026; **not legal advice**)

- Law 6698 (KVKK), art. 6, consolidated with Law 7499 (Official Gazette 12.03.2024, no. 32487; art. 6 in force 1 Jun 2024), https://www.mevzuat.gov.tr/mevzuatmetin/1.5.6698.pdf ; KVKK, *Özel Nitelikli Kişisel Verilerin İşlenmesine İlişkin Rehber* (Yayın No. 51, Feb 2025); KVKK, *Üretken Yapay Zeka ve Kişisel Verilerin Korunması Rehberi* (Yayın No. 113, Nov 2025) [T]
- Law 6502 on Consumer Protection, arts. 52 and 62 (mevzuat.gov.tr) [T]; Law 6284 (Ailenin Korunması ve Kadına Karşı Şiddetin Önlenmesine Dair Kanun) as summarised on the Ministry page above [W]; Turkish Civil Code 4721, arts. 161, 162, 166 [T]
- Regulation (EU) 2016/679 (GDPR), arts. 9, 17, 20, 25; Article 29 WP251rev.01; EDPB Guidelines 03/2022, 4/2019, 05/2020; CJEU C-184/20, C-252/21, C-634/21 (operative parts); Datatilsynet Grindr decision and appeals [T]
- Directive 2005/29/EC (UCPD), arts. 5, 8, 9 and Annex I(7); Regulation (EU) 2022/2065 (DSA), art. 25 (applicability to a private two-person app is **unclear** — counsel) [T]
- FTC, *Bringing dark patterns to light* (15 Sep 2022); FTC negative-option rule documents (Federal Register 2026-02866, 2026-04952); the US "click-to-cancel" rule was vacated (8th Cir., 8 Jul 2025) [W]; CMA, *Online choice architecture* (5 Apr 2022) [W]
- Apple, *App Review Guidelines* (sections 1.1.4, 3.1.2, 4.5.4, 5.1.1(v), 5.1.2; "last updated 16 Oct 2026") and *Human Interface Guidelines: Notifications*; Google Play Console Help: *Payments*, *User Data*, *Inappropriate Content / Sexual Content and Profanity*; Android Developers notification-permission and channels pages [W]

### 45.4 Market, competitor and store data (Tier 3–4; accessed 26 Oct 2026)

Store ratings, counts, prices and in-app purchase lists were read through Apple's public lookup and RSS endpoints and Google Play pages and are a **snapshot, not a time series**. Counts of Turkish-storefront ratings are used as a **demand proxy only**.

- **Paired:** paired.com (FAQ, experts, research, press including the "36%" release, rebrand, privacy policy), support.paired.com articles, App Store id1469609343, Google Play com.getpaired.app; the one peer-reviewed evaluation is Aicken et al. 2025 (45.1) with City, University of London repository copy https://openaccess.city.ac.uk/id/eprint/34518/ ; vendor posts: RevenueCat, Amplitude (low weight).
- **Others read for features, pricing and reception:** Agapé (getdailyagape.com; Rogge-lab publications in 45.1), Lovewick, Couply, Couple Joy, Lasting/Talkspace, Gottman products (gottman.com), Love Nudge, Connected, Maia, Tomurcuk (tomurcuk.app; launched 8 Oct 2026), Amora, Cozy Couples, Between, Widgetable, Love8, Official (defunct; Bumble acquisition coverage by Fast Company and Business Wire). Competitor-authored "alternatives" blogs were read at low weight and flagged.
- **Turkish storefront review language** (vocabulary and pain points only): selected reviews on the apps above; Ekşi Sözlük and Reddit were bot-walled and **not** bypassed, so no forum text is quoted. Community pages used for vocabulary only: dugun.com, sozbul.net, one Ekşi Sözlük entry on *ay dönümü* (snippet).
- **Gen Z and digital life:** TÜİK ICT survey (above); Turkish Gen Z pass sources listed in the research notes (not reproduced here).

### 45.5 Atcha's own evidence (internal; read-only)

- **Code and migrations** at commit `8d30c13` on branch `claude/atcha-1.0.8` (build 41), inspected read-only; the independent code-inventory pass cross-checked claims against files.
- **Production database, read-only** (`begin transaction read only … commit`; aggregate counts and seed content only, no private answers): 28 content packs, **2,272 question rows (2,267 active)**, **44 `evidence_sources` rows**, event names, and usage aggregates for **one couple** (builder-confounded; N = 1).
- **Build-41 renders** from the screenshot harness (about 70 states fail because the harness scripts are stale — recorded as test debt, not fixed) and the earlier real-phone captures of build 34.
- **Earlier planning documents** (six research reports and the 1.0.9 audit/rescore), read for *claims, not truth*: they are ChatGPT-generated, assume 984 questions, and pre-date builds 33–41 (§2).

### 45.6 Known gaps in the evidence base

- **No web search was available to any research agent** (backend error); sources were pulled from Crossref, PubMed, OpenAlex, Europe PMC, Semantic Scholar, arXiv, SEC EDGAR, the Federal Register, official statute pages and publisher pages. Relevant 2024–2026 couple-app trials may exist that this could not surface.
- **Not found or only title-level:** "Relationship Boost" and "Coping Together" digital programmes; Eyal's *Hooked* (book not opened); Fogg's Tiny Habits (no peer-reviewed evaluation); several gameful-ethics anchors (Kim & Werbach 2016; Hansen & Jespersen 2013; Berdichevsky & Neuenschwander 1999) — metadata only; Hanus & Fox 2015 and Mekler et al. 2017 — publisher abstracts not retrievable (indicative only).
- **Unread PDFs:** the full Hacettepe 2014 report, the TNSA 2018 main report, the KONDA gender report and the KHAS decks; **paywalled:** the KONDA barometer.
- **Company claims, not evidence:** Paired "36% higher quality" (observational, 13 new-user respondents, no control), Agapé "80%/93%/97%", Lasting "94%", Duolingo "3.6×" (correlational, company blog).
- **Legal and clinical:** every statement about KVKK, GDPR, DSA, store rules or Law 6284 is a reading of public text by a non-lawyer; every safety and sexuality statement awaits expert review (§33, §44 gate G1).

## 46. Final scorecard

### 46.1 Scorecard (the requested format)

Point estimates with plausible ranges; **Gap = Atcha − Paired**. *Atcha was not forced to win* — it trails on five rows. Paired is judged from **17 static screenshots**, public store data and the cited studies; Atcha from build-41 renders, the code, production counts and one couple's usage. **No score from an earlier audit is reused.** There is deliberately no total (a single sum would hide the trade-offs the product manager must make); **Overall Product** is a judgement over everything, not an average.

| Criterion | Paired | Current Atcha | Gap | Confidence |
|---|---|---|---:|:-:|
| **Pure visual** | 70 (62–77) | 77 (70–83) | +7 | M |
| **UI/UX** | 70 (63–76) | 76 (69–82) | +6 | M |
| **Art direction** | 65 (58–72) | 80 (72–86) | +15 | M |
| **Brand** | 68 (60–75) | 76 (70–82) | +8 | M |
| **HCI** (expert review of 17 principles; no user test) | 69 (61–77) | 76 (70–82) | +7 | M–L |
| **Craftsmanship** | 74 (66–80) | 76 (68–83) | +2 | M |
| **Question / content quality** (Atcha: the §17.3 rubric; Paired: titles, formats and public statements only, no corpus) | 68 (55–78) | 61 (55–67) | **−7** | Atcha M–H · Paired **L** |
| **Relationship value** (plausible value to a couple, given evidence — not outcomes) | 62 (50–72) | 58 (46–68) | **−4** | **L** |
| **Retention system** (ethical strength: reasons to return without guilt, loss or scarcity) | 60 (50–68) | 52 (44–60) | **−8** | L–M |
| **Personalization** | 68 (58–76) | 45 (36–54) | **−23** | M–L |
| **Overall product** (everything incl. reach, proof, trust and fairness) | 72 (64–79) | 65 (57–72) | **−7** | M–L |

**Reading.** Atcha leads where it chose to compete — **art, brand, craft, HCI, tone and trust** — and **trails on the three things a feature list cannot fix quickly: personalization, retention structure and breadth/proof.** The 1.1 plan targets exactly those three trailing rows (the monthly ritual and keepsake for retention; an *explainable, rule-based* next step for personalization; the cohort and the reviewer for proof). **It does not claim to close the content-breadth gap** (§17: 83% of items are depth ≤ 2) **or the reach gap**, which need distribution and time.

### 46.2 Broader categories (including reach, reliability, trust and fairness)

**How to read it.** Nine categories, each 0–100 with a plausible range. **There is deliberately no total**: an unweighted sum across categories as different as "design" and "reach" would be a score that hides the trade-offs the product manager must make. The design-only weighted total is in §10.3. The third column is a **design target for 1.1 if every P0/P1 gate passes — a hypothesis, not a forecast.** Paired is judged from 17 static screenshots, public store data and the cited studies; Atcha from the code, production counts and renders.

| Category | Paired | Atcha b41 | Atcha 1.1 target | Evidence behind the Atcha number |
|---|---|---|---|---|
| **Design quality** (12 weighted criteria, §10.3) | 69 (62–76) | **77 (69–83)** | 80 | renders, real-phone b34 captures; not a live b41 pass |
| **Relationship-science integrity** (honest claims; evidence traceable per item) | 58 (48–66) | 52 (44–60) | **72 (64–80)** | ledger of 44 verified sources; but labels follow format; all `editorial`; honest copy |
| **Turkish cultural fit** (language, context, register) | 30 (22–40) | **85 (78–90)** | 88 | native content, cultural tags, 7 languages (56% of items in all seven) |
| **Content depth and breadth** | 80 (72–86) | 66 (58–72) | 74 | 2,267 items but 83% depth ≤ 2; no expert layer; 44 single-session guides |
| **Ethical retention strength** (reasons to return without guilt, loss or scarcity) | 60 (50–68) | 52 (44–60) | **70 (60–78)** | forgiving rhythm; no month/season/year layer yet; **no outcome data** |
| **Trust, privacy and safety posture** | 55 (45–64) | 78 (70–84) | **86 (80–90)** | sealed RLS, content-free analytics, no ads; gaps in §33.3 |
| **Reliability and real-world proof** | 85 (78–90) | 45 (35–55) | 55 | one couple; iOS local reminders only; Android push; harness red for one family |
| **Distribution and brand reach** | 80 (72–86) | 15 (8–25) | 20 | no store listing is evidenced in the repo (the Play upload is an owner step); a direct Turkish competitor launched 8 Oct |
| **Monetisation fairness** | 40 (30–50) | **80 (72–86)** | 82 | honest paywall, no ads, history free; free tier shows 7 locked topics |

**Reading.** Atcha leads on **fit, trust, fairness and identity**; trails on **proof, reach and breadth**. The 1.1 plan moves the categories it controls (science integrity, ethical retention, trust, content depth) and **does not pretend to move reach or reliability**, which need distribution, devices and time.

*Owner review (26 Oct 2026): the "Atcha 1.1 target" for Trust, privacy and safety posture (86) was set while A4 and A5 were still in the plan. It was **not** recomputed; read it as an upper bound for the plan as it now stands.*

## 47. Final strategic verdict

### What Atcha should become

**The place a couple keeps their story.** Not a question generator (Paired and a dozen others do that), not a game, not a messenger — **the one app that helps two people *stop and look at a month together*, invites them to talk about it, and hands them back a keepsake of their own words.** Everything else (the daily ritual, the sealed reveal, the topics, the games) is the *way in*; the monthly conversation and the card are *why they stay*.

### Why a couple would choose it over Paired

1. **It gives them a reason to talk and remembers it.** Paired counts activities (27 completed, a 24-day streak); Atcha helps them *talk* and keeps *what they said*.
2. **It is honest.** No score, no streak that can be lost, no ads, no paywall in front of the conversation, no "36%" it cannot defend, no AI verdict about their relationship. It says why it asks and what it does not know.
3. **It is theirs.** Written in Turkish, in the register Turkish couples use, about the things they actually face — kök aile, kayınlar, bayram, para, kira, mesafe — in a market where Paired has **133 Turkish ratings and no Turkish UI**.
4. **It is private by construction.** Answers sealed by the database, nothing inferred, no partner surveillance.
5. **It is made like something by hand.** One pair, one light, one paper — not a catalogue of locked crowns.

### Why they would still use it in two years

Because after two years the **value is the archive**: twenty-four postcards in their own words, a year-book they can hold, a time capsule they sealed, memories with photos — a story that **accumulates silently, never punishes a gap, and is never held for ransom** (history is free; export works). Habit apps decay in weeks; a *relationship's memory* does not. The daily ritual can be light, even skipped for a month, and the story is still there to come back to.

### What it must never become

- **A scorecard** — a relationship score, compatibility percentage, "uyum", a health index, or any number that can make one partner look less committed than the other.
- **A guilt machine** — a streak that can be lost, a pet that wilts, a "your partner is waiting", a push that counts what you missed.
- **A surveillance tool** — last-seen, location, read receipts, activity feeds, "who answered first".
- **A fake expert** — "uzman onaylı" without an expert, "bilimsel olarak kanıtlanmış", an AI that diagnoses an attachment style or writes to your partner in your voice.
- **A hostage-taker** — a paywall in front of a couple's own history, a safety feature, or the conversation itself.
- **A catalogue of crowns** — a free tier that is mostly locked doors.

### The one-sentence version

> **Atcha is the Turkish couples app that gives two people a reason to talk — then remembers what they said.**
