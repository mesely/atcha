# 05 - Couples-app competitor research (Paired deep, others compact)

Researched 2026-10-26. All prices, ratings, feature lists and review counts are a snapshot of that date. Research only; nothing under atcha-run was read or run.

## 0. Method, tooling limits, evidence legend

**Tooling reality (affects confidence).** WebSearch and WebFetch returned a "selected model unavailable" error on every call. I substituted: (a) Google result pages read in the built-in browser pane; (b) plain HTTP fetches of public first-party pages (paired.com, support.paired.com, store pages, press pages); (c) Apple's public iTunes Search/Lookup JSON and the public customer-review RSS feed (US store unless stated; this feed returns written reviews only, not star-only ratings, capped at the 500 most recent per app); (d) the JMIR full text read in the browser pane. Reddit was not accessible (HTTP 403; the browser pane also refuses reddit.com), so Reddit appears only as Google snippets and I do not quote threads. Google Play reviews were not pulled (JS-rendered). I did not bypass any block.

**Legend.** [first-party] official site/help/pricing/store listing text. [review] user review, Tier-4 evidence, always given with star count and month. [press] press or third-party article. [academic] paper or university release. [inference] my reasoning. UNVERIFIED = could not confirm. Quotes are under 15 words and attributed; everything else is paraphrase.

**Counting caveats.** Review "theme counts" are keyword regexes over written reviews: overlapping, approximate, upper bounds; windows differ per app (Paired's 500 reviews span 2025-06-26 to 2026-10-24; Cozy Couples' span 2025-11 to 2026-10; Agapé's span 2022-06 to 2026-10). Written reviews skew to extremes versus the store average. Competitor-authored "review" blogs (Aperi, Bonds, FeelClose, Connected, Flamme, Amora, Skir, Kindred) are marketing; I use them only where a fact is cross-checked or flagged.

---

## 1. Bottom line (decision-relevant)

1. **Paired is the category reference but its "36%" is weaker than its marketing.** The figure traces to a March 2021 non-randomised, self-report analysis of the first three months of the app; the 2025 peer-reviewed paper reports 35.5% higher relationship-quality scores for >3-month users versus new users in a cross-sectional survey (new-user comparison group n=13). Defensible wording is "promising association, proof of concept". See 2.11.
2. **Paired's weak flank is trust and money, not content.** In its 500 most recent US written reviews (2025-06 to 2026-10), 29% are 1-2 stars; about 61% of those mention money/subscription terms and about 30% mention billing/cancel/trial problems (regex counts). Written-review average over the last 12 months is 3.69 versus a 4.72 store average.
3. **Every mid-size competitor has shrunk its free tier after winning users** (Lovewick 10 to 1 free questions/day in mid-2024, Evergreen, Paired in 2025, Agapé's invite/pay gate, Cozy Couples locking history in 2026). This is the single most reliable source of 1-star reviews and the cheapest differentiator to avoid.
4. **Memory is the sticky asset and the most dangerous one.** Cozy Couples paywalled old diary/photos (July-Oct 2026 backlash), Between lost years of photos (2025-2026 complaints), Official (Bumble) shut down in May 2025, and one Paired reviewer described using the app as a memorial archive after her partner died. A restrained-memento strategy must be built on durability and never holding the couple's own history hostage.
5. **"Insight" features are demanded but fail in two ways**: no next action ("it should move from insight to action", Paired 1-star, 2026-03) and perceived blame (Paired Insights "blamed me for every single issue", 3-star, 2025-08). Monthly-review design should be action-first and symmetrical.
6. **Streaks work for some and burn others.** Paired's own academic evaluation found partner-visible streaks read as commitment signals and caused friction; competitors monetise streak repair ($0.99 to $3.99). Shared, forgiving rhythm is open ground.
7. **Language is a moat.** Paired is EN/FR/DE only; its iOS rating count is 209,762 in the US versus 133 in Turkey. In Turkey the big couple-space apps are widget/day-counter apps (Widgetable 20,331 ratings, noteit 19,475, Better Half counter 12,788, Love Days 7,708). A Turkish question-reveal app launched 2026-10-08 (Tomurcuk), so the window is closing.
8. **Solo-start is the unaddressed funnel gap in the market leader.** Paired says its main features need both partners; reviewers say "if your partner doesn't do it, it's nothing you can do" (1-star, 2026-05). New entrants (Bonds, Yesi) pitch solo start.
9. **Only a few apps claim a periodic review or health score and almost none have user evidence.** Connected (weekly check-in, monthly report, 0-100 score, year in review), Mellow (weekly/monthly "Wrapped", sealed letters), Bloom (monthly recap) are 2026 entrants with 9 to 104 ratings. The nearest proven demand signals are SumOne's discontinued/hard-to-find monthly report, Evergreen users wanting a longitudinal view, and Paired's weekly Insights.
10. **Expert attribution that works is specific**: named experts, "expert reviewed by" bylines, an Explore filter "by Expert", and a visible works-cited page (Lovewick). Aggregate percentages from self-run surveys (93%, 94%, 97%, 98%) are everywhere and unverifiable.

---

## 2. PAIRED (deep)

### 2.1 Snapshot
- Operator Better Half Ltd, London. Founded 2019 by Kevin Shanahan and Diego Lopez, formerly of Memrise (language-learning, streak culture) [first-party 2021 release, text read 2026-10-26: paired.com via the OU-linked PDF]. iOS first release 2020-09-17; global launch Oct 2020; $3.6M seed announced May 2021 [first-party press list https://www.paired.com/press].
- Scale [first-party, 2026-10-26]: App Store US 4.72 from 209,762 ratings; Google Play 4.6 from 64.1K reviews, 1M+ installs bucket, Editors' Choice badge; homepage "4.7, 300k+ reviews", "Join 4+ million couples", store text "8 million downloads"; "App of the Day, August 2026"; earlier App of the Day Jan 2024 [press: womanandhome.com review, updated 2025-01-10]. Version 26.42.0 shipped 2026-10-23 (release notes generic). 17+ rated.
- Geography [first-party store data via iTunes lookup]: ratings count US 209,762; CA 11,563; GB 11,460; AU 7,244; FR 3,809; DE 2,662; NL 590; ES 184; IN 183; BR 142; TR 133. Languages: English, French, German only [first-party support article, 2025-02-04]. [inference] Paired's volume is overwhelmingly US English; localisation to FR/DE has not produced comparable scale.
- Daily activity: the For Therapists page says it is used by "tens of thousands of couples on a daily basis" (undated) against "4+ million" cumulative couples [first-party]. [inference] Daily-active share of cumulative couples is low (order of 1%, definitions unclear). UNVERIFIED as a precise retention number; no public retention benchmark was found.
- Revenue estimate: Sensor Tower public page snippet puts iOS at USD 100k-500k revenue and 50k-100k downloads in the prior month [press/third-party estimate, low confidence].
- Growth engine: paid social plus influencers and podcast ads; CMO Gessica Bicego joined Jan 2022; revenue reported 4x in a year [press: https://www.revenuecat.com/blog/growth/three-of-the-ways-that-paired-4x-revenues, 2023-05-02]. A July 2024 Amplitude case study says onboarding A/B tests raised free-to-paid trial conversion by 5% and engagement metrics by 40% [vendor marketing, unaudited]. The Daily Checklist (Aug 2024) followed from the "fun versus depth by relationship stage" finding [first-party/vendor; causal link is my inference].
- Professional channel: free Premium for therapists, positioned as "homework between sessions" [first-party https://www.paired.com/for-therapists].

### 2.2 Product loop and structure
Verified from the support centre (articles dated 2025-02 to 2026-09) and homepage:
- **Content volume**: support centre says "over 1,000 questions, quizzes, games and tips"; the Play listing snippet says "thousands" of games, quizzes and questions; a 2021 release said hundreds. Treat as 1,000+ items, UNVERIFIED beyond that [first-party].
- **Tabs**: Home (Daily Checklist, streak flame, partner invite), Explore (entire back catalogue; filters "by Area", "by Type", "by Expert"; more than 1,000 questions, quizzes, games and tips), Discuss (every started conversation with status: your turn, partner's turn, time to chat), Us (profile, partner, Settings, Notification Preferences, language). Also Timeline (memories), Special Dates, Moods and Love Notes (pushed to the partner's home screen), weekly Secret Missions (surprise gestures), Journeys (premium multi-step), weekly Relationship Insights (premium, AI).
- **Core loop**: notification to answer, partner-answered notification, reveal only when both have answered, discuss in app or offline, activity counts toward the streak. Academic interviews confirm the loop: couples picked a regular time; curiosity about the partner's answer pulled them back; the "neutral" app made hard topics easier to raise [academic, JMIR 2025].
- **Content types** (2023 hands-on, not re-verified in 2026) [press: thequalityedit.com, 2023-09-28]: 128 question packs of 6 to 11 questions (some video from an expert); Exercises (expert article plus one multiple-choice prompt); Games (answer, then predict partner; a winner is declared); Quizzes (six five-point items, side-by-side comparison, optional note). Daily questions carry a short "why this helps" explanation [press: womanandhome.com 2025; thequalityedit.com 2023].
- **Answers are editable after sending**, except games [first-party support, 2025-02-04].
- **Taxonomy** (site navigation, also the editorial spine): Conflict; Home & Work; Connection; Communication; Sex & Intimacy; Fun & Excitement; Money & Finances; Meaning & Growth; Family & Friends. Life-stage segments in personalisation: new parents, long-distance, LGBTQ+, married, newly dating [first-party FAQ]. Marketing jobs-to-be-done: communication, sex, relationship change, rebuild trust, long distance, parents, marriage.
- **Scope limits**: one couple only (no polyamory), per support article. Cannot reset an account or answer history; users must delete and re-register; shared history can persist with the partner's profile [first-party support, 2025-02-04].

### 2.3 Expert attribution
- Named bench of 17 people with credentials on /experts (e.g., Aly Bullock, Anjula Mutanda of Relate, Dr. Jessica Griffin, Dr. Pepper Schwartz, Dr. Jacqui Gabb, TherapyJeff, others) [first-party https://www.paired.com/experts]. Homepage promotes five.
- FAQ: content "created with" licensed therapists, scientists and academics holding LMFT, LMHC, LPC, Psy.D. credentials; every question, quiz and game is "written, edited and reviewed by our content team" before release [first-party FAQ]. [inference] Attribution is at library level; individual daily questions are not bylined. The internal content team is the operating author, experts are reviewers or authors of packs/exercises/video.
- In-app discovery: the Explore tab can be filtered by expert (support article, 2026-09-11) [first-party].
- Magazine articles are bylined "By Paired" with an "Expert reviewed by Aly Bullock" line (e.g., 2025-09-12 mental-load article) [first-party]. Aly Bullock became Head of Relationships on 2024-11-12; she is a staff expert, not an external reviewer [first-party press].
- Conflict-of-interest note: Dr. Jacqui Gabb, the lead academic on the evaluation, was Chief Relationships Officer at Paired during a secondment [academic: JMIR conflict statement; first-party release]. She is now listed as Professor Emerita and an expert.
- User reception: some reviewers say named researchers and cited studies built trust ("I love that they cite sources and studies", 5-star, 2026-10); a 1-star reviewer who was a survivor of abuse criticised crisis resources as unsafe in an app built around sealed answers (2026-10, paraphrased) [review].

### 2.4 Personalisation and onboarding
- Sign-up asks about the relationship to tailor activities; the Daily Checklist (Aug 2024) selects a mix by relationship type and what you want to work on [first-party FAQ, press release 2024-08-27].
- Pairing prompt appears after the first onboarding question; profile name and photo come first [first-party support]. Reviews mention name, birthday, relationship start date, topic categories and a sensitive-topic toggle [review].
- Preference controls are a pain point: kink/sex content toggle reportedly ignored (2-star, 2026-10); "I had every category selected" yet got mostly sex content for a month (1-star, 2026-09); unmarried-with-kids versus separated couple found many prompts irrelevant (3-star, 2026-04); infertility couple served a "parenting" question (1-star, 2025-07); requests for a religion category (1-star, 2026-02); repeated "they/them" for a named woman and wife in 2025-09 to 2026-10 reviews (at least three) [review]. [inference] Personalisation is stage-level segmentation, not adaptive; users perceive both too much sex content and too little control.
- A 2020 "relationship check-up" at first download supplied baseline measures in the evaluation [academic].

### 2.5 Check-ins and relationship health
- Weekly Relationship Insights: premium, AI-generated from conversations both partners completed that week; "backed by" expert-validated frameworks; no third-party AI stores or trains on data [first-party support article dated 2025-05-09]. A reviewer reported insights stayed locked after seven days of premium use on both sides (3-star, 2025-09) [review].
- Partner Quizzes: "compare answers to weekly couple quizzes and track your relationship satisfaction over time" [first-party help, 2025-05-09]. A reviewer implies quizzes at the beginning and end of each month existed on the free tier (3-star, 2026-08); exact cadence UNVERIFIED.
- Moods: send a mood to the partner; 3-star reviewer wants a free-text option (2026-09) [review].
- No in-app year-in-review or monthly report was found. Absence UNVERIFIED. Paired uses year-in-review conversation prompts as TikTok content (Google snippet).

### 2.6 Streaks and gamification
- Streak is individual ("personal to you"), visible with the partner's streak in a calendar view; any one of: a conversation, Mood, Love Note, Secret Mission, Timeline memory counts; resets at local midnight; Streak Freeze auto-applies; Premium-only recovery if the streak was 7+ days (complete 3 activities on return) [first-party support, 2026-09-22].
- The academic paper found partner-visible streaks motivated some and "just causes more problems" for others, e.g., seeing 27 days against 2 read as low commitment [academic: JMIR, interview quote under 15 words].
- Reviews: many 300 to 1,200-day streaks celebrated; complaints: free users losing streaks when daily content wasn't served (1-star, 2026-08), a 500-day streak broken by an update (2-star, 2025-08), time-zone failures (2-star, 2025-09), a reported charge to continue a streak ($1.49, 1-star, 2026-05; SKU not found in the store listing, UNVERIFIED), request for a shared freeze pool (4-star, 2025-11), and request that "any discussion on a topic" keep the streak to reward depth (4-star, 2026-08) [review].
- No badges or levels found. Other reward loops: weekly Secret Missions and "Golden Tickets" (30 days of Premium for a referred couple) [first-party support].

### 2.7 Notification patterns
- Daily-question nudge; partner-answered notifications; Notification Preferences centre with per-type toggles; lock-screen streak timer mentioned by a reviewer [first-party support; review 4-star 2026-07].
- Complaints: unreliable delivery ("do not show up half of the time", 1-star, 2026-08); upsell cadence ("every day it notifies of some new thing", 1-star, 2026-05); explicit push copy visible to others on a shared phone (3-star, 2026-04 and 3-star, 2026-08); missing in-app inbox so missed partner answers are hard to find (3-star, 2025-11) [review].
- [inference] Lock-screen discretion for intimacy content is an unmet, easily-won safety and dignity feature.

### 2.8 Free versus premium, pricing, billing
- Free: one conversation per day, Timeline, Special Dates [first-party support, 2025-05-09]. Premium: all questions, quizzes, games, packs, exercises, Journeys, weekly Insights, Secret Missions, expert tips [first-party]. One subscription covers both partners once paired.
- Prices seen 2026-10-26: FAQ says $79.99 per couple per year (US$3.33 per partner per month) with a 7-day free trial on the yearly plan [first-party https://www.paired.com/frequently-asked-questions]. The US App Store lists multiple price points at once: annual $74.99 and $39.99, monthly $14.99, other tiers $29.99 to $59.99 [first-party App Store in-app purchase list]. UK press 2025-01: from GBP 3.33 per month on the annual plan or GBP 14.99 monthly [press]. At the 2021 launch: GBP 49.99 per year for two [first-party 2021 release].
- [inference] Price testing is continuous: reviews cite $39.99 versus $79.99 for friends in the same month (1-star, 2026-05) and an on-decline discount from $70 to $35 (5-star, 2026-05). Several September 2026 reviews cite "$30 a month"; I could not confirm any $30 monthly plan. UNVERIFIED.
- Billing complaints dominate 1-star reviews: trial converts to full-year charge, cancellation confusion, refunds must go through Apple, "price only shown after sign-up".
- Free-tier shrinkage: reviews from 2025-06 to 2026-10 say content "used to be free"; Paired's FAQ states the free tier is one question a day [review; first-party].

### 2.9 Partner-invite funnel
- Six-character code or link, shown after the first onboarding question, on Home and on Us; Premium synchronises on pairing; one partner pays [first-party support 2025-02-04]. Solo use is allowed for "question inspiration and relationship tips"; primary features are designed for two [first-party FAQ].
- Failure modes: partner never joins; partner deletes the app and the other user loses the shared responses (1-star, 2026-09, reviewer says support refused restoring); new phone kicking the non-primary partner off with no recovery (1-star, 2025-11); old-partner history persisting into a new relationship (1-star, 2025-07); unpair removes visibility of the ex-partner's answers [review; first-party].
- Press: "both partners need to be fully on-board" is the only "avoid" a mainstream reviewer listed (womanandhome.com, 2025-01) [press].

### 2.10 Privacy and sealed answers
- Answer to unlock the partner's response; answers and photos "encrypted", not sold to advertisers; special-category data (sexual orientation, health) processed on consent; privacy policy discloses AI/ML analysis by service providers, ad cookies, and does not offer a way to limit sensitive-data use under CCPA [first-party https://www.paired.com/privacy_policy.html].
- Reviewers raise AI concerns: "no way to opt-out of the use of AI" (1-star, 2026-03); "AI slop" (1-star, 2025-11); support run by an AI bot (2-star, 2026-10) [review].
- Not safe for crisis relationships; abuse-line resources listed [first-party FAQ].

### 2.11 The 2025 evaluation and the "36%" claim (verified from the full text)
- **Paper**: Aicken C, Gabb J, Di Martino S, Witney T, Lucassen M. "A digital intervention to enhance couple relationships, the Paired app: mixed methods evaluation." JMIR mHealth and uHealth 2025;13:e55433, published 2025-04-14. https://mhealth.jmir.org/2025/1/e55433 (read 2026-10-26); abstract also at https://openaccess.city.ac.uk/id/eprint/34518/.
- **Design**: no control group, no randomisation. Three strands over Oct-Dec 2020, i.e., the first three months after launch and when the app was free: (1) brief in-app surveys at three monthly time points (the weekly quiz was replaced by a five-item university-labelled survey); from 3,717 unique participants only 440 (11.84%) completed the baseline "relationship check-up" plus all three surveys, at least seven days apart; (2) a 30-item web survey (n=745) invited through three in-app messages; (3) interviews (n=20). Outcome measure: Multidimensional Quality of Relationship Scale (MQoRS, 0-10), a custom measure developed for the study.
- **Headline numbers**: MQoRS 7.03 for users of more than three months versus 5.19 for new users (one week or less), "35.5% higher" (95% CI 31.1 to 43.7%). Only 13 survey respondents were new users. Of those using Paired more than one month, 64.3% (330/513) agreed the relationship felt stronger. Longitudinal data showed positive trends. Dose-response: more frequent and longer use associated with higher scores.
- **Authors' stated limits**: small scale; self-selected (more open to relationship care, more digitally literate); regular users over-represented; sampling precludes generalisation to all users; findings framed as proof of concept pending a randomised trial; mostly US/UK users; race, income and religion not collected.
- **Where "36%" comes from**: the March 2021 OU/Paired release (a two-page PDF, https://www.paired.com/press/paired-shown-to-increase-relationship-quality-by-36percent) says "data from more than 4,400 users" and "relationship quality increase by over a third (36%) after 3 months usage". The same release credits 98% agreeing they communicate openly, 85% credit-for-communication among daily users, 3x confidence resolving conflicts and 8 in 10 comfortable discussing sex (self-report). [inference] 36% and the paper's 35.5% are the same cross-sectional estimate, rounded; "improve by 36% using Paired" implies within-couple change, which the design does not prove. The paper does not contain "4,400"; its analytic samples are 3,717 / 440 / 745 / 20. The FAQ restates it as "4,400 couples" and "proven to work", whereas the 2021 release says "users".
- **Independence**: the OU says it funded the study; the paper states Paired had earlier given a modest sum to the OU for a small survey, one author (Gabb) was seconded to Paired as Chief Relationships Officer unremunerated, and no author received Paired funding during or since [academic]. Reasonable reading: academically conducted but not arm's-length; weakest link is design, not honesty.
- **Marketing as of 2026-10-26**: homepage "Couples see their relationship quality improve by 36% using Paired ... independent study ... 4,400 couples over 3 months"; research page adds 85%, "3x", "8/10" [first-party]. These describe an early app version, not the 2026 product with AI insights.
- **Wider evidence**: an independent 2025 systematic review and meta-analysis restricted to randomised trials found 15 eligible digital interventions, a moderate pooled effect across 6 studies, and heterogeneity [academic: https://pmc.ncbi.nlm.nih.gov/articles/PMC12482273/]. [inference] Paired and Agapé studies lack control arms, so they would not have met that review's inclusion criteria.

### 2.12 Launch and change timeline (2024-2026)
- 2024-01 Apple App of the Day [press]. 2024-07 onboarding A/B result [vendor]. 2024-08-27 rebrand: purple palette, new type, custom illustration with seven diverse illustrated couples; personalised Daily Checklist [first-party press]. 2024-11-12 Head of Relationships appointed [first-party].
- 2025-05-09 support articles introduce Relationship Insights (AI); launch date UNVERIFIED. 2025-08-11 free web "Couplish Translator" AI humour tool built on an August 2025 survey of 1,500 users (marketing, not core app) [first-party]. 2025-09 mental-load art campaign [first-party].
- 2025-11 to 2026-09: Streak Freeze and Premium recovery documented (help article 2026-09-22); Secret Missions in FAQ and reviews from 2026-04; Explore tab expert filter documented 2026-09-11 [first-party; review]. 2026-08 App of the Day again [first-party].
- Reviewers note feature removals: shuffle for daily questions removed (1-star, 2026-08), a free tier that "used to do games" (3-star, 2026-08) [review].

### 2.13 Review evidence summary (Tier-4)
- US feed sample: 500 reviews, 2025-06-26 to 2026-10-24: 259 five-star (52%), 112 one-star (22%), 33 two-star, 60 three-star, 36 four-star. Quarterly written-review mean: 3.33 (2025-Q3), 3.50 (Q4), 3.52 (2026-Q1), 3.95 (Q2), 3.74 (Q3), 3.41 (Q4 to date, n=29). UK feed (278 reviews, 2020-2026): 33% one-star. The store-average history is not retrievable, so I cannot give a true rating trend; only today's average (4.72 US) and the written-review trend above.
- Among the 145 one-two-star reviews: about 89 (61%) money-related terms; about 44 (30%) billing/cancel/trial/scam; about 28 (19%) explicit paywall/free-limit; about 12 (8%) repetition; about 10 (7%) too much sex/kink content; recurring: pronoun errors, AI concerns, crashes after updates, support not reachable.
- Among 295 four-five-star reviews: about 40% mention closeness/connection, 36% conversation/communication, 30% fun/cute, 19% learning new things, 16% daily habit, 15% quizzes/games, 7% long distance, 6% streaks (overlapping counts).
- Typical praise: conversations "you'd never normally have", long-distance rituals, a neutral facilitator for hard topics. Typical complaints: paywall, billing, repeated questions, sex-heavy content, partner reluctance, "100 questions behind" backlog feel (1-star, 2026-09).

### 2.14 What Atcha should learn from / avoid in Paired
**Learn**: sealed reveal plus a Discuss inbox with turn status; "why this helps" line; Explore filters by area/type/expert; "expert reviewed by" bylines; Daily Checklist as a fun/depth mix; Secret Missions as offline relational acts; editable answers; one subscription per couple; Timeline/Special Dates kept free; therapist channel.
**Avoid**: headline stat inflation; hiding price until after sign-up; premium-only streak recovery; unpair/reset limits that leave old partners' data; sex-heavy defaults with ineffective toggles; push copy readable by bystanders; AI-generated judgments of the relationship without provenance or opt-out; English-only content in non-English markets.

---

## 3. Other products

### 3.1 Agapé (agape / getdailyagape.com)
- **Loop**: one question a day, each with a different person (partner, friend, family); answers reveal when both respond; "reflect" questions with personalised feedback for solo/singles [first-party FAQ]. Began as an SMS service. Android and iOS, English only.
- **Scale/science**: iOS US 4.80 from 26,246 ratings. Founder Khadesha Okwudili; Chief Research Officer Ronald Rogge (University of Rochester) vets all questions [first-party FAQ]. A single-arm pilot of 405 couples (810 partners) over one month in the Journal of Family Psychology (2024): about 80% reported a more satisfying relationship; founders are stockholders and a conflict plan was used [academic: https://pubmed.ncbi.nlm.nih.gov/37982788/; Rochester release 2023-12-14]. It went viral via TikTok in early 2021 with 160,000+ installs overnight [academic/press release]. FAQ also claims "93% see benefits" from preliminary internal data [first-party].
- **Retention**: daily streak; points for response length, speed and 7-day bonuses redeemable as entries to monthly giveaways [first-party FAQ]; support manually restores broken streaks (many 5-star reviews praise this, 2023-2025) [review].
- **Content/personalisation**: thousands of questions; opt-in categories (long distance, reconnecting, checking in, engaged, religious, finances, parenting, pregnancy) [first-party]; ML personalisation claimed.
- **Visual**: editorial cream/orange, serif headings, social-proof tiles (screenshots viewed 2026-10-26).
- **Monetisation**: premium categories; US IAP annual $19.99 to $99.99, monthly $9.99/$14.99, lifetime $199.99 [first-party]. Store text still says "free to download and free to use"; reviews 2025-03 to 2026-08 say the app now demands a subscription or a promotional video to 7 contacts before the partner can use it [review]. Mismatch UNVERIFIED in-app.
- **Notifications**: daily; stuck notification badges reported (3-star, 2023-12).
- **Complaints** (last years): forced sharing gate, paywall, audio-only prompts with no text option (1-star, 2026-07), feature removals (1-star, 2025-05), streak glitches. **Praise**: simple, thoughtful questions, supportive customer service, streak restoration.
- **Learn**: single named research owner and a published pilot is a strong, checkable trust asset; multi-relationship use (friends/family) broadens retention. **Avoid**: viral gates that make a partner's first experience a chore; claims of "free" that don't hold.

### 3.2 Evergreen (evergreenapp.co)
- **Loop**: Today screen with daily questions, quizzes, lessons, weekly check-ins; plant/tree growth visual; points and streaks [first-party store text and screenshots].
- **Scale**: iOS US 4.82 from 54,691 ratings; English only; version 1.61 (2026-09). Indie origin hinted by a 2021 r/iOSProgramming post (Google snippet; weak evidence).
- **Monetisation**: "Unlimited access" IAP $9.99 to $69.99; reviewers report a free tier cut to one question a day (1-star, 2026-06) and halved activities (2023-12); trial-to-annual charge complaints [first-party; review].
- **Check-ins**: weekly check-in self-assessments; reviewers value reviewing results together (4-star, 2026-10) but say the "weekly" check-in froze for months (2-star, 2025-10; 3-star, 2024-10). A day-300 user wanted "no ability to see how our relationship has grown over time" fixed with a macro view and data export (2-star, 2024-01) [review].
- **Complaints**: content runs out ("completed all quizzes in about two months", 1-star, 2024-07); "still haven't figured out what the points are for" (1-star, 2023-11); a missed day removes that day's prompts (3-star, 2024-10); quiz answers started arguments (2-star, 2024-07).
- **Science**: "research-based insights" in store text; no verifiable study found. UNVERIFIED.
- **Learn**: weekly check-in is a good rhythm; keep cadence promises. **Avoid**: points without meaning; ephemeral daily prompts that vanish.

### 3.3 SumOne (sumone.co; Korean maker)
- **Loop**: daily question at a user-set time, reveal when both answer, EggMon companion that hatches and grows, pebbles currency to decorate its room, memo/diary pages, "birth certificate" memento, emotion tracker with an end-of-month report from helper character Hakoo, widgets [first-party store text]. 9 languages (EN, FR, DE, JA, KO, ES, TH, ZH, VI); iOS US 4.88 from 18,551 ratings; store text says "6 Million" users while a screenshot says "10M+" (inconsistent).
- **Retention**: character care, pebbles, daily question, notes. Heavy "fun/cute" praise (238 of 487 written reviews mention fun/cute/design-like terms).
- **Monetisation**: ads (43 of 487 reviews cite ads; complaints about one-minute ads for 3 pebbles, forced tracking prompts), subscription $5.99/month or $29.99/year, gems $1.99 to $11.99, one-time ad removal (praised, 5-star, 2024-01) [first-party; review].
- **Periodic review**: Hakoo monthly report exists in the store text; one reviewer could not find it again (4-star, 2024-07: "monthly hakoo report") and another mourned a removed "Summary of Hearts" (4-star, 2024-05) [review].
- **Visual**: warm peach and serif diary, 2D character; a 3D redesign drew anger (1-star, 2025-04).
- **Complaints**: ad overload, bugs after updates, login/account loss, repetitive questions, guilt mechanic that locks if ignored (1-star, 2025-01).
- **Learn**: a character plus monthly emotion recap is loved when delivered; a removed recap is mourned. **Avoid**: ad-gated pebbles; guilt; abrupt art-style changes.

### 3.4 Cozy Couples, Couple Joy, Widgetable (cute/widget/pet cluster)
- **Cozy Couples** (Clarity Applications; iOS US 4.84 from 46,500 ratings, English): share mood, love notes, photos, daily questions, games, bonsai and pet, stars to decorate a home, streak; premium "Plus"; stars packs $2.99 to $9.99; Streak Repair $1.99; annual plan $29.99 to $39.99 [first-party store]. Dark navy, pixel room (screenshots). Last-12-month written reviews: n=500, mean 4.04, 15% one/two-star. **Backlash (2026-07 to 2026-10)**: history of diary entries/notes/photos older than about two weeks locked behind subscription ("now ur making me pay to see all of it", 1-star, 2026-10), paid streak repair ("if you're neurodivergent, skip this app", 1-star, 2026-10), content running out ("lag between updates", 2-star, 2026-10), unreachable support for data recovery (1-star, 2026-09) [review].
- **Couple Joy** (HEARTBIT; iOS US 4.85 from 39,624): widgets, distance tracker, mood, journal, questions, streak, shared journal; Premium $12.99 to $39.99; Streak Repair from $0.99 to $3.99 [first-party]. Last-12-month mean 4.39, 11% one/two-star (n=398). Complaints: thin free tier, AI-generated images and questions (1-star, 2026-07; 3-star, 2026-05), unreliable location widget; one reviewer said rating "4/5 versus 5/5" on a statement led to a spat (1-star, 2026-07: "ruin your relationship") [review].
- **Widgetable** (Happeny; 15 languages; iOS US 4.92 from 387,437 ratings; Turkey 20,331): pets, sleep/mood widgets, distance widget, "Miss You", diamonds; Premium $1.99 to $19.99 [first-party]. [inference] The mass-market pattern is presence (widgets, pets, mood), not conversation; it dwarfs question apps by rating volume.
- **Learn**: presence rituals (mood, notes, home-screen widget) and a shared pet give daily light-touch use. **Avoid**: currency named "stars" tied to paywalls; locking history; paid streak repair; pets that punish absence.

### 3.5 Lovewick
- **Loop**: free card-style library of 1,000+ questions across six decks, 750+ date ideas, memories feed, reminders, journaling; unlock "goals" with cited studies [first-party https://www.lovewick.com]. iOS US 4.77 from 1,934 ratings; claims 350,000+ couples; English only; first release 2020-10-14.
- **Science positioning**: public "Research & Works Cited" page of dozens of academic references, with studies shown in-app when unlocking a goal [first-party https://www.lovewick.com/works-cited]. Best traceability in the set.
- **Monetisation**: Plus $9.99/month, $14.99/3 months, $29.99/year [first-party]. **Complaints**: July 2024 change cut free daily questions from ten to one ("from 10 free questions per day down to only 1 per day", 1-star, 2024-12); duplicates; notification-tap freezes [review].
- **Praise**: memories feed felt "like having a Spotify wrapped for the highlights of our relationship" (5-star, 2023-06) [review].
- **Learn**: cite studies at the moment of use. **Avoid**: cutting a free tier users already loved.

### 3.6 Between
- **Loop**: private messenger for two, shared photo/video/note storage, calendar, D-day counter, stickers/characters; Korean origin, first release 2011; iOS US 4.80 from 21,247 ratings; 6 languages [first-party].
- **Retention**: lock-in through history; many 7 to 10-year users ("indispensable", 5-star, 2026-10).
- **Monetisation**: Plus ($2.99/month; $24.99/year; lifetime $26.99) and hearts packs $0.99 to $8.99 [first-party IAP list]; paid characters and stickers (adorable Mochi characters praised).
- **Complaints (2025-12 to 2026-08)**: older photos gone or greyed, "Pictures since 2017 gone" (1-star, 2026-07); loss of tens of thousands of photos; unresponsive support (1-star, 2026-02, 2026-04, 2026-05); forced rating prompt (2-star, 2025-11) [review].
- **Learn**: characters plus a durable shared archive create the longest-lived usage in the category. **Avoid**: any data-loss event; no recovery communication.

### 3.7 Lasting (Talkspace)
- **Loop**: guided sessions (marriage-counselling style), reflect, discuss with partner; free "Foundations" (5 sessions); premium hundreds of sessions; live events in earlier years [first-party store text]. Bought by Talkspace on 2020-11-12 [press: BusinessWire]. iOS US 4.68 from 24,983 ratings, app last updated 2025-02-19.
- **Science**: "decades of research", "94% report stronger relationships", "3 million couples and families" (homepage, copyright 2022) [first-party; UNVERIFIED]. Gottman-informed content per third-party commentary.
- **Monetisation**: Premium US $11.99 to $79.99, Plus $19.99 to $89.99 (IAP list); 7-day trial; no price before download is a repeated complaint (1-star, 2026-06) [review].
- **Complaints**: sign-up bugs (password strength loops), time-stamp errors, an ex-partner's old answers appearing after a new relationship started (the reviewer felt "just another guy", 1-star, 2024-03, paraphrase), billing/cancel confusion; 55 of its 100 retrievable written reviews (window 2021-2026) are one-two stars [review].
- **Learn**: structured curriculum fits couples in distress. **Avoid**: letting a corporate owner's app go stale; old-partner data carry-over.

### 3.8 Gottman Card Decks (and the Gottman paid ecosystem)
- **Loop**: free decks of cards (22 decks, 1,000+ cards; Love Maps, Salsa, etc.); star favourites; no account loop [first-party store]. iOS US 4.83 from 1,679 ratings; English only; last update 2026-06-15; no IAP.
- **Praise**: "original, free, helpful tool"; counsellors recommend it; **Complaints**: text cut off on larger fonts (2-star, 2026-10), copy-paste errors in older versions, request for languages (4-star, 2026-09) [review].
- **Paid ecosystem (gottman.com, 2026-10-26)**: Gottman Assessment $45 (100+ questions; five areas plus an overall relationship satisfaction score); Relationship Adviser $169 (list $250) personalised plan; Relationship Coach bundles $99 to $139; Love Notes email; 30-day journal [first-party].
- **Learn**: free reference deck as a trust funnel; clinical framing for assessments. **Avoid**: no loop, no memory, no progress.

### 3.9 Love Nudge (5 Love Languages)
- Loop: quiz, nudges, goal tracking, "love tank" meters for each partner [first-party]. Moody Bible Institute; iOS US 4.58 from 18,425 ratings; last update 2024-07-19; IAP $9.99 "Learning the 5 Love Languages". Written reviews: 38% one/two-star (n=407 all-time), dominated by login/sync/notification bugs and missing onboarding; one couple gave up with "An app shouldn't add stress to a relationship" (1-star, 2023-08); another could not use it without entering a partner (2-star, 2024-01); one objected to binary gendered wording (1-star, 2023-08) [review].
- A 4-star user says logging goals in the moment can feel like checking a box (2025-08, paraphrase) [review].
- **Learn**: love-language framing is recognisable; meters need user control and low friction. **Avoid**: abandonware, partner-required onboarding.

### 3.10 Couply
- Loop: personality quizzes (love language, attachment, Enneagram, MBTI, communication style), daily questions, date ideas with calendar sync, AI relationship coach ("new for 2024") [first-party]. Named expert panel (Dr. Tara Suwinyattichaiporn, Dr. Shemena Johnson, Dr. Lisa Batten) on the site. iOS US 4.61 from 266 ratings; last update 2025-03-03; premium US $9.49 to $70.99.
- Complaints: only two free quizzes, bugs losing answers, no trial-end warning despite promise (1-star, 2025-03) [review].
- Learn: typology (attachment, love language) is a cheap shared-language hook. Avoid: personality labelling as a substitute for conversation.

### 3.11 Official (defunct)
- Loop: mood check-ins, daily Q&A, date planner, memory vault. Launched 2021; Bumble acquired it in May 2023 with "more than 368,000 couples" in 45 countries [press: fastcompany.com, 2023-05-18]. Shut down May 2025, recorded in Bumble's annual report [press: trendingtopics.eu, 2026-10-13].
- Praise echoes in later reviews ("i miss official", Paired 2-star, 2025-09) [review].
- Learn: corporate-owned niche apps can be switched off; users lose memories. Offer export and a stated end-of-life policy.

### 3.12 AI couples coaches (Maia, Yesi, Bonds, Connected, Flamme, Couply)
- **Maia** (YC W24; CEO Claire Wiley): AI chat/voice coaching, shared chat with an AI intermediary, "proactive insights", quizzes, expert-backed claim [first-party; YC page]. iOS US 4.79 from 380 ratings. 34 of 44 written reviews are five-star ("feels like talking to a therapist", 5-star, 2024-03) but 7 of the 9 written reviews from the last 12 months are one-star, mostly crash-on-launch or a failed "argument analyzer" [review]. IAP list $24.99 and $200.00 "Premium" (billing periods UNVERIFIED).
- **Yesi** (Turkish company, 9 languages incl. Turkish, launched 2026-02-16): individual session, partner session, joint session, "carries needs, never words", exercises; first session free; "not a therapist" disclaimer [first-party]. 4 ratings in Turkey.
- **Bonds** (Aug 2026 competitor blog): solo-start AI coaches named "Dr. Leo" and "Dr. Leah" using CBT/ACT/attachment ideas [first-party blog, competitor]. [inference] "Dr." titles on AI personas invite credibility challenges.
- **Connected** (2026): conversation recording with dual consent, then deletion; weekly AI insight; claims a validated CSI-4 satisfaction scale [first-party]; 104 US ratings, mixed ("AI generated slop", 1-star, 2026-05) [review].
- **Flamme**: AI coach modes, premium widgets; app store title uses the competitor name "Paired" in copy [first-party].
- **User sentiment on AI**: criticism of AI slop and AI images shows up in Paired, Couple Joy, Connected reviews; positive reports for Maia come from 2023-2024 and from a small base [review].
- **Learn**: conflict-time coaching is an unmet need (a third-party therapist rates conflict tools as the biggest gap, but he has a stake in Connected) [press, flagged]. **Avoid**: AI personas with doctor titles; training on intimate answers; AI-generated art in a warm product.

### 3.13 Couple-game apps
- Chouic "Couples Games & Challenges" (iOS US 4.89 from 23,281; since 2014): offline truth-or-dare with four intensity levels (soft, bold, hard, extreme), no ads, no tracking claimed; one-time unlock $9.99 plus subscriptions $4.99 weekly, $7.99 monthly, $14.99 yearly [first-party]. Complaints: paywalls on higher intensities, repeated purchases not restored, wrong genders on cards, questions about "other people" felt like bait (1-star, 2026-09); a 4-star reviewer asks that cards not repeat until the whole list is used (2026-04) [review].
- DeepQ, Lovify, Desire, Spicer: similar card/intensity/quiz models [first-party store pages]. [inference] The intensity ladder and no-repeat dealing are table stakes; consent framing is the differentiator.

### 3.14 2024-2026 entrants worth noticing (positioning signals only)
- **Connected** (launched 2026-03-15): daily question and reveal, mood check-in, gratitude, 6 assessments, conflict tools, weekly check-in with AI insight, monthly report, evolution report, 0-100 Connection Score, year in review each December [first-party https://www.connectedcouples.app/features]. No independent user evidence.
- **Mellow** (2026-03): daily mood check-ins, couple games, shared canvas, question decks, countdowns, "Letters to Future Us" sealed time capsules, "Relationship Wrapped" weekly and monthly recaps; Wrapped and letters are premium [first-party store text, ae store]. 0 ratings.
- **Bloom** (2020, 19 languages): daily shared question, "photo from the same day last year" once a year, monthly recap, shared journal, places map (premium) [first-party, do store]; 9 ratings.
- **Aperi** and **Bonds** blog posts (2026): claim the market gap is progression and solo-start respectively [competitor marketing]. Aperi says Paired's library is "wide rather than deep" and does not adapt (UNVERIFIED; also echoed by "same 10 questions reworded", Paired 1-star, 2025-07).
- **Amora** (2026-01; Tonkin Apps): one shared daily question, long-distance first, landing page in about 20 languages including Turkish [first-party].
- SEO note: the first Google page for "best couples apps 2026" is dominated by competitor-authored comparison posts (Skir, Kindred, Aperi, Bonds, Amourly, FeelClose, Growing Us). [inference] Organic discovery in English is crowded; Turkish-language results showed local store listings and a few translated landing pages instead.

### 3.15 Turkish market (iOS, 2026-10-26)
- Question-reveal apps are nearly absent by rating counts: Paired 133, Agapé 104, SumOne 161, Between 280, Couple Joy 573, Evergreen 13, Cozy 35, Lovewick 0 [first-party store data].
- Presence/counter apps dominate: Widgetable 20,331, noteit 19,475, Better Half Love Time Counter 12,788, Love Days 7,708, Couple Tree 1,115 [first-party store data]. [inference] Ratings are a proxy for installs plus prompt behaviour, so ratios are directional.
- **Tomurcuk** (Deer Studios; launched 2026-10-08; EN and TR; "made for Turkish couples"): same question to both at 8 pm by default; sealed answers open together; time-zone aware; tests (Fun Together, Romantic, Future Plans) with a compatibility score; weekly couple horoscope "Gokyuzu" (Mondays, harmony score); shared pet bud that wilts if ignored; E2E-encrypted chat; streaks; widget; "no analytics on your answers"; shared data deleted 30 days after a split [first-party store text; https://tomurcuk.app/]. 4 ratings. Closest direct competitor in language and mechanics.
- **Codeway "Couples"** (Turkish company, English app, 2022): expert-written daily questions, comparison game, quizzes, weekly subscription $2.99 to $4.99; last update 2025-09; US written reviews 30 of 44 one-star, citing paywalls, billing surprises, no new content for half a year [first-party; review].
- **Yesi** (AI, 9 languages), **Couplin** (chat/location/video, 6 languages incl. Turkish, Jan 2026), **Lovipy** (chat/questions/lists, EN, Mar 2026): small and local. [inference] No Turkish-language brand has scale in couples conversation; the astrology angle (compatibility and weekly horoscope) is already being tried.

### 3.16 Visual strategy, content architecture and notifications at a glance
Visual strategy is from App Store marketing art viewed 2026-10-26 (screenshots are first-party but are marketing, not the live UI); notification facts are mostly from store text or reviews, otherwise UNVERIFIED.

| Product | Visual strategy | Content architecture | Notifications |
|---|---|---|---|
| Paired | Signature purple, rounded cards, chat-style reveal mockups; Aug 2024 redesign added seven illustrated diverse couples and warmer type | Packs, quizzes, games, exercises, Journeys, Explore filters by area/type/expert; magazine on web | Daily prompt; partner-answered; Notification Preferences; upsell and explicit copy complaints |
| Agapé | Editorial cream and orange, serif headline, press-logo social proof | One-question-per-relationship feed plus opt-in categories | Daily; stuck badge reports |
| Evergreen | Pastel gradients, plant/garden growth on the Today screen, quiz screens | Today, quizzes, lessons, check-ins, "habits of resilient couples" | Daily; UNVERIFIED detail |
| SumOne | Warm peach, serif diary look, hearts, 2D then 3D EggMon character | Daily question, diary, notes, character room, monthly report | Chosen time of day; daylight-saving shift complaint (2-star, 2025-04) |
| Cozy Couples | Dark navy night-room, pixel pets, mood lights | Mood, notes, diary, games, pet/bonsai, home decor | Affection and action pings visible to partner |
| Couple Joy | Real couple photography, pastel category cards, large widgets; AI images in quizzes disliked | 3,000+ questions in themed cards, journal, widgets | UNVERIFIED |
| Lovewick | Dark monochrome with date photography and ideas feed | Card decks, date ideas, memories, goals | Notification-tap freeze reports |
| Between | Photo-first chat and album UI, characters/stickers | Chat, albums, calendar, D-day | UNVERIFIED |
| Lasting | Talkspace-style flat illustration of a couple at a table, press logos | Sessions, workshops, live events | Email-driven session prompts |
| Couply | Dark hero with press logos, couple photography, chat-style quizzes | Typology quizzes, questions, dates | Missing trial-end warning (1-star, 2025-03) |
| Gottman Decks | Bold colour-block icon cards | 22 decks, 1,000+ cards, favourites | None |
| Maia | Beige serif, chat UI, "AI built for couples" | AI chat, shared room, insights, games | UNVERIFIED |
| Widgetable | Pastel pets, mint and peach | Widget gallery, pets | Widget-led, not push-led |
| Tomurcuk | Plant/bud pet, Turkish copy | Question, tests, horoscope, chat, pet | 8 pm default, per-time-zone |

[inference] Three visual strategies recur: photography (Couple Joy, Lovewick, Between), illustrated or character systems (Paired, SumOne, Cozy, Widgetable, Between's Mochi), and clinical/editorial (Lasting, Maia, Agapé, Gottman). Only SumOne and Between demonstrate characters with strong emotional attachment; art-style changes are punished (SumOne 3D). Paired's cast of seven couples is the closest analogue to a recurring pair, and Atcha's Hilo and Selo pair would stand out as a single pair rather than a cast.

---

## 4. Monthly/periodic review, check-in, health report, journal, recap: what exists and how users react

| Product | What it offers | Evidence of reaction |
|---|---|---|
| Paired | Weekly AI Insights (premium; needs both partners' conversations); quizzes to "track relationship satisfaction over time"; check-up at onboarding (2020) | Praise for a weekly strengths-and-weaknesses summary with "things to try" (5-star, 2025-11). Failure: "blamed me for every single issue" while postpartum (3-star, 2025-08); locked after 7 days (3-star, 2025-09); no action steps (1-star, 2026-03; 1-star, 2026-05; 4-star, 2026-05 wants tips for low scores) |
| Evergreen | Weekly check-in quizzes; points/streaks | Valued when it refreshes (4-star, 2026-10); frozen for months (2-star, 2025-10); users want a macro view/export at day 300 (2-star, 2024-01); weekly check-ins should stay free (4-star, 2024-04) |
| SumOne | End-of-month emotion record from Hakoo; diary pages | A reviewer sought it again and a "Summary of Hearts" feature was mourned when removed (4-star, 2024-05, 2024-07) |
| Lovewick | Memories feed | "Spotify wrapped" comparison, positive (5-star, 2023-06) |
| Cozy, Between, Couple Joy | Diary, photos, journal | Look-back is a core love; paywalling it caused the loudest 2026 backlash |
| Agapé | Past-answer history | Users ask where the history of 400+ answered questions is (4-star, 2026-01) |
| Lasting | Sessions, workshops; past workshops not re-viewable | A reviewer wants past workshops to be retrievable (5-star, 2022-05) |
| Connected, Mellow, Bloom (2026) | Weekly/monthly reports, Wrapped, "this day last year", sealed letters | No independent reaction evidence; tiny bases; reports and letters are premium-gated |
| Gottman | $45 Assessment (100+ items, overall satisfaction score) and a professional Relationship Checkup | Clinical, paid, periodic re-assessment is the professional norm; not a consumer ritual [first-party] |
| Love Nudge | "Love tank" meters | High bug/confusion rate; one reviewer felt logging was like "checking a box" [review] |
| Official (defunct) | Mood check-ins | Shut down May 2025 |
| Etsy printables | "Couples Check-in and Review" year-in-review files, sold as companions to Paired/Agapé (listing 2025-01-10) | Demonstrates offline demand for a periodic ritual [press/marketplace snippet] |

**Synthesis for the monthly-review feature [inference, grounded above]**
1. Demand is for looking back and for a next step, not for a number. No evidence of users asking for a relationship health score; evidence of users asking for history, summaries, strengths, and "what to try".
2. Failure modes seen in the wild: blame (AI summarising one partner's complaints), silent failure (feature locked or stale), cadence not kept (weekly that isn't weekly), removed or paywalled recaps, and results with no suggested conversation.
3. Peer-reviewed support for what to measure: relationship-specific variables such as perceived partner commitment, appreciation, sexual satisfaction and conflict predicted relationship quality across 43 longitudinal studies (Joel et al., PNAS 2020, https://pubmed.ncbi.nlm.nih.gov/32719123/, abstract read) [academic]. A monthly check-in on those dimensions is better grounded than a "compatibility %".
4. Safety: partner-asymmetric disagreement surfaced in a shared recap is a conflict starter; evidence of this class of harm exists in Paired reviews ("used as a platform to criticize", 3-star, 2026-04; "If you or your partner would feel attacked...", 5-star, 2026-05, paraphrased).

---

## 5. Badges, mementos, levels, scores: reception and backlash

- **Loved**: characters and rooms tied to shared history (SumOne EggMon and birth certificate, Between Mochi characters, Cozy home), time-stamped look-backs, long streaks as pride (Paired 300 to 1,200 days; Agapé).
- **Resented**: paying to repair a streak (Cozy $1.99, Couple Joy $0.99 to $3.99, Paired premium-only recovery, a reported $1.49 charge), paying to see your own history (Cozy), art-style changes (SumOne 3D), points with no obvious use (Evergreen), ads for in-app currency (SumOne), guilt for ignoring a character (SumOne), streak anxiety and time-zone bugs (Paired, Agapé), requests to opt out of streaks (Agapé 4-star, 2023-12).
- **Comparative scoring in sensitive topics**: Paired games declare a winner (a press reviewer warns it can get "dicey" if one partner always loses [press, paraphrase]); a Paired 1-star calls rate-your-partner items "torture" without follow-up (2025-08); a Couple Joy reviewer got into a quarrel over a 4/5 versus 5/5 (2026-07); Evergreen quiz answers started an argument (2-star, 2024-07). There is no evidence of a large-scale public backlash against a single relationship-health score, mainly because mainstream apps do not show one (Connected's 0-100 score is new). [inference] The pattern is that any number that can make one partner look less committed than the other is risky.
- **Streak as commitment signal**: partner-visible streaks read as commitment evidence and hurt some couples [academic: JMIR].
- **Pets that punish absence** are being relaunched (Tomurcuk's bud wilts) after SumOne users described guilt.

---

## 6. Common category weaknesses with evidence

| Weakness | Evidence |
|---|---|
| Partner does not join / stops | Paired: "if your partner doesn't do it, it's nothing you can do" (1-star, 2026-05); spouse refusal after sexual-topic prompts (title "Only works if your spouse participates", listed as 5-star, 2026-02); partner deleted app and erased the user's logged answers (1-star, 2026-09). Agapé: invite gate frustrated partners (2-star, 2026-04). Lasting: spouse could not create an account (1-star, 2024-02). Mainstream review lists "both partners on board" as the only drawback [press] |
| Content runs out or repeats | Paired 1-star (2025-07) "same 10 questions reworded"; Evergreen quizzes finished in two months (1-star, 2024-07); Cozy: "run out of things to do fast" (2-star, 2026-10); Codeway: no new content for about six months (1-star, 2024-05); Connected: same question repeated (3-star, 2026-09); Chouic: wants no repeats until list is exhausted (4-star, 2026-04); regex shows repetition in about 5% of Paired written reviews and about 8% of its one-two-star ones |
| Homework fatigue | Paired: backlog "100 questions behind" (1-star, 2026-09); Evergreen: missed day removes prompts (3-star, 2024-10); SumOne: guilt and lock (1-star, 2025-01); competitor blog says Paired felt like homework by week two [press, competitor, low weight] |
| Paywall resentment | Largest cluster in every mid-size app (see 1.3). Examples: Lovewick 10 to 1; Evergreen halved; Paired "used to be free"; Agapé 7-contact gate; Cozy history lock; Couply two free quizzes; Codeway weekly price. Hidden-price and trial-trap complaints: Paired, Evergreen, Lasting, Codeway, Couply. [press] The US FTC reached a $14M settlement with Match Group in Aug 2025 over deceptive advertising, cancellation and billing practices; regulatory attention to cancel flows is real |
| Shallow or cringe questions | Paired: "cosmo quiz" (1-star, 2026-09), "vague, could be taken any type of way" (1-star, 2026-09), Chouic ragebait, Evergreen "campy" (2-star, 2025-04), Gottman "lazy questions" (2-star, 2020) |
| Cringe or unwanted AI | Paired "AI slop" (1-star, 2025-11), no AI opt-out (1-star, 2026-03); Couple Joy AI images and questions (1-star, 2026-07); Connected "AI generated slop" (1-star, 2026-05) |
| Notification spam / indiscretion | Paired upsell notifications (1-star, 2026-05), bystander-visible sex push copy (3-star, 2026-04), unreliable delivery (1-star, 2026-08); Love Nudge notification bugs; Agapé stuck badges |
| Feeling judged / conflict | Paired 3-star 2025-08 (blamed), 3-star 2026-04 (resentment), 1-star 2025-08 (rate your partner); Couple Joy 1-star 2026-07; Evergreen 2-star 2024-07 |
| Data loss, history, old-partner carry-over | Between photo loss (many 2025-2026); Official shutdown; Lasting old partner's answers (1-star, 2024-03); Paired no reset (support); Cozy history lock |
| Safety, consent, inclusion | Paired abuse-resource criticism (1-star, 2026-10); toggles not respected; pronoun errors; Love Nudge non-inclusive wording; religion category requests; lock-screen sexual copy |
| Support | Paired AI chat bot support and refund friction; Evergreen email-only; Between non-responsive; Cozy no response on data recovery |

---

## 7. Comparison matrix (snapshot 2026-10-26; iOS US ratings count in parentheses)

| Product | Loop | Retention | Personalization | Monthly/periodic review? | Badges? | Pricing | Science claim | Biggest weakness |
|---|---|---|---|---|---|---|---|---|
| Paired (209,762) | Daily question, sealed reveal, quizzes, games, packs, Journeys, Secret Missions | Streak with freezes, partner-answered pings, Daily Checklist | Stage and topic segments; AI weekly Insights | Weekly AI Insights (premium); monthly quizzes UNVERIFIED | No badges; streaks | Free 1/day; premium US $14.99 monthly, $39.99 to $79.99 yearly | OU/Brighton 36% (weak design); named experts | Billing/paywall trust; repeats; one-sided when partner absent |
| Agapé (26,246) | One question a day with chosen people | Streak, points for giveaways | ML plus opt-in categories | No | Points | Annual $19.99 to $99.99; lifetime $199.99 | Rogge pilot n=405 (single-arm) | Free-to-use claim versus invite/pay gate |
| Evergreen (54,691) | Today: questions, quizzes, lessons, check-ins | Points, streak, plant growth | Light | Weekly check-ins (often stale) | Points | $9.99 to $69.99 | "Research-based" UNVERIFIED | Free tier cuts; content ends; cadence broken |
| SumOne (18,551) | Daily question plus EggMon | Pebbles, character care | Time of day, categories | Monthly emotion report (hard to find) | Pebbles, certificate | $5.99/mo, $29.99/yr, gems; ads | None | Ads and bugs |
| Cozy Couples (46,500) | Mood, notes, pet/bonsai, questions | Stars, streak, home | Minimal | None | Stars | Plus ~$30 to $40/yr; repair $1.99 | None | History paywall |
| Couple Joy (39,624) | Widgets, journal, questions | Streak, distance | Minimal | None | Streak | $12.99 to $39.99; repair $0.99+ | None | Free tier thin; AI imagery |
| Lovewick (1,934) | Card library, date ideas, memories | Free library | Decks by theme | No (feed as recap) | Goal unlocks | $29.99/yr | Public works-cited | Free cut 10 to 1 |
| Between (21,247) | Private messenger plus archive | Lock-in via history, characters | Low | No | Characters | $2.99/mo, $24.99/yr | None | Photo loss events |
| Lasting (24,983) | Guided sessions | Curriculum, reminders | Topic path | No | No | $11.99 to $89.99 | "94%" UNVERIFIED | Stagnant app; billing/sign-up |
| Gottman Decks (1,679) | Free cards | None | None | Paid Assessment $45 | No | Free | Gottman research | No loop |
| Love Nudge (18,425) | Love-language nudges | Meters, goals | Love language | No | Meters | $9.99 | Chapman framework | Abandonware, bugs |
| Couply (266) | Typology quizzes, AI coach | Quizzes | Typology | No | No | $9.49 to $70.99 | Named panel | Thin free; bugs |
| Official (gone) | Mood, Q&A, dates | Memory vault | Low | Mood check-ins | Unknown | Unknown | None | Shut down 2025 |
| Maia (380) | AI chat, shared room | Availability | AI data | "Proactive insights" claimed | No | $24.99 / $200 | "Expert-backed" | Crashes |
| Connected (104) | Question, assessments, AI | Check-ins, score | AI recs | Weekly, monthly, year in review (claimed) | Score | Premium | Validated scales (claimed) | Unproven; AI-slop complaints |
| Tomurcuk (4) | 8 pm shared question, tests, horoscope, pet | Streak, pet wilt | Time zone | Weekly horoscope score | Pet, seeds | UNVERIFIED | None | Brand-new, unproven |
| Chouic games (23,281) | Truth/dare ladder | Intensity packs | Gender names | No | No | $9.99 unlock plus subs | None | Paywalled intensity |

---

## 8. Ten opportunities Atcha can own

1. **Turkish-native depth in a market where question-reveal apps barely register** (Paired 133 ratings; Widgetable 20,331). Own topic coverage, tone and rituals locally (family involvement, anniversaries, festivals), plus 6 more languages Paired does not offer. Tomurcuk shows the race has started [first-party store data, inference].
2. **An action-first monthly review**: strengths first, one shared conversation to have, one small mission; both partners see identical text; no AI blame; no number needed. Evidence: insight-to-action complaints; Joel et al.-style dimensions as the check-in content.
3. **A keepsake guarantee**: never lock a couple's own history behind a paywall; export (book/PDF); defined behaviour on unpair, break-up and death; shutdown policy. Counter-positioning against Cozy, Between, Official.
4. **Solo-start with a warm partner on-ramp**: reflect-style prompts that deliver value alone, then a no-guilt invite that survives the partner's delay. Gap in Paired's funnel.
5. **A stable, honest free tier and pricing**: price visible before sign-up, one couple price, in-app cancel, trial-end reminder, no weekly plans, no price shrink after adoption. The top complaint class.
6. **Traceable science**: "Reviewed by" bylines, per-item citations at the moment of use (Lovewick model), a plain "what we know/don't know" page, and an honest first measurement of Atcha itself. Avoid unattributed percentages.
7. **Consent-aware intimacy**: toggles that work, per-category pause, discreet lock-screen copy, stage and life-event awareness (infertility, no children, faith), safety framing for sealed answers. Directly addresses Paired's recurring complaints.
8. **Real progression instead of a wide library**: stage-based paths and no repeat across games/packs (already a content-direction rule). Evidence: repeat complaints and competitor claims of "wide not deep" (flag as marketing).
9. **Shared, forgiving rhythm**: couple-level week rhythm with a shared pool of pauses, credit for depth (any discussion), and an opt-out; no partner-visible individual streak comparison.
10. **Time capsule and year-in-review as the premium-feeling but free-to-keep ritual**: sealed letters and "this day last year" are being copied by 2026 entrants but unproven; Atcha's quality (writing, illustration of the Hilo and Selo pair, in-language) can set the bar.

## 9. Five things competitors do that Atcha should NOT copy

1. **Monetising loss aversion**: paid streak repair, premium-only recovery, weekly subscriptions, pets that wilt.
2. **Shrinking the free tier after adoption and hiding price until after sign-up**; viral invite gates (Agapé's 7 contacts).
3. **Holding memories hostage or risking them**: locking history (Cozy), unrecoverable photo loss (Between), unannounced shutdowns (Official).
4. **Unverifiable science and AI theatre**: headline percentages from self-run surveys, "improve by 36%" from a cross-sectional study, AI "doctor" personas, AI-written verdicts without provenance, AI images in a warm brand, no AI opt-out.
5. **Comparative scoring and indiscreet nudges**: partner-visible streak comparison, winner/loser games on sensitive topics, rate-your-partner items without follow-up, compatibility percentages, upsell pushes and explicit push copy on the lock screen.

---

## 10. Main uncertainties (UNVERIFIED list)

- Paired retention, partner-pairing rate and paying-subscriber numbers: none public.
- Paired "$30/month" price claims; Paired paid streak SKU ($1.49) not in the store list.
- Launch date of Paired's AI Relationship Insights (support article is dated 2025-05-09).
- Whether Paired has monthly start/end-of-month quizzes today (one 3-star review implies it).
- Agapé's current free/paid gating in-app (store text and reviews conflict).
- All competitor-stated percentages (Agapé 93%/97%, Lasting 94%, Paired 89% in a rival's blog).
- Tomurcuk's pricing and traction; Evergreen's science; Maia's price periods; Lasting's 2026 roadmap.
- Reddit threads were not read; no community-forum text beyond Google snippets.
- Review regex counts are approximate; windows differ.

## Source index (accessed 2026-10-26 unless noted)
Paired: https://www.paired.com, /frequently-asked-questions, /experts, /research, /press (and /press/paired-shown-to-increase-relationship-quality-by-36percent, /press/paired-rebrand-announcement, /press/ai-powered-couplish-translator-to-decode-the-secret-language-of-couples), /for-therapists, /privacy_policy.html, support.paired.com articles 164616, 164621, 164627, 164629, 164630, 164632, 164633, 164634, 164636, 164637, 164638, 164643, 164644, 164646, 164649, 317027; App Store https://apps.apple.com/us/app/paired-couples-relationship/id1469609343; Google Play https://play.google.com/store/apps/details?id=com.getpaired.app.
Academic: https://mhealth.jmir.org/2025/1/e55433; https://openaccess.city.ac.uk/id/eprint/34518/; https://research.open.ac.uk/news/couple-relationships-improved-through-digital-intervention; https://pubmed.ncbi.nlm.nih.gov/37982788/; https://www.rochester.edu/newscenter/can-relationship-app-improve-romance-571032/; https://pmc.ncbi.nlm.nih.gov/articles/PMC12482273/; https://pubmed.ncbi.nlm.nih.gov/32719123/.
Press/vendor: https://www.womanandhome.com/health-wellbeing/paired-app-review/; https://www.thequalityedit.com/articles/paired-app-review; https://www.revenuecat.com/blog/growth/three-of-the-ways-that-paired-4x-revenues; https://amplitude.com/blog/paired-amplitude-engagement-retention; https://www.fastcompany.com/90897985/bumble-acquires-official-an-app-that-helps-couples-strengthen-their-relationship; https://www.trendingtopics.eu/bumble-once-worth-14-billion-sells-for-1-3-billion/; https://www.businesswire.com/news/home/20201112005199/en/Talkspace-Announces-Acquisition-of-Leading-Relationship-Counseling-App-Lasting; FTC Match Group settlement (search result, ftc.gov press release 2025-08).
Competitors: https://www.getdailyagape.com/faq; https://couples-research.com/agape/; https://www.lovewick.com and /works-cited; https://www.couply.io; https://couplejoyapp.com; https://www.getlasting.com; https://www.gottman.com (checkup, assessment, adviser, coach); https://www.connectedcouples.app/features; https://tomurcuk.app/; https://tryamora.app/tr; https://www.ycombinator.com/companies/maia; Apple iTunes Search/Lookup/RSS endpoints (ratings, descriptions, IAP lists, reviews) for ids 1469609343, 1507907556, 1573360122, 1469506430, 6463766369, 1624758651, 1516199115, 458035189, 1225049619, 1292398843, 495326842, 1484241314, 6462700876, 1639783467, 6811877650, 6743806900, 1641107226, 933524873, 6758622511, 6758855358, 1583601044.
Competitor-authored posts (flagged, low weight): getaperi.com/blog/paired-app-review; heybonds.com/paired-app-review/; feelclose.app/blog/paired-couples-app-review; flamme.app/blog/official-app-for-couples-closes-may-9-here-are-the-best-alternatives-you-should-use-instead/.
