# Atcha — Turkish-first content refresh, 4 October 2026

The catalog now contains **984 active questions, 40 guides and 100 date ideas**. The original baseline was **486 questions, 16 guides and 61 date ideas**. All baseline rows, nested options, scales, guide steps, follow-ups, pack descriptions and game labels were reviewed. Each baseline ID has an explicit final editorial decision. No schema, rotation, paywall or consent mechanism was changed.

## Research and voice

The fresh 2025–2026 public-source scan was completed before editing: [research note](content-research-2026.md). It combined Turkish research summaries and community discussions. Direct authenticated TikTok, Instagram and X feeds were unavailable, so no trend prevalence is claimed. No individual post or viral prompt was copied.

Turkish is canonical. Short spoken sentences, correct spelling and specific situations take priority over English phrasing. English follows the Turkish meaning. Imported dating labels, fake texting spellings, diagnoses and relationship scoring were avoided. The separate independent critic reviewed the whole expanded catalog and then the 81 coverage-completion additions and option changes. Repairs include incorrect Turkish casing, weak scale endpoints, repeated guide screens, speaker/answerer ambiguity, overlapping options, and semantic duplicates.

## Preserved, rewritten and retired

Strong existing openers, quick choices, memories and playful scenarios stayed intact: **441 unchanged primary items**. **32 received light edits** and **89 were rewritten**. The complete per-ID record is `tool/content/editorial_decisions_final.json`; it includes catalog metadata separately.

Rewrites address translated rhythm, vague self-help questions, repeated affection/early-message concepts, judgmental choices and assumed shared homes. Check-ins now describe the individual’s day, energy and attention instead of giving the relationship a grade. Guides use actual evenings and practical small actions instead of an imported love-language worksheet. A conversation question moved from light to deep to match its presentation contract.

Exactly one question was retired: `rg_kiskanclik_03`, a request for continuous location sharing. It remains in the seed with `is_active=false`; its ID is never reused. A new, separately identified bounded voluntary travel-location situation is eligible only as ordinary discussion, not a demand or proof of love. Every original ID remains. Existing activity and guide snapshots continue to preserve historical content through the unchanged engine.

## Expansion

**562 new primary items**: **499 questions** (140 Today + 359 games), **24 guides**, **39 date ideas**. Net growth is **561 (+99.64%)**, after retirement, bringing active primary content from **563 to 1,124**. Follow-ups are counted as subcontent: **27 → 78**, including 51 new prompts; they do not inflate the overall count.

Today gets 20 additions in each of its seven weekday formats. All formats have at least 30 free eligible items; onboarding ranks 1–14 remain the existing gentle run. Unused-first and least-recently-used rotation are preserved. More depth reduces repetition, but the actual calendar experience depends on eligibility, history and fallback selection; no guaranteed repeat-free duration is promised.

The seven game families expand independently. New pack/game combinations were completed to their actual round size instead of leaving unusable two-question shelves. Some combinations deliberately remain absent where the format does not fit the theme. The final coverage matrix is [here](content-refresh-2026-coverage.md); machine inventories provide both the before and after game × pack counts.

## Cultural themes

Added texture includes commute delays, markets and groceries, meals ordered at home, different sleep hours, subscriptions, school and deadlines, gifts and travel budgets, income differences, family invitations and boundaries, separate friends, ordinary calls across distance, photo permissions, read receipts, story sharing, old photos and ex-follow preferences. Digital affection also appears through songs, jokes and videos. These contexts sit alongside ordinary fun and curiosity; digital friction does not define the whole catalog.

Cohabitation, weddings and future parenting are framed conditionally. Nobody is assumed to have a particular gender, income, family structure, religion, city, household or wish to marry. Choices reveal preferences rather than grade maturity. Flirty questions and guides retain the existing two-person opt-in requirements and tasteful tone.

Free-access coverage: 537 questions, 14 guides, 66 date ideas. Budget-zero ideas are a separate measure: 46. Date ideas now include 30 distance-compatible activities, 39 low-budget and 15 mid-budget ideas. Activities have no invented current prices, venues or brands.

## Exact numerical report

[Full category-by-category table](content-refresh-2026-counts.md). Reproduce it with `python3 tool/content/report.py`; `before.json` is the immutable source snapshot. `content_audit_before.json`, `content_audit_after.json` and `content_refresh_report.json` contain exact counts and the final seed hash. Before-cohort edit columns use original membership; final tone totals include the one tone move.

## Five before → after examples

- **d_083**: “Bu hafta birbirimize ne kadar vakit ayırabildik?” → “Bu hafta günlerin ne kadar koşturmalı geçti?”
- **who_para_04**: “Hangimiz ay sonunu daha rahat getirir?” → “Hangimiz ay bitmeden harcama notlarına dönüp bakar?”
- **wyr_iletisim_02**: “Zor bir konuda hangisini duymayı tercih edersin?” → “Zor bir soruya cevabı ne zaman duymak istersin?”
  Before options: Acı ama dürüst bir cevap / Nazik ama biraz eksik bir cevap. After: O anki ilk düşünceyi / Biraz düşünülmüş cevabı.
- **d_030**: “Moralin bozukken benden en çok neye ihtiyacın oluyor?” → “Yoğun bir günümde sana kısa cevap verirsem nasıl haber vermemi istersin?”
- **pr_eglenceli_05**: “Yılbaşı piyangosunda büyük ikramiye sana çıksa ilk ne yaparsın?” → “Etkinliğe bilet alırken ilk neye bakarsın?”
  Before options: Kimseye söylemem, sessizce plan yaparım / Hemen bir yolculuk ayarlarım / Sevdiklerimle paylaşırım / İşten ayrılırım. After: Başlama saatine / Ulaşımına / Fiyatına / Kimlerle gideceğime.

## Ten representative additions

- **d_131**: Telefonunda bana göstermek için sakladığın son şey ne?
- **d_178**: Bugün akşam planın ne kadar belli?
- **pr_para_07**: Bir şeyin pahalı olup olmadığına karar verirken neyle karşılaştırırsın? — Önceki fiyatıyla / Ne kadar kullanacağımla / Benzer ürünlerle
- **who_eglenceli_09**: Hangimiz asansörde yanlış kata basar?
- **wyr_para_01**: Tatil bütçesinde hangisine yer açarsın? — Rahat konaklama, yakın rota / Sade konaklama, uzak rota
- **tot_para_03**: Harcama takibinde: günlük not / ay sonu özeti?
- **rg_kiskanclik_07**: Eski sevgiliyi takipte tutup hiç iletişim kurmamak.
- **wwyd_para_01**: Seçtiğiniz etkinlik bütçeni aşıyor. Ne yaparsın? — Daha uygun bir seçenek bulurum / Başka güne ertelemeyi sorarım / Bu ay başka masrafı azaltırım
- **g_arama_enerjisi**: Her arama uzun olmak zorunda değil — Uzaktayken haberleşmenin ikinizi de yormayan biçimini bulun.
- **di_dolap_menusu**: Dolaptan çıkan menü — Evdeki malzemelerden üç tanesini seçin ve onlarla bir öğün hazırlayın. Uzaktaysanız kendi dolaplarınızdaki menüleri aramada karşılaştırın.

## Validation

Catalog validation verifies all old IDs, unique IDs, bilingual JSON shape, game/option formats, scale labels, all offered full rounds, free Today coverage, guide steps, flirty pack tone eligibility, art, date facets and budget tags. SQL seed integrity checks are preserved. The old guide-count ceiling was changed to a minimum so genuine expansion is allowed; guide structural and access checks remain.

The final seed was applied twice to the dedicated `supabase_db_atcha-verification` database. Both applications passed all SQL checks and every source field matched the database in all five catalog tables. Both complete-catalog SHA-256 digests are identical: `02c5bb34a62d4e5e5de2ce59dfce74001c1b82f439ae811e91971b60c9a0e1bd`. Re-run with `python3 tool/content/verify_seed.py`. This does not reset the database or touch the user’s separate local app stack.

The semantic review combines an independent full pass, targeted concept repairs and similarity candidates. Decisions and limitations are in `duplicate_review.json`; repeated natural game frames are not automatically duplicates. The high-similarity lottery pair was rewritten into an event-ticket preference question.

Final test results and any unrelated reference failures are recorded in [verification](content-refresh-2026-verification.md). No unrelated visual references are rewritten.

## Future opportunities

- Continue growing the smaller game × pack pools beyond their first full round, using distinct situations rather than variations of wording.
- Review real usage and skip/save signals once available; no analytics text or ranking logic changed here.
- Add accessible alternatives for activities dependent on nearby transport, museums or outdoor routes.
- Repeat a native Turkish human read-through after real couples use the catalog; this pass used separate AI editorial review, not a recruited human study.
- Public social feeds have access limits, and semantic similarity tools cannot prove the absence of every conceptual overlap.

## Delivery scope

Only the seed, generated content fixture, content tools, audit JSON and content documentation belong to these checkpoints. Existing app/auth/artwork changes and their files remain in the working tree. No production database deploy is included.
