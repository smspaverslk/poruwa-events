# Launch readiness checklist

## Completed foundation
- [x] Public responsive marketing site and brand styling
- [x] Package prices displayed: LKR 3,500 / 4,990 / 7,500
- [x] Public contact email and WhatsApp link
- [x] Supabase core tables, RLS and private storage foundations exist in hosted project
- [x] Package price rows seeded and verified
- [x] Owner role confirmed for poruwagroups@gmail.com
- [x] Email/password auth UI and callback
- [x] Customer route auth gate and owner-only admin route gate

## Must complete before launch
- [ ] Enable leaked-password protection in Supabase Auth settings
- [ ] Add rate limiting and CAPTCHA to anonymous invitation/RSVP RPCs
- [ ] Configure and test email confirmation / SMTP and production redirect URLs
- [ ] Replace demo customer and admin dashboards with live database workflows
- [ ] Invitation editor and public invitation pages, including password and expiry rules
- [ ] Secure RSVP, guest list, CSV, seating and QR check-in
- [ ] Bank transfer proof upload and admin verification workflow
- [ ] Admin notifications, customer email notifications, support ticket workflow
- [ ] Production build and end-to-end tests after clean `npm ci`
- [ ] Deploy and verify social preview metadata on final domain

Do not accept real orders or payments until the unchecked items relevant to the chosen launch scope are complete and tested.
