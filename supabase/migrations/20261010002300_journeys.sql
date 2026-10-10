-- Atcha HS 1.0.3 — Yolculuklar: five-day series built only from existing
-- guides (no new content). A day is done when the couple finishes that
-- day's guide after starting the journey. No streaks, no warnings, no lost
-- progress for a missed day. Journeys are Atcha+; started progress and the
-- guides already played stay readable after access ends.
begin;

create table public.journeys (
  id text primary key check (id ~ '^j_[a-z0-9_]{2,40}$'),
  title jsonb not null check (title ? 'tr'),
  subtitle jsonb not null check (subtitle ? 'tr'),
  evidence_pack text not null references public.content_packs(id),
  art text not null,
  is_premium boolean not null default true,
  sort_order integer not null default 0,
  is_active boolean not null default true
);
create table public.journey_steps (
  journey_id text not null references public.journeys(id) on delete cascade,
  day smallint not null check (day between 1 and 14),
  guide_id text not null references public.guides(id),
  note jsonb not null check (note ? 'tr'),
  primary key (journey_id, day)
);
create table public.couple_journeys (
  couple_id uuid not null references public.couples(id) on delete cascade,
  journey_id text not null references public.journeys(id),
  started_at timestamptz not null default now(),
  started_by uuid references auth.users(id) on delete set null,
  primary key (couple_id, journey_id)
);
alter table public.journeys enable row level security;
alter table public.journey_steps enable row level security;
alter table public.couple_journeys enable row level security;
create policy journeys_read on public.journeys for select to authenticated using (is_active);
create policy journey_steps_read on public.journey_steps for select to authenticated using (true);
create policy couple_journeys_members on public.couple_journeys for select to authenticated
  using (public.is_couple_member(couple_id));
revoke all on public.journeys, public.journey_steps, public.couple_journeys from public, anon, authenticated;
grant select on public.journeys, public.journey_steps, public.couple_journeys to authenticated;

-- Fresh schema chains run before seed.sql; upgrade catalogs already exist.
-- The same idempotent catalog inserts run after content in seed.sql.
do $$ begin
if exists (select 1 from public.content_packs where id = 'gelecek') then
insert into public.journeys (id, title, subtitle, evidence_pack, art, sort_order) values
 ('j_yakinlasmak', '{"tr":"Yeniden yakınlaşmak","en":"Coming closer again"}',
  '{"tr":"Beş günde dinlemekten onarıma: kısa, sakin adımlar.","en":"Five days from listening to repair, in short calm steps."}',
  'onarim_baglanma', 'coffee', 1),
 ('j_takdir', '{"tr":"Takdiri görünür kılmak","en":"Making appreciation visible"}',
  '{"tr":"Beş günde birbirinizde fark ettiğiniz emeği söze dökün.","en":"Five days of putting the effort you notice into words."}',
  'takdir_minnet', 'letter', 2),
 ('j_gelecek', '{"tr":"Birlikte geleceği konuşmak","en":"Talking about the future together"}',
  '{"tr":"Beş günde hayallerden takvime: aceleye getirmeden.","en":"Five days from dreams to the calendar, unhurried."}',
  'gelecek', 'compass', 3);

insert into public.journey_steps (journey_id, day, guide_id, note) values
 ('j_yakinlasmak', 1, 'g_kesintisiz_dinleme', '{"tr":"Önce iki dakika, sözü kesmeden dinleyin.","en":"Start with two minutes of uninterrupted listening."}'),
 ('j_yakinlasmak', 2, 'g_yeniden_mesaj', '{"tr":"Yanlış anlaşılan bir mesajı birlikte yeniden okuyun.","en":"Re-read a misunderstood message together."}'),
 ('j_yakinlasmak', 3, 'g_v103_once_anla', '{"tr":"Cevap vermeden önce anladığınızı söyleyin.","en":"Say what you understood before answering."}'),
 ('j_yakinlasmak', 4, 'g_tartismadan_sonra', '{"tr":"Sakinleşince o anı ikiniz de anlatın.","en":"Once calm, both tell that moment."}'),
 ('j_yakinlasmak', 5, 'g_v103_yeniden_basla', '{"tr":"Zor bir konuşmayı yumuşak bir başlangıçla yeniden açın.","en":"Reopen a hard talk with a soft start."}'),
 ('j_takdir', 1, 'g_uc_guzel_sey', '{"tr":"Bu hafta fark ettiğiniz üç küçük iyilik.","en":"Three small kindnesses you noticed this week."}'),
 ('j_takdir', 2, 'g_ayin_detaylari', '{"tr":"Bu ay gözden kaçan güzel ayrıntılar.","en":"Good details from this month you might have missed."}'),
 ('j_takdir', 3, 'g_sevildigini_hissetmek', '{"tr":"Size sevildiğinizi hissettiren küçük şeyler.","en":"Small things that make you feel loved."}'),
 ('j_takdir', 4, 'g_v103_tesekkur', '{"tr":"Teşekkürünüzü nedeniyle birlikte söyleyin.","en":"Say thank you, and why."}'),
 ('j_takdir', 5, 'g_kucuk_sozler', '{"tr":"Önümüzdeki hafta için tutabileceğiniz küçük birer söz.","en":"A small promise each for the coming week."}'),
 ('j_gelecek', 1, 'g_bir_gun_mutlaka', '{"tr":"Bir gün birlikte yapmak istedikleriniz.","en":"Things you want to do together one day."}'),
 ('j_gelecek', 2, 'g_hafta_plani', '{"tr":"Bu haftanın takviminde size de yer açın.","en":"Make room for the two of you this week."}'),
 ('j_gelecek', 3, 'g_bes_yil_sonra', '{"tr":"Beş yıl sonrası için hayaller, ayrı ayrı sonra birlikte.","en":"Hopes for five years from now, apart then together."}'),
 ('j_gelecek', 4, 'g_gelecek_degisebilir', '{"tr":"Değişen bir planı çözüme koşmadan konuşun.","en":"Talk about a changing plan without rushing to fix it."}'),
 ('j_gelecek', 5, 'g_kutlama_bizim', '{"tr":"Size göre bir kutlamanın üç satırlık planı.","en":"A three-line plan for a celebration that fits you."}');
end if;
end $$;

-- A journey with each day's state for the caller's couple.
create or replace function public.journey_json(j journeys, p_couple uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  with started as (select cj.started_at from couple_journeys cj where cj.couple_id = p_couple and cj.journey_id = j.id),
  steps as (
    select s.day, s.guide_id, s.note, g.title as guide_title, g.minutes, g.art,
      exists (select 1 from activities a, started st
              where a.couple_id = p_couple and a.kind = 'guide' and a.guide_id = s.guide_id
                and a.completed_at is not null and a.completed_at >= st.started_at) as done,
      (select a.id from activities a, started st
       where a.couple_id = p_couple and a.kind = 'guide' and a.guide_id = s.guide_id
         and a.created_at >= st.started_at and a.completed_at is null
       order by a.created_at desc limit 1) as active_session
    from journey_steps s join guides g on g.id = s.guide_id where s.journey_id = j.id)
  select jsonb_build_object(
    'id', j.id, 'title', j.title, 'subtitle', j.subtitle, 'art', j.art, 'evidence_pack', j.evidence_pack,
    'is_premium', j.is_premium,
    'locked', j.is_premium and not coalesce(public.couple_is_premium(p_couple), false)
              and not exists (select 1 from started),
    'started_at', (select started_at from started),
    'done_days', (select count(*) from steps where done),
    'total_days', (select count(*) from steps),
    'next_day', (select min(day) from steps where not done),
    'steps', (select coalesce(jsonb_agg(jsonb_build_object(
        'day', day, 'guide_id', guide_id, 'note', note, 'guide_title', guide_title,
        'minutes', minutes, 'art', art, 'done', done, 'active_session', active_session) order by day), '[]'::jsonb)
      from steps))
$$;
revoke all on function public.journey_json(journeys, uuid) from public, anon, authenticated;

create or replace function public.journey_catalog() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare v_couple uuid := public.my_couple_id();
begin
  if auth.uid() is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  return (select coalesce(jsonb_agg(public.journey_json(j, v_couple) order by j.sort_order, j.id), '[]'::jsonb)
          from journeys j where j.is_active);
end $$;
revoke all on function public.journey_catalog() from public, anon;
grant execute on function public.journey_catalog() to authenticated;

create or replace function public.start_journey(p_journey text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_couple uuid := public.my_couple_id(); v_j journeys;
begin
  if auth.uid() is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  if v_couple is null or public.partner_id() is null then raise exception 'partner_required' using errcode = 'P0001'; end if;
  select * into v_j from journeys where id = p_journey and is_active;
  if v_j.id is null then raise exception 'not_found' using errcode = 'P0002'; end if;
  if not exists (select 1 from couple_journeys where couple_id = v_couple and journey_id = p_journey)
     and v_j.is_premium and not coalesce(public.couple_is_premium(v_couple), false) then
    raise exception 'premium_required' using errcode = 'P0001';
  end if;
  insert into couple_journeys (couple_id, journey_id, started_by) values (v_couple, p_journey, auth.uid())
  on conflict (couple_id, journey_id) do nothing;
  perform public.bump_pulse(v_couple, 'sessions', null);
  return public.journey_json(v_j, v_couple);
end $$;
revoke all on function public.start_journey(text) from public, anon;
grant execute on function public.start_journey(text) to authenticated;

commit;
