# Poruwa Events — next backend increment

The first backend foundation has been added under `supabase/`.

## Files

- `supabase/migrations/20261217123000_poruwa_core_schema.sql` — core schema, RLS, grants and private storage buckets.
- `supabase/tests/poruwa_core_security.test.sql` — pgTAP structural security checks.
- `docs/SUPABASE-SETUP.md` — setup, bootstrap and known gaps.

## Current boundary

No external Supabase account was connected. No migration was applied to a remote database. SQL syntax and policy behavior have not been executed against PostgreSQL in this environment.

## Owner's next action

Create the Supabase account and a new project named `poruwa-events`. Keep the database password private. Then the next increment can wire local configuration and run the migration/tests against a local Supabase stack before any hosted deployment.
