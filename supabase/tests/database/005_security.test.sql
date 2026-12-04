-- Security and privacy checks (issue #16). Run with: supabase test db
--
-- User A tries to read, create, change and delete user B's data in every table,
-- through every RPC; the anon role tries everything; deleting an account
-- removes every row the user owns.
begin;
select plan(30);

-- ---------------------------------------------------------------------------
-- Setup (as the database owner): users A and B with data in every table
-- ---------------------------------------------------------------------------
insert into auth.users (id, email, raw_user_meta_data) values
  ('aaaa0000-0000-4000-8000-00000000000a', 'a@security.test', '{"display_name":"A"}'),
  ('bbbb0000-0000-4000-8000-00000000000b', 'b@security.test', '{"display_name":"B"}');

insert into public.recurring (user_id, type, amount_millimes, category_id, note)
select user_id, 'expense', 59000, id, 'internet ' || user_id from public.categories
where default_key = 'internet' and user_id in ('aaaa0000-0000-4000-8000-00000000000a', 'bbbb0000-0000-4000-8000-00000000000b');

insert into public.transactions (user_id, type, amount_millimes, category_id, note)
select user_id, 'expense', 1800, id, 'secret note of ' || user_id from public.categories
where default_key = 'coffee' and user_id in ('aaaa0000-0000-4000-8000-00000000000a', 'bbbb0000-0000-4000-8000-00000000000b');

insert into public.budgets (user_id, category_id, month, limit_millimes)
select user_id, id, date_trunc('month', current_date)::date, 40000 from public.categories
where default_key = 'coffee' and user_id in ('aaaa0000-0000-4000-8000-00000000000a', 'bbbb0000-0000-4000-8000-00000000000b');

insert into public.ai_usage (user_id, feature) values
  ('aaaa0000-0000-4000-8000-00000000000a', 'chat'),
  ('bbbb0000-0000-4000-8000-00000000000b', 'chat');

create temp table b_ids as
select (select id from public.transactions where user_id = 'bbbb0000-0000-4000-8000-00000000000b') as tx,
       (select id from public.categories where user_id = 'bbbb0000-0000-4000-8000-00000000000b' and default_key = 'coffee') as cat,
       (select id from public.budgets where user_id = 'bbbb0000-0000-4000-8000-00000000000b') as budget,
       (select id from public.recurring where user_id = 'bbbb0000-0000-4000-8000-00000000000b') as rec,
       (select id from public.ai_usage where user_id = 'bbbb0000-0000-4000-8000-00000000000b') as usage;
grant select on b_ids to authenticated;

-- ---------------------------------------------------------------------------
-- Structure
-- ---------------------------------------------------------------------------
select is_empty($$ select tablename from pg_tables where schemaname = 'public' and not rowsecurity $$,
  'every public table has row level security on');

select is_empty($$ select table_name from information_schema.role_table_grants
                   where grantee = 'anon' and table_schema = 'public' $$,
  'anon has no privileges on any public table or view');

select is_empty($$ select p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                   where n.nspname = 'public' and has_function_privilege('anon', p.oid, 'execute') $$,
  'anon cannot execute any public function');

select is_empty($$ select p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                   where n.nspname = 'public' and p.prosecdef
                     and not exists (select 1 from unnest(p.proconfig) c where c like 'search_path=%') $$,
  'every SECURITY DEFINER function pins its search_path');

select is_empty($$ select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
                   where n.nspname = 'public' and c.relkind = 'v'
                     and not coalesce('security_invoker=true' = any (c.reloptions), false) $$,
  'every view runs with the caller''s permissions (security_invoker)');

-- ---------------------------------------------------------------------------
-- As user A
-- ---------------------------------------------------------------------------
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"aaaa0000-0000-4000-8000-00000000000a","role":"authenticated"}', true);

-- Read
select is((select count(*)::int from public.profiles where id = 'bbbb0000-0000-4000-8000-00000000000b'), 0, 'A cannot read B''s profile');
select is((select count(*)::int from public.categories where user_id = 'bbbb0000-0000-4000-8000-00000000000b'), 0, 'A cannot read B''s categories');
select is((select count(*)::int from public.transactions where user_id = 'bbbb0000-0000-4000-8000-00000000000b'), 0, 'A cannot read B''s transactions');
select is((select count(*)::int from public.budgets where user_id = 'bbbb0000-0000-4000-8000-00000000000b'), 0, 'A cannot read B''s budgets');
select is((select count(*)::int from public.recurring where user_id = 'bbbb0000-0000-4000-8000-00000000000b'), 0, 'A cannot read B''s recurring rules');
select is((select count(*)::int from public.ai_usage where user_id = 'bbbb0000-0000-4000-8000-00000000000b'), 0, 'A cannot read B''s AI usage');
select is((select count(*)::int from public.category_labels where user_id = 'bbbb0000-0000-4000-8000-00000000000b'), 0, 'A cannot read B''s categories through the view');
select ok(position('secret note of bbbb' in public.ai_financial_summary()::text) = 0, 'the AI summary has none of B''s data');
select throws_ok($$ select * from public.ai_limits $$, '42501', null, 'users cannot read the AI limits table');

-- Create as B
select throws_ok($$ insert into public.transactions (user_id, type, amount_millimes) values ('bbbb0000-0000-4000-8000-00000000000b', 'expense', 1) $$,
  '42501', null, 'A cannot create transactions for B');
select throws_ok($$ insert into public.categories (user_id, name, kind) values ('bbbb0000-0000-4000-8000-00000000000b', 'x', 'expense') $$,
  '42501', null, 'A cannot create categories for B');
select throws_ok($$ insert into public.budgets (user_id, category_id, month, limit_millimes)
                    select 'bbbb0000-0000-4000-8000-00000000000b', cat, date_trunc('month', current_date)::date, 1 from b_ids $$,
  '42501', null, 'A cannot create budgets for B');
select throws_ok($$ insert into public.recurring (user_id, type, amount_millimes) values ('bbbb0000-0000-4000-8000-00000000000b', 'expense', 1) $$,
  '42501', null, 'A cannot create recurring rules for B');

-- Take over: move A's own row to B
select throws_ok($$ update public.transactions set user_id = 'bbbb0000-0000-4000-8000-00000000000b' where user_id = 'aaaa0000-0000-4000-8000-00000000000a' $$,
  '42501', null, 'A cannot hand a transaction over to B');

-- Change and delete B's rows (RLS makes them invisible: nothing happens)
update public.transactions set amount_millimes = 1 where id = (select tx from b_ids);
update public.profiles set display_name = 'hacked' where id = 'bbbb0000-0000-4000-8000-00000000000b';
update public.categories set name = 'hacked' where id = (select cat from b_ids);
delete from public.budgets where id = (select budget from b_ids);
delete from public.recurring where id = (select rec from b_ids);
delete from public.transactions where id = (select tx from b_ids);
select public.record_ai_usage((select usage from b_ids), 'hacked', 1, 1);
select public.reorder_categories(array[(select cat from b_ids)]);

reset role;
select is((select amount_millimes::int from public.transactions where id = (select tx from b_ids)), 1800,
  'A''s update and delete of B''s transaction did nothing');
select is((select display_name from public.profiles where id = 'bbbb0000-0000-4000-8000-00000000000b'), 'B', 'B''s profile is unchanged');
select is((select (name is null and sort_order = 20) from public.categories where id = (select cat from b_ids)), true,
  'B''s category is unchanged (still unnamed, still in its default position)');
select is((select count(*)::int from public.budgets where id = (select budget from b_ids))
        + (select count(*)::int from public.recurring where id = (select rec from b_ids)), 2,
  'B''s budget and recurring rule still exist');
select is((select model from public.ai_usage where id = (select usage from b_ids)), null, 'A cannot write B''s AI usage');

-- ---------------------------------------------------------------------------
-- Signed out
-- ---------------------------------------------------------------------------
set local role anon;
select throws_ok($$ select * from public.profiles $$, '42501', null, 'anon cannot read profiles');
select throws_ok($$ select * from public.category_labels $$, '42501', null, 'anon cannot read the labels view');
select throws_ok($$ select public.ai_financial_summary() $$, '42501', null, 'anon cannot call the AI summary');

-- ---------------------------------------------------------------------------
-- Delete account: deleting the auth user deletes everything they own
-- ---------------------------------------------------------------------------
reset role;
delete from auth.users where id = 'aaaa0000-0000-4000-8000-00000000000a';

select is(
  (select count(*)::int from (
    select id from public.profiles where id = 'aaaa0000-0000-4000-8000-00000000000a'
    union all select user_id from public.categories where user_id = 'aaaa0000-0000-4000-8000-00000000000a'
    union all select user_id from public.transactions where user_id = 'aaaa0000-0000-4000-8000-00000000000a'
    union all select user_id from public.budgets where user_id = 'aaaa0000-0000-4000-8000-00000000000a'
    union all select user_id from public.recurring where user_id = 'aaaa0000-0000-4000-8000-00000000000a'
    union all select user_id from public.ai_usage where user_id = 'aaaa0000-0000-4000-8000-00000000000a'
  ) everything), 0,
  'deleting an account deletes all of its data');

select is_empty($$
  select c.conrelid::regclass::text from pg_constraint c
  where c.contype = 'f' and c.confrelid = 'auth.users'::regclass and c.confdeltype <> 'c'
    and c.connamespace = 'public'::regnamespace $$,
  'every reference to auth.users cascades on delete (so new tables can''t keep data after account deletion)');

select is((select count(*)::int from public.transactions where user_id = 'bbbb0000-0000-4000-8000-00000000000b'), 1,
  'deleting one account leaves other users'' data alone');

select * from finish();
rollback;
