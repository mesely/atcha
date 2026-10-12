-- 1.0.5 (23): both partners edit a shared memory; the creator never changes.
-- memories_rw (is_couple_member) already lets either partner update, and
-- stamp_couple_row keeps created_by. This only records who else edited it,
-- so the memory can read "Selman ekledi · Hilal düzenledi".

alter table public.memories
  add column if not exists edited_by uuid references auth.users (id) on delete set null;

-- A partner's edit (not the creator's own) is remembered; service-side
-- updates (no auth.uid()) leave it alone.
create or replace function public.stamp_memory_editor()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if auth.uid() is not null and auth.uid() is distinct from old.created_by then
    new.edited_by := auth.uid();
  else
    new.edited_by := old.edited_by;
  end if;
  return new;
end
$$;

drop trigger if exists memories_editor on public.memories;
create trigger memories_editor
  before update on public.memories
  for each row execute function public.stamp_memory_editor();

-- Adding or removing a photo is an edit too.
create or replace function public.memory_media_marks_editor()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  v_memory uuid := coalesce(new.memory_id, old.memory_id);
begin
  if auth.uid() is not null then
    update public.memories
       set edited_by = auth.uid()
     where id = v_memory
       and created_by is distinct from auth.uid()
       and edited_by is distinct from auth.uid();
  end if;
  return null;
end
$$;

drop trigger if exists memory_media_editor on public.memory_media;
create trigger memory_media_editor
  after insert or delete on public.memory_media
  for each row execute function public.memory_media_marks_editor();
