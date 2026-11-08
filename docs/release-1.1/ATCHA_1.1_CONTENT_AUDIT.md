# ATCHA 1.1 — Content audit (the live catalogue, before and after the v112 wave)

> Written by the content workstream, 27 Oct 2026. **Method.** Every migration and the seed were replayed on PGlite (`tool/v112/dump_catalog.mjs`), so the numbers below are the real database, not a reading of the SQL: **2,378 rows, 2,373 active, 29 packs, 11 game families** before; **2,798 rows, 2,793 active** after. Evidence tags follow `ATCHA_1.1_DEEP_RESEARCH.md` §3.3: **[A]** counted in the catalogue, **[S]** scientific, **[C]** cultural, **[I]** inference or editorial judgement. Nothing here has been applied to Supabase; the three new migrations (`20261029001000`–`001200`) are files only.

## 1. Headline

| | before | after |
|---|---:|---:|
| Active questions | 2,373 | 2,793 (**+420**) |
| Pack × game combinations a couple can actually play (a full round: 5, Hızlı Tur 10) [A] | 157 | 201 (**+44**) |
| Combinations with no question at all (the `gunluk` pack is daily-only and not counted) [A] | 67 | 23 |
| Playable combinations still under 10 questions (the builder's "thin" warning) [A] | 14 | 42 |
| Packs under 60 items (the bond-stage ceiling) [A] | 7 | 0 |
| Bond-building constructs (responsiveness, appreciation, capitalization, repair, self-disclosure, curiosity, self-expansion) [A] | 731 | 989 |
| Items that cite a ledger source ("Neden bu soru?" has something honest to show) [A] | 983 | 1215 |
| …of which `play` or `shared_meaning` items with a source (was none, research F1/F2) [A] | 0 | 50 |

**How to read the "thin" line.** It went *up* (14 → 42) on purpose: 44 pack × game combinations went from nothing (a topic that offered one or two game families) to a full round, and a new combination starts at 5–9. No combination is under one full round. §6 lists the 42 that are not yet 10 deep; that list is the next wave's backlog.

## 2. Why these topics were the target [A / S / I]

1. **The best-supported constructs had the smallest packs.** `takdir_minnet` (appreciation), `iyi_haber` (capitalization) and `onarim_baglanma` (repair) held 18, 18 and 19 items and offered exactly one game family (Ne Kadar Benziyoruz?) plus six daily rows, against 150 in `eglenceli` and 162 in `gunluk` (research §17 F1, [A]). The bond stages (`ATCHA_BOND_STAGES.md`: Merak → Yakınlık → Güven → Güvenli üs → Derin bağ at 0/6/16/32/60 answered-together questions) scale down for a small topic, so a 18-item topic can never feel like a place to grow. They are now 77, 75, 78 items with seven game families each.
2. **Constructs followed the game format, not the idea** (F2): `play` 545 + `shared_meaning` 449 + `empathic_accuracy` 347 = 57 % of the bank, while capitalization was 55, appreciation 62, repair 64. The wave is 61 % bond constructs by design (the rest: rituals / shared story / home 20 %, play 14 %, family 2 %, adult-tier sexual communication 3 %); no new item is tagged `empathic_accuracy` (research §5.1 #3: weak, can hurt) and no new item asks to guess the partner.
3. **Whole topics had no game rounds.** 67 of the 224 pack × game combinations outside the daily-only `gunluk` pack were empty, among them whole families in topics couples choose on purpose (long distance, living together, money, work, family, jealousy, marriage, the future).
4. **Daily rows existed in 20 of 29 packs.** The daily pool (482) is what a free couple meets every day. Good news, appreciation and repair had only 6–7 daily rows each, and money, work and the future had none (those packs are Atcha+ and had no daily rows at all). Context packs that describe a *situation* (`uzak_mesafe`, `birlikte_yasam`, `evlilik`) got **no** daily rows on purpose: the daily question is not filtered by the couple's situation, so a long-distance line would reach a couple who live together (the existing catalogue follows the same rule: its context packs have none either).
5. **Depth stops at 3 except for 71 old rows (3 %)**; the research wants more D3 and a guided D4. The wave adds 46 D3 items and no D4/D5 on purpose: D4 needs the response chips and the guided flow that are not rendered yet (`followup_type` is stored but not shown, research §18.5), so adding D4 now would be adding risk without the scaffolding.

## 3. Items per topic (pack)

`fam` = game families a couple can play in that topic (a full round). Free/Atcha+ and the consent tier are the pack's, unchanged by this wave.

| topic | plan | tier | before | added | after | fam before → after |
|---|---|---:|---:|---:|---:|---|
| Onarım & Yeniden Bağlanma (`onarim_baglanma`) | free | 0 | 19 | 59 | 78 | 1 → 7 ★ |
| Takdir & Minnet (`takdir_minnet`) | free | 0 | 18 | 59 | 77 | 1 → 7 ★ |
| İyi Haber / Birlikte Sevinme (`iyi_haber`) | free | 0 | 18 | 57 | 75 | 1 → 7 ★ |
| Anılar (`anilar`) | free | 0 | 79 | 39 | 118 | 3 → 8 ★ |
| Flörtöz (`flortoz`) | free | 2 | 53 | 21 | 74 | 3 → 6 ★ |
| Bizim Evde (`bizim_evde`) | free | 0 | 129 | 15 | 144 | 8 → 8 |
| Derin (`derin`) | free | 0 | 109 | 15 | 124 | 6 → 7 ★ |
| Para (`para`) | Atcha+ | 0 | 59 | 15 | 74 | 5 → 7 ★ |
| Eğlenceli (`eglenceli`) | free | 0 | 150 | 14 | 164 | 8 → 8 |
| İletişim (`iletisim`) | free | 0 | 112 | 14 | 126 | 7 → 8 ★ |
| Kariyer (`kariyer`) | Atcha+ | 0 | 60 | 12 | 72 | 5 → 7 ★ |
| Birlikte Yaşam (`birlikte_yasam`) | Atcha+ | 0 | 54 | 11 | 65 | 5 → 7 ★ |
| Uzak Mesafe (`uzak_mesafe`) | Atcha+ | 0 | 66 | 11 | 77 | 6 → 8 ★ |
| Aile (`aile`) | Atcha+ | 0 | 63 | 10 | 73 | 5 → 7 ★ |
| Evlilik (`evlilik`) | Atcha+ | 0 | 57 | 10 | 67 | 4 → 6 ★ |
| Gelecek (`gelecek`) | Atcha+ | 0 | 73 | 10 | 83 | 6 → 7 ★ |
| Kıskançlık (`kiskanclik`) | Atcha+ | 0 | 61 | 10 | 71 | 5 → 7 ★ |
| Romantik (`romantik`) | free | 1 | 146 | 10 | 156 | 8 → 8 |
| Aileler & Kayınlar (`kayin_aile`) | free | 0 | 107 | 9 | 116 | 6 → 7 ★ |
| Arzu (`arzu`) | free | 3 | 60 | 6 | 66 | 8 → 8 |
| Yakınlık (`yakinlik`) | Atcha+ | 3 | 86 | 6 | 92 | 8 → 8 |
| Dokunuş (`dokunus`) | free | 1 | 100 | 4 | 104 | 8 → 8 |
| Cesur Gece (`cesur_gece`) | Atcha+ | 3 | 60 | 3 | 63 | 8 → 8 |
| Söz, Nişan, Düğün (`dugun_nisan`) | Atcha+ | 0 | 93 | · | 93 | 6 → 6 |
| Gelenekler & Değerler (`gelenek_degerler`) | Atcha+ | 0 | 98 | · | 98 | 6 → 6 |
| Günlük (`gunluk`) | free | 0 | 162 | · | 162 | 0 → 0 |
| Para & Hayat Düzeni (`para_hayat`) | Atcha+ | 0 | 105 | · | 105 | 7 → 7 |
| Sınırlar & Kıskançlık (`sinirlar`) | free | 0 | 101 | · | 101 | 6 → 6 |
| Sosyal Hayat (`sosyal_hayat`) | Atcha+ | 0 | 75 | · | 75 | 7 → 7 |

## 4. Pack × game matrix, before → after

A bold `x→y` is a combination the wave touched; `·` is empty. Daily = the one question of the day (no round).

| topic | Benz. | Kaç K. | Hızlı | Hangimiz | Bu/O | Bayrak | Sırala | Sen Olsan | Günlük |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `aile` | 20 | **0→5** | · | 10 | 13 | 10 | **0→5** | 10 | · |
| `anilar` | **18→21** | **0→10** | **0→11** | 10 | 15 | **0→5** | **0→5** | **0→5** | 36 |
| `arzu` | **6→8** | 6 | 10 | 6 | 8 | 6 | 6 | 6 | **6→10** |
| `birlikte_yasam` | 10 | **0→6** | · | 10 | 14 | 10 | **0→5** | 10 | · |
| `bizim_evde` | 14 | 10 | 15 | 10 | **14→19** | 10 | **10→15** | 14 | **20→25** |
| `cesur_gece` | 6 | 6 | 10 | 6 | 8 | 6 | 6 | 6 | **6→9** |
| `derin` | 19 | 12 | **0→10** | 10 | 17 | · | 11 | 10 | **30→35** |
| `dokunus` | 10 | 10 | 20 | 10 | 10 | 10 | 10 | 10 | **10→14** |
| `dugun_nisan` | 14 | 10 | · | 10 | 14 | 10 | · | 14 | 21 |
| `eglenceli` | 22 | 12 | 26 | 11 | 19 | 10 | **11→16** | **10→15** | **17→21** |
| `evlilik` | 22 | **0→5** | · | 10 | 15 | · | **0→5** | 10 | · |
| `flortoz` | 15 | **0→6** | · | 11 | 21 | · | **0→5** | **0→5** | **6→11** |
| `gelecek` | 18 | 10 | · | 10 | 15 | **0→5** | 10 | 10 | **0→5** |
| `gelenek_degerler` | 14 | 10 | · | 10 | 14 | 10 | · | 20 | 20 |
| `gunluk` | · | · | · | · | · | · | · | · | 162 |
| `iletisim` | 16 | 13 | **0→10** | 10 | 16 | 11 | 10 | 10 | **26→30** |
| `iyi_haber` | **12→13** | **0→10** | · | **0→10** | **0→10** | **0→5** | **0→5** | **0→10** | **6→12** |
| `kariyer` | 15 | 10 | · | 10 | 15 | **0→5** | **0→5** | 10 | **0→2** |
| `kayin_aile` | **14→18** | 13 | · | 10 | 14 | 10 | **0→5** | 20 | 26 |
| `kiskanclik` | 20 | **0→5** | · | 10 | 11 | 10 | **0→5** | 10 | · |
| `onarim_baglanma` | **12→14** | **0→10** | · | **0→10** | **0→10** | **0→6** | **0→5** | **0→10** | **7→13** |
| `para` | 16 | **0→7** | · | 10 | 13 | 10 | **0→5** | 10 | **0→3** |
| `para_hayat` | 14 | 11 | · | 10 | 14 | 10 | 10 | 14 | 22 |
| `romantik` | 21 | 12 | 20 | 10 | 17 | 10 | 11 | **10→15** | **24→29** |
| `sinirlar` | 14 | 14 | · | 10 | 14 | 10 | · | 14 | 25 |
| `sosyal_hayat` | 10 | · | 10 | 10 | 15 | 10 | 10 | 10 | · |
| `takdir_minnet` | **12→15** | **0→10** | · | **0→10** | **0→10** | **0→5** | **0→5** | **0→10** | **6→12** |
| `uzak_mesafe` | 15 | **0→6** | 10 | 10 | 11 | 10 | **0→5** | 10 | · |
| `yakinlik` | **10→12** | 10 | 10 | 10 | 10 | 10 | 10 | 10 | **6→10** |

## 5. The other cuts

**Game family** — predict: 409 → 426 · kac_kalp: 169 → 249 · hizli_tur: 131 → 162 · who_more: 244 → 274 · this_or_that: 347 → 382 · red_green: 183 → 214 · sirala: 115 → 190 · what_would_you_do: 258 → 308 · guess: 35 → 35 · daily: 482 → 553

**Format** — binary: 705 → 804 · choice: 596 → 671 · rank: 115 → 190 · scale: 274 → 361 · text: 439 → 493 · who: 244 → 274

**Construct** — appreciation: 62 → 119 · capitalization: 55 → 108 · curiosity: 132 → 136 · empathic_accuracy: 347 → 347 · family_boundaries: 117 → 124 · play: 545 → 603 · repair: 64 → 113 · responsiveness: 187 → 234 · self_disclosure: 168 → 204 · self_expansion: 63 → 75 · sexual_communication: 184 → 196 · shared_meaning: 449 → 534

**Intimacy tier (0 none · 1 closeness · 2 flirty · 3 adult, opt-in)** — 0: 1868 → 2238 · 1: 246 → 260 · 2: 53 → 74 · 3: 206 → 221

**Tone** — deep: 556 → 720 · flirty: 264 → 300 · light: 1553 → 1773

**Depth** — 1: 978 → 1212 · 2: 975 → 1115 · 3: 349 → 395 · 4: 71 → 71

**Risk** — R0: 1599 → 1958 · R1: 655 → 716 · R2: 119 → 119

Reading the table [A/I]: the wave raised `appreciation` ×1.9, `capitalization` ×2.0 and `repair` ×1.8, `self_disclosure` +36 and `responsiveness` +47; `sexual_communication` only +12 because the adult packs were already the best-served part of the bank (206 items) and the research asks for likes-first, consent-aware items, not volume (§5.1 #9).

## 6. What was decided, and what was left

### Added (420 items, three migrations)

| migration | topics | items | why |
|---|---|---:|---|
| `…001000_v112_content_bond` | Takdir & Minnet, İyi Haber, Onarım & Yeniden Bağlanma, Anılar | 214 | the three best-evidenced constructs got every game family (they had one); "our story" gets the retelling/keeping angle the first-date-heavy topic lacked |
| `…001100_v112_content_life` | Birlikte Yaşam, Uzak Mesafe, Evlilik, Aile, Aileler & Kayınlar, Gelecek, Para, Kariyer, Kıskançlık, Derin, İletişim, Bizim Evde, Eğlenceli | 156 | topics a couple chooses on purpose that had empty game families; money as a shared language, work lives without envy, in-laws as support as well as friction, trust without surveillance, reciprocal disclosure, films / series / co-op games / coffee / music / short trips |
| `…001200_v112_content_closeness` | Flörtöz, Romantik, Dokunuş, Arzu, Yakınlık, Cesur Gece | 50 | flirty anticipation (tier 2), small surprises and touch (tier 1), consent-first adult items (tier 3: how a "yes" feels, "bugün değil", the minutes after) |

### Deliberately not done

- **No new pack.** A new topic is a new feature and needs production-quality art in both themes (owner rule); that is the art workstream's call. Candidates worth a decision: *Sofra & Sinema* (cooking, series, co-op games) and *Küçük Sürprizler*. Everything was placed in an existing topic instead.
- **No D4/D5 items, no R2.** See §2.5. Every new item is R0 or R1 (R1 from depth 3), none is `empathic_accuracy`, none asks the person to guess the partner.
- **No `daily` rows for situation packs** (long distance, living together, marriage) and none for `sosyal_hayat`, `dugun_nisan`, `gelenek_degerler`, `sinirlar`, `para_hayat` (already 20+ each).
- **No Hızlı Tur rounds** except where a topic had none and the idea is binary by nature (Anılar, Derin, İletişim): ten fast either-ors need ten genuinely different binary ideas; padding them is how repeats start.
- **No brand, meme, politics or current-event reference.** References are timeless: cinema, series, co-op games, coffee, trips, music.

### Still thin after the wave (backlog for a second wave; all can already play one round)

`aile`/Kaç Kalp? 5, `aile`/Sırala 5, `anilar`/Kırmızı/Yeşil Bayrak 5, `anilar`/Sen Olsan Ne Yapardın? 5, `anilar`/Sırala 5, `arzu`/Bu mu, O mu? 8, `arzu`/Hangimiz Daha…? 6, `arzu`/Kaç Kalp? 6, `arzu`/Kırmızı/Yeşil Bayrak 6, `arzu`/Ne Kadar Benziyoruz? 8, `arzu`/Sen Olsan Ne Yapardın? 6, `arzu`/Sırala 6, `birlikte_yasam`/Kaç Kalp? 6, `birlikte_yasam`/Sırala 5, `cesur_gece`/Bu mu, O mu? 8, `cesur_gece`/Hangimiz Daha…? 6, `cesur_gece`/Kaç Kalp? 6, `cesur_gece`/Kırmızı/Yeşil Bayrak 6, `cesur_gece`/Ne Kadar Benziyoruz? 6, `cesur_gece`/Sen Olsan Ne Yapardın? 6, `cesur_gece`/Sırala 6, `evlilik`/Kaç Kalp? 5, `evlilik`/Sırala 5, `flortoz`/Kaç Kalp? 6, `flortoz`/Sen Olsan Ne Yapardın? 5, `flortoz`/Sırala 5, `gelecek`/Kırmızı/Yeşil Bayrak 5, `iyi_haber`/Kırmızı/Yeşil Bayrak 5, `iyi_haber`/Sırala 5, `kariyer`/Kırmızı/Yeşil Bayrak 5, `kariyer`/Sırala 5, `kayin_aile`/Sırala 5, `kiskanclik`/Kaç Kalp? 5, `kiskanclik`/Sırala 5, `onarim_baglanma`/Kırmızı/Yeşil Bayrak 6, `onarim_baglanma`/Sırala 5, `para`/Kaç Kalp? 7, `para`/Sırala 5, `takdir_minnet`/Kırmızı/Yeşil Bayrak 5, `takdir_minnet`/Sırala 5, `uzak_mesafe`/Kaç Kalp? 6, `uzak_mesafe`/Sırala 5.

The adult packs (`arzu`, `cesur_gece`) are 6–8 per family by design of the 1.0.9 build; they were not padded.

### One judgement call to confirm

The brief says "siz register"; the research (§6.7: "formal *siz* feels like a bank or a survey"), the 1.1 design direction and the existing single-answer questions all use warm **sen**. New single-answer items use **sen**; **siz/ikiniz** is used only where the app speaks to the pair (the daily "bugün birbirinize … ne dersiniz?" invitations). If *siz* everywhere was meant, it is a mechanical rewrite of the 2nd-person lines in `tool/v112/content/*.txt` and a rebuild.
