-- AI quota and data summary (issue #13). Run with: supabase test db
begin;
select plan(13);

insert into auth.users (id, email, raw_user_meta_data) values
  ('e0000000-0000-4000-8000-000000000001', 'me@ai.test', '{"locale":"en"}'),
  ('e0000000-0000-4000-8000-000000000002', 'them@ai.test', '{}');

-- Data: two expenses + one income this month, one expense last month, one budget, and someone else's expense.
insert into public.transactions (user_id, type, amount_millimes, category_id, occurred_on, note)
select c.user_id, v.type::public.transaction_type, v.amount, c.id, v.day::date, v.note
from (values
  ('e0000000-0000-4000-8000-000000000001'::uuid, 'coffee', 'expense', 1800, '2026-12-03', '9ahwa'),
  ('e0000000-0000-4000-8000-000000000001'::uuid, 'coffee', 'expense', 2200, '2026-12-01', null),
  ('e0000000-0000-4000-8000-000000000001'::uuid, 'salary', 'income', 1500000, '2026-12-01', null),
  ('e0000000-0000-4000-8000-000000000001'::uuid, 'coffee', 'expense', 5000, '2026-11-20', null),
  ('e0000000-0000-4000-8000-000000000001'::uuid, 'coffee', 'expense', 9999, '2026-12-25', 'future, after today'),
  ('e0000000-0000-4000-8000-000000000002'::uuid, 'coffee', 'expense', 777000, '2026-12-02', 'not mine')
) as v (user_id, key, type, amount, day, note)
join public.categories c on c.user_id = v.user_id and c.default_key = v.key;

insert into public.budgets (user_id, category_id, month, limit_millimes)
select user_id, id, '2026-12-01', 40000 from public.categories
where user_id = 'e0000000-0000-4000-8000-000000000001' and default_key = 'coffee';

update public.ai_limits set per_hour = 2 where feature = 'chat';

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"e0000000-0000-4000-8000-000000000001","role":"authenticated"}', true);

-- Summary
create temp table s as select public.ai_financial_summary('2026-12-04') as j;

select is((select (j -> 'this_month' ->> 'expense_millimes')::int from s), 4000,
  'this month''s expenses: only mine, only up to today');
select is((select (j -> 'this_month' ->> 'income_millimes')::int from s), 1500000, 'this month''s income');
select is((select (j -> 'last_month' ->> 'expense_millimes')::int from s), 5000, 'last month''s expenses');
select is((select j -> 'this_month' -> 'by_category' -> 0 ->> 'category' from s), 'Salary',
  'per-category totals use the label in the user''s language');
select is((select (j -> 'budgets_this_month' -> 0 ->> 'spent_millimes')::int from s), 4000,
  'budgets include what was spent so far');
select is((select jsonb_array_length(j -> 'recent_transactions') from s), 4, 'recent transactions are listed');
select ok((select position('not mine' in j::text) = 0 and position('me@ai.test' in j::text) = 0 from s),
  'the summary has no other user''s data and no email');

-- Quota (limit lowered to 2 per hour above)
select isnt(public.consume_ai_quota('chat'), null, 'first chat request is allowed');
select isnt(public.consume_ai_quota('chat'), null, 'second chat request is allowed');
select is(public.consume_ai_quota('chat'), null, 'third request in the hour is refused');
select isnt(public.consume_ai_quota('voice'), null, 'other features have their own quota');

select throws_ok($$ insert into public.ai_usage (user_id, feature) values ('e0000000-0000-4000-8000-000000000001', 'chat') $$,
  '42501', null, 'users cannot write usage rows directly');

reset role;
set local role anon;
select throws_ok($$ select public.consume_ai_quota('chat') $$, '42501', null, 'anon cannot use AI quota');

select * from finish();
rollback;
