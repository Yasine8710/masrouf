-- Envelopes and confirm_recurring (follow-ups from the #36 review). Run with: supabase test db
begin;
select plan(20);

insert into auth.users (id, email, raw_user_meta_data) values
  ('e0000000-0000-4000-8000-000000000001', 'env@envelopes.test', '{}'),
  ('e0000000-0000-4000-8000-000000000002', 'other@envelopes.test', '{}');

-- The other user's envelope and recurring item, created as them
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"e0000000-0000-4000-8000-000000000002","role":"authenticated"}', true);
insert into public.envelopes (id, name, millimes)
values ('e0000000-0000-4000-8000-0000000000e2', 'Theirs', 50000);
insert into public.recurring (id, type, amount_millimes, category_id, start_on, next_due_on)
select 'e0000000-0000-4000-8000-0000000000b2', 'expense', 30000, id, '2026-01-05', '2026-01-05'
from public.categories where default_key = 'rent';

select set_config('request.jwt.claims', '{"sub":"e0000000-0000-4000-8000-000000000001","role":"authenticated"}', true);

-- Envelopes
select lives_ok(
  $$ insert into public.envelopes (id, name, millimes) values ('e0000000-0000-4000-8000-0000000000e1', 'Food', 200000) $$,
  'a user can add an envelope with the app''s own id');

select is((select count(*)::int from public.envelopes), 1, 'a user sees only their own envelopes');

select throws_ok(
  $$ insert into public.envelopes (name, millimes) values ('   ', 1000) $$,
  '23514', null, 'an envelope name cannot be blank');

select throws_ok(
  $$ insert into public.envelopes (name, millimes) values ('Bad', -1) $$,
  '23514', null, 'an envelope cannot hold negative cash');

select lives_ok(
  $$ insert into public.transactions (id, type, amount_millimes, category_id, envelope_id)
     select 'e0000000-0000-4000-8000-0000000000c1', 'expense', 12000, id, 'e0000000-0000-4000-8000-0000000000e1'
     from public.categories where default_key = 'food' $$,
  'an expense can be paid from an envelope');

select throws_ok(
  $$ insert into public.transactions (type, amount_millimes, category_id, envelope_id)
     select 'income', 12000, id, 'e0000000-0000-4000-8000-0000000000e1'
     from public.categories where default_key = 'salary' $$,
  '23514', null, 'an income cannot be put in an envelope');

select throws_ok(
  $$ insert into public.transactions (type, amount_millimes, category_id, envelope_id)
     select 'expense', 12000, id, 'e0000000-0000-4000-8000-0000000000e2'
     from public.categories where default_key = 'food' $$,
  '23503', null, 'an expense cannot use another user''s envelope');

select is(
  (select millimes - (select sum(amount_millimes)::bigint from public.transactions
                      where envelope_id = 'e0000000-0000-4000-8000-0000000000e1')
   from public.envelopes where id = 'e0000000-0000-4000-8000-0000000000e1'),
  188000::bigint, 'cash left = cash put in minus the expenses paid from it');

delete from public.envelopes where id = 'e0000000-0000-4000-8000-0000000000e1';
select is(
  (select envelope_id is null from public.transactions where id = 'e0000000-0000-4000-8000-0000000000c1'),
  true, 'deleting an envelope keeps its expenses, paid from no envelope');

-- confirm_recurring: monthly on the 31st
insert into public.recurring (id, type, amount_millimes, category_id, note, start_on, next_due_on, end_on)
select 'e0000000-0000-4000-8000-0000000000a1', 'expense', 45000, id, 'internet', '2026-01-31', '2026-01-31', '2026-03-31'
from public.categories where default_key = 'internet';

select is(public.confirm_recurring('e0000000-0000-4000-8000-0000000000a1'),
  '4418e5db-e132-55fe-8e5d-fb3ac38029bb'::uuid,
  'the transaction id is the app''s UUID v5 for recurring/<id>/202601');

select is(
  (select occurred_on = '2026-01-31' and amount_millimes = 45000 and source = 'recurring'
          and recurring_id = 'e0000000-0000-4000-8000-0000000000a1' and note = 'internet'
   from public.transactions where id = '4418e5db-e132-55fe-8e5d-fb3ac38029bb'),
  true, 'confirming adds the transaction on the due date with the item''s amount and note');

select is((select next_due_on from public.recurring where id = 'e0000000-0000-4000-8000-0000000000a1'),
  '2026-02-28'::date, 'next due moves one month ahead (the 31st falls on Feb 28)');

-- The phone already synced February's transaction: confirming doesn't add a copy
insert into public.transactions (id, type, amount_millimes, category_id, occurred_on, source, recurring_id)
select '8582530b-f808-5d51-812c-1736185507c2', 'expense', 45000, id, '2026-02-28', 'recurring', 'e0000000-0000-4000-8000-0000000000a1'
from public.categories where default_key = 'internet';

select is(public.confirm_recurring('e0000000-0000-4000-8000-0000000000a1'),
  '8582530b-f808-5d51-812c-1736185507c2'::uuid, 'February has the same id the phone made');
select is((select count(*)::int from public.transactions where recurring_id = 'e0000000-0000-4000-8000-0000000000a1'), 2,
  'confirming a month the phone already synced adds no copy');
select is((select next_due_on from public.recurring where id = 'e0000000-0000-4000-8000-0000000000a1'),
  '2026-03-31'::date, 'the due day goes back to the 31st in March');

do $$ begin perform public.confirm_recurring('e0000000-0000-4000-8000-0000000000a1'); end $$;
select is((select active from public.recurring where id = 'e0000000-0000-4000-8000-0000000000a1'), false,
  'the item stops after its end date');
select throws_ok(
  $$ select public.confirm_recurring('e0000000-0000-4000-8000-0000000000a1') $$,
  '22023', null, 'a stopped item cannot be confirmed');

-- Weekly
insert into public.recurring (id, type, amount_millimes, category_id, frequency, start_on, next_due_on)
select 'e0000000-0000-4000-8000-0000000000a2', 'expense', 5000, id, 'weekly', '2026-12-28', '2026-12-28'
from public.categories where default_key = 'transport';
do $$ begin perform public.confirm_recurring('e0000000-0000-4000-8000-0000000000a2'); end $$;
select is((select next_due_on from public.recurring where id = 'e0000000-0000-4000-8000-0000000000a2'),
  '2027-01-04'::date, 'weekly items move 7 days ahead');

select throws_ok(
  $$ select public.confirm_recurring('e0000000-0000-4000-8000-0000000000b2') $$,
  'P0002', null, 'a user cannot confirm another user''s item');

reset role;
set local role anon;
select throws_ok(
  $$ select public.confirm_recurring('e0000000-0000-4000-8000-0000000000a2') $$,
  '42501', null, 'signed-out users cannot call confirm_recurring');

select * from finish();
rollback;
