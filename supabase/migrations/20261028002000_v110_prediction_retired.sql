-- Atcha HS 1.1 — guessing your partner's answer ("Tahmin Et") is gone for good.
--
-- Partner guessing was switched off for new items in 1.0.4 (add_item forces
-- allow_prediction = false and never uses the predict mode). 1.1 removes the
-- rest of it from what people can do or read:
--
--   1. Nothing can still collect a guess. Items that are still open but were
--      created before 1.0.4 stop allowing one, so submit_answer can never store
--      a new `answers.prediction` again. (judge_prediction, the verdict on a
--      free-text guess, can then only ever act on a guess stored before 1.0.4;
--      no client calls it, and it stays as it is with its RLS tests.)
--   2. Words. The retired family's title, the daily pack's description and the
--      two evidence lines about "guessing games" no longer speak of guessing.
--
-- What this migration does NOT do, on purpose: it drops nothing, rewrites no
-- answer and deletes no history. `answers.prediction`, `prediction_verdicts`,
-- `activity_items.allow_prediction` (on revealed items), the `predict` and
-- `prediction` enum values, `item_outcome`, `prediction_result` and the
-- prediction blocks of `insights` / `insights_overview` / `export_my_data`
-- stay exactly as they are: they are history, and history stays readable and
-- exportable (KVKK). Old installed apps keep working: submit_answer keeps its
-- `p_prediction` argument (they send null) and judge_prediction is untouched.
--
-- Also deliberately unchanged:
--   * the game family `predict`, "Ne Kadar Benziyoruz?": a match game (both of
--     you answer for yourselves) with an old internal name;
--   * Haftanın Sıralama Oyunu, stored as weekly kind `predict`: you put a list
--     of public things in order; nobody is asked what the other answered;
--   * Bizim Quizimiz: a memory quiz about an earlier answer, with a key;
--   * date ideas and a few questions that use the word "tahmin" for guessing a
--     taste, a film line or a first impression (tool/v110/verify_prediction_
--     retired.mjs lists them, so a new one cannot slip in unseen).
--
-- Every text edit only fires while the text is still the old one, so it never
-- overwrites a rewrite made by another migration; running it twice does nothing.
begin;

-- ─── 1. no new guess can be stored ──────────────────────────────────────────
-- Open items only: revealed items keep the flag as a record of what they were.
update public.activity_items
   set allow_prediction = false
 where allow_prediction and revealed_at is null;

-- ─── 2. words ───────────────────────────────────────────────────────────────
-- The retired family still titles old rounds in Geçmiş.
update public.game_types
   set title = title || '{"tr": "Sırayla Sorular", "en": "Taking Turns"}'::jsonb,
       subtitle = subtitle || '{"tr": "Sırayla biriniz kendini anlatır, öbürü dinler.", "en": "One of you answers about yourself in turn, the other listens."}'::jsonb
 where id = 'guess' and title ->> 'tr' = 'Tahmin Et';

-- The daily pack's one-line description named the Thursday "little guess".
update public.content_packs
   set description = description || $j${
     "tr": "Her gün başka bir bahane: bir soru, küçük bir merak, kısa bir sohbet.",
     "en": "A new reason each day: a question, a little curiosity, a short conversation.",
     "de": "Jeden Tag ein neuer Anlass: eine Frage, eine kleine Neugier, ein kurzes Gespräch.",
     "es": "Un pretexto nuevo cada día: una pregunta, una pequeña curiosidad, una charla corta.",
     "fr": "Chaque jour un nouveau prétexte : une question, une petite curiosité, une courte discussion.",
     "uk": "Щодня новий привід: питання, маленька цікавинка, коротка розмова.",
     "pt-BR": "Um motivo novo a cada dia: uma pergunta, uma pequena curiosidade, uma conversa curta."
   }$j$::jsonb
 where id = 'gunluk'
   and description ->> 'tr' = 'Her gün başka bir bahane: bir soru, küçük bir tahmin, kısa bir sohbet.';

-- Evidence: what the empathic-accuracy study says, and what it means for a
-- question that now only sets two answers side by side.
update public.evidence_sources
   set shows = shows || '{"tr": "Partnerini doğru okumak ile ilişki doyumu arasındaki bağ küçük.", "fr": "Le lien entre bien lire l’autre et la satisfaction est faible."}'::jsonb,
       limits = limits || $j${
         "tr": "Bu yüzden birbirinizi ne kadar iyi bildiğiniz bir ilişki testi değil; sorular merak için var.",
         "en": "So how well you know each other is not a relationship test; the questions are there for curiosity.",
         "de": "Wie gut ihr euch kennt, ist daher kein Beziehungstest; die Fragen sind für die Neugier da.",
         "es": "Por eso saber cuánto se conocen no es una prueba de la relación; las preguntas están para la curiosidad.",
         "fr": "Savoir à quel point on se connaît n’est donc pas un test de couple ; les questions sont là pour la curiosité.",
         "uk": "Тож те, наскільки добре ви знаєте одне одного, — не тест стосунків; питання для цікавості.",
         "pt-BR": "Por isso o quanto vocês se conhecem não é um teste do relacionamento; as perguntas existem para a curiosidade."
       }$j$::jsonb
 where id = 'sened_2017'
   and limits ->> 'tr' = 'Bu yüzden tahmin oyunları bir ilişki testi değil, merak için var.';

update public.content_set_evidence
   set applies = applies || $j${
     "tr": "Bugünün sorusu, partnerinizin ne düşündüğünü merak edip cevaplarınızı yan yana görmenizi sağlıyor.",
     "en": "Today’s question lets you wonder what your partner thinks, then see your answers side by side.",
     "de": "Die heutige Frage lässt dich gespannt sein, was dein Partner denkt, und dann beide Antworten nebeneinander sehen.",
     "es": "La pregunta de hoy te deja preguntarte qué piensa tu pareja y luego ver las respuestas lado a lado.",
     "fr": "La question du jour te laisse te demander ce que pense l’autre, puis voir vos réponses côte à côte.",
     "uk": "Сьогоднішнє питання дає змогу поцікавитися, що думає половинка, а потім побачити відповіді поруч.",
     "pt-BR": "A pergunta de hoje deixa você imaginar o que seu par pensa e depois ver as respostas lado a lado."
   }$j$::jsonb
 where set_type = 'daily_construct' and set_id = 'empathic_accuracy'
   and applies ->> 'tr' = 'Bugünün sorusu, partnerinizin ne düşündüğünü tahmin edip sonra gerçeğiyle karşılaştırmanızı sağlıyor.';

commit;
