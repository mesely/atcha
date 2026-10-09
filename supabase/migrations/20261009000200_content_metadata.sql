-- Content science and safety metadata (docs/research/deep-research-2026-10,
-- report 2: "Önerilen etiket şeması", R0–R3 risk, evidence ledger).
--
-- Every question carries what it is for (construct), how deep it goes, how
-- risky it is, and how it was reviewed, so the daily feed can keep sensitive
-- items out and the app can honestly say why a question exists. Values are
-- written by the seed / content migrations; this file only adds the columns.
-- Forward-only; no existing row changes meaning.

alter table public.questions
  add column construct text check (construct in (
    'curiosity', 'self_disclosure', 'responsiveness', 'capitalization', 'appreciation',
    'self_expansion', 'empathic_accuracy', 'repair', 'sexual_communication', 'shared_meaning',
    'family_boundaries', 'play')),
  add column depth smallint check (depth between 1 and 5),
  add column risk text check (risk in ('R0', 'R1', 'R2', 'R3')),
  add column target_effect text,
  add column cultural_tags text[] not null default '{}',
  -- Flirty items only. Medium/high intensity needs a double opt-in that does
  -- not exist yet, so such items cannot be active (constraint below).
  add column intensity text check (intensity in ('low', 'medium', 'high')),
  add column score_policy text not null default 'no_score'
    check (score_policy in ('no_score', 'playful_only')),
  add column followup_type text check (followup_type in ('curiosity', 'validate', 'capitalize', 'action', 'none')),
  add column review_level text not null default 'editorial'
    check (review_level in ('editorial', 'science', 'clinical', 'safety')),
  add column evidence_ids text[] not null default '{}',
  add column reviewed_by text,
  add column reviewed_at timestamptz,
  add column content_version integer not null default 1;

-- R3 (violence, betrayal detail, self-harm) never runs as an ordinary couple
-- exercise; bold flirty content waits for its own consent gate.
alter table public.questions
  add constraint questions_no_active_r3 check (not is_active or risk is distinct from 'R3'),
  add constraint questions_flirty_low_only check (
    not is_active or tone <> 'flirty' or coalesce(intensity, 'low') = 'low');

-- "Bu soru neden burada?": the studies a construct leans on, with what they
-- do and do not show. Readable by any signed-in user; written by migrations.
create table public.evidence_sources (
  id text primary key check (id ~ '^[a-z0-9_]{2,40}$'),
  citation text not null,
  doi text,
  url text,
  grade text not null check (grade in ('A', 'B', 'C', 'D')),
  shows jsonb not null check (shows ? 'tr'),
  limits jsonb not null check (limits ? 'tr')
);
alter table public.evidence_sources enable row level security;
create policy evidence_sources_read on public.evidence_sources for select to authenticated using (true);
grant select on public.evidence_sources to authenticated;

insert into public.evidence_sources (id, citation, doi, url, grade, shows, limits) values
  ('aron_1997', 'Aron, A. ve ark. (1997). The experimental generation of interpersonal closeness. Personality and Social Psychology Bulletin.',
   '10.1177/0146167297234003', 'https://journals.sagepub.com/doi/10.1177/0146167297234003', 'B',
   '{"tr": "Giderek kişiselleşen, karşılıklı sorular kısa sürede yakınlık hissini artırabiliyor.", "en": "Gradually more personal, mutual questions can raise closeness in a short time."}',
   '{"tr": "Yabancılarla yapılmış kısa bir deney; uzun ilişkilerde kalıcı etki göstermiyor.", "en": "A short experiment with strangers; it does not show lasting effects in long relationships."}'),
  ('collins_miller_1994', 'Collins, N. L. ve Miller, L. C. (1994). Self-disclosure and liking: a meta-analytic review. Psychological Bulletin.',
   '10.1037/0033-2909.116.3.457', 'https://pubmed.ncbi.nlm.nih.gov/7809308/', 'A',
   '{"tr": "Kendini açmak ile sevilmek arasında tutarlı bir ilişki var.", "en": "Self-disclosure and liking are consistently related."}',
   '{"tr": "İlişki doyumunu tek başına garanti etmez; nedensellik sınırlı.", "en": "It does not guarantee satisfaction on its own; causality is limited."}'),
  ('laurenceau_1998', 'Laurenceau, J.-P., Barrett, L. F. ve Pietromonaco, P. R. (1998). Intimacy as an interpersonal process. JPSP.',
   '10.1037/0022-3514.74.5.1238', 'https://pubmed.ncbi.nlm.nih.gov/9599440/', 'B',
   '{"tr": "Yakınlık, paylaşmak kadar karşı tarafın anlayışla karşılık verdiğini hissetmekle de ilgili.", "en": "Closeness depends as much on feeling understood as on sharing."}',
   '{"tr": "Günlük kayıt çalışması; bir uygulamanın etkisini ölçmüyor.", "en": "A daily-diary study; it does not measure an app''s effect."}'),
  ('gable_2004', 'Gable, S. L., Reis, H. T., Impett, E. A. ve Asher, E. R. (2004). What do you do when things go right? JPSP 87(2).',
   '10.1037/0022-3514.87.2.228', 'https://pubmed.ncbi.nlm.nih.gov/15301629/', 'B',
   '{"tr": "İyi bir haberi paylaşıp hevesli bir karşılık almak hem kişiye hem ilişkiye iyi geliyor.", "en": "Sharing good news and getting an eager response is good for the person and the relationship."}',
   '{"tr": "İlişkilendirici ve kısa süreli deneysel bulgular.", "en": "Associative and short-term experimental findings."}'),
  ('algoe_2010', 'Algoe, S. B., Gable, S. L. ve Maisel, N. C. (2010). It''s the little things: everyday gratitude. Personal Relationships 17.',
   '10.1111/j.1475-6811.2010.01273.x', 'https://onlinelibrary.wiley.com/doi/abs/10.1111/j.1475-6811.2010.01273.x', 'B',
   '{"tr": "Partnerin düşünceli bir davranışına duyulan minnet, sonraki günlerde ilişkiyi besliyor.", "en": "Gratitude for a partner''s thoughtful act feeds the relationship in the following days."}',
   '{"tr": "Birlikte yaşayan çiftlerle günlük çalışma; genellenebilirlik sınırlı.", "en": "A daily study of cohabiting couples; generalisability is limited."}'),
  ('aron_2000', 'Aron, A. ve ark. (2000). Couples'' shared participation in novel and arousing activities. JPSP 78(2).',
   '10.1037/0022-3514.78.2.273', 'https://pubmed.ncbi.nlm.nih.gov/10707334/', 'B',
   '{"tr": "Birlikte yeni ve heyecanlı şeyler yapmak ilişki kalitesiyle bağlantılı.", "en": "Doing new and exciting things together is linked to relationship quality."}',
   '{"tr": "Deneylerde etkiler kısa süreli görüldü.", "en": "Experimental effects were short-term."}'),
  ('sened_2017', 'Sened, H. ve ark. (2017). Empathic accuracy and relationship satisfaction: a meta-analytic review. Journal of Family Psychology 31(6).',
   '10.1037/fam0000320', 'https://pubmed.ncbi.nlm.nih.gov/28394141/', 'A',
   '{"tr": "Partnerini doğru tahmin etmek ile ilişki doyumu arasındaki bağ küçük.", "en": "The link between reading your partner accurately and satisfaction is small."}',
   '{"tr": "Bu yüzden tahmin oyunları bir ilişki testi değil, merak için var.", "en": "So guessing games are not a relationship test; they are there for curiosity."}'),
  ('simpson_2003', 'Simpson, J. A., Oriña, M. M. ve Ickes, W. (2003). When accuracy hurts, and when it helps. JPSP 85(5).',
   '10.1037/0022-3514.85.5.881', 'https://pubmed.ncbi.nlm.nih.gov/14599251/', 'B',
   '{"tr": "Bazı konularda partnerin her düşüncesini doğru bilmek yakınlığı azaltabiliyor.", "en": "On some topics, knowing every thought of your partner can lower closeness."}',
   '{"tr": "Kontrollü etkileşim çalışması; her bağlama genellenemez.", "en": "A controlled interaction study; it does not generalise to every context."}'),
  ('mallory_2022', 'Mallory, A. B. (2022). Dimensions of couples'' sexual communication, relationship satisfaction, and sexual satisfaction: a meta-analysis. Journal of Family Psychology 36(3).',
   '10.1037/fam0000946', 'https://doi.org/10.1037/fam0000946', 'A',
   '{"tr": "Yakınlık hakkında konuşmanın niteliği, sıklığından daha önemli.", "en": "The quality of talking about intimacy matters more than how often."}',
   '{"tr": "Korelasyonel meta-analiz; nedensellik göstermez.", "en": "A correlational meta-analysis; it does not show causality."}'),
  ('kernova_2025', 'Kernová, V. ve ark. (2025). Effectiveness of digital interventions on relationship satisfaction among couples. BMC Psychology.',
   '10.1186/s40359-025-03444-y', 'https://link.springer.com/article/10.1186/s40359-025-03444-y', 'A',
   '{"tr": "Yapılandırılmış dijital çift programları ilişki doyumunda orta-küçük bir artışla ilişkili.", "en": "Structured digital couple programmes are linked to a small-to-moderate rise in satisfaction."}',
   '{"tr": "Programlar çok farklı ve çalışmalarda yanlılık riski var; Atcha için ayrıca ölçülmedi.", "en": "Programmes differ widely and studies carry bias risk; not measured for Atcha."}'),
  ('doss_2016', 'Doss, B. D. ve ark. (2016). A randomized controlled trial of the web-based OurRelationship program. JCCP 84(4).',
   '10.1037/ccp0000063', 'https://scholars.nova.edu/en/publications/a-randomized-controlled-trial-of-the-web-based-ourrelationship-pr-4/', 'A',
   '{"tr": "Adım adım çevrimiçi bir çift programı zorlanan çiftlerde iyileşme sağladı.", "en": "A step-by-step online couple programme helped struggling couples."}',
   '{"tr": "Sekiz saatlik bir program; kısa günlük sorularla aynı şey değil.", "en": "An eight-hour programme; not the same as short daily questions."}'),
  ('oselemis_2024', 'Öselemiş, B. ve Türkdoğan, T. (2024). Kök aile işlevselliği, benlik ayrımlaşması ve ilişki doyumu. Pamukkale Üniversitesi Eğitim Fakültesi Dergisi 62.',
   '10.9779/pauefd.1427211', 'https://dergipark.org.tr/en/pub/pauefd/article/1427211', 'C',
   '{"tr": "Türkiye''de nişanlı ve yeni evli çiftlerde kök aile ilişkisi, ilişki doyumuyla bağlantılı bulundu.", "en": "In Turkish engaged and newly married people, family-of-origin functioning was linked to satisfaction."}',
   '{"tr": "Kesitsel çalışma; neden-sonuç göstermez ve ''Türk aileleri böyledir'' demez.", "en": "Cross-sectional; it shows no cause and does not say what Turkish families are like."}');
