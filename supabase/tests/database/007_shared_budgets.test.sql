-- Shared budgets and bill splitting (issue #23). Run with: supabase test db
begin;
select plan(13);

-- A owns a budget and invites B by email; C is not invited.
insert into auth.users (id, email) values
  ('d0000000-0000-4000-8000-00000000000a', 'a@shared.test'),
  ('d0000000-0000-4000-8000-00000000000b', 'B@Shared.test'),
  ('d0000000-0000-4000-8000-00000000000c', 'c@shared.test');

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-00000000000a","role":"authenticated"}', true);

select lives_ok(
  $$ insert into public.shared_budgets (id, name) values ('d0000000-0000-4000-8000-0000000000b1', 'Flat') $$,
  'a signed-in user creates a shared budget');

select is(
  (select email from public.shared_members where budget_id = 'd0000000-0000-4000-8000-0000000000b1'),
  'a@shared.test', 'the owner is added as the first member');

select lives_ok(
  $$ insert into public.shared_members (id, budget_id, email)
     values ('d0000000-0000-4000-8000-0000000000e2', 'd0000000-0000-4000-8000-0000000000b1', 'b@shared.test') $$,
  'the owner invites B by email');

select throws_ok(
  $$ insert into public.shared_members (budget_id, email)
     values ('d0000000-0000-4000-8000-0000000000b1', 'Not An Email') $$,
  '23514', null, 'invites need a lowercase email');

-- A pays 30 TND, split 10 / 20.
insert into public.shared_expenses (id, budget_id, paid_by, amount_millimes)
select 'd0000000-0000-4000-8000-0000000000f1', 'd0000000-0000-4000-8000-0000000000b1', id, 30000
from public.shared_members where email = 'a@shared.test';
insert into public.shared_expense_splits (expense_id, budget_id, member_id, share_millimes)
select 'd0000000-0000-4000-8000-0000000000f1', budget_id, id,
       case when email = 'a@shared.test' then 10000 else 20000 end
from public.shared_members where budget_id = 'd0000000-0000-4000-8000-0000000000b1';

select lives_ok($$ set constraints all immediate $$, 'shares that add up to the expense are accepted');
set constraints all deferred;

update public.shared_expense_splits set share_millimes = 1
where member_id = 'd0000000-0000-4000-8000-0000000000e2';
select throws_ok($$ set constraints all immediate $$, '23514', null, 'shares must add up to the expense');

-- B, invited by email, sees the budget and its expense.
reset role;
update public.shared_expense_splits set share_millimes = 20000
where member_id = 'd0000000-0000-4000-8000-0000000000e2';
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-00000000000b","role":"authenticated"}', true);

select is((select count(*)::int from public.shared_budgets), 1, 'an invited member sees the shared budget');
select is((select count(*)::int from public.shared_expense_splits), 2, 'an invited member sees the splits');
select lives_ok(
  $$ update public.shared_expenses set note = 'Groceries' where id = 'd0000000-0000-4000-8000-0000000000f1' $$,
  'a member can edit a shared expense');
update public.shared_budgets set name = 'Hacked'; -- silently matches no row: B is not the owner

-- C, not invited, sees and changes nothing.
select set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-00000000000c","role":"authenticated"}', true);

select is((select count(*)::int from public.shared_budgets) + (select count(*)::int from public.shared_members)
        + (select count(*)::int from public.shared_expenses) + (select count(*)::int from public.shared_expense_splits),
  0, 'a non-member sees nothing of the shared budget');
select throws_ok(
  $$ insert into public.shared_members (budget_id, email)
     values ('d0000000-0000-4000-8000-0000000000b1', 'c@shared.test') $$,
  '42501', null, 'a non-member cannot invite themselves');

reset role;
select is((select name from public.shared_budgets where id = 'd0000000-0000-4000-8000-0000000000b1'),
  'Flat', 'a member who is not the owner cannot rename the budget');

set local role anon;
select throws_ok($$ select * from public.shared_expenses $$, '42501', null, 'anon has no access to shared expenses');

select * from finish();
rollback;
