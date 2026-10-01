# ATCHA: Product Synthesis

Inputs: `paired.md`, `agape.md`, `between.md` (teardowns of marketing screenshots) and `prompt.md`. This document makes decisions. Downstream design and engineering work treats it as binding unless it is explicitly revised.

**In one line:** Agapé's ritual, Paired's play and Between's sense of time, held inside one card grammar. Only two people take part, and nothing is ever scored against the relationship.

---

## 1. Product principles (adopted)

1. **Answer alone, open together.**
   - *Source:* Paired and Agapé both show the two answers side by side. Neither markets a locked or waiting state, so Agapé misses the strongest moment in this category.
   - *ATCHA:* the server enforces the mutual reveal, and the reveal is the hero interaction. Each partner opens it in their own time, so neither has to be online at the same moment.
2. **Today holds one thing.**
   - *Source:* Agapé's home is a single hero card.
   - *ATCHA:* Today is one card that moves through a state machine (§4). It can carry at most one quiet secondary line. It never shows a chip row, badge or dashboard.
3. **Waiting is play, not limbo.** *(ATCHA original)*
   - After you answer, the card offers an optional prompt: "Hilal ne yazdı, tahmin et." That prediction opens with the reveal, so time spent waiting builds curiosity instead of feeling like an empty pause.
4. **An answer starts a conversation. It is not a data point.**
   - *Source:* Paired and Agapé both use chat bubbles.
   - *ATCHA:* the two answers are set facing each other as editorial pull-quotes. Each partner can then leave one reaction and one optional short note. There is no thread.
5. **Prediction is discovery.**
   - *Source:* Paired's prediction game, minus the podium.
   - *ATCHA:* a miss is a "Sürpriz" and goes into a collection called *Keşifler* ("Discoveries"). The result leads with what you learned, not who won.
6. **Time is the spine.**
   - *Source:* Between organises everything by date.
   - *ATCHA:* one couple timeline collects revealed answers, prediction results, memories, dates and milestones automatically. It is seeded with the relationship start date, so it is never empty.
7. **Tone is labelled before content.**
   - *Source:* Agapé's category tags.
   - *ATCHA:* every prompt carries a register eyebrow: HAFİF, DERİN or FLÖRTÖZ. Flirty and sensitive packs are hidden until **both** partners opt in.
8. **Couple-only, and symmetric.**
   - *Source:* Agapé's friends-and-family graph dilutes the couple, so ATCHA rejects it.
   - *ATCHA:* there are no third parties. Every core surface either needs both partners or reveals something between them.
9. **One card grammar.**
   - *Source:* Paired's type chip followed by a title.
   - *ATCHA:* every card follows the same order: eyebrow, serif prompt, two answers, one action. This holds for the daily question, all eight game families and future packs, all rendered by the data-driven engine.
10. **Collect, don't oblige.**
    - *Source:* Between's day counter.
    - *ATCHA:* counts only go up ("Birlikte 50 soru", "812 gün"). There is no streak to break, and a missed day leaves no visible trace. The archive can be exported for free, so it is never held hostage.
11. **Describe, never diagnose.**
    - *Source:* Paired's satisfaction gauges, rejected.
    - *ATCHA:* insights only state facts about what the couple did in the app, e.g. "Bu ay en çok Gelecek hakkında konuştunuz."
12. **Written in Turkish, not translated into it.**
    - Content is authored in Turkish and covers Turkish life (bayram, aileyle sınırlar, hesabı kim öder).
    - Uppercase uses Turkish locale rules (i becomes İ).
    - No cultural caricature anywhere: visuals stay globally neutral.

## 2. Rejected patterns

| Pattern | Seen in | Why ATCHA rejects it |
|---|---|---|
| Winner podium, "X won!", per-partner scoreboard | Paired | Turns knowing each other into a contest with a loser |
| Satisfaction gauges, "strength areas", relationship-health % | Paired | Pseudo-science; a low number hurts and can be used as a weapon in a fight |
| Day-N journeys and visible streaks | Paired | Streaks in disguise; one lapse stalls both partners and creates guilt |
| Open chat, typing indicators, stickers | Between | Competes with WhatsApp. ATCHA keeps the artefacts that matter, not the message traffic |
| Paid stickers or reactions | Between | Charges for affection. ATCHA charges for depth |
| Friends, family, "daily match" | Agapé | Dilutes the couple and borrows dating-app vocabulary |
| Red unread counts, a notifications tab | Agapé, Between | Builds a checking habit. A neutral dot is the most ATCHA uses |
| Fear-framed countdowns ("N gün kaldı, unutma!") | Between | Anxiety. ATCHA frames dates as a horizon: "2. yılınıza 3 hafta" |
| Chip rows that overflow, a "More" drawer | Agapé, Between | Feature sprawl. Fewer surfaces, each with a point of view |
| Mascots, confetti, pastel tints, partner-coded colours | All three | Off-brand. Partners are told apart by **position**, never by hue |
| Paywalling conflict or communication help | Paired (inferred) | Profits from insecurity |
| Share-out buttons on private content | Agapé, Between | Breaks the privacy promise |
| Inflated social proof in onboarding | All three | Pressure, not trust |

## 3. Information architecture

**Three tabs: Bugün, Oyna, Biz** (Today, Play, Us).

- **Why not two:** if Play were folded into Today, Today would become a dashboard. "Let's play something" is the second most common intent, and it is also where premium lives.
- **Why not four or five:**
  - Memories, Dates and Insights all live on the time spine, so they belong in Us.
  - Discover is not a separate place: it is what Play is.
  - Settings is rarely visited.
  - Every extra tab adds decision cost (Hick's law) and weakens Today's claim to be the centre.

| Surface | Where it lives | How you get there |
|---|---|---|
| Daily question, today's prediction | **Bugün** hero card | Default tab on launch |
| Discover (packs, game families) | **Oyna** | Tab. Rows are grouped by register; locked packs show a quiet "Premium" eyebrow |
| Date ideas | **Oyna**, section "Birlikte yapın" | Filters (evde, ücretsiz, kısa…). Saving an idea adds it to the Biz timeline |
| Memories | **Biz**, timeline | A "+" in the Biz header; an occasional memory prompt as Today's secondary line |
| Special dates and anniversaries | **Biz** header (day count and the next milestone) plus timeline entries | Tap the milestone line |
| Insights | **Biz**, a "Bu ay" block at the top of each month in the timeline | Inline. No dashboard |
| Keşifler (prediction discoveries) | **Biz**, filter chip on the timeline | Contextual |
| Profile, Settings, partner link | The couple mark (two overlapping initials) in the top right of every tab | Opens a sheet |
| Premium | Contextual (tapping a locked pack) plus a row in Settings | **Never a tab. Never on Today's hero. Never during a reveal** |

## 4. Core daily loop

- **When it happens:**
  - A new question arrives at 09:00 in the couple's timezone.
  - The notification is neutral: "Bugünün sorusu hazır." It never contains answer content.
- **Unanswered questions:**
  - A question nobody answered moves to *Açık sorular* ("open questions") in Biz.
  - Open questions can still be answered later. They are never marked as missed.

| State | Today card | Copy tone (TR) | Notification |
|---|---|---|---|
| **0. Partner not linked yet** | Question plus "Cevapla" | "Cevabın saklanacak. Partnerin katılınca birlikte açacaksınız." | none |
| **1. Neither has answered** | Eyebrow `BUGÜN · DERİN`, serif question, black pill "Cevapla" | "Cevabın, Hilal de cevaplayana kadar gizli kalır." | "Bugünün sorusu hazır." |
| **2. You answered, partner hasn't** | Your answer is collapsed; grey placeholder lines stand in for theirs. Secondary: "Beklerken: Hilal ne yazdı, tahmin et." "Düzenle" is available until the reveal | "Cevabın hazır. Hilal de cevaplayınca ikisi birlikte açılacak." | none to you |
| **3. Partner answered, you haven't** | Partner's placeholder is filled (no content shown); pill "Cevapla" | "Hilal cevapladı. Seninki de gelince ikisi birlikte açılır." | "Hilal bugünün sorusunu cevapladı." Sent once only, with no follow-up nudge |
| **4. Both answered, reveal ready** | The card inverts (black), with a single burgundy hairline; pill "Cevapları aç" | "İkiniz de cevapladınız." | "Cevaplar açılmaya hazır." |
| **5. Revealed** | Facing pull-quotes (you on the left, partner on the right), a reaction row, an optional "Not ekle" | "Bir tepki bırak." Reactions: ♥ · "Ben de" · "Bilmiyordum" · "Konuşalım" | Partner gets: "Hilal cevapları açtı." |
| **6. Reacted** | Partner's reaction shown as small text; the day closes | "Hilal 'Bilmiyordum' dedi." then "Bugünün sayfası tamam. Yarın yeni bir soru." Secondary line: "Bir tur daha? → Oyna" | Partner gets: "Hilal bir tepki bıraktı." |

Copy rules:
- Name the partner and state what happened.
- Never use "bekliyor", "kaçırma", sad emoji, or a countdown.
- At most one "partner did something" notification per state change.
- The optional gentle reminder is off by default.

## 5. Partner Prediction

**How a round works:** 5 prompts. For each one, both partners do two things in a single pass:
- answer about themselves;
- predict what the other will answer.

Neither sees anything until both are done. The result then opens one item at a time.

**Structured answers** (choice, This-or-That, scale, ranking) are scored objectively:
- An exact match shows **Bildin**.
- On a scale, being one step away shows **Çok yakın** (half a point).
- On a ranking, you get credit for each item in the right position, shown as e.g. "3/4 sıra".
- A miss is never shown as wrong. It shows **Sürpriz**, sets the real answer large, and saves it to Keşifler.

**Free text** is judged by the person who was predicted:
- Selman sees Hilal's guess about him: "Hilal senin için bunu tahmin etti. Ne kadar yakın?" He picks **Tam isabet / Yakın / Değil**.
- Semantic similarity is only a pre-selected hint, labelled "Otomatik karşılaştırma · yaklaşık". It never counts until Selman confirms it.
- The app never derives compatibility, health or success claims from it.

**How results are framed:**
- **Headline:** "Birlikte 7/10 · 3 yeni şey öğrendiniz."
- **Per direction**, in smaller grey text: "Hilal seni 4/5 bildi · Sen Hilal'i 3/5 bildin."
- There is no winner, no crown and no ranking.

**Over time:**
- A category map of predictions, e.g. "Para'da birbirinizi iyi tanıyorsunuz; Aile'de hâlâ sürprizler var."
- Milestones such as "100. tahmininiz". The playful score only ever goes up.

## 6. Onboarding

**Target:** under 90 seconds to the first answer. Each step is one screen.

1. **Value:** one serif line, "Her gün biraz daha yakın.", plus "Başla" and "Davet kodum var".
2. **Sign in:** Apple, Google or email.
3. **Name:** first name only. A photo is optional and can be added later.
4. **Us:** relationship start date (skippable with "Sonra") and an optional long-distance toggle.
5. **Connect:** share a link or code, or enter one. The app never blocks: "Şimdilik geç" is always available.
6. **First value:** answer today's question right away (state 0). It reveals once the partner joins and answers the same question.

**Deferred:** tone preferences (including the Flörtöz opt-in) and notification permission. Both are asked right after the **first reveal**, when the value is already obvious.

**Partner-link states:**

| State | Behaviour and copy |
|---|---|
| Pending | Code valid for 7 days. Can be cancelled or regenerated. "Davetin hazır. Hilal katıldığında burada göreceksin." |
| Duplicate invite | The newest code replaces the old one, and the old one is invalidated without fuss |
| Expired, invalid or cancelled | "Bu davet artık geçerli değil. Yeni bir kod isteyebilirsin." One action |
| Already linked (you) | Joining is blocked: "Zaten bir çiftin parçasısın." Link to Settings |
| Already linked (them) | "Bu kod başka bir çifte ait." No details are disclosed |
| Joined | Signature moment (§8) |
| Unlink | Typed confirmation. The couple space becomes read-only for 30 days for both partners, with export available, and is then deleted |
| Re-linking within 30 days | Only the same two people can restore the old space |
| Any new couple | Starts empty. **Nothing ever crosses a couple boundary** |
| Account deletion | Removes that person's answers. The partner sees "Bu cevap silindi" |

## 7. Free vs Premium

One partner pays, and the whole couple gets Premium. Prices come from the store and are never hardcoded.

| Free, for ever | Premium (couple) |
|---|---|
| Daily question, reveal, reactions, note | The full pack library, including Flörtöz, Kıskançlık, Evlilik, Para (in depth) |
| A daily prediction round | Unlimited prediction and game rounds |
| Starter sets for every game family, **including İletişim** | Custom questions written for your partner |
| Full timeline and Açık sorular, never truncated | Extended insights (category maps across months, a yearly look-back) |
| Memories: unlimited text, up to 50 photos | Unlimited photos at full resolution, albums |
| Special dates, milestones, the "Bu ay" summary | Extra personalisation (question cadence, themes) |
| Date ideas (core set) and **data export** | The full date-ideas set and saved collections |

**Paywall placement:**
- The paywall appears only when someone taps locked content, or from Settings.
- It never appears before the first reveal, inside a reveal, or in a notification.

**When one partner buys:** the other sees "Hilal Premium'u ikiniz için açtı." The message carries no price and no guilt.

## 8. Signature moments

The visual rules for every moment:
- Burgundy appears only here, and only once per screen.
- Motion is one transition, never a celebration.
- One haptic tap at the peak.

- **Partner connected.**
  - The two initials slide together until they overlap, and the day count starts: "Bağlandınız. Hikâyeniz bugün başlıyor."
  - If a start date was given, the app shows "812 gün" instead.
  - The first timeline entry appears.
  - *What makes it a peak:* the pair mark forming is the brand mark itself.
- **Reveal.**
  - Placeholder lines dissolve, line by line, into the two quotes.
  - The partner's quote settles a beat later than yours.
  - There is a single hairline in burgundy and a soft haptic.
  - *What makes it a peak:* a short delay, then pure typography. The words are the reward.
- **Prediction result.**
  - Items turn over one at a time. "Bildin" gets a burgundy dot. A "Sürpriz" gets nothing, just the real answer set large.
  - The round closes on the number of discoveries, not the score.
  - *What makes it a peak:* the surprises are the climax, not the hits.
- **Milestone** ("100. gün", "Birlikte 50 soru", "1 yıl önce bugün").
  - Appears once, as Today's secondary line and as a full-width typographic entry in the timeline.
  - A large numeral, a small-caps label, and a quote from that day where one exists.
  - *What makes it a peak:* the past is quoted back to you, and nobody asks you to do anything.
