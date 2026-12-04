-- Envelopes table and transactions.envelope_id. Run with: supabase test db
begin;
select plan(10);

-- Two throwaway users (rolled back at the end)
insert into auth.users (id, email) values
  ('aaaaaaaa-0000-4000-8000-000000000003', 'a@envelopes.test'),
  ('bbbbbbbb-0000-4000-8000-000000000004', 'b@envelopes.test');
insert into public.envelopes (id, user_id, name, amount_millimes) values
  ('aaaaaaaa-0000-4000-8000-0000000000e1', 'aaaaaaaa-0000-4000-8000-000000000003', 'Food', 200000),
  ('bbbbbbbb-0000-4000-8000-0000000000e2', 'bbbbbbbb-0000-4000-8000-000000000004', 'Going out', 50000);
insert into public.transactions (id, user_id, type, amount_millimes, envelope_id) values
  ('aaaaaaaa-0000-4000-8000-0000000000f1', 'aaaaaaaa-0000-4000-8000-000000000003', 'expense', 1800, 'aaaaaaaa-0000-4000-8000-0000000000e1');

-- Structure
select is(
  (select data_type::text from information_schema.columns
   where table_schema = 'public' and table_name = 'envelopes' and column_name = 'amount_millimes'),
  'bigint', 'envelope amounts are integers (millimes), not floats');

select throws_ok(
  $$ insert into public.envelopes (user_id, name, amount_millimes)
     values ('aaaaaaaa-0000-4000-8000-000000000003', 'Bad', -5) $$,
  '23514', null, 'envelope amounts cannot be negative');

select throws_ok(
  $$ insert into public.envelopes (user_id, name) values ('aaaaaaaa-0000-4000-8000-000000000003', '   ') $$,
  '23514', null, 'envelope names cannot be blank');

-- As user A
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-4000-8000-000000000003","role":"authenticated"}', true);

select is((select count(*)::int from public.envelopes), 1, 'user A sees only their own envelopes');

select lives_ok(
  $$ insert into public.envelopes (name) values ('Transport') $$,
  'user_id defaults to the signed-in user');

select throws_ok(
  $$ insert into public.envelopes (user_id, name) values ('bbbbbbbb-0000-4000-8000-000000000004', 'Sneaky') $$,
  '42501', null, 'user A cannot insert an envelope as user B');

select throws_ok(
  $$ insert into public.transactions (type, amount_millimes, envelope_id)
     values ('expense', 1000, 'bbbbbbbb-0000-4000-8000-0000000000e2') $$,
  '23503', null, 'user A cannot pay from user B''s envelope');

select is_empty(
  $$ delete from public.envelopes where id = 'bbbbbbbb-0000-4000-8000-0000000000e2' returning id $$,
  'user A cannot delete user B''s envelope');

delete from public.envelopes where id = 'aaaaaaaa-0000-4000-8000-0000000000e1';
select is(
  (select envelope_id from public.transactions where id = 'aaaaaaaa-0000-4000-8000-0000000000f1'),
  null, 'deleting an envelope keeps its expenses, paid from no envelope');

-- As anon (not signed in)
reset role;
set local role anon;
select throws_ok($$ select * from public.envelopes $$, '42501', null, 'anon has no access to envelopes');

select * from finish();
rollback;
