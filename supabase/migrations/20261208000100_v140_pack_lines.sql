-- 1.4 Bugün: every topic says what the day is about in one short line ("Zor günde yan yana olmak"), not only
-- its name ("Yanımda"). Today shows it under the greeting, Keşfet on its "continue" row. Kept short enough to
-- stay on one line on a 360 pt phone (test/features/today/today_fit_test.dart measures every line).

alter table public.content_packs add column if not exists today_line jsonb
  check (today_line is null or (jsonb_typeof(today_line) = 'object' and today_line ? 'tr'));

update public.content_packs p set today_line = jsonb_build_object('tr', v.line)
from (values
  ('gunluk', 'Gündelik küçük meraklar'),
  ('eglenceli', 'Birbirimizin tuhaflıkları'),
  ('romantik', 'Bizi biz yapan küçük anlar'),
  ('dokunus', 'Sarılmak, öpmek, yakın durmak'),
  ('anilar', 'Birlikte biriktirdiklerimiz'),
  ('derin', 'Kahve soğurken konuşulacaklar'),
  ('iletisim', 'Birbirimizi nasıl dinliyoruz'),
  ('birlikte_yasam', 'Birlikte yaşasak nasıl olurdu'),
  ('sosyal_hayat', 'Arkadaşlar, davetler ve biz'),
  ('uzak_mesafe', 'Aradaki yolu kısaltan şeyler'),
  ('gelecek', 'Bir gün yapacaklarımız'),
  ('para', 'Parayla aramız nasıl'),
  ('aile', 'Ailelerimizle bağlarımız'),
  ('kariyer', 'İş, okul ve yoğun haftalar'),
  ('evlilik', 'Evliliğe dair beklentiler'),
  ('kiskanclik', 'Kimin neyi dert ettiği'),
  ('flortoz', 'Biraz cesur, biraz utangaç'),
  ('kayin_aile', 'İki aile, bir çift'),
  ('yakinlik', 'Konuşması biraz zor şeyler'),
  ('arzu', 'Sadece ikimize özel arzular'),
  ('cesur_gece', 'Daha cesur, her adımda evet'),
  ('yanimda', 'Zor günde yan yana olmak'),
  ('onarim_baglanma', 'Kırgınlıktan sonra barışmak'),
  ('sinirlar', 'Bize iyi gelen sınırlar'),
  ('takdir_minnet', 'Teşekkür etmeyi unutmamak'),
  ('iyi_haber', 'İyi habere birlikte sevinmek'),
  ('bizim_evde', 'Çay, kumanda ve ev işleri'),
  ('dugun_nisan', 'Kız istemeden düğün halayına'),
  ('gelenek_degerler', 'Bayramlar, memleket, değerler'),
  ('para_hayat', 'Birikim, ev ve hayat düzeni')
) v(id, line)
where p.id = v.id;

-- Today in one round trip (from 20261110000100_v120_nester4.sql): the topic now carries its line.
create or replace function public.get_today_all(p_timezone text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  j jsonb;
  v_couple uuid := public.my_couple_id();
  v_day date;
begin
  if v_couple is not null and (select status from couples where id = v_couple) = 'active' then
    perform public.ensure_daily_topic(v_couple, public.couple_day(v_couple));
  end if;
  j := public.get_today_all_v120(p_timezone);
  v_couple := public.my_couple_id();
  if v_couple is null then
    return j;
  end if;
  v_day := public.couple_day(v_couple);
  perform public.ensure_daily_journey(v_couple, v_day);
  return j || jsonb_build_object(
    'week', public.today_week_json(v_couple, v_day),
    'rhythm', public.couple_rhythm(v_couple, v_day),
    'month_days', public.couple_month_days(v_couple, v_day),
    'together', null,
    'journey', public.daily_journey_json(v_couple, v_day),
    'topic', (select jsonb_build_object('id', p.id, 'title', p.title, 'line', p.today_line, 'game', t.game_type_id)
              from daily_topics t join content_packs p on p.id = t.pack_id
              where t.couple_id = v_couple and t.day = v_day));
end $$;
revoke all on function public.get_today_all(text) from public, anon;
grant execute on function public.get_today_all(text) to authenticated;
