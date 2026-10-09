-- Atcha HS weekly dashboard (report 6 of docs/research/deep-research-2026-10:
-- nine numbers + three guardrails). Reads only the analytics.* views and
-- counts; no answer, message or memory content is selected.
--
--   supabase db query --linked -o json -f tool/analytics/weekly_report.sql
select json_build_object(
  'funnel', (select row_to_json(f) from analytics.funnel f),
  'w3c_last_weeks', (select json_agg(w) from (select * from analytics.w3c_weekly limit 6) w),
  'pair_retention', (select json_agg(r) from (select * from analytics.pair_retention limit 8) r),
  'push_last_30_days', (select json_agg(p) from analytics.push_funnel p),
  'paywall', (select json_agg(p) from (select * from analytics.paywall_funnel limit 6) p),
  'guardrails', json_build_object(
    'permission_denied_7d', (select count(*) from public.analytics_events
       where name = 'notification_permission_result' and props->>'status' = 'denied' and created_at > now() - interval '7 days'),
    'unpairs_7d', (select count(*) from public.analytics_events
       where name = 'unpair_completed' and created_at > now() - interval '7 days'),
    'not_for_us_7d', (select count(*) from public.analytics_events
       where name in ('content_not_for_us', 'content_reported') and created_at > now() - interval '7 days'))
) as report;
