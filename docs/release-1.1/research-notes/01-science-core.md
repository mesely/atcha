# Atcha 1.1 - science core: couple-relationship evidence base

Prepared 2026-10-26. Research notes for the product team. Not legal, clinical or medical advice.

## 0. Method, tiers, and how to read this

**Verification.** Every reference in section 9 was matched against Crossref (authors, year, title, journal, volume/pages, DOI). Where PubMed, OpenAlex or Europe PMC returned an abstract I read it, and every effect size quoted below comes from an abstract I actually read. Tags in section 9: **[A]** = abstract read; **[B]** = bibliographic details confirmed, abstract not retrievable, so I rely on the title only and say so in the text. Items I could not confirm are listed in section 9 under UNVERIFIED and are not leaned on.

**Tooling note.** The WebSearch and WebFetch tools returned a backend model error for this whole session. I substituted direct queries to the Crossref, PubMed (E-utilities), OpenAlex and Europe PMC APIs, and a plain HTTP fetch of two Gottman Institute pages (cited only as "what the institute teaches").

**Evidence tiers.** T1 = meta-analysis, systematic review, randomized trial, or large preregistered/multi-study peer-reviewed work. T2 = single peer-reviewed observational/diary/lab study, review chapter. Confidence = my confidence that the claim holds for Atcha-like users (HIGH / MEDIUM / LOW).

**Verdict tags.** USEFUL IN PRODUCT = can shape content, reveal or ritual design. INTERNAL = use for content tagging, QA or research only, not shown to users. NEVER-SCORE = must not be reduced to a number, level, badge or percentage shown to users or used to rank couples.

**Reading rule for all numbers.** Most effect sizes are correlations from self-report, mostly cross-sectional, mostly Western heterosexual samples. Correlation is not a promise of what a feature will do. Section 8 lists what is unknown.

---

## 1. Twelve decision-relevant conclusions

1. **Responsiveness, not disclosure alone, is the mechanism.** Intimacy grows when one partner discloses and the other responds with understanding, validation and care (Laurenceau et al. 1998; Laurenceau et al. 2005; Reis 2007). Every reveal screen should end with a response affordance, not just a display of two answers.
2. **Agreement is not compatibility; do not reward matching.** In large national samples couple similarity explained under 0.5% of variance in relationship satisfaction after actor and partner effects (Dyrenforth et al. 2010). Actual similarity did not predict attraction in existing relationships (Montoya et al. 2008). Matching partners on attitudes did not increase closeness in the original closeness-induction work (Aron et al. 1997). In speed-dating data, machine learning could not predict pair-specific romantic desire (the "chemistry" component) from more than 100 pre-meeting traits and preferences (Joel et al. 2017).
3. **"How well do you know me" accuracy is a weak signal and can hurt.** Empathic accuracy correlates only r = .13 with satisfaction (Sened et al. 2017); accuracy about threatening thoughts lowered closeness (Simpson et al. 2003). Gaining information by asking beats imagining the other's view (Eyal et al. 2018).
4. **Positive sharing is the best-supported low-risk content lane**: good-news sharing with enthusiastic responses (Gable et al. 2004, 2006), specific other-praising appreciation (Algoe et al. 2010, 2016), and novel shared activity (Aron et al. 2000; Muise et al. 2019). Intervention effects are small to moderate, and forced gratitude can misfire when the partner is low in responsiveness (Algoe & Zhaoyang 2016).
5. **Gottman-derived numbers are not safe to put in copy.** The 5:1 ratio, ">90% divorce prediction" and "86% vs 33% turning toward" are institute claims. The peer-reviewed prediction work is small-sample, and a re-analysis argues that this kind of divorce-prediction accuracy drops precipitously when cross-validated (Heyman & Slep 2001); an experiment that manipulated positivity found no main effect (Gottman & Tabares 2018). Whether "negative" behavior helps or hurts depends on problem severity (McNulty & Russell 2010).
6. **Structured check-ins with feedback are among the best-supported brief couple interventions** (Marriage Checkup: Cordova et al. 2014; Trillingsgaard et al. 2016; reviewed in Doss et al. 2022), and a 21-minute neutral-observer reappraisal exercise preserved marital quality in one RCT (Finkel et al. 2013). But those are annual or twice-yearly, staff-supported, and a monthly self-guided app cadence is untested.
7. **No score, no prediction.** The largest dataset (43 longitudinal studies) found that perceived partner commitment, appreciation, sexual satisfaction, perceived partner satisfaction and conflict predict relationship quality at one time point, yet change over time was largely unpredictable from self-reports (Joel et al. 2020).
8. **Stress communication and dyadic coping are the strongest "context" lever for a monthly review** (72 samples, r = .45 with satisfaction; Falconier et al. 2015a), and external stress amplifies reactivity to everyday relationship events (Neff & Karney 2009). Ask about outside stress before relationship topics. Turkish samples exist but are small and cross-sectional.
9. **Sexual communication: quality beats frequency; disclosure of dislikes needs responsiveness.** Quality of sexual communication r = .43 (relationship satisfaction) and .52 (sexual satisfaction) versus frequency .31 (Mallory 2022). Disclosing dislikes was uniquely tied to worse relationship outcomes unless partners were seen as responsive (Li & Santtila 2026, cross-sectional). This supports mutual opt-in gating, likes-first prompts, and no frequency counters.
10. **Memory of the relationship's past is systematically biased**: in a 20-year study of wives, recollections of earlier years were negatively biased relative to what they had rated at the time, and the size of the bias predicted later satisfaction (Karney & Coombs 2000). A year-in-review or time capsule built from stored original answers is therefore stronger evidence than prompting recall (an inference). Positive reminiscing and romantic nostalgia are associated with warmth and closeness (Alea & Bluck 2007; Evans et al. 2022).
11. **Rewards and streaks carry known motivational risk.** Expected tangible rewards undermined free-choice intrinsic motivation across 128 studies (Deci et al. 1999; adjacent evidence, not couple-specific). Use informational recognition (a memento) rather than contingent rewards, and keep every ritual couple-chosen.
12. **Treat every effect size as a hypothesis to test in Atcha with controls.** Evidence is overwhelmingly Western, heterosexual, self-report and cross-sectional. Within-app pre/post gains without a control are known to inflate effects (Hawkins & Erickson 2015: d = .35 pre/post versus .06 controlled in lower-income samples).

---

## 2. Cross-cutting evidence-quality notes

- **Concurrent correlations are strong; prediction of change is weak.** Relationship-specific self-report variables explained up to 45% of satisfaction variance at baseline but up to 18% at study end, and change in quality was largely unpredictable (Joel et al. 2020). Actor-reported variables predicted two to four times more variance than partner reports. Plausibly, "I feel appreciated" and "I am satisfied" travel together partly because both are one person's global view (my inference), a point consistent with sentiment override (Hawkins et al. 2002: the marital bond filters perception of the partner's behavior).
- **Most couples' satisfaction is stable, not declining**; trajectories vary (five groups in 464 newlywed spouses; Lavner & Bradbury 2010). Negative communication is hard to change and does not always predict distress (Karney & Bradbury 2020). The communication-to-satisfaction path is about as strong as satisfaction-to-communication, and neither is robust (Lavner et al. 2016). Do not build a product on "fix communication skills and satisfaction follows".
- **Generalizability.** Models developed in middle-class US samples may not hold in lower-income couples (Karney & Bradbury 2020), or across nations: the dyadic coping-satisfaction link varied across 35 nations (N = 7,973; Hilpert et al. 2016). Sexual-communication effects moderated by individualism and gender inequality (Mallory 2022). Turkish-sample evidence located here is small and cross-sectional (section 3.12).
- **Dyadic samples are overwhelmingly heterosexual couples.** I verified two same-sex references only at the bibliographic level (Kurdek 2005; Gottman et al. 2003) and did not read abstracts; treat generalization to same-sex couples as an evidence gap.

---

## 3. Construct-by-construct

### 3.1 Perceived partner responsiveness (PPR) and the intimacy process model

**Verdict: USEFUL IN PRODUCT as the core design principle; INTERNAL tagging of reaction types; NEVER-SCORE as a couple metric.** Evidence tier T1/T2. Confidence: HIGH for the mechanism pattern, MEDIUM for causal strength.

**Findings.**
- The interpersonal process model (Reis & Shaver 1988; original chapter UNVERIFIED here) holds that intimacy follows when a discloser feels understood, validated and cared for. Two event-contingent diary studies confirmed that self-disclosure and partner disclosure together predict felt intimacy at the interaction level, with partner responsiveness a partial mediator; disclosing emotion predicted intimacy more than disclosing facts (Laurenceau et al. 1998).
- In 96 married couples who completed 42 consecutive daily diaries, self-disclosure and partner disclosure each uniquely predicted daily intimacy, and perceived partner responsiveness partially mediated both; global satisfaction and demand-withdraw communication were related to daily intimacy (Laurenceau et al. 2005).
- Reis (2007) proposed PPR as one organizing construct for relationship science; Reis and Gable (2015) summarize responsiveness work [B].
- Responsiveness explains the "paradox of received support": in 67 cohabiting couples, both visible and invisible support helped only when it was responsive to the recipient's needs (Maisel & Gable 2009).
- People's sense of being understood is only modestly related to actually being understood by the partner (Reis et al. 2017). Perceived responsiveness is partly a perception.

**Caveats.** Self-report diaries; PPR and satisfaction share method variance and sentiment override; few experiments with real couples; Western samples; mediation is partial (disclosure also has direct effects).

**Implications.**
- *Reveal design*: after both answers appear, offer one-tap responses that map to the three responsiveness components named in capitalization research (understood, validated, cared for; Gable et al. 2006): for example "That makes sense", "Thank you for telling me", "Tell me more". This is an inference from the mechanism, not a tested feature.
- *Follow-up prompt*: "What is one question you want to ask about their answer?" turns display into dialogue.
- *Monthly review*: after the off-phone conversation, an optional private single question "Did you feel heard?" could be recorded for the user alone. No couple-level score.

---

### 3.2 Self-disclosure: depth, reciprocity, the 36 questions

**Verdict: USEFUL IN PRODUCT (graded depth, reciprocal reveal); depth tags INTERNAL; NEVER-SCORE "openness" or "intimacy level".** Tier T1 (meta-analysis) plus T2 experiments. Confidence: MEDIUM-HIGH that graded, reciprocal disclosure builds closeness short-term; LOW that it transforms established couples on its own.

**Findings.**
- Meta-analysis (Collins & Miller 1994): people who disclose intimately tend to be liked more; people disclose more to those they already like; and people like others more as a result of having disclosed to them. The relationship is moderated by paradigm, type of disclosure and gender, and is best read as a dynamic, reciprocal system. I could not retrieve effect sizes from the abstract and give none.
- Closeness-generating procedure (Aron et al. 1997): over 45 minutes, strangers carried out escalating self-disclosure and relationship-building tasks and ended up closer than pairs doing small talk (Study 1). Studies 2 and 3 found no closeness effect, despite adequate power, of whether pairs were matched on attitudes, were led to expect mutual liking, or were told that getting close was the goal. **What it did not show**: it was a zero-history stranger protocol with a closeness outcome measured at the session; it did not test falling in love, durable relationship change, or use with established couples. The popular "36 questions to fall in love" framing goes beyond the paper.
- Sprecher (2021), with random assignment of zero-history dyads, found the closeness task produced more closeness and other positive outcomes than a small-talk task and (less sharply) an unstructured acquaintance task, and that video-chat produced results comparable to face-to-face. This is a conceptual replication of the small-talk contrast; I found no large independent multi-lab replication.
- Reciprocity: "taking turns" in disclosure promotes liking in initial interactions (Sprecher et al. 2013; title level only [B]).
- Overly shallow expectations: in experiments strangers expected deep conversation to be awkward and unwelcome but found it less awkward and more connecting than predicted, because they underestimated how much listeners cared; predictions were more accurate with close others (Kardas et al. 2022).
- Established couples: in dating couples followed over time, disclosure correlated with satisfaction, love and commitment, but correlations were smaller at later waves and disclosure did not generally predict breakup, possibly because disclosure was uniformly high (Sprecher & Hendrick 2004).
- Women disclose only slightly more than men (d = .18, 205 studies; Dindia & Allen 1992), so do not gender-tailor depth.
- Secrecy is costly (mind-wandering to secrets predicted lower well-being, Slepian et al. 2017; self-concealment thwarted basic needs, Uysal et al. 2010), but disclosure is not unconditionally good: disclosing sexual dislikes tied to worse outcomes without responsiveness (section 3.15).

**Caveats.** Strangers and students; short-term self-report closeness; the single-item Inclusion of Other in the Self scale (Aron et al. 1992 [B]) is the usual outcome; publication bias unknown.

**Implications.**
- *Question design*: graded escalation within a session (light to meaningful), each answerable in one to three minutes; prefer prompts that elicit emotion and meaning over facts ("what was it like when...?" over "when did...?"; Laurenceau et al. 1998). Always permit skip without penalty (autonomy, section 3.14).
- *Reveal design*: both partners must answer before reveal (approximates mutual exposure); then a reciprocal follow-up ("what did their answer make you think of?"). The simultaneous-reveal rule itself has no direct experimental test; its justification is turn-taking research and avoiding anchoring on the first answer (an inference).
- *Weekly games*: Atcha's relational games map well to the closeness procedure's escalation structure. Keep the first prompt of any new pack at light depth.
- *Never promise* that a question set will make couples fall in love or "increase intimacy by X%".

---

### 3.3 Capitalization: sharing good news

**Verdict: USEFUL IN PRODUCT; "positive event" tag INTERNAL; NEVER-SCORE responding style.** Tier T2 (multi-method primary studies; one review chapter [B]). Confidence: MEDIUM-HIGH.

**Findings.**
- A review chapter summarizes the field (Gable & Reis 2010 [B]). Four studies (Gable et al. 2004): sharing positive events was associated with higher daily positive affect and well-being beyond the event itself; benefits increased when the other responded actively and constructively and not passively or destructively; couples whose partner typically responded enthusiastically had higher relationship well-being, including daily marital satisfaction.
- In 79 dating couples in videotaped interactions, responses to positive-event discussions predicted relationship well-being and break-up at two months more strongly than responses to negative-event discussions (Gable et al. 2006).
- Four experiments plus a diary study: sharing raises the perceived value of the event, especially with an enthusiastic response, and enthusiastic responses promote trust and a prosocial orientation toward the responder, for strangers and close others (Reis et al. 2010).
- Responding to good news is lower-risk than responding to bad news, and responsiveness to good news predicted later perceived availability of support in stressful times (Gable et al. 2012).
- People worry about bragging and avoid sharing, overestimating the partner's negative reaction; partners who later discover news they were not told feel devalued (nine studies, N = 2,177; Chan et al. 2021).

**Caveats.** Mostly self-report and US samples; effects are associations of style with satisfaction; I found no large preregistered independent replication.

**Implications.**
- *Question design*: a recurring "good news" lane: "Something good happened this week that you have not told them about." Pair with "How did it feel?" to elicit the event's meaning.
- *Reveal-screen follow-ups* modelled on active-constructive responding: "Ask them what happened next", "What does this say about them that you admire?" Offer reaction options that are enthusiastic by default.
- *Copy*: "Telling your partner your good news is part of staying close" is supportable; "improves your relationship" is stronger than the evidence.

---

### 3.4 Gratitude and appreciation

**Verdict: USEFUL IN PRODUCT with a "do not force it" rule; NEVER-SCORE.** Tier: T2 (diary, observational, small RCT) plus T1 meta-analyses of general gratitude interventions. Confidence: MEDIUM.

**Findings.**
- Daily-experience study of cohabiting couples: gratitude (not indebtedness) after a thoughtful benefit predicted increases in connection and satisfaction the next day, for both recipient and benefactor (Algoe et al. 2010). Earlier sorority study: perceived benefactor responsiveness predicted gratitude, and gratitude predicted later relationship outcomes (Algoe et al. 2008). The "find, remind, bind" theory: gratitude helps people find good partners, remind them of existing bonds, and bind them to responsive partners (Algoe 2012 [B]).
- Active ingredient: in couple video conversations (n = 370), the expresser's other-praising behavior, not just self-focused thanks, predicted the benefactor's perception of the expresser's responsiveness and feeling loved (Algoe et al. 2016).
- Appreciation (feeling appreciated and appreciating) was linked to responsiveness, commitment and staying together (Gordon et al. 2012). Over about 4 years, gratitude and maintenance behavior reinforced each other (Kubacka et al. 2011). Expressing gratitude raised perceived communal strength (Lambert et al. 2010) and comfort voicing relationship concerns (Lambert & Fincham 2011).
- Perceiving the partner's gratitude expressions buffered insecurely attached individuals' satisfaction; perceived rather than partner-reported expression drove the effect (Park et al. 2019). Appreciation is among the top relationship-specific predictors of quality in the 43-study analysis (Joel et al. 2020).
- Expressers underestimate how positively recipients feel and overestimate awkwardness (Kumar & Epley 2018).
- **Intervention evidence is weaker than correlational evidence.** In a couple RCT, a month of expressing gratitude had modest effects, and benefits depended on perceived partner responsiveness at baseline; the authors raised concerns about artificial gratitude when the partner is low in responsiveness (Algoe & Zhaoyang 2016). General gratitude interventions beat activity-matched controls by d = .14 on well-being and did not beat psychologically active comparisons (d = -.03; Davis et al. 2016); a second meta-analysis (38 studies, 282 effect sizes) found benefits for some outcomes but not others and concluded unique benefits may be overemphasized (Dickens 2017). In 615 lower-income help-seeking couples, perceived partner gratitude did not rise on its own during waitlist; relationship programs raised it (d = .33; Barton et al. 2024). A 5-week field experiment found that an implementation-intention technique increased expressed gratitude and daily couple co-presence (Chang et al. 2022).

**Caveats.** Observational links are strongest; experiments small; much work from one network of labs; gratitude measures overlap with satisfaction.

**Implications.**
- *Question design*: "Name something specific they did recently, and what it shows about who they are." This builds in other-praising.
- *Reveal*: show appreciation answers before any "differences" content in a monthly review.
- *Do not* issue daily gratitude quotas or streaks; prompts should feel voluntary and specific.
- *Copy nudge*: "People usually underestimate how much it means to hear it" is supportable from Kumar and Epley (2018) (letters-based; couple-specific evidence is thinner).
- *If-then planning* ("when we sit down on Sunday, I will tell you one thing I appreciated") has support for gratitude expression (Chang et al. 2022) and for goal pursuit generally (Gollwitzer & Sheeran 2006 [B]).

---

### 3.5 Self-expansion and novel shared activities

**Verdict: USEFUL IN PRODUCT (date ideas, guides); novelty tag INTERNAL; NEVER-SCORE "boredom" or "spark".** Tier T1/T2 (lab experiments, one RCT, preregistered diaries). Confidence: MEDIUM.

**Findings.**
- Survey, door-to-door, and three laboratory experiments: couples who did a 7-minute novel and arousing task together (versus a mundane task or no activity) showed larger increases in relationship quality; reported shared exciting activity related to satisfaction, mediated by relationship boredom (Aron et al. 2000).
- Experience sampling of 20 couples (1,265 experiences): activation during an activity related to momentary relationship quality, mediated by positive affect; activation predicted later affect only above the person's typical level (Graham 2008).
- Self-expanding activities with a partner were linked to higher sexual desire, which in turn related to satisfaction, across three studies including an experiment, and not just through positive affect or time together (Muise et al. 2019).
- RCT of 101 couples: 4-week online "exciting activities" program (90 min/week) raised excitement, positive affect and satisfaction versus waitlist; the intervention group held gains at 4 months (Coulter & Malouff 2013; waitlist control, so expectancy not ruled out).
- Moderators: shared activities sustained relationship quality beyond accommodation, but only when partners were dedicated and responsive in the activity (196 individuals, 83 couples; Girme et al. 2014). People with stronger approach goals planned more exciting dates and gained more closeness (Harasymchuk et al. 2021). In two preregistered daily studies, self-expansion potential (belief that the relationship could be expanding) predicted satisfaction and commitment two months later, while behaviors and current perceptions did not (Dobson et al. 2024). Boredom predicted lower satisfaction nine years later (Tsapelas et al. 2009 [B], title level).

**Caveats.** Lab tasks are short and playful; effects shown over days to months; waitlist controls; novelty is not a duty.

**Implications.**
- *Date ideas and guides*: tag by "new + a bit activating + doable together", offer low-cost options, and frame as invitations ("something you have never done together") rather than obligations.
- *Question design*: self-expansion "potential" prompts ("What is something you'd love to learn or try together?") may do real work given Dobson et al. (2024).
- *Reveal*: a shared "wish list" where overlaps and differences are both welcome; no overlap score.
- *Ritual*: monthly "one new thing" fits, but avoid shaming when skipped.

---

### 3.6 Relationship maintenance behaviours

**Verdict: INTERNAL (content taxonomy and coverage balancing); light USEFUL user-facing ("ways to show up"); NEVER-SCORE.** Tier T1 (meta-analysis, systematic review). Confidence: MEDIUM.

**Findings.**
- Meta-analysis of 35 studies (N = 12,273) using the five Relational Maintenance Strategies factors (positivity, openness, assurances, social networks, sharing tasks): positive correlations with satisfaction, commitment, control mutuality, love and liking; relationship duration was negatively related to positivity and assurances. Effects were larger for women and for perceptions of the partner's maintenance than for own enactment (Ogolsky & Bowers 2013).
- A systematic review of 1,149 articles proposes a conceptual model of maintenance (Ogolsky et al. 2017). The strategies taxonomy originates in Stafford and Canary (1991) [B]; a revised measure was later published (Stafford 2011 [B]).

**Caveats.** Mostly cross-sectional self-report; maintenance items overlap conceptually with satisfaction; the strongest effects are for perceived partner maintenance, i.e., perception again; positivity and assurances were lower in longer relationships, so low scores in long relationships are not diagnostic.

**Implications.**
- Use the five factors internally to ensure weekly packs do not over-index on one lane (for example all openness, no shared tasks or social-network prompts).
- Consider "who handles what this month" (shared tasks) and "friends or family we want to see" (social networks), which are in the taxonomy and often missing from question banks.
- Do not show a "maintenance score" or compare partner effort.

---

### 3.7 Shared rituals and shared meaning

**Verdict: USEFUL IN PRODUCT (ritual builder, mementos); NEVER-SCORE adherence as relationship health.** Tier T2 (reviews, small observational). Confidence: MEDIUM-LOW for effect strength; MEDIUM for plausibility.

**Findings.**
- A qualitative review of 32 publications distinguishes routines (observable practices) from rituals (symbolic) and links both to marital satisfaction, while noting inconsistent measures, convenience samples, and unclear direct versus indirect effects (Fiese et al. 2002).
- In 150 Portuguese married couples, greater investment in rituals was associated with better relationship quality and closeness, and partially mediated the link between avoidance and quality for women but not men (Crespo et al. 2008, cross-sectional).
- An inductive typology from 20 couple interviews and 79 questionnaires lists seven types of marriage rituals, including couple-time rituals, idiosyncratic/symbolic rituals (private codes, play, celebration), intimacy expressions and communication rituals (Bruess & Pearson 1997).
- Psychology of ritual: rituals help regulate emotions, goal states and social connection (Hobson et al. 2018).
- Shared reality: the felt sense of sharing inner states about the wider world predicts how people connect; couples high on baseline shared reality act to reaffirm it under threat (nine studies; Rossignac-Milon et al. 2021). "We-talk" correlates with better relationship and personal functioning (30 studies); partners' we-talk is more strongly related than one's own (Karan et al. 2019).

**Caveats.** Correlational; family rituals studied more than couple rituals; "we-talk" is an indicator, not a lever.

**Implications.**
- *Ritual design*: let couples name and shape their own ritual (day, place, a symbolic element). A ritual differs from a routine by meaning; a notification schedule is only a routine.
- *Weekly game*: position as a "ritual you chose" with an opt-out each week.
- *Memento*: a symbolic artifact of a shared moment, created with both partners' participation, not as a prize.
- Avoid pushing pronoun language ("say 'we' more").

---

### 3.8 Positive memories, reminiscing and nostalgia

**Verdict: USEFUL IN PRODUCT (time capsule, year-in-review, monthly memento); NEVER-SCORE.** Tier T2 (experiments, diary). Confidence: MEDIUM.

**Findings.**
- In an experiment with 129 young and older adults, recalling real relationship events increased warmth (and closeness among women) compared with fictional vignettes; personal significance of the memory was the best predictor (Alea & Bluck 2007).
- Romantic nostalgia was associated with commitment, satisfaction and closeness; a writing task or music induction strengthened relational benefits; diary days with more nostalgia had more positive relationship experiences (four studies, N = 638; Evans et al. 2022).
- **Memory bias**: across 20 years, wives' recollections of the past were negatively biased, and the bias predicted subsequent satisfaction trajectories (Karney & Coombs 2000). Sentiment override shows current global feeling coloring perception (Hawkins et al. 2002).

**Caveats.** Mostly short-term experiments; no data on stored-answer replay specifically; reminiscing can backfire when the present is painful (a hypothesis, not found in verified abstracts).

**Implications.**
- The stored original answers are a primary source and avoid recall-bias distortion; this is a real advantage for the time capsule and year-in-review.
- Pick **specific, positive, significant** moments for the monthly memento (Alea & Bluck's personal-significance finding).
- Offer a quiet way to hide or postpone past content in hard periods. Do not auto-resurface old answers.

---

### 3.9 Physical affection and touch

**Verdict: USEFUL IN PRODUCT as an opt-in off-phone prompt; NEVER-SCORE and never track frequency.** Tier T2, plus T1 for general touch interventions. Confidence: MEDIUM for association; LOW for specific protocols.

**Findings.**
- 102 dating couples recorded diaries four times a day for a week: touch was associated with enhanced affect in the partner, mediated by psychological intimacy, and being touched more predicted better well-being six months later (Debrot et al. 2013).
- Across three studies testing preregistered hypotheses, touch related to greater well-being regardless of attachment avoidance (Debrot et al. 2021).
- A theoretical model and review of affectionate touch for relational, psychological and physical well-being notes that most adult evidence is thin or correlational (Jakubiak & Feeney 2017).
- A 4-week warm-touch intervention in 34 married couples (versus behavior monitoring) increased salivary oxytocin and reduced alpha-amylase, with lower systolic blood pressure in husbands (Holt-Lunstad et al. 2008, small N).
- A pre-registered meta-analysis of touch interventions (137 studies, n = 12,966; not couple-specific) found medium effects on pain, depression and anxiety in adults, and no difference between familiar-person and professional touch in adults (Packheiser et al. 2024).
- In 295 college students, weekly amounts of most physical-affection types correlated with relationship satisfaction (Gulledge et al. 2003, cross-sectional).

**Caveats.** Preferences, culture, trauma, health and attachment vary; touch is also an outcome of satisfaction. Popular "20-second hug", "six-second kiss" and oxytocin numbers were not found in anything I verified.

**Implications.**
- Off-phone suggestions as menus ("hold hands while you talk, or sit side by side, or skip"), with clear no-pressure language and no tracking.
- Do not make claims about oxytocin or blood pressure in copy.

---

### 3.10 Commitment and trust

**Verdict: INTERNAL/RESEARCH ONLY as constructs to measure; USEFUL indirectly through appreciation and reliability prompts; NEVER-SCORE and never predict breakup.** Tier T1 (meta-analyses). Confidence: HIGH that the constructs matter; HIGH that scoring them is hazardous.

**Findings.**
- Investment model (Rusbult 1980 [B]; scale validated in Rusbult et al. 1998): across 52 studies (60 samples, 11,582 participants) satisfaction, alternatives and investments each correlated with commitment and together explained nearly two thirds of its variance; commitment predicted breakup (Le & Agnew 2003).
- In 137 studies (37,761 participants), commitment, love, inclusion of other in the self and dependence were among the strongest predictors of non-marital breakup; satisfaction, alternatives and investments were modest; personality had limited predictive value (Le et al. 2010).
- Commitment is not one thing: personal dedication differs from constraint commitment (Stanley & Markman 1992).
- Perceived partner commitment is a top predictor of relationship quality (Joel et al. 2020).
- Trust: Rempel et al. (1985 [B]) and Simpson (2007 [B]) are the standard references (title level only). Idealizing the partner predicted satisfaction (Murray et al. 1996), consistent with the tracking-accuracy-plus-positive-bias findings in section 3.17.

**Caveats.** Commitment scales overlap with satisfaction; breakup prediction is mostly short-term and Western; constraint commitment can keep couples in poor relationships, so higher commitment is not always better.

**Implications.**
- Do not ask users to rate their commitment, rank their partner's, or show a trend. Prompts like "something they did this month that showed they are in this with you" surface perceived commitment through appreciation without turning it into a number.
- No feature should output or imply a breakup-risk estimate.

---

### 3.11 Social support: invisible, matched and responsive

**Verdict: USEFUL IN PRODUCT (support-preference and goal-support prompts); INTERNAL tags; NEVER-SCORE.** Tier T1/T2. Confidence: MEDIUM; this literature has genuine internal disagreement.

**Findings and disagreement.**
- *Invisible support position* (Bolger): in couples' daily diaries, many support acts reported by supporters went unnoticed by recipients, and these invisible transactions promoted adjustment to a major stressor (Bolger et al. 2000). In three experiments (N = 257 women, confederate peer, not romantic partners) invisible support reduced emotional reactivity, visible support was ineffective or worsened reactivity, and support worked when it avoided signaling inefficacy (Bolger & Amarel 2007; review in Zee & Bolger 2019).
- *Responsiveness position* (Gable): in 67 couples, both visible and invisible support helped only when responsive (Maisel & Gable 2009). Support for positive events carries fewer risks (Gable et al. 2012).
- *Matching* (Cutrona): in 59 married couples, emotional support after emotional disclosure predicted perceived sensitivity, and mismatched emotional support predicted lower satisfaction via sensitivity; matching after requests for information was not predictive. Partial support (Cutrona et al. 2007; original optimal-matching chapter UNVERIFIED).
- Received and perceived support correlate only r = .35 (23 studies; Haber et al. 2007).
- Support for self-improvement: nurturing and action-facilitating support helped, criticizing and invalidating hurt, tracked over a year in 47 couples (Overall et al. 2010). The Michelangelo model: affirming a partner's ideal-self goals yields personal and relational benefits (Rusbult et al. 2009). A "thriving through relationships" model distinguishes support for coping with adversity (safe haven) and for pursuing opportunities (secure base) (Feeney & Collins 2015).

**Implications.**
- *Question design*: "When you're stressed, what helps? What doesn't? What's the best thing I did this month?" This makes the invisible visible in a controlled way and respects both camps: ask about style rather than counting acts.
- *Monthly review*: one goal-support prompt ("which of my goals this month could you cheer on?"; Michelangelo, Overall et al. 2010).
- Do not report "support given/received" tallies; do not display discrepancies as scores.

---

### 3.12 Dyadic (communal) coping and stress spillover

**Verdict: USEFUL IN PRODUCT (monthly review first step, guides); NEVER-SCORE.** Tier T1. Confidence: MEDIUM-HIGH for association; MEDIUM for causal use.

**Findings.**
- Meta-analysis of 72 samples (17,856 participants): total dyadic coping correlated r = .45 with relationship satisfaction regardless of gender, age, relationship length, education and nationality; the partner's perception and joint perception predicted more than self-perception; positive forms outperformed negative; collaborative common coping, supportive coping and hostile/ambivalent coping were stronger predictors than stress communication, delegated coping, protective buffering and overprotection (Falconier et al. 2015a).
- A 35-nation study (N = 7,973) found the dyadic coping-satisfaction association varied between nations and by gender within nations, so interventions need cultural adaptation (Hilpert et al. 2016). This partly conflicts with the meta-analytic finding that nationality did not moderate (which relied on North American and Western European samples).
- A 2-year longitudinal study of 90 couples linked dyadic coping to marital quality (Bodenmann et al. 2006). A review of 139 studies integrates models (Falconier & Kuhn 2019); an earlier review covers stress and marital satisfaction (Randall & Bodenmann 2009).
- Spillover: stress outside the relationship made spouses' global satisfaction more reactive to daily relationship experiences, in diaries from 146 newlywed couples and 82 couples tracked over four years (Neff & Karney 2009). Extradyadic daily-hassle stress related to lower satisfaction indirectly via intradyadic stress in 110 Swiss couples (Falconier et al. 2015b; cross-sectional).
- **Turkish evidence**: in 102 married couples in Turkey, emotion-focused supportive dyadic coping and stress communication buffered the effect of COVID-19 stress on dyadic adjustment (Bilican & Tepeli Temiz 2025, cross-sectional). A 14-day diary of 100 couples found between-person buffering by dyadic coping but mixed within-person effects (Tepeli Temiz & Bilican 2024). A pilot RCT of a Couple Learning Program adapted for Turkish premarital couples enrolled only eight couples (Saraç 2026): feasibility only.

**Caveats.** Self-report coping scales; r = .45 is cross-sectional; common-method variance.

**Implications.**
- *Monthly review step 1*: "What outside stress weighed on you this month? What would have helped from me?" asked privately, revealed together, before relationship topics. This tests the stress-communication path with the best evidence base.
- *Guides*: teach three moves: say what you are carrying, ask what they need, do something together about it.
- Because cultural fit varies (Hilpert et al. 2016), validate wording with Turkish users rather than assuming Western norms transfer.

---

### 3.13 Conflict and repair (Gottman research, critiques, the 5:1 ratio, bids)

**Verdict: USEFUL IN PRODUCT for guides (gentle openings, repair offers, equal turns); NEVER-SCORE; never use ratios, "horsemen" labels or divorce-prediction language.** Tier T2 (small observational lab studies) with T1 critiques. Confidence: HIGH that positivity and absence of hostility matter; LOW that thresholds are real.

**What the institute teaches (not scientific evidence).** The Gottman Institute states that stable, happy couples show five or more positive interactions per negative during conflict, that the lab predicted divorce with over 90% accuracy, and that couples who stayed married turned toward bids 86% of the time versus 33% for those who divorced, in a six-year newlywed follow-up (institute web pages, read 2026-10-26). The underlying paper for the 86/33 figure is not named on the page and I could not verify it. I could not locate in the abstracts I verified a peer-reviewed statement of 5:1 as a validated threshold.

**Peer-reviewed findings.**
- 73 couples studied in 1983 and 1987: "nonregulated" couples had more negative and less positive emotion, more stubbornness and withdrawal, and higher risk of dissolution (Gottman & Levenson 1992). A typology of five couple types (three stable, two unstable) across four years (Gottman 1993). Disagreement and anger exchanges were harmful concurrently but predicted improvement over 3 years, whereas defensiveness, stubbornness and withdrawal predicted deterioration (Gottman & Krokoff 1989).
- The first 3 minutes of a conflict discussion predicted divorce over 6 years in 124 newlyweds (Carrère & Gottman 1999). Over 14 years, negative affect during conflict predicted early divorce and lack of positive affect predicted later divorce; the model reported 93% accuracy (Gottman & Levenson 2000). Related prediction work: Gottman et al. 1998 [B].
- **Critique 1, validation**: Heyman and Slep (2001) cite Gottman et al. (1998) as an example of divorce-prediction studies that need cross-validation and show with archival data that accuracy and predictive value fall precipitously when it is done, with base rates mattering. I did not verify whether the specific 93% model was cross-validated. **Critique 2, experimental test**: randomly assigned compliments versus criticism interventions in 94 couples produced no main effect on affect in the next conflict discussion (Gottman & Tabares 2018). **Critique 3, independent sample**: in 85 German couples, hostility and neuroticism discriminated separation/divorce, while communication discriminated satisfied from dissatisfied couples (Rogge et al. 2006), partly supporting hostility as important but narrowing the claim. **Critique 4, direction**: communication and satisfaction predict each other and neither path is robust (Lavner et al. 2016). **Critique 5, durability**: negative communication is hard to change and does not always predict distress (Karney & Bradbury 2020).
- **Context**: direct negative behaviors (blaming, commanding) predicted declining satisfaction when problems were minor but stable satisfaction when problems were severe, while indirect negativity was linked to lower satisfaction regardless (McNulty & Russell 2010). Overall and McNulty (2017) summarize: direct opposition helps when serious problems must be addressed and partners can respond; cooperative/affectionate communication can hurt when serious change is needed but helps for minor or unchangeable issues. Direct strategies felt less successful at first but predicted more change over 12 months (Overall et al. 2009).
- **Repair**: observational coding of newlyweds found that early, affectively focused repairs (humor, affection, self-disclosure, understanding, taking responsibility, "we're okay") were most effective, and repair acceptance related to friendship quality (Gottman et al. 2015). Daily playfulness and enthusiasm related to humor and affection in conflict (49 couples; Driver & Gottman 2004), correlational.
- Demand-withdraw: 74 studies (N = 14,255), overall r = .36 with poorer outcomes (Schrodt et al. 2014).
- A web-delivered 12-hour Gottman program improved relationship adjustment in a propensity-matched, non-randomized design (490 participants vs 242 controls; Zahl-Olsen et al. 2024).
- **Do not conflate** with the separate "critical positivity ratio" (2.9013:1), whose mathematical basis was shown unfounded (Brown et al. 2013); the original author later retreated from the math while defending higher positivity ratios in general (Fredrickson 2013). That controversy concerns Fredrickson and Losada, not Gottman, but it is a reputational risk if you quote any "magic ratio".

**Who disagrees.** Gottman group: positivity/negativity balance and four hostile behaviors as risk markers. McNulty/Overall: effects depend on context (problem severity, partner responsiveness). Karney/Bradbury/Lavner: communication-centered models are weaker than assumed.

**Implications.**
- *Guides*: teach structure, not thresholds: "start with what you appreciate, then name one issue and one need", "take equal turns", "offer a repair (a laugh, a thank-you, 'I see your point')", "pause and come back". These are consistent with the repair and context evidence and are low-risk.
- Distinguish **minor/recurring** from **serious** problems in prompts; do not advise avoidance of serious issues.
- Include a safety path: if there is fear, control or violence, do not frame as a communication-skills problem; point to professional help.
- Never display "positive-to-negative ratio", "you are 3:1", or "turning toward score".

---

### 3.14 Autonomy and self-determination in relationships

**Verdict: USEFUL IN PRODUCT as the main design-ethics principle (choice, opt-in, skip); INTERNAL (skip/decline rates); NEVER-SCORE.** Tier T2 + T1 adjacent meta-analysis. Confidence: MEDIUM.

**Findings.**
- Four studies: trait and relationship autonomy predicted less defensive, more understanding responses to disagreements and higher post-conflict satisfaction; the partner's autonomous reasons also mattered (Knee et al. 2005).
- Three studies: fulfillment of autonomy, competence and relatedness each predicted individual and relationship well-being, with relatedness the strongest unique predictor of relationship outcomes; both partners' need fulfillment had unique effects; autonomous (intrinsic) reasons for being in the relationship mediated post-disagreement quality (Patrick et al. 2007). Review: Knee et al. (2013).
- Concealment thwarts needs (Uysal et al. 2010; section 3.2). Direct partner-change strategies can work over time though they feel less successful at first (Overall et al. 2009).
- Cultural note: Kağıtçıbaşı (2005 [B], title level only) is the standard reference on autonomy and relatedness in cultural context; I did not verify its claims, so check it before using any "autonomous-related self" framing with Turkish users.
- **Adjacent**: across 128 studies, expected tangible rewards, and engagement-, completion- and performance-contingent rewards, undermined free-choice intrinsic motivation (d = -.28 to -.40), whereas positive verbal feedback enhanced it (d = .33; Deci et al. 1999).

**Implications.**
- Every prompt skippable; every shared ritual couple-initiated; no pressure language ("you haven't answered yet" to the partner). Sexual and sensitive packs behind mutual opt-in.
- *Achievements and mementos*: informational and celebratory, non-contingent where possible; no leaderboards or streak-loss warnings. Evidence for this is adjacent to couples and applies by analogy.
- Invitation framing ("would you like to...") over directive ("you should...").

---

### 3.15 Sexual communication and sexual intimacy

**Verdict: USEFUL IN PRODUCT only behind mutual opt-in; NEVER-SCORE sexual "compatibility", frequency or satisfaction.** Tier T1 (meta-analyses) with T2 cross-sectional. Confidence: MEDIUM-HIGH for association; MEDIUM for causality.

**Findings.**
- Meta-analysis of 48 studies: sexual communication was positively associated with sexual desire (r = .16), arousal (.21), orgasm (.23), and overall sexual function (r = .35), with larger effects for women on desire and orgasm and outside the US (Mallory et al. 2019).
- Meta-analysis of 93 studies, 209 effect sizes, 38,499 individuals: sexual communication correlated r = .37 with relationship satisfaction and .43 with sexual satisfaction. Quality of communication (r = .43 and .52) outperformed frequency (.31 and .31) and sexual self-disclosure (.28 and .39). Higher individualism strengthened and higher gender inequality weakened the link to sexual satisfaction (Mallory 2022).
- Meta-analysis of 30 studies (N = 9,239): people disclose moderate-to-high amounts about sexual attitudes, difficulties, history, preferences; correlates included sexual-communication satisfaction, assertiveness and general self-disclosure; people retain some privacy and weigh costs and benefits (Knowles & Hammond 2026).
- In 625 Chinese participants, disclosing sexual likes related to better sexual and relationship outcomes; disclosing dislikes was uniquely associated with worse relationship outcomes, mitigated when partner responsiveness was high (Li & Santtila 2026, cross-sectional). A smaller dyadic study linked sexual self-disclosure to sexual satisfaction (91 couples; Rehman et al. 2011).
- Direction: in two 8-wave studies of 207 marriages, sexual and marital satisfaction were bidirectionally related, and frequency was not directly related to marital satisfaction once sexual satisfaction was considered (McNulty et al. 2016). Sexual frequency related to well-being curvilinearly (N = 30,645): no added association beyond about weekly (Muise et al. 2016). In 87 long-term relationships, evidence for causal direction was limited and intimate communication accounted for part of the concurrent change (Byers 2005). A 64-article review gives a conceptual model of desire maintenance (Mark & Lasslo 2018).

**Caveats.** Cross-sectional dominance; halo with relationship satisfaction; volunteer samples; cultural moderators (Mallory 2022), so Turkish norms around sexual talk may differ in ways the literature does not capture.

**Implications.**
- Hard gating: both partners opt in; either can leave without notification; no forced reveal of "dislikes".
- Prompt order: appreciation and curiosity ("something you'd like more of / want to try / enjoyed recently") before limits; limits always framed as information to be received with thanks. Reveal follow-up: "Thank them for telling you."
- Quality of conversation prompts, not frequency. No counters, no "desire discrepancy" scores, no "sexual compatibility %".
- Marketing: do not state how often couples "should" have sex.

---

### 3.16 Financial stress and couple outcomes

**Verdict: USEFUL IN PRODUCT as a framed topic pack and dyadic-coping theme; INTERNAL topic tag; NEVER-SCORE "financial compatibility".** Tier T2 (large longitudinal surveys, diaries) plus reviews. Confidence: MEDIUM.

**Findings.**
- Family stress model: economic pressure curtailed warm, supportive behavior and increased hostility, which lowered marital quality, most for husbands (76 rural couples; Conger et al. 1990). A decade review supports an interactionist model between socioeconomic status and family processes (Conger et al. 2010).
- Changes in consumer debt predicted changes in newlyweds' marital satisfaction (N = 1,078 couples), partly via less time together and more arguments about money (Dew 2008). In 4,574 couples financial disagreements were the strongest disagreement type predicting divorce; when disagreements were modeled, financial well-being itself was not associated with divorce; conflict tactics and marital satisfaction mediated the link (Dew et al. 2012).
- In diaries of 100 couples (748 conflicts), money was not the most frequent conflict topic but money conflicts were more pervasive, problematic, recurrent and unresolved (Papp et al. 2009).
- A clinical review recommends helping couples understand each other's distress and cope together with financial strain (Falconier & Epstein 2011). Stress from daily hassles spills into the relationship (Falconier et al. 2015b).

**Caveats.** Survey data from specific US cohorts; correlational; processes may differ in lower-income couples (Karney & Bradbury 2020); no Turkey-specific evidence located (inflation, family obligations and gender norms may matter).

**Implications.**
- Position money as "teamwork under stress" (dyadic coping), not "are you compatible?". Prompts about feelings, values, routines and how decisions get made; avoid collecting amounts.
- "How do we make money decisions?" is better than "what do you earn/owe?".
- Copy: "Money disagreements are a common source of conflict" is supportable; "money is the number-one cause of divorce" is not (Dew et al. 2012 compared disagreement types within one dataset).

---

### 3.17 Empathic accuracy and perceived understanding

**Verdict: INTERNAL/limited playful use; NEVER-SCORE (no "how well you know each other" metric).** Tier T1 (meta-analysis) plus T2 experiments. Confidence: HIGH that accuracy is a modest, context-dependent correlate.

**Findings.**
- Meta-analysis of 21 studies (N = 2,739): empathic accuracy correlated r = .13 with satisfaction, stronger for negative emotions (r = .17) than positive (r = .07, non-significant), and in moderate-length relationships (Sened et al. 2017). The dyadic interaction paradigm: Ickes et al. 1990 [B].
- Accuracy can hurt: when a partner's thoughts were relationship-threatening, higher accuracy predicted declines in closeness; the reverse held for nonthreatening thoughts (Simpson et al. 2003). Dating partners who were close and insecure displayed the least accuracy when threatened (Simpson et al. 1995): motivated inaccuracy.
- Tracking accuracy and positive bias are independent: tracking r = .47 (98 studies), positive mean-level bias r = .09 (48 studies) (Fletcher & Kerr 2010). Assumed-similarity bias was stronger than accuracy in 238 couples (Kenny & Acitelli 2001). For wives, specific accuracy, not just global adoration, related to supportive behavior and divorce (Neff & Karney 2005).
- Perspective-taking instructions did not improve accuracy across 25 experiments, including predicting a spouse's preferences; getting information through conversation did (Eyal et al. 2018).
- Feeling understood is only modestly related to being understood (Reis et al. 2017); perceived understanding buffered the harm of conflict in seven studies (Gordon & Chen 2016).

**Implications.**
- If you include "guess their answer" mechanics, make them games for learning ("you discovered something new"), not tests. Never aggregate into a "knowing score".
- Reveal-screen copy that treats a mismatch as a **gap in information** ("ask them more") fits the evidence; copy that treats it as an error or warning does not.
- Offer a private, optional "did you feel understood?" check after real conversations, not after quiz games.

---

### 3.18 Similarity and agreement: does matching predict satisfaction?

**Verdict: INTERNAL (may inform content personalization); NEVER-SCORE and never present "match %" or answer agreement as compatibility.** Tier T1. Confidence: HIGH that actual similarity of self-reported traits adds little; MEDIUM that domain-specific similarity has small effects.

**Findings.**
- 460 effect sizes from 313 studies: actual similarity (r = .47) and perceived similarity (r = .39) both strongly related to attraction, but the effect of actual similarity was not significant in existing relationships, while perceived similarity still predicted attraction there (Montoya et al. 2008). In speed dating, perceived, not actual, similarity predicted romantic liking (Tidwell et al. 2013).
- In three national samples (Australia N = 5,278; UK N = 6,554; Germany N = 11,418), actor effects explained about 6% of relationship-satisfaction variance, partner effects 1-3%, and couple similarity under 0.5% (Dyrenforth et al. 2010).
- *Counter-evidence for small effects*: in 291 newlyweds, couples were substantially similar on attitudes and little on personality; personality-related (especially attachment) similarity, not attitude similarity, related to marital quality (Luo & Klohnen 2005). In 248 couples, similarity on gendered personality and values related to satisfaction more than attitudes and religiosity (Gaunt 2006). Emotion similarity mediated the personality-similarity link to quality (Gonzaga et al. 2007). Self-transcendence values related to higher quality, mostly for one's own quality (van der Wal et al. 2024; this is individual values, not similarity).
- Assortative mating is real but varies: partner correlations ranged from r = .08 (extraversion) to r = .58 (political values) across 22 traits (Horwitz et al. 2023); reviews in Luo (2017). Similarity at selection does not imply similarity predicts later happiness.
- Compatibility is hard to predict: machine learning could not predict pair-specific desire from more than 100 traits and preferences (Joel et al. 2017). A review and meta-analysis of ideal-partner preferences (Eastwick et al. 2014) separates what ideals predict in hypothetical evaluations from what they predict in live interactions and relationships (for example physical attractiveness r about .40 and earning prospects r about .10 predicting evaluations of targets). The online-dating critique argued that matching-algorithm claims lack scientific support (Finkel et al. 2012 [B], title level; I did not re-verify its abstract).

**Who is on each side.** Small-positive-effect: Luo and Klohnen; Gaunt; Gonzaga et al. Near-null: Dyrenforth et al. (largest samples); Montoya et al. (meta-analysis); Tidwell et al. Where they agree: attitude agreement is the weakest predictor, perceived similarity matters more than actual.

**Implications.**
- A reveal where answers match must not say "you're compatible"; one where they differ must not say "you disagree on this". Neutral copy: "Same / different - tell each other why."
- Aron et al. (1997) Studies 2-3 explicitly found matching on attitudes did not generate closeness: use it as an internal rationale.
- Personalization may use similarity as a recommender feature (for example which packs resemble ones a couple liked) but must never surface pair-level "compatibility" outputs.

---

### 3.19 Relationship quality measurement caveats

**Verdict: INTERNAL/RESEARCH ONLY; NEVER-SCORE to users.** Tier T1/T2. Confidence: HIGH.

- Common satisfaction scales differ in precision: the Marital Adjustment Test and Dyadic Adjustment Scale provided relatively poor precision per item compared with the Couples Satisfaction Index (5,315 participants; Funk & Rogge 2007). Relationship quality is better thought of as two dimensions, positive and negative evaluations, and self-report is limited, motivating implicit measures (Fincham & Rogge 2010).
- Satisfaction is high at the start and mean declines are driven by subgroups (Lavner & Bradbury 2010). Current memory of the past is biased (Karney & Coombs 2000), so retrospective monthly ratings are weak data about change.
- External stress inflates reactivity (Neff & Karney 2009), so one bad week can depress a monthly rating.
- Perception is filtered by global sentiment (Hawkins et al. 2002), and ratings by one partner of the other's behavior cannot be treated as the behavior.
- For product analytics, usage and self-reported change are confounded by selection and expectancy. An uncontrolled app study of 405 couples found improvements on 15 of 16 processes in the first month but its authors explicitly note regression to the mean, expectancy, self-selection and demand characteristics as alternatives (Rogge et al. 2026).
- For any outcome claim: use a randomized holdout or waitlist design; pre-register outcomes; use a validated short measure (for example the Couples Satisfaction Index family, Funk & Rogge 2007) only in consented research flows.

---

### 3.20 Adjacent: brief interventions and the evidence for a monthly review format

(Not on the original construct list but directly relevant to the review.)

- **Marriage Checkup**: 215 couples randomized to an assessment-and-feedback checkup (at baseline and one year) or waitlist; intimacy d from .20 to .55 across time points, felt acceptance d about .17-.47 for women, relationship distress d about .11-.39 through 1.5 years (Cordova et al. 2014). Danish private-practice adaptation, 233 couples, two checkups a year apart: after the second, d = .48 (Brief Marital Satisfaction Inventory), .20 (Couples Satisfaction Index), .43 (Responsiveness and Attention Scale), .21 (Intimate Safety Questionnaire); smaller first-checkup effects (Trillingsgaard et al. 2016). A review classifies the Marriage Checkup, OurRelationship and Hold Me Tight as well-established or probably efficacious among less-intensive interventions (Doss et al. 2022). OurRelationship (online, about 8 hours plus four 15-minute calls): d = .69 for satisfaction versus a 2-month waitlist in 300 couples (Doss et al. 2016).
- **Conflict reappraisal**: a 21-minute exercise asking couples to view a conflict as a neutral third party would eliminated the decline in marital quality over a year, versus continued decline in controls, in 120 couples over 2 years (Finkel et al. 2013). Single-lab trial; I located no published independent full replication.
- **Expressive writing about the relationship**: 3 days of writing by one partner in 86 dating couples; those who wrote about the relationship were more likely to still be dating 3 months later and used more emotion words in messages (Slatcher & Pennebaker 2006). Single study, students.
- **Relationship education in general**: experimental d = .30-.36 for relationship quality and .43-.45 for communication (86 reports; Hawkins et al. 2008), versus d = .06 in controlled studies in lower-income samples, while pre/post-only studies showed .35 (Hawkins & Erickson 2015). Lesson: single-group pre/post designs overstate effects.
- **Digital interventions**: 15 RCTs reviewed; a meta-analysis of six found a significant moderate effect but substantial heterogeneity (Kernová et al. 2025).
- **Fresh-start effect and planning**: goals are more likely to be pursued after temporal landmarks such as a new month (Dai et al. 2014, archival); if-then planning improved gratitude expression (Chang et al. 2022).

---

## 4. Monthly review blueprint (last five days of the month), mapped to evidence

| Step | Design | Evidence basis | Confidence |
|---|---|---|---|
| 0. Timing | Last five days of month with an invitation to carry intentions into the new month; let couples postpone. | Fresh-start effect (Dai et al. 2014); autonomy (Knee et al. 2005). Monthly cadence untested; annual/biannual checkups tested (Cordova et al. 2014). | LOW on cadence |
| 1. Private reflection (3-5 items, mostly open text) | (a) Outside stress this month and what would help. (b) One specific thing you appreciated about them, and what it shows about them. (c) One good thing that happened to you that they may not know about. (d) One thing you would like more of next month. (e) Optional: one thing that was hard between you, written as a neutral observer would describe it. | (a) Dyadic coping r = .45, stress spillover (Falconier et al. 2015a; Neff & Karney 2009). (b) Algoe et al. 2010, 2016; appreciation top predictor (Joel et al. 2020). (c) Capitalization (Gable et al. 2004). (d) Michelangelo/goal support (Rusbult et al. 2009). (e) Reappraisal (Finkel et al. 2013). | MEDIUM |
| 2. Partner reflection | Same prompts, completed privately. | Private first limits anchoring on the partner's wording (inference; no direct test). Reciprocal disclosure (Collins & Miller 1994). | MEDIUM-LOW |
| 3. Reveal | Appreciation first; then stress; then wishes; then the hard item. Differences shown as "tell each other more", never as a score. One-tap responses mapped to understood/validated/cared for. | Responsiveness (Laurenceau et al. 2005; Gable et al. 2006); agreement is not compatibility (Dyrenforth et al. 2010). | MEDIUM-HIGH |
| 4. Conversation off-phone | A 20-30 minute, time-boxed, equal-turn structure: each partner spends 5 minutes on "what I carried", 5 on "what I appreciated", then picks one wish together. *(not used in the plan after owner review, 26 Oct 2026)* Open with an affectionate or humorous repair-friendly tone. Touch menu optional. | Early affective repair (Gottman et al. 2015, observational); demand-withdraw harm (Schrodt et al. 2014); touch optional (Debrot et al. 2013). | MEDIUM-LOW |
| 5. Both mark done | A joint commitment to one tiny action (if-then format), then each marks done. No "who finished first" display. | Implementation intentions (Chang et al. 2022; Gollwitzer & Sheeran 2006 [B]). Autonomy: no pressure. | MEDIUM-LOW |
| 6. Memento | A small, symbolic keepsake of one specific positive moment chosen by the couple, built from their own words; not a reward, not a score. | Reminiscing and nostalgia (Alea & Bluck 2007; Evans et al. 2022); informational rather than contingent recognition (Deci et al. 1999, adjacent). | MEDIUM |
| Never | Overall relationship rating displayed or compared; breakup risk; partner comparison; streak shaming; mandatory reveal when one partner declines. | Sections 3.10, 3.13, 3.18, 3.19. | HIGH |

**Safety and scope guardrails** (outside the science base but implied by it): if either partner reports fear, coercion or violence, hide the reveal and surface professional resources; the review is not therapy (Doss et al. 2022 evaluate clinician-supported programs).

---

## 5. Question and reveal design patterns (concrete)

**Question wording patterns that follow from the evidence**
- Emotion and meaning over facts: "What was that like for you?" (Laurenceau et al. 1998).
- Specific + other-praising gratitude: "What did they do, and what does it show about them?" (Algoe et al. 2016).
- Good-news capture: "Something good you have not told them yet." (Gable et al. 2004; Chan et al. 2021).
- Support style: "What helps when you're stressed, and what does not?" (Bolger/Maisel-Gable disagreement implies asking about responsiveness, not frequency).
- Novelty potential: "What would you love to try together?" (Dobson et al. 2024).
- Sexual and sensitive packs: likes and curiosities before limits, mutual opt-in, quality-of-conversation questions (Li & Santtila 2026; Mallory 2022).
- Money: "How do we decide about money?" over amounts (Dew et al. 2012).
- Neutral third-party framing for hard topics: "How might a kind observer describe this?" (Finkel et al. 2013).
- Avoid leading with problems; avoid prompts with an implied right answer; avoid comparisons ("who does more?").

**Reveal-screen patterns**
- Show both answers after both are in; present them side by side, same visual weight.
- Replace "match/mismatch" with "same/different - ask why".
- Follow-up chips: "Ask them one question", "Tell them what you liked", "Say thank you", "Plan something".
- Responses and emoji reactions are lightweight responsiveness signals. Evidence for emoji or text-based reactions as responsiveness is thin (I found none specific to couples); treat as a hypothesis to measure internally (for example whether reactions precede an off-phone conversation).
- Consider a post-reveal prompt that moves the interaction off the phone for depth topics; the intimacy process literature is based on live or diary-recorded interactions, not async answers.


**Bond stages (per topic)**
- The trajectory evidence I verified shows wide variation in how couples change (Lavner & Bradbury 2010; Karney & Bradbury 2020), so a universal stage model is not supported by it. Frame stars/stages as **what you have explored together** (coverage of topics and depth), not as relationship maturity or health. Do not map stage to a quality judgment.

---

## 6. One-page synthesis table

| Construct | Strongest evidence | Strength | Product use | Never-a-score? |
|---|---|---|---|---|
| Perceived partner responsiveness / intimacy process | Laurenceau 1998, 2005 diaries; Maisel & Gable 2009 | MEDIUM-HIGH (assoc.), MEDIUM (causal) | USEFUL: response affordance on every reveal | Yes (no public couple metric) |
| Self-disclosure / 36 questions | Collins & Miller 1994 meta; Aron 1997; Sprecher 2021; Kardas 2022 | MEDIUM-HIGH short-term; LOW for established couples | USEFUL: graded, reciprocal prompts | Yes |
| Capitalization | Gable 2004, 2006; Reis 2010 | MEDIUM-HIGH | USEFUL: good-news lane + enthusiastic follow-ups | Yes |
| Gratitude / appreciation | Algoe 2010, 2016; Joel 2020 top predictor; Algoe & Zhaoyang 2016 RCT; Davis 2016 meta | MEDIUM (obs.) / LOW-MEDIUM (interventions) | USEFUL: specific, other-praising; no quotas | Yes |
| Self-expansion / novelty | Aron 2000; Muise 2019; Coulter & Malouff 2013 RCT | MEDIUM | USEFUL: date ideas, "wish list" | Yes |
| Maintenance behaviours | Ogolsky & Bowers 2013 meta (35 studies) | MEDIUM | INTERNAL taxonomy for content balance | Yes |
| Rituals / shared meaning | Fiese 2002; Crespo 2008; Hobson 2018 | MEDIUM-LOW | USEFUL: couple-chosen ritual, memento | Yes |
| Reminiscing / nostalgia | Alea & Bluck 2007; Evans 2022; Karney & Coombs 2000 | MEDIUM | USEFUL: time capsule, year review from stored answers | Yes |
| Touch / affection | Debrot 2013, 2021; Holt-Lunstad 2008 (n = 34 couples) | MEDIUM (assoc.), LOW (protocols) | USEFUL: opt-in off-phone menu | Yes (no tracking) |
| Commitment / trust | Le & Agnew 2003 (52 studies); Le 2010 (137 studies) | HIGH (constructs), HIGH hazard if scored | INTERNAL/RESEARCH; indirect via appreciation | Yes (never predict breakup) |
| Social support / invisible support | Bolger 2000; Maisel & Gable 2009; Cutrona 2007; Haber 2007 | MEDIUM; contested | USEFUL: support-style prompts; goal support | Yes |
| Dyadic coping / stress | Falconier 2015a (72 samples, r = .45); Hilpert 2016; Neff & Karney 2009 | MEDIUM-HIGH (assoc.) | USEFUL: review step 1; guides | Yes |
| Conflict and repair (Gottman) | Gottman & Levenson 1992, 2000; critiques: Heyman & Slep 2001; Gottman & Tabares 2018; McNulty & Russell 2010 | MEDIUM that positivity/hostility matter; LOW for thresholds | USEFUL: structure guides; NOT ratios/labels | Yes |
| Autonomy / SDT | Knee 2005; Patrick 2007; Deci 1999 (adjacent) | MEDIUM | USEFUL: opt-in/skip; non-contingent recognition | Yes |
| Sexual communication / intimacy | Mallory 2019, 2022 metas; Knowles & Hammond 2026; Li & Santtila 2026 | MEDIUM-HIGH (assoc.) | USEFUL only with mutual opt-in; likes first | Yes (no frequency, no compat) |
| Financial stress | Conger 1990; Dew 2008, 2012; Papp 2009 | MEDIUM | USEFUL as framed topic; dyadic-coping lens | Yes |
| Empathic accuracy / understanding | Sened 2017 (r = .13); Simpson 2003; Eyal 2018 | HIGH that effect is small/contextual | INTERNAL / playful only | Yes (no "knowing score") |
| Similarity / agreement | Dyrenforth 2010; Montoya 2008; Joel 2017 | HIGH that actual similarity adds little | INTERNAL feature only | Yes (no match %) |
| Measurement / quality | Joel 2020; Karney & Bradbury 2020; Funk & Rogge 2007 | HIGH | RESEARCH only, consented | Yes |
| Brief check-in interventions | Cordova 2014; Trillingsgaard 2016; Finkel 2013 | MEDIUM (cadence untested) | Supports review structure | n/a |

---

## 7. Claims to avoid in marketing or in-app copy

1. "These 36 questions make you fall in love" / "scientifically proven to create intimacy". (Aron et al. 1997 tested strangers and closeness, not love or couples' long-term change.)
2. "Couples need a 5:1 ratio of positive to negative interactions" or "magic ratio". (Institute teaching; not a validated threshold in the peer-reviewed set; confusable with a debunked 3:1 ratio.)
3. "Four Horsemen predict divorce" / "we can predict your breakup risk" / ">90% accuracy". (Small-sample prediction studies; accuracy shown to drop on cross-validation in a re-analysis.)
4. "Couples who turn toward bids 86% of the time stay together." (Institute figure; source not verified.)
5. Any "compatibility", "match", "agreement %", "alignment score", or "you're X% alike". (Similarity adds almost nothing to satisfaction; compatibility is hard to predict.)
6. "Know your partner better and be happier." (Empathic accuracy r = .13; can hurt.)
7. "A 20-second hug releases oxytocin and reduces stress" or any blood-pressure/hormone claim. (Small-N lab studies; not for couples at home.)
8. "Gratitude journaling transforms your relationship." (Intervention effects are small; forced gratitude may misfire.)
9. "Date nights guarantee passion." (Benefits depend on novelty, activation and partner dedication.)
10. "A relationship health score", "relationship strength", "bond level" as a quality judgment. (Quality is multi-dimensional; change is largely unpredictable.)
11. "Attachment style" labels or "you are anxious/avoidant". (Already a product principle.)
12. "Money is the number-one cause of divorce." / "sex X times a week is ideal." (Not supported as stated.)
13. "Clinically proven", "therapist-approved", "backed by Harvard/Gottman" without precise, accurate attribution. Do not imply Atcha is therapy or that institute programs were tested in this product.
14. "Couples who use Atcha are N% happier" from uncontrolled pre/post data. (Pre/post overstates; see Hawkins & Erickson 2015; Rogge et al. 2026.)
15. "Streaks keep relationships strong." (No couple evidence; reward literature warns of harm to intrinsic engagement.)

**Safer phrasings.** "Research on couples links X with Y." "Many couples find..." "Try this small experiment." "Differences are a place to get curious." Avoid causal verbs and percentages unless from your own controlled test.

---

## 8. Main uncertainties and evidence gaps

- **Product-specific causality is unknown.** No study tests an asynchronous, simultaneous-reveal, two-phone question format. Mechanisms (responsiveness, disclosure, capitalization) come from live interaction, diaries and lab tasks. The reveal rule (both must answer) is a design inference.
- **Cadence.** Monthly reflection is untested. The best-supported analogs are annual or twice-yearly checkups with professionals and a one-off 21-minute writing exercise.
- **Reaction/emoji evidence** is essentially absent in couples in my verified set.
- **Culture.** Turkish-specific evidence found here: small cross-sectional or pilot studies (Bilican & Tepeli Temiz 2025; Tepeli Temiz & Bilican 2024; Saraç 2026). No Turkey-specific data located for financial stress, sexual communication or ritual. The 35-nation work (Hilpert et al. 2016) shows cultural variation in dyadic coping but I did not check whether Turkey was in its sample.
- **LGBTQ+ and non-married couples.** Only two bibliographic-level references (section 2); abstracts unread.
- **Sample size and effect size gaps.** For Collins & Miller (1994), Aron et al. (1997), Gottman et al. (1998) and several experiments, I could not retrieve numbers from abstracts and give none.
- **Replication.** For capitalization, self-expansion experiments and the Finkel reappraisal trial I found no large independent preregistered replication. For gratitude interventions, meta-analyses show small effects (Davis et al. 2016; Dickens 2017).
- **Unread or title-only items** are tagged [B] in section 9; findings attributed to them are limited to what their titles state.

---

## 9. References (Crossref-verified; tags: [A] abstract read, [B] bibliographic only)

170 references: 152 tagged [A] (abstract read), 18 tagged [B] (bibliographic details confirmed; abstract not retrieved). Sorted alphabetically by first author. Years are print/volume years from Crossref. Letters a/b distinguish two 2015 Falconier papers.

- Alea, N., Bluck, S. (2007). I'll keep you in mind: the intimacy function of autobiographical memory. *Applied Cognitive Psychology*, 21(8), 1091-1111. doi:10.1002/acp.1316 [A]
- Algoe, S. B. (2012). Find, Remind, and Bind: The Functions of Gratitude in Everyday Relationships. *Social and Personality Psychology Compass*, 6(6), 455-469. doi:10.1111/j.1751-9004.2012.00439.x [B]
- Algoe, S. B., Gable, S. L., Maisel, N. C. (2010). It's the little things: Everyday gratitude as a booster shot for romantic relationships. *Personal Relationships*, 17(2), 217-233. doi:10.1111/j.1475-6811.2010.01273.x [A]
- Algoe, S. B., Haidt, J., Gable, S. L. (2008). Beyond reciprocity: Gratitude and relationships in everyday life. *Emotion*, 8(3), 425-429. doi:10.1037/1528-3542.8.3.425 [A]
- Algoe, S. B., Kurtz, L. E., Hilaire, N. M. (2016). Putting the “You” in “Thank You”: Examining Other-Praising Behavior as the Active Relational Ingredient in Expressed Gratitude. *Social Psychological and Personality Science*, 7(7), 658-666. doi:10.1177/1948550616651681 [A]
- Algoe, S. B., Zhaoyang, R. (2016). Positive psychology in context: Effects of expressing gratitude in ongoing relationships depend on perceptions of enactor responsiveness. *The Journal of Positive Psychology*, 11(4), 399-415. doi:10.1080/17439760.2015.1117131 [A]
- Aron, A., Aron, E. N., Smollan, D. (1992). Inclusion of Other in the Self Scale and the structure of interpersonal closeness. *Journal of Personality and Social Psychology*, 63(4), 596-612. doi:10.1037/0022-3514.63.4.596 [B]
- Aron, A., Melinat, E., Aron, E. N., Vallone, R. D., et al. (1997). The Experimental Generation of Interpersonal Closeness: A Procedure and Some Preliminary Findings. *Personality and Social Psychology Bulletin*, 23(4), 363-377. doi:10.1177/0146167297234003 [A]
- Aron, A., Norman, C. C., Aron, E. N., McKenna, C., et al. (2000). Couples' shared participation in novel and arousing activities and experienced relationship quality. *Journal of Personality and Social Psychology*, 78(2), 273-284. doi:10.1037/0022-3514.78.2.273 [A]
- Barton, A. W., Gong, Q., Guttman, S., Doss, B. D. (2024). Trajectories of Perceived Gratitude and Change Following Relationship Interventions: A Randomized Controlled Trial With Lower-Income, Help-Seeking Couples. *Behavior Therapy*, 55(2), 401-411. doi:10.1016/j.beth.2023.07.014 [A]
- Bilican, F. I., Tepeli Temiz, Z. (2025). Dyadic coping strategies of Turkish couples and dyadic adjustment during the COVID-19 pandemic. *Anxiety, Stress, & Coping*, 38(5), 584-598. doi:10.1080/10615806.2025.2489372 [A]
- Bodenmann, G., Pihet, S., Kayser, K. (2006). The relationship between dyadic coping and marital quality: A 2-year longitudinal study. *Journal of Family Psychology*, 20(3), 485-493. doi:10.1037/0893-3200.20.3.485 [A]
- Bolger, N., Amarel, D. (2007). Effects of social support visibility on adjustment to stress: Experimental evidence. *Journal of Personality and Social Psychology*, 92(3), 458-475. doi:10.1037/0022-3514.92.3.458 [A]
- Bolger, N., Zuckerman, A., Kessler, R. C. (2000). Invisible support and adjustment to stress. *Journal of Personality and Social Psychology*, 79(6), 953-961. doi:10.1037/0022-3514.79.6.953 [A]
- Brown, N. J. L., Sokal, A. D., Friedman, H. L. (2013). The complex dynamics of wishful thinking: The critical positivity ratio. *American Psychologist*, 68(9), 801-813. doi:10.1037/a0032850 [A]
- Bruess, C. J., Pearson, J. C. (1997). Interpersonal rituals in marriage and adult friendship. *Communication Monographs*, 64(1), 25-46. doi:10.1080/03637759709376403 [A]
- Byers, E. S. (2005). Relationship satisfaction and sexual satisfaction: A longitudinal study of individuals in long‐term relationships. *The Journal of Sex Research*, 42(2), 113-118. doi:10.1080/00224490509552264 [A]
- Carrère, S., Gottman, J. M. (1999). Predicting Divorce among Newlyweds from the First Three Minutes of a Marital Conflict Discussion. *Family Process*, 38(3), 293-301. doi:10.1111/j.1545-5300.1999.00293.x [A]
- Chan, T., Reese, Z. A., Ybarra, O. (2021). Better to brag: Underestimating the risks of avoiding positive self‐disclosures in close relationships. *Journal of Personality*, 89(5), 1044-1061. doi:10.1111/jopy.12635 [A]
- Chang, Y. P., Way, B. M., Sheeran, P., Kurtz, L. E., et al. (2022). Implementation intentions to express gratitude increase daily time co-present with an intimate partner, and moderate effects of variation in CD38. *Scientific Reports*, 12(1), 11697. doi:10.1038/s41598-022-15650-4 [A]
- Collins, N. L., Miller, L. C. (1994). Self-disclosure and liking: A meta-analytic review. *Psychological Bulletin*, 116(3), 457-475. doi:10.1037/0033-2909.116.3.457 [A]
- Conger, R. D., Conger, K. J., Martin, M. J. (2010). Socioeconomic Status, Family Processes,and Individual Development. *Journal of Marriage and Family*, 72(3), 685-704. doi:10.1111/j.1741-3737.2010.00725.x [A]
- Conger, R. D., Elder, G. H., Lorenz, F. O., Conger, K. J., et al. (1990). Linking Economic Hardship to Marital Quality and Instability. *Journal of Marriage and the Family*, 52(3), 643. doi:10.2307/352931 [A]
- Cordova, J. V., Fleming, C. J. E., Morrill, M. I., Hawrilenko, M., et al. (2014). The Marriage Checkup: A randomized controlled trial of annual relationship health checkups. *Journal of Consulting and Clinical Psychology*, 82(4), 592-604. doi:10.1037/a0037097 [A]
- Coulter, K., Malouff, J. M. (2013). Effects of an intervention designed to enhance romantic relationship excitement: A randomized-control trial. *Couple and Family Psychology: Research and Practice*, 2(1), 34-44. doi:10.1037/a0031719 [A]
- Crespo, C., Davide, I. N., Costa, M. E., Fletcher, G. J. O. (2008). Family rituals in married couples: Links with attachment, relationship quality, and closeness. *Personal Relationships*, 15(2), 191-203. doi:10.1111/j.1475-6811.2008.00193.x [A]
- Cutrona, C. E., Shaffer, P. A., Wesner, K. A., Gardner, K. A. (2007). Optimally matching support and perceived spousal sensitivity. *Journal of Family Psychology*, 21(4), 754-758. doi:10.1037/0893-3200.21.4.754 [A]
- Dai, H., Milkman, K. L., Riis, J. (2014). The Fresh Start Effect: Temporal Landmarks Motivate Aspirational Behavior. *Management Science*, 60(10), 2563-2582. doi:10.1287/mnsc.2014.1901 [A]
- Davis, D. E., Choe, E., Meyers, J., Wade, N., et al. (2016). Thankful for the little things: A meta-analysis of gratitude interventions. *Journal of Counseling Psychology*, 63(1), 20-31. doi:10.1037/cou0000107 [A]
- Debrot, A., Schoebi, D., Perrez, M., Horn, A. B. (2013). Touch as an Interpersonal Emotion Regulation Process in Couples’ Daily Lives: The Mediating Role of Psychological Intimacy. *Personality and Social Psychology Bulletin*, 39(10), 1373-1385. doi:10.1177/0146167213497592 [A]
- Debrot, A., Stellar, J. E., MacDonald, G., Keltner, D., et al. (2021). Is Touch in Romantic Relationships Universally Beneficial for Psychological Well-Being? The Role of Attachment Avoidance. *Personality and Social Psychology Bulletin*, 47(10), 1495-1509. doi:10.1177/0146167220977709 [A]
- Deci, E. L., Koestner, R., Ryan, R. M. (1999). A meta-analytic review of experiments examining the effects of extrinsic rewards on intrinsic motivation. *Psychological Bulletin*, 125(6), 627-668. doi:10.1037/0033-2909.125.6.627 [A]
- Dew, J. (2008). Debt Change and Marital Satisfaction Change in Recently Married Couples*. *Family Relations*, 57(1), 60-71. doi:10.1111/j.1741-3729.2007.00483.x [A]
- Dew, J., Britt, S., Huston, S. (2012). Examining the Relationship Between Financial Issues and Divorce. *Family Relations*, 61(4), 615-628. doi:10.1111/j.1741-3729.2012.00715.x [A]
- Dickens, L. R. (2017). Using Gratitude to Promote Positive Change: A Series of Meta-Analyses Investigating the Effectiveness of Gratitude Interventions. *Basic and Applied Social Psychology*, 39(4), 193-208. doi:10.1080/01973533.2017.1323638 [A]
- Dindia, K., Allen, M. (1992). Sex differences in self-disclosure: A meta-analysis. *Psychological Bulletin*, 112(1), 106-124. doi:10.1037/0033-2909.112.1.106 [A]
- Dobson, K., Veeravalli, A., Gazder, T., Stanton, S. C. E. (2024). Self-expansion perceptions and behaviors uniquely contribute to relationship quality over time. *Journal of Family Psychology*, 38(3), 484-494. doi:10.1037/fam0001188 [A]
- Doss, B. D., Cicila, L. N., Georgia, E. J., Roddy, M. K., et al. (2016). A randomized controlled trial of the web-based OurRelationship program: Effects on relationship and individual functioning. *Journal of Consulting and Clinical Psychology*, 84(4), 285-296. doi:10.1037/ccp0000063 [A]
- Doss, B. D., Roddy, M. K., Wiebe, S. A., Johnson, S. M. (2022). A review of the research during 2010–2019 on evidence‐based treatments for couple relationship distress. *Journal of Marital and Family Therapy*, 48(1), 283-306. doi:10.1111/jmft.12552 [A]
- Driver, J. L., Gottman, J. M. (2004). Daily Marital Interactions and Positive Affect During Marital Conflict Among Newlywed Couples. *Family Process*, 43(3), 301-314. doi:10.1111/j.1545-5300.2004.00024.x [A]
- Dyrenforth, P. S., Kashy, D. A., Donnellan, M. B., Lucas, R. E. (2010). Predicting relationship and life satisfaction from personality in nationally representative samples from three countries: The relative importance of actor, partner, and similarity effects. *Journal of Personality and Social Psychology*, 99(4), 690-702. doi:10.1037/a0020385 [A]
- Eastwick, P. W., Luchies, L. B., Finkel, E. J., Hunt, L. L. (2014). The predictive validity of ideal partner preferences: A review and meta-analysis. *Psychological Bulletin*, 140(3), 623-665. doi:10.1037/a0032432 [A]
- Evans, N. D., Juhl, J., Hepper, E. G., Wildschut, T., et al. (2022). Romantic nostalgia as a resource for healthy relationships. *Journal of Social and Personal Relationships*, 39(7), 2181-2206. doi:10.1177/02654075221075773 [A]
- Eyal, T., Steffel, M., Epley, N. (2018). Perspective mistaking: Accurately understanding the mind of another requires getting perspective, not taking perspective. *Journal of Personality and Social Psychology*, 114(4), 547-571. doi:10.1037/pspa0000115 [A]
- Falconier, M. K., Epstein, N. B. (2011). Couples Experiencing Financial Strain: What We Know and What We Can Do. *Family Relations*, 60(3), 303-317. doi:10.1111/j.1741-3729.2011.00650.x [A]
- Falconier, M. K., Jackson, J. B., Hilpert, P., Bodenmann, G. (2015a). Dyadic coping and relationship satisfaction: A meta-analysis. *Clinical Psychology Review*, 42, 28-46. doi:10.1016/j.cpr.2015.07.002 [A]
- Falconier, M. K., Kuhn, R. (2019). Dyadic Coping in Couples: A Conceptual Integration and a Review of the Empirical Literature. *Frontiers in Psychology*, 10, 571. doi:10.3389/fpsyg.2019.00571 [A]
- Falconier, M. K., Nussbeck, F., Bodenmann, G., Schneider, H., et al. (2015b). Stress From Daily Hassles in Couples: Its Effects on Intradyadic Stress, Relationship Satisfaction, and Physical and Psychological Well‐Being. *Journal of Marital and Family Therapy*, 41(2), 221-235. doi:10.1111/jmft.12073 [A]
- Feeney, B. C., Collins, N. L. (2015). A New Look at Social Support: A Theoretical Perspective on Thriving Through Relationships. *Personality and Social Psychology Review*, 19(2), 113-147. doi:10.1177/1088868314544222 [A]
- Fiese, B. H., Tomcho, T. J., Douglas, M., Josephs, K., et al. (2002). A review of 50 years of research on naturally occurring family routines and rituals: Cause for celebration? *Journal of Family Psychology*, 16(4), 381-390. doi:10.1037/0893-3200.16.4.381 [A]
- Fincham, F. D., Rogge, R. (2010). Understanding Relationship Quality: Theoretical Challenges and New Tools for Assessment. *Journal of Family Theory & Review*, 2(4), 227-242. doi:10.1111/j.1756-2589.2010.00059.x [A]
- Finkel, E. J., Eastwick, P. W., Karney, B. R., Reis, H. T., et al. (2012). Online Dating: A Critical Analysis From the Perspective of Psychological Science. *Psychological Science in the Public Interest*, 13(1), 3-66. doi:10.1177/1529100612436522 [B]
- Finkel, E. J., Slotter, E. B., Luchies, L. B., Walton, G. M., et al. (2013). A Brief Intervention to Promote Conflict Reappraisal Preserves Marital Quality Over Time. *Psychological Science*, 24(8), 1595-1601. doi:10.1177/0956797612474938 [A]
- Fletcher, G. J. O., Kerr, P. S. G. (2010). Through the eyes of love: Reality and illusion in intimate relationships. *Psychological Bulletin*, 136(4), 627-658. doi:10.1037/a0019792 [A]
- Fredrickson, B. L. (2013). Updated thinking on positivity ratios. *American Psychologist*, 68(9), 814-822. doi:10.1037/a0033584 [A]
- Funk, J. L., Rogge, R. D. (2007). Testing the ruler with item response theory: Increasing precision of measurement for relationship satisfaction with the Couples Satisfaction Index. *Journal of Family Psychology*, 21(4), 572-583. doi:10.1037/0893-3200.21.4.572 [A]
- Gable, S. L., Gonzaga, G. C., Strachman, A. (2006). Will you be there for me when things go right? Supportive responses to positive event disclosures. *Journal of Personality and Social Psychology*, 91(5), 904-917. doi:10.1037/0022-3514.91.5.904 [A]
- Gable, S. L., Gosnell, C. L., Maisel, N. C., Strachman, A. (2012). Safely testing the alarm: Close others' responses to personal positive events. *Journal of Personality and Social Psychology*, 103(6), 963-981. doi:10.1037/a0029488 [A]
- Gable, S. L., Reis, H. T. (2010). Good News! Capitalizing on Positive Events in an Interpersonal Context. *Advances in Experimental Social Psychology*, 195-257. doi:10.1016/S0065-2601(10)42004-3 [B]
- Gable, S. L., Reis, H. T., Impett, E. A., Asher, E. R. (2004). What Do You Do When Things Go Right? The Intrapersonal and Interpersonal Benefits of Sharing Positive Events. *Journal of Personality and Social Psychology*, 87(2), 228-245. doi:10.1037/0022-3514.87.2.228 [A]
- Gaunt, R. (2006). Couple Similarity and Marital Satisfaction: Are Similar Spouses Happier? *Journal of Personality*, 74(5), 1401-1420. doi:10.1111/j.1467-6494.2006.00414.x [A]
- Girme, Y. U., Overall, N. C., Faingataa, S. (2014). “Date nights” take two: The maintenance function of shared relationship activities. *Personal Relationships*, 21(1), 125-149. doi:10.1111/pere.12020 [A]
- Gollwitzer, P. M., Sheeran, P. (2006). Implementation Intentions and Goal Achievement: A Meta‐analysis of Effects and Processes. *Advances in Experimental Social Psychology, vol. 38*, 69-119. doi:10.1016/S0065-2601(06)38002-1 [B]
- Gonzaga, G. C., Campos, B., Bradbury, T. (2007). Similarity, convergence, and relationship satisfaction in dating and married couples. *Journal of Personality and Social Psychology*, 93(1), 34-48. doi:10.1037/0022-3514.93.1.34 [A]
- Gordon, A. M., Chen, S. (2016). Do you get where I’m coming from?: Perceived understanding buffers against the negative impact of conflict on relationship satisfaction. *Journal of Personality and Social Psychology*, 110(2), 239-260. doi:10.1037/pspi0000039 [A]
- Gordon, A. M., Impett, E. A., Kogan, A., Oveis, C., et al. (2012). To have and to hold: Gratitude promotes relationship maintenance in intimate bonds. *Journal of Personality and Social Psychology*, 103(2), 257-274. doi:10.1037/a0028723 [A]
- Gottman, J. M. (1993). The roles of conflict engagement, escalation, and avoidance in marital interaction: A longitudinal view of five types of couples. *Journal of Consulting and Clinical Psychology*, 61(1), 6-15. doi:10.1037/0022-006X.61.1.6 [A]
- Gottman, J. M., Coan, J., Carrere, S., Swanson, C. (1998). Predicting Marital Happiness and Stability from Newlywed Interactions. *Journal of Marriage and the Family*, 60(1), 5. doi:10.2307/353438 [B]
- Gottman, J. M., Driver, J., Tabares, A. (2015). Repair During Marital Conflict in Newlyweds: How Couples Move from Attack–Defend to Collaboration. *Journal of Family Psychotherapy*, 26(2), 85-108. doi:10.1080/08975353.2015.1038962 [A]
- Gottman, J. M., Krokoff, L. J. (1989). Marital interaction and satisfaction: A longitudinal view. *Journal of Consulting and Clinical Psychology*, 57(1), 47-52. doi:10.1037/0022-006X.57.1.47 [A]
- Gottman, J. M., Levenson, R. W. (1992). Marital processes predictive of later dissolution: Behavior, physiology, and health. *Journal of Personality and Social Psychology*, 63(2), 221-233. doi:10.1037/0022-3514.63.2.221 [A]
- Gottman, J. M., Levenson, R. W. (2000). The Timing of Divorce: Predicting When a Couple Will Divorce Over a 14‐Year Period. *Journal of Marriage and Family*, 62(3), 737-745. doi:10.1111/j.1741-3737.2000.00737.x [A]
- Gottman, J. M., Levenson, R. W., Swanson, C., Swanson, K., et al. (2003). Observing Gay, Lesbian and Heterosexual Couples' Relationships: Mathematical Modeling of Conflict Interaction. *Journal of Homosexuality*, 45(1), 65-91. doi:10.1300/J082v45n01_04 [B]
- Gottman, J. M., Tabares, A. (2018). The Effects of Briefly Interrupting Marital Conflict. *Journal of Marital and Family Therapy*, 44(1), 61-72. doi:10.1111/jmft.12243 [A]
- Graham, J. M. (2008). Self-expansion and flow in couples' momentary experiences: An experience sampling study. *Journal of Personality and Social Psychology*, 95(3), 679-694. doi:10.1037/0022-3514.95.3.679 [A]
- Gulledge, A. K., Gulledge, M. H., Stahmannn, R. F. (2003). Romantic Physical Affection Types and Relationship Satisfaction. *The American Journal of Family Therapy*, 31(4), 233-242. doi:10.1080/01926180390201936 [A]
- Haber, M. G., Cohen, J. L., Lucas, T., Baltes, B. B. (2007). The relationship between self‐reported received and perceived social support: A meta‐analytic review. *American Journal of Community Psychology*, 39(1-2), 133-144. doi:10.1007/s10464-007-9100-9 [A]
- Harasymchuk, C., Walker, D. L., Muise, A., Impett, E. A. (2021). Planning date nights that promote closeness: The roles of relationship goals and self-expansion. *Journal of Social and Personal Relationships*, 38(5), 1692-1709. doi:10.1177/02654075211000436 [A]
- Hawkins, A. J., Blanchard, V. L., Baldwin, S. A., Fawcett, E. B. (2008). Does marriage and relationship education work? A meta-analytic study. *Journal of Consulting and Clinical Psychology*, 76(5), 723-734. doi:10.1037/a0012584 [A]
- Hawkins, A. J., Erickson, S. E. (2015). Is couple and relationship education effective for lower income participants? A meta-analytic study. *Journal of Family Psychology*, 29(1), 59-68. doi:10.1037/fam0000045 [A]
- Hawkins, M. W., Carrère, S., Gottman, J. M. (2002). Marital Sentiment Override: Does It Influence Couples' Perceptions? *Journal of Marriage and Family*, 64(1), 193-201. doi:10.1111/j.1741-3737.2002.00193.x [A]
- Heyman, R. E., Slep, A. M. S. (2001). The Hazards of Predicting Divorce Without Crossvalidation. *Journal of Marriage and Family*, 63(2), 473-479. doi:10.1111/j.1741-3737.2001.00473.x [A]
- Hilpert, P., Randall, A. K., Sorokowski, P., Atkins, D. C., et al. (2016). The Associations of Dyadic Coping and Relationship Satisfaction Vary between and within Nations: A 35-Nation Study. *Frontiers in Psychology*, 7, . doi:10.3389/fpsyg.2016.01106 [A]
- Hobson, N. M., Schroeder, J., Risen, J. L., Xygalatas, D., et al. (2018). The Psychology of Rituals: An Integrative Review and Process-Based Framework. *Personality and Social Psychology Review*, 22(3), 260-284. doi:10.1177/1088868317734944 [A]
- Holt-Lunstad, J., Birmingham, W. A., Light, K. C. (2008). Influence of a “Warm Touch” Support Enhancement Intervention Among Married Couples on Ambulatory Blood Pressure, Oxytocin, Alpha Amylase, and Cortisol. *Psychosomatic Medicine*, 70(9), 976-985. doi:10.1097/PSY.0b013e318187aef7 [A]
- Horwitz, T. B., Balbona, J. V., Paulich, K. N., Keller, M. C. (2023). Evidence of correlations between human partners based on systematic reviews and meta-analyses of 22 traits and UK Biobank analysis of 133 traits. *Nature Human Behaviour*, 7(9), 1568-1583. doi:10.1038/s41562-023-01672-z [A]
- Ickes, W., Stinson, L., Bissonnette, V., Garcia, S. (1990). Naturalistic social cognition: Empathic accuracy in mixed-sex dyads. *Journal of Personality and Social Psychology*, 59(4), 730-742. doi:10.1037/0022-3514.59.4.730 [B]
- Jakubiak, B. K., Feeney, B. C. (2017). Affectionate Touch to Promote Relational, Psychological, and Physical Well-Being in Adulthood: A Theoretical Model and Review of the Research. *Personality and Social Psychology Review*, 21(3), 228-252. doi:10.1177/1088868316650307 [A]
- Joel, S., Eastwick, P. W., Allison, C. J., Arriaga, X. B., et al. (2020). Machine learning uncovers the most robust self-report predictors of relationship quality across 43 longitudinal couples studies. *Proceedings of the National Academy of Sciences*, 117(32), 19061-19071. doi:10.1073/pnas.1917036117 [A]
- Joel, S., Eastwick, P. W., Finkel, E. J. (2017). Is Romantic Desire Predictable? Machine Learning Applied to Initial Romantic Attraction. *Psychological Science*, 28(10), 1478-1489. doi:10.1177/0956797617714580 [A]
- Kagitcibasi, C. (2005). Autonomy and Relatedness in Cultural Context: Implications for Self and Family. *Journal of Cross-Cultural Psychology*, 36(4), 403-422. doi:10.1177/0022022105275959 [B]
- Karan, A., Rosenthal, R., Robbins, M. L. (2019). Meta-analytic evidence that we-talk predicts relationship and personal functioning in romantic couples. *Journal of Social and Personal Relationships*, 36(9), 2624-2651. doi:10.1177/0265407518795336 [A]
- Kardas, M., Kumar, A., Epley, N. (2022). Overly shallow?: Miscalibrated expectations create a barrier to deeper conversation. *Journal of Personality and Social Psychology*, 122(3), 367-398. doi:10.1037/pspa0000281 [A]
- Karney, B. R., Bradbury, T. N. (2020). Research on Marital Satisfaction and Stability in the 2010s: Challenging Conventional Wisdom. *Journal of Marriage and Family*, 82(1), 100-116. doi:10.1111/jomf.12635 [A]
- Karney, B. R., Coombs, R. H. (2000). Memory Bias in Long-Term Close Relationships: Consistency or Improvement? *Personality and Social Psychology Bulletin*, 26(8), 959-970. doi:10.1177/01461672002610006 [A]
- Kenny, D. A., Acitelli, L. K. (2001). Accuracy and bias in the perception of the partner in a close relationship. *Journal of Personality and Social Psychology*, 80(3), 439-448. doi:10.1037/0022-3514.80.3.439 [A]
- Kernová, L., Halamová, J., Deriglazov, D. (2025). Effectiveness of digital interventions on relationship satisfaction among couples: a systematic review and meta-analysis. *BMC Psychology*, 13(1), 1069. doi:10.1186/s40359-025-03444-y [A]
- Knee, C. R., Hadden, B. W., Porter, B., Rodriguez, L. M. (2013). Self-Determination Theory and Romantic Relationship Processes. *Personality and Social Psychology Review*, 17(4), 307-324. doi:10.1177/1088868313498000 [A]
- Knee, C. R., Lonsbary, C., Canevello, A., Patrick, H. (2005). Self-determination and conflict in romantic relationships. *Journal of Personality and Social Psychology*, 89(6), 997-1009. doi:10.1037/0022-3514.89.6.997 [A]
- Knowles, K. O., Hammond, M. D. (2026). Meta-Analyzing People’s Self-Disclosure of Sexual Information to Romantic Partners. *The Journal of Sex Research*, 63(3), 474-486. doi:10.1080/00224499.2025.2455543 [A]
- Kubacka, K. E., Finkenauer, C., Rusbult, C. E., Keijsers, L. (2011). Maintaining Close Relationships: Gratitude as a Motivator and a Detector of Maintenance Behavior. *Personality and Social Psychology Bulletin*, 37(10), 1362-1375. doi:10.1177/0146167211412196 [A]
- Kumar, A., Epley, N. (2018). Undervaluing Gratitude: Expressers Misunderstand the Consequences of Showing Appreciation. *Psychological Science*, 29(9), 1423-1435. doi:10.1177/0956797618772506 [A]
- Kurdek, L. A. (2005). What Do We Know About Gay and Lesbian Couples? *Current Directions in Psychological Science*, 14(5), 251-254. doi:10.1111/j.0963-7214.2005.00375.x [B]
- Lambert, N. M., Clark, M. S., Durtschi, J., Fincham, F. D., et al. (2010). Benefits of Expressing Gratitude: Expressing Gratitude to a Partner Changes One’s View of the Relationship. *Psychological Science*, 21(4), 574-580. doi:10.1177/0956797610364003 [A]
- Lambert, N. M., Fincham, F. D. (2011). Expressing gratitude to a partner leads to more relationship maintenance behavior. *Emotion*, 11(1), 52-60. doi:10.1037/a0021557 [A]
- Laurenceau, J. P., Barrett, L. F., Pietromonaco, P. R. (1998). Intimacy as an interpersonal process: The importance of self-disclosure, partner disclosure, and perceived partner responsiveness in interpersonal exchanges. *Journal of Personality and Social Psychology*, 74(5), 1238-1251. doi:10.1037/0022-3514.74.5.1238 [A]
- Laurenceau, J. P., Barrett, L. F., Rovine, M. J. (2005). The Interpersonal Process Model of Intimacy in Marriage: A Daily-Diary and Multilevel Modeling Approach. *Journal of Family Psychology*, 19(2), 314-323. doi:10.1037/0893-3200.19.2.314 [A]
- Lavner, J. A., Bradbury, T. N. (2010). Patterns of Change in Marital Satisfaction Over the Newlywed Years. *Journal of Marriage and Family*, 72(5), 1171-1187. doi:10.1111/j.1741-3737.2010.00757.x [A]
- Lavner, J. A., Karney, B. R., Bradbury, T. N. (2016). Does Couples' Communication Predict Marital Satisfaction, or Does Marital Satisfaction Predict Communication? *Journal of Marriage and Family*, 78(3), 680-694. doi:10.1111/jomf.12301 [A]
- Le, B., Agnew, C. R. (2003). Commitment and its theorized determinants: A meta–analysis of the Investment Model. *Personal Relationships*, 10(1), 37-57. doi:10.1111/1475-6811.00035 [A]
- Le, B., Dove, N. L., Agnew, C. R., Korn, M. S., et al. (2010). Predicting nonmarital romantic relationship dissolution: A meta-analytic synthesis. *Personal Relationships*, 17(3), 377-390. doi:10.1111/j.1475-6811.2010.01285.x [A]
- Li, Z., Santtila, P. (2026). Getting What You Want: How Disclosing Sexual Likes and Dislikes is Associated with Sexual and Relational Outcomes and the Role of Perceived Partner Responsiveness. *The Journal of Sex Research*, 63(3), 460-473. doi:10.1080/00224499.2025.2534974 [A]
- Luo, S. (2017). Assortative mating and couple similarity: Patterns, mechanisms, and consequences. *Social and Personality Psychology Compass*, 11(8), e12337. doi:10.1111/spc3.12337 [A]
- Luo, S., Klohnen, E. C. (2005). Assortative Mating and Marital Quality in Newlyweds: A Couple-Centered Approach. *Journal of Personality and Social Psychology*, 88(2), 304-326. doi:10.1037/0022-3514.88.2.304 [A]
- Maisel, N. C., Gable, S. L. (2009). The Paradox of Received Social Support: The Importance of Responsiveness. *Psychological Science*, 20(8), 928-932. doi:10.1111/j.1467-9280.2009.02388.x [A]
- Mallory, A. B. (2022). Dimensions of couples’ sexual communication, relationship satisfaction, and sexual satisfaction: A meta-analysis. *Journal of Family Psychology*, 36(3), 358-371. doi:10.1037/fam0000946 [A]
- Mallory, A. B., Stanton, A. M., Handy, A. B. (2019). Couples’ Sexual Communication and Dimensions of Sexual Function: A Meta-Analysis. *The Journal of Sex Research*, 56(7), 882-898. doi:10.1080/00224499.2019.1568375 [A]
- Mark, K. P., Lasslo, J. A. (2018). Maintaining Sexual Desire in Long-Term Relationships: A Systematic Review and Conceptual Model. *The Journal of Sex Research*, 55(4-5), 563-581. doi:10.1080/00224499.2018.1437592 [A]
- McNulty, J. K., Russell, V. M. (2010). When “negative” behaviors are positive: A contextual analysis of the long-term effects of problem-solving behaviors on changes in relationship satisfaction. *Journal of Personality and Social Psychology*, 98(4), 587-604. doi:10.1037/a0017479 [A]
- McNulty, J. K., Wenner, C. A., Fisher, T. D. (2016). Longitudinal Associations Among Relationship Satisfaction, Sexual Satisfaction, and Frequency of Sex in Early Marriage. *Archives of Sexual Behavior*, 45(1), 85-97. doi:10.1007/s10508-014-0444-6 [A]
- Montoya, R. M., Horton, R. S., Kirchner, J. (2008). Is actual similarity necessary for attraction? A meta-analysis of actual and perceived similarity. *Journal of Social and Personal Relationships*, 25(6), 889-922. doi:10.1177/0265407508096700 [A]
- Muise, A., Harasymchuk, C., Day, L. C., Bacev-Giles, C., et al. (2019). Broadening your horizons: Self-expanding activities promote desire and satisfaction in established romantic relationships. *Journal of Personality and Social Psychology*, 116(2), 237-258. doi:10.1037/pspi0000148 [A]
- Muise, A., Schimmack, U., Impett, E. A. (2016). Sexual Frequency Predicts Greater Well-Being, But More is Not Always Better. *Social Psychological and Personality Science*, 7(4), 295-302. doi:10.1177/1948550615616462 [A]
- Murray, S. L., Holmes, J. G., Griffin, D. W. (1996). The benefits of positive illusions: Idealization and the construction of satisfaction in close relationships. *Journal of Personality and Social Psychology*, 70(1), 79-98. doi:10.1037/0022-3514.70.1.79 [A]
- Neff, L. A., Karney, B. R. (2005). To Know You Is to Love You: The Implications of Global Adoration and Specific Accuracy for Marital Relationships. *Journal of Personality and Social Psychology*, 88(3), 480-497. doi:10.1037/0022-3514.88.3.480 [A]
- Neff, L. A., Karney, B. R. (2009). Stress and reactivity to daily relationship experiences: How stress hinders adaptive processes in marriage. *Journal of Personality and Social Psychology*, 97(3), 435-450. doi:10.1037/a0015663 [A]
- Ogolsky, B. G., Bowers, J. R. (2013). A meta-analytic review of relationship maintenance and its correlates. *Journal of Social and Personal Relationships*, 30(3), 343-367. doi:10.1177/0265407512463338 [A]
- Ogolsky, B. G., Monk, J. K., Rice, T. M., Theisen, J. C., et al. (2017). Relationship Maintenance: A Review of Research on Romantic Relationships. *Journal of Family Theory & Review*, 9(3), 275-306. doi:10.1111/jftr.12205 [A]
- Overall, N. C., Fletcher, G. J. O., Simpson, J. A. (2010). Helping Each Other Grow: Romantic Partner Support, Self-Improvement, and Relationship Quality. *Personality and Social Psychology Bulletin*, 36(11), 1496-1513. doi:10.1177/0146167210383045 [A]
- Overall, N. C., Fletcher, G. J. O., Simpson, J. A., Sibley, C. G. (2009). Regulating partners in intimate relationships: The costs and benefits of different communication strategies. *Journal of Personality and Social Psychology*, 96(3), 620-639. doi:10.1037/a0012961 [A]
- Overall, N. C., McNulty, J. K. (2017). What type of communication during conflict is beneficial for intimate relationships? *Current Opinion in Psychology*, 13, 1-5. doi:10.1016/j.copsyc.2016.03.002 [A]
- Packheiser, J., Hartmann, H., Fredriksen, K., Gazzola, V., et al. (2024). A systematic review and multivariate meta-analysis of the physical and mental health benefits of touch interventions. *Nature Human Behaviour*, 8(6), 1088-1107. doi:10.1038/s41562-024-01841-8 [A]
- Papp, L. M., Cummings, E. M., Goeke‐Morey, M. C. (2009). For Richer, for Poorer: Money as a Topic of Marital Conflict in the Home. *Family Relations*, 58(1), 91-103. doi:10.1111/j.1741-3729.2008.00537.x [A]
- Park, Y., Impett, E. A., MacDonald, G., Lemay, E. P. (2019). Saying “thank you”: Partners’ expressions of gratitude protect relationship satisfaction and commitment from the harmful effects of attachment insecurity. *Journal of Personality and Social Psychology*, 117(4), 773-806. doi:10.1037/pspi0000178 [A]
- Patrick, H., Knee, C. R., Canevello, A., Lonsbary, C. (2007). The role of need fulfillment in relationship functioning and well-being: A self-determination theory perspective. *Journal of Personality and Social Psychology*, 92(3), 434-457. doi:10.1037/0022-3514.92.3.434 [A]
- Randall, A. K., Bodenmann, G. (2009). The role of stress on close relationships and marital satisfaction. *Clinical Psychology Review*, 29(2), 105-115. doi:10.1016/j.cpr.2008.10.004 [A]
- Rehman, U. S., Rellini, A. H., Fallis, E. (2011). The Importance of Sexual Self-Disclosure to Sexual Satisfaction and Functioning in Committed Relationships. *The Journal of Sexual Medicine*, 8(11), 3108-3115. doi:10.1111/j.1743-6109.2011.02439.x [A]
- Reis, H. T. (2007). Steps toward the ripening of relationship science. *Personal Relationships*, 14(1), 1-23. doi:10.1111/j.1475-6811.2006.00139.x [A]
- Reis, H. T., Gable, S. L. (2015). Responsiveness. *Current Opinion in Psychology*, 1, 67-71. doi:10.1016/j.copsyc.2015.01.001 [B]
- Reis, H. T., Lemay, E. P., Finkenauer, C. (2017). Toward understanding understanding: The importance of feeling understood in relationships. *Social and Personality Psychology Compass*, 11(3), e12308. doi:10.1111/spc3.12308 [A]
- Reis, H. T., Smith, S. M., Carmichael, C. L., Caprariello, P. A., et al. (2010). Are you happy for me? How sharing positive events with others provides personal and interpersonal benefits. *Journal of Personality and Social Psychology*, 99(2), 311-329. doi:10.1037/a0018344 [A]
- Rempel, J. K., Holmes, J. G., Zanna, M. P. (1985). Trust in close relationships. *Journal of Personality and Social Psychology*, 49(1), 95-112. doi:10.1037/0022-3514.49.1.95 [B]
- Rogge, R. D., Bradbury, T. N., Hahlweg, K., Engl, J., et al. (2006). Predicting marital distress and dissolution: Refining the two-factor hypothesis. *Journal of Family Psychology*, 20(1), 156-159. doi:10.1037/0893-3200.20.1.156 [A]
- Rogge, R. D., Macri, J. A., Okwudili, K., Crasta, D. (2026). A Blueprint for Connection: Mapping Interconnected Patterns of Relationship Change in Couples Using the Agapé App. *Behavioral Sciences*, 16(7), 1182. doi:10.3390/bs16071182 [A]
- Rossignac-Milon, M., Bolger, N., Zee, K. S., Boothby, E. J., et al. (2021). Merged minds: Generalized shared reality in dyadic relationships. *Journal of Personality and Social Psychology*, 120(4), 882-911. doi:10.1037/pspi0000266 [A]
- Rusbult, C. E. (1980). Commitment and satisfaction in romantic associations: A test of the investment model. *Journal of Experimental Social Psychology*, 16(2), 172-186. doi:10.1016/0022-1031(80)90007-4 [B]
- Rusbult, C. E., Finkel, E. J., Kumashiro, M. (2009). The Michelangelo Phenomenon. *Current Directions in Psychological Science*, 18(6), 305-309. doi:10.1111/j.1467-8721.2009.01657.x [A]
- Rusbult, C. E., Martz, J. M., Agnew, C. R. (1998). The Investment Model Scale: Measuring commitment level, satisfaction level, quality of alternatives, and investment size. *Personal Relationships*, 5(4), 357-387. doi:10.1111/j.1475-6811.1998.tb00177.x [A]
- Saraç, A. (2026). Cultural adaptation and pilot evaluation of the Couple Learning Program (CLP) among young Turkish couples: A mixed-method study. *Acta Psychologica*, 269, 107415. doi:10.1016/j.actpsy.2026.107415 [A]
- Schrodt, P., Witt, P. L., Shimkowski, J. R. (2014). A Meta-Analytical Review of the Demand/Withdraw Pattern of Interaction and its Associations with Individual, Relational, and Communicative Outcomes. *Communication Monographs*, 81(1), 28-58. doi:10.1080/03637751.2013.813632 [A]
- Sened, H., Lavidor, M., Lazarus, G., Bar-Kalifa, E., et al. (2017). Empathic accuracy and relationship satisfaction: A meta-analytic review. *Journal of Family Psychology*, 31(6), 742-752. doi:10.1037/fam0000320 [A]
- Simpson, J. A. (2007). Psychological Foundations of Trust. *Current Directions in Psychological Science*, 16(5), 264-268. doi:10.1111/j.1467-8721.2007.00517.x [B]
- Simpson, J. A., Ickes, W., Blackstone, T. (1995). When the head protects the heart: Empathic accuracy in dating relationships. *Journal of Personality and Social Psychology*, 69(4), 629-641. doi:10.1037/0022-3514.69.4.629 [A]
- Simpson, J. A., Oriña, M. M., Ickes, W. (2003). When Accuracy Hurts, and When It Helps: A Test of the Empathic Accuracy Model in Marital Interactions. *Journal of Personality and Social Psychology*, 85(5), 881-893. doi:10.1037/0022-3514.85.5.881 [A]
- Slatcher, R. B., Pennebaker, J. W. (2006). How Do I Love Thee? Let Me Count the Words: The Social Effects of Expressive Writing. *Psychological Science*, 17(8), 660-664. doi:10.1111/j.1467-9280.2006.01762.x [A]
- Slepian, M. L., Chun, J. S., Mason, M. F. (2017). The experience of secrecy. *Journal of Personality and Social Psychology*, 113(1), 1-33. doi:10.1037/pspa0000085 [A]
- Sprecher, S. (2021). Closeness and other affiliative outcomes generated from the Fast Friends procedure: A comparison with a small-talk task and unstructured self-disclosure and the moderating role of mode of communication. *Journal of Social and Personal Relationships*, 38(5), 1452-1471. doi:10.1177/0265407521996055 [A]
- Sprecher, S., Hendrick, S. S. (2004). Self-Disclosure in Intimate Relationships: Associations with Individual and Relationship Characteristics Over Time. *Journal of Social and Clinical Psychology*, 23(6), 857-877. doi:10.1521/jscp.23.6.857.54803 [A]
- Sprecher, S., Treger, S., Wondra, J. D., Hilaire, N., et al. (2013). Taking turns: Reciprocal self-disclosure promotes liking in initial interactions. *Journal of Experimental Social Psychology*, 49(5), 860-866. doi:10.1016/j.jesp.2013.03.017 [B]
- Stafford, L. (2011). Measuring relationship maintenance behaviors: Critique and development of the revised relationship maintenance behavior scale. *Journal of Social and Personal Relationships*, 28(2), 278-303. doi:10.1177/0265407510378125 [B]
- Stafford, L., Canary, D. J. (1991). Maintenance Strategies and Romantic Relationship Type, Gender and Relational Characteristics. *Journal of Social and Personal Relationships*, 8(2), 217-242. doi:10.1177/0265407591082004 [B]
- Stanley, S. M., Markman, H. J. (1992). Assessing Commitment in Personal Relationships. *Journal of Marriage and the Family*, 54(3), 595. doi:10.2307/353245 [A]
- Tepeli Temiz, Z., Bilican, F. I. (2024). Daily external stress, internal stress, dyadic coping, and relationship functioning of Turkish couples during the COVID‐19: A daily diary study. *Stress and Health*, 40(5), e3455. doi:10.1002/smi.3455 [A]
- Tidwell, N. D., Eastwick, P. W., Finkel, E. J. (2013). Perceived, not actual, similarity predicts initial attraction in a live romantic context: Evidence from the speed‐dating paradigm. *Personal Relationships*, 20(2), 199-215. doi:10.1111/j.1475-6811.2012.01405.x [A]
- Trillingsgaard, T., Fentz, H. N., Hawrilenko, M., Cordova, J. V. (2016). A randomized controlled trial of the Marriage Checkup adapted for private practice. *Journal of Consulting and Clinical Psychology*, 84(12), 1145-1152. doi:10.1037/ccp0000141 [A]
- Tsapelas, I., Aron, A., Orbuch, T. (2009). Marital Boredom Now Predicts Less Satisfaction 9 Years Later. *Psychological Science*, 20(5), 543-545. doi:10.1111/j.1467-9280.2009.02332.x [B]
- Uysal, A., Lee Lin, H., Raymond Knee, C. (2010). The Role of Need Satisfaction in Self-Concealment and Well-Being. *Personality and Social Psychology Bulletin*, 36(2), 187-199. doi:10.1177/0146167209354518 [A]
- van der Wal, R. C., Litzellachner, L. F., Karremans, J. C., Buiter, N., et al. (2024). Values in Romantic Relationships. *Personality and Social Psychology Bulletin*, 50(7), 1066-1079. doi:10.1177/01461672231156975 [A]
- Zahl‐Olsen, R., Thuen, F., Bertelsen, T. B. (2024). The effectiveness of the in‐person and online Gottman Seven Principles Couple Enhancement Program: A propensity score matching design. *Journal of Marital and Family Therapy*, 50(4), 882-898. doi:10.1111/jmft.12726 [A]
- Zee, K. S., Bolger, N. (2019). Visible and Invisible Social Support: How, Why, and When. *Current Directions in Psychological Science*, 28(3), 314-320. doi:10.1177/0963721419835214 [A]


### Not leaned on / UNVERIFIED (could not open a stable page for these)

- Reis, H. T., & Shaver, P. (1988). Intimacy as an interpersonal process. In S. Duck (Ed.), *Handbook of Personal Relationships*. Cited in section 3.1 only as the origin of the interpersonal process model; original chapter not opened. The model's content is taken from Laurenceau et al. (1998), which I verified.
- Cutrona, C. E., & Russell, D. W. (1990). Type of social support and specific stress: Toward a theory of optimal matching. In B. Sarason, I. Sarason & G. Pierce (Eds.), *Social Support: An Interactive View*. Cited in section 3.11 only as the origin of the optimal-matching idea; chapter not opened. Tested via Cutrona et al. (2007), which I verified.
- Altman & Taylor (1973) social penetration theory; Aron & Aron (1986) self-expansion book; Ickes (1997) empathic accuracy book; Gottman & Silver and other trade books. Not opened and not cited as evidence.

### Gottman Institute web pages (what the institute teaches; not peer-reviewed evidence)

- "The Magic Relationship Ratio, According to Science", gottman.com/blog/the-magic-relationship-ratio-according-science/ (read 2026-10-26): states 5 positive to 1 negative during conflict and over 90% divorce-prediction accuracy.
- "Turn Towards Instead of Away", gottman.com/blog/turn-toward-instead-of-away/ (read 2026-10-26): states 86% vs 33% turning toward at a six-year follow-up of newlyweds; the underlying publication is not named on the page.
