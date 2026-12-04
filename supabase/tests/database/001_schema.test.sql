-- Schema and basic row level security (issue #3). Run with: supabase test db
begin;
select plan(12);

-- Two throwaway users (rolled back at the end)
insert into auth.users (id, email) values
  ('aaaaaaaa-0000-4000-8000-000000000001', 'a@schema.test'),
  ('bbbbbbbb-0000-4000-8000-000000000002', 'b@schema.test');
insert into public.profiles (id) values
  ('aaaaaaaa-0000-4000-8000-000000000001'),
  ('bbbbbbbb-0000-4000-8000-000000000002')
on conflict (id) do nothing;
insert into public.categories (id, user_id, name, kind) values
  ('aaaaaaaa-0000-4000-8000-0000000000c1', 'aaaaaaaa-0000-4000-8000-000000000001', 'Test A', 'expense'),
  ('bbbbbbbb-0000-4000-8000-0000000000c2', 'bbbbbbbb-0000-4000-8000-000000000002', 'Test B', 'expense');
insert into public.transactions (user_id, type, amount_millimes, category_id) values
  ('aaaaaaaa-0000-4000-8000-000000000001', 'expense', 1800, 'aaaaaaaa-0000-4000-8000-0000000000c1'),
  ('bbbbbbbb-0000-4000-8000-000000000002', 'expense', 9000, 'bbbbbbbb-0000-4000-8000-0000000000c2');

-- Structure
select is_empty(
  $$ select tablename from pg_tables where schemaname = 'public' and not rowsecurity $$,
  'row level security is enabled on every public table');

select is(
  (select data_type::text from information_schema.columns
   where table_schema = 'public' and table_name = 'transactions' and column_name = 'amount_millimes'),
  'bigint', 'transaction amounts are integers (millimes), not floats');

select ok((select count(*) from public.default_categories) >= 15, 'default categories are seeded');

select throws_ok(
  $$ insert into public.budgets (user_id, category_id, month, limit_millimes)
     values ('aaaaaaaa-0000-4000-8000-000000000001', 'aaaaaaaa-0000-4000-8000-0000000000c1', '2026-12-15', 1000) $$,
  '23514', null, 'budget month must be the first day of a month');

select throws_ok(
  $$ insert into public.transactions (user_id, type, amount_millimes)
     values ('aaaaaaaa-0000-4000-8000-000000000001', 'expense', -5) $$,
  '23514', null, 'amounts must be positive');

-- As user A
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-4000-8000-000000000001","role":"authenticated"}', true);

select is((select count(*)::int from public.transactions), 1, 'user A sees only their own transactions');
select is((select count(*)::int from public.profiles), 1, 'user A sees only their own profile');
select ok((select count(*) from public.default_categories) >= 15, 'signed-in users can read default categories');

select throws_ok(
  $$ insert into public.transactions (user_id, type, amount_millimes)
     values ('bbbbbbbb-0000-4000-8000-000000000002', 'expense', 1000) $$,
  '42501', null, 'user A cannot insert a transaction as user B');

select throws_ok(
  $$ insert into public.transactions (type, amount_millimes, category_id)
     values ('expense', 1000, 'bbbbbbbb-0000-4000-8000-0000000000c2') $$,
  '23503', null, 'user A cannot use user B''s category');

select lives_ok(
  $$ insert into public.transactions (type, amount_millimes, category_id)
     values ('expense', 2500, 'aaaaaaaa-0000-4000-8000-0000000000c1') $$,
  'user_id defaults to the signed-in user');

-- As anon (not signed in)
reset role;
set local role anon;
select throws_ok($$ select * from public.transactions $$, '42501', null, 'anon has no access to transactions');

select * from finish();
rollback;
