# Poruwa Events — Website & Supabase starter

A Next.js 15 / React 19 application for the Poruwa Events Sri Lankan digital wedding-invitation brand. This bundle preserves the supplied project and includes the public marketing site, email/password auth pages, authenticated customer workspace preview, owner-only admin preview, Supabase client setup, schema migration artifact and setup notes.

## Brand and commercial settings
- Brand: Poruwa Events — ivory / champagne-gold Sri Lankan Hybrid Luxury.
- Packages displayed: Essential — LKR 3,500; Signature — LKR 4,990; Royal — LKR 7,500.
- Public contact: poruwagroups@gmail.com; WhatsApp: +94 70 580 8958.
- Initial payment plan: bank transfer only. Do not enable PayHere until a verified server-side payment callback and merchant configuration exist.
- SMS/phone OTP is intentionally not configured to avoid paid SMS costs.

## Run locally
1. Install Node.js 20.9 or later.
2. Run `npm ci`.
3. Copy `.env.example` to `.env.local` and set the Supabase publishable/anon key. The project URL is prefilled.
4. Run `npm run dev`, then open `http://localhost:3000`.
5. Test `/login`, `/register`, `/dashboard`, and `/admin` using the owner/customer test accounts.

Never distribute `.env.local` or expose a Supabase service-role/secret key in a browser variable.

## Connected Supabase project status
Project reference: `dlxmwxhdimaxlogcllwq`. The hosted project already contains the Poruwa tables, RLS and storage foundations. The Essential, Signature and Royal LKR price rows were seeded and verified. The `poruwagroups@gmail.com` Auth account has an active `owner` role. Public invitation and RSVP RPCs are intentionally executable by `anon` for guest flows; this triggers two Supabase Security Advisor warnings and must be protected with rate limiting/CAPTCHA and careful input/visibility validation before public launch.

Supabase also reports leaked-password protection disabled. Enable it in Dashboard → Authentication → Settings → Password Security. This cannot be enabled by the SQL migration in this bundle.

## What is implemented vs. preview
- Public marketing site, responsive design, language switcher (starter copy), package pricing and contact links: implemented in the frontend.
- Email/password sign-up and sign-in UI, email callback, SSR cookie client: implemented; actual email delivery and redirect allow-list depend on Supabase Auth settings.
- `/dashboard`: authenticated route, but invitation / guest / RSVP content is illustrative preview data; create-draft is local browser state only.
- `/admin`: owner-role gated route, but order metrics and actions are illustrative local preview data, not live database operations.
- No production invitation editor, public invitation renderer, secure public RSVP page, PDF/video export pipeline, QR check-in, live order/payment workflow, email notification service, or deployment is included.

## Required before accepting customers or money
1. Configure Supabase Auth Site URL and callback allow-list for the deployed domain; test email confirmation and SMTP deliverability.
2. Enable leaked-password protection. Add rate limiting and CAPTCHA to public invitation/RSVP RPCs.
3. Replace demo dashboards with server-side RLS-backed queries and validated mutations.
4. Build and test the invitation editor, public invitation rendering, privacy/password/expiry checks, guest import/export, seating and QR check-in.
5. Implement bank-transfer proof submission and owner-only verification, audit logging and notifications.
6. Add privacy/retention rules, backups, accessibility and security tests.
7. Run a clean dependency install, production build and end-to-end tests, then deploy and verify Open Graph link previews on the final domain.

## Build verification
The source archive supplied with this project contained a truncated `node_modules/csstype/index.d.ts` file. A production build could not be verified in this environment; `npm ci` on a clean machine is required before running `npm run build`. The source files are included; `node_modules`, `.next`, and local environment secrets are deliberately excluded from this ZIP.
