# 04 — Turkish Gen Z couples and digital life: research notes for Atcha

Compiled 26 Oct 2026. Analyst notes, not a product spec. Source keys in [brackets] resolve in section 7.

## 0. Method, labels, limits

**Labels.** `[TR]` = Turkish evidence. `[INT→TR]` = international evidence, extrapolation to Turkey. `[INF]` = my inference. `UNVERIFIED` = not confirmed on a page I opened.
**Tiers.** T1 peer-reviewed/meta-analysis. T2 books/major reviews. T3 large reputable surveys, official statistics, institutional reports (secondary press coverage is flagged). T4 app-store reviews, forum/press vocabulary (language and pain points only, never proof).
**Strength.** HIGH / MEDIUM / LOW refers to how far the evidence supports the stated finding for *Turkish young couples*, not for the world in general.

**Tooling caveat.** The WebSearch/WebFetch tools failed (model error) for the whole session. I used curl-based retrieval of public pages and open APIs (Crossref, OpenAlex DOI lookups, iTunes review feeds, a reader proxy for JS-rendered TÜİK pages). I did not bypass bot walls: Ekşi Sözlük and Reddit were blocked, so **no Ekşi/Reddit text is included**; Tier-4 language comes from Turkish-storefront App Store reviews and Turkish press/slang dictionaries. Search engines rate-limited me, so discovery was narrower than intended. Not found at all: GWI, Ipsos, Kantar Turkey Gen Z relationship data; SODEV and Ministry of Youth and Sports youth surveys; any Turkish study of "talking stage"; any peer-reviewed study of consumer couple-app motivations/barriers.

## 1. Bottom line (decision-relevant)

1. **WhatsApp and Instagram are the couple's real infrastructure.** WhatsApp 88.6%, YouTube 72.9%, Instagram 68.1% of individuals (TÜİK 2025); Instagram reaches ~92% of Turkish adults by Meta's ad tools [TUIK-HBT25][DR26]. Atcha does not replace chat; it should be the *one place that is not a chat* and should export cleanly to WhatsApp/Stories. Strength HIGH (platforms), LOW (couple-level behaviour).
2. **Response-time expectations are real and being violated hurts.** Longer-than-expected replies produce hurt, loneliness and anger in emerging-adult couples, and people expect *faster* replies during conflict [HuangYao23][INT→TR]. [INF] Atcha's reveal-when-both-answered mechanic is structurally good because it removes "seen" signals; it should never add them.
3. **Partner phubbing is a robust small-to-moderate negative correlate of satisfaction** (meta-analytic rz = −0.22; 52 studies) and the Turkish unmarried-young-adult studies agree [Ni25][Sevinc26][Odaci26]. Perception of being phubbed matters more than the partner's actual behaviour [Carnelley23]. Atcha must not become a phubbing source (notification etiquette).
4. **Monitoring is the dominant form of digital abuse and is normalised.** Control/monitoring is the largest cyber-dating-abuse dimension (63% vs 24% direct aggression in a 16-study meta-analysis; Ankara sample agrees) [MartinezSoto23][Ozturk23]. Turkish users of couple apps explicitly ask for partner "aktiflik/çevrimiçi" status and also report fights because of it [Tier 4]. Default: **no presence, no last-seen, no location, no activity analytics visible to the partner.**
5. **Turkish couple demand is concentrated in widgets, status/location utilities and games, not Q&A apps.** TR-storefront rating counts: Widgetable 20,331, Love8 1,374 vs Paired 133, Between 280, SumOne 161 (none of the three has a Turkish UI) [Tier 4 proxy, section 3]. Turkish language and Turkish pricing are table stakes.
6. **Marriage is late and conditional, so the "sevgili" phase is long.** First-marriage age 28.5 (men) / 26.0 (women); 96.8% of men and 88.9% of women aged 15–24 never married; youth give "too early", career, uncertainty and money as reasons [TUIK-EB25][TUIK-Genc25][KONDA25]. The app should serve multi-year dating, not just newlyweds.
7. **Youth mood is anxious and hope has fallen** (life satisfaction 70.8% → 53.6% 2017–2025; "hopeful about the future" 66.6% → 44.5%; NEET 23.3%) [Habitat26][TUIK-Genc25]. Tone: warm, light, never relentlessly upbeat or achievement-oriented.
8. **Therapy vocabulary is mainstream, but labelling partners is the harm vector.** Love languages lack strong empirical support for their three core assumptions but resonate because they name needs [Impett24]; "concept creep", misleading TikTok mental-health content (52% of top ADHD videos) and philosophical analyses of "weaponised therapy-speak" all warn against diagnosing a partner [Haslam16][Yeung22][Isern25]. Use needs/boundaries language *about oneself*; never assign attachment styles, "narsist", "gaslighting" or scores to the partner.
9. **AI-written content: label penalty, not quality penalty.** AI replies made people feel *more* heard, but they felt less heard once they learned it was AI; suspected AI use lowers evaluation of the sender [Yin24][Hohenstein23]. Turkish 16–24s are heavy gen-AI users (64.9% in 2026) so they will not be shocked by AI, but intimate text that *speaks as the partner* is where authenticity breaks [TUIK-AI26].
10. **Couple apps decay fast.** Generic mental-health apps show median 30-day retention of 3.3% and mHealth dropout pooled at 43% [Baumel19][Meyer20][INT→TR extrapolation]. Habit formation takes 18–254 days and one missed day does not break it [Lally09], which argues for forgiving streaks. Turkish reviews: content running out (300 days without new questions), unreliable notifications, price per user, data loss on break-up [Tier 4].
11. **Students are the cost-squeezed core.** Private dorm places run ₺240k–624k/year in Ankara, ₺288k+ in Istanbul; 1+1 rent averages ₺22k/month; youth unemployment 15.3% [OdaTV26][TUIK-Genc25]. Many couples are likely long-distance within Turkey because 448,826 young people moved for education in 2024 [INF]. Free tier must be genuinely useful; price in ₺ per couple.
12. **Main uncertainty:** almost all relationship-technology causal-style evidence is cross-sectional, Western undergraduate or small Turkish convenience samples (often 80%+ women). Treat effect sizes as direction-of-travel.

## 2. Topic notes

### T1. Platform ecology and accessibility norms

**Findings**
- Internet use 90.9% of 16–74 (88.8% in 2024); most-used social/messaging apps WhatsApp 88.6%, YouTube 72.9%, Instagram 68.1%; men WhatsApp 91.3% vs women 85.9% [TUIK-HBT25] [TR, T3 primary].
- DataReportal (Kepios, Oct–end 2025): 77.5M internet users (88.3%); Instagram ad reach 62.3M = 92.1% of adults 18+ (this figure also equals the "social media user identities" total, i.e. Instagram is the base platform); YouTube 57.9M; TikTok 44.9M = 68.6% of adults 18+ (+14.8% year on year); Facebook 34.7M; Snapchat 16.2M (18.8% of adults); Messenger 12.8M. Caveat from the source: ad reach is not monthly active users; WhatsApp is not measured by ad tools [DR26] [TR, T3].
- Yeşilay 2026 (n = 1,195, aged 12+, 67% women, mean age 32; NGO advocacy report seen through press): WhatsApp 83%, Instagram 67%, YouTube 67%; most-used platform by age: Instagram 18–34, TikTok 16–24, X 20–39; 15.7% report difficulty controlling use, 22% functional loss, ~70% use social media to feel good or escape problems [Yesilay26] [TR, T3 secondary, sample likely non-probability].
- TÜİK: 15–24 population 12.7M (14.8%) [TUIK-Genc25].
- Tier 4: one Between review recommends it "if you don't want to use WhatsApp, only talk with your sevgili" [Tier 4, snippet 4]; a WhatsApp review asks for per-contact blue ticks "like Insta" [snippet 7].

**Strength.** HIGH for prevalence; LOW for how couples divide labour across WhatsApp, Instagram DMs, Snap and TikTok (no Turkish couple-level study found).

**Implications**
- Share-outs (a result card, a "bej bayrak" joke) should target WhatsApp first, Instagram Story second; both opt-in, never auto-posted. [INF]
- Do not build a general chat that competes with WhatsApp; the contextual chat should stay attached to a question/result.
- Snapchat is niche (≈19% of adults); skip Snap-Map-style features entirely (see T4).

### T2. Response latency, read receipts, constant availability, texting vs calling vs voice

**Findings**
- IM carries an expectation that messages are noticed within minutes; a model can predict attention within ~6 min (24 users, 2 weeks) [Pielot14] [INT, older].
- Dialectical-theory work on close ties: mobile availability produces dependence/over-dependence/entrapment tensions (friendships, not romance; direction of effect not confirmed in the abstract I retrieved) [HallBaym12] [INT→TR, UNVERIFIED direction].
- Romantic couples: expectation that partners are always available may decrease relationship quality; having rules on relational issues, monitoring partner usage and repetitive contact predicted satisfaction [MillerOtt12] [INT→TR, US].
- Chronemic violation: when a partner replies later than expected, emerging adults report disillusion, loneliness, frustration, hurt, anger; in a text conflict they expect *faster* replies than usual; attachment anxiety/avoidance and commitment moderate intensity [HuangYao23] [INT→TR, hypothetical-scenario survey].
- Arousal: sending a message that creates social expectancy raises skin conductance when using/withdrawing the phone (n = 86) [Sanchez23].
- Channel: in long-distance couples (n = 647 emerging adults, 36.5% LDR) frequent and responsive *texting* predicted satisfaction; in geographically close couples voice-call frequency did; video calls were not significant in either [Holtzman21]. In another LDR sample Skype was the strongest predictor, text most frequent [Hampton18]. [INT→TR]
- Younger adults prefer texting and report more call anxiety, driven by the *controllability* (preparedness, editability) of text [Jin25] [INT, Korea].
- Voice notes: only qualitative work (voice messages are framed as "special" or apologised for) [Sampietro23] [INT, Germany/Spain]. No effect evidence; no Turkish study found.
- Tier 4 Turkish: users want per-contact read receipts [snippet 7]; Love8 users beg for the partner's "çevrimiçi/aktiflik" indicator back, and one says the app caused constant fights [snippets 5–6]; Snapchat users resent screenshot notifications [snippet 8].

**Strength.** MEDIUM that latency violations and availability expectations hurt (consistent, self-report, Western); LOW for any numeric norm; zero Turkish quantitative norm data.

**Implications**
- No read receipts, typing indicators, "last seen", answer-latency display, or "your partner is waiting" copy. Frame deadlines in days ("bugün içinde") not minutes.
- Asynchronous, editable answering suits a text-preferring generation [Jin25]; offer optional voice answers only as an experiment (UNVERIFIED demand).
- A question topic "mesaja ne kadar sürede dönmek normal?" is evidence-backed because mismatched latency norms cause conflict [HuangYao23].

### T3. Phubbing, technoference, phone boundaries, "phones down" rituals

**Findings**
- Meta-analysis (52 studies, 58 samples, N = 19,698): partner phubbing vs relationship satisfaction rz = −0.219 (k = 30, N = 9,040, 95% CI −0.26 to −0.175); intimacy −0.267; responsiveness −0.292; jealousy +0.289; conflict +0.573 (very wide CI); life satisfaction not significant. Strongest antecedent: media addiction (0.492); attachment anxiety/avoidance, depression, loneliness also correlate; self-esteem does not. Heterogeneity is high (I² ≈ 70–98%) and designs mostly cross-sectional [Ni25] [INT, T1].
- Daily diary couples: *perceived* phubbing predicted lower same-day relationship quality (not 2 months later); partners' *enacted* phubbing was unrelated [Carnelley23] [INT].
- Mediators: exclusion, lower perceived responsiveness, lower intimacy; conflict and jealousy were not primary once those were controlled [Beukeboom21]. Experiment: phubbing lowers belongingness and perceived communication quality [Chotpitayasunondh18].
- Technoference: more interruptions → more conflict over technology → lower satisfaction (143 women) [McDaniel16]. Mere presence of a phone reduced closeness/conversation quality, most when topics were personally meaningful [Przybylski13].
- US prevalence: 51% of partnered adults say their partner is at least sometimes distracted by the phone during a conversation (52% of 18–29); 40% are bothered by phone time (women 16% "often" vs men 8%) [Pew20] [INT→TR].
- **Turkey:** unmarried, non-cohabiting adults (n = 396, mean age 23.2, 84% women): perceived partner phubbing related to lower satisfaction, partly through lower accessibility/responsiveness/engagement behaviours [Sevinc26]. Turkish adaptation (n = 350): women perceive more partner phubbing; phubbing negatively related to self-control and satisfaction [Odaci26] [TR, T1 but small convenience samples].
- Notification alerts raised self-reported inattention/hyperactivity in a week-long within-subject manipulation (n = 221), and batching notifications improved well-being (title-level claim) [Kushlev16][Fitz19] [INT].
- Phones-down rituals: **no controlled study of couple "phone-stacking/phone-free hour" found**; rule-setting is the nearest evidence [MillerOtt12].

**Strength.** HIGH for the association; LOW for causality and for ritual efficacy; MEDIUM-HIGH for Turkish consistency (but tiny, female-heavy samples).

**Implications**
- Notification budget: see section 4c. Offer an optional "birlikte yanıtlayalım" mode (both answer side by side, phones in hand deliberately) so Atcha is a *shared-phone* activity, not a *phone-vs-partner* competitor. [INF]
- Question topics: "telefon kuralları", "yemekte telefon", "gece son bakış"; wording starts from the asker's own experience ("beni en çok ne zaman yalnız hissettiriyor") not accusation.

### T4. Visibility, soft-launching, social-media jealousy, partner monitoring, location sharing

**Findings**
- Facebook exposure: heavier use predicts Facebook-related jealousy beyond personality and relationship factors; authors propose a feedback loop in which ambiguous information drives more checking (n = 308) [Muise09]. Under jealousy women monitor more; anxious attachment explains it (two studies, daily diary) [Muise14] [INT, T1, older].
- Surveillance predictors: attachment (preoccupied and fearful highest) rather than uncertainty (n = 328) [FoxWarber13]; relationship and Internet-use variables (n = 259) [Hertlein20]; jealousy mediates attachment → surveillance and dyadic trust moderates surveillance → satisfaction (n = 321) [Aloia23]. A Belgian study links partner phubbing to electronic partner surveillance (title only retrieved) [Schokk22].
- Visibility: couples show similar profile portrayals; displaying partnered status/partner photo linked to satisfaction; *disagreement* over the relationship status was linked to lower satisfaction for women (58 couples) [Papp12]. Avoidant people want low visibility, anxious people high; on days of insecurity people make the relationship visible [Emery14]. "Facebook official" was associated with more love and jealousy (n = 292) [Orosz15]. Soft launching: only a low-tier qualitative paper (privacy and gradual disclosure, but confusion/insecurity when not communicated) [Fathansyah25] [LOW].
- Location sharing among couples (n = 434): perceived intrusion lowered satisfaction; acceptance of monitoring reduced perceived intrusion; "mate-guarding" was positively related to satisfaction, i.e. surveillance can be *experienced as love* [Lin25]. Among 400 US Black/Latina women 56% said partners should *not* have access to each other's social media, 24% should, 20% negotiated; trust was the reason for both granting and refusing access [Ramirez24] [INT→TR]. US: 34% of partnered adults looked through their partner's phone without knowledge while 70% say that is rarely/never acceptable; 70% of under-30 social-media users checked on an ex [Pew20].
- **Turkey:** a validated Turkish scale (RİSMKÖ) has three factors: restrictive-controlling, skeptical-observant, respect-and-trust [RISMKO21]. In 254 Instagram-using adults aged 18–34, singles showed *both* more trust/respect and more suspicion/observation than married people, men were more restrictive/controlling, women more trusting, and daily Instagram time was unrelated to social-media jealousy [Demir26] [TR, T1, small]. Clinician commentary: "sosyal sadakatsizlik" starts with "bir fotoğraf beğendim / sadece takip isteği"; advice is explicit negotiated boundaries ("benim için bu önemli, senin için şu önemli mi"), not mind-reading [Hamurcu26] [T4].
- Snapchat has 16.2M Turkish users, Snap Map location complaints appear in Turkish reviews [DR26][snippet-level Tier 4].

**Strength.** HIGH that ambiguity + exposure ↔ jealousy ↔ monitoring (many studies, mostly US undergraduates, cross-sectional); MEDIUM for Turkey; LOW for soft-launch and visibility effects.

**Implications**
- Because monitoring can be read as care [Lin25], *do not offer it as a feature*; the safe default is privacy by design (section 4c).
- A visibility mismatch is a great question topic ("ilişkimizi paylaşmak sana ne ifade ediyor?") because disagreement itself is the harm [Papp12]; reveal-after-both-answer is a natural fit.
- Boundary talk should be phrased as two-sided lists ("benim için önemli / senin için önemli") [Hamurcu26][Ramirez24].

### T5. IPV, digital coercion, indicators

**Findings**
- Meta-analysis of 16 studies (N = 14,235): cyber-dating-abuse victimisation 47%; control dimension 63%; direct psychological aggression 24%; almost no gender difference [MartinezSoto23] [INT, T1]. Another meta-analysis (16 studies, N = 12,760) links CDA to individual and intimate-relationship factors, peers for perpetration [Caridade20]. Scoping review (22 studies, Anglophone) maps technology-facilitated abuse onto the Duluth power-and-control wheel [Rogers22].
- NGO-expert interviews (n = 10; part of the YSL Beauty "Abuse Is Not Love" corporate programme, so partly industry-framed) report that 16–24-year-olds often do not recognise technology-facilitated IPV, surveillance is normalised and there is a language gap in naming abuse [Patel26] [T2/T3-ish, LOW-MEDIUM].
- **Turkey:** Turkish Cyber Dating Abuse scale has two dimensions, direct aggression and monitoring/control (n = 919, 18–30) [Bakir19]. In 476 Ankara youth aged 18–29 monitoring/control scores exceeded direct aggression; perpetration related to gender-role perception and internet addiction [Ozturk23]. TÜİK 2024 violence survey (as reported in the 2025 youth bulletin): women 15–24 had the highest past-12-month exposure, with psychological violence 15.2%, **digital violence 7.3%**, persistent stalking 5.8%, physical 3.8% [TUIK-Genc25] [T3 via press].

**Strength.** HIGH (control dominates); MEDIUM for Turkish prevalence (convenience samples; press-reported official data).

**Implications**
- The product must contain no feature that rewards demanding access (no "show me your answer now", no proof requests, no activity feed on the partner).
- Lock-screen notifications should hide content by default; offer app lock *(not used in the plan after owner review, 26 Oct 2026)*. 34% of partnered US adults have looked through a partner's phone [Pew20], and Love8 reviews show partner phone-status monitoring is an accepted use case in Turkey [Tier 4].
- A light "sevgi mi kontrol mü?" educational card in Keşfet is evidence-aligned [Patel26]; avoid labelling the user's partner. Hotline details: UNVERIFIED, add only after checking current official numbers.

### T6. Situationships, talking stage, dating-app fatigue, commitment, marriage delay

**Findings**
- Australian 19–25-year-olds (n = 14): definitional confusion, imbalanced investment, technology fostering commitment avoidance, a generational shift toward independence, and distress that is invalidated because "it's not a real relationship"; progression needs emotional availability, communication and mutual commitment [Anderson26] [INT→TR, small qualitative].
- Dating-app fatigue (27 interviews): parallel dating, acceleration, non-commitment; a negative self-fulfilling prophecy; users migrate to Instagram for deceleration and ambiguity [Degen25]. Breadcrumbing (nine focus-group participants) [Khattar23] [LOW].
- A Turkish meta-synthesis found "few studies on these practices in Turkey" [Yayla22]. I found **no Turkish peer-reviewed work on talking stage/situationship**. Turkish mainstream press now explains the English terms (situationship, ghosting, breadcrumbing, love bombing, talking stage, benching, slow burn) as youth vocabulary [Cumhuriyet26] [T4].
- Turkish Tier 4 on dating apps: paywall anger, fake profiles, "mental sağlık kaybı", "gerçek hayattan bulacağım" [snippets 9–10].
- Marriage: 552,237 marriages in 2025 (569,983 in 2024), crude rate 6.43‰; 193,793 divorces; mean first-marriage age 28.5 (men) / 26.0 (women) [TUIK-EB25]. Among 15–24s 96.8% of men and 88.9% of women are never-married [TUIK-Genc25]. KONDA (face-to-face, May 2025): nearly half of youth have marriage in their life plans, one third already married; among those not planning marriage about a quarter cite money, almost half "too early"; actual marriage ages exceed "ideal" ages [KONDA25]. A press version of the same barometer lists too early 42%, career 34%, world/country uncertainty 31%, money 26%, no suitable partner 21%, family permission 3% (base unclear; UNVERIFIED against KONDA original) [KONDA25-press].
- Marriage expectations (n = 1,054 Gen Y/Z): intimacy is the top expectation; expectations are idealistic; self-reported attachment is mostly secure [Turk24]. University students (n = 679, Bitlis): men attach more negative meaning to marriage, women report more marriage anxiety; rigid family attitudes to divorce and social pressure raise anxiety [Gunes26] [TR].

**Strength.** HIGH on demographics; MEDIUM on international qualitative; LOW on Turkish talking-stage dynamics.

**Implications**
- Users may be "not officially together". Never ask "kaç yıllık evlisiniz?"; keep onboarding status-neutral ("ilişkinizi nasıl tanımlıyorsunuz?" optional).
- Evidence-backed topics: "bize ne diyoruz / DTR", exclusivity expectations, "neye hazırım".
- Do not teach users to label the partner "situationship/breadcrumbing/love bomber".

### T7. Watching, gaming, listening together; digital date nights; long-distance

**Findings**
- Shared relationship activities sustain relationships beyond threat-based maintenance, *but only when partners are dedicated and responsive* (196 individuals + 83 couples, 3-month follow-up) [Girme14] [INT, T1].
- Gaming: MMORPG couples (n = 349) with quarrelling about gaming, not going to bed together, or addictive play had lower marital satisfaction, though positive effects of playing together were also found [Ahlstrom12]; among 1,333 couples men's game time → conflict over media → aggression [Coyne12]. Conflict about time, not the activity, is the mechanism.
- Design review of 143 relatedness technologies gives six strategies: awareness, expressivity, physicalness, gift giving, joint action, memories [Hassenzahl12] [T1/T2].
- Long-distance: LDR couples reported equal or higher quality and similar breakup rates (n = 870, US) [Kelmer13]; adaptive self-disclosure and idealisation drive intimacy and depend on medium richness [Jiang13]; video chat is used to "hang out" through activities for long periods, with time-zone, technical and physicality challenges [Neustaedter12]; texting responsiveness mattered for LDR satisfaction [Holtzman21]; Gen X couples' WhatsApp mirrored offline patterns (technical, practical, casual, emotional) [Nadel21] [INT→TR].
- No peer-reviewed study found on shared playlists (e.g. Spotify Blend) or streaming co-viewing as couple rituals (LOW). Tier 4 signal: a pet/widget couple game has 20k Turkish ratings [section 3].

**Strength.** MEDIUM for "shared activity helps if both want it"; LOW for specific digital rituals.

**Implications**
- Weekly relational games = "joint action" [Hassenzahl12]; keep sessions short and tolerant of mismatch in availability (Girme: dedication matters).
- LDR-friendly: async-first, time-zone-aware reveal, "birlikte izleyelim/dinleyelim" prompts and a digital date-night kit (cheap, zero-prep).
- Avoid competitive framing that creates winners and losers around time spent.

### T8. Student and early-career couples

**Findings**
- Youth unemployment 15.3% in 2025 (young women 22.1%, men 11.7%); NEET 23.3% (young women 30.9%); 54.4% of 18–24s say they are happy, 11.9% unhappy [TUIK-Genc25]; OECD NEET for 15–29 reported at 27.12% in press (snippet only) [OECD-NEET-press]. Life satisfaction among 18–29s fell from 70.8% (2017) to 53.6% (2025); 71.9% think finding a job is hard [Habitat26].
- Housing: private dorms ₺240k–624k/yr in Ankara, from ₺288k in Istanbul, from ₺110k in Eskişehir; average 1+1 rent ₺22k (Istanbul ₺38–40k); KYK capacity insufficient [OdaTV26] [TR, T3/T4 press]. 448,826 young people migrated for education in 2024 [TUIK-Genc25]. Global Gen Z/Millennial survey (press): ~48% of Gen Z do not feel financially secure, half live paycheck to paycheck [Deloitte25] [INT, not Turkey-specific].
- Mechanisms: socioeconomic context constrains choices and relationship-maintenance capacity [Karney21]; external stress degrades relationship cognition and satisfaction [Neff04][Randall09] [INT, T1].
- No Turkish study on student-couple time scarcity found.

**Strength.** HIGH (macro conditions); MEDIUM (mechanism by extrapolation); LOW (couple-specific Turkish data).

**Implications**
- A robust free tier; ₺ prices per couple. Turkish-storefront Paired reviews conflict: "1300₺ yearly… too expensive… you charge for each user not for couple" (Dec 2022–Jan 2023) vs "I pay ₺280 for 2 years… one side pays and both can use the app" (Oct 2023), so *pricing clarity and one-payer-covers-both* matter as much as the price [Tier 4].
- Topics: money and who pays, living arrangements, family involvement, time budgeting; five-minute formats.
- Date-night ideas must have a zero-cost mode.

### T9. Therapy vocabulary, boundaries, red/green flags, love languages, attachment memes

**Findings**
- Love languages: little empirical support for (a) a single preferred language, (b) exactly five, (c) greater satisfaction when matched; but the idea resonates because it names needs and offers an intuitive metaphor; authors propose a "balanced diet" model [Impett24]; a 2026 review argues lay theories should be studied as windows into public needs [Impett26] [T1].
- Concept creep: harm and pathology concepts expand "horizontally and vertically", risking pathologising everyday experience [Haslam16]. Prevalence-inflation hypothesis: awareness efforts may lead some to read milder distress as disorder, which can become self-fulfilling (hypothesis, untested) [Foulkes23]. Top-100 TikTok ADHD videos: 52% misleading, 27% personal experience, 21% useful; non-clinicians made most misleading ones [Yeung22]. TikTok therapy content creates a "diagnostic gaze" attributed to the algorithm [Avella23].
- Philosophical analysis: therapy-speak can normalise help-seeking and counter epistemic injustice, but also erodes terms, pathologises, invites self-diagnosis, and can be *weaponised* to discredit people, evade responsibility, signal status [Isern25]. A 2025 nursing commentary on "trauma dumping" is opinion-level [Cleary25] [LOW].
- Attachment: anxiety/avoidance correlate with phubbing and surveillance [Ni25][FoxWarber13][Aloia23], which is exactly what pop-psychology turns into labels. [INF] Labels are therefore probabilistic and context dependent; treat any partner-labelling as unsafe.
- **Turkish vocabulary** (T4): English loanwords are mainstream (situationship, ghosting, love bombing, talking stage) [Cumhuriyet26]; "kırmızı bayrak / yeşil bayrak / bej bayrak" are used, often humorously ("her mesajına nokta koyması", "mesajlarında hiç emoji kullanmaması"), while the same dictionary notes psychologists warn that flagging every behaviour over-categorises partners [Velev26]. A clinician frames "sınır" as an explicit negotiated list [Hamurcu26].

**Strength.** MEDIUM for "labels can harm / love languages are weakly supported"; LOW for effect of this vocabulary on Turkish couple communication (no study).

**Where it works vs where it becomes cringe or harmful**

| Natural and low-risk | Cringe or harmful |
|---|---|
| "sınır" for *concrete digital rules* (phone, DMs, location) as two-sided lists | Assigning "kaçıngan/kaygılı bağlanma" to the partner or a "bağlanma testi" result shown to both |
| "ihtiyaç" and "check-in" (nasılsın?) framed in first person | "Gaslighting/narsist/toksik" as a verdict on the partner |
| "yeşil bayrak" as a gratitude list about *your partner* | Scoring a partner's red flags; "toxicity score" quizzes |
| "bej bayrak" as self-deprecating quirk humour | "Trauma dump" used to shut a partner down |
| "bu konuşma zor olabilir" soft openers | Love-language typing as identity; mixing 3+ English loanwords per sentence |

**Implications**
- Offer needs menus (rotate across appreciation, time, support, touch, surprise) instead of a love-language test [Impett24].
- Prefer Turkish phrasing; use loanwords only when they are the only common term.

### T10. Individualism vs family expectations among Turkish youth

**Findings**
- Three-decade Turkish value-of-children study: psychological value of children up, economic value down, daughter preference replacing son preference; the authors present it as support for Kağıtçıbaşı's family-change model, whose companion construct is the *autonomous-related self* (autonomy and relatedness coexist rather than family being replaced by individualism) [KA05][Kagitcibasi17] [TR, T1/T2].
- KONDA 2025: family permission is a rare stated reason for not marrying (3% in press version), while "too early", career, uncertainty and money dominate; 3 in 5 still say the husband should be older [KONDA25][KONDA25-press]. Bitlis students: family rigidity about divorce and social pressure raise marriage anxiety [Gunes26]. So the family is a *background constraint and expectation*, rather than a stated veto.
- KONDA's 2019 youth report (2018 survey n = 5,793) segments youth into nine lifestyle clusters from "Endişeli Modernler" to "Dindar Muhafazakârlar" — heterogeneity is large [KONDA-G19] [older].
- Not found: SODEV and Ministry of Youth and Sports youth research; no Turkish study on privacy from family within couple tech.

**Strength.** MEDIUM.

**Implications**
- Do not assume one value system (religious/secular, cohabiting/not). Keep intimacy content opt-in, discreet and age-gated; keep notification text neutral so a parent glancing at a phone sees nothing awkward. [INF]
- "Aileler" is a legitimate topic pack (what families expect, how much to share), framed as a joint project.

### T11. How couples use relationship apps; barriers; engagement decay; habit

**Findings**
- **No peer-reviewed study of motivations/barriers for consumer couple Q&A apps was found.** The closest: a review of 143 relatedness technologies [Hassenzahl12] and structured online programmes with coaching, where OurRelationship/ePREP improved functioning in 671 low-income couples vs waitlist and beat in-person effects (replication needing caution) [Hatch21]; a 52-couple pilot found OurRelationship no better than bibliotherapy [Fentz25] [INT→TR extrapolation].
- Engagement: among 93 mental-health apps median daily open rate was 4.0%, 15-day retention 3.9%, 30-day 3.3% (peer-support apps higher, n = 2) [Baumel19]; pooled dropout for app-based chronic-disease interventions 43% (95% CI 29–57) with I² > 99% [Meyer20] [INT, not couples].
- Habit: automaticity plateau took 18–254 days; missing one opportunity did not materially affect formation [Lally09] [INT].
- Why questions might work: people expect deep conversation to be more awkward and less rewarding than it is, and calibrate better with partners [Kardas22] [INT]. Why they might fail: shared activities help only if both partners are dedicated [Girme14], so "partner won't download" is a first-order failure mode [INF].
- **Tier 4 (Turkish reviews)**: content drought ("300 günden fazladır soru gelmiyor"), unreliable notifications, mis-translated quiz results, per-user pricing, fear of partner deleting the app, lost memories after break-up/reconciliation, wish to write long answers, sarcasm about location-status apps [snippets 1–3, 5, 11–12]. TR-store proxy shows Q&A apps tiny, widget/status apps large (section 3).
- Surveillance affordances: Love8-type apps sell partner activity and location; Turkish users both want and fight over it [snippets 5–6].

**Strength.** LOW-MEDIUM (indirect). Treat Tier 4 as hypotheses to test with the Atcha beta.

**Implications**
- Solo value on day 1 (private notes, saved answers) + WhatsApp invite link for the partner; do not gate value on both downloading.
- Weekly cadence primary; daily optional; forgiving streaks (Lally).
- Content runway: > 365 unique prompts per theme year; announce refresh dates.
- Clean exit: export both people's answers, "sessiz arşiv" instead of hard delete; no "your partner left" alarm.
- Reliability of notifications beats volume.

### T12. AI-written content in intimate contexts

**Findings**
- Smart replies increased speed and positive language and raised closeness ratings, but people suspected of using algorithmic replies were evaluated more negatively [Hohenstein23]. "Replicant effect": mistrust appeared only in mixed sets of AI and human profiles when AI authorship was labelled/suspected [Jakesch19]. Conceptual framing in [Hancock20].
- AI replies made recipients feel *more* heard than human replies, but disclosure that it was AI made them feel *less* heard; the label, not the content, carried the penalty [Yin24] [INT, T1].
- Turkey: gen-AI use 37.6% of individuals in 2026 (19.2% in 2025); 16–24: 64.9%; 25–34: 55.7%; 86.4% of users use it for private purposes [TUIK-AI26] [TR, T3 via AA]. Tier 4: Turkish dating-app reviewers accuse Bumble/Tinder of bots and "AI cevaplar" [dating-app reviews, section 3].
- No study found on how people perceive AI-written *questions/prompts* in couple apps.

**Strength.** MEDIUM for label/suspicion penalty; LOW for prompts specifically; Turkish evidence limited to usage.

**Implications**
- Two layers: *editorial prompts* (low authenticity risk if human-curated; do not make "AI" a selling point) vs *partner-to-partner messages* (high risk). Do not auto-write messages in the user's voice to the partner; if drafting help exists, make it the user's own edit and never auto-send.
- Do not claim human authorship falsely; credit "Atcha ekibi" for curation and be honest if asked.

## 3. Tier-4 market and language evidence (T4: hypotheses only)

**Apple App Store, Turkey storefront, fetched 26 Oct 2026** (iTunes lookup/reviews; rating counts are a rough proxy for installed base):

| App | TR ratings | Avg | Turkish UI | Notes |
|---|---|---|---|---|
| Tinder | 231,800 | 4.37 | Yes | dating apps dominate |
| Life360 | 45,624 | 4.74 | Yes | family location |
| Widgetable (couples/besties widgets, pets) | 20,331 | 4.87 | Yes | biggest couple-adjacent app |
| Love8 (couple status/location) | 1,374 | 4.16 | Yes | "aktiflik/çevrimiçi" |
| Couple Tree | 1,115 | 4.76 | No | has Turkish reviews anyway |
| Couple Joy | 573 | 4.82 | No | Turkish users ask for TR |
| Between | 280 | 4.61 | No | 2011 app |
| Couples Game: Truth or Dare | 302 | 4.61 | Yes | |
| SumOne | 161 | 4.62 | No | |
| Paired | 133 | 4.47 | No | English UI only |
| Lovewick | 0 | n/a | No | |

Dating-app reviews also show suspicion of AI/bots: Bumble, 4 Oct 2026, 1★ "Sahte Profil & Aİ cevaplar… Eşleştiğiniz çoğu kişi Aİ program"; Tinder, 9 Oct 2026, 2★ "Yapay zekalı: Farklı isimde aynı fotolar…".

Interpretation [INF]: Turkish couple-app demand is pulled toward **light shared objects, games and status/location**, while English-only Q&A apps get hundreds of ratings. Ratings ≠ downloads; storefront counts are per-country.

**Turkish press/slang vocabulary.** Situationship, ghosting, breadcrumbing, love bombing, talking stage, FWB, benching, slow burn [Cumhuriyet26]; kırmızı/yeşil/bej bayrak [Velev26]; "sosyal sadakatsizlik" (liking a photo, follow request, a few messages) [Hamurcu26]. Terms used in reviews: sevgilim, eşim, kocam, erkek arkadaşım, mavi tik, aktiflik, çevrimiçi, ss (screenshot) bildirimi, eşleşme, premium, widget.

## 4. Synthesis

### (a) "Turkish Gen Z couple": qualitative profile built only from the evidence

| Trait | Evidence | Confidence |
|---|---|---|
| Lives in WhatsApp + Instagram (+ TikTok for 16–24, YouTube) | TÜİK 88.6/68.1%; Meta ad reach 92% of adults; Yeşilay | HIGH (platforms); LOW (couple use) |
| Long, unmarried relationship phase; marriage ~26/28.5 | TÜİK marriage; 89–97% never married aged 15–24 | HIGH (demography); MEDIUM (inference to dating duration) |
| Economically pinched and less hopeful | Unemployment 15.3%, NEET 23.3%, satisfaction 53.6%, hope 44.5%; dorm/rent costs | HIGH |
| Wants intimacy and closeness from commitment but holds idealised expectations | Turk24: intimacy top expectation, idealistic | MEDIUM |
| Torn between autonomy and family expectation; family as background pressure | KA05, KONDA25, Gunes26 | MEDIUM |
| Anxious about marriage, more so among women; men more negative meanings | Gunes26 (single Eastern Anatolian campus) | LOW-MEDIUM |
| Dislikes being phubbed; women perceive it more | Sevinc26, Odaci26 | MEDIUM |
| Surveillance is part of the repertoire: men more controlling in a small sample; women more trusting; control is the main form of digital abuse | Demir26, Ozturk23, MartinezSoto23, TUIK-Genc25 (7.3% digital violence among women 15–24) | MEDIUM |
| Texting/async preferred, call-anxious (Korean data) | Jin25 | LOW for Turkey |
| Heavy AI user (64.9%), suspicious of AI personas in dating apps | TUIK-AI26; Tier 4 | HIGH (usage); LOW (attitudes) |
| Fluent in English-derived relationship vocabulary; humorous with flags; mixed on therapy-speak | Cumhuriyet26, Velev26 | MEDIUM (press), no survey |
| Price- and paywall-sensitive; wary of fake/monetised dating apps | Tier 4 reviews | LOW (hypothesis) |
| Heterogeneous by lifestyle (modern vs conservative clusters) | KONDA-G19 (2018 data) | MEDIUM |

Overall confidence in the profile: **MEDIUM**. It is dominated by official statistics and by small, female-heavy Turkish convenience samples; no representative Turkish survey of young couples' digital practices was found.

### (b) Twelve verbatim-style Turkish snippets (Tier 4, App Store reviews, Turkey storefront)

Quoted from public reviews fetched 26 Oct 2026; shortened with ellipses, minor spacing/diacritic normalisation. They show vocabulary and pain points, never prevalence.

1. **Couple Tree**, 30 Apr 2026, 2★: "880 küsür gündeyiz ve 300 günden fazladır soru gelmiyor biz kendimiz soru bulmaya çalışıyoruz premium aldım…" → content runway, paying and still starving.
2. **Couple Tree**, 20 Nov 2024, 4★: "Sevgilim ile ayrıldık uygulamayı silerse bana bildirim gelir mi veya uygulamayı sildiğini anlayabilir miyim ?" → fear of partner exit signalling; break-up state.
3. **Couple Tree**, 10 Jun 2025, 3★: "hesabımızı geri alamıyoruz… 2 yıllık anı biriktirdik ayrıldık diye sildik şimdi geri alamıyoruz" → irreversible delete after break-up/make-up.
4. **Between**, 6 Jan 2021, 5★: "Çok tatlış eğer wp kullanmak istemiyorsanız bunu kullanın sadece sevgilinizle konuşun." → value of a private non-WhatsApp space.
5. **Love8**, 22 Oct 2026, 5★ (given on purpose so the warning ranks first): "bu uygulama yüzünden sürekli kavga edip durduk… aşırı sinir bozucu bir hal almaya başladı" → status/location creates conflict.
6. **Love8**, 22 Sep 2026, 1★: "Eskiden var olan çevrimiçi özelliğimi geri getirin" → active demand for partner "online" status.
7. **WhatsApp**, 22 Oct 2026, 3★: "Kişiye özel mavi tik okundu bilgisi açılması özelliği gelsin artık… aynı insta gibi" → per-person read-receipt control.
8. **Snapchat**, 18 Aug 2026, 1★: "Kırdığım puanların tüm sebebi my al ve ss alınca bildirim gitmesi" → resentment of passive surveillance signals (typed "my al", presumably My AI; and screenshot alerts).
9. **Hinge**, 9 Jun 2026, 1★: "Zaman kaybı, mental sağlık kaybı. Uygulamanın amacı zaten sizi olabildiğince çok uygulamada tutmak ve para somurmek." → dating-app fatigue and engagement cynicism.
10. **Hinge**, 30 May 2026, 1★: "bu dating applerin hiç birinden bir defa bile olsa date çıkamadım… trde hepsi fake" → "date" and "app" as Turkish-ised English.
11. **SumOne**, 19 Nov 2024, 4★: "tek sıkıntısı karakter sınırı olması ben sevdiğim için destan yazmak isterim" → wants long, expressive answers.
12. **Couple Tree**, 6 Apr 2025, 1★: "Türkçe çevirisi çok hatalı. Bi tane test sonucunda sevgilim için 'herkesin sevgilisi' gibi bi şey çıktı. Hayırdır herkesin değil benim sevgilim." → mistranslation destroys intimacy; humour as complaint.

Bonus: **Couple Joy**, 14 May 2026, 5★: "bazen bildirimler hiç gelmiyor" (missed-notification trust); **Widgetable**, 15 Sep 2026, 5★: the pet "sevdiğiniz insanla bir sorumluluğun içine giriyormuşsun gibi hissettiriyor" (shared responsibility as bonding, but deletion on break-up is "kötü yanı"); clinician (press): "'Bir fotoğraf beğendim', 'sadece takip isteği'…" [Hamurcu26].

### (c) Design implications

**Notifications**
- Default to one notification per day maximum, batched; quiet hours 23:00–09:00 on by default; no "partner is waiting" copy [Kushlev16][Fitz19][HuangYao23].
- Neutral lock-screen text ("Atcha: yeni bir şey var"); content hidden; app lock offered *(not used in the plan after owner review, 26 Oct 2026)* (phone-snooping 34% US; family glances) [Pew20][INF].
- Reliability first: Turkish reviewers repeatedly cite missing notifications; deliver reliably but sparingly [Tier 4].
- Nudges: sender-initiated, max one per day, recipient-mutable; never auto-nudge; never tell a partner "X has seen your answer" before reveal.
- Never notify about the partner deleting, pausing or muting; offer a "ara ver" mode with no signal.

**Response-time pressure**
- Windows in days; show "ikiniz de yanıtlayınca açılır" not elapsed time; never display latency stats.
- Forgiving streaks or weekly goals (Lally: one miss doesn't break habit) and "geç" (skip) without notifying the partner.
- Treat "partner hasn't answered" as a normal state, framed as "ona zaman tanıdın" not as a deficit.

**Privacy**
- No last seen, no online/active status, no location, no read receipts, no partner usage analytics, no screenshot alerts.
- Private-until-both-reveal; private notes; per-item delete; one-tap pause; full export and "sessiz arşiv" on break-up (Couple Tree/SumOne pain).
- Control is the most common digital abuse form; do not ship "ask partner to prove/see now" interactions [MartinezSoto23][Patel26].
- Opt-in, age-gated, discreet handling of intimacy content; neutral notification text for those packs [INF].
- Do not store or surface per-person "reply speed" or "who answered first".

**Tone and vocabulary**
- Warm, lightly humorous, low-pressure; no achievement or optimisation language given low youth hope and satisfaction [Habitat26].
- Default "sevgilin"; offer "eşin"/"partnerin" at onboarding (reviews use sevgilim, eşim, kocam) [INF].
- Needs and boundary language in first person and as two-sided lists; never label the partner (no attachment-style results shown to both, no "toksik/narsist" scoring) [Isern25][Impett24].
- Flag humour only as self- or quirk-labelling ("bej bayrak") and never as partner evaluation.
- Keep English loanwords minimal; fix Turkish grammar and gender-neutrality carefully (mistranslation cost in Couple Tree review).
- Be honest about editorial/AI role; do not ghost-write partner messages [Yin24][Hohenstein23].

**Question-topic seeds with evidence behind them**
1. Mesaj beklentileri ve cevap süresi normları [HuangYao23][MillerOtt12].
2. Telefon ve ekran kuralları (yemek, gece, birlikteyken) [Ni25][Przybylski13].
3. Sosyal medya sınırları: beğeni, takip, DM, "benim için önemli / senin için önemli" [Hamurcu26][Muise09].
4. İlişkiyi paylaşmak ve görünürlük farkı [Papp12][Emery14].
5. Konum paylaşımı: güven mi gözetim mi? [Lin25].
6. İlişkimize ne diyoruz ve neye hazırız? [Anderson26][Turk24].
7. Para, kira, kimin ne ödediği, barınma planları [Karney21][OdaTV26].
8. Aileler: beklentiler, ne kadar paylaşırız [KA05][Gunes26].
9. Birlikte yapılacaklar menüsü, sıfır bütçe versiyonuyla [Girme14].
10. Tartışma sonrası onarım: yazıyla mı yüz yüze mi? [Holtzman21][Jin25].
11. Yalnız kalma ihtiyacı ve ortak zaman dengesi (autonomy–relatedness) [KA05].
12. Küçük tuhaflıklar / bej bayrak (hafif mizah) [Velev26].

## 5. Gaps and how to close them

- No representative Turkish survey of young couples' phone, read-receipt, location or soft-launch behaviour: run 3–5 in-app micro-polls (opt-in, anonymised) once beta users exist.
- No Turkish talking-stage evidence: use user interviews.
- Voice-first answers: untested; A/B test.
- AI authorship perception of *prompts*: untested; test disclosure vs no disclosure.
- KONDA original barometer pages are paywalled; percentages beyond the official summary came from press: obtain the KONDA report.
- Direction of Hall & Baym effects and Roberts & David numbers were not confirmed from abstracts; I did not use them for claims.
- Deloitte's Turkey-specific cut, GWI, Ipsos, Kantar: not located.

## 6. Cautions on specific sources

- Ni25: high heterogeneity, cross-sectional; some moderator discussion lists effect ranges I could not match to its tables; I used only table/abstract values.
- Patel26: tied to the YSL Beauty "Abuse Is Not Love" corporate programme; n = 10 expert interviews.
- Yeşilay26: advocacy NGO; I saw it via press only.
- Fathansyah25, Khattar23: low-tier/small qualitative studies.
- Date-sensitive: TÜİK items are 2025/2026 releases; press versions may round or restate.

## 7. Source register

**Platform, official and institutional (T3 unless noted)**
- [DR26] Kepios/We Are Social/Meltwater (2026). Digital 2026: Turkey. DataReportal. https://datareportal.com/reports/digital-2026-turkey
- [TUIK-HBT25] TÜİK (2025). Hanehalkı Bilişim Teknolojileri (BT) Kullanım Araştırması, 2025. Haber bülteni. https://veriportali.tuik.gov.tr/tr/press/53925
- [TUIK-EB25] TÜİK (24 Feb 2026). Evlenme ve Boşanma İstatistikleri, 2025. https://veriportali.tuik.gov.tr/tr/press/58165 ; also BBC Türkçe summary https://www.bbc.com/turkce/articles/cn874jpr5kko
- [TUIK-Genc25] TÜİK (14 May 2026). İstatistiklerle Gençlik, 2025 (bulletin not opened; figures via Dünya) https://www.dunya.com/ekonomik-veriler/genc-nufusta-dusus-egilimi-genclerin-yuzde-233u-ne-egitimde-ne-istihdamda-haberi-825105
- [TUIK-AI26] TÜİK (2 Oct 2026). Yapay Zeka İstatistikleri, 2026 (via Anadolu Ajansı) https://www.aa.com.tr/tr/bilim-teknoloji/turkiyede-uretken-yapay-zeka-kullandigini-beyan-edenlerin-orani-iki-katina-cikarak-yuzde-37-6-oldu/4075769
- [KONDA25] KONDA (30 May 2025). Mayıs'25 Barometresi-164: Türkiye'de Evliliğin Demografisi. KONDA KONTENT (summary page; full report paywalled). https://kontent.konda.com.tr/report/YToyOntzOjE6InIiO3M6MzoiMTk3IjtzOjE6InMiO3M6NDoiMTE4NSI7fQ/preview
- [KONDA25-press] Olay Medya (17 Jul 2025). Gençler neden evlenmiyor? (KONDA percentages, n = 1,757) https://www.olaymedya.com/gundem/17412038/gencler-neden-evlenmiyor-arastirmasi-carpici-gercekleri-ortaya-koydu (T3 secondary, unverified vs original)
- [KONDA-G19] KONDA (2019). KONDA Gençlik Raporu (2018 survey n = 5,793). https://kontent.konda.com.tr/report/YToyOntzOjE6InIiO3M6MzoiMTQxIjtzOjE6InMiO3M6MzoiNjM2Ijt9/preview?l=tr
- [Habitat26] Habitat Derneği & Infakto RW (Mar 2026). Türkiye'de Gençlerin İyi Olma Raporu (6th ed., n = 1,403, 18–29), via T24 https://t24.com.tr/gundem/arastirma-turkiyede-genclerin-umutlari-azaliyor-kaygilari-cogaliyor,1311086
- [Yesilay26] Türkiye Yeşilay Cemiyeti (31 Mar 2026). Türkiye Sosyal Medya Araştırma Raporu, via Haberler.com https://www.haberler.com/guncel/yesilay-turkiye-sosyal-medya-arastirma-raporu-19703524-haberi/
- [Deloitte25] Deloitte (2025). Global Gen Z and Millennial Survey (44 countries, 23,000+ respondents; not Turkey-specific). Figures from a Turkish press snippet only (not opened): https://www.ekonomim.com/is-dunyasi/z-ve-y-kusaklari-tukendi-maastan-maasa-yasiyorlar-haberi-820223 ; Deloitte TR https://www.deloitte.com/tr/tr/issues/work/genz-millennial-survey.html (T3, UNVERIFIED numbers)
- [OECD-NEET-press] Yayla Haber (Oct 2026), citing OECD 2025: Türkiye'de her 4 gençten biri ne eğitimde ne istihdamda (15–29: 27.12%). https://www.yaylahaber.com.tr/turkiyede-her-4-gencten-biri-ne-egitimde-ne-istihdamda (search snippet only, UNVERIFIED)
- [OdaTV26] OdaTV (Sep 2026), citing Nefes/Endeksa. Üniversitelilerin barınma sorunu. https://www.odatv.com/ekonomi/universitelilerin-barinma-sorunu-istanbul-ve-ankarada-yurt-fiyatlari-ne-kadar-120161089 (T3/T4 press)
- [Pew20] Pew Research Center (8 May 2020). Dating and Relationships in the Digital Age (Oct 2019 US survey). https://www.pewresearch.org/internet/2020/05/08/dating-and-relationships-in-the-digital-age/

**Communication, phubbing, notifications**
- [Ni25] Nie Ni, Ahrari S., Zaremohzzabieh Z., Zarean M., Roslan S. (2025). A meta-analytic study of partner phubbing and its antecedents and consequences. Frontiers in Psychology. https://doi.org/10.3389/fpsyg.2025.1561159 (T1)
- [Carnelley23] Carnelley K.B., Vowels L.M., Stanton S.C.E., Millings A. (2023). Perceived partner phubbing predicts lower relationship quality but partners' enacted phubbing does not. Computers in Human Behavior. https://doi.org/10.1016/j.chb.2023.107860 (T1)
- [Beukeboom21] Beukeboom C.J., Pollmann M.M.H. (2021). Partner phubbing: why using your phone during interactions with your partner can be detrimental for your relationship. Computers in Human Behavior. https://doi.org/10.1016/j.chb.2021.106932 (T1)
- [Chotpitayasunondh18] Chotpitayasunondh V., Douglas K.M. (2018). The effects of "phubbing" on social interaction. Journal of Applied Social Psychology. https://doi.org/10.1111/jasp.12506 (T1)
- [McDaniel16] McDaniel B.T., Coyne S.M. (2016). "Technoference"… Psychology of Popular Media Culture. https://doi.org/10.1037/ppm0000065 (T1)
- [Przybylski13] Przybylski A.K., Weinstein N. (2013). Can you connect with me now? Journal of Social and Personal Relationships. https://doi.org/10.1177/0265407512453827 (T1)
- [Sevinc26] Sevinç S., Gürmen M.S. (2026). Perceived partner phubbing and relationship satisfaction: the indirect role of attachment-related behaviors. OPUS Uluslararası Toplum Araştırmaları Dergisi. https://doi.org/10.26466/opusjsr.2010572 (T1, TR)
- [Odaci26] Odacı H., Bülbül K., Türkkan T. (2026). "Can you communicate with me?" Partner phubbing and relationship satisfaction among Turkish romantic partners. Journal of Psychometric Research. https://doi.org/10.62425/jopres.1901421 (T1, TR)
- [Schokk22] Schokkenbroek J.M., Hardyns W., Ponnet K. (2022). Phubbed and curious. Computers in Human Behavior. https://doi.org/10.1016/j.chb.2022.107425 (T1; abstract not retrieved)
- [Kushlev16] Kushlev K., Proulx J., Dunn E.W. (2016). "Silence your phones". CHI. https://doi.org/10.1145/2858036.2858359 (T1)
- [Fitz19] Fitz N.S., Kushlev K., Jagannathan R., Lewis T., Paliwal D., Ariely D. (2019). Batching smartphone notifications can improve well-being. Computers in Human Behavior. https://doi.org/10.1016/j.chb.2019.07.016 (T1; abstract not retrieved, title-level claim)
- [Pielot14] Pielot M. et al. (2014). Didn't you see my message? Predicting attentiveness to mobile instant messages. CHI. https://doi.org/10.1145/2556288.2556973 (T1; co-authors not verified)
- [HallBaym12] Hall J.A., Baym N.K. (2012; online 2011). Calling and texting (too much): mobile maintenance expectations, (over)dependence, entrapment, and friendship satisfaction. New Media & Society. https://doi.org/10.1177/1461444811415047 (T1; abstract partly retrieved)
- [MillerOtt12] Miller-Ott A.E., Kelly L., Duran R.L. (2012). The effects of cell phone usage rules on satisfaction in romantic relationships. Communication Quarterly. https://doi.org/10.1080/01463373.2012.642263 (T1)
- [HuangYao23] Huang Q., Yao S. (2023). No response? Chronemic expectancy violation and relational turbulence in technologically-mediated romantic relational conflict. JSPR. https://doi.org/10.1177/02654075231213824 (T1)
- [Sanchez23] Sánchez-Kuhn A. et al. (2023). Social expectancy increases skin conductance response in mobile instant messaging users. Psicothema. https://doi.org/10.7334/psicothema2022.362 (T1)
- [Holtzman21] Holtzman S., Kushlev K., Wozny A., Godard R. (2021). Long-distance texting. JSPR. https://doi.org/10.1177/02654075211043296 (T1)
- [Hampton18] Hampton A.J., Rawlings J., Treger S., Sprecher S. (2018). Channels of computer-mediated communication and satisfaction in long-distance relationships. Interpersona. https://doi.org/10.5964/ijpr.v11i2.273 (T1)
- [Jin25] Jin B. (2025). Avoidance and anxiety about phone calls in young adults. Communication Reports. https://doi.org/10.1080/08934215.2025.2542562 (T1, Korea)
- [Sampietro23] Sampietro A., König K. (2023). The medium is accountable: metacommunication and media ideologies about voice messages in WhatsApp chats. Discourse & Communication. https://doi.org/10.1177/17504813231187109 (T1, qualitative)

**Social media, monitoring, IPV**
- [Muise09] Muise A., Christofides E., Desmarais S. (2009). More information than you ever wanted. CyberPsychology & Behavior. https://doi.org/10.1089/cpb.2008.0263 (T1)
- [Muise14] Muise A., Christofides E., Desmarais S. (2014). "Creeping" or just information seeking? Personal Relationships. https://doi.org/10.1111/pere.12014 (T1)
- [FoxWarber13] Fox J., Warber K.M. (2013). Social networking sites in romantic relationships. Cyberpsychology, Behavior, and Social Networking. https://doi.org/10.1089/cyber.2012.0667 (T1)
- [Hertlein20] Hertlein K.M., van Dyck L.E. (2020). Predicting engagement in electronic surveillance in romantic relationships. CBSN. https://doi.org/10.1089/cyber.2019.0424 (T1)
- [Aloia23] Aloia L.S. (2023). Antecedents and consequences of interpersonal electronic surveillance in romantic relationships. Communication Quarterly. https://doi.org/10.1080/01463373.2023.2228860 (T1)
- [Papp12] Papp L.M., Danielewicz J., Cayemberg C. (2012). "Are we Facebook official?" CBSN. https://doi.org/10.1089/cyber.2011.0291 (T1)
- [Emery14] Emery L.F., Muise A., Dix E.L., Le B. (2014). Can you tell that I'm in a relationship? PSPB. https://doi.org/10.1177/0146167214549944 (T1)
- [Orosz15] Orosz G., Szekeres Á., Kiss Z.G., Farkas P. (2015). Elevated romantic love and jealousy if relationship status is declared on Facebook. Frontiers in Psychology. https://doi.org/10.3389/fpsyg.2015.00214 (T1)
- [Fathansyah25] Fathansyah W. (2025). The impact of the "soft launch relationship" trend… Acta Psychologia. https://doi.org/10.35335/psychologia.v4i2.82 (low-tier)
- [Lin25] Lin C.S. (2025). Privacy paradox among romantic couples: the use of location sharing apps. Frontiers in Human Dynamics. https://doi.org/10.3389/fhumd.2025.1553619 (T1)
- [Ramirez24] Ramirez F., Bolaños-Carpio A. (2024). The dialectic link between trust and privacy. JSPR. https://doi.org/10.1177/02654075241302846 (T1)
- [RISMKO21] Romantik İlişkilerde Sosyal Medya Kıskançlığı Ölçeği (RİSMKÖ) geçerlik ve güvenirlik çalışması (2021). OPUS. https://dergipark.org.tr/tr/pub/opus/issue/62813/890331 (T1, TR)
- [Demir26] Demir D., Koluaçık B.N., Akın-Sarı B. (2026). Yeni nesil kıskançlık. Türk Psikoloji Dergisi 41(97). https://doi.org/10.31828/turkpsikoloji.1647253 (T1, TR)
- [MartinezSoto23] Martínez Soto A., Ibabe I. (2023). Cyber dating abuse: conceptualization and meta-analysis of prevalence rates. Anuario de Psicología Jurídica. https://doi.org/10.5093/apj2023a11 (T1)
- [Caridade20] Caridade S., Braga T. (2020). Youth cyber dating abuse: a meta-analysis of risk and protective factors. Cyberpsychology. https://doi.org/10.5817/cp2020-3-2 (T1)
- [Rogers22] Rogers M.M. et al. (2022). Technology-facilitated abuse in intimate relationships: a scoping review. Trauma, Violence & Abuse. https://doi.org/10.1177/15248380221090218 (T1)
- [Patel26] Patel N.J. (2026). Abuse is not love: failure to recognize technology-facilitated IPV. Journal of Online Trust and Safety. https://doi.org/10.54501/jots.v3i4.362 (T2/T3, industry-linked)
- [Bakir19] Bakır A., Kalkan M. (2019). Siber Flört İstismarı Ölçeği'nin Türkçe formu. OPUS. https://doi.org/10.26466/opus.546811 (T1, TR)
- [Ozturk23] Öztürk M.S., Kaplan G.A. (2023). Gençlerde dijital flört şiddetinin toplumsal cinsiyet algısı ve internet bağımlılığı ile ilişkisi. Akdeniz Kadın Çalışmaları ve Toplumsal Cinsiyet Dergisi. https://doi.org/10.33708/ktc.1225805 (T1, TR)

**Relationships, dating, shared activities, stress**
- [Anderson26] Anderson S.M., Phillips M.J. (2026). All the feels, none of the labels: young adults' experiences of situationships. Societies. https://doi.org/10.3390/soc16020042 (T1)
- [Degen25] Degen J.L., Kleeberg-Niepage A. (2025). Coping with mobile-online-dating fatigue. SN Social Sciences. https://doi.org/10.1007/s43545-024-01042-0 (T1)
- [Khattar23] Khattar V., Upadhyay S., Navarro R. (2023). Young adults' perception of breadcrumbing victimization. Societies. https://doi.org/10.3390/soc13020041 (T1, small)
- [Yayla22] Yayla B., İşözen H. (2022). Mobil flört uygulamaları bağlamında yakın ilişkiler. J. Social Research and Behavioral Sciences. https://doi.org/10.52096/jsrbs.8.16.55 (TR, review)
- [Turk24] Türk A., Aydemir İ. (2024). Y ve Z kuşaklarının bağlanma stilleri ile evlilik beklentilerinin incelenmesi. Sosyal Politika Çalışmaları Dergisi 24(64). https://dergipark.org.tr/tr/pub/spcd/issue/87465/1520148 (T1, TR)
- [Gunes26] Güneş H., Bilek G. (2026). Üniversite öğrencilerinde evliliğe yüklenen anlamlar, evlilik kaygısı ve evlenme niyeti: Bitlis örneği. İmgelem. https://doi.org/10.53791/imgelem.1842167 (T1, TR)
- [KA05] Kağıtçıbaşı Ç., Ataca B. (2005). Value of children and family change: a three-decade portrait from Turkey. Applied Psychology. https://doi.org/10.1111/j.1464-0597.2005.00213.x (T1, TR, older)
- [Kagitcibasi17] Kağıtçıbaşı Ç. (2017; orig. 2007). Family, Self, and Human Development Across Cultures: Theory and Applications. Routledge. https://doi.org/10.4324/9781315205281 (T2; cited for the construct name only)
- [Girme14] Girme Y.U., Overall N.C., Faingataa S. (2014). "Date nights" take two. Personal Relationships. https://doi.org/10.1111/pere.12020 (T1)
- [Ahlstrom12] Ahlstrom M. et al. (2012). Me, my spouse, and my avatar. Journal of Leisure Research. https://doi.org/10.1080/00222216.2012.11950252 (T1)
- [Coyne12] Coyne S.M. et al. (2012). Gaming in the game of love. Family Relations. https://doi.org/10.1111/j.1741-3729.2012.00712.x (T1)
- [Hassenzahl12] Hassenzahl M. et al. (2012). All you need is love. ACM TOCHI. https://doi.org/10.1145/2395131.2395137 (T1/T2)
- [Neustaedter12] Neustaedter C., Greenberg S. (2012). Intimacy in long-distance relationships over video chat. CHI. https://doi.org/10.1145/2207676.2207785 (T1)
- [Jiang13] Jiang L.C., Hancock J.T. (2013). Absence makes the communication grow fonder. Journal of Communication. https://doi.org/10.1111/jcom.12029 (T1)
- [Kelmer13] Kelmer G., Rhoades G.K., Stanley S., Markman H.J. (2013). Relationship quality, commitment, and stability in long-distance relationships. Family Process. https://doi.org/10.1111/j.1545-5300.2012.01418.x (T1)
- [Nadel21] Nadel Harony T., Einav G., Galily Y. (2021). Let's WhatsApp! Generation X couples. New Media & Society. https://doi.org/10.1177/14614448211043192 (T1)
- [Karney21] Karney B.R. (2021). Socioeconomic status and intimate relationships. Annual Review of Psychology. https://doi.org/10.1146/annurev-psych-051920-013658 (T1/T2)
- [Neff04] Neff L.A., Karney B.R. (2004). How does context affect intimate relationships? PSPB. https://doi.org/10.1177/0146167203255984 (T1; abstract not retrieved)
- [Randall09] Randall A.K., Bodenmann G. (2009). The role of stress on close relationships and marital satisfaction. Clinical Psychology Review. https://doi.org/10.1016/j.cpr.2008.10.004 (T1; abstract not retrieved)

**Therapy vocabulary, apps, AI**
- [Impett24] Impett E.A., Park H.G., Muise A. (2024). Popular psychology through a scientific lens: evaluating love languages. Current Directions in Psychological Science. https://doi.org/10.1177/09637214231217663 (T1)
- [Impett26] Impett E.A. (2026). Speaking the public's love language. Personality and Social Psychology Review. https://doi.org/10.1177/10888683261441653 (T1)
- [Haslam16] Haslam N. (2016). Concept creep. Psychological Inquiry. https://doi.org/10.1080/1047840x.2016.1082418 (T1)
- [Foulkes23] Foulkes L., Andrews J.L. (2023). Are mental health awareness efforts contributing to the rise in reported mental health problems? New Ideas in Psychology. https://doi.org/10.1016/j.newideapsych.2023.101010 (T1, hypothesis paper)
- [Yeung22] Yeung A., Ng E., Abi-Jaoude E. (2022). TikTok and ADHD. Canadian Journal of Psychiatry. https://doi.org/10.1177/07067437221082854 (T1)
- [Isern25] Isern-Mas C., Almagro M. (2025). Unmasking therapy-speak. Metamedicine. https://doi.org/10.1007/s11017-025-09730-5 (T1, philosophical)
- [Avella23] Avella H. (2023). "TikTok ≠ therapy". New Media & Society. https://doi.org/10.1177/14614448221147284 (T1)
- [Cleary25] Cleary M.L., Jackson D. (2025). A silent weight: 'trauma dumping'. Contemporary Nurse. https://doi.org/10.1080/10376178.2025.2588827 (commentary, LOW)
- [Hatch21] Hatch S.G. et al. (2021). Online relationship education for help-seeking low-income couples. Family Process. https://doi.org/10.1111/famp.12710 (T1)
- [Fentz25] Fentz H.N., Hansen F.G., Trillingsgaard T. (2025). Evaluating the OurRelationship program among easy-to-reach distressed couples. Couple and Family Psychology. https://doi.org/10.1037/cfp0000297 (T1, pilot)
- [Baumel19] Baumel A., Muench F., Edan S., Kane J.M. (2019). Objective user engagement with mental health apps. JMIR. https://doi.org/10.2196/14567 (T1)
- [Meyer20] Meyerowitz-Katz G. et al. (2020). Rates of attrition and dropout in app-based interventions for chronic disease. JMIR. https://doi.org/10.2196/20283 (T1)
- [Lally09] Lally P., van Jaarsveld C.H.M., Potts H.W.W., Wardle J. (2009). How are habits formed. European Journal of Social Psychology. https://doi.org/10.1002/ejsp.674 (T1)
- [Kardas22] Kardas M., Kumar A., Epley N. (2022). Overly shallow? JPSP. https://doi.org/10.1037/pspa0000281 (T1)
- [Hohenstein23] Hohenstein J. et al. (2023). Artificial intelligence in communication impacts language and social relationships. Scientific Reports. https://doi.org/10.1038/s41598-023-30938-9 (T1)
- [Jakesch19] Jakesch M., French M., Ma X., Hancock J.T., Naaman M. (2019). AI-mediated communication. CHI. https://doi.org/10.1145/3290605.3300469 (T1)
- [Hancock20] Hancock J.T., Naaman M., Levy K. (2020). AI-mediated communication: definition, research agenda, and ethical considerations. JCMC. https://doi.org/10.1093/jcmc/zmz022 (T1)
- [Yin24] Yin Y., Jia N., Wakslak C.J. (2024). AI can help people feel heard, but an AI label diminishes this impact. PNAS. https://doi.org/10.1073/pnas.2319112121 (T1)

**Tier 4 press and vocabulary**
- [Cumhuriyet26] Cumhuriyet (25 Aug 2026). Situationship, friends with benefits, breadcrumbing… Z kuşağının kullandığı 15 ilişki terimi. https://www.cumhuriyet.com.tr/yasam/situationship-friends-with-benefits-breadcrumbing-z-kusaginin-kullandigi-15-iliski-terimi-ve-anlamlari-2532355
- [Velev26] Velev Press Sözlük (9 Jul 2026). Bej Bayrak (Beige Flag). https://velev.press/sozluk/bej-bayrak-beige-flag-iliskilerde-kucuk-tuhafliklarin-yeni-adi/
- [Hamurcu26] Haberler.com (5 Oct 2026). Psikolog Arzu Hamurcu sosyal medya kıskançlığının ilişki verimini düşürdüğünü söyledi. https://www.haberler.com/yerel/psikolog-arzu-hamurcu-sosyal-medya-kiskancliginin-20298801-haberi/
- App Store reviews: Apple iTunes customer-review feeds, Turkey storefront, app IDs: Couple Tree 1550789824; Between 458035189; Love8 6448163027; WhatsApp 310633997; Snapchat 447188370; Hinge 595287172; SumOne 1469506430; Couple Joy 1624758651; Widgetable 1641107226; Paired 1469609343; Tinder 547702041; Bumble 930441707. Pattern: https://itunes.apple.com/tr/rss/customerreviews/page=1/id=<ID>/sortby=mostrecent/json (fetched 26 Oct 2026).
