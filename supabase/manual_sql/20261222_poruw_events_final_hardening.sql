-- Public guest invitation and RSVP RPCs must remain callable by unauthenticated guests.
-- Restrict execution to the anon role; authenticated users do not need these RPCs.
revoke execute on function public.get_public_invitation(text) from public, authenticated;
grant execute on function public.get_public_invitation(text) to anon;
revoke execute on function public.submit_public_rsvp(text,text,smallint,public.rsvp_status,text) from public, authenticated;
grant execute on function public.submit_public_rsvp(text,text,smallint,public.rsvp_status,text) to anon;
