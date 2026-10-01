-- Private storage for couple photos and avatars.
--
--   couple-media/<couple_id>/<memory_id>/<random>.jpg
--     readable/writable only by active members of <couple_id>, and only into
--     a memory that belongs to that couple. Files are never public; the app
--     uses short-lived signed URLs.
--   avatars/<user_id>/<random>.jpg
--     writable by the owner; readable by the owner and their current partner.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('couple-media', 'couple-media', false, 8 * 1024 * 1024, array['image/jpeg', 'image/png', 'image/webp', 'image/heic']),
  ('avatars', 'avatars', false, 2 * 1024 * 1024, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

create or replace function public.try_uuid(p text) returns uuid
language plpgsql immutable as $$
begin
  return p::uuid;
exception when others then
  return null;
end $$;

create or replace function public.can_access_media_path(p_name text, p_write boolean) returns boolean
language plpgsql stable security definer set search_path = public, storage as $$
declare
  v_parts text[] := string_to_array(p_name, '/');
  v_couple uuid;
  v_memory uuid;
begin
  if array_length(v_parts, 1) <> 3 or v_parts[3] !~ '^[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png|webp|heic)$' then
    return false;
  end if;
  v_couple := public.try_uuid(v_parts[1]);
  v_memory := public.try_uuid(v_parts[2]);
  if v_couple is null or v_memory is null or not public.is_couple_member(v_couple) then
    return false;
  end if;
  return not p_write or exists (select 1 from memories m where m.id = v_memory and m.couple_id = v_couple);
end $$;

create or replace function public.can_read_avatar_path(p_name text) returns boolean
language sql stable security definer set search_path = public as $$
  select public.try_uuid(split_part(p_name, '/', 1)) in (auth.uid(), public.partner_id())
$$;

create policy couple_media_read on storage.objects for select to authenticated
  using (bucket_id = 'couple-media' and public.can_access_media_path(name, false));
create policy couple_media_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'couple-media' and public.can_access_media_path(name, true));
create policy couple_media_delete on storage.objects for delete to authenticated
  using (bucket_id = 'couple-media' and public.can_access_media_path(name, false));

create policy avatars_read on storage.objects for select to authenticated
  using (bucket_id = 'avatars' and public.can_read_avatar_path(name));
create policy avatars_write on storage.objects for insert to authenticated
  with check (bucket_id = 'avatars' and public.try_uuid(split_part(name, '/', 1)) = auth.uid()
    and split_part(name, '/', 2) ~ '^[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png|webp)$');
create policy avatars_update on storage.objects for update to authenticated
  using (bucket_id = 'avatars' and public.try_uuid(split_part(name, '/', 1)) = auth.uid());
create policy avatars_delete on storage.objects for delete to authenticated
  using (bucket_id = 'avatars' and public.try_uuid(split_part(name, '/', 1)) = auth.uid());
