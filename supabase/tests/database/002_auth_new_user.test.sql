-- Sign-up trigger (issue #4). Run with: supabase test db
begin;
select plan(10);

insert into auth.users (id, email, raw_user_meta_data) values
  ('c0000000-0000-4000-8000-000000000001', 'form@signup.test', '{"display_name":"  Sami  ","locale":"fr-TN"}'),
  ('c0000000-0000-4000-8000-000000000002', 'google@signup.test', '{"full_name":"Ines Ben Ali","email_verified":true}'),
  ('c0000000-0000-4000-8000-000000000003', 'bare@signup.test', null),
  ('c0000000-0000-4000-8000-000000000004', 'blank@signup.test', '{"display_name":"   ","full_name":"Omar Trabelsi"}');

select is(
  (select display_name from public.profiles where id = 'c0000000-0000-4000-8000-000000000001'),
  'Sami', 'profile is created on sign-up with the trimmed display name');

select is(
  (select locale from public.profiles where id = 'c0000000-0000-4000-8000-000000000001'),
  'fr', 'locale comes from sign-up metadata (fr-TN -> fr)');

select is(
  (select display_name from public.profiles where id = 'c0000000-0000-4000-8000-000000000002'),
  'Ines Ben Ali', 'Google sign-up uses full_name');

select is(
  (select display_name from public.profiles where id = 'c0000000-0000-4000-8000-000000000004'),
  'Omar Trabelsi', 'a blank display_name falls back to full_name');

select is(
  (select (display_name is null and locale = 'ar') from public.profiles where id = 'c0000000-0000-4000-8000-000000000003'),
  true, 'no metadata: no name, Arabic by default');

select is(
  (select count(*) from public.categories where user_id = 'c0000000-0000-4000-8000-000000000001'),
  (select count(*) from public.default_categories),
  'every default category is copied to the new user');

select is(
  (select count(*)::int from public.categories
   where user_id = 'c0000000-0000-4000-8000-000000000001' and name is null and not hidden),
  (select count(*)::int from public.default_categories),
  'copied defaults are visible and keep the localized default name');

-- The new user, signed in, sees their own data
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"c0000000-0000-4000-8000-000000000002","role":"authenticated"}', true);

select is((select count(*)::int from public.profiles), 1, 'a new user sees exactly their own profile');

select throws_ok(
  $$ insert into public.profiles (id) values ('c0000000-0000-4000-8000-000000000002') $$,
  '42501', null, 'users cannot create profile rows themselves');

select throws_ok(
  $$ select public.handle_new_user() $$,
  '42501', null, 'users cannot call the sign-up trigger function');

select * from finish();
rollback;
