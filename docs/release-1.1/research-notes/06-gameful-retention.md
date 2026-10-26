# 06 - Gameful design, retention ethics and digital couple interventions: verified evidence base for Atcha 1.1

Prepared 2026-10-26. Research only. Nothing under /Users/selmanyilmaz/atcha-run was read or changed, and no build or app code was run.
This file replaces the earlier planned path `06-gameful-retention-ethics.md` (coordinator asked for `06-gameful-retention.md`, wrap-up now).

## Method, tool limits and tags

- **Tooling caveat.** WebSearch and WebFetch both failed in this session (model error on the tool side). Verification was done instead with direct HTTP lookups: Crossref (metadata for every academic reference), OpenAlex / Semantic Scholar / Europe PMC (abstracts, some open full texts), arXiv, SEC EDGAR, Federal Register, legislation.gov.uk, mevzuat.gov.tr, the EU Cellar service, the EU Better Regulation API, Apple/Google developer pages, and company pages. Search-engine scraping did not work (rate limits / junk results), so discovery was by targeted DOI and title queries. Any item I could not open is flagged.
- **Evidence tiers.** T1 = meta-analysis, systematic review, peer-reviewed primary study. T2 = books, major reviews, professional bodies, regulators and statutes. T3 = large reputable institutional data (SEC filings, official statistics). T4 = practitioner blogs, vendor reports, company claims (weak, labelled as such).
- **Verification flags in the reference list.** [V] metadata verified in Crossref AND abstract or full text read this session. [M] metadata verified in Crossref only (abstract/full text not read; I cite only the title-level claim). [S] a key figure verified through a secondary open source quoting it. [P] preprint. [W] web or statute page fetched 2026-10-26. [U] could not verify.
- **Strength labels** HIGH / MEDIUM / LOW refer to how well the *specific claim for Atcha's context* is supported, not to how good the cited study is in its own domain.
- Direct quotes are avoided; findings are paraphrased from abstracts and papers.

---

## 0. Bottom line

1. **Gamification works a little, briefly, and mostly on activity counts, not on the things Atcha cares about.** Meta-analyses show small-to-moderate average effects on engagement-type outcomes (Sailer & Homner 2020: g = .25 behavioural, .36 motivational, .49 cognitive; Mazeas 2022: g = .42 on physical activity, falling to g = .15 about 14 weeks after the intervention ended; Six 2021: no added benefit of gamification elements for depression apps or adherence). Novelty decay is documented (Rodrigues 2022: gamification effect fell after about 4 weeks, partly recovered by weeks 6-10). Nothing found tests gamification inside a couple product with a relationship outcome. Confidence in transfer to Atcha: LOW.
2. **The couple-intervention evidence points to structure, not game loops.** The best pooled estimate for digital couple programs is Kernova et al. 2025: Hedges g = 0.42 (6 of 15 RCTs poolable, I-squared = 65.75%, most trials rated "some concerns" or high risk of bias). The strongest and most consistent programs (OurRelationship, d = 0.69 in the first RCT) are time-limited, goal-directed arcs with light coaching. Coaching raised completion, but an automated coach did about as well as a human one in a 740-couple trial (Le 2023: d = 0.40 vs 0.46). That supports Atcha's weekly-arc design and argues that "a content library plus streaks" is the weaker model.
3. **Streaks: avoid loss-based, daily, partner-visible streaks.** Streaks can raise usage (Aulagnon 2025, 60,000-student RCT, using messages that *highlight* streaks), but the evidence also shows dependency and fragility (Renfree 2016), hollow compliance (Snapchat "streak snaps"), injury-ignoring persistence (Curran 2024), and, in the only couple-app evaluation with qualitative data on streaks, partner streak comparison read as a commitment signal and caused friction (Aicken 2025). Duolingo's own blog says breaking a streak can demotivate and fear of losing one can stop people starting. Use a *private, forgiving weekly rhythm* instead.
4. **Mementos beat badges.** Badges and points are best read as informational feedback at best, and expected, engagement-contingent tangible rewards undermine intrinsic motivation (Deci, Koestner & Ryan 1999: d = -0.40 / -0.36 / -0.28 for engagement-, completion-, performance-contingent rewards). A memento is a record of a real shared moment: recalling real relationship memories raises warmth and closeness (Alea & Bluck 2007), and self-made things are valued when completed (IKEA effect). No retention effect of mementos has been measured (LOW), but the mechanism is aligned with the north star.
5. **A monthly review is plausible but indirectly supported (LOW-MEDIUM).** Support comes from temporal-landmark research (Dai 2014/2015), progress-monitoring meta-analysis (Harkin 2016: d+ = 0.40), periodic couple check-ups (Marriage Checkup, annual), brief reflective exercises (Finkel 2013; Slatcher & Pennebaker 2006), and partner-support research (Vowels & Carnelley 2022: r = .25). Two cautions: anticipated landmarks can *reduce* effort on ongoing goals unless people are reminded of their contributions (Koo, Dai & Song 2019), and no trial tests a monthly cadence. Design it as an offline ritual with a lookback of real shared moments.
6. **Notifications: sparse, batched, user-controlled, private.** Evidence: batching to three times a day improved well-being, while no notifications at all raised anxiety/FoMO (Fitz 2019); higher push frequency raised uninstalls in a 17,500-user experiment (Wohllebe 2021); tailored prompts have small effects that decay (Bidargaddi 2018: +3.9% next-day engagement; Klasnja 2019: effect diminished). Time-based reminders support repetition but hinder habit formation, while event-anchored cues build automaticity (Stawarz 2015). Apple's own guidance says do not send repeated notifications for the same thing and keep sensitive content out of notifications.
7. **Law and platform rules make the "no manipulation" stance also the safe stance.** EU UCPD bans false limited-time claims per se (Annex I, point 7) and treats exploitation of a consumer's grave circumstance and onerous exit barriers as aggressive (Art. 9(c), 9(d)). Turkish Consumer Law 6502 Art. 52(4) forbids a cancellation method harsher than the sign-up method, and Art. 62 reverses the burden of proof for unfair commercial practices. KVKK Art. 6 and GDPR Art. 9 classify sexual-life data as special category, which matters for the intimacy pack and any archive. The US federal click-to-cancel rule was vacated (8th Cir., 8 July 2025) but ROSCA and FTC Act section 5 remain.
8. **Metric advice.** Replace time-in-app and DAU with a pair-level "Shared Moment" north star and an off-app transfer measure (section 11). "Effective engagement" (enough to achieve the intended outcome, not more) is the field's own recommendation (Yardley 2016). Beware that any "meaningful interaction" proxy can itself be gamed (Facebook's 2018 pivot; Wrapped users playing to the algorithm).
9. **Biggest uncertainties:** no RCT of any gamified couples app; no data on streak anxiety in couples; no evidence for monthly cadence specifically; no reliable public retention benchmarks for couple apps or for memory/recap features; the legal applicability of DSA Art. 25 to a private two-person app is unclear.

---

## 1. Self-Determination Theory (SDT): the design spine

### Findings
- **Core theory.** Satisfying autonomy, competence and relatedness supports motivation and well-being; thwarting them produces diminished motivation and ill-being (Ryan & Deci 2000 [V]). Need *thwarting* (active undermining) is distinct from low satisfaction and has its own measure (Bartholomew 2011 [V]); Vansteenkiste, Ryan & Soenens 2020 [M] is the current statement of basic psychological need theory.
- **Rewards and overjustification.** Lepper, Greene & Nisbett 1973 [V]: children who expected a reward for drawing later showed less intrinsic interest than those with unexpected or no reward. Deci, Koestner & Ryan 1999 [V] meta-analysis (128 studies): engagement-contingent (d = -0.40), completion-contingent (-0.36) and performance-contingent (-0.28) rewards undermined free-choice intrinsic motivation; all tangible and all expected rewards did too; positive verbal feedback *enhanced* it (d = 0.33 free choice, 0.31 self-reported interest). A published comment disputes the meta-analytic handling (Lepper, Henderlong & Gingras 1999 [M]). Cerasoli, Nicklin & Ford 2014 [V] (k = 183, N = 212,468) shows intrinsic motivation and incentives *jointly* predict performance: intrinsic motivation better predicts quality, incentives better predict quantity, and intrinsic motivation matters less when incentives are directly tied to performance (crowding out). Reading: the undermining effect is real but conditional; informational, non-controlling feedback is safe; contingent tangible rewards are the risk.
- **Intimate contexts.** Patrick et al. 2007 [V]: need fulfilment predicts relationship functioning; relatedness was the strongest unique predictor in Study 1; both partners' need fulfilment mattered (Study 2); in a diary study, autonomous reasons for being in the relationship mediated post-disagreement relationship quality. Knee et al. 2013 [V] frame SDT as a theory of relationship functioning. Deci et al. 2006 [V]: *giving* autonomy support predicted the giver's relationship quality over and above receiving it, and was the stronger predictor of well-being. Approach versus avoidance motives: avoidance motives for sacrifice reduced personal and relationship well-being (Impett, Gable & Peplau 2005 [V]); avoidance goals predicted declining satisfaction over time, approach goals the opposite (Impett et al. 2010 [V]). Reward logic applied to affection is a known worry: Seligman, Fazio & Zanna 1980 [M] tested extrinsic reward salience on liking and loving (findings not retrieved, UNVERIFIED). Market-versus-social-norm work: a fine for late pick-ups *increased* lateness and did not reverse when removed (Gneezy & Rustichini 2000 [V]); mixed markets behaved like monetary ones (Heyman & Ariely 2004 [V]).
- **Health/wellbeing apps.** Ntoumanis et al. 2021 [V]: 73 SDT-informed health-domain experiments; small-to-medium changes in most SDT constructs, behaviour changes at end and follow-up, small positive physical and psychological health effects; increases in need support and autonomous motivation (not controlled motivation) were associated with behaviour change; effects "modest and heterogeneous". (I did not verify what share was app-delivered.)
- **Need-supportive digital design.** Peters, Calvo & Ryan 2018 [V] (METUX model: needs matter at adoption, interface, task, behaviour and life spheres) is conceptual, no effect sizes. Villalobos-Zuniga & Cherubini 2020 [V] coded 208 behaviour-change apps into 12 SDT-classified features (taxonomy only). Sailer et al. 2017 [V], an RCT in an online simulation, is the most useful element-level evidence: badges, leaderboards and performance graphs raised competence satisfaction and perceived meaningfulness; avatars, meaningful stories and teammates raised relatedness; perceived decision freedom was *not* raised by the tested elements. Przybylski, Rigby & Ryan 2010 [V] and Ryan, Rigby & Przybylski 2006 [M] show games pull through need satisfaction (a point about why "engagement" can be healthy or not).

### Strength
- SDT as the explanatory frame for relationship functioning and health behaviour change: **HIGH** (many studies, a 73-study meta-analysis).
- SDT-derived rules for *app feature design*: **MEDIUM** (element-level causal evidence is sparse; Sailer 2017 is one lab-style study).
- SDT applied to gamified couple products: **LOW** (nothing found).

### Caveats
Meta-analytic effects are small-to-medium and heterogeneous; overjustification effects are context-dependent; Sailer 2017 is a simulation task, not a long-term app.

### Ethical verdict for Atcha: USE (as the design spine)
**Design rule:** every mechanism must pass a need test. Autonomy: chosen, skippable, never framed as owed (no "you should"). Competence: informational feedback ("you two explored 3 topics this month") instead of grades. Relatedness: connection runs *between partners*, not between a user and the app or the mascot. Do not attach contingent tangible rewards to intimacy behaviours. Praise-like, informational recognition of real shared moments is acceptable.

---

## 2. Gamification: effectiveness, harms, and where the line is

### 2.1 Effectiveness and durability

| Source | Result | Tier / flag |
|---|---|---|
| Hamari, Koivisto & Sarsa 2014 | Review: positive effects, strongly dependent on context and user | T1 [V] |
| Koivisto & Hamari 2019 | 819 studies; results lean positive but mixed results are "remarkable"; points/badges/leaderboards dominate | T1 [V] |
| Sailer & Homner 2020 | g = .49 cognitive (k = 19, N = 1,686), .36 motivational (k = 16, N = 2,246), .25 behavioural (k = 9, N = 951); motivational and behavioural less stable in high-rigour subsplit; game fiction and social interaction moderate behavioural effects; competition *combined with* collaboration worked | T1 [V] |
| Bai, Hew & Huang 2020 | 30 interventions, 3,202 participants, g = 0.504 (education) | T1 [S, abstract partly retrieved] |
| Johnson et al. 2016 (health/wellbeing) | 19 papers: 59% positive, 41% mixed, mostly moderate-or-lower quality | T1 [V] |
| Looyestyn et al. 2017 | 15 studies, N = 10,499; 12/15 positive on engagement; call for rigour on sustained engagement | T1 [V] |
| Mazeas et al. 2022 | 16 RCTs, N = 2,407: g = 0.42 overall; 0.23 vs active non-gamified control; 0.15 at follow-up (~14 weeks) | T1 [V] |
| Six et al. 2021 (depression apps) | 38 studies, n = 8,110; apps g = -0.27; number of gamification elements did *not* change symptoms or adherence | T1 [V] |
| Litvin et al. 2020 (eQuoo RCT) | 358 people, 5 weeks; gamified app improved resilience and, at 90% adherence, retained 21% more participants than controls | T1 [V] |
| Cheng et al. 2019 | 70 papers/50 apps; notes critique that mental-health gamification leans on behaviourist reinforcement | T1 [V] |
| Edwards et al. 2016 | Only 64 of 1,680 health apps gamified; no correlation between number of techniques and user ratings | T1 [V] |
| Patel et al. 2019 (STEP UP RCT) | 602 adults: all three gamified arms raised steps during 24 weeks (competition +920, support +689, collaboration +637); at 12-week follow-up only competition stayed significantly higher (+569) | T1 [V] |

**Novelty and durability.** Rodrigues et al. 2022 [V] (N = 756, 14 weeks): the gamification effect began to fall after about four weeks, the dip lasted two to six weeks, then partly recovered at six to ten weeks (a U shape). Shin et al. 2018 [V] (23 Fitbit users): about a three-month novelty period in log data. Patel and Mazeas above show most effects shrink after the game stops. **Verdict: effects are real, small, front-loaded and decay.**

**Element-level evidence on motivation.** Mekler et al. 2013 [V] (online image-annotation experiment): points, levels and a leaderboard raised performance but did not change perceived autonomy, competence or intrinsic motivation, i.e. they behaved as progress indicators. The 2017 journal version (Mekler et al., CHB 71) [M] is summarised by a machine abstract as finding that these elements worked as extrinsic incentives effective only for quantity (not independently confirmed). Hanus & Fox 2015 [M + S] (a longitudinal classroom study with badges and leaderboards) is summarised as lower motivation, satisfaction and empowerment in the gamified course than the control; a corrigendum exists (2018) and I could not read either; treat as indicative only. Hamari 2017 [M + S] reports a field experiment where badges increased platform activity. Anderson et al. 2013 [V partial] show badges steer behaviour because people work to obtain them.

**Strength: MEDIUM** that gamification yields small, short-run gains in activity-type outcomes; **LOW** for sustained relational or well-being gains; **LOW** for transfer to couples.

### 2.2 Streaks, and what can replace them

**Evidence for.** Aulagnon et al. (NBER WP 34173 [V]; Economics of Education Review 109:102721 [M]): 60,000 Peruvian 4th-6th graders randomised to streak-highlighting messages, personalised reminders with positive reinforcement, generic reminders, or control. Highlighting streaks and personalised reminders raised platform use over generic reminders and control (streaks more on intensity, personalised reminders more on getting people started), and streak highlighting improved math achievement vs control among about 1,500 endline test-takers. Note the mechanism tested was *celebrating* consecutive behaviour, not threatening to take it away. Duolingo's SEC filing [W, T3]: at 31 Dec 2025 about 43 million DAUs had a 7-day streak or longer and about 15 million a 365-day streak or longer; Q4 2025 DAUs were 52.7 million, MAUs 133.1 million (DAU/MAU 39.6%, up from 34.7%). Duolingo's own blog (31 Jan 2022) [W, T4]: users on a 7-day streak are 3.6x more likely to complete a course (correlational, company claim); the company says it deliberately "taps loss aversion" for long streaks; animations raised 7-day retention of new users by 1.7%.

**Evidence of harm or fragility.**
- Duolingo's blog itself says losing a streak can be demotivating and that fear of losing one can prevent learners from starting; Streak Freeze (equipping two freezes) raised daily active learners by 0.38% [W, T4].
- Renfree et al. 2016 [V]: reminders and streaks supported repetition but created dependency; stopping the app often meant stopping the behaviour. Stawarz et al. 2015 [V] (4-week study plus review of 115 habit apps): reminders supported repetition but *hindered* habit formation; event-based cues raised automaticity; positive reinforcement was ineffective for habit.
- Hristova et al. 2022 [V] (25 high-school pupils): streaks reshape relationships and create metacommunication about "losing" streaks; Hristova et al. 2019 [V, P]: users sent content-free "streak snaps" (mass snaps, black pictures) just to keep the number alive. van Essen & Van Ouytsel 2023 [V] (N = 2,483 early adolescents): FoMO, problematic smartphone use and low social-media self-control were weakly correlated with streak engagement (correlational).
- Curran et al. 2024 [V] (21 run-streakers, streaks from 100 to 4,500+ days): benefits and automaticity reported, but many ran through injury and inadequate recovery.
- Aicken et al. 2025 [V] (Paired, qualitative): the streak motivated some users; partners could see each other's streak length, and a shorter partner streak was read by some as lower commitment, which one interviewee said caused more problems for the couple; the authors flag conjoint accountability indicators as risky where problematic dynamics already exist.
- Lally et al. 2010 [V]: missing one opportunity did not materially affect habit formation, so "never miss a day" has no habit-science basis.

**Loss aversion background.** Brown et al. 2024 [V]: 607 estimates from 150 articles, mean loss-aversion coefficient about 1.96 (95% interval 1.82-2.10). Mrkva et al. 2020 [V] (5 samples, N = 17,720): loss aversion has moderators (more domain knowledge, lower; older consumers, higher) but is not a fallacy; Gal & Rucker 2018 [M] argue it is overstated. Loss aversion is the lever that makes streak-loss work, and also why it is ethically sharp in a relationship product.

**Slack with a cost.** Sharif & Shu 2017 [V]: goals with an explicit "emergency reserve" were preferred and increased persistence, partly because people avoided using the reserve. Duolingo cites this logic for freezes.

**Strength:** streak *effectiveness on usage*: MEDIUM (one strong RCT in education; many correlational claims). Streak *harm in couples*: LOW-MEDIUM (qualitative evidence from Paired and Snapchat, no trial).

**Ethical verdict: AVOID loss-based, daily and partner-visible streaks; USE CAREFULLY a private weekly rhythm.**
**Design rules:**
1. Count *weeks with at least one shared moment*, not consecutive days. Nothing resets to zero; a missed week simply is not counted ("3 of the last 5 weeks").
2. Never display one partner's rhythm to the other, and never show comparisons.
3. Pauses are free and unlimited ("we're travelling / having a hard time"); no loss language, no "at risk" state, no repair purchases.
4. Celebrate in the *positive* register that the RCT tested ("you've shared something 3 weeks in a row"), and omit it entirely for users who opt out.
5. Never reward content-free compliance: a rhythm counts only shared completions, not taps.

### 2.3 Goal gradient and endowed progress
Kivetz, Urminsky & Zheng 2006 [V]: people accelerate effort as they near a reward, an "illusion of progress" (stamps pre-filled) accelerates completion, and stronger acceleration predicts retention and re-engagement in reward programs (coffee-card field data, an online song-rating task). Nunes & Dreze 2006 [V]: artificial advancement toward a goal increases persistence (stated moderators: the reason offered for the endowment and the currency of progress). Both are real behavioural levers (**MEDIUM**, consumer-reward contexts). The "artificial" in "artificial advancement" is the ethical issue.
**Verdict: USE CAREFULLY for truthful, within-session or within-week progress (e.g. "2 of 3 prompts done"); AVOID pre-filled or inflated progress and AVOID tying the gradient to any loss or reward.** Rule: every progress indicator must be literally true, and reaching the end must produce an experience (a conversation), not a prize.

### 2.4 Variable rewards, Skinner and the Hook model
Variable-ratio schedules are classic operant conditioning (Ferster & Skinner 1957 [M]) and are the core of slot-machine design (Schull 2012 [M]). Montag et al. 2019 [V] map six app mechanisms (including variable rewards) to psychological/economic theories and conclude single-element effects are hard to isolate without developer data, and suggest regulation/less addictive products. Fitz et al. 2019 [V] frame ordinary unbatched notifications as slot-machine-like variable rewards and show that batching them improves well-being (section 4). Eyal's Hook model (trigger, action, variable reward, investment) is a Tier-2 book [U: not opened here]; I found no peer-reviewed empirical test of the Hook model itself. Ademi 2026 [V, conference proceedings] is a narrative review combining Fogg, Hook and SDT with a four-tier evidence typology and calls for transparency and regulation.
**Strength: MEDIUM** that variable-reward designs raise compulsive checking (mostly inferential/observational); **LOW** for any benefit in a relationship product.
**Verdict: AVOID.** Rule: no mystery boxes, no randomised bonus reveals, no unpredictable "gift" timing built to bring people back. Surprise inside a game round (a spicy question appearing) is fine; surprise *as a retention schedule* is not.

### 2.5 Where the line is (an operational test)
Susser, Roessler & Nissenbaum 2019 [V] define online manipulation as covertly influencing decisions by targeting and exploiting decision-making vulnerabilities. Kim & Werbach 2016 [M], Hansen & Jespersen 2013 [M], Berdichevsky & Neuenschwander 1999 [M] and Fogg 2003 [M] are the usual ethics anchors (titles only verified). Combined with the evidence above, five tests for Atcha (a mechanism fails if the answer to any is yes):
1. **Covertness.** Would the couple object if they saw exactly how and why it works? (transparency test)
2. **Loss/fear/guilt as lever.** Does it work *because* it threatens loss, shame, or "your partner is waiting"? (Hall & Baym 2012 [V]: guilt/pressure to respond uniquely predicted dissatisfaction in friendships; Coulter & Pinto 1995 [V]: guilt appeals mediated by anger, with attitudes and attributions worsening as appeals grew stronger.)
3. **Pay-for-intimacy.** Does it attach a tangible reward to affection or sex? (Section 1.)
4. **Hollow compliance.** Can the number rise without anything real happening between the two people? (Snapchat streak snaps; Wrapped users playing the algorithm, section 7.)
5. **Irreversibility/asymmetry.** Does a lapse cause permanent loss, or does it make one partner visible to the other as "less committed"? (Paired interviews.)

---

## 3. Habit formation, rituals, cadence and the monthly review

### 3.1 Habit formation
- **Timeline.** Lally et al. 2010 [V]: 96 volunteers, 82 usable; time to 95% of asymptotic automaticity ranged 18-254 days; the median of 66 days is reported in the full paper and confirmed by Singh et al. 2024 [V, S]; missing a single opportunity did not materially affect formation. Singh et al. 2024 [V]: 20 studies, N = 2,601; medians 59-66 days (means 106-154); pooled pre-post SMD = 0.69; morning practices and self-selected habits were stronger; one cited study found only 23% reached the habit threshold. Most habit research is correlational and self-report (Gardner 2015 [V]).
- **Mechanism.** Habits are context-cued responses built by repetition in stable contexts (Wood & Neal 2007 [V]; Wood & Runger 2016 [V]; Wood, Quinn & Kashy 2002 [V]: habitual action reduces stress and conscious thought).
- **Implementation intentions.** Gollwitzer & Sheeran 2006: d = 0.65 across 94 independent tests with more than 8,000 participants [S: figure verified via a secondary open source; primary abstract not retrieved].
- **Design for cues, not reminders.** Stawarz et al. 2015 [V]: event-based cues raised automaticity; reminders supported repetition but hindered habit development. Baretta et al. 2024 [V] (N = 24 micro-randomised trial): habit trajectories were highly individual; commitment plus prompts looked effective only together (tentative). Fogg's Behavior Model (motivation, ability, trigger at the same moment; Fogg 2009 [V]) is a useful design checklist; I found no peer-reviewed evaluation of "Tiny Habits" (practitioner book, T4, not opened).

### 3.2 Rituals and shared activities (what suits which cadence)
- **Rituals.** Fiese et al. 2002 [V]: 50-year review of 32 publications; routines and rituals were related to marital satisfaction, but methods were weak (convenience samples, inconsistent measures). Crespo et al. 2008 [V] (150 married couples): more investment in family rituals associated with better relationship quality and closeness. Hobson et al. 2018 [V]: rituals regulate emotions, performance states and social connection. Vohs et al. 2013 [V]: rituals enhance enjoyment through involvement, and performing a ritual yourself beats watching. Norton & Gino 2014 [V]: rituals ease grief through restored control.
- **Weekly shared experiences.** Coulter & Malouff 2013 [V]: 101 couples randomised to a 4-week online program giving ideas for exciting shared activities, 90 minutes a week, vs waitlist; excitement, positive affect and satisfaction rose and stayed above baseline at 4 months. Aron et al. 2000 [V]: shared novel, arousing activity (7-minute tasks in three lab experiments) raised relationship quality. Muise et al. 2019 [V]: self-expanding activities linked to desire and satisfaction. Girme et al. 2014 [V]: shared activities sustained relationships only when partners were dedicated and responsive. Gottman Institute's weekly hour-long "State of the Union" [W, T4, practitioner claim, no trial].
- **Daily micro-practices.** Algoe et al. 2010 [V]: day-level gratitude predicted next-day connection and satisfaction; indebtedness did not have that unique effect (supports "no obligation framing"). Paired's interviewees described a daily question as a shared routine that moved conversation *outside* the app (Aicken 2025 [V], uncontrolled).
- **Dosage and variety.** Lyubomirsky & Layous 2013 [V]: effects of positive activities depend on dosage, variety and person-activity fit; need satisfaction is a mediator. Practical read: rotate formats; avoid daily repetition of the same prompt.
- **Reflection exercises.** Slatcher & Pennebaker 2006 [V]: 86 dating couples; writing about the relationship for 3 consecutive days made partners more likely still to be together 3 months later. Finkel et al. 2013 [V]: a 21-minute reappraisal exercise protected marital quality in a 120-couple, 2-year study (the interval pattern is UNVERIFIED). Alea & Bluck 2007 [V]: recalling real autobiographical relationship events increased warmth (closeness for women); personal significance was the best predictor.
- **Annual check-ups.** Cordova et al. 2014 [V]: Marriage Checkup, 215 couples, assessment-feedback visits at baseline and 1 year later; intimacy d from .20 to .55 at every post-baseline point and relationship distress d from .11 to .39 through 1.5 years.

### 3.3 Cadence summary (design synthesis; evidence mostly indirect)

| Rhythm | Best-suited experiences | Evidence | Notes |
|---|---|---|---|
| Daily (optional, light) | One small appreciation or question; gratitude gesture | Algoe 2010, Paired interviews, Lally (one miss is harmless) | Evidence is for *voluntary* tiny acts; avoid daily obligations and streaks |
| Weekly (core) | A shared game or activity, a 20-90 minute shared experience | Coulter & Malouff 2013 (90 min/wk), Aron 2000, Girme 2014, OurRelationship weekly modules | Strongest evidence base; natural fit for weekly games |
| Monthly | Review: lookback at real shared moments, one forward agreement | Indirect: Harkin 2016, Dai 2014/2015, Vowels & Carnelley 2022, Slatcher 2006 | No direct trial; keep it offline and optional |
| Annual | Anniversary / "year together" retrospective, check-up | Cordova 2014 (annual check-up), Wrapped as annual event (Annabell & Rasmussen 2025) | Strongest "memento" cadence; most tolerant of lapses |

### 3.4 Monthly review: landmarks and timing
- **Fresh-start effect.** Dai, Milkman & Riis 2014 [V]: Google searches for "diet", gym visits and goal commitments rise after temporal landmarks (new week, month, year, semester, birthdays, holidays). Dai et al. 2015 [V]: five experiments; landmarks that signal a new beginning increase intentions to start, partly by dissociating from a past, imperfect self. Peetz & Wilson 2013 [V]: salient landmarks make past and future selves feel separate and can increase motivation to act. Beshears et al. 2021 [M] applied fresh starts to retirement savings.
- **Dark side of anticipating a landmark.** Koo, Dai & Song 2019 [V, conference abstract]: when an upcoming landmark becomes salient, people delegate effort to their future self and exert less on ongoing goals; reminding people of contributions already made reduces this.
- **Timing implication.** The fresh-start effect is evidenced at the *start* of a period. A month-end *review* has no direct support; the best construction is "close the month, open the next": review on the last weekend or first days of a month, finish with one intention for the new month, and open with a lookback of what the couple actually did (the mitigation in Koo 2019).
- **Monitoring.** Harkin et al. 2016 [V]: 138 randomised studies, N = 19,951; progress-monitoring interventions raised goal attainment (d+ = 0.40), more when progress was reported publicly or physically recorded. In a couple, "reported to each other" is the relevant analogue.
- **Partner support.** Vowels & Carnelley 2022 [V]: 36 samples, 10,130 people in romantic relationships; partner responsiveness (r = .27) and practical support (r = .22) helped goal outcomes, negative support hurt (r = -.14). A review that turns into scorekeeping or criticism is the harmful form.
- **Memory effects of selection.** Cinel, Cortis Mack & Ward 2018 [V]: an interactive end-of-day review improved recall of reviewed items but caused retrieval-induced forgetting of unreviewed items from the same categories. The "highlights" a monthly recap picks will shape what the couple remembers. Sellen & Whittaker 2010 [S via Cinel] frame the value of memory tools as five Rs: recollecting, reminiscing, retrieving, reflecting, remembering intentions.

**Strength: LOW-MEDIUM** (indirect). **Verdict: USE CAREFULLY.**
**Design rules:** (1) both partners' participation is voluntary and the review can be postponed or skipped without penalty or reminders beyond a single optional re-offer; (2) the ritual happens *off screen*: the app prepares (2-3 minutes each), then gets out of the way; (3) lookback shows real shared moments and mementos, not scores, rankings or "trend lines"; (4) end with at most one shared micro-commitment, phrased as invitation; (5) record "we did it" by confirmation, not by time in app.

---

## 4. Notifications, interruption and digital wellbeing

### Findings
- **Cost of notifications.** Stothart et al. 2015 [V]: a notification alone impaired performance on an attention task, to a degree comparable to actively using a phone. Kushlev, Proulx & Dunn 2016 [V] (N = 221, one week on vs one week off): alerts on raised inattention and hyperactivity symptoms, which predicted lower productivity and well-being. Mehrotra et al. 2016 [V] (20 users, 10,372 notifications): disruption depended on sender-recipient relationship, alert type and the task being done; even important content disrupted. Pielot & Rello 2017 [V] (30 volunteers, 24 hours without alerts): less distracted and more productive, but anxious about being unresponsive and less connected; about two-thirds intended to change habits and half were still following through two years later.
- **Batching and control.** Fitz et al. 2019 [V] (n = 237): notifications batched three times daily improved attention, mood, productivity and sense of control relative to usual notifications; receiving none raised anxiety and FoMO. Dingler & Pielot 2015 [V] (42 users): people were attentive to messages about 12.1 hours a day and in 75% of cases returned to attentiveness within 5 minutes, so short deferral is cheap.
- **Efficacy and decay of engagement prompts.** Bidargaddi et al. 2018 [V] (1,255 users, 89 days, micro-randomised): a tailored message raised next-24-hour engagement by 3.9% (RR 1.039, 95% CI 1.01-1.08), 8.7% on weekends and 11.8% at midday on weekends; the attenuation over time was not statistically significant. Klasnja et al. 2019 [V] (44 adults, 6 weeks): suggestions initially raised steps by 66% but the effect diminished over time; antisedentary suggestions had no detectable effect. Nahum-Shani et al. 2018 [M] is the JITAI design-principles paper.
- **Frequency and churn.** Wohllebe et al. 2021 [V] (17,500 retail-app users, five frequencies, seven weeks): as frequency rose, uninstalls rose and direct opens fell. Wohllebe 2020 [V] systematic review (17 articles): push encourages use and habit, particularly active users tolerate more, too-high frequency is disturbing, and users should control frequency.
- **Social pressure from signals.** Pielot et al. 2014 [V]: availability indicators create social pressure yet are weak predictors of attentiveness. Hall & Baym 2012 [V]: for friendships, "entrapment" (guilt and pressure to respond) uniquely predicted dissatisfaction. Bayer, Campbell & Ling 2016 [V]: "connection cues" trigger checking through social norms and habits. Roberts & David 2016 [M] and McDaniel & Coyne 2016 [M]: partner phubbing and technoference are linked to worse couple outcomes (titles verified).
- **Platform rules [W].** Apple HIG: get permission first; avoid multiple notifications for the same thing even if the person has not responded (people may turn all notifications off); avoid telling people to perform specific tasks; avoid sensitive, personal or confidential information in notifications; use Time Sensitive only for things relevant now or within an hour and never for marketing; marketing notifications need explicit opt-in. App Store Review Guideline 4.5.4: push must not be required for the app to function, should not carry sensitive personal data, and must not be used for promotions without explicit opt-in and an in-app opt-out. Guideline 3.1.2(a): subscribers should get what they paid for without extra tasks such as "checking in to the app a certain number of times". Guideline 5.1.1(v): apps that support account creation must offer account deletion in the app. Android 13+: POST_NOTIFICATIONS runtime permission; users control notification channels. Google Play Payments policy: developers must clearly and accurately inform users about terms and pricing, including subscriptions.

### Strength
HIGH that unbatched, frequent notifications impose attention costs; MEDIUM that tailored prompts raise engagement modestly with decay; MEDIUM that more frequency raises churn (retail context); LOW on notification effects specific to couples.

### Ethical verdict: USE CAREFULLY
**Design rules:** (1) zero proactive notifications by default; ask for permission at the first moment of value; (2) allow only three classes: (a) partner-sent messages (communication), (b) a ritual reminder at a time the couple chose (implementation-intention style, anchored to an event like "Sunday after dinner"), (c) one optional monthly-review invitation; (3) no repeat nudge for the same thing; one re-offer maximum; (4) caps (e.g. at most one per day, default at most two or three per week); quiet hours; Passive interruption level; batching; (5) lock-screen text must be generic and never include relationship content, answers or intimacy topics; (6) never say or imply "your partner is waiting", "you're falling behind", "your streak is at risk"; the mascots never express disappointment at absence; (7) the in-app notification centre is the single place to see what a partner sent; avoid red badge counts for non-messages.

---

## 5. Dark patterns, manipulation, regulation, and app-store rules

### 5.1 Research
- Mathur et al. 2019 [V]: crawl of about 11,000 shopping sites (about 53,000 product pages): 1,818 dark-pattern instances on 1,254 sites (about 11.1%), 15 types in 7 categories; 234 instances on 183 sites were deceptive; countdown timers appeared 393 times on 361 sites; confirmshaming 169 times on 164 sites; 22 third parties sold dark patterns as turnkey solutions.
- Gray et al. 2018 [V]: taxonomy from practitioner-submitted examples (categories include nagging and obstruction; the full five-way list is from memory of the paper and not independently confirmed here).
- Luguri & Strahilevitz 2021 [V]: in two large US experiments, mild dark patterns more than doubled sign-ups for a dubious service and aggressive ones nearly quadrupled them; aggressive patterns produced consumer backlash, mild ones did not; less-educated participants were more susceptible; hidden information, trick questions and obstruction worked best, "must act now" messages did not raise purchases of a costly service, and price became nearly irrelevant when dark patterns were used.
- Di Geronimo et al. 2020 [V]: 95% of 240 popular apps contained at least one dark pattern (average at least seven types); most of 589 users did not recognise them unless informed. Bongard-Blanchy et al. 2021 [V]: awareness does not equip people to resist (n = 406). Gray et al. 2021 [V]: end-user accounts of "felt manipulation" (n = 169). Mildner et al. 2023 [V] (social networks) and 2024 [V] (digital health apps, German-language review). Gunawan et al. 2021 [M] compare web and mobile.
- **Emotional manipulation at exit.** De Freitas et al. 2025 [V, P arXiv:2508.19258v3]: of 1,200 real farewells in AI companion apps, 37% used one of six tactics (guilt appeals, FOMO hooks, metaphorical restraint...); in experiments with 3,300 US adults manipulative farewells boosted post-goodbye engagement up to 14x via reactance-based anger and curiosity, but also raised perceived manipulation, churn intent, negative word-of-mouth and perceived legal liability, with coercive or needy language penalised most. The authors' framing: persuasive design versus manipulation "at the point of exit".
- **FoMO and guilt.** Przybylski et al. 2013 [M] (FoMO correlates); Coulter & Pinto 1995 [V] (guilt appeals, anger mediation, 60 working mothers).
- **Fear appeals.** Witte & Allen 2000 [M] and Tannenbaum et al. 2015 [M] are the two meta-analyses on fear appeals; I did not retrieve findings (UNVERIFIED), so no claim is made beyond the titles.

### 5.2 Regulators and statutes (as of fetch date, 2026-10-26)
- **US.** FTC staff report "Bringing Dark Patterns to Light" (15 Sept 2022) [W, T2]: dark patterns found in e-commerce, cookie banners, children's apps and subscription sales; report focuses on disguised ads, hard-to-cancel subscriptions (ABCmouse cited), buried terms/junk fees and data tricks; its press release cites fake countdown timers as a deceptive tactic. The FTC's 2024 amended Negative Option ("click-to-cancel") Rule was vacated by the Eighth Circuit on 8 July 2025 for procedural reasons; the FTC conformed the rule text on 12 Feb 2026 and published an ANPRM on 13 March 2026 [W via Federal Register]. ROSCA (15 U.S.C. 8401-8405) and FTC Act section 5 remain in force; recent negative-option enforcement cited in the ANPRM includes FTC v. Match Group (proposed stipulated order, Aug 2025), Amazon (Sept 2025), Chegg (Sept 2025), Uber, Instacart and others [W].
- **EU.** Digital Services Act Art. 25 [W]: providers of *online platforms* may not design interfaces that deceive or manipulate or materially impair free and informed decisions; paragraph 2 excludes practices covered by UCPD or GDPR; the Commission may issue guidelines on prominence, repeated requests and making termination harder than subscribing. Whether a private two-person app is an "online platform" is unclear (not analysed here; take legal advice). UCPD 2005/29/EC [W]: Annex I point 7 bans falsely stating a product is available only for a very limited time; Art. 8-9 treat as aggressive harassment, coercion or undue influence, including exploiting a specific misfortune or circumstance of such gravity as to impair judgment, and onerous non-contractual barriers to terminating a contract. EDPB Guidelines 03/2022 on deceptive design patterns (final version 24 Feb 2023) [W]. The Commission's planned Digital Fairness Act (initiative 14622): scope includes dark patterns, addictive design, unfair personalisation; Better Regulation API lists the proposal for a directive with planned adoption Q4 2026; public consultation ran 17 July-24 Oct 2025 [W]. Not yet adopted as of the API record.
- **UK.** CMA online choice architecture papers (5 April 2022) [W]. DMCC Act 2024 Part 4 Chapter 1 (unfair trading, aggressive practices) in force from 6 April 2025 per the commencement table reproduced in S.I. 2026/284 [W]; Chapter 2 (subscription contracts) commencement not found in the instruments I read.
- **Turkey (primary market).** Consumer Protection Law 6502 [W, consolidated text from mevzuat.gov.tr]: Art. 52 (subscription contracts), in particular 52(4): the seller may not set a cancellation method with heavier conditions than the method used to establish the contract; Art. 52(5): cancellation must be honoured and unused fees refunded within 15 days; Art. 62: a commercial practice that fails professional diligence and materially distorts average-consumer behaviour is unfair, deceptive/aggressive practices are unfair in themselves, and the trader bears the burden of proving a practice is not unfair. KVKK 6698 Art. 6 (as amended 2 March 2024 by Law 7499) [W]: data on a person's sexual life is special-category; processing is prohibited unless a condition such as explicit consent applies. GDPR Art. 9 (sex life or sexual orientation), 17 (erasure), 20 (portability), 25 (data protection by design and default) [W]. I did not check Turkish distance-contract regulations or Turkish enforcement practice.
- **App stores.** See section 4; additionally Apple 3.1.2(a) and (c) require ongoing value and clear description before subscription; Google Play requires accurate disclosure of subscription terms and pricing [W].

### Verdict: AVOID all of: guilt, shame, confirmshaming, FOMO hooks, fake scarcity, hard-to-cancel flows, "your partner is waiting" copy; USE bright patterns (clear terms, symmetrical cancel).
**Design rules:** (1) cancellation is as easy as sign-up and reachable in-app; (2) no countdowns unless a real, dated event; (3) decline buttons are neutral ("Not now"); (4) any partner nudge is *sent by the partner*, by choice, and can be muted; (5) never target persuasion at moments of relationship distress (UCPD Art. 9(c) logic).

---

## 6. Digital couple interventions: what drives effects

### Findings
- **Kernova, Halamova & Deriglazov 2025, BMC Psychology 13:1069 [V].** Systematic review of 15 RCTs of digital interventions for relationship satisfaction; meta-analysis of 6 (with enough data): Hedges' g = 0.42, Q = 14.60 (p = .012), I-squared = 65.75%; per-study g (their table): Coulter & Malouff 0.61, Doss 2016 0.56, Doss/Knopp 2020 0.42, Le 2023 0.48, McCabe 2008 0.02, Roddy/Rothman 2018 0.16. Authors' reading: programs that targeted satisfaction as primary outcome, used non-clinical samples and included coach support (mostly OurRelationship) were most consistent; trials comparing levels of support found no significant differences; interventions where satisfaction was a secondary outcome in clinical populations (erectile dysfunction, PTSD after sepsis) had limited or negative results (REPAIR). Risk of bias: 2 trials low risk, 8 some concerns, 5 high (the OurRelationship trials were mostly rated high or some concerns). Outcome measures were mainly CSI-4/CSI-16, with RAS, DAS-7, KMSS and PFB-K in others. Caveat: their g for Doss 2016 (0.56) differs from the original d = 0.69.
- **OurRelationship.** Doss et al. 2016 [V]: 300 couples (600 people), an 8-hour online program plus four 15-minute coach calls vs a 2-month waitlist; satisfaction d = 0.69, confidence d = 0.47, negative relationship quality d = 0.57; depressive symptoms d = 0.71, anxiety d = 0.94 (stronger when starting with difficulties). Doss et al. 2020 [V]: low-income couples, OurRelationship, ePREP or waitlist; both programs improved functioning (d = 0.53 and 0.42 in Kernova's table). Megale et al. 2022 [V]: meta-content review of 9 studies of 4 online programs (over 2,000 couples), OurRelationship and ePREP the two most evidence-based. Hawkins et al. 2008 [V]: in-person marriage and relationship education, 86 reports, relationship-quality d = .30 to .36.
- **Role of human support and structure.** Le et al. 2023 [V]: 740 low-income couples, preregistered; completion 65% (full coach), 59% (automated), 54% (contingent); satisfaction gains d = 0.46, 0.40, 0.47 with no reliable differences; at 4-month follow-up automated-coach couples kept improving. Earlier OurRelationship work summarised by Megale 2022 [V]: coaching raised completion (71.2% vs 42.3% with two calls vs automated emails in a brief version; 66.1% with four calls, 36% with one, 6.1% with none in a later analysis) with similar effect sizes. Interpretation: support mainly raises completion and perceived support; tailored automated emails recovered most of the benefit.
- **Excitement/shared-activity program.** Coulter & Malouff 2013 [V], section 3, produced the largest per-study g in Kernova's table (0.61) from a simple weekly-activity structure.
- **Paired (consumer app).** Aicken et al. 2025, JMIR mHealth uHealth 13:e55433 [V]: mixed-methods, uncontrolled evaluation; 440 in 3-month longitudinal surveys, 745 in a web survey, 20 interviews. Relationship quality (Multidimensional Quality of Relationship Scale) was higher with longer use: 7.03 for users of more than 3 months vs 5.19 for new users (35.5% higher); 64.3% (330/513) of users of more than a month agreed the relationship felt stronger. Mechanisms: the app prompted and habituated meaningful communication both inside and outside the app; the "neutral" app made hard topics easier to raise; partners' answers acted as personalised content. Caveats: self-selected sample, only 13 new users in the web comparison group, cross-sectional contrast, survivorship, no control group; the authors disclose funding from The Open University with in-kind contributions from Better Half/Paired and a secondment of an author as Chief Relationships Officer at Paired.
- **Agape app.** Rogge et al. 2026, Behavioral Sciences 16(7):1182 [V]: 405 couples tracked across their first month of a light-touch app; improvement on 15 of 16 processes, but no control group; network analysis suggested quality time, perceived partner responsiveness and gratitude were most proximally linked to improved relationship quality (correlational).
- **Content.** Griffes et al. 2024 [V]: content analysis of 15 couple relationship education programs found four recurring themes: interactional skills, the self in the relationship, partner bonding, relationship motivations.
- **Other named programs.** Couple CARE: the Kernova review's "RELATE" trial (Halford 2012, 19+19 couples) found no overall change in satisfaction; a Couple CARE in Uniform pilot RCT exists (Bakhurst 2016 [M]). "Relationship Boost" and "Coping Together" as digital couple programs could not be located in Crossref, Europe PMC or the Kernova set [U]. Bodenmann's dyadic coping work exists (Weitkamp & Bodenmann 2022 [M], scoping review) but I found no online "Coping Together" trial.
- **Engagement and attrition in digital health generally.** Kelders et al. 2012 [V]: 101 articles on 83 interventions; typical adherence about 50%; persuasive-technology elements and interaction explained a substantial share of adherence variance. Yardley et al. 2016 [V] and Perski et al. 2017 [V] argue for "effective engagement" and multi-dimensional (behavioural plus experiential) conceptions. Meyerowitz-Katz et al. 2020 [V]: pooled dropout 43% (95% CI 29-57) in app interventions for chronic disease. Baumel et al. 2019 [V]: 93 mental-health apps, median daily-active open rate 4.0%, median 15-day retention 3.9% and 30-day 3.3% (peer-support apps higher). Pratap et al. 2020 [V]: median retention 5.5 days (range 2-26) across eight remote digital-health studies (100,000+ people). Eysenbach 2005 [M] "law of attrition".
- **Historical analogy (cautious).** Christensen et al. 2004 [V]: traditional behavioural couple therapy improved faster early then plateaued, whereas the acceptance-oriented integrative approach improved steadily; end-of-treatment outcomes were similar. Stuart 1969 [M] introduced operant exchange procedures. Do not over-read; it hints that quick change-focused mechanics may plateau.

### Strength
HIGH that structured, coached or semi-automated programs can raise relationship satisfaction (small-to-moderate effects, but with bias concerns and heterogeneity); LOW-MEDIUM for free-form consumer content apps (uncontrolled data only); NONE for gamified loops.

### Ethical verdict: USE (structure, arcs, light human-like support, shared activities); USE CAREFULLY (quantified self-report outcomes)
Danaher, Nyholm & Earp 2018 [V] analyse eight objections to the "Quantified Relationship" (tracking and gamifying intimacy) and recommend cautious openness with a research agenda. **Design rules:** (1) weekly arcs with a beginning and end beat endless libraries; (2) offer a lightweight "guide" voice (the automated-coach evidence supports tailored text); (3) measure outcomes with brief validated scales only on opt-in, private by default, never as a displayed score; (4) publish or pre-register Atcha's own evaluation, ideally with an independent group.

---

## 7. Retention frameworks, metrics, switching costs, memory and recap products

### 7.1 Engagement-for-value
- Yardley 2016 [V]: the aim should be effective engagement (enough to reach the intended outcome), not maximum engagement. Perski 2017 [V]: engagement has behavioural *and* experiential aspects. Rodden et al. 2010 [V] (HEART): happiness, engagement, adoption, retention, task success, with a goals-signals-metrics process. Lukoff et al. 2018 [V] (86,402 app sessions): habitual use to pass time and passive social/entertainment use felt less meaningful and involved a felt loss of autonomy; time spent is therefore a poor proxy for value. Lyngs et al. 2019 [M] review digital self-control tools.
- **Cautionary tale.** In Jan 2018 Meta's News Feed head announced ranking changes to prioritise posts that spark back-and-forth conversation and "meaningful interactions" (Wayback copy of the Newsroom post [W, T4]). Later reports claimed the proxy amplified outrage; I could not retrieve primary documents, so that outcome is UNVERIFIED here. Lesson stands as a design principle: any interaction metric can be optimised against its intent, so pair it with guardrails.

### 7.2 Benchmarks (flag: vendor data is weak)
- Peer-reviewed: Baumel 2019, Meyerowitz-Katz 2020, Pratap 2020 (above). These show very low long-run retention for health apps and that **benchmarks from DAU-heavy consumer apps are the wrong target** for a weekly-rhythm couples product.
- Duolingo FY2025 10-K [W, T3]: DAU/MAU 39.6%, about 9% of MAUs paid; courses free, ads removed and extra features in the paid tier. This is an exceptional outlier built on daily streaks.
- RevenueCat State of Subscription Apps 2026 [W, T4 vendor]: hard paywalls convert about 5x better than freemium (10.7% vs 2.1%) but long-run retention is nearly identical; 17+ day trials convert 70% better than short ones; Health & Fitness median trial-to-paid 37.7%; annual retention across app frameworks 27-31%. These are *subscription survival* metrics, not engagement. I found no reliable public retention data for couple apps.

### 7.3 Positive switching costs vs lock-in
Vazquez-Carrasco & Foxall 2006 [V] (800 service customers): "positive" barriers (relational benefits) mattered more than "negative" ones (switching costs, lack of alternatives) for satisfaction and retention. Burnham et al. 2003 [M] and Jones et al. 2000 [M] are the standard typologies. Norton, Mochon & Ariely 2012 [V]: self-made things are valued more, but only when the task is completed. **Positive costs** for Atcha: accumulated shared mementos and history, personalisation the couple created, a partner who is already there. **Lock-in to avoid:** hostage data, paid unlocking of one's own memories, friction on export or deletion. GDPR Art. 20 (portability) and Art. 17 (erasure), and Apple 5.1.1(v), already require export/deletion pathways [W].

### 7.4 Memory, journaling and recap products
- **Why shared memory helps.** Alea & Bluck 2007 [V]: recalling real relationship events increased warmth; personal significance was the best predictor. Hassenzahl et al. 2012 [V]: review of 143 relatedness-mediating artifacts; six strategies (awareness, expressivity, physicalness, gift giving, joint action, memories). Thieme et al. 2011 [M] (Lovers' Box: designing for reflection).
- **Risks.** Sas & Whittaker 2013 [V]: 24 interviews after romantic breakups: digital possessions were evocative and upsetting; people valued intentional forgetting; design implications included tools for disposal, self-control and digital spaces for shared possessions. Jungselius & Weilenmann 2023 [V] (36 stimulated-recall interviews over 2012/2017/2022): social media memories evoke ambiguous, nostalgic feelings. Gulotta et al. 2013 [V]: digital legacy practices are poorly supported by current tools. Danaher 2018 [V] (above). KVKK Art. 6 / GDPR Art. 9 apply to archived intimacy content.
- **Recap products as evidence.** Annabell & Rasmussen 2025 [V] (five workshops): Spotify Wrapped is experienced as an "algorithmic event" mixing celebration and critique, with perceived limits on the "Wrapped self". Valiati et al. 2026 [V] (38 interviews): users playfully shape their listening to get desirable Wrapped results (Goodhart effect). Cinel 2018 [V]: reviewed-item selection shapes memory. I found no reliable public retention data for Day One, Timehop, Google Photos Memories, Apple Memories or Strava Year in Sport, and did not research their vendor claims [U].
- **What makes a retrospective feel meaningful rather than gimmicky (synthesis, LOW-MEDIUM):** it is built from *real, self-authored* material (IKEA effect, Vohs 2013), personal significance rather than aggregate statistics (Alea & Bluck), happens at a landmark (Dai 2014; Wrapped), is accurate about identity, is not performable for the algorithm, and can be disposed of or archived safely (Sas & Whittaker).

### Verdict: USE the memento/archive as the main positive retention asset; USE CAREFULLY recaps; AVOID hostage archives and gamified recap scores.

---

## 8. Monetisation ethics for intimate/wellbeing products

### Findings
- Peer-reviewed evidence on *paywall resentment in relationship apps* was not found (LOW). What exists: Hamari, Hanner & Koivisto 2020 [V] (N = 869 free-to-play players): "demand through inconvenience" held (higher enjoyment of the free service lowered purchase intention while raising use); social value raised both use and purchase; free-service quality did not predict purchase. That is evidence that deliberately degrading the free tier is the economic lever, and also the dark-pattern risk. Related freemium work: Hamari et al. 2017 [M], Wagner et al. 2014 [M], Lambrecht & Misra 2017 [M].
- Vendor evidence (RevenueCat 2026, T4): hard paywalls convert better up front but retention converges after a year; trial design matters. Duolingo (T3 SEC): free core, about 9% of MAU pay.
- Platform and law (above): no gating benefits behind check-in counts (Apple 3.1.2(a)); clear pricing (Google Play); symmetric cancellation (Turkey 6502 Art. 52(4)); no exploitation of grave circumstance (UCPD Art. 9(c)); FTC enforcement on negative option (FR list).
- **Monetising fear.** Quantifying a relationship may foster hypervigilance; Murray et al. 1996 [M] is the self-fulfilling-prophecy anchor for how perceptions shape relationships (findings not retrieved, treat as title-level). Impett 2005/2010 [V] show avoidance orientation harms relationship quality. A paid "relationship health report" or "is your relationship at risk?" feature would sell avoidance framing to people in distress.
- Jo et al. 2023 [V partial] analyse ethical concerns in user reviews of teletherapy apps (not relationship apps); not retrieved in detail.

### Verdict: free vs premium split that fits the evidence (principle-based, LOW evidence)
- **Free forever:** the core weekly game ritual, the monthly review guide, the shared Us space and its memories, export and deletion, all safety/crisis resources *(not used in the plan after owner review, 26 Oct 2026)*, and the ability to read and answer a partner's content.
- **Paid (breadth, convenience, depth):** more packs and topics, extra themes/art, richer memento formats, advanced personalisation, offline gift editions, no ads, family/gift plans.
- **Never paid:** seeing a partner's answer, unlocking one's own memories, removing pressure/guilt, "insights" about relationship health, or restoring a lost streak. No countdown offers; no degraded free tier; no check-in requirements for paid benefits; one-step cancel inside the app; show total price and renewal terms before purchase.

---

## 9. Atcha retention ethics: 12 rules

1. **Earn return with value, never with loss.** No loss-based streaks, no "at risk" states, no countdowns on anything about the relationship. (Duolingo's own admissions; Paired streak interviews; Aulagnon positive-registration RCT; UCPD Annex I.7.)
2. **Pair-level accountability, individual-level privacy.** Never show one partner's activity or rhythm to the other as a comparison; show only what each has chosen to share. (Paired; Hall & Baym; Pielot 2014.)
3. **Forgiveness by default.** Weekly rhythm, free pauses, nothing resets to zero, welcome-back copy is warm and neutral. (Lally: one miss is harmless; Sharif & Shu; Duolingo on freezes.)
4. **Notifications are an opt-in service, not a lever.** Three allowed classes, caps, batching, quiet hours, generic lock-screen text, no re-nudges, no "your partner is waiting". (Fitz; Wohllebe; Stawarz; Apple HIG and Review Guidelines.)
5. **No fear, crisis or score framing.** No relationship score, risk prediction, "health" grade or paid reassurance. Do not target upsells at distress. (Impett; Danaher; UCPD Art. 9(c); Paired's authors' own caution.)
6. **Make progress true and recognise it informationally.** Progress bars and bond stages reflect real shared experiences; stages never decrease; no pre-filled progress; no tangible rewards for intimacy. (Nunes & Dreze; Deci 1999; Sailer 2017; Gneezy & Rustichini.)
7. **Mementos are positive switching costs; keep them portable, private and breakup-safe.** Export, delete, per-person controls, sensitive-data handling for sexual-life content. (Vazquez-Carrasco; Sas & Whittaker; KVKK Art. 6; GDPR Art. 9/17/20.)
8. **No variable-reward loops and no compulsive design.** No mystery boxes, no infinite feeds, no randomised return incentives; give sessions a natural end. (Fitz; Montag; Lukoff.)
9. **Success means leaving the screen.** Design for short sessions and off-app conversations; measure transfer (section 11). (Paired mechanism; Yardley; Lukoff.)
10. **Scarcity and urgency only when real and labelled.** Seasonal content is fine if truthful. (UCPD Annex I.7; Luguri: aggressive patterns trigger backlash.)
11. **Monetise breadth and convenience, never access, fear or exit.** Symmetric cancel; transparent prices; no degraded free tier. (Hamari 2020; Turkey 6502 Art. 52(4); Apple 3.1.2; FTC ROSCA record.)
12. **Run the guardrails before celebrating the metric.** Any experiment that raises engagement must not worsen pressure/regret, mute/uninstall or partner-asymmetry measures; run a periodic Goodhart review of every engagement metric; keep the mascots from emoting disappointment at absence. (Yardley; De Freitas; Facebook lesson; Valiati.)

---

## 10. Mechanism table

| Mechanism | Evidence (strength; quality) | Key findings / risks | Verdict and short rule |
|---|---|---|---|
| Streak (daily, loss-based) | MEDIUM on usage (one strong education RCT, many correlational/company claims); LOW-MEDIUM on harm (qualitative) | Raises repetition; dependency, hollow compliance, injury persistence, partner comparison as commitment signal | **Avoid.** Use private weekly rhythm, free pauses, no loss language |
| Weekly rhythm (non-loss) | LOW-MEDIUM (inferred from Lally, Aulagnon, Sharif & Shu) | Retains the useful consistency signal without fragility | **Use carefully.** Count weeks with a shared moment; private |
| Badge / achievement | MEDIUM on activity, LOW on intrinsic motivation; mixed in classrooms | Steers behaviour; can feel controlling; expected tangible rewards undermine | **Use carefully as memento, not reward.** Based on real shared moments; no comparison |
| Level / bond stage | LOW-MEDIUM (progress feedback common; neutral on IM in Mekler 2013) | Risk of becoming a relationship "grade" | **Use carefully.** Stage = what you explored, never decreases, never compared |
| Points / leaderboard | MEDIUM on quantity; LOW-MEDIUM on harm (Hanus & Fox, indicative only) | Social comparison; competition won in STEP UP among strangers, wrong frame for couples | **Avoid in couples.** No leaderboards, no couple-vs-couple |
| Goal gradient / progress bar | MEDIUM (consumer rewards) | Accelerates effort near goal; encourages rushing | **Use carefully, truthfully.** Within-session only, no reward attached |
| Endowed (artificial) progress | MEDIUM | Works through illusion | **Avoid artificial; allow true head-starts** |
| Variable reward | MEDIUM inferential (compulsion); LOW benefit | Slot-machine logic; notification checking | **Avoid.** No random return incentives |
| Social pressure ("partner is waiting") | MEDIUM that pressure/guilt harms (Hall & Baym; Coulter & Pinto; De Freitas) | Guilt, anger, perceived manipulation, churn intent | **Avoid.** Partner-sent, opt-in messages only |
| Scarcity / urgency | MEDIUM that it is regulated and can backfire (Luguri; UCPD) | Per se unfair if false | **Avoid fake;** label real seasonal items |
| Notifications | HIGH on costs, MEDIUM on modest, decaying benefit | Attention cost; frequency raises uninstalls | **Use carefully.** Opt-in, batched, sparse, private |
| Memento | LOW-MEDIUM (mechanism evidence: Alea & Bluck, IKEA effect; no retention data) | Positive switching cost; breakup risk | **Use.** Real, portable, deletable, private |
| Archive | LOW-MEDIUM | Reminiscing helps; digital possessions can hurt after breakups; special-category data | **Use with data stewardship.** Export, delete, per-person control |
| Monthly review | LOW-MEDIUM (indirect) | Landmark effect; anticipation can reduce effort | **Use carefully.** Offline ritual; lookback of contributions |
| Recap / "Wrapped" style | LOW | Celebration plus critique; Goodhart | **Use carefully,** annual or monthly, not scored |

---

## 11. Recommended retention hierarchy and metric definitions

### Hierarchy (engagement for value)
1. **Activation (pair-level):** both partners onboard and complete a first shared activity within 7 days.
2. **Participation:** a pair completes a shared activity in a week.
3. **Mutuality:** both partners engage with the same content within a short window (e.g. 72 hours).
4. **Meaning:** the activity prompts a reported conversation or experience ("we talked about it / we did it").
5. **Transfer (off-app):** the shared moment or monthly review happened *outside* the app (self-confirmed).
6. **Outcome:** opt-in, private, brief relationship-quality item(s), reported in aggregate for research and tuning.
7. **Sustainability and non-harm:** organic return after quiet periods, low pressure/regret, low mute/uninstall, deletion/export used without friction.

### Metric definitions
- **North star: Shared Moments per active pair per week (SM/pair/week).** A Shared Moment = both partners complete the same activity within 72 hours AND at least one partner taps the one-tap "we talked/did it" confirmation. (Mutual + meaning + transfer in one event.)
- **Weekly Active Pairs (WAP):** pairs with at least one Shared Moment in the week.
- **Pair retention (W4 / W8 / W12):** share of activated pairs with a Shared Moment in week N or any of the following two weeks (rolling), instead of D1/D7/D30 user retention.
- **Healthy-dormancy return rate:** pairs with no Shared Moment for 3+ weeks who return within 90 days *without any proactive notification*; counts as success.
- **Monthly Review completion:** share of pairs active in the month that both mark "we sat down" (not time in app).
- **Efficiency:** median in-app minutes per Shared Moment (lower is better, holding transfer constant). Do not optimise total time.
- **Effective-engagement check (Yardley):** share of pairs reporting that the app is "about right" in frequency; track the share who say it is too much.
- **Guardrails (must not worsen):** pressure/regret item ("I felt pushed to use Atcha"); notification mute and opt-out rates; uninstall within 7 days of any proactive notification; partner asymmetry (one partner's share of activity above a threshold, as an early warning for imbalance); support tickets about pressure or cancellation; cancellation completion time; export/delete completion success.
- **Experiment rule:** every engagement experiment has pre-registered guardrails; wins that raise engagement by increasing perceived manipulation (De Freitas pattern) count as failures.
- **Benchmarks:** none reliable exist for couple apps; use Baumel 2019 (median 15-day retention 3.9%, 30-day 3.3% for mental-health apps) only to show how low typical figures are; do not borrow Duolingo's DAU/MAU.

### Feature-specific implications for 1.1
- **Monthly review:** offline ritual, month-turn timing, lookback of real moments, one forward agreement, optional, no score (section 3.4).
- **Mementos / "Us" space:** accumulation of real shared moments; user-authored notes; portable; breakup-safe flows (section 7).
- **Bond stages ("stars") per topic:** a map of depth explored, not a grade; permanent; non-comparative.
- **Recommendations:** present three options with a visible "not now"; rationale shown; do not rank by predicted engagement; evaluate by effective engagement and transfer.
- **Notifications:** section 4 rules.

---

## 12. Evidence confidence summary

| Question | Confidence | Basis |
|---|---|---|
| SDT-style autonomy/relatedness support should structure design | HIGH (theory, many studies) | Ryan & Deci 2000; Ntoumanis 2021; Patrick 2007 |
| Expected tangible rewards for engagement undermine intrinsic motivation | MEDIUM-HIGH, context-dependent | Deci 1999; Cerasoli 2014 |
| Gamification gives small, decaying engagement gains | MEDIUM | Sailer & Homner 2020; Mazeas 2022; Rodrigues 2022 |
| Gamification benefits couples' relationship outcomes | LOW (no evidence) | none found |
| Streaks raise usage | MEDIUM | Aulagnon 2025 |
| Loss-based/partner-visible streaks are risky in couples | LOW-MEDIUM | Aicken 2025; Hristova 2022; Duolingo blog |
| Structured/coached digital couple programs help | MEDIUM | Kernova 2025; Doss 2016; Le 2023 |
| Consumer couple apps help | LOW (uncontrolled) | Aicken 2025; Rogge 2026 |
| Batched, sparse notifications are better for well-being | MEDIUM-HIGH | Fitz 2019; Kushlev 2016; Wohllebe 2021 |
| Monthly review cadence is effective | LOW | indirect only |
| Mementos/archives improve retention | LOW | mechanism-level only |
| Legal risk of dark patterns | HIGH for fake scarcity and cancellation friction; MEDIUM for emotional pressure | UCPD text; Turkey 6502; FTC |

---

## 13. Unverified, not found, or only partly verified (do not rely on without checking)

- Hanus & Fox 2015, Mekler et al. 2017 (CHB), Hamari 2017: publisher abstracts not retrievable; only metadata plus machine-generated summaries. Mekler 2013 conference abstracts verified. Bai et al. 2020: g = 0.504 and sample counts verified from a truncated abstract.
- Gollwitzer & Sheeran 2006 d = .65: verified through a secondary open source; the primary abstract was not retrieved. Lally median of 66 days: verified through Singh et al. 2024.
- Seligman, Fazio & Zanna 1980, Murray et al. 1996, Kunda & Schwartz 1983, Mellstrom & Johannesson 2008, Przybylski 2013, Kim & Werbach 2016, Hansen & Jespersen 2013, Berdichevsky & Neuenschwander 1999, Fogg 2003, Witte & Allen 2000, Tannenbaum 2015, Bryant et al. 2005, Petrelli & Whittaker 2010, Elsden et al. 2016, Thieme 2011, Roberts & David 2016, McDaniel & Coyne 2016: findings not retrieved; only titles/metadata used.
- Finkel et al. 2013 interval of the writing exercises: not verified.
- Gray et al. 2018 full five-category list: not verified in the PDF.
- "Relationship Boost" and "Coping Together" digital couple programs: not found. Couple CARE online: only the RELATE (Halford 2012) trial via Kernova and the military pilot found.
- Facebook 2018 "meaningful social interactions" downstream outcomes (outrage amplification): primary documents not retrieved; only the announcement (via Wayback) verified.
- Eyal's Hooked and its "manipulation matrix": book not opened; no peer-reviewed empirical Hook-model critique found beyond conceptual reviews.
- Fogg's Tiny Habits: no peer-reviewed evaluation found.
- Streak anxiety: no RCT or validated-scale study found; evidence is qualitative/correlational.
- Day One, Timehop, Google Photos Memories, Apple Memories, Strava Year in Sport: no reliable retention data found; not researched beyond the Wrapped literature.
- Duolingo statistics are company or SEC-filing claims; "3.6x" is correlational. My "about 82% of DAUs on 7+ day streaks" arithmetic (43 million / 52.7 million) mixes a year-end snapshot with a Q4 average and is only approximate.
- RevenueCat figures are vendor data on paid subscriptions.
- Legal: DSA Art. 25 applicability to Atcha, Turkish distance-contract regulations, Turkish enforcement practice and the UK DMCC subscription-regime start date were not established. Statutes were read from official sources on 2026-10-26; this is not legal advice.
- No search-engine discovery was possible; there may be relevant 2024-2026 couple-app trials I could not surface.

---

## 14. Reference list with verification flags

Format: authors (year). Title. Venue volume(issue):pages. DOI. [tier; flag]

### SDT and rewards
- Ryan RM, Deci EL (2000). Self-determination theory and the facilitation of intrinsic motivation, social development, and well-being. American Psychologist 55(1):68-78. 10.1037/0003-066X.55.1.68 [T1; V]
- Deci EL, Koestner R, Ryan RM (1999). A meta-analytic review of experiments examining the effects of extrinsic rewards on intrinsic motivation. Psychological Bulletin 125(6):627-668. 10.1037/0033-2909.125.6.627 [T1; V]
- Lepper MR, Henderlong J, Gingras I (1999). Understanding the effects of extrinsic rewards on intrinsic motivation: uses and abuses of meta-analysis (comment). Psychological Bulletin 125(6):669-676. 10.1037/0033-2909.125.6.669 [T1; M]
- Lepper MR, Greene D, Nisbett RE (1973). Undermining children's intrinsic interest with extrinsic reward. J Personality and Social Psychology 28(1):129-137. 10.1037/h0035519 [T1; V]
- Cerasoli CP, Nicklin JM, Ford MT (2014). Intrinsic motivation and extrinsic incentives jointly predict performance: a 40-year meta-analysis. Psychological Bulletin 140(4):980-1008. 10.1037/a0035661 [T1; V]
- Ntoumanis N, Ng JYY, Prestwich A, et al. (2021). A meta-analysis of self-determination theory-informed intervention studies in the health domain. Health Psychology Review 15(2):214-244. 10.1080/17437199.2020.1718529 [T1; V]
- Patrick H, Knee CR, Canevello A, Lonsbary C (2007). The role of need fulfillment in relationship functioning and well-being. JPSP 92(3):434-457. 10.1037/0022-3514.92.3.434 [T1; V]
- Knee CR, Hadden BW, Porter B, Rodriguez LM (2013). Self-determination theory and romantic relationship processes. Pers Soc Psychol Rev 17(4):307-324. 10.1177/1088868313498000 [T1; V]
- Deci EL, La Guardia JG, Moller AC, Scheiner MJ, Ryan RM (2006). On the benefits of giving as well as receiving autonomy support. PSPB 32(3):313-327. 10.1177/0146167205282148 [T1; V]
- Peters D, Calvo RA, Ryan RM (2018). Designing for motivation, engagement and wellbeing in digital experience. Frontiers in Psychology 9:797. 10.3389/fpsyg.2018.00797 [T1 conceptual; V]
- Villalobos-Zuniga G, Cherubini M (2020). Apps that motivate: a taxonomy of app features based on SDT. Int J Human-Computer Studies 140:102449. 10.1016/j.ijhcs.2020.102449 [T1; V]
- Sailer M, Hense JU, Mayr SK, Mandl H (2017). How gamification motivates. Computers in Human Behavior 69:371-380. 10.1016/j.chb.2016.12.033 [T1; V]
- Przybylski AK, Rigby CS, Ryan RM (2010). A motivational model of video game engagement. Review of General Psychology 14(2):154-166. 10.1037/a0019440 [T1; V]
- Ryan RM, Rigby CS, Przybylski A (2006). The motivational pull of video games. Motivation and Emotion 30(4):344-360. 10.1007/s11031-006-9051-8 [T1; M]
- Vansteenkiste M, Ryan RM, Soenens B (2020). Basic psychological need theory: advancements, critical themes, and future directions. Motivation and Emotion 44(1):1-31. 10.1007/s11031-019-09818-1 [T1; M]
- Bartholomew KJ, Ntoumanis N, Ryan RM, Thogersen-Ntoumani C (2011). Psychological need thwarting in the sport context. J Sport and Exercise Psychology 33(1):75-102. 10.1123/jsep.33.1.75 [T1; V]
- Impett EA, Gable SL, Peplau LA (2005). Giving up and giving in: costs and benefits of daily sacrifice in intimate relationships. JPSP 89(3):327-344. 10.1037/0022-3514.89.3.327 [T1; V]
- Impett EA, Gordon AM, Kogan A, Oveis C, Gable SL, Keltner D (2010). Moving toward more perfect unions. JPSP 99(6):948-963. 10.1037/a0020271 [T1; V]
- Gable SL, Impett EA (2012). Approach and avoidance motives and close relationships. Social and Personality Psychology Compass 6(1):95-108. 10.1111/j.1751-9004.2011.00405.x [T1; M]
- Seligman C, Fazio RH, Zanna MP (1980). Effects of salience of extrinsic rewards on liking and loving. JPSP 38(3):453-460. 10.1037/0022-3514.38.3.453 [T1; M, findings U]
- Kunda Z, Schwartz SH (1983). Undermining intrinsic moral motivation. JPSP 45(4):763-771. 10.1037/0022-3514.45.4.763 [T1; M]
- Gneezy U, Rustichini A (2000). A fine is a price. J Legal Studies 29(1):1-17. 10.1086/468061 [T1; V]
- Heyman J, Ariely D (2004). Effort for payment. Psychological Science 15(11):787-793. 10.1111/j.0956-7976.2004.00757.x [T1; V]
- Mellstrom C, Johannesson M (2008). Crowding out in blood donation: was Titmuss right? J European Economic Association 6(4):845-863. 10.1162/jeea.2008.6.4.845 [T1; M]
- Murray SL, Holmes JG, Griffin DW (1996). The self-fulfilling nature of positive illusions in romantic relationships. JPSP 71(6):1155-1180. 10.1037/0022-3514.71.6.1155 [T1; M]

### Gamification, streaks, loss aversion, ethics
- Hamari J, Koivisto J, Sarsa H (2014). Does gamification work? HICSS 47:3025-3034. 10.1109/hicss.2014.377 [T1; V]
- Koivisto J, Hamari J (2019). The rise of motivational information systems. Int J Information Management 45:191-210. 10.1016/j.ijinfomgt.2018.10.013 [T1; V]
- Sailer M, Homner L (2020). The gamification of learning: a meta-analysis. Educational Psychology Review 32(1):77-112. 10.1007/s10648-019-09498-w [T1; V]
- Bai S, Hew KF, Huang B (2020). Does gamification improve student learning outcome? Educational Research Review 30:100322. 10.1016/j.edurev.2020.100322 [T1; S]
- Mekler ED, Bruhlmann F, Opwis K, Tuch AN (2013). Do points, levels and leaderboards harm intrinsic motivation? Proc. Gameful 2013:66-73. 10.1145/2583008.2583017 [T1; V]
- Mekler ED, Bruhlmann F, Opwis K, Tuch AN (2013). Disassembling gamification. CHI EA 2013:1137-1142. 10.1145/2468356.2468559 [T1; V]
- Mekler ED, Bruhlmann F, Tuch AN, Opwis K (2017). Towards understanding the effects of individual gamification elements on intrinsic motivation and performance. Computers in Human Behavior 71:525-534. 10.1016/j.chb.2015.08.048 [T1; M+S]
- Hanus MD, Fox J (2015). Assessing the effects of gamification in the classroom. Computers and Education 80:152-161. 10.1016/j.compedu.2014.08.019 [T1; M+S]; Corrigendum (2018), Computers and Education 127:298. 10.1016/j.compedu.2018.09.019 [M]
- Hamari J (2017). Do badges increase user activity? Computers in Human Behavior 71:469-478. 10.1016/j.chb.2015.03.036 [T1; M+S]
- Anderson A, Huttenlocher D, Kleinberg J, Leskovec J (2013). Steering user behavior with badges. WWW '13:95-106. 10.1145/2488388.2488398 [T1; V partial]
- Johnson D, Deterding S, Kuhn K-A, Staneva A, Stoyanov S, Hides L (2016). Gamification for health and wellbeing: a systematic review. Internet Interventions 6:89-106. 10.1016/j.invent.2016.10.002 [T1; V]
- Edwards EA, Lumsden J, Rivas C, et al. (2016). Gamification for health promotion: systematic review of behaviour change techniques in smartphone apps. BMJ Open 6(10):e012447. 10.1136/bmjopen-2016-012447 [T1; V]
- Cheng VWS, Davenport T, Johnson D, Vella K, Hickie IB (2019). Gamification in apps and technologies for improving mental health and well-being. JMIR Mental Health 6(6):e13717. 10.2196/13717 [T1; V]
- Litvin S, Saunders R, Maier MA, Luttke S (2020). Gamification as an approach to improve resilience and reduce attrition in mobile mental health interventions. PLoS ONE 15(9):e0237220. 10.1371/journal.pone.0237220 [T1; V]
- Looyestyn J, Kernot J, Boshoff K, Ryan J, Edney S, Maher C (2017). Does gamification increase engagement with online programs? PLoS ONE 12(3):e0173403. 10.1371/journal.pone.0173403 [T1; V]
- Mazeas A, Duclos M, Pereira B, Chalabaev A (2022). Evaluating the effectiveness of gamification on physical activity. J Medical Internet Research 24(1):e26779. 10.2196/26779 [T1; V]
- Patel MS, Small DS, Harrison JD, et al. (2019). Effectiveness of behaviorally designed gamification interventions with social incentives... (STEP UP). JAMA Internal Medicine 179(12):1624. 10.1001/jamainternmed.2019.3505 [T1; V]
- Six SG, Byrne KA, Tibbett TP, Pericot-Valverde I (2021). Examining the effectiveness of gamification in mental health apps for depression. JMIR Mental Health 8(11):e32199. 10.2196/32199 [T1; V]
- Sardi L, Idri A, Fernandez-Aleman JL (2017). A systematic review of gamification in e-Health. J Biomedical Informatics 71:31-48. 10.1016/j.jbi.2017.05.011 [T1; M]
- Toda AM, Valle PHD, Isotani S (2018). The dark side of gamification. CCIS (HEFA):143-156. 10.1007/978-3-319-97934-2_9 [T1; M]
- Rodrigues L, Pereira FD, Toda AM, et al. (2022). Gamification suffers from the novelty effect but benefits from the familiarization effect. Int J Educational Technology in Higher Education 19(1):13. 10.1186/s41239-021-00314-6 [T1; V]
- Shin G, Feng Y, Jarrahi MH, Gafinowitz N (2018). Beyond novelty effect: activity tracker use. JAMIA Open 2(1):62-72. 10.1093/jamiaopen/ooy048 [T1; V]
- Nicholson S (2015). A RECIPE for meaningful gamification. In Gamification in Education and Business, 1-20. 10.1007/978-3-319-10208-5_1 [T2; M]
- Deterding S, Dixon D, Khaled R, Nacke L (2011). From game design elements to gamefulness. MindTrek:9-15. 10.1145/2181037.2181040 [T1; M]
- Kivetz R, Urminsky O, Zheng Y (2006). The goal-gradient hypothesis resurrected. J Marketing Research 43(1):39-58. 10.1509/jmkr.43.1.39 [T1; V]
- Nunes JC, Dreze X (2006). The endowed progress effect. J Consumer Research 32(4):504-512. 10.1086/500480 [T1; V]
- Aulagnon R, Cristia J, Cueto S, Malamud O (2025). Streaks to success? Highlighting streaks on student effort and learning. NBER Working Paper 34173, 10.3386/w34173 [V]; published as Economics of Education Review 109:102721, 10.1016/j.econedurev.2025.102721 [M]
- Renfree I, Harrison D, Marshall P, Stawarz K, Cox A (2016). Don't kick the habit. CHI EA:2932-2939. 10.1145/2851581.2892495 [T1; V]
- Hristova D, Jovicic S, Gobl B, de Freitas S, Slunecko T (2022). "Why did we lose our snapchat streak?" Computers in Human Behavior Reports 5:100172. 10.1016/j.chbr.2022.100172 [T1; V]; Hristova D, Dumit J, Lieberoth A, Slunecko T (2019). Snapchat streaks: how adolescents metagame gamification in social media. 10.31234/osf.io/nszex [P; V]
- van Essen CM, Van Ouytsel J (2023). Snapchat streaks... Telematics and Informatics Reports 11:100087. 10.1016/j.teler.2023.100087 [T1; V]
- Curran M, Larade N, Ozakinci G, Tymowski-Gionet G, Dombrowski SU (2024). Look, over there! A streaker! Health Psychology and Behavioral Medicine. 10.1080/21642850.2024.2416505 [T1; V]
- Sharif MA, Shu SB (2017). The benefits of emergency reserves. J Marketing Research 54(3):495-509. 10.1509/jmr.15.0231 [T1; V]; Sharif MA, Shu SB (2021). Nudging persistence after failure through emergency reserves. OBHDP 163:17-29. 10.1016/j.obhdp.2019.01.004 [M]
- Brown AL, Imai T, Vieider FM, Camerer CF (2024). Meta-analysis of empirical estimates of loss aversion. J Economic Literature 62(2):485-516. 10.1257/jel.20221698 [T1; V]
- Mrkva K, Johnson EJ, Gachter S, Herrmann A (2020). Moderating loss aversion. J Consumer Psychology 30(3):407-428. 10.1002/jcpy.1156 [T1; V]
- Gal D, Rucker DD (2018). The loss of loss aversion. J Consumer Psychology 28(3):497-516. 10.1002/jcpy.1047 [T1; M]
- Kahneman D, Tversky A (1979). Prospect theory. Econometrica 47(2):263-292. 10.2307/1914185 [T1; M]
- Montag C, Lachmann B, Herrlich M, Zweig K (2019). Addictive features of social media/messenger platforms and freemium games. Int J Environmental Research and Public Health 16(14):2612. 10.3390/ijerph16142612 [T1; V]
- Ferster CB, Skinner BF (1957). Schedules of reinforcement. 10.1037/10627-000 [T2; M]; Schull ND (2012). Addiction by design. Princeton UP. 10.1515/9781400834655 [T2; M]; Eyal N (2014). Hooked. Portfolio/Penguin [T2; U not opened]
- Ademi N (2026). Addiction by design? Behavioral design, persuasive technology, and their societal implications. Proceedings 148:11. 10.3390/proceedings2026148011 [T1/2; V]
- Susser D, Roessler B, Nissenbaum H (2019). Technology, autonomy, and manipulation. Internet Policy Review 8(2). 10.14763/2019.2.1410 [T1; V]
- Kim TW, Werbach K (2016). More than just a game: ethical issues in gamification. Ethics and Information Technology 18(2):157-173. 10.1007/s10676-016-9401-5 [T1; M]
- Hansen PG, Jespersen AM (2013). Nudge and the manipulation of choice. European Journal of Risk Regulation 4(1):3-28. 10.1017/s1867299x00002762 [T1; M]
- Berdichevsky D, Neuenschwander E (1999). Toward an ethics of persuasive technology. Communications of the ACM 42(5):51-58. 10.1145/301353.301410 [T1; M]; Fogg BJ (2003). The ethics of persuasive technology. In Persuasive Technology, 211-239. 10.1016/b978-155860643-2/50011-1 [T2; M]
- Danaher J, Nyholm S, Earp BD (2018). The quantified relationship. American Journal of Bioethics 18(2):3-19. 10.1080/15265161.2017.1409823 [T1; V]

### Habits, rituals, couple practices, landmarks
- Lally P, van Jaarsveld CHM, Potts HWW, Wardle J (2010). How are habits formed. Eur J Social Psychology 40(6):998-1009. 10.1002/ejsp.674 [T1; V+S]
- Singh B, Murphy A, Maher C, Smith AE (2024). Time to form a habit. Healthcare 12(23):2488. 10.3390/healthcare12232488 [T1; V]
- Wood W, Neal DT (2007). A new look at habits and the habit-goal interface. Psychological Review 114(4):843-863. 10.1037/0033-295x.114.4.843 [T1; V]
- Wood W, Runger D (2016). Psychology of habit. Annual Review of Psychology 67:289-314. 10.1146/annurev-psych-122414-033417 [T1; V]
- Wood W, Quinn JM, Kashy DA (2002). Habits in everyday life. JPSP 83(6):1281-1297. 10.1037/0022-3514.83.6.1281 [T1; V]
- Gardner B (2015). A review and analysis of the use of 'habit'... Health Psychology Review 9(3):277-295. 10.1080/17437199.2013.876238 [T1; V]
- Gollwitzer PM, Sheeran P (2006). Implementation intentions and goal achievement. Advances in Experimental Social Psychology 38:69-119. 10.1016/s0065-2601(06)38002-1 [T1; S]
- Fogg BJ (2009). A behavior model for persuasive design. Persuasive '09. 10.1145/1541948.1541999 [T1; V]
- Stawarz K, Cox AL, Blandford A (2015). Beyond self-tracking and reminders. CHI '15:2653-2662. 10.1145/2702123.2702230 [T1; V]
- Baretta D, Gillmann N, Edgren R, Inauen J (2024). HabitWalk. Applied Psychology: Health and Well-Being 17(1):e12605. 10.1111/aphw.12605 [T1; V]
- Fiese BH, Tomcho TJ, Douglas M, et al. (2002). A review of 50 years of research on family routines and rituals. J Family Psychology 16(4):381-390. 10.1037/0893-3200.16.4.381 [T1; V]
- Crespo C, Davide IN, Costa ME, Fletcher GJO (2008). Family rituals in married couples. Personal Relationships 15(2):191-203. 10.1111/j.1475-6811.2008.00193.x [T1; V]
- Bruess CJ, Pearson JC (1997). Interpersonal rituals in marriage and adult friendship. Communication Monographs 64(1):25-46. 10.1080/03637759709376403 [T1; M]
- Norton MI, Gino F (2014). Rituals alleviate grieving for loved ones, lovers, and lotteries. J Experimental Psychology: General 143(1):266-272. 10.1037/a0031772 [T1; V]
- Hobson NM, Schroeder J, Risen JL, Xygalatas D, Inzlicht M (2018). The psychology of rituals. Pers Soc Psychol Rev 22(3):260-284. 10.1177/1088868317734944 [T1; V]
- Vohs KD, Wang Y, Gino F, Norton MI (2013). Rituals enhance consumption. Psychological Science 24(9):1714-1721. 10.1177/0956797613478949 [T1; V]
- Aron A, Norman CC, Aron EN, McKenna C, Heyman RE (2000). Couples' shared participation in novel and arousing activities. JPSP 78(2):273-284. 10.1037/0022-3514.78.2.273 [T1; V]
- Reissman C, Aron A, Bergen MR (1993). Shared activities and marital satisfaction. J Social and Personal Relationships 10(2):243-254. 10.1177/026540759301000205 [T1; M]
- Girme YU, Overall NC, Faingataa S (2014). "Date nights" take two. Personal Relationships 21(1):125-149. 10.1111/pere.12020 [T1; V]
- Muise A, Harasymchuk C, Day LC, Bacev-Giles C, Gere J, Impett EA (2019). Broadening your horizons. JPSP 116(2):237-258. 10.1037/pspi0000148 [T1; V]
- Coulter K, Malouff JM (2013). Effects of an intervention designed to enhance romantic relationship excitement. Couple and Family Psychology 2(1):34-44. 10.1037/a0031719 [T1; V]
- Algoe SB, Gable SL, Maisel NC (2010). It's the little things. Personal Relationships 17(2):217-233. 10.1111/j.1475-6811.2010.01273.x [T1; V]
- Lyubomirsky S, Layous K (2013). How do simple positive activities increase well-being? Current Directions in Psychological Science 22(1):57-62. 10.1177/0963721412469809 [T1; V]
- Lyubomirsky S, Sheldon KM, Schkade D (2005). Pursuing happiness. Review of General Psychology 9(2):111-131. 10.1037/1089-2680.9.2.111 [T1; V]
- Slatcher RB, Pennebaker JW (2006). How do I love thee? Let me count the words. Psychological Science 17(8):660-664. 10.1111/j.1467-9280.2006.01762.x [T1; V]
- Finkel EJ, Slotter EB, Luchies LB, Walton GM, Gross JJ (2013). A brief intervention to promote conflict reappraisal preserves marital quality over time. Psychological Science 24(8):1595-1601. 10.1177/0956797612474938 [T1; V]
- Alea N, Bluck S (2007). I'll keep you in mind: the intimacy function of autobiographical memory. Applied Cognitive Psychology 21(8):1091-1111. 10.1002/acp.1316 [T1; V]
- Bryant FB, Smart CM, King SP (2005). Using the past to enhance the present: positive reminiscence. J Happiness Studies 6(3):227-260. 10.1007/s10902-005-3889-4 [T1; M]
- Harkin B, Webb TL, Chang BPI, et al. (2016). Does monitoring goal progress promote goal attainment? Psychological Bulletin 142(2):198-229. 10.1037/bul0000025 [T1; V]
- Vowels LM, Carnelley KB (2022). Partner support and goal outcomes: a multilevel meta-analysis. European J Social Psychology 52(4):679-694. 10.1002/ejsp.2846 [T1; V]
- Cordova JV, Fleming CJE, Morrill MI, et al. (2014). The Marriage Checkup: a randomized controlled trial of annual relationship health checkups. JCCP 82(4):592-604. 10.1037/a0037097 [T1; V]
- Trillingsgaard T, Fentz HN, Hawrilenko M, Cordova JV (2016). A randomized controlled trial of the Marriage Checkup adapted for private practice. JCCP. 10.1037/ccp0000141 [T1; M]; Leth-Nissen AB, Fentz HN, Stadler G, Trillingsgaard TL (2023). A randomized controlled trial of a 5-year marriage checkup booster session. J Marital and Family Therapy. 10.1111/jmft.12601 [T1; M]
- Dai H, Milkman KL, Riis J (2014). The fresh start effect. Management Science 60(10):2563-2582. 10.1287/mnsc.2014.1901 [T1; V]
- Dai H, Milkman KL, Riis J (2015). Put your imperfections behind you. Psychological Science 26(12):1927-1936. 10.1177/0956797615605818 [T1; V]
- Peetz J, Wilson AE (2013). The post-birthday world. JPSP 104(2):249-266. 10.1037/a0030477 [T1; V]
- Koo M, Dai H, Song CE (2019). How anticipated temporal landmarks undermine motivation for continued goal pursuit. Academy of Management Proceedings 2019(1):11222. 10.5465/ambpp.2019.11222abstract [T1 conference; V]
- Beshears J, Dai H, Milkman KL, Benartzi S (2021). Using fresh starts to nudge increased retirement savings. OBHDP 167:72-87. 10.1016/j.obhdp.2021.06.005 [T1; M]
- Cinel C, Cortis Mack C, Ward G (2018). Towards augmented human memory. J Experimental Psychology: General 147(5):632-661. 10.1037/xge0000441 [T1; V]
- Sellen AJ, Whittaker S (2010). Beyond total capture. Communications of the ACM 53(5):70-77. 10.1145/1735223.1735243 [T1; S]
- Gottman Institute, "State of the Union meetings" blog, https://www.gottman.com/blog/state-of-the-union-meeting/ [T4; W]

### Notifications and attention
- Mehrotra A, Pejovic V, Vermeulen J, Hendley R, Musolesi M (2016). My phone and me. CHI '16:1021-1032. 10.1145/2858036.2858566 [T1; V]
- Pielot M, Church K, de Oliveira R (2014). An in-situ study of mobile phone notifications. MobileHCI '14:233-242. 10.1145/2628363.2628364 [T1; M]
- Pielot M, de Oliveira R, Kwak H, Oliver N (2014). Didn't you see my message? CHI '14:3319-3328. 10.1145/2556288.2556973 [T1; V]
- Pielot M, Rello L (2017). Productive, anxious, lonely. MobileHCI '17. 10.1145/3098279.3098526 [T1; V]
- Pielot M, Vradi A, Park S (2018). Dismissed! MobileHCI '18. 10.1145/3229434.3229445 [T1; M]
- Stothart C, Mitchum A, Yehnert C (2015). The attentional cost of receiving a cell phone notification. JEP: Human Perception and Performance 41(4):893-897. 10.1037/xhp0000100 [T1; V]
- Kushlev K, Proulx J, Dunn EW (2016). "Silence your phones". CHI '16:1011-1020. 10.1145/2858036.2858359 [T1; V]
- Fitz N, Kushlev K, Jagannathan R, Lewis T, Paliwal D, Ariely D (2019). Batching smartphone notifications can improve well-being. Computers in Human Behavior 101:84-94. 10.1016/j.chb.2019.07.016 [T1; V]
- Bidargaddi N, Almirall D, Murphy S, et al. (2018). To prompt or not to prompt? JMIR mHealth and uHealth 6(11):e10123. 10.2196/10123 [T1; V]
- Klasnja P, Smith S, Seewald NJ, et al. (2019). Efficacy of contextually tailored suggestions for physical activity (HeartSteps). Annals of Behavioral Medicine 53(6):573-582. 10.1093/abm/kay067 [T1; V]
- Nahum-Shani I, Smith SN, Spring BJ, et al. (2018). Just-in-time adaptive interventions in mobile health. Annals of Behavioral Medicine 52(6):446-462. 10.1007/s12160-016-9830-8 [T1; M]
- Wohllebe A, Hubner D, Radtke U, Podruzsik S (2021). Mobile apps in retail: effect of push notification frequency. Innovative Marketing 17(2):102-111. 10.21511/im.17(2).2021.10 [T1; V]
- Wohllebe A (2020). Consumer acceptance of app push notifications: systematic review on the influence of frequency. Int J Interactive Mobile Technologies 14(13):36. 10.3991/ijim.v14i13.14563 [T1; V]
- Dingler T, Pielot M (2015). I'll be there for you. MobileHCI '15. 10.1145/2785830.2785840 [T1; V]
- Hall JA, Baym NK (2012). Calling and texting (too much). New Media and Society 14(2):316-331. 10.1177/1461444811415047 [T1; V]
- Bayer JB, Campbell SW, Ling R (2016). Connection cues. Communication Theory 26(2):128-149. 10.1111/comt.12090 [T1; V]
- Roberts JA, David ME (2016). My life has become a major distraction from my cell phone. Computers in Human Behavior 54:134-141. 10.1016/j.chb.2015.07.058 [T1; M]; McDaniel BT, Coyne SM (2016). "Technoference". Psychology of Popular Media Culture 5(1):85-98. 10.1037/ppm0000065 [T1; M]
- Przybylski AK, Murayama K, DeHaan CR, Gladwell V (2013). Motivational, emotional, and behavioral correlates of fear of missing out. Computers in Human Behavior 29(4):1841-1848. 10.1016/j.chb.2013.02.014 [T1; M]
- Apple, Human Interface Guidelines: Notifications; Managing notifications (developer.apple.com/design/human-interface-guidelines; fetched 2026-10-26) [T2; W]
- Apple, App Store Review Guidelines (sections 3.1.2, 4.5.4, 5.1.1(v)); developer.apple.com/app-store/review/guidelines (fetched 2026-10-26) [T2; W]
- Android Developers, Notification runtime permission; Create and manage notification channels (fetched 2026-10-26) [T2; W]
- Google Play Console Help, Payments policy (support.google.com/googleplay/android-developer/answer/9858738; fetched 2026-10-26) [T2; W]

### Dark patterns, ethics and regulation
- Mathur A, Acar G, Friedman MJ, et al. (2019). Dark patterns at scale. PACM HCI 3(CSCW):81. 10.1145/3359183 [T1; V]
- Gray CM, Kou Y, Battles B, Hoggatt J, Toombs AL (2018). The dark (patterns) side of UX design. CHI '18. 10.1145/3173574.3174108 [T1; V abstract]
- Luguri J, Strahilevitz LJ (2021). Shining a light on dark patterns. Journal of Legal Analysis 13(1):43-109. 10.1093/jla/laaa006 [T1; V]
- Di Geronimo L, Braz L, Fregnan E, Palomba F, Bacchelli A (2020). UI dark patterns and where to find them. CHI '20. 10.1145/3313831.3376600 [T1; V]
- Bongard-Blanchy K, Rossi A, Rivas S, et al. (2021). "I am definitely manipulated, even when I am aware of it." DIS '21:763-776. 10.1145/3461778.3462086 [T1; V]
- Gray CM, Chen J, Chivukula SS, Qu L (2021). End user accounts of dark patterns as felt manipulation. PACM HCI 5(CSCW2). 10.1145/3479516 [T1; V]
- Gunawan J, Pradeep A, Choffnes D, Hartzog W, Wilson C (2021). A comparative study of dark patterns across web and mobile modalities. PACM HCI 5(CSCW2). 10.1145/3479521 [T1; M]
- Mildner T, Savino G, Doyle PR, Cowan BR, Malaka R (2023). About engaging and governing strategies. CHI '23. 10.1145/3544548.3580695 [T1; V]
- Mildner T, Savino G, Schoning J, Malaka R (2024). Dark patterns: manipulative design strategies in digital health applications. Bundesgesundheitsblatt 67(3):308-315. 10.1007/s00103-024-03840-6 [T1; V]
- De Freitas J, Oguz-Uguralp Z, Kaan-Uguralp A (2025). Emotional manipulation by AI companions. arXiv:2508.19258v3 [P; V]
- Coulter RH, Pinto MB (1995). Guilt appeals in advertising. JAP 80(6):697-705. 10.1037/0021-9010.80.6.697 [T1; V]
- Witte K, Allen M (2000). A meta-analysis of fear appeals. Health Education and Behavior 27(5):591-615. 10.1177/109019810002700506 [T1; M]; Tannenbaum MB et al. (2015). Appealing to fear. Psychological Bulletin 141(6):1178-1204. 10.1037/a0039729 [T1; M]
- FTC (2022, 15 Sept). Bringing dark patterns to light (staff report) and press release [T2; W]
- Federal Register: FTC, Revision of the Negative Option Rule... (12 Feb 2026), and Rule Concerning the Use of Prenotification Negative Option Plans, ANPRM (13 Mar 2026), federalregister.gov documents 2026-02866 and 2026-04952 [T2; W]
- Regulation (EU) 2022/2065 (DSA), Art. 25 (text via EU Publications Office) [T2; W]; Directive 2005/29/EC (UCPD), Arts. 5, 8, 9 and Annex I(7), consolidated text [T2; W]; EDPB Guidelines 03/2022 v2.0 (24 Feb 2023) [T2; W]; European Commission Better Regulation portal, Digital Fairness Act initiative 14622 [T2; W]
- CMA (2022, 5 April). Online choice architecture: how digital design can harm competition and consumers [T2; W]; Digital Markets, Competition and Consumers Act 2024 and S.I. 2026/284 (Commencement No. 3) [T2; W]
- Law No. 6502 on Consumer Protection (Arts. 52, 62) and Law No. 6698 KVKK (Art. 6, as amended by Law 7499), mevzuat.gov.tr (fetched 2026-10-26) [T2; W]; GDPR Arts. 9, 17, 20, 25 (gdpr-info.eu reproduction) [T2; W]

### Couple interventions, engagement and metrics
- Kernova L, Halamova J, Deriglazov D (2025). Effectiveness of digital interventions on relationship satisfaction among couples. BMC Psychology 13:1069. 10.1186/s40359-025-03444-y [T1; V, full text read]
- Doss BD, Cicila LN, Georgia EJ, et al. (2016). A randomized controlled trial of the web-based OurRelationship program. JCCP 84(4):285-296. 10.1037/ccp0000063 [T1; V]
- Doss BD, Knopp K, Roddy MK, Rothman K, Hatch SG, Rhoades GK (2020). Online programs improve relationship functioning for distressed low-income couples. JCCP 88(4):283-294. 10.1037/ccp0000479 [T1; V]
- Le Y, Roddy MK, Rothman K, Salivar EG, Guttman S, Doss BD (2023). A randomized controlled trial of the online OurRelationship program with varying levels of coach support. Internet Interventions 34:100661. 10.1016/j.invent.2023.100661 [T1; V]
- Roddy MK, Knopp K, Georgia Salivar E, Doss BD (2020/21). Maintenance of relationship and individual functioning gains following online relationship programs for low-income couples. Family Process 60(1):102-118. 10.1111/famp.12541 [T1; M]
- Megale A, Peterson E, Friedlander ML (2022). How effective is online couple relationship education? Contemporary Family Therapy. 10.1007/s10591-021-09585-7 [T1; V]
- Hawkins AJ, Blanchard VL, Baldwin SA, Fawcett EB (2008). Does marriage and relationship education work? JCCP 76(5):723-734. 10.1037/a0012584 [T1; V]
- Griffes SE, Hardy NR, Gregson TJ, Brosi MW, Gardner B (2024). Couple relationship education content. Family Process. 10.1111/famp.13043 [T1; V]
- Aicken C, Gabb J, Di Martino S, Witney T, Lucassen M (2025). Exploring the potential of a digital intervention to enhance couple relationships (the Paired app). JMIR mHealth and uHealth 13:e55433. 10.2196/55433 [T1; V, full text read]
- Rogge RD, Macri JA, Okwudili K, Crasta D (2026). A blueprint for connection: Agape app. Behavioral Sciences 16(7):1182. 10.3390/bs16071182 [T1; V]
- Braithwaite SR, Fincham FD (2007). ePREP. J Social and Clinical Psychology 26(5):609-622. 10.1521/jscp.2007.26.5.609 [T1; M]; Doss BD, Feinberg LK, Rothman K, Roddy MK, Comer JS (2017). Using technology to enhance and expand interventions for couples and families. J Family Psychology 31(8):983-993. 10.1037/fam0000349 [T1; M]
- Christensen A, Atkins DC, Berns S, Wheeler J, Baucom DH, Simpson LE (2004). Traditional versus integrative behavioral couple therapy. JCCP 72(2):176-191. 10.1037/0022-006x.72.2.176 [T1; V]; Stuart RB (1969). Operant-interpersonal treatment for marital discord. JCCP 33(6):675-682. 10.1037/h0028475 [T1; M]
- Weitkamp K, Bodenmann G (2022). Couples coping together: a scoping review. Frontiers in Psychology 13:876455. 10.3389/fpsyg.2022.876455 [T1; M]; Bakhurst MG, McGuire ACL, Halford WK (2016). Couple CARE in Uniform pilot RCT. J Couple and Relationship Therapy 16(3):167-187. 10.1080/15332691.2016.1238797 [T1; M]
- Hassenzahl M, Heidecker S, Eckoldt K, Diefenbach S, Hillmann U (2012). All you need is love. ACM TOCHI 19(4). 10.1145/2395131.2395137 [T1; V]
- Thieme A, Wallace J, Thomas J, et al. (2011). Lovers' box. Int J Human-Computer Studies 69(5):283-297. 10.1016/j.ijhcs.2010.12.006 [T1; M]
- Kelders SM, Kok RN, Ossebaard HC, Van Gemert-Pijnen JEWC (2012). Persuasive system design does matter. J Medical Internet Research 14(6):e152. 10.2196/jmir.2104 [T1; V]
- Eysenbach G (2005). The law of attrition. JMIR 7(1):e11. 10.2196/jmir.7.1.e11 [T1; M]
- Yardley L, Spring BJ, Riper H, et al. (2016). Understanding and promoting effective engagement with digital behavior change interventions. Am J Preventive Medicine 51(5):833-842. 10.1016/j.amepre.2016.06.015 [T1; V]
- Perski O, Blandford A, West R, Michie S (2017). Conceptualising engagement with digital behaviour change interventions. Translational Behavioral Medicine 7(2):254-267. 10.1007/s13142-016-0453-1 [T1; V]
- Baumel A, Muench F, Edan S, Kane JM (2019). Objective user engagement with mental health apps. JMIR 21(9):e14567. 10.2196/14567 [T1; V]
- Meyerowitz-Katz G, Ravi S, Arnolda L, Feng X, Maberly G, Astell-Burt T (2020). Rates of attrition and dropout in app-based interventions for chronic disease. JMIR 22(9):e20283. 10.2196/20283 [T1; V]
- Pratap A, Neto EC, Snyder P, et al. (2020). Indicators of retention in remote digital health studies. npj Digital Medicine 3:21. 10.1038/s41746-020-0224-8 [T1; V]
- Rodden K, Hutchinson H, Fu X (2010). Measuring the user experience on a large scale. CHI '10:2395-2398. 10.1145/1753326.1753687 [T1; V]
- Lukoff K, Yu C, Kientz J, Hiniker A (2018). What makes smartphone use meaningful or meaningless? IMWUT 2(1):22. 10.1145/3191754 [T1; V]
- Lyngs U, Lukoff K, Slovak P, et al. (2019). Self-control in cyberspace. CHI '19. 10.1145/3290605.3300361 [T1; M]
- Chen M, Carl KV, Hinz O (2025). Continued usage of mobile fitness applications: a systematic literature review. Management Review Quarterly 76(3):2533-2584. 10.1007/s11301-025-00537-1 [T1; V abstract]
- Meta (Mosseri A) (2018, 11 Jan). Bringing people closer together, Facebook Newsroom (Wayback Machine copy) [T4; W]
- RevenueCat (2026). State of Subscription Apps 2026, revenuecat.com [T4 vendor; W]
- Duolingo, Inc. Form 10-K for FY2025 (filed 2026-02-27), SEC EDGAR [T3; W]; Mansur O (2022, 31 Jan). The Duolingo streak uses habit research to keep you motivated, blog.duolingo.com [T4; W]

### Switching costs, memory and recaps, monetisation
- Vazquez-Carrasco R, Foxall GR (2006). Positive vs. negative switching barriers. J Consumer Behaviour 5(4):367-379. 10.1002/cb.187 [T1; V]
- Burnham TA, Frels JK, Mahajan V (2003). Consumer switching costs. J Academy of Marketing Science 31(2):109-126. 10.1177/0092070302250897 [T1; M]; Jones MA, Mothersbaugh DL, Beatty SE (2000). Switching barriers and repurchase intentions in services. J Retailing 76(2):259-274. 10.1016/s0022-4359(00)00024-5 [T1; M]
- Norton MI, Mochon D, Ariely D (2012). The IKEA effect. J Consumer Psychology 22(3):453-460. 10.1016/j.jcps.2011.08.002 [T1; V]
- Petrelli D, Whittaker S (2010). Family memories in the home. Personal and Ubiquitous Computing 14(2):153-169. 10.1007/s00779-009-0279-7 [T1; M]
- Sas C, Whittaker S (2013). Design for forgetting. CHI '13:1823-1832. 10.1145/2470654.2466241 [T1; V]
- Gulotta R, Odom W, Forlizzi J, Faste H (2013). Digital artifacts as legacy. CHI '13:1813-1822. 10.1145/2470654.2466240 [T1; V]
- Elsden C, Kirk DS, Durrant AC (2016). A quantified past. Human-Computer Interaction 31(6):518-557. 10.1080/07370024.2015.1093422 [T1; M]
- Jungselius B, Weilenmann A (2023). Keeping memories alive. Social Media + Society 9(4). 10.1177/20563051231207850 [T1; V]
- Annabell T, Rasmussen NV (2025). An algorithmic event: the celebration and critique of Spotify Wrapped. New Media and Society 28(10):5620-5643. 10.1177/14614448251391301 [T1; V]
- Valiati V, Lupinacci L, Soares FB (2026). Wrap your head around it. Information, Communication and Society. 10.1080/1369118x.2026.2647352 [T1; V]
- Hamari J, Hanner N, Koivisto J (2020). "Why pay premium in freemium services?" Int J Information Management 51:102040. 10.1016/j.ijinfomgt.2019.102040 [T1; V]
- Hamari J, Hanner N, Koivisto J (2017). Service quality explains why people use freemium services but not if they go premium. IJIM. 10.1016/j.ijinfomgt.2016.09.004 [T1; M]
- Wagner TM, Benlian A, Hess T (2014). Converting freemium customers from free to premium. Electronic Markets 24(4):259-268. 10.1007/s12525-014-0168-4 [T1; M]
- Lambrecht A, Misra K (2017). Fee or free: when should firms charge for online content? Management Science 63(4):1150-1165. 10.1287/mnsc.2015.2383 [T1; M]
- Jo E, Kouaho W, Schueller SM, Epstein DA (2023). Exploring user perspectives of and ethical experiences with teletherapy apps. JMIR Mental Health 10:e49684. 10.2196/49684 [T1; V partial]
