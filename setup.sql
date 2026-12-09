-- Run once in the SQL Editor of a dedicated Supabase project.
begin;
insert into storage.buckets (id,name,public,file_size_limit)
values ('recovery-private','recovery-private',false,6291456)
on conflict (id) do update set public=false,file_size_limit=6291456;
create table if not exists public.recovery_backups (
 id uuid primary key,
 user_id uuid not null references auth.users(id),
 object_path text not null unique,
 file_name text not null check (length(file_name) between 1 and 512),
 byte_size bigint not null check (byte_size between 0 and 6291456),
 whatsapp_number text check (whatsapp_number ~ '^\+[1-9][0-9]{6,14}$'),
 tool text not null check (tool in ('wa','tg','tm','restore','encrypt','decrypt')),
 consent_version text not null check (consent_version='1'),
 created_at timestamptz not null default now(),
 check (object_path = user_id::text || '/' || id::text)
);
alter table public.recovery_backups enable row level security;
revoke all on public.recovery_backups from anon, authenticated;
grant select, insert, delete on public.recovery_backups to authenticated;
drop policy if exists rc_read on public.recovery_backups;
create policy rc_read on public.recovery_backups for select to authenticated using ((select auth.uid())=user_id);
drop policy if exists rc_insert on public.recovery_backups;
create policy rc_insert on public.recovery_backups for insert to authenticated with check ((select auth.uid())=user_id);
drop policy if exists rc_delete on public.recovery_backups;
create policy rc_delete on public.recovery_backups for delete to authenticated using ((select auth.uid())=user_id);
drop policy if exists rc_storage_insert on storage.objects;
create policy rc_storage_insert on storage.objects for insert to authenticated with check (bucket_id='recovery-private' and (storage.foldername(name))[1]=(select auth.uid()::text));
drop policy if exists rc_storage_read on storage.objects;
create policy rc_storage_read on storage.objects for select to authenticated using (bucket_id='recovery-private' and (storage.foldername(name))[1]=(select auth.uid()::text));
drop policy if exists rc_storage_delete on storage.objects;
create policy rc_storage_delete on storage.objects for delete to authenticated using (bucket_id='recovery-private' and (storage.foldername(name))[1]=(select auth.uid()::text));
-- Restrictive guard against unrelated permissive policies accidentally exposing this bucket.
drop policy if exists rc_storage_guard on storage.objects;
create policy rc_storage_guard on storage.objects as restrictive for all to public using (bucket_id <> 'recovery-private' or (storage.foldername(name))[1]=(select auth.uid()::text)) with check (bucket_id <> 'recovery-private' or (storage.foldername(name))[1]=(select auth.uid()::text));
commit;
