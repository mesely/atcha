-- Memories are free, including intentional reactions on their contextual thread.
begin;
create table public.memory_reactions (
 memory_id uuid not null references public.memories(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 emoji text not null,
 created_at timestamptz not null default now(),
 primary key(memory_id,user_id,emoji)
);
alter table public.memory_reactions enable row level security;
create policy memory_reactions_members on public.memory_reactions for select to authenticated
 using(public.can_discuss_memory(memory_id));
revoke all on public.memory_reactions from public,anon,authenticated;
grant select on public.memory_reactions to authenticated;
create function public.memory_reaction_summary(p_memory uuid) returns jsonb
language sql stable security definer set search_path=public as $$
 select coalesce(jsonb_agg(jsonb_build_object('emoji',s.emoji,'count',s.n,'mine',s.mine,'user_ids',s.users)
 order by s.first_at,s.emoji),'[]'::jsonb) from (
 select r.emoji,count(*) as n,bool_or(r.user_id=auth.uid()) as mine,
 jsonb_agg(r.user_id order by r.created_at) as users,min(r.created_at) as first_at
 from memory_reactions r join memories m on m.id=r.memory_id
 join couple_members cm on cm.couple_id=m.couple_id and cm.user_id=r.user_id and cm.left_at is null
 where r.memory_id=p_memory group by r.emoji) s
$$;
revoke all on function public.memory_reaction_summary(uuid) from public,anon,authenticated;
create function public.toggle_memory_reaction(p_memory uuid,p_emoji text,p_on boolean) returns jsonb
language plpgsql security definer set search_path=public as $$
declare v_emoji text:=btrim(coalesce(p_emoji,'')); c uuid;
begin
 if auth.uid() is null then raise exception 'not_authenticated' using errcode='28000'; end if;
 if not public.can_discuss_memory(p_memory) then raise exception 'not_found' using errcode='P0002'; end if;
 if char_length(v_emoji) not between 1 and 16 or v_emoji !~ '[^\x01-\x7F]'
 or v_emoji ~ '[[:space:]<>"''\\]' then raise exception 'invalid_request' using errcode='22023'; end if;
 perform pg_advisory_xact_lock(hashtextextended(p_memory::text||auth.uid()::text,103));
 if coalesce(p_on,true) then
  if (select count(*) from memory_reactions where memory_id=p_memory and user_id=auth.uid() and emoji<>v_emoji)>=24
   then raise exception 'rate_limited' using errcode='P0001'; end if;
  insert into memory_reactions(memory_id,user_id,emoji) values(p_memory,auth.uid(),v_emoji) on conflict do nothing;
 else
  delete from memory_reactions where memory_id=p_memory and user_id=auth.uid() and emoji=v_emoji;
 end if;
 select couple_id into c from memories where id=p_memory;
 perform public.bump_pulse(c,'memories',p_memory);
 return public.memory_reaction_summary(p_memory);
end $$;
revoke all on function public.toggle_memory_reaction(uuid,text,boolean) from public,anon;
grant execute on function public.toggle_memory_reaction(uuid,text,boolean) to authenticated;
create or replace function public.get_memory_discussion(p_memory uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare m memories;
begin
 if not public.can_discuss_memory(p_memory) then raise exception 'not_found' using errcode='P0002'; end if;
 select * into m from memories where id=p_memory;
 return jsonb_build_object('id',m.id,'kind','custom','category','question','day',m.happened_on,
  'title',jsonb_build_object('tr',m.title,'en',m.title),'can_discuss',true,'items','[]'::jsonb,
  'reactions',public.memory_reaction_summary(m.id),'total',0,'my_answered',0,'partner_answered',0,'revealed',0,
  'message_count',(select count(*) from discussion_messages where memory_id=m.id),
  'messages',public.discussion_message_page(p_memory=>m.id));
end $$;
commit;
