-- A query independent of gallery pagination. No match means no surface.
-- Couple timezone supplies today. Feb 29 anniversaries appear Feb 28 in
-- non-leap years; on leap years they appear only Feb 29. All previous years.
create function public.memory_anniversary(p_memory date,p_today date) returns boolean
language sql immutable as $$
 select extract(year from p_memory)<extract(year from p_today)
 and (to_char(p_memory,'MM-DD')=to_char(p_today,'MM-DD')
   or (to_char(p_memory,'MM-DD')='02-29' and to_char(p_today,'MM-DD')='02-28'
       and extract(day from (date_trunc('year',p_today)+interval '2 months - 1 day'))=28))
$$;
create function public.memory_resurfacing() returns jsonb
language plpgsql stable security definer set search_path=public as $$
declare c uuid:=public.my_couple_id(); d date;
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 if c is null or not public.is_couple_member(c) then return '[]'::jsonb; end if;
 d:=public.couple_day(c);
 return (select coalesce(jsonb_agg(jsonb_build_object('id',m.id,'title',m.title,'happened_on',m.happened_on)
           order by m.happened_on desc,m.id),'[]'::jsonb)
   from memories m where m.couple_id=c and public.memory_anniversary(m.happened_on,d));
end $$;
revoke all on function public.memory_resurfacing() from public,anon;
grant execute on function public.memory_resurfacing() to authenticated;
