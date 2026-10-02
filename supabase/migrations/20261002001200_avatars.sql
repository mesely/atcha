-- Avatars: replacing or clearing a photo queues the old object for deletion.
--
-- Client flow (docs/architecture.md): upload to avatars/<own uid>/<random>.jpg
-- (re-encoded, metadata stripped, at most 2 MB), then set
-- profiles.avatar_path with a direct, whitelisted column update. The old
-- object is queued here for the media-janitor (bucket 'avatars'); the check
-- constraint on avatar_path already guarantees both paths sit in the owner's
-- own folder, so this can never queue someone else's file. Account deletion
-- queues the current avatar (delete_my_account).

create or replace function public.queue_replaced_avatar() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if old.avatar_path is not null and old.avatar_path is distinct from new.avatar_path then
    insert into media_deletion_queue (storage_path, bucket) values (old.avatar_path, 'avatars')
    on conflict (storage_path) do nothing;
  end if;
  -- Pointing back at a queued object takes it off the queue again.
  if new.avatar_path is not null then
    delete from media_deletion_queue where storage_path = new.avatar_path and bucket = 'avatars';
  end if;
  return new;
end $$;

create trigger profiles_avatar_replaced after update of avatar_path on public.profiles
  for each row execute function public.queue_replaced_avatar();

revoke execute on all functions in schema public from public, anon;
revoke execute on function public.queue_replaced_avatar() from authenticated;
