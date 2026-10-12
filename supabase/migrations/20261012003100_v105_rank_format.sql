-- Atcha HS 1.0.5: a ranking answer ("Sırala": order four or five things).
-- On its own so the value is committed before 20261012003200 uses it.
alter type public.answer_format add value if not exists 'rank';
