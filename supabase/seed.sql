-- Local development seed. Runs on `supabase db reset`, never in production.
--
-- Test accounts (local only):
--   amine@masrouf.test / masrouf-dev-1   (student, a month of spending)
--   leila@masrouf.test / masrouf-dev-2   (salaried, used to test that users can't see each other)

-- ---------------------------------------------------------------------------
-- Auth users + email identities
-- ---------------------------------------------------------------------------

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change
) values
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-4111-8111-111111111111', 'authenticated', 'authenticated',
   'amine@masrouf.test', extensions.crypt('masrouf-dev-1', extensions.gen_salt('bf')), now(),
   '{"provider":"email","providers":["email"]}', '{"display_name":"Amine","locale":"ar"}', now(), now(), '', '', '', ''),
  ('00000000-0000-0000-0000-000000000000', '22222222-2222-4222-8222-222222222222', 'authenticated', 'authenticated',
   'leila@masrouf.test', extensions.crypt('masrouf-dev-2', extensions.gen_salt('bf')), now(),
   '{"provider":"email","providers":["email"]}', '{"display_name":"Leila","locale":"fr"}', now(), now(), '', '', '', '')
on conflict (id) do nothing;

insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
select gen_random_uuid(), u.id, u.id::text,
       jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
       'email', now(), now(), now()
from auth.users u
where u.email in ('amine@masrouf.test', 'leila@masrouf.test')
on conflict do nothing;

-- Profiles and categories. Once the sign-up trigger (issue #4) exists it has
-- already created these, and the inserts below do nothing.
insert into public.profiles (id, display_name, locale)
values ('11111111-1111-4111-8111-111111111111', 'Amine', 'ar'),
       ('22222222-2222-4222-8222-222222222222', 'Leila', 'fr')
on conflict (id) do nothing;

insert into public.categories (user_id, default_key, kind, icon, color, sort_order)
select u.id, d.key, d.kind, d.icon, d.color, d.sort_order
from public.default_categories d
cross join (values ('11111111-1111-4111-8111-111111111111'::uuid),
                   ('22222222-2222-4222-8222-222222222222'::uuid)) as u (id)
on conflict (user_id, default_key) do nothing;

-- ---------------------------------------------------------------------------
-- Transactions (dates relative to today so the dashboard always has data)
-- ---------------------------------------------------------------------------

with cat as (
  select user_id, default_key, id from public.categories
)
insert into public.transactions (user_id, type, amount_millimes, category_id, occurred_on, note, source)
select t.user_id, t.type::public.transaction_type, t.amount, c.id, current_date - t.days_ago, t.note,
       t.source::public.transaction_source
from (values
  -- Amine: student, pocket money from family
  ('11111111-1111-4111-8111-111111111111'::uuid, 'income',  400000, 'family_support', 28, 'masrouf mta3 echhar', 'manual'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'income',  150000, 'freelance',      12, 'design logo',         'manual'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',   1800, 'coffee',          0, '9ahwa',               'voice'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',   2500, 'coffee',          1, 'capucin',             'voice'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',   1800, 'coffee',          2, null,                  'manual'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',   3500, 'coffee',          4, 'café + croissant',    'manual'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',   1800, 'coffee',          6, null,                  'voice'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',  12000, 'louage_taxi',     3, 'louage Tunis-Sousse', 'voice'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',   7500, 'louage_taxi',     9, 'taxi',                'manual'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',    800, 'transport',       1, 'métro',               'manual'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',  25000, 'transport',      20, 'abonnement bus',      'manual'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',  10000, 'phone_recharge',  5, 'recharge Ooredoo',    'voice'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',  14500, 'food',            2, 'Monoprix',            'receipt'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',   6000, 'food',            7, 'chapati w jus',       'voice'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',  32000, 'going_out',       8, 'cinéma + resto',      'manual'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',  45000, 'education',      15, 'livres',              'manual'),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'expense',  60000, 'clothes',        18, 'sabbat',              'manual'),
  -- Leila: salaried
  ('22222222-2222-4222-8222-222222222222'::uuid, 'income', 1850000, 'salary',         25, 'salaire',             'manual'),
  ('22222222-2222-4222-8222-222222222222'::uuid, 'expense', 650000, 'rent',           24, 'loyer',               'manual'),
  ('22222222-2222-4222-8222-222222222222'::uuid, 'expense',  87400, 'bills',          10, 'STEG',                'receipt'),
  ('22222222-2222-4222-8222-222222222222'::uuid, 'expense',  31200, 'bills',          11, 'SONEDE',              'receipt'),
  ('22222222-2222-4222-8222-222222222222'::uuid, 'expense',  59000, 'internet',        6, 'fibre',               'manual'),
  ('22222222-2222-4222-8222-222222222222'::uuid, 'expense', 120000, 'fuel',            4, 'essence',             'manual'),
  ('22222222-2222-4222-8222-222222222222'::uuid, 'expense', 210500, 'food',            3, 'Carrefour',           'receipt')
) as t (user_id, type, amount, category_key, days_ago, note, source)
join cat c on c.user_id = t.user_id and c.default_key = t.category_key;

-- ---------------------------------------------------------------------------
-- Budgets for the current month
-- ---------------------------------------------------------------------------

insert into public.budgets (user_id, category_id, month, limit_millimes)
select c.user_id, c.id, date_trunc('month', current_date)::date, b.limit_millimes
from (values
  ('11111111-1111-4111-8111-111111111111'::uuid, 'coffee',      40000),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'louage_taxi', 50000),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'going_out',   60000),
  ('11111111-1111-4111-8111-111111111111'::uuid, 'food',       120000),
  ('22222222-2222-4222-8222-222222222222'::uuid, 'food',       450000),
  ('22222222-2222-4222-8222-222222222222'::uuid, 'fuel',       200000)
) as b (user_id, category_key, limit_millimes)
join public.categories c on c.user_id = b.user_id and c.default_key = b.category_key
on conflict (user_id, category_id, month) do nothing;
