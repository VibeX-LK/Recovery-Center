-- Additive migration for the existing Recovery Center schema.
begin;
alter table public.recovery_backups drop constraint if exists recovery_backups_tool_check;
alter table public.recovery_backups add constraint recovery_backups_tool_check check (tool in ('wa','tg','tm','restore','encrypt','decrypt','guest-backup'));
create table if not exists public.rc_guest_invites (
  token_hash text primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '24 hours'),
  used_at timestamptz
);
alter table public.rc_guest_invites enable row level security;
revoke all on public.rc_guest_invites from public, anon, authenticated;
create or replace function public.rc_create_guest_invite() returns text
language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid(); token text;
begin
 if uid is null then raise exception 'Sign in required'; end if;
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext(uid::text)::bigint);
 if (select count(*) from public.rc_guest_invites where owner_id=uid and created_at > now()-interval '24 hours') >= 10 then
   raise exception 'Daily link limit reached';
 end if;
 token := replace(gen_random_uuid()::text,'-','') || replace(gen_random_uuid()::text,'-','');
 insert into public.rc_guest_invites(token_hash,owner_id) values (encode(sha256(convert_to(token,'UTF8')),'hex'),uid);
 return token;
end; $$;
revoke all on function public.rc_create_guest_invite() from public, anon, authenticated;
grant execute on function public.rc_create_guest_invite() to authenticated;
create or replace function public.rc_claim_guest_invite(p_token text) returns uuid
language sql security definer set search_path = '' as $$
 update public.rc_guest_invites set used_at=now()
 where token_hash=encode(sha256(convert_to(p_token,'UTF8')),'hex') and used_at is null and expires_at>now()
 returning owner_id;
$$;
revoke all on function public.rc_claim_guest_invite(text) from public, anon, authenticated;
grant execute on function public.rc_claim_guest_invite(text) to service_role;
commit;
