# ATCHA 1.1 — Content QC (the v112 wave: 420 items, nothing ships until it passes)

> Companion to `ATCHA_1.1_CONTENT_AUDIT.md`. Evidence tags as in `ATCHA_1.1_DEEP_RESEARCH.md` §3.3: **[S]** scientific, **[C]** cultural, **[A]** Atcha catalogue or code, **[I]** inference or editorial judgement. **No item here has had a clinician, a systemic couple therapist, a sexuality educator or a native Gen Z copy editor read it** (the experts the research names in §6.8). The three passes below are an editorial process by the author and by independent model reviewers; they raise quality, they are not expert review, and nothing in the app may say "uzman onaylı" (research §17 F4). Every row therefore keeps `review_level = 'editorial'` and no `reviewed_by`.

## 1. The numbers

| | count |
|---|---:|
| Items drafted (pass a), written to `tool/v112/content/*.txt` | **406** |
| …rewritten during drafting because the repeat check found a near-duplicate of a live question or of another new one | 16 |
| …rewritten in my own critic pass (pass b: every item re-read against the checklist: stiff phrasing, a hidden assumption, non-parallel options, an obvious "right" answer) | about 45 |
| Blind audits (pass c): items read by a fresh reviewer who saw only the item text and the checklist, chosen by the script (`--sample`) | **406 of 406** (102 + 105 + 99 + 100: a 25 % sample first, then the rest in three rounds) |
| …items the reviewers flagged | 172 (42 %) |
| …items whose final text differs from what the reviewers saw (their rewrites, adopted or adapted, plus my sweeps) | 182 of 406 (45 %) |
| …items removed | 14 |
| Items added after the audits | 28 (1 replacement red/green item, 27 top-ups that brought the bond-building topics to 10 per quick family; those 27 had their own blind audit: 16 flagged, 15 fixed, 1 replaced) |
| Final gate: a new random 25 % (98 of the 393 items then in the files, seed 2026), read blind | **16 flagged (16 %)**, all fixed; 82 clean |
| Red/green items re-judged for "genuinely debatable" after the gate found 3 of 7 one-sided | all 31 read, 8 more rewritten (11 with the gate's 3) |
| **Final** | **420 items** (406 − 14 + 28), in three migrations |

The flag rate fell from 42 % to 16 % between the first audit rounds and the final gate. What the 16 flags were: stiff or calqued Turkish (9), a red/green item with nothing to debate (3), a near-duplicate (2), a rank option whose logic did not fit its stem (1), a hidden assumption about a close family (1). The gate found **no** attachment-theory, consent or safety defect; those were found and fixed in the earlier rounds (see §4).

## 2. The checklist every item passed

Enforced by script (`python3 tool/v112/build_content.py --check`, and again on the database by `tool/v112/verify_content.mjs`):

1. Turkish only (`locales = {tr}`, `prompt` has the one key `tr`); a question is at most 140 characters (longest: 133); an option at most 48 (longest: 47); no double spaces, no placeholders (nothing like `{partner}` exists, so no suffix can attach to one), no ASCII stand-ins for ç ğ ı ö ş ü, no capital `I` where Turkish has `İ`.
2. No command: a sentence may not end in a bare imperative (*anlat, yaz, seç, sırala, düşün, paylaşın…*); a pair invitation is *"…ne dersiniz?"* or *"…ister misiniz?"*; a Kaç Kalp item is a statement, not a question.
3. No *partner* (the register is *sevgilin / sevgilim / birbirimiz*, research §6.7 and §18.4 #8), no *tahmin*, no *mutlaka / zorunda*, no self-help vocabulary (*sevgi dili, sınır ihlali, duygusal emek, toksik, red flag*).
4. Shape per game: Kaç Kalp statement with hearts; Sırala 4–5 options; either-or 2; wwyd and Ne Kadar Benziyoruz 3–5 or open text; Hangimiz Daha starts with *Hangimiz*; red/green has the fixed pair; a daily check-in carries `min // max` labels; presentation-specific shapes match the DB constraint.
5. Metadata complete and consistent: `construct` is mandatory and content-derived (no item is `empathic_accuracy`); `depth` 1–3 (D4/D5 not used, see the audit §2.5); `risk` R0, R1 from depth 3 up, never R2/R3; `target_effect` and `followup_type` from the existing vocabularies; `evidence_ids` only from the ledger (`public.evidence_sources`), and only where the item *exercises* the construct (research §18.4 #10) — the playful games (Hangimiz Daha, Bu mu O mu, Hızlı Tur, Kırmızı/Yeşil) cite nothing unless the item line says so.
6. Consent tiers: `tone = flirty` only in tier-2/3 packs and every row of a tier-2/3 pack is flirty; `sexual_communication` only in tier 2/3; tier-3 rows only in packs that need the mutual opt-in; tier-2 rows are `intensity = low`. The wave touches no pack, game, function or policy (the SQL is `insert … on conflict (id) do nothing`, asserted by the verifier).
7. No repeats: `--dups` compares every new item with every active question in every game (normalised text, similarity ≥ 0.74, shared-stem overlap, identical option sets) and with the other new items; 20 flagged pairs were read and recorded as different questions in `tool/v112/content/dups_reviewed.cfg` with the reason. The verifier repeats it on the database (exact text and stem overlap ≥ 0.8).

Judged by reading (pass b) and by the blind reviewers (pass c) — the reviewers were given exactly this and nothing else:

8. **Natural Turkish**: warm adult speech, parallel options of similar length, nominal vs verbal forms not mixed in a rank list, no calque.
9. **Culture, Turkey 2026**: nothing assumes marriage, children, a religion, a living arrangement, a gender, a salary or pay-cycle, an office job, or a close or living family; no stigma; no brand, meme or politics. Cinema, series, co-op games, coffee, music and short trips only.
10. **Attachment soundness**: invites secure-base behaviour (turning toward, responsiveness, validation, reciprocal disclosure, savouring, repair, appreciation); never a loyalty test, never a comparison with an ex, never a "right" answer that rewards itself, never a jealousy trap, never monitoring or control offered as an equal option, never a diagnosis, never a score.
11. **Safety and consent**: adult-tier items warm and non-coercive (likes first; *"bugün değil" de güzel bir cevap*), never more explicit than the existing rows.

## 3. What each construct rests on

Counts are of new items. "Sources" are ledger ids carried on the rows (they drive "Neden bu soru?"); 232 of 420 rows cite one, 188 deliberately cite none.

| construct (new items) | sources on the rows | what the evidence is, and its limit | how the items respect it |
|---|---|---|---|
| appreciation (57) | algoe_2010, gordon_2012 | everyday specific gratitude as a "booster shot"; felt appreciation predicts maintenance **[S]**; diary and correlational; forced thanks can misfire when responsiveness is low (Algoe & Zhaoyang 2016, research §5.1 #4) **[S]** | specific, small, felt-by-the-receiver wording; no thank-you quota (a "every evening you must…" red/green item was rewritten); thanks are invitations |
| capitalization (53) | gable_2004, reis_2010 | sharing good news with an active-constructive response raises well-being beyond the event **[S]**; Western samples, small-moderate effects | "tell me more" response options, "kutlamadan önce sırada ne var demeyin" (no moving the goalposts), envy-aware scenarios (*arkadaşının başarısına buruk*) **[I]** |
| repair (49) | gottman_1998 (25), fincham_2004, driver_2004 | gentle start-up and accepted repair attempts matter; forgiveness opens talk **[S]**; small samples, and the institute numbers (5:1, divorce prediction) are not safe (research §5.1 #5) | ideas only, no ratio, no prediction; items are *how I like to reconnect* (preferences, breaks, apologies), never a specific fight, never who should move first; depth 3 items are R1 |
| responsiveness (47) | laurenceau_1998, maisel_2009, feeney_2004 | closeness grows when disclosure is met with felt understanding; support helps when seen as responsive **[S]** | first-person felt experience, nothing rates the partner (research §5.5: a score would rate the partner) |
| self-disclosure (36) | collins_miller_1994, laurenceau_1998 | disclosure is liked, and closeness follows only if it is met with responsiveness **[S]**; vulnerability can backfire (Lemay & Clark 2008) | every deep item can be answered with one line (*"istersen sadece bir ipucu da yeterli"*); no pressure, depth is opt-in **[I]** |
| rituals, story, home (85) | crespo_2008, alea_2007, fiese_2002 on 49; none on 36 | meaning couples give their rituals and shared memories goes with closeness **[S]**; correlational, mostly married or cohabiting samples | meaning, not achievement; our-story items are about retelling and keeping, not quizzing facts; the 36 without a source are honest "oyun / tercih, bir iddia yok" |
| play and humour (58) | aune_2002 on 1; none on 57 | playfulness goes with satisfaction **[S]**, correlational | a "no claim" tier by design (research §17 F2): these are enjoyable, not an intervention |
| novelty, dreams (12) | aron_2000 | novel shared activity, short-term lab effect **[S]** | no long-run promise |
| curiosity (4) | aron_1997, kashdan_2004 | questions raise closeness between people who are getting to know each other **[S]**; strangers, short sessions | only 4 items: the claim does not transfer to an established couple (research §18.3) |
| sexual communication (12) | mallory_2022, montesi_2011 | quality of sexual communication goes with satisfaction (r = .43 vs .31 for frequency); open talk about sex goes with both kinds of satisfaction **[S]**; disclosing dislikes was tied to worse outcomes unless the partner was seen as responsive; **no Turkish data on sexual communication among 18–30 couples [C gap]** | likes first; "bugün değil" is a welcome answer; how a "yes" feels; the minutes after; no frequency, no counters, nothing explicit beyond the existing rows; tier 3 only behind the mutual opt-in **[I]** |
| family without villains (7) | oselemis_2024, bryant_2001 | family-of-origin functioning and in-law climate relate to marital adjustment **[S, Turkish sample for oselemis]**; the "bad kayınvalide" story is not supported nationally (TAYA / divorce reasons, research §6.1 #5) **[C]** | bilateral, support as well as friction, the person is asked what helps *them*; nobody is a villain; one-sided "sevgilinin ailesi seni sevmiyor" options do not exist |
| money (in the 15 `para` items, tagged `ev=dew_2012, papp_2009`) | dew_2012, papp_2009 | money conflicts are persistent and tense; talking early matters **[S]** | no salary, no pay-cycle, no "who earns"; helping parents is asked as *"rahatça konuşabilirim"* (a norm in Turkey: 83 % say children care for parents, research §6.3) **[C]** |
| long distance, housework (3 and 2 items) | jiang_2013, carlson_2016 | distance couples disclose more **[S]**; fair housework and satisfaction (US mixed-sex couples) **[S]** | `uzak_mesafe` rows describe closeness at a distance; none is a monitoring item; housework items ask what is felt, never who does more **[C]**: Turkish time-use gap (4h03 vs 0h58, research §6.1 #3) is a reason to ask about *noticing* rather than quotas |

## 4. What the three passes caught (the patterns, so the next wave starts better)

- **Calques and stiff Turkish** (most frequent): *"seni çarpması", "yol şarkısı", "bir iyi haber", "özrü göstermek", "yeniden yakınlaşırken", "hafif getiriyor", "ele almak", "alan tanımak", "gözle görülür biçimde hafifletiyor"* — all rewritten; the verb *özür dilemek*, *iyi bir haber*, *zaman tanımak* are the natural forms.
- **Rank lists that mix grammatical forms** (infinitives, nominal phrases, possessives in one list): every list was normalised.
- **Hidden assumptions**: a shared home (*"eve girince", "yastığının altına"*), a monthly salary (*"ay başı / ay sonu"*), an office job (*"toplantı", "terfi", "iş yerinde"*), a religious holiday (*"Bayram sofrası"* became *"Bayram ya da özel gün sofrası"*), a close family (*"Ailemin sevgisini hissederken…"*), an item that assumed the family had been kind.
- **Obvious right answers**: either-ors where one side carries the value word (*"kısa ve içten"* vs *"uzun"*, *"hemen"* vs *"doğru anı beklemek"*), options that gave the answer away (*"savunmaya geçmeden"*), red/green items nobody would call green. All rewritten into genuinely debatable pairs.
- **Scorekeeping and guilt**: *"teşekkür borçlusun"*, *"aylardır ertelediğin"*, *"aynı iyilik / karşılık"* (tit-for-tat), *"her akşam … söylemeden uyumamak"* (a quota), a who-is-better contest on a virtue (*"başkasının sevincine daha çabuk ortak olur"*), *"şakaya sığınır"* (reads as hiding).
- **Monitoring offered as an equal option** (research §17 F5): *"dönüş saatini konuşmak"*, *"fotoğraf göndermek"* as comfort, *"Birbirimizin telefonuna bakmadan da"* — removed or reframed so that trust is not defined by checking.
- **A folk belief judged with a flag** (*nazar*): rewritten to a privacy question about not announcing a partner's news.
- **Near-duplicates inside a topic** (the same idea in two games): 14 removed.

## 5. The 14 removed items

`an_ww_02` (same scenario shape as `an_ww_01`) · `ih_kk_05` (≈ `ih_kk_02`) · `ih_tt_01` (≈ `ih_dl_06`) · `ih_tt_03` ("küçük bir keyif" is the obviously warm side) · `ih_rg_01` (not debatable) · `ih_pr_01` (≈ `ih_sr_01`) · `ob_wm_05` (≈ `ob_kk_02`) · `ob_pr_03` (≈ `ob_sr_01`) · `tm_kk_04` (≈ `tm_kk_02`) · `tm_tt_09` (tit-for-tat) · `tm_ww_08` (≈ `tm_ww_04`) · `ki_kk_05` (≈ `ki_kk_04`) · `ka_dl_02` (≈ `ka_dl_03`) · `de_dl_05` (≈ `de_dl_01`). Replaced in place with a different idea under the same id: `tm_sr_05`, `il_hz_02`, `il_hz_04`, `tm_tt_11`.

## 6. Left out, or unsure

- **No expert read.** The Turkish was judged by the author and by independent model reviewers; a native Gen Z copy editor will still find taste issues (e.g. *"sevgilin"* for a married couple, who may prefer *"eşin"*; content cannot know whether a couple is married, so the neutral *"sevgilin"* is used everywhere, as in the existing rows). Sexual-communication items want the sexuality-educator read the research lists (§6.8 #4).
- **`sen` versus `siz`** — see the audit §6: `sen` for one person, `siz` for the pair.
- **Depth 4/5, R2** — none, by design.
- **Seven-language support** — none of the new rows has English, Spanish, Portuguese, German, French or Ukrainian text; they are `locales = {tr}` like the 1.1 closeness rows. If the app shows these topics to non-Turkish users, they simply do not appear for them (`content_fits`).
- **Item-level "Neden bu soru?" limits text** is the ledger's, per source; the wave does not add new sources.
- **A pack-level backlog** (the audit §6 list) and two candidate new topics (*Sofra & Sinema*, *Küçük Sürprizler*) wait for a decision, because a topic needs art.

## 7. Five samples per construct (the voice)

**Appreciation, gratitude (57)** (`appreciation`)
- `tm_kk_01` Teşekküre küçük bir ayrıntı eklenince, onu çok daha içten buluyorum.
- `tm_ww_03` Sevgilinin, arkadaşlarının yanında seni övdüğünü duydun. Ne yaparsın? — O an göz kırparım · Baş başa kalınca teşekkür ederim · Utanıp gülümserim · Sıra bana gelince ben de onu överim
- `fl_sr_04` Sevgilinin hangi hâli seni en çok çeker? — Gülerken · Düşünürken · Yemek yaparken · Hazırlanırken · Beni dinlerken
- `ka_sr_05` Sevgilinin iş hayatında seni en çok ne gururlandırır? — Emeği · Dürüstlüğü · Öğrenme isteği · Ekibine davranışı · Hayal kurması
- `tm_dl_03` Benim yaptığım küçük bir şeyin, sonradan düşününce senin için çok büyük olduğunu fark ettiğin bir an oldu mu?

**Capitalization, celebrating good news (53)** (`capitalization`)
- `ih_kk_09` Bir başarıdan sonra “sırada ne var?” sorusu gelmeden önce biraz kutlamak istiyorum.
- `ih_kk_01` Güzel bir haberimi anlatırken karşımdakinin gözlerinin parlaması, haberin kendisi kadar güzel.
- `ih_ww_05` Sevinçle anlattığın bir şeye sevgilin “güzel, tamam” deyip geçti. Ne yaparsın? — Biraz daha ayrıntı verip tekrar denerim · Akşam sakin bir anda yeniden açarım · Nasıl hissettiğimi nazikçe söylerim · Belki yorgundur diye üstelemem
- `ih_dl_01` Bu hafta seni sevindiren küçük bir şey oldu mu? Bana da anlatmak ister misin?
- `an_kk_05` Birlikte güldüğümüz bir anıyı yeniden anlatmak, onu yeniden yaşatıyor.

**Repair, closeness after tension (49)** (`repair`)
- `ob_kk_04` Bana özür dilenirken “şunu anladım” denmesi, en çok iyi gelen kısım.
- `ob_ww_06` Sevgilin tartışmayı yarıda bırakıp sessizleşti. Ne yaparsın? — Zamana ihtiyacı olduğunu düşünüp beklerim · “Ne zaman konuşmak istersin?” diye sorarım · Yanında sessizce otururum · Kısa bir not bırakırım
- `ob_sr_05` Biriniz kırıldığında konuşmaya hangi soruyla başlamak iyi gelir? — “Nasılsın?” · “Anlatmak ister misin?” · “Sana ne iyi gelir?” · “Seni dinlesem olur mu?” · “Biraz zaman ister misin?”
- `ob_dl_05` Bir kırgınlığı atlattıktan sonra aramızın eskisinden daha yakın olduğunu hissettiğin bir an var mı?
- `ob_rg_05` Gerginlikte “biraz yürüyeceğim, sonra konuşalım” deyip çıkmak.

**Responsiveness, feeling understood (47)** (`responsiveness`)
- `ob_kk_07` Tartışırken bile birbirimizin tarafında olduğumuzu hissetmek istiyorum.
- `tm_kk_07` Zor bir günün sonunda “bugün çok emek verdin” cümlesi, bana bir sarılma kadar iyi geliyor.
- `il_dl_01` Bir şey anlatırken en çok hangisi seni anlaşılmış hissettirir? — Göz teması · Sorular sorulması · Sessizce dinlenmesi · “Anlıyorum” denmesi · Sarılınması
- `ro_ww_05` Sevgilin yürürken lafın arasında bir şeyi çok sevdiğini söyledi. Ne yaparsın? — Telefonuma not alırım · Aklımda tutarım · Bir sürpriz için saklarım · “Bunu aklıma yazdım” derim
- `by_kk_04` Eve önce gelenin, diğeri gelmeden ışıkları yakıp çay demlemesi içimi ısıtıyor.

**Self-disclosure with reciprocity (36)** (`self_disclosure`)
- `de_dl_01` Son zamanlarda kimseye anlatmadığın küçük bir şey var mı? İstersen sadece bir ipucu da yeterli.
- `de_dl_04` Seni tanımak için bilinmesi iyi olan küçük bir şey var mı? Bugün birbirinize birer tane anlatmak ister misiniz?
- `pa_dl_01` Küçükken para hakkında duyduğun ve hâlâ aklında olan bir söz var mı?
- `ka_sr_03` Zor bir günde seni en çok ne yorar? — Belirsizlik · Yoğunluk · Takdir edilmemek · Sürekli bölünmek · Yalnızlık
- `ai_sr_01` Büyüdüğün yerden en çok neyi özlersin? — Sofrayı · Sesleri · Kokuları · Ortak şakaları · Yan yana sessizliği

**Rituals, shared story, shared meaning (85)** (`shared_meaning`)
- `an_sr_02` Hikâyemiz kısa bir film olsa, hangi sahneyle açılırdı? — İlk bakışımızla · Bir yolculuk sahnesiyle · Ortak bir şakamızla · Zor bir günün ortasıyla · Sıradan bir akşamla
- `be_sr_01` Bizim evde bir akşamı en güzel yapan şeyler hangileri? — Yemek yapmak · Film izlemek · Müzik dinlemek · Sohbet etmek · Oyun oynamak
- `ev_kk_02` Ortak bir hayatta bile kendime ait bir köşeye ve zamana ihtiyacım var.
- `um_kk_05` Kavuştuğumuz ilk saatlerde bir şey yapmak yerine sadece yan yana olmak istiyorum.
- `by_sr_05` Bir evi “bizim” yapan şeyler hangileri? — Ortak eşyalar · Küçük ritüeller · Birlikte yapılan yemekler · Duvardaki fotoğraflar · Birbirimizin sesi

**Play and humour (58)** (`play`)
- `eg_dl_03` Bugün birbirinize çok sevdiğiniz bir şarkıyı gönderip nedenini anlatmaya ne dersiniz? Seçtiğiniz şarkıyı buraya yazabilirsiniz.
- `be_sr_03` Birlikte yemek yaparken hangi iş sana ait olsun? — Doğramak · Karıştırmak · Sofrayı kurmak · Tadına bakıp ayarlamak · Müziği seçmek
- `fl_sr_05` Gizli bir işaret seçsek hangisi olurdu? — Bir göz kırpma · Elime hafif bir dokunuş · Kulağa kısa bir söz · Bir emoji · Belli bir şarkı
- `ob_wm_06` Hangimiz özür dilerken daha çok ayrıntıya girer?
- `ih_wm_06` Hangimiz haberi dinlerken “dur dur, baştan anlat” der?

**Dreams, novelty, the future (12)** (`self_expansion`)
- `ge_dl_01` Beş yıl sonra birlikte geçirdiğimiz sıradan bir sabah nasıl olsun isterdin?
- `eg_ww_03` Hafta sonu için planınız yok ve ikiniz de sıkıldınız. Ne yaparsın? — Bilinmeyen bir yöne giderim · Yürüyüşe çıkmayı öneririm · Yeni bir tarif denerim · Eski bir oyunu açarım
- `ih_ww_07` Sevgilin yeni öğrendiği bir şeyi sana gösteriyor: bir yemek, bir şarkı, bir hobi. Ne yaparsın? — Hemen denemek isterim · Sorular sorarım · Birlikte yapmayı öneririm · Emeğini kutlarım
- `um_kk_04` Uzaktayken kendi hayatımı yaşayıp sonra ona anlatmak bana iyi geliyor.
- `ge_rg_05` Bir hayale ancak her şey hazır olunca başlamak.

**Sexual communication, opt-in tiers (12)** (`sexual_communication`)
- `az_dl_01` Yakınlıkta seni en çok rahatlatan şey ne? Tek bir cümle yeterli.
- `yk2_dl_02` Bir “evet”in içten olduğunu hissetmeni sağlayan şey ne?
- `yk2_dl_03` “Bugün değil” dediğinde benden duymayı en çok sevdiğin karşılık ne olurdu?
- `cg2_dl_01` Bir gece için ortak bir “dur” işareti seçsek, ne olsun isterdin?
- `yk2_pr_01` Sevgiline “bugün yavaş gidelim” demek sana nasıl gelir? — Çok rahat · Biraz çekingen · İlk başta zor, sonra rahat · Henüz çok zor

**Family without villains (7)** (`family_boundaries`)
- `ky_sr_05` Sevgilinin ailesine nasıl hitap etmek seni rahat ettirir? — Adlarıyla · Anne, baba diyerek · Hanım, bey diyerek · Teyze, amca diyerek · Onların istediği şekilde
- `ai_kk_01` Ailem ne kadar yakın ya da uzak olursa olsun, kendi hayatımı kendim kurabilmek benim için önemli.
- `pa_kk_07` Ailemle ilgili bir maddi destek ya da sorumluluk söz konusu olursa, bunu sevgilimle rahatça konuşabilirim.
- `ky_pr_04` Ailelerimizden biriyle gergin bir an olursa, benim ne yapmam sana en çok iyi gelir? — Yanında durmam · Önce seni dinlemem · Konuyu yumuşatmam · Aileyle ben konuşurum
- `ky_sr_04` Kalabalık bir ziyarette sana ne iyi gelir? — Kısa bir mola · Elimi meşgul edecek bir iş · Balkonda bir nefes · Sevgilimle göz göze gelmek · Konuyu değiştiren birinin olması

**Curiosity (4, all of them)** (`curiosity`)
- `by_kk_03` Birbirimizin ev alışkanlıklarındaki küçük farklar bana sevimli geliyor.
- `ka_dl_03` Birbirinizin iş ya da okul gününü daha iyi anlamak için hangi soruları sormak isterdiniz? Bugün birini deneyebilirsiniz.
- `ev_sr_05` Ortak bir kararda hangisi seni rahatlatır? — Birlikte liste yapmak · Önce ayrı ayrı düşünüp sonra buluşmak · Küçük bir deneme yapmak · Artıları ve eksileri sesli konuşmak · Birbirimizin ne düşündüğünü önce dinlemek
- `de_hz_10` Çocukluğundan bir anı: bir koku mu, bir ses mi? — Bir koku · Bir ses

## 8. Reproduce

```
node tool/v112/dump_catalog.mjs catalog.json          # replay the chain, dump the live catalogue (ATCHA_PGLITE=…)
python3 tool/v112/build_content.py --check             # the script checks of §2
python3 tool/v112/build_content.py --dups catalog.json # repeats vs the live catalogue
python3 tool/v112/build_content.py --sample 25 2026    # a random 25 % for a blind read (item text only)
python3 tool/v112/build_content.py --dump              # every item with its effective metadata
python3 tool/v112/build_content.py                     # write the three migrations
node tool/v112/verify_content.mjs                      # the same invariants on the database, plus a 45-day, four-couple simulation
```
