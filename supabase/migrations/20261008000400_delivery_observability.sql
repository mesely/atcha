-- Distinguish FCM acceptance from permanently undeliverable events.
alter table public.notification_outbox drop constraint notification_outbox_delivery_status_check;
alter table public.notification_outbox add constraint notification_outbox_delivery_status_check check
 (delivery_status in ('queued','sent','skipped_sender','skipped_completed','skipped_disabled','skipped_stale','skipped_no_tokens','failed','invalid_token'));
create or replace function public.mark_notification_outcome(p_id bigint,p_status text) returns void
language plpgsql security definer set search_path=public as $$
begin
 if p_status not in ('sent','skipped_no_tokens','failed','invalid_token','skipped_stale') then
  raise exception 'invalid_request' using errcode='22023'; end if;
 update notification_outbox set sent_at=now(),delivery_status=p_status,claimed_until=null where id=p_id and sent_at is null;
end $$;
revoke all on function public.mark_notification_outcome(bigint,text) from public,anon,authenticated;
grant execute on function public.mark_notification_outcome(bigint,text) to service_role;
