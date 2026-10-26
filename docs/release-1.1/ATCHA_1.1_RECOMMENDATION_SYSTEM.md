# Atcha 1.1 — Recommendation system (specification for review)

> **Owner review, 26 Oct 2026 — read first.** Binding decisions supersede this file: no KADES and no crisis-resource cards; items A4 (safety surface / private route, incl. the on-device private note) and A5 (screen lock) are removed; the app never commands (every phrase an invitation: no "phones down", no rules, no timers, no pause rule). This file's recommender is unaffected apart from the one signal named in §3.
> Added: Hilo & Selo on every suitable screen, an original asset system and the "Atölye" visual direction. Full text: `ATCHA_1.1_DEEP_RESEARCH.md` §0.
> Details: `ATCHA_1.1_CHANGE_INVENTORY.md` · `ATCHA_1.1_ASSET_SYSTEM.md` · `design-v2/ATCHA_1.1_DESIGN_BOARD.html`.

> **CONCEPT — NOT IMPLEMENTED.** A research deliverable for product-manager review. No code, schema, content, notification or model was created or changed. Evidence is summarised from the 1.1 research phase; the master document is `ATCHA_1.1_DEEP_RESEARCH.md` (§30–§33).

## 1. Purpose and non-goals

**Purpose.** Decide *what Atcha offers a couple next* in a way that is **explainable, consented, couple-scoped, and honest about how little data exists**.

**Non-goals.** No relationship score. No inference about a person (attachment, vulnerability, mental state, orientation, infidelity risk, distress, religiosity, fertility intent). No learning from free text. No cross-couple "lookalike" models. No engagement-maximising loop. No personalisation of safety, consent or deletion flows.

## 2. Why not machine learning (the short version)

| Question | Answer |
|---|---|
| Data | Production has **one couple**. At ~1,000 couples × ~5 offers a week, an item is offered ≈ 2.5 times a week; item-level learning is arithmetically impossible, family-level learning (≈ 40 families) is feasible around **1,000 couples** |
| Evidence | Tuned simple baselines match or beat neural recommenders (Ferrari Dacrema et al. 2019; Rendle et al. 2019, 2020); baselines beat CF for a new user's first ratings (Kluver & Konstan 2014); tailoring effects in health apps are small (*r* ≈ .07; *d* ≈ .14) |
| Law | Inferred special-category data is special-category (WP29 WP251; CJEU C-184/20, C-252/21); under KVKK Art. 6(3) (Law 7499, 1 June 2024) consumer processing of special-category data effectively needs **explicit consent** |
| Verdict | **A transparent hybrid rule engine now; family-level learning only after the gates in §10** |


### 2.1 The six options compared

| Option | How it works | Data it needs | Strength | Weakness for Atcha | Verdict |
|---|---|---|---|---|---|
| **Rule-based** | hand-written eligibility, ordering and gates | none | transparent, safe, works on day 1, fully explainable | needs editorial upkeep | **Use now (S0)** |
| **Content-based** | rank items by tags (construct, depth, tone, season) against a couple's *stated* interests | item metadata (re-tag, §17 F2) | works with one couple; explainable ("Çünkü…") | only as good as the tags | **Use now — it is the core of the hybrid** |
| **Embedding similarity** | multilingual sentence vectors to find near-duplicates and "more like this" | the item corpus | cheap; solves cross-game no-repeat | similarity of *wording*, not of *need*; a negated sentence can look "similar" (the shelved uyum model scored one 0.88) | **Use for de-duplication clusters; "more like this" at S1** |
| **Collaborative filtering / matrix factorisation** | learn from many couples' behaviour | thousands of couples with dense histories | strong at scale in consumer feeds | **arithmetically impossible at Atcha's scale** (an item is offered ≈ 2.5 times a week at 1,000 couples); popularity bias; profiling risk | **Do not build** |
| **Contextual bandits** | learn which offer works in which declared context | ≥ ~1,000–10,000 couples and a validated reward | adaptive, with logged probabilities | no validated reward yet; needs scale | **Log probabilities now; learn at S2/S3** |
| **Hybrid** | rules for eligibility and safety + content scoring + a logged exploration slot (+ a family-level prior later) | one couple is enough to start | transparent now, learnable later without redesign | slightly more design | **Recommended: a simple, explainable hybrid** |

**Recommendation for 1.1:** **S0 — a transparent hybrid of hard rules and content-based scoring**, with an exploration slot that *logs* probabilities so learning is possible later. Machine learning is deferred until the gates in §10 are met; **a simple, high-quality rule system is superior at this stage.**

## 3. Inputs

### 3.1 Allowed (stated or first-party counts)

| Input | Source | Notes |
|---|---|---|
| Languages; coarse stage bucket (optional); long-distance flag | onboarding / Ayarlar | explicit; editable |
| **Interests** (≤ 6 packs) and a **pace** (*gentle / balanced / deeper*) | Ayarlar → "Konular ve tercihler" (exists) | pace is new; both partners' values combine by least-misery |
| **Consent tiers** per partner: flirty, intimate (exists), **money/family** (new, monthly review) | mutual opt-in | the other partner is never told who declined |
| Bond stage per topic (exists) | first-party count of revealed items | **labelled "explored together"**, not maturity |
| History: offered / answered / revealed; hidden clusters (`bize uygun değil`) | first-party | couple-scoped |
| **Monthly review explicit selections** the couple both saw: chosen topic, "ne daha çok lazımdı", the wish's category | revealed items only | never private answers |
| Season/occasion tags; time of week | calendar | coarse |

### 3.2 Forbidden (never read, never derived, never stored as a label — including internal labels)

Attachment style; "vulnerability"; any mental-health state; orientation or gender identity; infidelity risk; relationship distress or "at risk of breakup"; coercion or abuse detection; religiosity or politics; fertility or pregnancy intent; any relationship score or health index; **partner A's unrevealed answer content or timing beyond "completed"**; either partner's private signals (skip, hide, "Bunu paylaşma") in any **explanation**; free text of any kind.

## 4. Conceptual data model (sketch only)

| Entity | Fields (conceptual) | Notes |
|---|---|---|
| `couple_prefs` | languages, stage_bucket, long_distance, interests[], pace, topic_optins{money_family, intimate}, simple_mode | per partner where private; combined by least-misery |
| `offer_log` | offer_id, couple_id, slate[], positions, algo_version, **probabilities**, exploration_flag, created_at | **pack class only** for `requires_intimate` and R2 items; 90-day retention for sensitive-pack rows |
| `selection_log` | offer_id, chosen_slot, comfort/standard/stretch, hidden_reason (enum) | couple-scoped |
| `concept_clusters` | concept_id, member_question_ids, variant_of | from embeddings + hand review (§8) |
| `consent_ledger` | partner, scope, granted/withdrawn, text_version, at | evidence of explicit consent |


### 4.1 Feature representation and content metadata

**Item features** (set at authoring or by the re-tag pass; none inferred from users): `construct` (content-derived, one per item) · `depth` D1–D5 (vulnerability axis) · `risk` R0–R3 · `intensity` (sexual explicitness, separate axis) · `format` and `followup_type` · `tone` · `duration` (2 · 5 · 20 min) · `cultural_tags` (`kok_aile`, `para`, `bayram`, …) · `stage_fit` and `long_distance_fit` · `season/occasion` tags · `concept_id` cluster (de-duplication) · `evidence_id` and **evidence tier** (only where the item exercises the construct) · `locales` coverage · `transcreate` flag.

**Couple features** (stated or first-party counts; couple-scoped; never a label): languages · stage bucket (optional) · long-distance flag · interests (≤ 6) and pace · consent tiers (flirty, intimate, money/family) · bond stage per topic ("explored together") · counts of offered / answered / revealed by `construct` and `depth` over 28 days · the median depth of the last ten revealed items · the month's **explicit** selections both saw · season and time of week.

**Representation:** a flat record (tags and counts) — **no embeddings of people, no learned couple vectors**. Embeddings are used only on *items*, for clustering.

## 5. Pipeline

```
 couple state ──► (1) HARD ELIGIBILITY ──► (2) SCORE ──► (3) SLATE OF THREE ──► (4) EXPLORATION SLOT ──► (5) REASON CODES ──► UI
 content catalogue ─┘                       visible weights   comfort/standard/stretch   10–20% logged           "Neden bu?"
```

### 5.1 Hard eligibility (all must hold)

1. **Consent:** the *minimum* tier across both partners permits it (flirty/intimate/money-family).
2. **Risk:** R3 never; R2 only when bond stage ≥ ★★ for that topic **and** both opted in **and** at most one per round (exists).
3. **Depth gate:** depth ≤ the stage gate (★ → D2, ★★ → D3, ★★★ → D4 with "derin" tone on, one per round; D5 only in a facilitated flow).
4. **Language:** written in every language the couple uses, else fall back (exists).
5. **No-repeat:** not seen by either member **and not in a recently used `concept_id` cluster** (extends today's no-repeat across games).
6. **Not hidden:** outside any cluster the couple marked "bize uygun değil".
7. **Premium access:** per entitlement (exists).
8. **Long-distance / cultural exclusions** only when *chosen*, never inferred.

### 5.2 Score (hand-set, editorial weights; visible in the spec so they can be argued with)

`score = 0.28·TM + 0.18·CD + 0.16·LF + 0.10·TV + 0.10·FR + 0.08·SE + 0.05·FV + 0.05·LC − 0.20·FA − 0.12·RC`

| Term | Meaning | How computed (first-party only) |
|---|---|---|
| **TM** topic match (0.28) | the couple's own choice | interest list, the bond "next step", the month's chosen topic or need |
| **CD** coverage deficit (0.18) | construct under-visited in the last 28 days | counts of revealed items by `construct` (content-derived tags, §17 F2) |
| **LF** ladder fit (0.16) | depth between the median of the last ten revealed items and +1 | counts |
| **TV** tone variety (0.10) | differs from the last three offers | tags |
| **FR** freshness (0.10) | unseen pack/topic, new content | counts |
| **SE** season/occasion (0.08) | `mevsim:`/`ozel:` tags in season; bayram, Ramazan | calendar |
| **FV** format variety (0.05) | differs from the last two formats | tags |
| **LC** long-distance/context fit (0.05) | only if the flag is set | stated |
| **FA** fatigue (−0.20) | same construct in each of the last two offers | counts |
| **RC** recency (−0.12) | near-duplicate cluster used in the last 14 days | clusters |

*Popularity prior (S1+):* shrink a per-family "reciprocal conversation rate" toward the global mean (empirical Bayes), **normalised by depth and risk** so light content cannot win by default.

### 5.3 Slate of three

| Slot | Rule |
|---|---|
| **Hafif** (comfort) | best-scoring candidate with depth ≤ median |
| **Tam size göre** (standard) | best-scoring with depth = median |
| **Biraz derin** (stretch) | best-scoring with depth = median + 1 (never D5; never R2 unless §5.1 allows) |

Diversity: three **different constructs**; **at most one R2**; at most one flirty. The *choice* of a slot is a clean, explicit signal.

### 5.4 Exploration slot

10–20% of offers replace one slot with a **new or under-exposed item**, with its selection probability **logged** (so later learning is possible without redesign). Never in the first week; never for R2/sensitive content; never in a safety or consent surface.

### 5.5 Reason codes → "Neden bu?" copy

| Code | Turkish copy (draft) | Source tier |
|---|---|---|
| `CHOSEN_TOPIC` | "İkiniz {konu} konusunu seçtiniz." | (i) explicit choice |
| `BOND_NEXT` | "{konu} konusunda birlikte {n} soru daha cevaplarsanız ★ ilerler." | (ii) visible first-party count |
| `COVERAGE` | "Son haftalarda {yapı} konusuna az uğradınız." | (ii) |
| `MONTH_NEED` | "Bu ay ‘daha çok {ihtiyaç}’ demiştiniz." | (ii) — **only if both saw it** |
| `NEW_COUPLE` | "Yeni başlayanlar için yumuşak bir giriş." | (iii) editorial |
| `SEASON` | "{mevsim / bayram} için." | (iii) |
| `COMFORT` / `STRETCH` | "Biraz hafif." / "Biraz daha derin — istemezseniz geçin." | (iii) |
| `DISTANCE` | "Uzak mesafe için." | (i) stated flag |

**Never in a reason:** inferred states ("gergin görünüyorsunuz"); either partner's private signals; comparison with other couples; anything about the partner's behaviour that could read as blame. The reason shown to A and B is **identical**.


### 5.6 Cold start: day 1, week 1, month 1, an established couple

Atcha must work **before it has data**; the rules, not the data, carry the first weeks.

| Stage | What the engine uses | What the couple sees | What it must not do |
|---|---|---|---|
| **Day 1** | the editorial starter sequence (the first 14 ranked questions), language, the optional stage bucket | light, fast, D1–D2; one appreciation item; a success first | ask for preferences before value; infer anything |
| **Week 1** | stated interests and pace (a two-tap choice, skippable), consent tiers, what was offered | topics they chose; first "Kısa bir şey" | jump depth; repeat |
| **Month 1** | coverage counts by construct; bond stars; the first monthly review ("Tanışma ayı", light) | a slate of three with a reason line; the first Kartpostal | profile; explain with anything but stated choices |
| **Established (3+ months)** | all of the above + the couple's explicit monthly selections (chosen topic, "ne daha çok lazımdı", wishes) + a family-level prior at S1 | the slate, "Neden bu?", "Daha az göster", an optional "Bu akşam" duration filter | use private signals, text, timing or skips in any explanation |

**Couple-level personalisation** is exactly this: *the couple's own stated and shared choices*, combined by **least-misery for eligibility and average for ranking** (§7) — never a per-person profile.

## 6. Controls and transparency

- **"Daha az göster"** (per topic or construct) and **"Bize uygun değil"** (per item): couple-scoped, **never shown to the partner as an act**; neutral confirmation "Bu bir süre öne çıkmayacak."
- **"What Atcha uses"** panel (≤ 8 plain-language lines: topics you chose, pace, packs enabled, what you hid, the last prompts, the time window), each editable; **"Kişiselleştirmeyi sıfırla"**; **"Basit sıra"** (non-personalised order); per-partner "geçmişimi sil".
- **Do not A/B explanation wording for engagement.** Test comprehension and perceived intrusiveness with cognitive interviews.

## 7. Dyadic rules

Eligibility by **least-misery**; ranking by **average** preference · the **information-leak rule** (no use of unrevealed content) · **neutral copy** for sensitive items one partner has not enabled ("Bu şu an ikiniz için uygun değil") · **no "partner inactive" nudges**, read receipts, completion dashboards.

## 8. Content operations that make it work

1. **Re-tag from content**, not game format (§17 F2); link evidence only where the item exercises the construct.
2. **`concept_id` clusters** from multilingual sentence embeddings (LaBSE, multilingual-E5, BGE-M3) with thresholds set on ≈ 300 hand-labelled Turkish pairs; keep deliberate variants via `variant_of`; re-run on every import. (Production audit found 6 near-duplicate pairs in 2,267 — the problem is small; the cluster is mostly for cross-game no-repeat.)
3. **LLM-assisted triage may flag and route, never approve.** Every R2/R3, sexuality-, health-, faith- or family-honour-adjacent item goes to humans regardless. LLMs run on Atcha's own content only, never on user text. Cultural-fit judgement stays human (LLM values skew Western; Tao et al. 2024).
4. **MQM-lite review**: Accuracy, Register (*sen/siz*, *sevgilin*), Idiom and culture fit, Inclusivity (assumes marriage, children, heterosexuality, same city, religion?), Safety/risk-tier fit, Terminology. Severities Minor 1 / Major 5 / Critical 25; sample 10–20% of each batch by two reviewers; any Critical triggers a full pass; **any criterion at 1–2 blocks release** (no averaging that hides a safety failure).

## 9. Logging and events (no content, couple-scoped)

`slate_offered` (family ids, positions, algorithm version, **probabilities**, exploration flag) · `prompt_selected` / `slate_refreshed` · `prompt_hidden_not_for_us` (reason enum) · existing mutual-interaction ladder: **L0** offered → **L1** individual answer → **L2** both answered within 7 days → **L3** both opened the reveal → **L4** reaction or thread start → **L5** reciprocal exchange (both authored within 48 h) → **L6** off-app follow-through (the monthly *Yaptık*). **Sensitive packs: `pack_class=sensitive` only, no item ids.** A sampled one-item post-hoc question ("this made us talk about something that mattered", each partner separately, 24–72 h later) validates any proxy before it steers a decision.

## 10. Staging and evaluation

| Stage | What | Gate (judgement anchored on arithmetic) |
|---|---|---|
| **S0** | Everything above except learning | none |
| **S1** | Family-level shrunken popularity prior; embedding "more like this" | ≥ ~300 active couples, ≥ 4 weeks of events |
| **S2** | Micro-randomised slate/pace variants; Thompson sampling over 20–40 families | ≥ ~1,000 couples, ≥ 8–12 weeks, a **validated** reward |
| **S3** | Contextual bandit on coarse self-declared context | ≥ ~10,000 couples |
| Never | CF/MF/deep/RL, lookalikes, text or LLM profiling, inferred traits | – |

**Power reality** (couple as unit, α = .05, power .8): MDE on a 30–50% rate ≈ **18–20 points at 100 couples/arm, ≈ 11.5–12.5 at 250, ≈ 8–9 at 500, ≈ 6 at 1,000, ≈ 4 at 2,500.** Prefer **within-couple micro-randomised** designs, intervals over p-values, a pre-registered smallest effect of interest, no peeking, and **never randomise consent, safety or deletion**. Keep a small permanent non-personalised holdout (10–15%) for drift checks, **for direction not significance**. Content questions are answered **qualitatively**: a 10–12-couple diary and interview package, and cognitive interviews on ≈ 60 priority items.


### 10.1 Evaluation metrics and the feedback loop

| Level | Metric | Use | Caution |
|---|---|---|---|
| **Offline sanity** (before any release of a rule change) | coverage of constructs; depth distribution vs the target; repeat rate; share of slates with three different constructs; share of R2 per round | a regression check on the *rules* | uses the catalogue, not users |
| **Online, per offer** | slot chosen (comfort / standard / stretch); acceptance rate; "Daha az göster" and "Bize uygun değil" rates; time to reveal | does the slate fit? | the *choice* of slot is the clean signal; **do not optimise for acceptance alone** |
| **Conversation** | reciprocal conversation rate (L5) and *conversation potential* (master §34.9), **at pack or construct level** | does what we offer lead to talk? | no per-item ranking below ≈ 290 exposures; never rank R2/controlling items by it |
| **Long term** | W3C; M-Done; unpairs and notification opt-outs | is the couple better served over time? | associational only |
| **Guardrails** | `content_not_for_us`; complaints; opt-outs; any report of harm | stop conditions | a metric that improves when couples feel worse is a guardrail, not a goal |

**Feedback loop.** "Daha az göster", "Bize uygun değil", the slot choice and the month's explicit selections feed the next offers **within the couple only**; nothing crosses to another couple until S1, and then only as a family-level prior. A sampled one-item post-hoc question validates any proxy before it steers a decision.

## 11. Worked example (fictional couple, week 6)

State: Turkish; *dating, 6 months*; interests *İletişim, Anılar, Gelenek & Değerler*; pace *balanced*; flirty on, intimate off (one partner has not enabled it); bond stars: Anılar ★★, İletişim ★, Aileler ★; the last ten revealed items had median depth 2; last month's wish category: *birlikte zaman*; it is late October (Kasım bayram-free; autumn tag).

1. **Eligibility** removes: intimacy packs (consent), D4 (★★ gate is D3), a cluster the couple hid last month, anything seen.
2. **Scores** favour *Anılar* (TM 1.0), *takdir/minnet* (CD: appreciation unseen for 5 weeks), an autumn-tagged item (SE).
3. **Slate:** **Hafif** — *Anılar · "Birlikte yaptığınız ilk yolculuk"* (D1, play) · reason `CHOSEN_TOPIC`; **Tam size göre** — *Takdir & Minnet · "Bu hafta yaptığım hangi küçük şey gününü kolaylaştırdı?"* (D2) · reasons `COVERAGE` + `MONTH_NEED` ("Bu ay ‘daha çok birlikte zaman’ demiştiniz"); **Biraz derin** — *İletişim · "Bir tartışmadan sonra yeniden konuşmaya hazır olduğunu nasıl belli edersin?"* (D3) · reason `STRETCH` + `BOND_NEXT`.
4. The couple taps the middle card. **Logged:** the slate, the positions, algorithm version, probabilities; **not logged:** anything about their words.

## 12. Open questions for counsel (extract)

Scope of "cinsel hayat" for romantic content; whether the *fact of using* an intimacy pack is special-category; the lawful basis for general personalisation (Art. 5(2)(c) vs (f) vs consent; does the Board mirror C-252/21?); whether personalised ordering or the monthly review is an Art. 11(1)(g) "result against the person"; partner-as-third-party; cross-border mechanism for the Supabase region; retention; compelled disclosure in divorce proceedings; push as a commercial message; research ethics for the design-partner cohort. **The full list of 22 questions is in the research appendix.**

## 13. What not to build (consolidated)

Collaborative filtering, matrix factorisation, neural recommenders, reinforcement learning, per-user bandits; "couples like you" lookalikes; LLM or sentiment analysis of user text; any inferred label (even internal); relationship scores or benchmarks; third-party analytics or ad SDKs; differential-privacy infrastructure; a real-time experiment platform; automated content approval; personalised-explanation optimisation; "partner inactive" nudges; memory resurfacing without both partners' opt-in and a snooze/never control.
