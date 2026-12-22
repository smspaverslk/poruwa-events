# Dashboard implementation status

- Customer workspace at `/dashboard` is protected by Supabase authentication. It remains a visual preview: sample invitations, guest counts and RSVP figures are hardcoded; create-draft state is local only.
- Owner console at `/admin` is protected by a server-side active owner-role check. It remains a visual preview: sample orders, revenue and review actions are not live database operations.
- Before launch, replace all demo arrays and local state with server-side RLS-backed data, validated mutations and audit logging.
- Never provide these demo figures as real customer/order records.
