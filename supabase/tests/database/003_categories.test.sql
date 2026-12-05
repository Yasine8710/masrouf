-- Categories: defaults plus custom (issue #8). Run with: supabase test db
begin;
select plan(16);

insert into auth.users (id, email, raw_user_meta_data) values
  ('d0000000-0000-4000-8000-000000000001', 'cat@categories.test', '{"locale":"fr"}'),
  ('d0000000-0000-4000-8000-000000000002', 'other@categories.test', '{}');

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000001","role":"authenticated"}', true);

-- Labels in the user's language
select is((select label from public.category_labels where default_key = 'coffee'), 'Café',
  'default categories are labelled in the user''s language');

update public.categories set name = 'Kahwa' where default_key = 'coffee';
select is((select label from public.category_labels where default_key = 'coffee'), 'Kahwa',
  'a renamed default shows the custom name');

update public.categories set name = null where default_key = 'coffee';
select is((select label from public.category_labels where default_key = 'coffee'), 'Café',
  'clearing the name goes back to the default name');

select is((select count(*)::int from public.category_labels where user_id <> 'd0000000-0000-4000-8000-000000000001'), 0,
  'the labels view only shows your own categories');

-- Custom categories
select lives_ok(
  $$ insert into public.categories (name, kind, icon, color) values ('Chicha', 'expense', 'smoking_rooms', '#A0522D') $$,
  'a user can add a custom category with icon and color');

select throws_ok(
  $$ insert into public.categories (name, kind) values ('  chicha ', 'expense') $$,
  '23505', null, 'custom names are unique per user, ignoring case and spaces');

select throws_ok(
  $$ insert into public.categories (name, kind, color) values ('Bad color', 'expense', 'red') $$,
  '23514', null, 'color must be a #RRGGBB hex value');

-- Hide, guard rails
update public.categories set hidden = true where default_key = 'rent';
select is((select hidden from public.category_labels where default_key = 'rent'), true, 'a category can be hidden');

select throws_ok(
  $$ update public.categories set default_key = 'salary' where default_key = 'rent' $$,
  '23514', null, 'default_key cannot be changed');

select throws_ok(
  $$ update public.categories set user_id = 'd0000000-0000-4000-8000-000000000002' where default_key = 'rent' $$,
  '42501', null, 'a category cannot be given to another user');

-- Transactions must match the category kind
select throws_ok(
  $$ insert into public.transactions (type, amount_millimes, category_id)
     select 'expense', 1000, id from public.categories where default_key = 'salary' $$,
  '23514', null, 'an expense cannot use an income category');

insert into public.transactions (type, amount_millimes, category_id)
select 'expense', 1800, id from public.categories where default_key = 'coffee';

select throws_ok(
  $$ delete from public.categories where default_key = 'coffee' $$,
  '23503', null, 'a category with transactions cannot be deleted (hide it instead)');

select throws_ok(
  $$ update public.categories set kind = 'income' where default_key = 'coffee' $$,
  '23514', null, 'kind cannot change once the category has transactions');

-- Delete + restore, reorder
delete from public.categories where default_key in ('fuel', 'internet');
select is(public.restore_default_categories(), 2, 'restore_default_categories brings back deleted defaults');

select public.reorder_categories(array(
  select id from public.categories where default_key in ('internet', 'food') order by default_key desc));
select is(
  (select array_agg(default_key order by sort_order) from public.categories where default_key in ('internet', 'food')),
  array['internet', 'food'], 'reorder_categories sets the order from the array');

-- Not signed in
reset role;
set local role anon;
select throws_ok($$ select public.restore_default_categories() $$, '42501', null, 'anon cannot call category RPCs');

select * from finish();
rollback;
