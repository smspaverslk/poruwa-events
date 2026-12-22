# Supabase Auth setup

## Current application behavior
- Email/password registration with email confirmation callback.
- Email/password login.
- Supabase SSR cookie refresh middleware.
- `/dashboard` requires an authenticated user.
- `/admin` additionally requires an active `owner` role in `user_roles` joined to `roles`.
- Phone/SMS OTP is intentionally disabled while paid SMS is outside the launch budget.

## Project configuration
Supabase project reference: `dlxmwxhdimaxlogcllwq`. Copy `.env.example` to `.env.local`, then set the project's publishable/anon key. Never use a service-role/secret key in a `NEXT_PUBLIC_` variable.

In Supabase Dashboard → Authentication → URL Configuration, configure the local Site URL and add `http://localhost:3000/auth/callback` to Redirect URLs. Before production, replace/add the final deployed origin and callback. Keep email confirmation enabled and configure a suitable SMTP provider if default sender limits are insufficient.

The `poruwagroups@gmail.com` account was verified in the hosted database as having an active `owner` role. Do not promote other accounts from browser code.
