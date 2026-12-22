# Poruwa Events — Website & Supabase starter

A Next.js 15 / React 19 application for the Poruwa Events Sri Lankan digital wedding-invitation brand.

## Brand and commercial settings
- Ivory / champagne-gold Sri Lankan Hybrid Luxury.
- Essential — LKR 3,500; Signature — LKR 4,990; Royal — LKR 7,500.
- Public contact: poruwagroups@gmail.com; WhatsApp: +94 70 580 8958.
- Initial payment plan: bank transfer only. PayHere is not enabled.
- SMS/phone OTP is not configured to avoid paid SMS costs.

## Cloudflare Workers deployment
This repository uses the official OpenNext Cloudflare adapter for the Next.js App Router. In Cloudflare Workers Builds, set:
- Build command: npx @opennextjs/cloudflare build
- Deploy command: npx @opennextjs/cloudflare deploy
- Root directory: /
- Production branch: main

Do not use npx wrangler deploy as the deploy command by itself; the OpenNext adapter must generate the Worker output first. The root wrangler.jsonc, open-next.config.ts, and public/_headers files configure the adapter and static asset caching.

Set these as encrypted Worker environment variables in Cloudflare (and provide matching values for Preview if used):
- NEXT_PUBLIC_SUPABASE_URL — Supabase project URL.
- NEXT_PUBLIC_SUPABASE_ANON_KEY — Supabase anon/publishable key.

Never add a service-role/secret key to a NEXT_PUBLIC_ variable or commit .env.local.

Official adapter instructions: https://opennext.js.org/cloudflare/get-started and https://opennext.js.org/cloudflare/howtos/dev-deploy

## Run locally
1. Install Node.js 20.9 or later.
2. Run npm ci.
3. Copy .env.example to .env.local and set the Supabase URL and anon/publishable key.
4. Run npm run dev, then open http://localhost:3000.

## Supabase status
Project reference: dlxmwxhdimaxlogcllwq. The hosted project has the Poruwa tables, RLS and storage foundations. The Essential, Signature and Royal LKR price rows were seeded and verified. The poruwagroups@gmail.com Auth account has an active owner role.

Supabase reports leaked-password protection disabled. Enable it in Dashboard → Authentication → Settings → Password Security. Public invitation and RSVP RPCs need rate limiting/CAPTCHA and careful input/visibility validation before public launch.

## Implemented vs. preview
- Public marketing site, responsive design, language switcher, package pricing and contact links: implemented.
- Email/password sign-up and sign-in UI, email callback, SSR cookie client: implemented; email delivery and redirect allow-list depend on Supabase Auth settings.
- /dashboard: authenticated route, but invitation / guest / RSVP content is illustrative preview data; create-draft is local browser state only.
- /admin: owner-role gated route, but order metrics and actions are illustrative local preview data, not live database operations.
- Production invitation editor, public invitation renderer, secure public RSVP, PDF/video export, QR check-in, live order/payment workflow and email notifications are not yet implemented.

## Required before accepting customers or money
1. Configure Supabase Auth Site URL and callback allow-list for the deployed domain; test email confirmation and SMTP deliverability.
2. Enable leaked-password protection. Add rate limiting and CAPTCHA to public invitation/RSVP RPCs.
3. Replace demo dashboards with server-side RLS-backed queries and validated mutations.
4. Build and test invitation editor, public invitation rendering, privacy/password/expiry checks, guest import/export, seating and QR check-in.
5. Implement bank-transfer proof submission and owner-only verification, audit logging and notifications.
6. Add privacy/retention rules, backups, accessibility and security tests.
7. Verify production build, deploy, and test Open Graph link previews on the final domain.

This starter is not yet a production-ready invitation commerce platform.