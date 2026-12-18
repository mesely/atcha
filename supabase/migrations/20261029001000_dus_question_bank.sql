-- DUS question bank — a PRIVATE study bank (not content of the couples app).
--
-- Dental-specialty-exam (DUS) questions classified for games to come: branch,
-- topic, question type, skill and difficulty, with a short explanation, where
-- each question came from, and how sure we are of it.
--
--   * Nothing here is reachable by the app's users: RLS on, every grant to
--     anon / authenticated revoked, no policies. Only the service role (the
--     owner's own scripts) reads and writes.
--   * A question is "ready" only when it has been verified to the bar (see
--     dus_questions.ready): wrong medical content is worse than none, so a new
--     question is a draft and moves only through recorded review passes.
--   * Variants: for every source question up to four variants carry the same
--     question with the right answer on another letter (a different option
--     order). A variant never repeats the letter of its parent or of a sibling.
--   * The initial and the final answer key of an official question are kept
--     apart (ÖSYM changes some keys after the objections).
begin;

-- ─── the sixteen branches of the 120-question exam ─────────────────────────
create table if not exists public.dus_branches (
  id text primary key,
  section text not null check (section in ('TBT', 'KBT')),
  title_tr text not null,
  -- The label on a wheel of branches (the fifteen slices: physiology and
  -- histology & embryology share one).
  wheel_label text not null,
  position smallint not null unique,
  exam_questions smallint not null check (exam_questions between 0 and 40)
);

-- ─── topics inside a branch (loaded from tool/dus/taxonomy.json) ───────────
create table if not exists public.dus_topics (
  id text primary key,
  branch_id text not null references public.dus_branches (id) on delete cascade,
  title_tr text not null,
  position smallint not null default 0
);
create index if not exists dus_topics_branch_idx on public.dus_topics (branch_id, position);

-- ─── the game formats the bank is meant to feed ────────────────────────────
create table if not exists public.dus_game_formats (
  id text primary key,
  title_tr text not null,
  description_tr text not null,
  players smallint not null check (players between 1 and 4),
  questions_per_round smallint not null check (questions_per_round between 1 and 120),
  seconds_per_question smallint check (seconds_per_question is null or seconds_per_question between 5 and 600),
  -- How the round's branch is chosen: the player picks, a wheel picks, or
  -- all branches mix.
  selection text not null check (selection in ('pick_branch', 'wheel', 'mixed')),
  question_types text[] not null
);

-- ─── where a question came from ─────────────────────────────────────────────
create table if not exists public.dus_sources (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('osym_full', 'osym_partial', 'original')),
  year smallint check (year is null or year between 2000 and 2100),
  -- 'ilkbahar', 'sonbahar', '1', '2' (the two sessions a year since 2023)
  session text,
  title text not null,
  url text,
  rights_note text not null default '',
  questions_in_exam smallint not null default 120,
  questions_available smallint not null default 0,
  retrieved_at timestamptz,
  created_at timestamptz not null default now(),
  unique nulls not distinct (kind, year, session)
);

-- ─── the questions ──────────────────────────────────────────────────────────
create table if not exists public.dus_questions (
  id uuid primary key default gen_random_uuid(),
  origin text not null check (origin in ('osym', 'original', 'variant')),
  source_id uuid references public.dus_sources (id) on delete set null,
  source_number smallint check (source_number is null or source_number between 1 and 120),
  -- A variant points at its source question; the right answer sits on another
  -- letter (variant_no 1..4).
  parent_id uuid references public.dus_questions (id) on delete cascade,
  variant_no smallint check (variant_no is null or variant_no between 1 and 4),

  branch_id text not null references public.dus_branches (id),
  topic_id text references public.dus_topics (id),
  question_type text not null check (question_type in (
    'single_choice',     -- one best answer
    'negative_stem',     -- "hangisi değildir / yanlıştır"
    'statement_combo',   -- I, II, III and options that combine them
    'case_vignette',     -- a short clinical case
    'image_based'        -- needs a figure, radiograph or photograph
  )),
  skill text check (skill in ('recall', 'comprehension', 'application', 'analysis')),
  difficulty smallint check (difficulty between 1 and 5),

  stem text not null check (length(btrim(stem)) > 0),
  -- [{"key":"I","text":"…"}]; only for statement_combo
  statements jsonb check (statements is null or jsonb_typeof(statements) = 'array'),
  -- [{"key":"A","text":"…"}, …]
  options jsonb not null check (jsonb_typeof(options) = 'array' and jsonb_array_length(options) between 2 and 6),
  correct_key text not null check (correct_key ~ '^[A-F]$'),
  -- Options that mention other options ("A ve B", "hepsi") break when the order
  -- changes: such a question gets no variants.
  options_reorderable boolean not null default true,
  -- Short, plain, educational.
  explanation text not null check (length(btrim(explanation)) > 0),
  key_points text[] not null default '{}',
  tags text[] not null default '{}',
  has_figure boolean not null default false,
  figure_note text,

  -- Official questions: the key as first published and as finally evaluated.
  key_initial text check (key_initial is null or key_initial ~ '^[A-F]$'),
  key_final text check (key_final is null or key_final ~ '^[A-F]$'),
  cancelled boolean not null default false,

  -- Quality: set only by recorded review passes (dus_question_reviews).
  status text not null default 'draft' check (status in
    ('draft', 'ai_verified', 'expert_approved', 'rejected', 'cancelled')),
  quality_score numeric(5, 2) not null default 0 check (quality_score between 0 and 100),
  verification_passes smallint not null default 0 check (verification_passes >= 0),
  verification_disagreements smallint not null default 0 check (verification_disagreements >= 0),
  -- Usable in a game: verified to the bar and not withdrawn.
  ready boolean generated always as (
    status in ('ai_verified', 'expert_approved')
    and quality_score >= 100
    and verification_disagreements = 0
    and not cancelled
  ) stored,

  language text not null default 'tr',
  content_hash text not null,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  check ((origin = 'variant') = (parent_id is not null)),
  check ((origin = 'variant') = (variant_no is not null)),
  check (origin <> 'osym' or source_id is not null)
);
create unique index if not exists dus_questions_hash_uniq on public.dus_questions (content_hash);
create unique index if not exists dus_questions_variant_letter_uniq
  on public.dus_questions (parent_id, correct_key) where parent_id is not null;
create unique index if not exists dus_questions_variant_no_uniq
  on public.dus_questions (parent_id, variant_no) where parent_id is not null;
create unique index if not exists dus_questions_source_number_uniq
  on public.dus_questions (source_id, source_number) where origin = 'osym';
create index if not exists dus_questions_branch_idx on public.dus_questions (branch_id, topic_id);
create index if not exists dus_questions_ready_idx on public.dus_questions (branch_id) where ready;
create index if not exists dus_questions_type_idx on public.dus_questions (question_type);

-- ─── one row per review pass ────────────────────────────────────────────────
create table if not exists public.dus_question_reviews (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.dus_questions (id) on delete cascade,
  -- 'ai:<name>' for a model's independent check, 'expert:<name>' for a person.
  reviewer text not null,
  verdict text not null check (verdict in ('agree', 'disagree', 'unsure')),
  -- The key the reviewer arrives at on their own (blind to ours).
  proposed_key text check (proposed_key is null or proposed_key ~ '^[A-F]$'),
  score numeric(5, 2) check (score is null or score between 0 and 100),
  notes text,
  created_at timestamptz not null default now()
);
create index if not exists dus_reviews_question_idx on public.dus_question_reviews (question_id, created_at);

-- ─── checks that need more than one column ─────────────────────────────────
create or replace function public.dus_questions_guard() returns trigger
language plpgsql as $$
declare
  v_keys text[];
  v_parent public.dus_questions%rowtype;
  v_skeys text[];
begin
  select array_agg(o ->> 'key' order by ord) into v_keys
    from jsonb_array_elements(new.options) with ordinality as t(o, ord);
  if v_keys is null or (select count(distinct k) from unnest(v_keys) k) <> cardinality(v_keys) then
    raise exception 'dus: option keys must be distinct';
  end if;
  if exists (select 1 from unnest(v_keys) k where k !~ '^[A-F]$') then
    raise exception 'dus: option keys must be letters A-F';
  end if;
  if not (new.correct_key = any (v_keys)) then
    raise exception 'dus: correct_key % is not one of the options', new.correct_key;
  end if;
  if exists (
    select 1 from jsonb_array_elements(new.options) o
    where coalesce(btrim(o ->> 'text'), '') = ''
  ) then
    raise exception 'dus: an option has no text';
  end if;

  if new.question_type = 'statement_combo' then
    if new.statements is null or jsonb_array_length(new.statements) < 2 then
      raise exception 'dus: a statement_combo question needs its statements';
    end if;
    select array_agg(s ->> 'key') into v_skeys from jsonb_array_elements(new.statements) s;
    if exists (select 1 from unnest(v_skeys) k where coalesce(k, '') = '') then
      raise exception 'dus: a statement has no key';
    end if;
  elsif new.statements is not null then
    raise exception 'dus: only a statement_combo question has statements';
  end if;

  if new.has_figure and new.question_type = 'single_choice' and coalesce(new.figure_note, '') = '' then
    raise exception 'dus: a question with a figure says what the figure shows';
  end if;

  if new.origin = 'variant' then
    select * into v_parent from public.dus_questions where id = new.parent_id;
    if not found then
      raise exception 'dus: the variant''s source question does not exist';
    end if;
    if v_parent.origin = 'variant' then
      raise exception 'dus: a variant is made from a source question, not from a variant';
    end if;
    if not v_parent.options_reorderable then
      raise exception 'dus: this question''s options refer to each other and cannot be reordered';
    end if;
    if new.branch_id <> v_parent.branch_id then
      raise exception 'dus: a variant stays in its source question''s branch';
    end if;
    if new.correct_key = v_parent.correct_key then
      raise exception 'dus: a variant puts the right answer on another letter than its source';
    end if;
  end if;

  if new.status = 'cancelled' then
    new.cancelled := true;
  end if;
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists dus_questions_guard on public.dus_questions;
create trigger dus_questions_guard
  before insert or update on public.dus_questions
  for each row execute function public.dus_questions_guard();

-- A review pass moves the question's counters; the score is the share of
-- passes that agreed with our key (100 only when every pass agreed and there
-- are at least three). An expert's agreement stands on its own.
create or replace function public.dus_review_applied() returns trigger
language plpgsql as $$
declare
  v_pass int;
  v_agree int;
  v_dis int;
  v_expert boolean;
begin
  select count(*) filter (where verdict <> 'unsure'),
         count(*) filter (where verdict = 'agree'),
         count(*) filter (where verdict = 'disagree'),
         bool_or(reviewer like 'expert:%' and verdict = 'agree')
    into v_pass, v_agree, v_dis, v_expert
    from public.dus_question_reviews where question_id = new.question_id;
  update public.dus_questions q set
    verification_passes = v_pass,
    verification_disagreements = v_dis,
    quality_score = case
      when v_dis > 0 then least(99, round(100.0 * v_agree / greatest(v_pass, 1), 2))
      when v_expert then 100
      when v_agree >= 3 then 100
      else round(33.0 * v_agree, 2)
    end,
    status = case
      when q.status in ('rejected', 'cancelled') then q.status
      when v_dis > 0 then 'draft'
      when v_expert then 'expert_approved'
      when v_agree >= 3 then 'ai_verified'
      else q.status
    end
  where q.id = new.question_id;
  return new;
end;
$$;

drop trigger if exists dus_review_applied on public.dus_question_reviews;
create trigger dus_review_applied
  after insert on public.dus_question_reviews
  for each row execute function public.dus_review_applied();

-- What a game may serve: a question that is ready itself, or a variant whose
-- source question is ready (a variant only reorders its source's options, so it
-- is right exactly when its source is).
create or replace view public.dus_questions_playable with (security_invoker = true) as
select q.*
from public.dus_questions q
left join public.dus_questions p on p.id = q.parent_id
where not q.cancelled
  and ((q.origin <> 'variant' and q.ready) or (q.origin = 'variant' and p.ready));

-- ─── private: no policy, no grant ───────────────────────────────────────────
alter table public.dus_branches enable row level security;
alter table public.dus_topics enable row level security;
alter table public.dus_game_formats enable row level security;
alter table public.dus_sources enable row level security;
alter table public.dus_questions enable row level security;
alter table public.dus_question_reviews enable row level security;
revoke all on public.dus_branches, public.dus_topics, public.dus_game_formats,
  public.dus_sources, public.dus_questions, public.dus_question_reviews,
  public.dus_questions_playable from anon, authenticated;
revoke execute on function public.dus_questions_guard(), public.dus_review_applied() from anon, authenticated, public;

-- ─── fixed data ─────────────────────────────────────────────────────────────
insert into public.dus_branches (id, section, title_tr, wheel_label, position, exam_questions) values
  ('anatomi',               'TBT', 'Anatomi',                          'ANATOMİ',  1, 6),
  ('histoloji_embriyoloji', 'TBT', 'Histoloji ve Embriyoloji',         'FHE',      2, 4),
  ('fizyoloji',             'TBT', 'Fizyoloji',                        'FHE',      3, 6),
  ('tibbi_biyokimya',       'TBT', 'Tıbbi Biyokimya',                  'BİYOKİMYA',4, 6),
  ('tibbi_mikrobiyoloji',   'TBT', 'Tıbbi Mikrobiyoloji',              'MİKRO',    5, 6),
  ('tibbi_patoloji',        'TBT', 'Tıbbi Patoloji',                   'PATO',     6, 4),
  ('tibbi_farmakoloji',     'TBT', 'Tıbbi Farmakoloji',                'FARMA',    7, 4),
  ('tibbi_biyoloji_genetik','TBT', 'Tıbbi Biyoloji ve Genetik',        'GENETİK',  8, 4),
  ('restoratif',            'KBT', 'Restoratif Diş Tedavisi',          'RESTO',    9, 10),
  ('protetik',              'KBT', 'Protetik Diş Tedavisi',            'PROTEZ',  10, 10),
  ('agiz_cene_cerrahisi',   'KBT', 'Ağız, Diş ve Çene Cerrahisi',      'CERRAHİ', 11, 10),
  ('agiz_cene_radyolojisi', 'KBT', 'Ağız, Diş ve Çene Radyolojisi',    'RADYO',   12, 10),
  ('periodontoloji',        'KBT', 'Periodontoloji',                   'PERİO',   13, 10),
  ('ortodonti',             'KBT', 'Ortodonti',                        'ORTO',    14, 10),
  ('endodonti',             'KBT', 'Endodonti',                        'ENDO',    15, 10),
  ('cocuk_dis_hekimligi',   'KBT', 'Çocuk Diş Hekimliği',              'PEDO',    16, 10)
on conflict (id) do nothing;

insert into public.dus_game_formats
  (id, title_tr, description_tr, players, questions_per_round, seconds_per_question, selection, question_types) values
  ('duel_1v1', 'Düello',
   'İki kişi aynı sorulara aynı anda cevap verir; skor, kalan süre ve "düşünüyor…" durumu görünür.',
   2, 5, 120, 'pick_branch',
   array['single_choice', 'negative_stem', 'statement_combo', 'case_vignette', 'image_based']),
  ('wheel_spin', 'Salla Gelsin',
   'Çark döner, branşlardan biri seçilir; seçilen branştan sorular gelir.',
   2, 5, 120, 'wheel',
   array['single_choice', 'negative_stem', 'statement_combo', 'case_vignette', 'image_based']),
  ('solo_practice', 'Bireysel çalışma',
   'Tek kişi, branş ve konu seçerek; her sorudan sonra kısa açıklama.',
   1, 10, null, 'pick_branch',
   array['single_choice', 'negative_stem', 'statement_combo', 'case_vignette', 'image_based']),
  ('mock_exam', 'Deneme sınavı',
   '120 soruluk sınav düzeni: 40 temel bilimler, 80 klinik bilimler; branş dağılımı sınav planına göre.',
   1, 120, null, 'mixed',
   array['single_choice', 'negative_stem', 'statement_combo', 'case_vignette', 'image_based'])
on conflict (id) do nothing;

commit;
