-- 1.0.14: BERT runs on the phone. No provider token or outbound answer request.
begin;
create or replace function public.local_weekly_text_pairs(p_limit integer default 3) returns jsonb
language plpgsql stable security definer set search_path=public as $$
declare c uuid:=public.my_couple_id(); w date; tz text;
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 if c is null then raise exception 'not_found' using errcode='P0002'; end if;
 select timezone into tz from couples where id=c and status='active';
 if tz is null then return '[]'::jsonb; end if;
 if (select count(*) from couple_members m join weekly_ai_consent a
   on a.user_id=m.user_id and a.couple_id=c and a.enabled
   where m.couple_id=c and m.left_at is null)<>2 then return '[]'::jsonb; end if;
 w:=date_trunc('week',public.couple_day(c))::date;
 return (select coalesce(jsonb_agg(row_to_json(r)),'[]'::jsonb) from (
   select i.id,x.value->>'text' a,y.value->>'text' b
   from activity_items i
   join answers x on x.item_id=i.id
   join couple_members mx on mx.user_id=x.user_id and mx.couple_id=c and mx.left_at is null
   join answers y on y.item_id=i.id and x.user_id<y.user_id
   join couple_members my on my.user_id=y.user_id and my.couple_id=c and my.left_at is null
   where i.couple_id=c and i.format='text' and i.revealed_at is not null
    and i.revealed_at>=w::timestamp at time zone tz
    and i.revealed_at<(w+7)::timestamp at time zone tz
    and not exists(select 1 from answer_semantics s where s.item_id=i.id)
    and not exists(select 1 from weekly_reports r where r.couple_id=c and r.week_start=w)
   order by i.revealed_at,i.id limit least(greatest(coalesce(p_limit,3),1),3)
 ) r);
end $$;
revoke all on function public.local_weekly_text_pairs(integer) from public,anon;
grant execute on function public.local_weekly_text_pairs(integer) to authenticated;

-- Client estimates are not authoritative agreement. Never accept another couple's item,
-- a sealed answer, an archived week, arbitrary labels/model identifiers or withdrawn consent.
create or replace function public.record_local_weekly_text(p_item uuid,p_verdict text) returns boolean
language plpgsql security definer set search_path=public as $$
declare c uuid:=public.my_couple_id(); w date; tz text; n integer;
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 if c is null then raise exception 'not_found' using errcode='P0002'; end if;
 if p_verdict is null or p_verdict not in ('similar','different','uncertain') then raise exception 'invalid_request'; end if;
 select timezone into tz from couples where id=c and status='active';
 if tz is null then return false; end if;
 w:=date_trunc('week',public.couple_day(c))::date;
 if (select count(*) from couple_members m join weekly_ai_consent a
   on a.user_id=m.user_id and a.couple_id=c and a.enabled
   where m.couple_id=c and m.left_at is null)<>2 then return false; end if;
 insert into answer_semantics(item_id,couple_id,verdict,model)
 select i.id,c,p_verdict,'distiluse-multilingual-v2-local-1'
 from activity_items i
 where i.id=p_item and i.couple_id=c and i.format='text' and i.revealed_at is not null
   and i.revealed_at>=w::timestamp at time zone tz
   and i.revealed_at<(w+7)::timestamp at time zone tz
   and (select count(*) from answers a join couple_members m on m.user_id=a.user_id and m.couple_id=c and m.left_at is null where a.item_id=i.id)=2
   and not exists(select 1 from weekly_reports r where r.couple_id=c and r.week_start=w)
 on conflict(item_id) do nothing;
 get diagnostics n = row_count;
 if n>0 then perform public.bump_pulse(c,'sessions',null); end if;
 return n>0;
end $$;
revoke all on function public.record_local_weekly_text(uuid,text) from public,anon;
grant execute on function public.record_local_weekly_text(uuid,text) to authenticated;

-- Remove the previous external inference job and its global service-only RPCs.
do $$ begin
 if exists(select 1 from pg_extension where extname='pg_cron') then
   if exists(select 1 from cron.job where jobname='atcha-weekly-semantics') then
    perform cron.unschedule('atcha-weekly-semantics');
   end if;
 end if;
end $$;
drop function public.pending_weekly_semantics(integer);
drop function public.record_weekly_semantics(uuid,text,text);
commit;
