# Atcha 1.1 — Design strategy (long form, for review)

> **CONCEPT — NOT IMPLEMENTED.** A research deliverable. No design token, component, asset, string or screen in the app was created or changed. The scored audits that motivate this strategy are in `ATCHA_1.1_DEEP_RESEARCH.md` §10–§16; this file adds specifications the master document only summarises. Figma frames for the monthly review (M1–M11) are in the research file linked in §9 of this document.

## 0. Owner review decisions (26 Oct 2026) — binding; these supersede the text below

The product owner reviewed the 1.1 research on 26 October 2026. Five decisions; this file was edited to match (full text: [`ATCHA_1.1_DEEP_RESEARCH.md`](ATCHA_1.1_DEEP_RESEARCH.md) §0).

1. **No KADES and no crisis-resource cards** (no 112 / ALO 183 / ŞÖNİM cards, no "Resource card" component, no "Hızlı çık" in the monthly flow).
2. **A4 removed** (safety surface and private route; the on-device private note, module M6).
3. **A5 removed** (screen lock, app-switcher blur).
4. **Atcha never commands.** No "phones down", no rules, no timers, no pause rule; every user-facing phrase is an invitation (*… ister misiniz?*, *isterseniz*, *bir an bulabilirsiniz*). The monthly conversation step is an open invitation to talk; success = both tap **Yaptık** after talking.
5. **Added design decisions.** (a) Hilo & Selo (hand-made wood-and-yarn puppets, flat chroma-key backgrounds) on every suitable screen — topics, Keşfet, Konuş, games, list rows, results, empty states, the tab bar — with hugging and kissing scenes and at least 1.0.9's asset volume (24 love scenes + 32 medallions + 2 portraits). (b) An original asset system: no Material, Phosphor or Fluent Emoji icons or objects, no stock or Flutter-ready packs, nothing that feels AI-generated; thread-line icons and paper-cut objects. (c) The visual direction **"Atölye"**: wine felt canvas, cream paper cards, stitched dashed borders, washi tape, paper-cut shadows, hue-coded tabs (saffron = Bugün, çini/teal = Keşfet, rose = Konuş, kraft = Geçmiş, nar = Biz); its scorecards are honest predictions from mock-ups, not measurements.

| | What |
|---|---|
| **Removed** | KADES; crisis-resource cards; A4 (and M6 Private note); A5; "phones down", the pause rule, timers |
| **Changed** | the monthly conversation step (open invitation); must-add five → three (A1–A3); G1 no longer coupled to A4; question bank 117 / 39 → 112 / 37; characters policy "scarce" → "on every suitable screen" |
| **Added** | Hilo & Selo on every suitable screen; an original asset system; Atölye |

Details: [`ATCHA_1.1_CHANGE_INVENTORY.md`](ATCHA_1.1_CHANGE_INVENTORY.md) · [`ATCHA_1.1_ASSET_SYSTEM.md`](ATCHA_1.1_ASSET_SYSTEM.md) · design board [`design-v2/ATCHA_1.1_DESIGN_BOARD.html`](design-v2/ATCHA_1.1_DESIGN_BOARD.html). Sections 1, 3 and 7 below describe the 1.0.9 starting point (clay pair, Bordo tokens); where they disagree with this block, this block wins.

## 1. Where the design stands (one paragraph)

Atcha has a recognisable identity (wine canvas, ivory paper, Fraunces serif for felt words, the clay pair Hilo & Selo, a lit-edge nav capsule) and, on pure visual design, is **in the same band as Paired** (weighted 76.8 vs 69.4, ranges 69–83 vs 62–76; §10.3 of the master). It is **ahead** on identity, warmth, labelling, typography and restraint; **behind** on colour coding (the semantic hues exist on section rules and medallion tints but not on papers, rows or result headers), IA simplicity (nine sections on Keşfet; Biz is a hub) and the absence of any **accumulating artefact**. The 1.1 design job is to add **memory** and **meaning**; the owner review (§0) then added the **Atölye** direction, so 1.1 also restyles.

## 2. Principles (extended)

1. **One focal object per screen.** One question, one choice, one button per step of the monthly review.
2. **Warm first, honest always.** Appreciation and good news precede difficulty; no screen implies a verdict; no screen ends on an unresolved difficulty.
3. **Words over numbers.** Hearts carry frequency words with hidden numerals; the reveal shows two positions, never values.
4. **The pair lives in the margins of every suitable screen.** Hilo & Selo appear on topics, Keşfet, Konuş, games, list rows, results, empty states and the tab bar (decision 5(a)); the monthly flow stays calm because its scenes are quiet and its type plentiful.
5. **Colour is a place.** `AtchaHue` extends from rules and tints to papers, rows and result headers — always with a word or shape (never colour alone).
6. **Calm motion.** The existing 1 s reveal stagger and candle bloom stay; no confetti, no count-ups, no speed rewards; reduced motion jumps to the end state.
7. **Invitation, never instruction** (decision 4): every user-facing sentence is an invitation (*… ister misiniz?*, *isterseniz*, *bir an bulabilirsiniz*); no rules, no timers, no instructions about phones.
8. **Every new surface** passes both themes (Bordo, Güneş), seven languages, 2× text, reduced motion, and the existing contrast tests.
9. **Original assets only** (decision 5(b)): custom thread-line icons and paper-cut objects; no Material, Phosphor or Microsoft Fluent Emoji objects, no stock or Flutter-ready asset packs, nothing that feels AI-generated.
10. **Atölye** (decision 5(c)): wine felt canvas, cream paper cards, stitched dashed borders, washi tape, paper-cut shadows; tabs hue-coded — saffron = Bugün, çini/teal = Keşfet, rose = Konuş, kraft = Geçmiş, nar = Biz. Any score given to it is a prediction from a mock-up, never a measurement.

## 3. Token reference (from `lib/design/tokens.dart`, red/Bordo theme)

> **Atölye note (decision 5(c)):** these are the 1.0.9 tokens, kept as the engineering baseline. Atölye re-skins the canvas (wine felt), the paper (cream), the borders (stitched, dashed) and the tab hues; its values live on the design board, not here.

| Role | Token | Value |
|---|---|---|
| Canvas | `worldTop / worldMid / worldBottom` | `#45102A / #3A0D22 / #2F0B19` |
| Surfaces | `wine950 … wine500` | `#270914 · #360B1A · #420F21 · #4F1329 · #661B37 · #88254A · #B4345A` |
| Text | `ivory50` · `textSecondaryOnWine` · `textTertiaryOnWine` | `#FFF8F2 · #EED6DB · #C9A6B1` |
| Accent | `rose300` · `roseDeep` · `blush100` · `champagne` · `sage` · `terracotta` | `#E5B8C0 · #A3325A · #FDE7EA · #E4C9A9 · #A9CEA7 · #F39478` |
| Paper | `onPaper` | `#2E0A19` |
| Primary action | `actionTop → actionBottom` | `#FFF3EF → #F6D2D9` (ink `wine900`) |

**Semantic hues (`AtchaHue`, dark theme):**

| Hue | ink | tint | paper | deepInk | Currently means |
|---|---|---|---|---|---|
| `daily` | `#FFEFE4` | `#55303A` | `#F5DDE3` | `#7A2042` | Today, the daily question |
| `play` | `#FF9C80` | `#5E2D2D` | `#F8DCD2` | `#A9392A` | games, quick play |
| `deep` | `#CDB4EA` | `#442A58` | `#E9DFF4` | `#5B3A83` | deep and reflective |
| `memories` | `#EEDFC9` | `#4D3B39` | `#F3EADC` | `#6B4A33` | memories (neutral beside photographs) |
| `journey` | `#AFD3BD` | `#2F4A41` | `#DFEDE1` | `#2F6A4E` | guides, growth |
| `talk` | `#F4B8CB` | `#6A2C45` | `#F8DAE5` | `#A3325A` | conversation |
| `shared` | `#E4C9A9` | `#55192F` | `#F2E5CE` | `#7A5A2A` | shared and special |

### 3.1 Proposed use of the existing hues in 1.1 (no new hue)

| Area (packs) | Hue |
|---|---|
| gunluk, romantik | `daily` |
| eglenceli, bizim_evde, sosyal_hayat | `play` |
| derin, sinirlar, kiskanclik, onarim_baglanma | `deep` |
| iletisim, takdir_minnet, iyi_haber | `talk` |
| anilar, uzak_mesafe | `memories` |
| gelecek, kariyer, para, para_hayat, birlikte_yasam | `journey` |
| kayin_aile, aile, evlilik, dugun_nisan, gelenek_degerler | `shared` |
| yakinlik, arzu, cesur_gece, flortoz | **no hue** (neutral canvas, by design: discretion) |

**Bu Ay Biz** uses `talk` for the ritual chrome (a conversation) and **`memories`/cream paper for the Kartpostal** (neutral beside the couple's photographs; never gold, never a hue tied to an outcome).

## 4. The monthly-review screen family (component spec)

| Screen | Type | Primary action | Secondary | Notes |
|---|---|---|---|---|
| Entry line | line inside the closure card | open | – | shown only after the daily is done; never replaces it |
| Explainer | full screen, 4 steps | Başlayalım | Şimdi değil | first time only; topic menu (money/family, intimacy off until both on) |
| Heart item | one question, five word-options | select → next | Atla · Bunu paylaşma · ⓘ Neden? | words, no numerals; screen reader reads "sen: sık sık" |
| Open item | paper, free text | Devam | Atla | counter 280; no autosuggest from other answers |
| One word | single field | Bitir | – | large serif |
| Waiting | full screen | – | – | no timer; no who-finished-first |
| Reveal | ceremony + scroll | Konuşalım mı? | – | warm-first order (word → appreciation → best moment → hearts → stress → ★) |
| Topic choice | two cards + "Başka bir şey" | Bunu konuşalım | – | rule shown, choice theirs |
| Conversation card | one calm screen | **Yaptık** | – | an open invitation to talk, every line an invitation; no timer; "Ne kadar sürdüyse." |
| After | wish, offer, optional line | Kartpostalımı oluştur | – | per-line consent toggles |
| Kartpostal | card (front/back) | Kaydet | Paylaş (consented lines) | typographic v0 first |

### 4.1 The two-marker line (reveal)

A horizontal track with five labelled stops (the five frequency words, small). **Filled circle = you; ring = your partner.** If the markers are ≥ 2 stops apart, a thin dotted *bridge* joins them in `champagne` and the caption reads **"Burada farklı yerlerde duruyorsunuz."** with an optional chip **"Senin tarafında nasıldı?"**; otherwise **"Burada yakın duruyorsunuz."** Equal positions are drawn **side by side, not overlapped** (the Figma concept M8 overlaps them: to be corrected). Neither state uses red/green. A line below the block reads **"Aynı ayı iki bakıştan gördünüz."** Screen-reader text: *"Sen: sık sık. Kerem: nadiren."* — **no** gap or mismatch language.

### 4.2 Motion

Reveal: the existing staged 1 s (you, then your partner, then notes) with the candle bloom and two haptics. Kartpostal appears with a **single** soft settle (transform and opacity, once). No confetti, no count-up, no shimmer. Reduced motion: end state.

### 4.3 Accessibility and localisation

2× text layouts; every choice reachable by a 48 dp target; hearts selectable by word; the two-marker line has a text equivalent; seven languages — **write each language natively** (the monthly items exist as Turkish first; the other six are a separate authoring task with native readers, **not** a translation job).

## 5. Micro-copy catalogue (Turkish, draft — for native-reader review)

| Key (suggested) | Turkish |
|---|---|
| `monthlyEntry` | **Bu Ay Biz hazır** — 6 dakika, ayrı ayrı. |
| `monthlyExplain1–4` | Önce her biriniz tek başınıza cevaplar. · İkiniz de bitirince yan yana açılır. · İsterseniz sonra birlikte konuşursunuz. · Kartpostalınız hazır olur. |
| `monthlyNotClinical` | Araştırmaya dayalı bir fikir; klinik bir ölçek ya da terapi değil. |
| `monthlySkipInvisible` | İstediğin soruyu atlayabilirsin. Atlaman partnerine görünmez. |
| `monthlyWhy` | Neden bunu soruyoruz? |
| `monthlyNoShare` | Bunu paylaşma |
| `monthlyWaiting` | {partner} ayrı ayrı dolduruyor. |
| `monthlyRevealHeading` | Bu ayı biraz farklı yaşamış olabilirsiniz. |
| `monthlyClose` / `monthlyApart` | Burada yakın duruyorsunuz. / Burada farklı yerlerde duruyorsunuz. |
| `monthlyTwoViews` | Aynı ayı iki bakıştan gördünüz. |
| `monthlyYourSide` | Senin tarafında nasıldı? |
| `monthlyChoose` | Bu akşam hangisini konuşmak istersiniz? · Seçim sizin. |
| `monthlyTalkInvite` | Hazır olduğunuzda biraz konuşmak ister misiniz? Çözmek zorunda değilsiniz. Sadece birbirinizi duyun. |
| `monthlyStep1–3` | Takdir · Taşıdığım · Tek bir dilek |
| `monthlyDone` | Yaptık · Ne kadar sürdüyse. |
| `monthlyPostcardConsent` | Kartpostala eklensin mi? |
| `monthlyLight` | Bu ay yoğunduk — 3 soruluk kısa sürüm |
| push (second partner) | Bu Ay Biz'de sıra sende. *(no names, no content)* |

*Keys for the private note, the withdrawal choice, the heavy-month line and the pause line were removed after owner review (26 Oct 2026). Every remaining line is an invitation or a plain statement; "Çözmek zorunda değilsiniz. Sadece birbirinizi duyun." is kept by the owner.*

## 6. Biz and the shelf

Order: **names and day count → the month's Kartpostal (or its typographic v0) → Kartpostallarımız deck → Yaklaşan → links (Geçmiş, Zaman kapsülü, Takvimimiz, Atcha+)**. The hero couple shrinks; ≈ 35% of today's first screen (empty) becomes the card. The deck stacks cards with a small rotation; tapping fans them; **there are no empty slots** — a skipped month leaves no hole. The existing monthly hearts card **leaves the week page**.

## 7. Art plan and assets

1. **Typographic Kartpostal v0** (cream paper, month in Fraunces, two words, one line) ships first.
2. **Pilot: three vignettes** (Kasım, Aralık, Ocak) in the Atölye wood-and-yarn language (the 1.0.9 text said "clay"), drawn by **calendar month and season, never by outcome**.
3. If the pilot holds: 12 months × 2 themes (≈ 24 assets) + stamp variants.
4. The pair stays fixed (a man and a woman; a **brand decision to record**, with the representation consideration noted, not changed here); it *acts* in the vignette (kitchen at night, an autumn walk, a rainy window with two mugs) and, by decision 5(a), appears on every suitable screen, including hugging and kissing scenes.
5. **Never**: custom avatars, pets, mood-reactive characters, art that depends on a score.
6. **Pipeline risk:** the 1.0.9 art depended on a browser chat model and hand keying (GrabCut + polygon hints); Atölye figures are drawn on flat chroma-key backgrounds so they can be cut out cleanly (`ATCHA_1.1_ASSET_SYSTEM.md`). A monthly artefact still multiplies assets: commission the pilot **before** committing to twelve.
7. **Volume and originality:** at least as many assets as 1.0.9 (24 love scenes + 32 medallions + 2 portraits); custom thread-line icons and paper-cut objects only.

## 8. Bright lines (the design must never do)

No score or total; no red/green on couples; no confetti; no count-ups; no streak; no "perfect month"; no partner-visible progress comparison; no crown or lock on safety, reveal, conversation or keepsake; no rules, timers or commands in the app's copy; no "who finished first".

## 9. Figma

Research file: **`https://www.figma.com/design/GJpakTgk3p1Q7kDGqDkJrs`** — *Atcha 1.1 — Product & Design Research (CONCEPTS, NOT IMPLEMENTED)*. Page *B · Monthly review and Kartpostal*, section *01*, frames **M1–M11** (390 × 844, the app's real tokens, every frame ribboned "CONCEPT — NOT IMPLEMENTED"). **Not built** (Figma Starter plan: three pages and a tool-call cap that was reached): the Kartpostal frames, the Biz deck, the Year Book, the three Keşfet structures, recommendation surfaces, Küçük jest, the vignette system, and the decision matrices. Known mismatches in M3, M4 and M8 with the final design are listed in master §41; M6 is retired and M9 and M10 are out of date after the owner review (26 Oct 2026). Pages *A* and *C* and section *02* exist as **empty placeholders**. The remaining concepts are in `concepts/ATCHA_1.1_CONCEPT_BOARD.html` (static, labelled CONCEPT — NOT IMPLEMENTED) and the alternative directions are scored on one rubric in master §41.2.

## 10. Brand, voice and characters (summary; the long form is master §15–§16)

- **Promise:** *"İkiniz için sakin, özel, dürüst bir yer."* **Principles:** warm first, honest always · say why you ask · make room to talk · be specific, not clever · keep what they made.
- **Direction:** *editorial intimacy* is the **system** (layout and voice); *handcrafted intimacy* is the **signature** (clay and a lit edge in 1.0.9; felt, paper and stitching in Atölye), worn on every suitable screen (decision 5(a)); **honesty governs the tone**.
- **Voice:** native Turkish, *sevgilin* (or *eşin*), "sen" to the person and "siz" to the couple, no exclamation spam, no numbers about people. Good/bad Atcha examples are in master §15.3.
- **Characters:** two (Hilo and Selo), never a third, never a coach, on every suitable screen including hugging and kissing scenes (decision 5(a)); photos for identity, objects where a figure would imply presence; **no custom avatars** (master §16.1, §41.2).

