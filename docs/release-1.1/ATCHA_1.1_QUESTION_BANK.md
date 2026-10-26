# Atcha 1.1 — Monthly Review question bank ("Bu Ay Biz")

> **CONCEPT — NOT IMPLEMENTED.** Research deliverable for product-manager review. Nothing here is in the app, the database, or any content file. Wording is final-quality Turkish but has **not** been tested with users or reviewed by a clinician.

**What this is.** A pool of **117 candidate items** for a monthly, private-then-revealed couple review, curated to a **canonical pool of 39**. Each item is a *prompt for a conversation*, not a psychometric item: none is copied from a copyrighted instrument (CSI, RAS, PRQC and similar were read for *constructs only*), and no item is claimed to be "validated". Evidence tags point to the production evidence ledger (44 sources; all 44 DOIs were checked to resolve to the cited paper in this phase) or to references verified in this phase (marked ✔ in §45 of the master document).

## 1. Rules that apply to every item

- **Private first, independent reveal.** Nobody sees an answer until both have finished; a skipped item simply does not appear in the reveal (the partner cannot tell skip from "not served").
- **First-person felt experience.** "…hissettim", never "{partner} beni dinlemedi". Frequency anchors (**Hiç · Nadiren · Ara sıra · Sık sık · Hemen hep**) reduce agree/disagree acquiescence and answer *"how was this month"* instead of *"how are we"*.
- **No score.** The reveal never subtracts, averages, ranks or colours. A rating is *a place to stand*.
- **Differences are two vantage points, not conflict.** If two markers are ≥ 2 steps apart the reveal says *"Burada farklı yerlerde duruyorsunuz"* (with an optional curiosity chip *"Senin tarafında nasıldı?"*); if close, *"Burada yakın duruyorsunuz"*. There is no "mismatch", "gap" or "concern" wording. **Agreement is not compatibility.**
- **Every item** can show *"Neden bunu soruyoruz?"* with its construct label and an honest tier: *"Araştırmaya dayalı bir fikir; klinik bir ölçek değil."*
- **Private items (P)** are evaluated **on the device only**: the answer is never sent, stored, revealed or counted; a positive answer shows a resource card on that phone (master doc §33).
- **Placeholders:** `{partner}` = the partner's first name as stored; fallback *"sevgilin"*.

## 2. Serving rule (how a month is built)

The **order and block positions are identical every month and for every couple** (no per-segment reordering, no per-user experiments), so that a couple's own answers stay interpretable over time. The three hearts come **before** any recall or appreciation prompt so they are not coloured by freshly primed memories (a reasoned design choice; the evidence for order effects on relationship items is weak).

| # | Block | Items | Source |
|---|---|---|---|
| 1 | **Anchors** (3 hearts, fixed order) | `rsp_02` felt understood → `tme_01` quality of time → `sup_01` supported when stressed | canonical pool |
| 2 | **Appreciation** (1 open) | `apr_03` or `apr_04`, alternating | canonical pool |
| 3 | **Good news / best moment** (1 open) | `opn_02` | canonical pool |
| 4 | **Outside stress** (1 open or choice) | `sup_04` or `sup_03`, alternating — asked **before** relationship topics, because outside stress amplifies reactivity | canonical pool |
| 5 | **One rotating item** (heart or choice) | chosen from a construct **not used in the previous two months** by a seeded rotation; a context variant (`ctx_01` long distance; `ctx_04` months 1–2; `ctx_07` engaged/married; `fut_07` months 3, 6, 9, 12) takes this slot when it applies | canonical pool |
| 6 | **One word** | `opn_01` | canonical pool |
| 7 | **Private note** (constant last screen) | `prv_01`; `prv_02` on alternate months | canonical pool |
| after | **After the conversation (≈ 2 min)** | **1 wish** as an if–then (`opn_12`) + **1 offer** (`opn_13`) + an optional one-line reflection | canonical pool |

**Topic opt-in.** Money/family (`ext_03`, `ext_07`) and the intimacy layer (`aff_04`, `aff_05`) enter the pool only when **both** partners have opted in to that topic (the same mutual-consent pattern as the existing `allow_intimate`); neither partner can see who did not.

Resulting experience: **8 items before the conversation** (≈ 6 min), ~30% new items each month, a stable anchor trio, no rotating item returning within four months.

## 3. Scoring rubric (0–100, editorial; ±6)

| Dimension | Weight | What a 90 looks like |
|---|---:|---|
| Scientific relevance | 15 | Directly exercises a construct with replicated links to relationship quality; wording stays within what the evidence supports |
| Conversation potential | 20 | Reliably produces a specific, two-sided talk when revealed; not answerable with a number alone |
| Insight value | 10 | Tells the couple something about *each other* they did not already say |
| Turkish Gen Z naturalness | 15 | Sounds like a person aged 18–30 in Turkey would say it; no calque, no therapy-speak |
| Emotional safety | 20 | Low risk of blame, flooding, shame, or being used as a weapon; safe to rate low without implying fault |
| Repeatability | 10 | Stays interesting and non-intrusive if asked again (anchor) or every few months |
| Novelty | 10 | Not just another "how are you" item; adds something this app does not already ask |
| **Overall** | 100 | Weighted average; for private items *conversation* is excluded (by design) and the rest renormalised |

**Reading the numbers.** They rank items against each other inside this pool; they are *not* validity estimates. Eligibility for the canonical pool was **overall ≥ 68 and emotional safety ≥ 68**; within a construct the best *non-duplicate* items were chosen, so a duplicate or merged item can score well and still be cut. Two canonical items sit below 75 on safety (`rep_09`, `ext_07`): they ship only with the **skip foregrounded** and after clinician review.

## 4. The canonical pool (39 items)

### Felt understanding and responsiveness — evidence B: laurenceau_1998, maisel_2009

**`rsp_02`** · F5 (5-pt, frequency) · horizon *ay* · depth 2 · olumlu · stages T · long-distance E · evidence B · cadence: every month (anchor)

> Bu ay anlaşıldığımı hissettim.

*Why useful:* Felt understanding is the core of perceived partner responsiveness; first-person, no blame.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 86 · Sohbet 76 · İçgörü 78 · Doğal 84 · Güven 92 · Tekrar 84 · Yenilik 55 → **overall 81**

**`rsp_04`** · F5 (5-pt, frequency) · horizon *ay* · depth 3 · karışık · stages D N E · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Zor bir gün geçirdiğimde yanımda olduğunu hissettim.

*Why useful:* Separates "being there" from fixing; pairs well with sup_03.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 84 · Sohbet 72 · İçgörü 76 · Doğal 82 · Güven 86 · Tekrar 78 · Yenilik 59 → **overall 78**

**`rsp_08`** · C (choice) · horizon *ay* · depth 2 · karışık · stages T · long-distance U · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay kendimi en çok ne zaman duyulmuş hissettim?
> · Bir mesajda  · Yüz yüze konuşurken  · Telefonda  · Sessizce yanımda otururken  · Pek hissetmedim

*Why useful:* A choice that teaches the couple *how* each is heard; the last option is a safe honest exit.  
*Follow-up (cap):* "Bunu bir daha nasıl yaşayabiliriz?"  
*Scores:* Bilim 82 · Sohbet 76 · İçgörü 78 · Doğal 80 · Güven 88 · Tekrar 80 · Yenilik 67 → **overall 80**

### Appreciation and gratitude — evidence B: algoe_2010, gordon_2012

**`apr_01`** · F5 (5-pt, frequency) · horizon *ay* · depth 2 · olumlu · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay yaptığım bir şeyin fark edilip takdir edildiğini hissettim.

*Why useful:* Appreciation felt by the receiver is what predicts the booster-shot effect.  
*Follow-up (cap):* "Bunu bir daha nasıl yaşayabiliriz?"  
*Scores:* Bilim 80 · Sohbet 80 · İçgörü 72 · Doğal 84 · Güven 92 · Tekrar 70 · Yenilik 59 → **overall 79**

**`apr_03`** · O (open) · horizon *ay* · depth 2 · olumlu · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay {partner}'in yaptığı hangi küçük şey gününü kolaylaştırdı?

*Why useful:* Concrete, Turkish-natural, and it hands the partner a specific thing to hear.  
*Follow-up (cap):* "Bunu bir daha nasıl yaşayabiliriz?"  
*Scores:* Bilim 82 · Sohbet 84 · İçgörü 74 · Doğal 88 · Güven 94 · Tekrar 72 · Yenilik 61 → **overall 82**

**`apr_04`** · O (open) · horizon *ay* · depth 3 · olumlu · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay {partner}'de fark edip ona hiç söylemediğin güzel bir şey ne?

*Why useful:* Turns unsaid appreciation into a spoken one; high conversation yield.  
*Follow-up (cap):* "Bunu bir daha nasıl yaşayabiliriz?"  
*Scores:* Bilim 82 · Sohbet 86 · İçgörü 76 · Doğal 86 · Güven 94 · Tekrar 72 · Yenilik 67 → **overall 83**

### Shared time and novelty — evidence B: aron_2000, aune_2002

**`tme_01`** · F5 (5-pt, frequency) · horizon *ay* · depth 2 · olumlu · stages T · long-distance U · evidence B · cadence: every month (anchor)

> Bu ay birlikte geçirdiğimiz zaman kaliteliydi (sadece yan yana değil, gerçekten birlikteydik).

*Why useful:* Quality, not quantity, of shared time; the anchor most likely to move couples to change plans.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 78 · Sohbet 82 · İçgörü 74 · Doğal 84 · Güven 94 · Tekrar 86 · Yenilik 50 → **overall 80**

**`tme_02`** · F5 (5-pt, frequency) · horizon *ay* · depth 1 · olumlu · stages T · long-distance U · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay birlikte yeni bir şey denedik.

*Why useful:* Novel shared activity is the best-evidenced self-expansion lever.  
*Follow-up (act):* "Önümüzdeki ay bunun için küçük bir adım ne olabilir?"  
*Scores:* Bilim 76 · Sohbet 76 · İçgörü 70 · Doğal 88 · Güven 94 · Tekrar 80 · Yenilik 54 → **overall 79**

**`tme_03`** · O (open) · horizon *ay* · depth 1 · olumlu · stages T · long-distance U · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay birlikte yaptığımız en güzel şey neydi?

*Why useful:* Easy, warm, memory-forming; feeds the postcard.  
*Follow-up (cap):* "Bunu bir daha nasıl yaşayabiliriz?"  
*Scores:* Bilim 72 · Sohbet 82 · İçgörü 66 · Doğal 92 · Güven 100 · Tekrar 84 · Yenilik 50 → **overall 81**

**`tme_04`** · C (choice) · horizon *ay* · depth 2 · karışık · stages T · long-distance U · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay birlikte geçirdiğimiz zaman sana nasıl geldi?
> · Az geldi  · Tam kararında  · Fazla yoğundu  · Yan yanaydık ama birlikte değildik

*Why useful:* Names the real Gen Z pattern ("yan yana ama ayrı ekranlarda") without blame.  
*Follow-up (cur):* "Bunu biraz anlatır mısın?"  
*Scores:* Bilim 72 · Sohbet 80 · İçgörü 72 · Doğal 88 · Güven 96 · Tekrar 80 · Yenilik 60 → **overall 80**

### Everyday support and stress — evidence B: maisel_2009, feeney_2004; Bodenmann 2005 (*)

**`sup_01`** · F5 (5-pt, frequency) · horizon *ay* · depth 3 · karışık · stages T · long-distance E · evidence B · cadence: every month (anchor)

> Bu ay stresli olduğumda desteklendiğimi hissettim.

*Why useful:* Perceived support in stress is the strongest bridge between daily life and relationship quality; framed as a felt state.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 86 · Sohbet 74 · İçgörü 78 · Doğal 82 · Güven 84 · Tekrar 80 · Yenilik 52 → **overall 78**

**`sup_03`** · C (choice) · horizon *genel* · depth 2 · karışık · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Zor zamanda en çok hangisi iyi gelir?
> · Sadece dinlemesi  · Çözüm önermesi  · Sarılması  · Beni yalnız bırakması  · Dikkatimi dağıtması

*Why useful:* Reveals mismatch in support preferences cheaply — a standard source of misdirected help.  
*Follow-up (act):* "Önümüzdeki ay bunun için küçük bir adım ne olabilir?"  
*Scores:* Bilim 84 · Sohbet 80 · İçgörü 82 · Doğal 86 · Güven 88 · Tekrar 80 · Yenilik 64 → **overall 82**

**`sup_04`** · O (open) · horizon *ay* · depth 3 · zor · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay seni en çok yoran şey neydi? Bunu bilmesini ister miydin?

*Why useful:* Opens a disclosure without forcing it; the second sentence gives control back.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 82 · Sohbet 78 · İçgörü 80 · Doğal 80 · Güven 82 · Tekrar 74 · Yenilik 58 → **overall 78**

### Conflict and repair — evidence B: gottman_1998, fincham_2004, driver_2004; doss_2016 (A, programme level)

**`rep_01`** · F5 (5-pt, frequency) · horizon *ay* · depth 3 · karışık · stages D N E · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay bir anlaşmazlık yaşadıysak sonrasında barışabildik. (Yaşamadıysak atla.)

*Why useful:* Repair, not the absence of conflict, is the evidence-backed variable; the skip line prevents false alarms.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 84 · Sohbet 78 · İçgörü 84 · Doğal 78 · Güven 74 · Tekrar 62 · Yenilik 55 → **overall 75**

**`rep_05`** · F5 (5-pt, frequency) · horizon *ay* · depth 2 · olumlu · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay konuşurken birbirimize nazik kalabildik.

*Why useful:* Positive phrasing of a gentle-start/low-negativity construct; safe to rate low without implying fault.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 84 · Sohbet 76 · İçgörü 80 · Doğal 82 · Güven 76 · Tekrar 62 · Yenilik 57 → **overall 75**

**`rep_09`** · O (open) · horizon *ay* · depth 3 · zor · stages D N E · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay çözülmeden kalan ama konuşmak istediğin bir şey var mı?

*Why useful:* The cleanest way to surface a topic; optional by construction.  
*Follow-up (act):* "Önümüzdeki ay bunun için küçük bir adım ne olabilir?"  
*Scores:* Bilim 82 · Sohbet 82 · İçgörü 86 · Doğal 80 · Güven 68 · Tekrar 62 · Yenilik 59 → **overall 75**

### Affection and closeness — evidence B: montesi_2011, byers_2005; mallory_2022 (A)

**`aff_01`** · F5 (5-pt, frequency) · horizon *ay* · depth 2 · olumlu · stages T · long-distance U · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay fiziksel olarak yakın hissettim (sarılma, dokunma, yan yana uzanma).

*Why useful:* Non-sexual affection as a distinct construct; low risk, high signal.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 70 · Sohbet 66 · İçgörü 70 · Doğal 78 · Güven 76 · Tekrar 72 · Yenilik 55 → **overall 70**

**`aff_03`** · C (choice) · horizon *ay* · depth 2 · olumlu · stages T · long-distance U · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay bana en iyi gelen yakınlık şekli:
> · Uzun bir sarılma  · Elimi tutması  · Birlikte film  · Başımı dizine koymak  · Sevgi sözcükleri

*Why useful:* Playful, concrete, specific; becomes an easy request.  
*Follow-up (cap):* "Bunu bir daha nasıl yaşayabiliriz?"  
*Scores:* Bilim 68 · Sohbet 68 · İçgörü 70 · Doğal 78 · Güven 80 · Tekrar 72 · Yenilik 65 → **overall 72**

### Autonomy and togetherness — evidence B: kumashiro_2008, rusbult_2009

**`aut_01`** · F5 (5-pt, frequency) · horizon *ay* · depth 2 · olumlu · stages T · long-distance U · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay hem birlikte olmak hem kendimiz olmak için yeterli alanımız vardı.

*Why useful:* Balance of autonomy and togetherness; Turkish-relevant because kök aile boundaries make "alan" a live issue.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 72 · Sohbet 68 · İçgörü 72 · Doğal 78 · Güven 88 · Tekrar 70 · Yenilik 60 → **overall 74**

**`aut_02`** · C (choice) · horizon *ay* · depth 2 · karışık · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay bana ne daha çok lazımdı?
> · Daha çok birlikte zaman  · Daha çok kendime zaman  · İkisi dengeliydi

*Why useful:* The classic mismatch made visible in one tap; produces a concrete request.  
*Follow-up (act):* "Önümüzdeki ay bunun için küçük bir adım ne olabilir?"  
*Scores:* Bilim 70 · Sohbet 74 · İçgörü 74 · Doğal 84 · Güven 90 · Tekrar 72 · Yenilik 66 → **overall 77**

### Load and fairness — evidence B: carlson_2016

**`lod_01`** · F5 (5-pt, frequency) · horizon *ay* · depth 3 · karışık · stages D N E · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay ortak sorumlulukların (ev, hesaplar, planlar) adil dağıldığını hissettim.

*Why useful:* Perceived fairness, not hours; ties to a ledger source on housework and relationship quality.  
*Follow-up (act):* "Önümüzdeki ay bunun için küçük bir adım ne olabilir?"  
*Scores:* Bilim 70 · Sohbet 82 · İçgörü 82 · Doğal 82 · Güven 80 · Tekrar 74 · Yenilik 64 → **overall 77**

### Family, money and work pressures — evidence B: bryant_2001, papp_2009, dew_2012; oselemis_2024 (TR, C)

**`ext_02`** · C (choice) · horizon *ay* · depth 2 · karışık · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay aramıza en çok ne girdi?
> · İş / okul  · Aile  · Para  · Sağlık  · Telefon / sosyal medya  · Hiçbiri

*Why useful:* Names the outside force rather than the partner — externalising helps couples talk without blame.  
*Follow-up (cur):* "Bunu biraz anlatır mısın?"  
*Scores:* Bilim 68 · Sohbet 80 · İçgörü 84 · Doğal 92 · Güven 74 · Tekrar 68 · Yenilik 72 → **overall 77**

**`ext_03`** · F5 (5-pt, frequency) · horizon *ay* · depth 3 · karışık · stages D N E · long-distance E · evidence B · cadence: rotation, only if both partners opted in to money and family topics

> Bu ay para konusunu rahat konuşabildik.

*Why useful:* Money talk ease is a better target than money level; high Turkish salience (hayat pahalılığı).  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 68 · Sohbet 74 · İçgörü 80 · Doğal 92 · Güven 72 · Tekrar 66 · Yenilik 70 → **overall 75**

**`ext_07`** · F5 (5-pt, frequency) · horizon *ay* · depth 3 · zor · stages D N E · long-distance E · evidence B · cadence: rotation, only if both partners opted in to money and family topics

> Bu ay ailemin beklentileriyle bizim isteklerimiz arasında sıkışmış hissettim.

*Why useful:* The Turkish-specific item: it names the sandwich position many couples have and rarely voice.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 68 · Sohbet 78 · İçgörü 84 · Doğal 94 · Güven 70 · Tekrar 66 · Yenilik 78 → **overall 77**

### Digital presence — evidence B: Roberts & David 2016 (*)

**`dig_01`** · F5 (5-pt, frequency) · horizon *ay* · depth 2 · karışık · stages T · long-distance U · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay birlikteyken telefonlar bizi bölmedi.

*Why useful:* Partner phone distraction is a measurable correlate of satisfaction and it is easy to talk about.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 68 · Sohbet 80 · İçgörü 70 · Doğal 92 · Güven 94 · Tekrar 72 · Yenilik 68 → **overall 80**

### Meaning and shared plans — evidence B: stanley_2006, agnew_1998

**`fut_01`** · F5 (5-pt, frequency) · horizon *ay* · depth 2 · olumlu · stages D N E · long-distance U · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay geleceğe dair ortak bir hayal ya da plan konuştuk.

*Why useful:* Shared future talk is a leading sign of "deciding, not sliding".  
*Follow-up (cap):* "Bunu bir daha nasıl yaşayabiliriz?"  
*Scores:* Bilim 70 · Sohbet 80 · İçgörü 76 · Doğal 84 · Güven 86 · Tekrar 64 · Yenilik 58 → **overall 76**

**`fut_04`** · C (choice) · horizon *ay* · depth 3 · karışık · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Şu an ilişkimizde en çok neye ihtiyaç var?
> · Daha çok netlik  · Daha çok eğlence  · Daha çok sakinlik  · Daha çok cesaret  · Şu an iyi

*Why useful:* A forward-looking *need* choice; the "şu an iyi" option prevents manufactured problems.  
*Follow-up (act):* "Önümüzdeki ay bunun için küçük bir adım ne olabilir?"  
*Scores:* Bilim 68 · Sohbet 84 · İçgörü 78 · Doğal 84 · Güven 84 · Tekrar 68 · Yenilik 68 → **overall 78**

**`fut_07`** · O (open) · horizon *genel* · depth 4 · karışık · stages D N E · long-distance U · evidence B · cadence: months 3, 6, 9, 12 only

> Üç ay önceki halimizle şimdiki halimiz arasında ne değişti?

*Why useful:* Quarterly "then vs now": the one item allowed to look back; only shown in months 3, 6, 9, 12.  
*Follow-up (cur):* "Bunu biraz anlatır mısın?"  
*Scores:* Bilim 70 · Sohbet 86 · İçgörü 82 · Doğal 82 · Güven 80 · Tekrar 64 · Yenilik 72 → **overall 78**

### Play and humour — evidence B: aune_2002, proyer_2019

**`ply_02`** · O (open) · horizon *ay* · depth 1 · olumlu · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay bizi en çok güldüren şey neydi?

*Why useful:* Play in couples predicts satisfaction; this surfaces the in-joke that goes on the postcard.  
*Follow-up (cap):* "Bunu bir daha nasıl yaşayabiliriz?"  
*Scores:* Bilim 64 · Sohbet 84 · İçgörü 50 · Doğal 96 · Güven 98 · Tekrar 76 · Yenilik 52 → **overall 78**

### Open reflection and closure — evidence B: Slatcher & Pennebaker 2006 (*); reis_2010

**`opn_01`** · W (one word) · horizon *ay* · depth 2 · karışık · stages T · long-distance E · evidence B · cadence: every month

> Bu ayı tek kelimeyle anlat.

*Why useful:* Single word: lowest effort, highest postcard value, and an easy reveal.  
*Follow-up (cur):* "Bunu biraz anlatır mısın?"  
*Scores:* Bilim 62 · Sohbet 94 · İçgörü 72 · Doğal 90 · Güven 90 · Tekrar 90 · Yenilik 50 → **overall 81**

**`opn_02`** · O (open) · horizon *ay* · depth 1 · olumlu · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ayın en güzel anı neydi?

*Why useful:* Positive peak recall (savouring) before any hard item sets the emotional tone.  
*Follow-up (cap):* "Bunu bir daha nasıl yaşayabiliriz?"  
*Scores:* Bilim 64 · Sohbet 90 · İçgörü 68 · Doğal 90 · Güven 92 · Tekrar 88 · Yenilik 50 → **overall 80**

**`opn_04`** · O (open) · horizon *ay* · depth 2 · olumlu · stages T · long-distance E · evidence B · cadence: rotation: an item returns after ≥ 4 months

> Bu ay hakkımızda öğrendiğin yeni bir şey?

*Why useful:* Curiosity at the couple level; works in month 1 and month 36.  
*Follow-up (cur):* "Bunu biraz anlatır mısın?"  
*Scores:* Bilim 64 · Sohbet 90 · İçgörü 72 · Doğal 86 · Güven 90 · Tekrar 86 · Yenilik 54 → **overall 80**

**`opn_12`** · R (request/offer) · horizon *ileri* · depth 3 · karışık · stages T · long-distance E · evidence B · cadence: every month, after the conversation

> Önümüzdeki ay {partner}'den küçük bir isteğim: …

*Why useful:* The "İste" step made explicit: a small, specific request is the unit that turns insight into change.  
*Follow-up (act):* "Önümüzdeki ay bunun için küçük bir adım ne olabilir?"  
*Scores:* Bilim 64 · Sohbet 94 · İçgörü 76 · Doğal 86 · Güven 86 · Tekrar 90 · Yenilik 56 → **overall 81**

**`opn_13`** · R (request/offer) · horizon *ileri* · depth 2 · olumlu · stages T · long-distance E · evidence B · cadence: every month, after the conversation

> Önümüzdeki ay {partner} için yapmak istediğim küçük bir şey: …

*Why useful:* The mirror of opn_12; the pair becomes the postcard's promise and, with consent, feeds a Küçük jest.  
*Follow-up (act):* "Önümüzdeki ay bunun için küçük bir adım ne olabilir?"  
*Scores:* Bilim 62 · Sohbet 90 · İçgörü 70 · Doğal 86 · Güven 92 · Tekrar 90 · Yenilik 56 → **overall 80**

### Private safety (never revealed) — evidence n/a: WHO IPV guidance (safety routing, not measurement)

**`prv_01`** · P (private) · horizon *ay* · depth 3 · zor · stages T · long-distance E · evidence n/a · cadence: every month, constant last screen, skippable

> Bu ay ilişkimizde beni rahatsız eden ama burada paylaşmak istemediğim bir şey oldu.
> · Evet  · Hayır  · Şimdi söylemek istemiyorum

*Why useful:* Private-only valve. "Evet" opens a resource card; the answer never reaches the partner.  
*Follow-up (none):* "Yok (özel; asla açılmaz)"  
*Scores:* Bilim 60 · Sohbet n/a · İçgörü 76 · Doğal 72 · Güven 86 · Tekrar 60 · Yenilik 40 → **overall 68**

**`prv_02`** · P (private) · horizon *ay* · depth 4 · zor · stages T · long-distance E · evidence n/a · cadence: every month, constant last screen, skippable

> Bu ay bir konuda "hayır" diyemediğim ya da baskı hissettiğim bir an oldu.
> · Evet  · Hayır  · Şimdi söylemek istemiyorum

*Why useful:* Pressure/coercion check, never revealed; routed to safety resources. Reviewed by a clinician before shipping.  
*Follow-up (none):* "Yok (özel; asla açılmaz)"  
*Scores:* Bilim 62 · Sohbet n/a · İçgörü 78 · Doğal 70 · Güven 84 · Tekrar 60 · Yenilik 40 → **overall 68**

### Stage and context — evidence B: jiang_2013 (long distance), stanley_2006

**`ctx_01`** · F5 (5-pt, frequency) · horizon *ay* · depth 2 · olumlu · stages T · long-distance E · evidence B · cadence: long-distance couples only

> Bu ay uzakta olsak da yakın hissettim.

*Why useful:* Long-distance variant: felt closeness despite distance (computer-mediated contact can raise idealisation and closeness).  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 72 · Sohbet 76 · İçgörü 70 · Doğal 86 · Güven 90 · Tekrar 62 · Yenilik 60 → **overall 76**

**`ctx_04`** · F5 (5-pt, frequency) · horizon *ay* · depth 1 · olumlu · stages Y · long-distance U · evidence B · cadence: months 1–2 only

> Bu ay seni daha iyi tanıdığımı hissettim.

*Why useful:* First-8-weeks version: knowing each other better, not "are we serious".  
*Follow-up (cap):* "Bunu bir daha nasıl yaşayabiliriz?"  
*Scores:* Bilim 72 · Sohbet 76 · İçgörü 70 · Doğal 86 · Güven 92 · Tekrar 60 · Yenilik 60 → **overall 76**

**`ctx_07`** · F5 (5-pt, frequency) · horizon *ay* · depth 3 · karışık · stages N E · long-distance E · evidence B · cadence: engaged / married couples

> Bu ay düğün / ev / aile hazırlıkları bizi birbirimize yaklaştırdı.

*Why useful:* Engaged/married variant: planning stress as a shared project, very Turkish.  
*Follow-up (val):* "Bunu duymak iyi geldi. Seni nasıl etkiledi?"  
*Scores:* Bilim 68 · Sohbet 76 · İçgörü 72 · Doğal 88 · Güven 86 · Tekrar 60 · Yenilik 66 → **overall 76**

## 5. The other 78 candidates (cut or reserved)

Cut does not mean bad: most are good items reserved for rotation expansion, a seasonal review, or a later version; the reason is given.

| ID | Wording (TR) | Type | Depth | Val. | Overall | Safety | Class | Why cut / reserved |
|---|---|---|---:|---|---:|---:|---|---|
| `rsp_01` | Bu ay hislerimi {partner}'e rahatça anlatabildim. | F5 | 2 | olumlu | 76 | 88 | redundant | Cut: close to rsp_02; kept as spare. |
| `rsp_03` | Bir şey anlatırken {partner}'in gerçekten dinlediğini hissettim. | F5 | 2 | olumlu | 75 | 82 | reserve | Cut: judges the partner; rsp_02 captures it first-person. |
| `rsp_05` | Bu ay kendimi olduğum gibi kabul edilmiş hissettim. | F5 | 3 | olumlu | 76 | 88 | reserve | Cut: abstract; "olduğum gibi" tends to sound poster-like. |
| `rsp_06` | Bir şeyi açmak istediğimde bunun için uygun bir an bulabildim. | F5 | 2 | olumlu | 77 | 88 | redundant | Cut: overlaps rsp_01. |
| `rsp_07` | Bu ay ihtiyacım olduğunda {partner}'e ulaşabildiğimi hissettim. | F5 | 2 | olumlu | 77 | 88 | reserve | Cut: accessibility is captured by rsp_04 and, for LD, ctx_01. |
| `rsp_09` | Bu ay seni gerçekten anladığı bir an oldu mu? Ne olmuştu? | O | 3 | olumlu | 78 | 90 | reserve | Cut: strong but long; kept as spare for the closure of month 3. |
| `rsp_10` | Bu ay anlatmak isteyip anlatamadığın bir şey var mı? (İstersen sadece bir ipucu bırak.) | O | 4 | zor | 75 | 76 | reserve | Cut for the shared pool: belongs behind a private option; good candidate for the optional "Bunu paylaşma" route. |
| `apr_02` | Bu ay {partner}'e küçük bir şey için teşekkür ettim. | F5 | 1 | olumlu | 77 | 96 | reserve | Cut: behaviour count, low insight. |
| `apr_05` | Bu ay {partner} için minnettar olduğum şey: | O | 2 | olumlu | 77 | 94 | reserve | Cut: "minnettar" is formal for Gen Z; apr_03/04 say it more naturally. |
| `apr_06` | Bu ay sevildiğimi hissettiren küçük şeyler oldu. | F5 | 2 | olumlu | 78 | 94 | redundant | Cut: duplicates apr_01. |
| `apr_07` | Bu ay beni en çok ne sevindirdi? | C | 2 | olumlu | 79 | 94 | redundant | Cut: tags are good for later personalisation, but too close to a love-language quiz. |
| `apr_08` | Bu ay takdirimi ona gösterebildim. | F5 | 2 | olumlu | 77 | 92 | reserve | Cut: self-evaluation of performance; invites guilt. |
| `tme_05` | Bu ay birlikte kahkaha attığımız anlar oldu. | F5 | 1 | olumlu | 78 | 98 | redundant | Cut: duplicates ply_01/ply_02. |
| `tme_06` | Önümüzdeki ay birlikte denemek istediğin küçük bir şey: | R | 2 | olumlu | 79 | 98 | redundant | Cut: merged into the single closure request (opn_12). |
| `tme_07` | Bu ay "ikimize ait" bir an yaşadık. | F5 | 2 | olumlu | 77 | 94 | reserve | Cut: ambiguous wording. |
| `tme_08` | Bu ay birlikte yapmadığımız ama yapsak iyi olacak bir şey: | O | 2 | olumlu | 80 | 98 | redundant | Cut: covered by opn_12. |
| `sup_02` | Bu ay {partner} stresliyken ona destek olabildiğimi hissettim. | F5 | 3 | karışık | 75 | 84 | reserve | Cut for the shared pool: performance self-rating; kept for a future "giving" rotation. |
| `sup_05` | Bu ay yükümü hafifleten bir şey yaptı. | F5 | 2 | olumlu | 76 | 88 | redundant | Cut: duplicates apr_03. |
| `sup_06` | Bu ay kendi stresimi ilişkiye yansıttığımı fark ettim. | F5 | 3 | zor | 72 | 76 | reserve | Cut: self-blame risk. |
| `sup_07` | {partner}'in bu ay en çok yorulduğunu düşündüğün zaman neydi? Ona nasıl destek olabilirdin? | O | 3 | karışık | 76 | 84 | reserve | Cut: asks for mind-reading; empathic-accuracy evidence warns against accuracy goals. |
| `sup_08` | Bu ay ikimizden biri yorgunken diğeri bunu fark edip yavaşlattı. | F5 | 2 | olumlu | 76 | 86 | reserve | Cut: double-barrelled. |
| `sup_09` | Bu ay stresli bir dönemde birbirimize nasıl davrandık? | C | 3 | karışık | 76 | 82 | reserve | Cut: reveals attribution without a next step. |
| `rep_02` | Bu ay tartışırken kendimi dinlenmiş hissettim. | F5 | 3 | karışık | 72 | 70 | redundant | Cut: similar to rep_05. |
| `rep_03` | Bu ay en çok hangi konuda gerildik? | C | 2 | zor | 74 | 68 | reserve | Cut: ext_02 covers the same ground with a more neutral phrasing. |
| `rep_04` | Bu ay bir gerginlik yaşadıysak, sana göre aslında neyle ilgiliydi? | O | 4 | zor | 72 | 62 | reserve | Cut for the pool: high yield, high flooding risk; reserve for the conversation card. |
| `rep_06` | Bir sonraki gerginlikte benden ihtiyacım olan şu: … | R | 3 | zor | 74 | 66 | reserve | Cut: powerful but belongs inside the conversation card (step "İste"). |
| `rep_07` | Bir şeyden kırıldığımda bunu söyleyebildim. | F5 | 3 | karışık | 72 | 68 | redundant | Cut: overlaps rsp_01. |
| `rep_08` | Gerginlikten sonra ilk adımı bu ay çoğunlukla kim attı? | C | 3 | zor | 71 | 60 | reserve | Cut: attributes blame. |
| `aff_02` | Bu konudaki ihtiyaçlarımı bu ay söyleyebildim. | F5 | 3 | karışık | 68 | 72 | reserve | Cut: ambiguous "bu konu". |
| `aff_04` | Bu ay yakınlığımızdan memnun kaldım. (Yalnızca ikiniz de yakınlık katmanını açtıysanız görünür.) | F5 | 3 | karışık | 68 | 66 | reserve | Gated by `allow_intimate`; never shown otherwise; kept out of the core 38 so the pool is complete without it. |
| `aff_05` | Bu ay yakınlıkta bana iyi gelen bir şey ve daha çok istediğim bir şey: (Yalnızca yakınlık katmanı açıksa.) | O | 4 | karışık | 68 | 62 | reserve | Gated; belongs with the existing consent model. |
| `aff_06` | Bu ay aramızda flört, göz kırpma, şımartma vardı. | F5 | 2 | olumlu | 69 | 76 | reserve | Cut: nice but low insight. |
| `aut_03` | Kendi arkadaşlarımla/uğraşlarımla ilgilenmem aramızda sorun olmadı. | F5 | 2 | olumlu | 70 | 84 | reserve | Cut: double negative; also brushes against monitoring themes. |
| `aut_04` | Bu ay kendin için yaptığın ve {partner}'in desteklediği bir şey var mı? | O | 2 | olumlu | 74 | 90 | reserve | Cut: strong capitalization item; first reserve for rotation. |
| `aut_05` | Bu ay {partner}'in kendi hayatını yaşamasına yer açabildim. | F5 | 2 | olumlu | 70 | 84 | reserve | Cut: self-congratulation item. |
| `aut_06` | Önümüzdeki ay kendime ayırmak istediğim zaman: … | R | 2 | olumlu | 73 | 90 | redundant | Cut: merged into the closure request. |
| `lod_02` | Bu ay ortak işlerin planını ikimiz de aklımızda tuttuk. | F5 | 3 | karışık | 76 | 80 | reserve | Cut: captures mental load but reads as jargon. |
| `lod_03` | Bu ay ev işlerini çoğunlukla kim üstlendi? | C | 2 | karışık | 75 | 76 | reserve | Cut: factual and likely to start an argument about the past. |
| `lod_04` | Bu ay üstlendiğin ve fark edilmediğini düşündüğün bir iş var mı? | O | 3 | zor | 75 | 74 | reserve | Cut: strong, but a risk of scorekeeping; reserve for later months. |
| `lod_05` | Önümüzdeki ay bir işi birlikte yapmayı ya da devretmeyi öneririm: … | R | 2 | olumlu | 75 | 82 | redundant | Cut: merged into the closure request. |
| `lod_06` | Bu ay yaptığım işlerin görüldüğünü hissettim. | F5 | 2 | karışık | 73 | 78 | redundant | Cut: duplicates apr_01. |
| `ext_01` | Bu ay ailelerimizle ilgili konularda birlikte hareket edebildik. | F5 | 3 | karışık | 74 | 72 | redundant | Cut: ext_07 says it with more recognisable pressure. |
| `ext_04` | Bu ay iş ya da okul stresi birlikte vaktimizi etkiledi. | F5 | 2 | karışık | 72 | 72 | redundant | Cut: covered by ext_02. |
| `ext_05` | Bu ay ailelerden biriyle yaşadığın ve bilmesini istediğin bir an var mı? | O | 3 | zor | 74 | 68 | redundant | Cut: mostly absorbed by ext_07. |
| `ext_06` | Bu ay {partner}'in ailesiyle ilişkimde kendimi rahat hissettim. | F5 | 3 | karışık | 73 | 70 | reserve | Cut: evaluating the partner's family aloud can wound; reserve for a later "aileler" review. |
| `ext_08` | Önümüzdeki ay para ya da aile konusunda birlikte netleştirmek istediğim bir şey: … | R | 3 | karışık | 73 | 72 | redundant | Cut: merged into the closure request. |
| `dig_02` | Bu ay akşamları en çok nerede kaybolduk? | C | 1 | karışık | 78 | 92 | redundant | Cut: fun, but duplicates dig_01 for insight. |
| `dig_03` | Bu ay {partner}'le konuşurken telefonu kenara koydum. | F5 | 2 | karışık | 75 | 88 | reserve | Cut: self-reporting a virtue. |
| `dig_04` | Bu ay gün içinde yazışmamız yeterliydi (ne az ne çok). | F5 | 1 | karışık | 77 | 92 | reserve | Cut: fine, rotates in as a LD spare. |
| `dig_05` | Bu ay ekranlar yüzünden kaçırdığın bir an oldu mu? | O | 2 | karışık | 77 | 90 | reserve | Cut: dig_01 is gentler. |
| `dig_06` | Önümüzdeki ay şu saatte telefonsuz olmak isterim: … | R | 1 | olumlu | 79 | 96 | redundant | Cut: merged into the closure request. |
| `fut_02` | Bu ay ilişkimizin nereye gittiği konusunda net hissettim. | F5 | 3 | karışık | 72 | 76 | reserve | Cut: can trigger anxiety; reserve for the quarterly review. |
| `fut_03` | Bir yıl sonra birlikte neyi kutlamak isterdin? | O | 2 | olumlu | 76 | 88 | reserve | Cut: lovely, but better as a seasonal daily prompt. |
| `fut_05` | Bu ay hayalini kurduğumuz bir şeyi ertelemek zorunda kaldık mı? Neyi? | O | 3 | karışık | 74 | 80 | reserve | Cut: heavy; kept as spare. |
| `fut_06` | Bu ay birlikte karar verdiğimiz bir şey oldu. | F5 | 2 | olumlu | 74 | 84 | reserve | Cut: low insight. |
| `fut_08` | Bu ay "biz" olarak kendimi güvende ve istikrarlı hissettim. | F5 | 3 | karışık | 72 | 82 | reserve | Cut: abstract and a likely proxy for a score. |
| `ply_01` | Bu ay birlikte saçmaladık, çok güldük. | F5 | 1 | olumlu | 76 | 98 | reserve | Cut: ply_02 gives a story, not a number. |
| `ply_03` | Bu ayın bize kalan şakası: | W | 1 | olumlu | 76 | 98 | reserve | Cut: replaced by opn_01 ("bir kelime"). |
| `ply_04` | Bu ay {partner}'le oynayacak vaktimiz oldu. | F5 | 1 | olumlu | 74 | 98 | reserve | Cut. |
| `ply_05` | Bu ay hangi ortak şey bize en iyi geldi? | C | 1 | olumlu | 77 | 100 | reserve | Cut: tme_03 is open and richer. |
| `ply_06` | Önümüzdeki ay deneyelim: … | R | 1 | olumlu | 76 | 100 | redundant | Cut: merged. |
| `opn_03` | Bu ayın en zor anı neydi? | O | 3 | zor | 77 | 78 | reserve | Cut for the standard set: shown only on request ("zor bir ay muydu?"). |
| `opn_05` | Bu ay {partner}'e söylemek isteyip söylemediğin bir şey? | O | 4 | karışık | 76 | 78 | reserve | Cut: invites unsaid grievance, too open. |
| `opn_06` | Bu ay kendim hakkında fark ettiğim şey: | O | 3 | karışık | 78 | 90 | reserve | Cut: personal growth, not relational. |
| `opn_07` | Bu ay bizi en çok neyin yakınlaştırdığını düşünüyorsun? | O | 2 | olumlu | 78 | 90 | redundant | Cut: duplicates opn_02. |
| `opn_08` | Bu ay seni şaşırtan şey: | O | 2 | karışık | 76 | 88 | reserve | Cut: vague. |
| `opn_09` | Bu ayı bir fotoğraf gibi düşün: karede kim ne yapıyor? | O | 2 | olumlu | 79 | 92 | reserve | Cut: delightful; reserved for the year review. |
| `opn_10` | Bu ayı bir şarkıyla anlat: | O | 1 | olumlu | 79 | 92 | reserve | Cut from the 38; strong share-image hook; first reserve. |
| `opn_11` | Önümüzdeki ay için tek dileğim: | R | 2 | olumlu | 78 | 90 | redundant | Cut: merged with opn_12. |
| `prv_03` | Bu ay {partner}'in yanında kendim gibi davranmakta zorlandığım zamanlar oldu. | P | 4 | zor | 66 | 80 | reserve | Cut: prv_01 covers it. |
| `prv_04` | Bu ay {partner}'den çekindiğim ya da korktuğum bir an oldu. | P | 5 | zor | 64 | 74 | reserve | Cut as a *separate* item: fear is handled inside prv_02's safety branch to avoid a sequence of alarming questions. |
| `prv_05` | Bu ay ilişkide olmama rağmen kendimi yalnız hissettim. | P | 4 | zor | 67 | 80 | reserve | Cut: valid, kept as spare for a "yalnızlık" rotation. |
| `ctx_02` | Bu ay görüşme ritmimiz bize nasıl geldi? | C | 1 | karışık | 76 | 88 | reserve | Cut from the 38: valuable LD spare. |
| `ctx_03` | Bir sonraki buluşmamızda yapmayı en çok istediğin şey: | O | 1 | olumlu | 76 | 92 | reserve | Cut: LD spare. |
| `ctx_05` | Bu ay ilişkimizde en netleşen şey: | C | 2 | karışık | 76 | 88 | reserve | Cut from the 38: new-couple spare. |
| `ctx_06` | Bu ay ilişkimizin hızı bana uygun geldi. | F5 | 2 | karışık | 76 | 88 | reserve | Cut from the 38: pace item, spare for months 2-3. |
| `ctx_08` | Bu ay rutinlerimiz bizi birbirimizden uzaklaştırmadı. | F5 | 2 | karışık | 73 | 86 | reserve | Cut: spare for married couples. |
| `ctx_09` | Aylık dönümümüzü nasıl geçirdik? | C | 1 | olumlu | 75 | 90 | reserve | Cut: a nice anniversary opener, not a review item. |

## 6. A complete fifth month (worked example; fictional couple)

**Couple.** *Defne* and *Kerem*, together since 10 July, so **November is their fifth month** ("5. ay"; months are counted from the start month). The window is the **last five days of the calendar month plus two grace days**: it opens **26 November** and closes 2 December. Dating-stage, not long-distance, both in the free plan, intimacy layer **off**, money/family opted in by both. The previous two months rotated through appreciation, repair, meaning and play, so month 5 rotates in **load** (`lod_01`).

### Step 0 — Entry (D0, 26 Nov, after the daily is done)
The "Bugünün sohbeti" card gains a second quiet line: **"Bu Ay Biz hazır — 6 dakika, ayrı ayrı."** One tap opens a one-screen explainer: *"Önce her biriniz tek başınıza cevaplar. İkiniz de bitirince yan yana açılır. Sonra telefonları bırakıp konuşursunuz."*

### Step 1 — Private reflection (8 screens, ≈ 6 min; the order never changes)

| # | Item | Defne | Kerem |
|---|---|---|---|
| 1 | `rsp_02` Bu ay anlaşıldığımı hissettim. | Sık sık | Sık sık |
| 2 | `tme_01` Birlikte geçirdiğimiz zaman kaliteliydi… | Ara sıra | Sık sık |
| 3 | `sup_01` Stresli olduğumda desteklendiğimi hissettim. | Nadiren | Sık sık |
| 4 | `apr_04` Bu ay Kerem'de / Defne'de fark edip ona hiç söylemediğin güzel bir şey ne? | "Zor bir haftada bile sabah çayımı hazırlaması." | "Bir şey çok yorucu olsa da hâlâ şaka yapabilmesi." |
| 5 | `opn_02` Bu ayın en güzel anı neydi? | "Pazar günü plansız Bursa'ya gitmemiz; arabada aynı şarkıyı açıp bağırmamız." | "Cumartesi akşamı mutfakta makarna yaparken ikimizin saçmalaması." |
| 6 | `sup_04` Bu ay seni en çok yoran şey neydi? Bunu bilmesini ister miydin? | "Sınavlar ve evdeki her şeyi hatırlamak. Evet, bilmesini isterim." | "İş yoğunluğu; şimdilik kendime saklamak istiyorum." (answers; does not share) |
| 7 | `lod_01` Ortak sorumlulukların adil dağıldığını hissettim. | Nadiren ★ *"Bunu konuşmak isterim"* | Sık sık |
| 8 | `opn_01` Bu ayı tek kelimeyle anlat. | "Yoğun" | "Tatlı" |
| – | `prv_01` Özel not (asla açılmaz) | Hayır | Hayır |

*"Neden bunu soruyoruz?" on `sup_01`:* **"Stres anında hissedilen destek, günlük hayatla ilişki kalitesini en tutarlı biçimde bağlayan deneyimlerden biri. (Kaynak: Maisel & Gable 2009; Bodenmann 2005.) Bu soru klinik bir ölçek değil, bir konuşma başlatıcıdır."**

### Step 2 — Waiting (D0 → D1)
Kerem finishes first at 22:10. Defne gets **one** neutral push inside the existing budget: *"Bu Ay Biz'de sıra sende."* (No content, no item names.) Kerem sees *"Defne ayrı ayrı dolduruyor."* Nothing else; no countdown; **no display of who finished first**.

### Step 3 — Reveal (D1, 19:40, Defne finishes)
Both phones, the existing candle-bloom ceremony. Heading: **"Bu ayı biraz farklı yaşamış olabilirsiniz."** The order of the reveal is fixed and warm-first:

1. **Kelimeniz:** *Yoğun* · *Tatlı* (large serif).
2. **Takdir** (two papers side by side): Kerem's "sabah çayı", Defne's "şaka yapabilmesi".
3. **En güzel an** (two papers).
4. **Hearts, as two vantage points** (two markers each, no numbers):
   - *Anlaşıldığımı hissettim* — both "Sık sık" → **"Burada yakın duruyorsunuz."**
   - *Birlikte zaman kaliteliydi* — Ara sıra / Sık sık → **"Burada yakın duruyorsunuz."**
   - *Stresli olduğumda desteklendim* — Nadiren / Sık sık → dotted bridge, **"Burada farklı yerlerde duruyorsunuz."** + chip *"Senin tarafında nasıldı?"*
   - *Ortak sorumluluklar adil dağıldı* — Nadiren / Sık sık → dotted bridge, **"Burada farklı yerlerde duruyorsunuz."** + Defne's ★.
5. **Dışarıdan yoran şey:** Defne's answer (shared); Kerem answered but chose not to share — *nothing is shown, and nothing says Kerem skipped*.
What is **not** shown: any number, average, "uyum", red/green, "gap", "mismatch" or "area of concern", or who was "happier". A hint under the hearts reads: *"Aynı ayı iki bakıştan gördünüz."*

### Step 4 — Choose the conversation
The app proposes **two topics** by a visible rule (*"İki öneri: sizi en uzak bırakan yer ve ★ koyduğunuz şey"*): **Destek (sup_01)** and **Ortak sorumluluklar (lod_01, ★)**. They tap **Ortak sorumluluklar** (*"Siz seçin"*).

### Step 5 — The conversation (outside the app, ≈ 18 min)
One calm screen: **"Telefonları ters çevirin. Çözmek zorunda değilsiniz; sadece birbirinizi duyun."** The card: **1. Takdir** (1 dk each: *"Bu ay sende en çok … beğendim"*) → **2. Taşıdığım** (2 dk each: *"Bu ay … taşıdım; ihtiyacım …"*; the listener: *"Şunu duydum: … Doğru mu?"*) → **3. Tek bir dilek** as an if–then (*"Eğer … olursa, … yaparız."*) → *"Gerilirse 20 dakika ara verin."* One button: **Yaptık**. The app is silent. (A fictional illustration: Defne: *"Bu ay planları, hatırlatmaları, alışveriş listesini hep ben taşıdım; ihtiyacım, bunun birlikte taşınması."* Kerem: *"Şunu duydum: her şeyi aklında tutan sensin ve bu seni yoruyor. Doğru mu?"* Defne: *"Evet."*)

### Step 6 — After the conversation (D1 night)
Each partner taps **Yaptık privately**; **neither sees whether the other has**. Then:
- Wish (`opn_12`): Defne: **"Eğer pazar akşamı olursa, hafta planını 10 dakikada birlikte yapalım."** Kerem: **"Cumartesi sabahı telefonsuz kahve."**
- Offers (`opn_13`): Defne: *"Perşembe akşamı yemeği ben yapayım."* Kerem: *"Alışveriş listesini ben tutayım."*
- Optional line — Defne: *"İlk kez 'her şeyi düşünen kişi' olduğumu söyleyebildim."* (Defne **declines** to put it on the card). Kerem: *"Fark etmemişim; artık fark edeceğim."* (Kerem consents.)

### Step 7 — The Kartpostal (D1, created when **both** have tapped; appears in Biz)
**Front:** a Hilo & Selo clay vignette for November — two mugs by a rainy window. **Back:** *Kasım 2026 · 5. ay* · words **Yoğun** and **Tatlı** · *Konuştuğunuz: Ortak sorumluluklar* · *Söz: pazar akşamı 10 dakikalık hafta planı · cumartesi sabahı telefonsuz kahve* · Kerem's line (Defne's omitted by her choice). No count, no score, no streak. Built from **their original words**, not from later recollection (recalled history is biased; Karney & Coombs 2000).

### Month 6 (what the couple sees next)
The three anchors reappear. Beside each, a quiet link — **"Geçen ay nasıldı?"** — shows each person's *own* earlier marker **only on request** (one-heart changes can be noise; the Turkish CSI-4 test–retest is .71). `fut_07` (*"Üç ay önceki halimizle şimdiki halimiz arasında ne değişti?"*) joins as the quarterly look-back. The November card sits under December's in the Kartpostallarımız deck; a missed month leaves no hole.

### What this example shows
- One conversation chosen from the couple's *own* gaps; **no inference** about either partner.
- Difference and similarity are treated equally; agreement carries no prize; "two vantage points", not "mismatch".
- A private answer (Kerem's stress item) was honoured without any trace.
- The app's total footprint: ≈ 8 minutes across two phones and **one** push.
- The artifact is **their words and a promise**, nothing graded.
