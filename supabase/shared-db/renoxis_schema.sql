-- Renoxis schema for the shared Ixis database (Wallet project). Built from supabase/*.sql + supabase/migrations in order:
-- schema, entitlement_kind, entitlements_protected, ai_limits, brokerage, property_lookup_free, then migrations/ by timestamp.
-- Additive: creates schemas renoxis and renoxis_private, bucket renoxis-documents and its 3 owner-only storage policies.
-- No triggers on auth.users. Touches nothing in renoxis.
create schema if not exists renoxis;
grant usage on schema renoxis to anon, authenticated, service_role;
alter default privileges in schema renoxis grant all on tables to anon, authenticated, service_role;
alter default privileges in schema renoxis grant all on sequences to anon, authenticated, service_role;
alter default privileges in schema renoxis grant all on functions to anon, authenticated, service_role;
set search_path = renoxis, extensions;
-- >>> supabase/schema.sql
-- Renoxis only. No existing auth users or other application tables are changed.
create table if not exists renoxis.renoxis_records (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 kind text not null check (kind in ('lead','client','property','transaction','task','event','renovation','social','document','draft','settings')),
 data jsonb not null check(jsonb_typeof(data)='object' and octet_length(data::text)<50000),
 version integer not null default 1,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists renoxis_records_owner on renoxis.renoxis_records(user_id,kind);
create unique index if not exists renoxis_one_settings on renoxis.renoxis_records(user_id) where kind='settings';
alter table renoxis.renoxis_records enable row level security;
revoke all on renoxis.renoxis_records from anon, authenticated;
grant select,insert,update,delete on renoxis.renoxis_records to authenticated;
create policy renoxis_owner on renoxis.renoxis_records for all to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create table if not exists renoxis.renoxis_connections (
 user_id uuid primary key references auth.users(id) on delete cascade,
 provider text not null default 'google' check(provider='google'),
 email text not null,
 encrypted_tokens text not null,
 scopes text not null,
 updated_at timestamptz not null default now()
);
alter table renoxis.renoxis_connections enable row level security;
revoke all on renoxis.renoxis_connections from anon,authenticated;
-- Token access is server-only, via service role; never expose encrypted token blobs to clients.
grant all on renoxis.renoxis_connections to service_role;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
 values ('renoxis-documents','renoxis-documents',false,10485760,array['application/pdf','image/png','image/jpeg','text/plain']) on conflict(id) do nothing;
create policy renoxis_document_read on storage.objects for select to authenticated using (bucket_id='renoxis-documents' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy renoxis_document_insert on storage.objects for insert to authenticated with check(bucket_id='renoxis-documents' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy renoxis_document_delete on storage.objects for delete to authenticated using (bucket_id='renoxis-documents' and (storage.foldername(name))[1]=(select auth.uid())::text);

-- >>> supabase/entitlement_kind.sql
-- entitlement_kind.sql
-- The Activate redeem writes a renoxis_records row with kind='entitlement' (a cache of the
-- Wallet's entitlement, for fast server-side seat gating). The kind CHECK never allowed it,
-- so every successful Wallet reserve was immediately released and the customer saw a 500.
-- Verified live 2026-09-22. Adds the kind; nothing else changes.
alter table renoxis.renoxis_records drop constraint if exists renoxis_records_kind_check;
alter table renoxis.renoxis_records add constraint renoxis_records_kind_check
  check (kind = any (array['lead','client','property','transaction','task','event','renovation','social','document','draft','settings','entitlement']));

-- >>> supabase/entitlements_protected.sql
-- Billing entitlements move OUT of renoxis_records (customer-writable, owner policy) into a
-- table no customer role can touch. Only the server (service role) reads or writes it.
-- The Wallet remains proof of purchase; this table holds the seat dates the server computed.
create table if not exists renoxis.renoxis_entitlements (
  user_id uuid primary key references auth.users(id) on delete cascade,
  activated_at timestamptz,
  seat_period_end timestamptz,
  source text not null check (source in ('wallet_capture')),
  last_receipt_id text,
  version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table renoxis.renoxis_entitlements enable row level security;
revoke all on renoxis.renoxis_entitlements from anon, authenticated;
-- no policies on purpose: with RLS on and no policy, anon/authenticated get nothing; service_role bypasses RLS.

-- Copy the existing cache rows (written by the redeem route at capture time), then remove the
-- kind so customers can no longer write access-granting rows into their own records table.
insert into renoxis.renoxis_entitlements (user_id, activated_at, seat_period_end, source)
select user_id,
       nullif(data->>'activatedAt','wallet')::timestamptz,
       (data->>'seatPeriodEnd')::timestamptz,
       'wallet_capture'
from renoxis.renoxis_records
where kind='entitlement' and data->>'source'='wallet_capture'
on conflict (user_id) do nothing;

delete from renoxis.renoxis_records where kind='entitlement';
alter table renoxis.renoxis_records drop constraint if exists renoxis_records_kind_check;
alter table renoxis.renoxis_records add constraint renoxis_records_kind_check
  check (kind = any (array['lead','client','property','transaction','task','event','renovation','social','document','draft','settings']));

-- >>> supabase/ai_limits.sql
create table renoxis.renoxis_ai_requests (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now()
);
create index renoxis_ai_requests_owner_time on renoxis.renoxis_ai_requests(user_id,created_at);
alter table renoxis.renoxis_ai_requests enable row level security;
revoke all on renoxis.renoxis_ai_requests from anon,authenticated;
grant select on renoxis.renoxis_ai_requests to authenticated;
grant insert(user_id) on renoxis.renoxis_ai_requests to authenticated;
create policy renoxis_ai_read on renoxis.renoxis_ai_requests for select to authenticated using((select auth.uid())=user_id);
create policy renoxis_ai_insert on renoxis.renoxis_ai_requests for insert to authenticated with check((select auth.uid())=user_id);
create function renoxis.renoxis_take_ai_slot() returns boolean language plpgsql security invoker set search_path = renoxis,pg_temp as $$
declare uid uuid := auth.uid();
begin
 if uid is null then return false; end if;
 perform pg_advisory_xact_lock(hashtextextended(uid::text,17));
 if (select count(*) from renoxis.renoxis_ai_requests where user_id=uid and created_at>now()-interval '1 minute')>=10 then return false; end if;
 if (select count(*) from renoxis.renoxis_ai_requests where user_id=uid and created_at>now()-interval '1 day')>=100 then return false; end if;
 insert into renoxis.renoxis_ai_requests(user_id) values(uid);
 return true;
end $$;
revoke all on function renoxis.renoxis_take_ai_slot() from public,anon;
grant execute on function renoxis.renoxis_take_ai_slot() to authenticated;

-- >>> supabase/brokerage.sql
-- Renoxis brokerage v1. Additive. Personal records stay user-scoped.
-- Prices must match lib/renoxis/ixis.ts: lookup 0, track 0, email 50, offer 100, commission 500 bps.
-- Privileged helpers live in renoxis_private (not an exposed Data API schema).

create schema if not exists renoxis_private;
revoke all on schema renoxis_private from public, anon;
grant usage on schema renoxis_private to authenticated, service_role;

create table if not exists renoxis.brokerages (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 2 and 120),
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$' and char_length(slug) between 2 and 60),
  created_by uuid not null references auth.users (id),
  status text not null default 'active' check (status in ('active', 'archived')),
  settings jsonb not null default '{}'::jsonb check (jsonb_typeof(settings) = 'object' and octet_length(settings::text) < 8000),
  ixis_balance integer not null default 0 check (ixis_balance >= 0 and ixis_balance <= 1000000000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists renoxis.brokerage_members (
  id uuid primary key default gen_random_uuid(),
  brokerage_id uuid not null references renoxis.brokerages (id) on delete cascade,
  user_id uuid references auth.users (id) on delete cascade,
  email text not null check (char_length(email) between 3 and 200),
  role text not null check (role in ('owner', 'broker', 'agent', 'assistant')),
  status text not null default 'active' check (status in ('invited', 'active', 'removed')),
  invited_by uuid references auth.users (id),
  invited_at timestamptz not null default now(),
  joined_at timestamptz
);
create unique index if not exists brokerage_members_email on renoxis.brokerage_members (brokerage_id, email);
create unique index if not exists brokerage_members_user on renoxis.brokerage_members (brokerage_id, user_id) where user_id is not null;
create index if not exists brokerage_members_user_status on renoxis.brokerage_members (user_id, status);

create table if not exists renoxis.brokerage_invites (
  id uuid primary key default gen_random_uuid(),
  brokerage_id uuid not null references renoxis.brokerages (id) on delete cascade,
  email text not null check (char_length(email) between 3 and 200),
  role text not null check (role in ('owner', 'broker', 'agent', 'assistant')),
  token_hash text not null unique,
  invited_by uuid not null references auth.users (id),
  expires_at timestamptz not null,
  accepted_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists brokerage_invites_office on renoxis.brokerage_invites (brokerage_id, email);

alter table renoxis.renoxis_records
  add column if not exists brokerage_id uuid references renoxis.brokerages (id) on delete cascade,
  add column if not exists owner_agent_id uuid references auth.users (id) on delete set null,
  add column if not exists visibility text not null default 'firm',
  add column if not exists external_ref text;
do $$ begin
  alter table renoxis.renoxis_records
    add constraint renoxis_visibility_check check (visibility in ('firm', 'book', 'private'));
exception when duplicate_object then null;
end $$;
create index if not exists renoxis_records_brokerage on renoxis.renoxis_records (brokerage_id, kind);
create unique index if not exists renoxis_records_external_ref on renoxis.renoxis_records (brokerage_id, external_ref) where external_ref is not null;

create table if not exists renoxis.renoxis_notes (
  id uuid primary key default gen_random_uuid(),
  brokerage_id uuid not null references renoxis.brokerages (id) on delete cascade,
  record_id uuid references renoxis.renoxis_records (id) on delete cascade,
  author_id uuid not null references auth.users (id),
  body text not null check (char_length(body) between 1 and 10000),
  shared boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists renoxis_notes_office on renoxis.renoxis_notes (brokerage_id, created_at desc);

create table if not exists renoxis.brokerage_ixis_ledger (
  id uuid primary key default gen_random_uuid(),
  brokerage_id uuid not null references renoxis.brokerages (id) on delete cascade,
  sku text not null check (sku in ('property_lookup', 'track_contact', 'email_draft', 'offer_letter', 'office_grant')),
  amount_ixis integer not null,
  actor_user_id uuid not null references auth.users (id),
  ref text,
  created_at timestamptz not null default now()
);
create index if not exists brokerage_ixis_ledger_office on renoxis.brokerage_ixis_ledger (brokerage_id, created_at desc);
create unique index if not exists brokerage_ixis_ledger_ref on renoxis.brokerage_ixis_ledger (brokerage_id, sku, ref) where ref is not null;

create table if not exists renoxis.platform_commission (
  id uuid primary key default gen_random_uuid(),
  brokerage_id uuid not null references renoxis.brokerages (id) on delete cascade,
  record_id uuid not null references renoxis.renoxis_records (id) on delete cascade,
  fee_base numeric not null check (fee_base >= 0),
  bps integer not null default 500 check (bps = 500),
  amount numeric not null check (amount >= 0),
  status text not null default 'pending' check (status in ('pending', 'invoiced', 'paid')),
  created_at timestamptz not null default now()
);
create unique index if not exists platform_commission_record on renoxis.platform_commission (brokerage_id, record_id);

create table if not exists renoxis.renoxis_outbox (
  id uuid primary key default gen_random_uuid(),
  brokerage_id uuid not null references renoxis.brokerages (id) on delete cascade,
  author_id uuid not null references auth.users (id),
  kind text not null check (kind in ('email', 'offer')),
  to_email text,
  subject text not null check (char_length(subject) between 1 and 200),
  body text not null check (char_length(body) between 1 and 10000),
  status text not null default 'draft' check (status in ('draft', 'pending_approve', 'approved', 'rejected')),
  approved boolean not null default false,
  approved_by uuid references auth.users (id),
  approved_at timestamptz,
  provider text not null default 'not_configured' check (provider in ('not_configured', 'blocked')),
  ref text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create unique index if not exists renoxis_outbox_ref on renoxis.renoxis_outbox (brokerage_id, ref) where ref is not null;
create index if not exists renoxis_outbox_office on renoxis.renoxis_outbox (brokerage_id, created_at desc);
create index if not exists brokerage_invites_invited_by on renoxis.brokerage_invites (invited_by);
create index if not exists brokerage_ixis_ledger_actor on renoxis.brokerage_ixis_ledger (actor_user_id);
create index if not exists brokerage_members_invited_by on renoxis.brokerage_members (invited_by);
create index if not exists brokerages_created_by on renoxis.brokerages (created_by);
create index if not exists platform_commission_record_id on renoxis.platform_commission (record_id);
create index if not exists renoxis_notes_author on renoxis.renoxis_notes (author_id);
create index if not exists renoxis_notes_record on renoxis.renoxis_notes (record_id);
create index if not exists renoxis_outbox_approved_by on renoxis.renoxis_outbox (approved_by);
create index if not exists renoxis_outbox_author on renoxis.renoxis_outbox (author_id);
create index if not exists renoxis_records_owner_agent on renoxis.renoxis_records (owner_agent_id);

-- Balance moves only while the ledger function holds this transaction flag.
create or replace function renoxis_private.guard_balance()
returns trigger
language plpgsql
security definer
set search_path = renoxis, pg_temp
as $$
begin
  if new.ixis_balance is distinct from old.ixis_balance
     and current_setting('renoxis.ledger', true) is distinct from 'on' then
    raise exception 'Office Ixis balance can only change through the ledger.';
  end if;
  return new;
end $$;
drop trigger if exists renoxis_guard_balance on renoxis.brokerages;
create trigger renoxis_guard_balance
  before update on renoxis.brokerages
  for each row execute function renoxis_private.guard_balance();

create or replace function renoxis_private.on_brokerage_created()
returns trigger
language plpgsql
security definer
set search_path = renoxis, pg_temp
as $$
begin
  insert into renoxis.brokerage_members (brokerage_id, user_id, email, role, status, invited_by, joined_at)
  values (
    new.id,
    new.created_by,
    lower(coalesce(auth.jwt() ->> 'email', 'owner@unknown.invalid')),
    'owner',
    'active',
    new.created_by,
    now()
  );
  return new;
end $$;
drop trigger if exists renoxis_brokerage_owner on renoxis.brokerages;
create trigger renoxis_brokerage_owner
  after insert on renoxis.brokerages
  for each row execute function renoxis_private.on_brokerage_created();

create or replace function renoxis_private.keep_owner()
returns trigger
language plpgsql
security definer
set search_path = renoxis, pg_temp
as $$
begin
  if old.role = 'owner' and old.status = 'active'
     and (new.role <> 'owner' or new.status <> 'active')
     and (
       select count(*) from renoxis.brokerage_members
       where brokerage_id = old.brokerage_id and role = 'owner' and status = 'active' and id <> old.id
     ) < 1 then
    raise exception 'The office needs one active owner.';
  end if;
  return new;
end $$;
drop trigger if exists renoxis_keep_owner on renoxis.brokerage_members;
create trigger renoxis_keep_owner
  before update on renoxis.brokerage_members
  for each row execute function renoxis_private.keep_owner();

create or replace function renoxis_private.member_role(bid uuid)
returns text
language sql
stable
security definer
set search_path = renoxis, pg_temp
as $$
  select role from renoxis.brokerage_members
  where brokerage_id = bid and user_id = (select auth.uid()) and status = 'active'
  limit 1;
$$;

-- Sketch matched by lib/renoxis/access.ts canReadRecord.
create or replace function renoxis_private.can_read_record(bid uuid, owner_agent uuid, visibility text, author uuid)
returns boolean
language sql
stable
security definer
set search_path = renoxis, pg_temp
as $$
  select case
    when (select auth.uid()) is null then false
    when renoxis_private.member_role(bid) is null then false
    when author = (select auth.uid()) then true
    when renoxis_private.member_role(bid) in ('owner', 'broker') then true
    when visibility = 'firm' then true
    when visibility = 'book' and owner_agent = (select auth.uid()) then true
    else false
  end;
$$;

create or replace function renoxis_private.can_read_note(bid uuid, author uuid, shared boolean)
returns boolean
language sql
stable
security definer
set search_path = renoxis, pg_temp
as $$
  select case
    when (select auth.uid()) is null then false
    when renoxis_private.member_role(bid) is null then false
    when author = (select auth.uid()) then true
    when renoxis_private.member_role(bid) in ('owner', 'broker') then true
    when shared then true
    else false
  end;
$$;

create or replace function renoxis_private.debit_ixis(bid uuid, sku text, ref text)
returns jsonb
language plpgsql
security definer
set search_path = renoxis, pg_temp
as $$
declare
  uid uuid := (select auth.uid());
  actor text;
  cost integer;
  bal integer;
  show_balance boolean;
  existing uuid;
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Sign in to use your workspace.');
  end if;
  actor := renoxis_private.member_role(bid);
  if actor is null then
    return jsonb_build_object('ok', false, 'error', 'You are not an active member of this office.');
  end if;
  cost := case sku
    when 'property_lookup' then 0  -- free (Awad, 2026-12-09): typed facts only, no data source yet
    when 'track_contact' then 0
    when 'email_draft' then 50
    when 'offer_letter' then 100
    else null
  end;
  if cost is null then
    return jsonb_build_object('ok', false, 'error', 'Unknown Ixis action.');
  end if;
  show_balance := actor in ('owner', 'broker');
  if ref is not null and char_length(ref) > 0 then
    select id into existing from renoxis.brokerage_ixis_ledger
    where brokerage_id = bid and brokerage_ixis_ledger.sku = debit_ixis.sku and brokerage_ixis_ledger.ref = debit_ixis.ref
    limit 1;
    if existing is not null then
      select ixis_balance into bal from renoxis.brokerages where id = bid;
      return jsonb_build_object('ok', true, 'idempotent', true, 'cost', cost, 'balance', case when show_balance then bal else null end, 'billed_to_office', true);
    end if;
  end if;
  perform set_config('renoxis.ledger', 'on', true);
  update renoxis.brokerages
    set ixis_balance = ixis_balance - cost, updated_at = now()
    where id = bid and ixis_balance >= cost
    returning ixis_balance into bal;
  if bal is null then
    select ixis_balance into bal from renoxis.brokerages where id = bid;
    return jsonb_build_object(
      'ok', false,
      'error', 'INSUFFICIENT',
      'cost', cost,
      'balance', case when show_balance then bal else null end,
      'billed_to_office', true,
      'shortfall', greatest(cost - coalesce(bal, 0), 0)
    );
  end if;
  insert into renoxis.brokerage_ixis_ledger (brokerage_id, sku, amount_ixis, actor_user_id, ref)
  values (bid, sku, -cost, uid, nullif(ref, ''));
  return jsonb_build_object('ok', true, 'idempotent', false, 'cost', cost, 'balance', case when show_balance then bal else null end, 'billed_to_office', true);
end $$;

create or replace function renoxis_private.grant_ixis(bid uuid, amount integer, note text)
returns jsonb
language plpgsql
security definer
set search_path = renoxis, pg_temp
as $$
declare
  uid uuid := (select auth.uid());
  bal integer;
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Sign in to use your workspace.');
  end if;
  if renoxis_private.member_role(bid) is distinct from 'owner' then
    return jsonb_build_object('ok', false, 'error', 'Only an owner can record an office grant.');
  end if;
  if amount is null or amount < 1 or amount > 1000000 then
    return jsonb_build_object('ok', false, 'error', 'Grant must be from 1 to 1,000,000 Ixis.');
  end if;
  perform set_config('renoxis.ledger', 'on', true);
  update renoxis.brokerages
    set ixis_balance = ixis_balance + amount, updated_at = now()
    where id = bid
    returning ixis_balance into bal;
  if bal is null then
    return jsonb_build_object('ok', false, 'error', 'Office not found.');
  end if;
  insert into renoxis.brokerage_ixis_ledger (brokerage_id, sku, amount_ixis, actor_user_id, ref)
  values (bid, 'office_grant', amount, uid, gen_random_uuid()::text);
  return jsonb_build_object('ok', true, 'balance', bal, 'amount', amount);
end $$;

create or replace function renoxis_private.accept_invite(raw_token text)
returns jsonb
language plpgsql
security definer
set search_path = renoxis, extensions, pg_temp
as $$
declare
  uid uuid := (select auth.uid());
  email text := lower(coalesce(auth.jwt() ->> 'email', ''));
  inv renoxis.brokerage_invites%rowtype;
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Sign in to use your workspace.');
  end if;
  if email = '' then
    return jsonb_build_object('ok', false, 'error', 'Your account has no email address.');
  end if;
  if raw_token is null or char_length(raw_token) < 20 or char_length(raw_token) > 200 then
    return jsonb_build_object('ok', false, 'error', 'This invite is invalid or expired.');
  end if;
  select * into inv from renoxis.brokerage_invites
  where token_hash = encode(extensions.digest(raw_token, 'sha256'), 'hex')
    and accepted_at is null
    and expires_at > now();
  if inv.id is null then
    return jsonb_build_object('ok', false, 'error', 'This invite is invalid or expired.');
  end if;
  if lower(inv.email) <> email then
    return jsonb_build_object('ok', false, 'error', 'Sign in with the invited email address.');
  end if;
  insert into renoxis.brokerage_members (brokerage_id, user_id, email, role, status, invited_by, joined_at)
  values (inv.brokerage_id, uid, email, inv.role, 'active', inv.invited_by, now())
  on conflict (brokerage_id, email) do update
    set user_id = excluded.user_id,
        status = 'active',
        joined_at = coalesce(renoxis.brokerage_members.joined_at, now()),
        role = case
          when renoxis.brokerage_members.role = 'owner' then renoxis.brokerage_members.role
          else excluded.role
        end;
  update renoxis.brokerage_invites set accepted_at = now() where id = inv.id;
  return jsonb_build_object('ok', true, 'brokerage_id', inv.brokerage_id, 'role', inv.role);
end $$;

create or replace function renoxis_private.record_platform_commission(target uuid)
returns jsonb
language plpgsql
security definer
set search_path = renoxis, pg_temp
as $$
declare
  uid uuid := (select auth.uid());
  rec renoxis.renoxis_records%rowtype;
  fee numeric;
  cut numeric;
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Sign in to use your workspace.');
  end if;
  select * into rec from renoxis.renoxis_records where id = target;
  if rec.id is null or rec.kind <> 'transaction' or rec.brokerage_id is null then
    return jsonb_build_object('ok', false, 'skipped', true);
  end if;
  if rec.user_id <> uid and renoxis_private.member_role(rec.brokerage_id) not in ('owner', 'broker') then
    return jsonb_build_object('ok', false, 'error', 'You cannot record commission on this deal.');
  end if;
  if coalesce(rec.data ->> 'status', '') <> 'Closed' then
    return jsonb_build_object('ok', false, 'skipped', true);
  end if;
  fee := nullif(rec.data ->> 'commission', '')::numeric;
  if fee is null or fee < 0 then
    return jsonb_build_object('ok', false, 'skipped', true);
  end if;
  cut := round(fee * 500 / 10000, 2);
  insert into renoxis.platform_commission (brokerage_id, record_id, fee_base, bps, amount, status)
  values (rec.brokerage_id, rec.id, fee, 500, cut, 'pending')
  on conflict (brokerage_id, record_id) do update
    set fee_base = excluded.fee_base, amount = excluded.amount
    where renoxis.platform_commission.status = 'pending';
  return jsonb_build_object('ok', true, 'bps', 500, 'fee_base', fee, 'amount', cut, 'status', 'pending');
end $$;

create or replace function renoxis_private.office_snapshot()
returns jsonb
language sql
stable
security definer
set search_path = renoxis, pg_temp
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', b.id,
    'name', b.name,
    'slug', b.slug,
    'status', b.status,
    'role', m.role,
    'balance', case when m.role in ('owner', 'broker') then b.ixis_balance else null end,
    'billedToOffice', true
  ) order by b.created_at), '[]'::jsonb)
  from renoxis.brokerage_members m
  join renoxis.brokerages b on b.id = m.brokerage_id
  where m.user_id = (select auth.uid()) and m.status = 'active';
$$;

-- Thin public wrappers. Invoker only; privileged work stays in renoxis_private.
create or replace function renoxis.renoxis_debit_ixis(bid uuid, sku text, ref text)
returns jsonb language sql volatile security invoker
set search_path = renoxis, renoxis_private, pg_temp
as $$ select renoxis_private.debit_ixis(bid, sku, ref); $$;

create or replace function renoxis.renoxis_grant_ixis(bid uuid, amount integer, note text)
returns jsonb language sql volatile security invoker
set search_path = renoxis, renoxis_private, pg_temp
as $$ select renoxis_private.grant_ixis(bid, amount, note); $$;

create or replace function renoxis.renoxis_accept_invite(token text)
returns jsonb language sql volatile security invoker
set search_path = renoxis, renoxis_private, pg_temp
as $$ select renoxis_private.accept_invite(token); $$;

create or replace function renoxis.renoxis_record_platform_commission(record_id uuid)
returns jsonb language sql volatile security invoker
set search_path = renoxis, renoxis_private, pg_temp
as $$ select renoxis_private.record_platform_commission(record_id); $$;

create or replace function renoxis.renoxis_office_snapshot()
returns jsonb language sql stable security invoker
set search_path = renoxis, renoxis_private, pg_temp
as $$ select renoxis_private.office_snapshot(); $$;

revoke all on all functions in schema renoxis_private from public, anon;
grant execute on all functions in schema renoxis_private to authenticated, service_role;
revoke all on function renoxis.renoxis_debit_ixis(uuid, text, text) from public, anon;
revoke all on function renoxis.renoxis_grant_ixis(uuid, integer, text) from public, anon;
revoke all on function renoxis.renoxis_accept_invite(text) from public, anon;
revoke all on function renoxis.renoxis_record_platform_commission(uuid) from public, anon;
revoke all on function renoxis.renoxis_office_snapshot() from public, anon;
grant execute on function renoxis.renoxis_debit_ixis(uuid, text, text) to authenticated;
grant execute on function renoxis.renoxis_grant_ixis(uuid, integer, text) to authenticated;
grant execute on function renoxis.renoxis_accept_invite(text) to authenticated;
grant execute on function renoxis.renoxis_record_platform_commission(uuid) to authenticated;
grant execute on function renoxis.renoxis_office_snapshot() to authenticated;

alter table renoxis.brokerages enable row level security;
alter table renoxis.brokerage_members enable row level security;
alter table renoxis.brokerage_invites enable row level security;
alter table renoxis.renoxis_notes enable row level security;
alter table renoxis.brokerage_ixis_ledger enable row level security;
alter table renoxis.platform_commission enable row level security;
alter table renoxis.renoxis_outbox enable row level security;

revoke all on renoxis.brokerages from anon, authenticated;
grant select (id, name, slug, created_by, status, settings, created_at, updated_at) on renoxis.brokerages to authenticated;
grant insert (name, slug, created_by, status, settings) on renoxis.brokerages to authenticated;
grant update (name, settings, updated_at) on renoxis.brokerages to authenticated;
grant all on renoxis.brokerages to service_role;

revoke all on renoxis.brokerage_members from anon, authenticated;
grant select, update (role, status) on renoxis.brokerage_members to authenticated;
grant all on renoxis.brokerage_members to service_role;

revoke all on renoxis.brokerage_invites from anon, authenticated;
grant select (id, brokerage_id, email, role, expires_at, accepted_at, invited_by, created_at),
      insert (brokerage_id, email, role, token_hash, invited_by, expires_at)
  on renoxis.brokerage_invites to authenticated;
grant all on renoxis.brokerage_invites to service_role;

revoke all on renoxis.renoxis_notes from anon, authenticated;
grant select, insert, update on renoxis.renoxis_notes to authenticated;
grant all on renoxis.renoxis_notes to service_role;

revoke all on renoxis.brokerage_ixis_ledger from anon, authenticated;
grant select on renoxis.brokerage_ixis_ledger to authenticated;
grant all on renoxis.brokerage_ixis_ledger to service_role;

revoke all on renoxis.platform_commission from anon, authenticated;
grant select on renoxis.platform_commission to authenticated;
grant all on renoxis.platform_commission to service_role;

revoke all on renoxis.renoxis_outbox from anon, authenticated;
grant select, insert, update on renoxis.renoxis_outbox to authenticated;
grant all on renoxis.renoxis_outbox to service_role;

drop policy if exists renoxis_brokerage_read on renoxis.brokerages;
create policy renoxis_brokerage_read on renoxis.brokerages
  for select to authenticated
  using (renoxis_private.member_role(id) is not null);
drop policy if exists renoxis_brokerage_insert on renoxis.brokerages;
create policy renoxis_brokerage_insert on renoxis.brokerages
  for insert to authenticated
  with check ((select auth.uid()) = created_by and status = 'active');
drop policy if exists renoxis_brokerage_update on renoxis.brokerages;
create policy renoxis_brokerage_update on renoxis.brokerages
  for update to authenticated
  using (renoxis_private.member_role(id) = 'owner')
  with check (renoxis_private.member_role(id) = 'owner');

drop policy if exists renoxis_member_read on renoxis.brokerage_members;
create policy renoxis_member_read on renoxis.brokerage_members
  for select to authenticated
  using (renoxis_private.member_role(brokerage_id) is not null);
drop policy if exists renoxis_member_update on renoxis.brokerage_members;
create policy renoxis_member_update on renoxis.brokerage_members
  for update to authenticated
  using (
    renoxis_private.member_role(brokerage_id) = 'owner'
    or (
      renoxis_private.member_role(brokerage_id) = 'broker'
      and role in ('agent', 'assistant')
    )
  )
  with check (
    renoxis_private.member_role(brokerage_id) = 'owner'
    or (
      renoxis_private.member_role(brokerage_id) = 'broker'
      and role in ('agent', 'assistant')
      and status in ('active', 'invited', 'removed')
    )
  );

drop policy if exists renoxis_invite_read on renoxis.brokerage_invites;
create policy renoxis_invite_read on renoxis.brokerage_invites
  for select to authenticated
  using (renoxis_private.member_role(brokerage_id) in ('owner', 'broker'));
drop policy if exists renoxis_invite_insert on renoxis.brokerage_invites;
create policy renoxis_invite_insert on renoxis.brokerage_invites
  for insert to authenticated
  with check (
    invited_by = (select auth.uid())
    and expires_at > now()
    and expires_at < now() + interval '30 days'
    and (
      (renoxis_private.member_role(brokerage_id) = 'owner')
      or (renoxis_private.member_role(brokerage_id) = 'broker' and role in ('agent', 'assistant'))
    )
  );

-- Personal rows stay on renoxis_owner. This boundary stops a member from writing another office.
drop policy if exists renoxis_team_boundary on renoxis.renoxis_records;
create policy renoxis_team_boundary on renoxis.renoxis_records
  as restrictive
  for all to authenticated
  using (
    brokerage_id is null
    or renoxis_private.can_read_record(brokerage_id, owner_agent_id, visibility, user_id)
  )
  with check (
    brokerage_id is null
    or (
      user_id = (select auth.uid())
      and renoxis_private.member_role(brokerage_id) is not null
      and (
        renoxis_private.member_role(brokerage_id) in ('owner', 'broker')
        or (owner_agent_id = (select auth.uid()) and visibility in ('book', 'private'))
      )
    )
  );
drop policy if exists renoxis_team_read on renoxis.renoxis_records;
create policy renoxis_team_read on renoxis.renoxis_records
  for select to authenticated
  using (
    brokerage_id is not null
    and renoxis_private.can_read_record(brokerage_id, owner_agent_id, visibility, user_id)
  );

drop policy if exists renoxis_note_read on renoxis.renoxis_notes;
create policy renoxis_note_read on renoxis.renoxis_notes
  for select to authenticated
  using (renoxis_private.can_read_note(brokerage_id, author_id, shared));
drop policy if exists renoxis_note_insert on renoxis.renoxis_notes;
create policy renoxis_note_insert on renoxis.renoxis_notes
  for insert to authenticated
  with check (author_id = (select auth.uid()) and renoxis_private.member_role(brokerage_id) is not null);
drop policy if exists renoxis_note_update on renoxis.renoxis_notes;
create policy renoxis_note_update on renoxis.renoxis_notes
  for update to authenticated
  using (author_id = (select auth.uid()))
  with check (author_id = (select auth.uid()));

drop policy if exists renoxis_ledger_read on renoxis.brokerage_ixis_ledger;
create policy renoxis_ledger_read on renoxis.brokerage_ixis_ledger
  for select to authenticated
  using (renoxis_private.member_role(brokerage_id) in ('owner', 'broker'));

drop policy if exists renoxis_commission_read on renoxis.platform_commission;
create policy renoxis_commission_read on renoxis.platform_commission
  for select to authenticated
  using (renoxis_private.member_role(brokerage_id) is not null);

drop policy if exists renoxis_outbox_read on renoxis.renoxis_outbox;
create policy renoxis_outbox_read on renoxis.renoxis_outbox
  for select to authenticated
  using (
    renoxis_private.member_role(brokerage_id) in ('owner', 'broker')
    or author_id = (select auth.uid())
  );
drop policy if exists renoxis_outbox_insert on renoxis.renoxis_outbox;
create policy renoxis_outbox_insert on renoxis.renoxis_outbox
  for insert to authenticated
  with check (
    author_id = (select auth.uid())
    and approved = false
    and status = 'draft'
    and provider = 'not_configured'
    and renoxis_private.member_role(brokerage_id) is not null
  );
drop policy if exists renoxis_outbox_author on renoxis.renoxis_outbox;
create policy renoxis_outbox_author on renoxis.renoxis_outbox
  for update to authenticated
  using (author_id = (select auth.uid()) and approved = false)
  with check (author_id = (select auth.uid()) and approved = false and status in ('draft', 'pending_approve'));
drop policy if exists renoxis_outbox_approver on renoxis.renoxis_outbox;
create policy renoxis_outbox_approver on renoxis.renoxis_outbox
  for update to authenticated
  using (renoxis_private.member_role(brokerage_id) in ('owner', 'broker'))
  with check (
    renoxis_private.member_role(brokerage_id) in ('owner', 'broker')
    and status in ('draft', 'pending_approve', 'approved', 'rejected')
    and provider in ('not_configured', 'blocked')
  );

-- >>> supabase/property_lookup_free.sql
-- Property lookup currently saves the facts the agent typed; it queries no property-data source.
-- Charging 25 Ixis for that is not defensible. Free until a real lookup exists.
create or replace function renoxis_private.debit_ixis(bid uuid, sku text, ref text)
returns jsonb
language plpgsql
security definer
set search_path = renoxis, pg_temp
as $$
declare
  uid uuid := (select auth.uid());
  actor text;
  cost integer;
  bal integer;
  show_balance boolean;
  existing uuid;
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Sign in to use your workspace.');
  end if;
  actor := renoxis_private.member_role(bid);
  if actor is null then
    return jsonb_build_object('ok', false, 'error', 'You are not an active member of this office.');
  end if;
  cost := case sku
    when 'property_lookup' then 0  -- saves typed facts only; no data source yet → free until real
    when 'track_contact' then 0
    when 'email_draft' then 50
    when 'offer_letter' then 100
    else null
  end;
  if cost is null then
    return jsonb_build_object('ok', false, 'error', 'Unknown Ixis action.');
  end if;
  show_balance := actor in ('owner', 'broker');
  if ref is not null and char_length(ref) > 0 then
    select id into existing from renoxis.brokerage_ixis_ledger
    where brokerage_id = bid and brokerage_ixis_ledger.sku = debit_ixis.sku and brokerage_ixis_ledger.ref = debit_ixis.ref
    limit 1;
    if existing is not null then
      select ixis_balance into bal from renoxis.brokerages where id = bid;
      return jsonb_build_object('ok', true, 'idempotent', true, 'cost', cost, 'balance', case when show_balance then bal else null end, 'billed_to_office', true);
    end if;
  end if;
  perform set_config('renoxis.ledger', 'on', true);
  update renoxis.brokerages
    set ixis_balance = ixis_balance - cost, updated_at = now()
    where id = bid and ixis_balance >= cost
    returning ixis_balance into bal;
  if bal is null then
    select ixis_balance into bal from renoxis.brokerages where id = bid;
    return jsonb_build_object(
      'ok', false,
      'error', 'INSUFFICIENT',
      'cost', cost,
      'balance', case when show_balance then bal else null end,
      'billed_to_office', true,
      'shortfall', greatest(cost - coalesce(bal, 0), 0)
    );
  end if;
  insert into renoxis.brokerage_ixis_ledger (brokerage_id, sku, amount_ixis, actor_user_id, ref)
  values (bid, sku, -cost, uid, nullif(ref, ''));
  return jsonb_build_object('ok', true, 'idempotent', false, 'cost', cost, 'balance', case when show_balance then bal else null end, 'billed_to_office', true);
end $$;

-- >>> supabase/migrations/20260925024222_seat_payment_attempts.sql
-- Stage each purchase durably; active access changes only after Wallet confirms capture.
-- Additive and service-role only. Existing paid seats are preserved.
-- begin; (one transaction for the whole bundle)
create table if not exists renoxis.renoxis_seat_attempts (
 user_id uuid not null references auth.users(id) on delete cascade,
 intent text not null check (intent in ('activate','monthly')),
 attempt_id text not null check (attempt_id ~ '^[A-Za-z0-9_-]{8,40}$'),
 reservation_id text not null unique,
 status text not null default 'pending' check (status in ('pending','complete','released')),
 base_version integer not null,
 activated_at timestamptz,
 seat_period_end timestamptz,
 receipt_id text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 primary key(user_id,intent,attempt_id)
);
create unique index if not exists renoxis_one_pending_seat_attempt on renoxis.renoxis_seat_attempts(user_id) where status='pending';
alter table renoxis.renoxis_seat_attempts enable row level security;
revoke all on renoxis.renoxis_seat_attempts from public, anon, authenticated;
grant all on renoxis.renoxis_seat_attempts to service_role;

create or replace function renoxis.renoxis_stage_seat(p_user_id uuid,p_intent text,p_attempt_id text,p_reservation_id text)
returns jsonb language plpgsql security definer set search_path = renoxis,pg_temp as $$
declare s renoxis.renoxis_entitlements%rowtype; a renoxis.renoxis_seat_attempts%rowtype; next_activation timestamptz; next_end timestamptz;
begin
 if p_intent is null or p_attempt_id is null or p_intent not in ('activate','monthly') or p_attempt_id !~ '^[A-Za-z0-9_-]{8,40}$' or nullif(p_reservation_id,'') is null then raise exception 'Invalid seat attempt'; end if;
 insert into renoxis.renoxis_entitlements(user_id,source) values(p_user_id,'wallet_capture') on conflict(user_id) do nothing;
 select * into s from renoxis.renoxis_entitlements where user_id=p_user_id for update;
 select * into a from renoxis.renoxis_seat_attempts where user_id=p_user_id and intent=p_intent and attempt_id=p_attempt_id;
 if found then
  if a.reservation_id <> p_reservation_id then raise exception 'Reservation does not match attempt'; end if;
  if a.status='released' then return jsonb_build_object('error','RELEASED'); end if;
  return jsonb_build_object('status',a.status,'activatedAt',a.activated_at,'seatPeriodEnd',a.seat_period_end,'source','wallet_capture');
 end if;
 if exists(select 1 from renoxis.renoxis_seat_attempts where user_id=p_user_id and status='pending') then return jsonb_build_object('error','PENDING'); end if;
 next_activation:=s.activated_at; next_end:=s.seat_period_end;
 if p_intent='activate' then
  if s.activated_at is not null then return jsonb_build_object('error','ALREADY_ACTIVATED'); end if;
  next_activation:=now();
 else
  if s.activated_at is null then return jsonb_build_object('error','ACTIVATE_FIRST'); end if;
  next_end:=greatest(now(),s.seat_period_end)+interval '720 hours';
 end if;
 insert into renoxis.renoxis_seat_attempts(user_id,intent,attempt_id,reservation_id,base_version,activated_at,seat_period_end)
 values(p_user_id,p_intent,p_attempt_id,p_reservation_id,s.version,next_activation,next_end);
 return jsonb_build_object('status','pending','activatedAt',next_activation,'seatPeriodEnd',next_end,'source','wallet_capture');
end $$;

create or replace function renoxis.renoxis_settle_seat(p_user_id uuid,p_intent text,p_attempt_id text,p_reservation_id text,p_captured boolean,p_receipt_id text default null)
returns jsonb language plpgsql security definer set search_path = renoxis,pg_temp as $$
declare s renoxis.renoxis_entitlements%rowtype; a renoxis.renoxis_seat_attempts%rowtype;
begin
 if p_captured is null then raise exception 'Capture status required'; end if;
 select * into s from renoxis.renoxis_entitlements where user_id=p_user_id for update;
 select * into a from renoxis.renoxis_seat_attempts where user_id=p_user_id and intent=p_intent and attempt_id=p_attempt_id for update;
 if not found or a.reservation_id <> p_reservation_id then raise exception 'Unknown seat attempt'; end if;
 if a.status='complete' then
  -- A late failed response must never revoke a completed purchase.
  return jsonb_build_object('status','complete','activatedAt',s.activated_at,'seatPeriodEnd',s.seat_period_end,'source','wallet_capture','receiptId',a.receipt_id);
 end if;
 if a.status='released' then
  if p_captured then raise exception 'Released attempt requires reconciliation'; end if;
  return jsonb_build_object('status','released');
 end if;
 if p_captured then
  if nullif(p_receipt_id,'') is null then raise exception 'Capture receipt required'; end if;
  if s.version <> a.base_version then raise exception 'Seat changed; reconcile captured payment'; end if;
  update renoxis.renoxis_entitlements set activated_at=a.activated_at,seat_period_end=a.seat_period_end,last_receipt_id=p_receipt_id,version=version+1,updated_at=now() where user_id=p_user_id;
  update renoxis.renoxis_seat_attempts set status='complete',receipt_id=p_receipt_id,updated_at=now() where user_id=p_user_id and intent=p_intent and attempt_id=p_attempt_id;
  return jsonb_build_object('status','complete','activatedAt',a.activated_at,'seatPeriodEnd',a.seat_period_end,'source','wallet_capture','receiptId',p_receipt_id);
 end if;
 -- Release only this pending attempt. There is no active access to roll back.
 update renoxis.renoxis_seat_attempts set status='released',updated_at=now() where user_id=p_user_id and intent=p_intent and attempt_id=p_attempt_id;
 return jsonb_build_object('status','released');
end $$;
revoke all on function renoxis.renoxis_stage_seat(uuid,text,text,text) from public,anon,authenticated;
revoke all on function renoxis.renoxis_settle_seat(uuid,text,text,text,boolean,text) from public,anon,authenticated;
grant execute on function renoxis.renoxis_stage_seat(uuid,text,text,text) to service_role;
grant execute on function renoxis.renoxis_settle_seat(uuid,text,text,text,boolean,text) to service_role;
-- commit; (one transaction for the whole bundle)

-- >>> supabase/migrations/20261006120000_brokerage_office_wallet.sql
-- Brokerage office Wallet follow-up. Apply after supabase/brokerage.sql.
-- Do not run this against production from the app. A person applies it in Supabase.
-- Live Cixy jobs bill the brokerage owner's Apixis Wallet from the Renoxis server.
-- brokerages.ixis_balance is not that Wallet. This only keeps the old price check
-- and lets a manager remove an agent or assistant.

-- begin; (one transaction for the whole bundle)

create or replace function renoxis_private.debit_ixis(bid uuid, sku text, ref text)
returns jsonb
language plpgsql
security definer
set search_path = renoxis, pg_temp
as $$
declare
  uid uuid := (select auth.uid());
  actor text;
  cost integer;
  bal integer;
  show_balance boolean;
  existing uuid;
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Sign in to use your workspace.');
  end if;
  actor := renoxis_private.member_role(bid);
  if actor is null then
    return jsonb_build_object('ok', false, 'error', 'You are not an active member of this office.');
  end if;
  cost := case sku
    when 'property_lookup' then 25
    when 'track_contact' then 0
    when 'email_draft' then 50
    when 'offer_letter' then 100
    else null
  end;
  if cost is null then
    return jsonb_build_object('ok', false, 'error', 'Unknown Ixis action.');
  end if;
  show_balance := actor in ('owner', 'broker');
  if ref is not null and char_length(ref) > 0 then
    select id into existing from renoxis.brokerage_ixis_ledger
    where brokerage_id = bid and brokerage_ixis_ledger.sku = debit_ixis.sku and brokerage_ixis_ledger.ref = debit_ixis.ref
    limit 1;
    if existing is not null then
      select ixis_balance into bal from renoxis.brokerages where id = bid;
      return jsonb_build_object('ok', true, 'idempotent', true, 'cost', cost, 'balance', case when show_balance then bal else null end, 'billed_to_office', true);
    end if;
  end if;
  perform set_config('renoxis.ledger', 'on', true);
  update renoxis.brokerages
    set ixis_balance = ixis_balance - cost, updated_at = now()
    where id = bid and ixis_balance >= cost
    returning ixis_balance into bal;
  if bal is null then
    select ixis_balance into bal from renoxis.brokerages where id = bid;
    return jsonb_build_object(
      'ok', false,
      'error', 'INSUFFICIENT',
      'cost', cost,
      'balance', case when show_balance then bal else null end,
      'billed_to_office', true,
      'shortfall', greatest(cost - coalesce(bal, 0), 0)
    );
  end if;
  insert into renoxis.brokerage_ixis_ledger (brokerage_id, sku, amount_ixis, actor_user_id, ref)
  values (bid, sku, -cost, uid, nullif(ref, ''));
  return jsonb_build_object('ok', true, 'idempotent', false, 'cost', cost, 'balance', case when show_balance then bal else null end, 'billed_to_office', true);
end $$;

drop policy if exists renoxis_member_update on renoxis.brokerage_members;
create policy renoxis_member_update on renoxis.brokerage_members
  for update to authenticated
  using (
    renoxis_private.member_role(brokerage_id) = 'owner'
    or (
      renoxis_private.member_role(brokerage_id) = 'broker'
      and role in ('agent', 'assistant')
    )
  )
  with check (
    renoxis_private.member_role(brokerage_id) = 'owner'
    or (
      renoxis_private.member_role(brokerage_id) = 'broker'
      and role in ('agent', 'assistant')
      and status in ('active', 'invited', 'removed')
    )
  );

-- commit; (one transaction for the whole bundle)

-- >>> supabase/migrations/20261019120000_stripe_seat_card.sql
-- Card seat grants. Not applied by the change that added this file.
-- Service role only. Existing Wallet rows stay source wallet_capture.
-- begin; (one transaction for the whole bundle)

alter table renoxis.renoxis_entitlements
  add column if not exists stripe_customer_id text,
  add column if not exists stripe_subscription_id text;

do $$
declare r record;
begin
  for r in
    select con.conname
    from pg_constraint con
    join pg_class rel on rel.oid = con.conrelid
    join pg_namespace nsp on nsp.oid = rel.relnamespace
    where nsp.nspname = 'renoxis'
      and rel.relname = 'renoxis_entitlements'
      and con.contype = 'c'
      and pg_get_constraintdef(con.oid) ilike '%source%'
  loop
    execute format('alter table renoxis.renoxis_entitlements drop constraint %I', r.conname);
  end loop;
end $$;

alter table renoxis.renoxis_entitlements
  add constraint renoxis_entitlements_source_check
  check (source in ('wallet_capture', 'card'));

create unique index if not exists renoxis_entitlements_stripe_subscription
  on renoxis.renoxis_entitlements (stripe_subscription_id)
  where stripe_subscription_id is not null;

create table if not exists renoxis.renoxis_stripe_events (
  event_id text primary key,
  event_type text not null,
  created_at timestamptz not null default now()
);
alter table renoxis.renoxis_stripe_events enable row level security;
revoke all on renoxis.renoxis_stripe_events from public, anon, authenticated;
grant all on renoxis.renoxis_stripe_events to service_role;

-- commit; (one transaction for the whole bundle)

