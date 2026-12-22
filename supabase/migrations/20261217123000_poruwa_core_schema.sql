-- Poruwa Events: foundational schema and least-privilege access model.
-- Apply only to a new/approved Supabase project after reviewing this migration.
-- No live project is connected by this artifact.

begin;

create schema if not exists private;

-- Enums are intentionally extensible through later migrations, not client writes.
create type public.invitation_status as enum ('draft', 'pending_review', 'approved', 'published', 'archived');
create type public.invitation_visibility as enum ('public', 'unlisted', 'password', 'private');
create type public.order_status as enum ('draft', 'pending_payment', 'paid', 'in_progress', 'delivered', 'cancelled', 'refunded');
create type public.payment_status as enum ('pending', 'submitted', 'verified', 'rejected', 'refunded', 'failed');
create type public.payment_method as enum ('payhere', 'bank_transfer');
create type public.rsvp_status as enum ('pending', 'attending', 'not_attending', 'maybe');
create type public.data_request_type as enum ('export', 'deletion');
create type public.data_request_status as enum ('pending', 'approved', 'rejected', 'processing', 'completed');

-- Profiles are created by a trusted Auth trigger/backend, never by trusting user metadata.
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  email_verified_at timestamptz,
  phone_e164 text,
  phone_verified_at timestamptz,
  preferred_language text not null default 'auto' check (preferred_language in ('auto','en','si','ta')),
  preferred_currency text not null default 'LKR' check (preferred_currency ~ '^[A-Z]{3}$'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.roles (
  id smallint generated always as identity primary key,
  role_key text not null unique,
  description text not null default ''
);

create table public.permissions (
  id smallint generated always as identity primary key,
  permission_key text not null unique,
  description text not null default ''
);

create table public.role_permissions (
  role_id smallint not null references public.roles(id) on delete cascade,
  permission_id smallint not null references public.permissions(id) on delete cascade,
  primary key (role_id, permission_id)
);

create table public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role_id smallint not null references public.roles(id) on delete restrict,
  assigned_by uuid references auth.users(id) on delete set null,
  assigned_at timestamptz not null default now(),
  is_active boolean not null default true,
  primary key (user_id, role_id)
);
create index user_roles_user_active_idx on public.user_roles(user_id) where is_active;

insert into public.roles (role_key, description) values
 ('owner', 'Business owner with all platform permissions'),
 ('admin', 'Administrator with explicitly assigned permissions'),
 ('designer', 'Invitation design and fulfilment staff'),
 ('support', 'Customer support staff')
on conflict (role_key) do nothing;

insert into public.permissions (permission_key, description) values
 ('profiles.read_any', 'Read customer profiles for support/admin purposes'),
 ('invitations.read_any', 'Read all invitations'),
 ('invitations.manage', 'Review, edit and publish invitations'),
 ('orders.read_any', 'Read all customer orders'),
 ('orders.manage', 'Manage order fulfilment and status'),
 ('payments.read_any', 'Read payment records'),
 ('payments.verify', 'Verify bank transfer and payment status'),
 ('guests.read_any', 'Read guest lists and RSVP data'),
 ('guests.manage', 'Manage guest lists and seating'),
 ('packages.manage', 'Manage packages and pricing'),
 ('users.manage_roles', 'Assign and revoke staff roles'),
 ('data_requests.review', 'Review customer export/deletion requests'),
 ('audit.read', 'Read audit log'),
 ('storage.manage', 'Manage customer storage objects')
on conflict (permission_key) do nothing;

-- Owner role receives every permission. This does not assign the role to any user.
insert into public.role_permissions (role_id, permission_id)
select r.id, p.id from public.roles r cross join public.permissions p
where r.role_key = 'owner'
on conflict do nothing;

create table public.packages (
  id uuid primary key default gen_random_uuid(),
  package_key text not null unique,
  name jsonb not null,
  description jsonb not null default '{}'::jsonb,
  features jsonb not null default '[]'::jsonb,
  supported_products text[] not null default array['web']::text[],
  active boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.package_prices (
  id uuid primary key default gen_random_uuid(),
  package_id uuid not null references public.packages(id) on delete cascade,
  currency_code text not null check (currency_code ~ '^[A-Z]{3}$'),
  amount_minor bigint not null check (amount_minor >= 0),
  valid_from timestamptz not null default now(),
  valid_until timestamptz,
  created_at timestamptz not null default now(),
  check (valid_until is null or valid_until > valid_from),
  unique (package_id, currency_code, valid_from)
);

create table public.invitations (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete restrict,
  package_id uuid references public.packages(id) on delete set null,
  slug text not null unique check (slug ~ '^[a-z0-9][a-z0-9-]{2,79}$'),
  title text not null,
  event_type text not null,
  event_date timestamptz,
  timezone text not null default 'Asia/Colombo',
  language text not null default 'auto' check (language in ('auto','en','si','ta')),
  product_type text not null check (product_type in ('web','video','pdf','animated','custom')),
  status public.invitation_status not null default 'draft',
  visibility public.invitation_visibility not null default 'private',
  password_hash text,
  expires_at timestamptz,
  content jsonb not null default '{}'::jsonb,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((visibility = 'password' and password_hash is not null) or (visibility <> 'password' and password_hash is null)),
  check (status <> 'published' or published_at is not null)
);
create index invitations_owner_created_idx on public.invitations(owner_id, created_at desc);
create index invitations_status_idx on public.invitations(status, created_at desc);

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references auth.users(id) on delete restrict,
  invitation_id uuid references public.invitations(id) on delete set null,
  order_number bigint generated always as identity unique,
  status public.order_status not null default 'draft',
  currency_code text not null check (currency_code ~ '^[A-Z]{3}$'),
  subtotal_minor bigint not null default 0 check (subtotal_minor >= 0),
  discount_minor bigint not null default 0 check (discount_minor >= 0),
  total_minor bigint not null default 0 check (total_minor >= 0),
  customer_notes text,
  admin_notes text,
  requested_delivery_at timestamptz,
  delivered_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (discount_minor <= subtotal_minor),
  check (total_minor = subtotal_minor - discount_minor)
);
create index orders_customer_created_idx on public.orders(customer_id, created_at desc);

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete restrict,
  method public.payment_method not null,
  status public.payment_status not null default 'pending',
  amount_minor bigint not null check (amount_minor > 0),
  currency_code text not null check (currency_code ~ '^[A-Z]{3}$'),
  provider_reference text,
  bank_reference text,
  proof_storage_path text,
  verified_by uuid references auth.users(id) on delete set null,
  verified_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (method <> 'bank_transfer' or proof_storage_path is null or proof_storage_path !~ '^https?://')
);
create index payments_order_created_idx on public.payments(order_id, created_at desc);

create table public.guests (
  id uuid primary key default gen_random_uuid(),
  invitation_id uuid not null references public.invitations(id) on delete cascade,
  full_name text not null,
  email text,
  phone_e164 text,
  party_size smallint not null default 1 check (party_size between 1 and 20),
  table_label text,
  seat_label text,
  check_in_at timestamptz,
  check_in_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index guests_invitation_name_idx on public.guests(invitation_id, full_name);

create table public.rsvps (
  id uuid primary key default gen_random_uuid(),
  guest_id uuid not null unique references public.guests(id) on delete cascade,
  status public.rsvp_status not null default 'pending',
  party_size smallint not null default 1 check (party_size between 1 and 20),
  message text,
  responded_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.data_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete restrict,
  request_type public.data_request_type not null,
  status public.data_request_status not null default 'pending',
  reason text,
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  check ((status in ('approved','rejected','processing','completed') and reviewed_by is not null and reviewed_at is not null) or status = 'pending')
);
create index data_requests_user_created_idx on public.data_requests(user_id, created_at desc);

create table public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index audit_logs_created_idx on public.audit_logs(created_at desc);
create index audit_logs_actor_created_idx on public.audit_logs(actor_id, created_at desc);

-- Authorization helper is deliberately outside exposed schemas. It reads only server-assigned
-- role rows; user-editable auth.user_metadata is never used for authorization.
create or replace function private.has_permission(required_permission text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.user_roles ur
    join public.roles r on r.id = ur.role_id
    join public.role_permissions rp on rp.role_id = r.id
    join public.permissions p on p.id = rp.permission_id
    where ur.user_id = (select auth.uid())
      and ur.is_active
      and p.permission_key = required_permission
  );
$$;
revoke all on function private.has_permission(text) from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.has_permission(text) to authenticated;

-- All public-schema tables are RLS protected. Explicit grants are intentionally narrow.
do $$
declare t text;
begin
  foreach t in array array[
    'profiles','roles','permissions','role_permissions','user_roles','packages','package_prices',
    'invitations','orders','payments','guests','rsvps','data_requests','audit_logs'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from anon, authenticated', t);
  end loop;
end $$;

grant select on public.packages to anon, authenticated;
grant select on public.package_prices to anon, authenticated;
grant select on public.profiles to authenticated;
grant update (display_name, phone_e164, preferred_language, preferred_currency) on public.profiles to authenticated;
grant select on public.roles, public.permissions, public.role_permissions, public.user_roles to authenticated;
grant select, insert, delete on public.invitations to authenticated;
grant update (package_id, slug, title, event_type, event_date, timezone, language, product_type, visibility, password_hash, expires_at, content) on public.invitations to authenticated;
grant select, insert on public.orders to authenticated;
grant update (customer_notes, requested_delivery_at) on public.orders to authenticated;
grant select on public.payments to authenticated;
grant insert (order_id, method, amount_minor, currency_code, bank_reference, proof_storage_path) on public.payments to authenticated;
grant select, insert, update, delete on public.guests to authenticated;
grant select, insert, update on public.rsvps to authenticated;
grant select on public.data_requests to authenticated;
grant insert (user_id, request_type, reason) on public.data_requests to authenticated;
grant select on public.audit_logs to authenticated;

-- Public catalogue is read-only. Only active packages and their current prices are visible.
create policy packages_public_read on public.packages for select to anon, authenticated using (active);
create policy package_prices_public_read on public.package_prices for select to anon, authenticated
using (
  exists (select 1 from public.packages p where p.id = package_id and p.active)
  and valid_from <= now() and (valid_until is null or valid_until > now())
);
create policy packages_admin_manage on public.packages for all to authenticated
using (private.has_permission('packages.manage')) with check (private.has_permission('packages.manage'));
create policy package_prices_admin_manage on public.package_prices for all to authenticated
using (private.has_permission('packages.manage')) with check (private.has_permission('packages.manage'));

-- Customer-owned data policies.
create policy profiles_read_own_or_permitted on public.profiles for select to authenticated
using (id = (select auth.uid()) or private.has_permission('profiles.read_any'));
create policy profiles_insert_own on public.profiles for insert to authenticated
with check (id = (select auth.uid()));
create policy profiles_update_own on public.profiles for update to authenticated
using (id = (select auth.uid())) with check (id = (select auth.uid()));

create policy roles_read_authenticated on public.roles for select to authenticated using (true);
create policy permissions_read_authenticated on public.permissions for select to authenticated using (true);
create policy role_permissions_read_authenticated on public.role_permissions for select to authenticated using (true);
create policy user_roles_read_own_or_permitted on public.user_roles for select to authenticated
using (user_id = (select auth.uid()) or private.has_permission('users.manage_roles'));

create policy invitations_owner_or_admin_read on public.invitations for select to authenticated
using (owner_id = (select auth.uid()) or private.has_permission('invitations.read_any'));
create policy invitations_owner_insert on public.invitations for insert to authenticated
with check (owner_id = (select auth.uid()) and status in ('draft','pending_review') and published_at is null);
create policy invitations_owner_or_admin_update on public.invitations for update to authenticated
using (owner_id = (select auth.uid()) or private.has_permission('invitations.manage'))
with check (owner_id = (select auth.uid()) or private.has_permission('invitations.manage'));
create policy invitations_owner_or_admin_delete on public.invitations for delete to authenticated
using (owner_id = (select auth.uid()) or private.has_permission('invitations.manage'));

create policy orders_owner_or_admin_read on public.orders for select to authenticated
using (customer_id = (select auth.uid()) or private.has_permission('orders.read_any'));
create policy orders_owner_insert on public.orders for insert to authenticated
with check (customer_id = (select auth.uid()) and status = 'draft' and subtotal_minor = 0 and discount_minor = 0 and total_minor = 0);
create policy orders_owner_or_admin_update on public.orders for update to authenticated
using (customer_id = (select auth.uid()) or private.has_permission('orders.manage'))
with check (customer_id = (select auth.uid()) or private.has_permission('orders.manage'));

create policy payments_customer_or_admin_read on public.payments for select to authenticated
using (
  exists (select 1 from public.orders o where o.id = order_id and o.customer_id = (select auth.uid()))
  or private.has_permission('payments.read_any')
);
create policy payments_customer_insert on public.payments for insert to authenticated
with check (
  exists (select 1 from public.orders o where o.id = order_id and o.customer_id = (select auth.uid()))
  and status = 'pending'
  and exists (select 1 from public.orders o where o.id = order_id and o.total_minor = payments.amount_minor and o.currency_code = payments.currency_code)
  and verified_by is null and verified_at is null
);

create policy guests_owner_or_admin_all on public.guests for all to authenticated
using (
  exists (select 1 from public.invitations i where i.id = invitation_id and i.owner_id = (select auth.uid()))
  or private.has_permission('guests.manage')
)
with check (
  exists (select 1 from public.invitations i where i.id = invitation_id and i.owner_id = (select auth.uid()))
  or private.has_permission('guests.manage')
);
create policy rsvps_owner_or_admin_read on public.rsvps for select to authenticated
using (
  exists (select 1 from public.guests g join public.invitations i on i.id = g.invitation_id
          where g.id = guest_id and i.owner_id = (select auth.uid()))
  or private.has_permission('guests.read_any')
);
create policy rsvps_owner_or_admin_insert on public.rsvps for insert to authenticated
with check (
  exists (select 1 from public.guests g join public.invitations i on i.id = g.invitation_id
          where g.id = guest_id and i.owner_id = (select auth.uid()))
  or private.has_permission('guests.manage')
);
create policy rsvps_owner_or_admin_update on public.rsvps for update to authenticated
using (
  exists (select 1 from public.guests g join public.invitations i on i.id = g.invitation_id
          where g.id = guest_id and i.owner_id = (select auth.uid()))
  or private.has_permission('guests.manage')
)
with check (
  exists (select 1 from public.guests g join public.invitations i on i.id = g.invitation_id
          where g.id = guest_id and i.owner_id = (select auth.uid()))
  or private.has_permission('guests.manage')
);

create policy data_requests_read_own_or_admin on public.data_requests for select to authenticated
using (user_id = (select auth.uid()) or private.has_permission('data_requests.review'));
create policy data_requests_insert_own on public.data_requests for insert to authenticated
with check (user_id = (select auth.uid()) and status = 'pending' and reviewed_by is null and reviewed_at is null);
create policy audit_logs_read_admin on public.audit_logs for select to authenticated
using (private.has_permission('audit.read'));

-- No client role can mutate role assignments, payment verification, audit records or admin review.
-- These operations must run in a trusted server context after authorization and validation.

-- Private Storage buckets. Object names must start with the authenticated user's UUID.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
 ('invitation-assets', 'invitation-assets', false, 52428800, array['image/jpeg','image/png','image/webp','image/avif','video/mp4','application/pdf']),
 ('guest-imports', 'guest-imports', false, 10485760, array['text/csv','application/vnd.ms-excel']),
 ('payment-proofs', 'payment-proofs', false, 10485760, array['image/jpeg','image/png','application/pdf'])
on conflict (id) do nothing;

create policy invitation_assets_owner_select on storage.objects for select to authenticated
using (bucket_id = 'invitation-assets' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy invitation_assets_owner_insert on storage.objects for insert to authenticated
with check (bucket_id = 'invitation-assets' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy invitation_assets_owner_update on storage.objects for update to authenticated
using (bucket_id = 'invitation-assets' and (storage.foldername(name))[1] = (select auth.uid())::text)
with check (bucket_id = 'invitation-assets' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy invitation_assets_owner_delete on storage.objects for delete to authenticated
using (bucket_id = 'invitation-assets' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy guest_imports_owner_select on storage.objects for select to authenticated
using (bucket_id = 'guest-imports' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy guest_imports_owner_insert on storage.objects for insert to authenticated
with check (bucket_id = 'guest-imports' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy guest_imports_owner_delete on storage.objects for delete to authenticated
using (bucket_id = 'guest-imports' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy payment_proofs_owner_select on storage.objects for select to authenticated
using (bucket_id = 'payment-proofs' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy payment_proofs_owner_insert on storage.objects for insert to authenticated
with check (bucket_id = 'payment-proofs' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy payment_proofs_owner_delete on storage.objects for delete to authenticated
using (bucket_id = 'payment-proofs' and (storage.foldername(name))[1] = (select auth.uid())::text);

commit;
