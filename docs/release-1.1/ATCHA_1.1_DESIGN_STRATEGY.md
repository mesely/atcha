# Atcha 1.1 — Design strategy (long form, for review)

> **CONCEPT — NOT IMPLEMENTED.** A research deliverable. No design token, component, asset, string or screen in the app was created or changed. The scored audits that motivate this strategy are in `ATCHA_1.1_DEEP_RESEARCH.md` §10–§16; this file adds specifications the master document only summarises. Figma frames for the monthly review (M1–M11) are in the research file linked in §9 of this document.

## 1. Where the design stands (one paragraph)

Atcha has a recognisable identity (wine canvas, ivory paper, Fraunces serif for felt words, the clay pair Hilo & Selo, a lit-edge nav capsule) and, on pure visual design, is **in the same band as Paired** (weighted 76.8 vs 69.4, ranges 69–83 vs 62–76; §10.3 of the master). It is **ahead** on identity, warmth, labelling, typography and restraint; **behind** on colour coding (the semantic hues exist on section rules and medallion tints but not on papers, rows or result headers), IA simplicity (nine sections on Keşfet; Biz is a hub) and the absence of any **accumulating artefact**. The 1.1 design job is to add **memory** and **meaning**, not to restyle.

## 2. Principles (extended)

1. **One focal object per screen.** One question, one choice, one button per step of the monthly review.
2. **Warm first, honest always.** Appreciation and good news precede difficulty; no screen implies a verdict; no screen ends on an unresolved difficulty.
3. **Words over numbers.** Hearts carry frequency words with hidden numerals; the reveal shows two positions, never values.
4. **Scarce art, plentiful type.** The clay pair appears where it *acts* (the postcard, an empty state), not on every screen; the monthly flow is mostly type, paper and light.
5. **Colour is a place.** `AtchaHue` extends from rules and tints to papers, rows and result headers — always with a word or shape (never colour alone).
6. **Calm motion.** The existing 1 s reveal stagger and candle bloom stay; no confetti, no count-ups, no speed rewards; reduced motion jumps to the end state.
7. **Leave no trace on safety screens:** no animation, no partner-visible state, a persistent *Hızlı çık*.
8. **Every new surface** passes both themes (Bordo, Güneş), seven languages, 2× text, reduced motion, and the existing contrast tests.

## 3. Token reference (from `lib/design/tokens.dart`, red/Bordo theme)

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
| Private note | calm screen, three options | – | – | **on-device only**; "Evet" → resource card |
| Waiting | full screen | – | – | no timer; no who-finished-first |
| Reveal | ceremony + scroll | Konuşmaya geç | – | warm-first order (word → appreciation → best moment → hearts → stress → ★) |
| Topic choice | two cards + "Başka bir şey" | Bunu konuşalım | – | rule shown, choice theirs |
| Conversation card | one calm screen | **Yaptık** | – | no timer; "Ne kadar sürdüyse." |
| After | wish, offer, optional line | Kartpostalımı oluştur | – | per-line consent toggles |
| Kartpostal | card (front/back) | Kaydet | Paylaş (consented lines) | typographic v0 first |

### 4.1 The two-marker line (reveal)

A horizontal track with five labelled stops (the five frequency words, small). **Filled circle = you; ring = your partner.** If the markers are ≥ 2 stops apart, a thin dotted *bridge* joins them in `champagne` and the caption reads **"Burada farklı yerlerde duruyorsunuz."** with an optional chip **"Senin tarafında nasıldı?"**; otherwise **"Burada yakın duruyorsunuz."** Equal positions are drawn **side by side, not overlapped** (the Figma concept M8 overlaps them: to be corrected). Neither state uses red/green. A line below the block reads **"Aynı ayı iki bakıştan gördünüz."** Screen-reader text: *"Sen: sık sık. Kerem: nadiren."* — **no** gap or mismatch language.

### 4.2 Motion

Reveal: the existing staged 1 s (you, then your partner, then notes) with the candle bloom and two haptics. Kartpostal appears with a **single** soft settle (transform and opacity, once). No confetti, no count-up, no shimmer. Reduced motion: end state.

### 4.3 Accessibility and localisation

2× text layouts; every choice reachable by a 48 dp target; hearts selectable by word; the two-marker line has a text equivalent; the private note and resource card are readable at 2× without scrolling the *Hızlı çık* off-screen; seven languages — **write each language natively** (the monthly items exist as Turkish first; the other six are a separate authoring task with native readers, **not** a translation job).

## 5. Micro-copy catalogue (Turkish, draft — for native-reader review)

| Key (suggested) | Turkish |
|---|---|
| `monthlyEntry` | **Bu Ay Biz hazır** — 6 dakika, ayrı ayrı. |
| `monthlyExplain1–4` | Önce her biriniz tek başınıza cevaplar. · İkiniz de bitirince yan yana açılır. · Telefonları bırakıp konuşursunuz. · Kartpostalınız hazır olur. |
| `monthlyNotClinical` | Araştırmaya dayalı bir fikir; klinik bir ölçek ya da terapi değil. |
| `monthlySkipInvisible` | İstediğin soruyu atlayabilirsin. Atlaman partnerine görünmez. |
| `monthlyWhy` | Neden bunu soruyoruz? |
| `monthlyNoShare` | Bunu paylaşma |
| `monthlyWaiting` | {partner} ayrı ayrı dolduruyor. |
| `monthlyRevealHeading` | Bu ayı biraz farklı yaşamış olabilirsiniz. |
| `monthlyClose` / `monthlyApart` | Burada yakın duruyorsunuz. / Burada farklı yerlerde duruyorsunuz. |
| `monthlyTwoViews` | Aynı ayı iki bakıştan gördünüz. |
| `monthlyYourSide` | Senin tarafında nasıldı? |
| `monthlyChoose` | Bu akşam hangisini konuşmak istersiniz? · Siz seçin. |
| `monthlyPhonesDown` | Telefonları ters çevirin. Çözmek zorunda değilsiniz; sadece birbirinizi duyun. |
| `monthlyStep1–3` | Takdir · Taşıdığım · Tek bir dilek |
| `monthlyPause` | Gerilirse 20 dakika ara verin, sonra devam edin. |
| `monthlyDone` | Yaptık · Ne kadar sürdüyse. |
| `monthlyPostcardConsent` | Kartpostala eklensin mi? |
| `monthlyPrivateLock` | Bu cevabı kimse görmez. Partnerin de. |
| `monthlyPrivateWithdraw` | Bu ayı şimdi paylaşmak istemiyorsan, cevaplarını silip bu aya katılmamış sayılabilirsin. |
| `monthlyIncomplete` | Bu ay tamamlanmadı. |
| `monthlyHeavyMonth` | Bu ay zor geçmiş olabilir. Konuşmak için sıra beklemek zorunda değilsin. |
| `monthlyLight` | Bu ay yoğunduk — 3 soruluk kısa sürüm |
| push (second partner) | Bu Ay Biz'de sıra sende. *(no names, no content)* |

## 6. Biz and the shelf

Order: **names and day count → the month's Kartpostal (or its typographic v0) → Kartpostallarımız deck → Yaklaşan → links (Geçmiş, Zaman kapsülü, Takvimimiz, Atcha+)**. The hero couple shrinks; ≈ 35% of today's first screen (empty) becomes the card. The deck stacks cards with a small rotation; tapping fans them; **there are no empty slots** — a skipped month leaves no hole. The existing monthly hearts card **leaves the week page**.

## 7. Art plan and assets

1. **Typographic Kartpostal v0** (cream paper, month in Fraunces, two words, one line) ships first.
2. **Pilot: three vignettes** (Kasım, Aralık, Ocak) in the clay language, drawn by **calendar month and season, never by outcome**.
3. If the pilot holds: 12 months × 2 themes (≈ 24 assets) + stamp variants.
4. The pair stays fixed (a man and a woman; a **brand decision to record**, with the representation consideration noted, not changed here); it *acts* in the vignette (kitchen at night, an autumn walk, a rainy window with two mugs).
5. **Never**: custom avatars, pets, mood-reactive characters, art that depends on a score.
6. **Pipeline risk:** the art depends on a browser chat model and hand keying (GrabCut + polygon hints); a monthly artefact multiplies assets. Commission the pilot **before** committing to twelve.

## 8. Bright lines (the design must never do)

No score or total; no red/green on couples; no confetti; no count-ups; no streak; no "perfect month"; no partner-visible progress comparison; no crown or lock on safety, reveal, conversation or keepsake; no animation on a safety screen; no "who finished first".

## 9. Figma

Research file: **`https://www.figma.com/design/GJpakTgk3p1Q7kDGqDkJrs`** — *Atcha 1.1 — Product & Design Research (CONCEPTS, NOT IMPLEMENTED)*. Page *B · Monthly review and Kartpostal*, section *01*, frames **M1–M11** (390 × 844, the app's real tokens, every frame ribboned "CONCEPT — NOT IMPLEMENTED"). **Not built** (Figma Starter plan: three pages and a tool-call cap that was reached): the Kartpostal frames, the Biz deck, the Year Book, the three Keşfet structures, recommendation surfaces, Küçük jest, safety and lock, the vignette system, and the decision matrices. Known mismatches in M3, M4 and M8 with the final design are listed in master §41. Pages *A* and *C* and section *02* exist as **empty placeholders**. The remaining concepts are in `concepts/ATCHA_1.1_CONCEPT_BOARD.html` (static, labelled CONCEPT — NOT IMPLEMENTED) and the alternative directions are scored on one rubric in master §41.2.

## 10. Brand, voice and characters (summary; the long form is master §15–§16)

- **Promise:** *"İkiniz için sakin, özel, dürüst bir yer."* **Principles:** warm first, honest always · say why you ask · leave the room · be specific, not clever · keep what they made.
- **Direction:** *editorial intimacy* is the **system** (layout and voice); *handcrafted intimacy* is the **signature** (clay, a lit edge), used where something *happens*; **honesty governs the tone**.
- **Voice:** native Turkish, *sevgilin* (or *eşin*), "sen" to the person and "siz" to the couple, no exclamation spam, no numbers about people. Good/bad Atcha examples are in master §15.3.
- **Characters:** two (Hilo and Selo), never a third, never a coach; photos for identity, objects where a figure would imply presence; **no custom avatars** (master §16.1, §41.2).

