-- Structural security checks for the initial Poruwa Events schema.
-- Run with: supabase test db
begin;
select plan(39);

select has_table('public', 'profiles', 'profiles table exists');
select has_table('public', 'invitations', 'invitations table exists');
select has_table('public', 'orders', 'orders table exists');
select has_table('public', 'payments', 'payments table exists');
select has_table('public', 'guests', 'guests table exists');
select has_table('public', 'rsvps', 'rsvps table exists');
select has_table('public', 'data_requests', 'data requests table exists');
select has_table('public', 'audit_logs', 'audit logs table exists');

select ok((select relrowsecurity from pg_class where oid = 'public.profiles'::regclass), 'RLS enabled on profiles');
select ok((select relrowsecurity from pg_class where oid = 'public.invitations'::regclass), 'RLS enabled on invitations');
select ok((select relrowsecurity from pg_class where oid = 'public.orders'::regclass), 'RLS enabled on orders');
select ok((select relrowsecurity from pg_class where oid = 'public.payments'::regclass), 'RLS enabled on payments');
select ok((select relrowsecurity from pg_class where oid = 'public.guests'::regclass), 'RLS enabled on guests');
select ok((select relrowsecurity from pg_class where oid = 'public.rsvps'::regclass), 'RLS enabled on rsvps');
select ok((select relrowsecurity from pg_class where oid = 'public.data_requests'::regclass), 'RLS enabled on data requests');
select ok((select relrowsecurity from pg_class where oid = 'public.audit_logs'::regclass), 'RLS enabled on audit logs');
select ok((select relrowsecurity from pg_class where oid = 'public.packages'::regclass), 'RLS enabled on packages');
select ok((select relrowsecurity from pg_class where oid = 'public.user_roles'::regclass), 'RLS enabled on user roles');
select ok((select relrowsecurity from pg_class where oid = 'public.roles'::regclass), 'RLS enabled on roles');
select ok((select relrowsecurity from pg_class where oid = 'public.permissions'::regclass), 'RLS enabled on permissions');
select ok((select relrowsecurity from pg_class where oid = 'public.role_permissions'::regclass), 'RLS enabled on role permissions');
select ok((select relrowsecurity from pg_class where oid = 'public.package_prices'::regclass), 'RLS enabled on package prices');

select ok(not has_table_privilege('anon', 'public.invitations', 'select'), 'anon cannot read private invitations');
select ok(not has_table_privilege('anon', 'public.orders', 'select'), 'anon cannot read orders');
select ok(not has_table_privilege('anon', 'public.payments', 'select'), 'anon cannot read payments');
select ok(not has_table_privilege('authenticated', 'public.audit_logs', 'insert'), 'clients cannot insert audit records');
select ok(not has_table_privilege('authenticated', 'public.user_roles', 'insert'), 'clients cannot assign roles');
select ok(not has_table_privilege('authenticated', 'public.user_roles', 'update'), 'clients cannot modify roles');
select ok(not has_table_privilege('authenticated', 'public.payments', 'update'), 'clients cannot verify payments');
select ok(not has_table_privilege('authenticated', 'public.data_requests', 'update'), 'clients cannot approve data requests');
select ok(not has_column_privilege('authenticated', 'public.profiles', 'email_verified_at', 'UPDATE'), 'clients cannot set email verification timestamps');
select ok(not has_column_privilege('authenticated', 'public.profiles', 'phone_verified_at', 'UPDATE'), 'clients cannot set phone verification timestamps');
select ok(not has_column_privilege('authenticated', 'public.invitations', 'status', 'UPDATE'), 'clients cannot publish invitations directly');
select ok(not has_column_privilege('authenticated', 'public.invitations', 'published_at', 'UPDATE'), 'clients cannot set published timestamp');
select ok(not has_column_privilege('authenticated', 'public.orders', 'total_minor', 'UPDATE'), 'clients cannot change order totals');
select ok(not has_column_privilege('authenticated', 'public.payments', 'status', 'UPDATE'), 'clients cannot change payment status');

select ok(exists (select 1 from storage.buckets where id = 'invitation-assets' and public = false), 'invitation assets bucket is private');
select ok(exists (select 1 from storage.buckets where id = 'guest-imports' and public = false), 'guest imports bucket is private');
select ok(exists (select 1 from storage.buckets where id = 'payment-proofs' and public = false), 'payment proofs bucket is private');

select * from finish();
rollback;
