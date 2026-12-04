-- Security hardening before the first release (issue #16).
--
-- Supabase grants every new table and function in `public` to the `anon` role
-- by default. Nothing in Masrouf is meant for signed-out users, so take that
-- away for existing objects and for objects created by later migrations.

revoke execute on all functions in schema public from public, anon;
revoke all on all tables in schema public from anon;
revoke all on all sequences in schema public from anon;

alter default privileges in schema public revoke execute on functions from public, anon;
alter default privileges in schema public revoke all on tables from anon;
alter default privileges in schema public revoke all on sequences from anon;

-- Trigger functions are only called by their triggers.
revoke execute on function public.set_updated_at() from authenticated;
