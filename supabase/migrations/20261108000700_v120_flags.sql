-- Atcha HS 1.2 — Neşter II: game families (docs/release-1.2/ATCHA_1.2_NESTER.md §10).
--
-- * Hangi Bayrak? (red_green) comes back in a new shape: a round of three weighty situations, three flags
--   (red · grey · green: grey is "it depends, we should talk"), and after the reveal a conversation line
--   (questions.follow_up) that turns the verdict to the two of them. The old five-in-a-row red/green round read
--   like a gossip quiz; its questions stay inactive and the new cards are new rows (20261108000800_v120_bar.sql).
-- * Bize Göre melts into it; Bu mu, O mu? (overlapped Hızlı Tur and the daily "would you rather") and Kaç Kalp?
--   (two heart counts side by side started little conversation) retire. Their best ideas were rewritten into the
--   families that stay.
-- * Subtitles that told people what to do ("Düşünmeden seç.", "İkiniz de seçin", "dizin") become descriptions.
-- * item_extras carries the item's follow_up once it is revealed, so every result can show its conversation line.
--   Older clients ignore the key.
begin;

update public.game_types set is_active = false where id in ('bize_gore', 'this_or_that', 'kac_kalp');

update public.game_types set
  is_active = true,
  round_size = 3,
  sort_order = 40,
  title = '{"tr": "Hangi Bayrak?", "en": "Which Flag?"}'::jsonb,
  subtitle = '{"tr": "Üç durum, üç bayrak: kırmızı, gri ya da yeşil. Asıl mesele, nedeni.", "en": "Three situations, three flags: red, grey or green. What matters is why."}'::jsonb
where id = 'red_green';

update public.game_types set subtitle = subtitle || '{"tr": "On hızlı ikilik, bir dakika. İlk aklına gelen en doğrusu.", "en": "Ten quick pairs, one minute. Your first thought is the right one."}'::jsonb
where id = 'hizli_tur';
update public.game_types set subtitle = subtitle || '{"tr": "Beş soru: sen mi, o mu? İkiniz de seçersiniz, sonra yan yana bakarsınız.", "en": "Five questions: you or them? You both pick, then look side by side."}'::jsonb
where id = 'who_more';
update public.game_types set subtitle = subtitle || '{"tr": "Birkaç şey, sizin önem sıranızla. En çok ayrıştığınız yer en iyi sohbet.", "en": "A few things in your own order. Where you differ most is the best conversation."}'::jsonb
where id = 'sirala';
update public.game_types set subtitle = subtitle || '{"tr": "Beş küçük senaryo. İkiniz de kendi yolunuzu seçersiniz, sonra karşılaştırırsınız.", "en": "Five small scenarios. Each of you picks your own way, then you compare."}'::jsonb
where id = 'what_would_you_do';

create or replace function public.item_extras(p_item uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce((
    select jsonb_strip_nulls(jsonb_build_object(
      'target', case when i.target_user is null then null
                     when i.target_user = auth.uid() then 'me' else 'partner' end,
      'prompt_other', i.prompt_other,
      'key', case when i.revealed_at is not null then (select k.value from item_keys k where k.item_id = i.id) end,
      'mine_note', (select x.note from answers x where x.item_id = i.id and x.user_id = auth.uid()),
      'partner_note', case when i.revealed_at is not null or public.is_item_revealed(i.id) then
        (select x.note from answers x where x.item_id = i.id and x.user_id = public.partner_id()) end,
      'follow_up', case when i.revealed_at is not null or public.is_item_revealed(i.id) then
        (select q.follow_up from questions q where q.id = i.question_id) end))
    from activity_items i
    where i.id = p_item and public.is_couple_member(i.couple_id)), '{}'::jsonb)
$$;
revoke all on function public.item_extras(uuid) from public, anon;
grant execute on function public.item_extras(uuid) to authenticated;

commit;
