# Poruwa Events — Supabase backend foundation

## Status

This is a **local implementation artifact**, not a connected or deployed backend. No Supabase project exists in this workspace, and no SQL has been applied to a hosted database.

## Included in this increment

- Core PostgreSQL tables for profiles, staff roles/permissions, packages/prices, invitations, orders, payments, guests, RSVPs, data requests and audit logs.
- Row Level Security enabled on every created public-schema table.
- Narrow grants and ownership-based policies; administrative checks use server-assigned database role rows, not user-editable Auth metadata.
- Private Storage buckets for invitation assets, guest imports and bank-transfer proof files.
- Structural pgTAP checks for RLS, grants and private buckets.

## Important design constraints

1. **Do not run against a database containing data until it has been backed up and the migration reviewed.** The migration is intended for a new project and creates enum types and tables.
2. The `owner` role and permissions are seeded, but no user is assigned that role. This prevents accidental administrator access. Bootstrap the first owner only after confirming the correct Auth user UUID.
3. The client cannot assign roles, approve data requests, verify payments, or insert audit events. Those actions need trusted server-side endpoints with explicit authorization and validation.
4. Payment redirects are not proof of payment. A future server endpoint must verify PayHere's signed notification using the private merchant secret before changing payment/order status. Never put that secret in a `NEXT_PUBLIC_` variable.
5. Email verification is provided by Supabase Auth configuration; phone OTP requires an enabled phone provider/SMS setup. The profile timestamps are application records and must be updated only after verified Auth state is confirmed server-side.
6. Guest RSVP through a public invitation is **not enabled yet**. It needs a carefully designed token/RPC flow that does not expose guest contact details or bypass invitation privacy/expiry/password rules.
7. Public invitation rendering is also not enabled by direct table access. A server-side read path must enforce `status`, `visibility`, `expires_at`, and password verification before returning public content.
8. Storage object paths must start with the authenticated user's UUID, for example `<user-uuid>/<invitation-id>/cover.webp`.
9. The public catalogue is read-only. Admin price/package writes and all privileged workflow transitions need server-side handlers and audit logging.

## Apply after the owner creates a Supabase project

1. Create a Supabase project and keep the database password private. Do not send credentials in chat.
2. Install the Supabase CLI locally and verify its version with `supabase --version`.
3. In this workspace, create/initialize a Supabase project configuration using the current CLI help (`supabase --help`, then `supabase migration --help`). The CLI was not installed in the environment where this artifact was authored, so the migration file was created directly using the conventional timestamped filename rather than through `supabase migration new`.
4. Review `supabase/migrations/20261217123000_poruwa_core_schema.sql` and back up any existing database before applying it.
5. Start a local Supabase stack and run migrations/tests locally first. Use `supabase test db` to run `supabase/tests/poruwa_core_security.test.sql`.
6. Review the Supabase Dashboard's API exposure settings. Current Supabase defaults do not automatically expose newly created public tables in new projects; only expose tables that the application needs, and retain RLS and the narrow grants in this migration.
7. After a successful local test, apply the reviewed migration to the hosted project using the current CLI workflow. Do not share service-role/secret keys.
8. Assign the first owner role using the SQL Editor as the project owner, replacing the placeholder UUID with the verified Auth user UUID:

```sql
insert into public.user_roles (user_id, role_id, assigned_by)
select '<AUTH_USER_UUID>'::uuid, r.id, '<AUTH_USER_UUID>'::uuid
from public.roles r
where r.role_key = 'owner'
on conflict (user_id, role_id) do update set is_active = true;
```

9. Configure Auth email confirmation and a supported phone/SMS provider. Test both verification flows before enabling customer registration.
10. Configure PayHere sandbox only after the server-side callback verification endpoint is implemented. Do not accept live payments at this stage.

## What remains

- Auth trigger/profile creation and verified email/phone synchronization.
- Server-side invitation publishing, public invitation resolver and secure RSVP endpoint.
- Admin workflow endpoints, permission matrix seeding for non-owner roles and immutable audit-write service.
- PayHere signed callback verification and bank-transfer proof review.
- Storage policies for admin review access and retention/cleanup jobs.
- CSV import/export validation, QR check-in tokens, seating reports and notifications.
- Local database execution and policy behavior tests; this environment did not have the Supabase CLI or PostgreSQL client installed.

## Column-level protections added in this revision

- Customers cannot write Auth verification timestamps or assign staff roles.
- Customers can edit invitation content but cannot set the publication status or `published_at` through the client.
- Customer-created orders start as zero-value drafts; trusted backend code must calculate totals and progress fulfilment.
- Customers can add payment submissions only for an order's exact stored total/currency. They cannot update payment status or verification fields.
- Customers can submit data requests but cannot approve or complete them.
