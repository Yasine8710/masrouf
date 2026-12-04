-- Masrouf: first-pass schema (issue #3)
--
-- Conventions
--   * Every user-owned table has user_id -> auth.users(id) ON DELETE CASCADE,
--     so deleting the auth user deletes all of their data.
--   * Row level security is enabled on every table. A signed-in user only sees
--     and changes their own rows. The anon role gets no access at all.
--   * Money is stored as integer thousandths of the currency unit
--     ("millimes": 1 TND = 1000 millimes). Never floats.
--   * Foreign keys to categories/recurring are composite (id, user_id), so a
--     row can only point at a category or rule owned by the same user.

-- ---------------------------------------------------------------------------
-- Types
-- ---------------------------------------------------------------------------

create type public.transaction_type as enum ('income', 'expense');

create type public.transaction_source as enum ('manual', 'voice', 'receipt', 'sms', 'recurring');

create type public.recurring_frequency as enum ('weekly', 'monthly', 'yearly');

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- profiles: one row per auth user
-- ---------------------------------------------------------------------------

create table public.profiles (
  id           uuid primary key references auth.users (id) on delete cascade,
  display_name text check (char_length(display_name) <= 80),
  locale       text not null default 'ar' check (locale in ('ar', 'fr', 'en')),
  currency     char(3) not null default 'TND' check (currency ~ '^[A-Z]{3}$'),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

comment on table public.profiles is 'One row per auth user. Created by the sign-up trigger (issue #4).';

-- ---------------------------------------------------------------------------
-- default_categories: the template every new user starts with
-- ---------------------------------------------------------------------------

create table public.default_categories (
  key        text primary key check (key ~ '^[a-z][a-z0-9_]*$'),
  kind       public.transaction_type not null,
  name_ar    text not null,
  name_fr    text not null,
  name_en    text not null,
  icon       text not null,
  color      text not null check (color ~ '^#[0-9A-F]{6}$'),
  sort_order integer not null
);

comment on table public.default_categories is
  'Read-only template. Each user gets their own copy in public.categories, so they can rename or hide it.';

-- ---------------------------------------------------------------------------
-- categories: each user's own list (copies of the defaults + custom ones)
-- ---------------------------------------------------------------------------

create table public.categories (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  default_key text references public.default_categories (key),
  -- null name = not renamed: the app shows the default's name in the user's language
  name        text check (char_length(btrim(name)) between 1 and 40),
  kind        public.transaction_type not null default 'expense',
  icon        text not null default 'category' check (char_length(icon) <= 64),
  color       text not null default '#6B7280' check (color ~ '^#[0-9A-F]{6}$'),
  hidden      boolean not null default false,
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  constraint categories_named check (name is not null or default_key is not null),
  constraint categories_id_user_key unique (id, user_id),
  constraint categories_user_default_key unique (user_id, default_key)
);

create unique index categories_user_name_key
  on public.categories (user_id, lower(btrim(name)))
  where name is not null;

comment on column public.categories.name is
  'Custom name. Null for an untouched default category: display default_categories.name_<locale> instead.';
comment on column public.categories.hidden is
  'Hidden categories are kept (old transactions still point at them) but not offered for new ones.';

-- ---------------------------------------------------------------------------
-- recurring: rules for income and bills that repeat (filled in by issue #14)
-- ---------------------------------------------------------------------------

create table public.recurring (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null default auth.uid() references auth.users (id) on delete cascade,
  type            public.transaction_type not null,
  amount_millimes bigint not null check (amount_millimes > 0 and amount_millimes <= 1000000000000),
  currency        char(3) not null default 'TND' check (currency ~ '^[A-Z]{3}$'),
  category_id     uuid,
  note            text check (char_length(note) <= 500),
  frequency       public.recurring_frequency not null default 'monthly',
  start_on        date not null default current_date,
  end_on          date,
  next_due_on     date not null default current_date,
  active          boolean not null default true,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  constraint recurring_id_user_key unique (id, user_id),
  constraint recurring_dates check (end_on is null or end_on >= start_on),
  constraint recurring_category_fk foreign key (category_id, user_id)
    references public.categories (id, user_id)
);

-- ---------------------------------------------------------------------------
-- transactions
-- ---------------------------------------------------------------------------

create table public.transactions (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null default auth.uid() references auth.users (id) on delete cascade,
  type            public.transaction_type not null,
  amount_millimes bigint not null check (amount_millimes > 0 and amount_millimes <= 1000000000000),
  currency        char(3) not null default 'TND' check (currency ~ '^[A-Z]{3}$'),
  category_id     uuid,
  occurred_on     date not null default current_date,
  note            text check (char_length(note) <= 500),
  source          public.transaction_source not null default 'manual',
  recurring_id    uuid,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  -- A used category can't be deleted; hide it instead (categories.hidden).
  constraint transactions_category_fk foreign key (category_id, user_id)
    references public.categories (id, user_id),
  constraint transactions_recurring_fk foreign key (recurring_id, user_id)
    references public.recurring (id, user_id) on delete set null (recurring_id)
);

comment on column public.transactions.amount_millimes is
  'Integer thousandths of the currency unit. 12.500 TND = 12500. Always positive; the sign comes from type.';

-- ---------------------------------------------------------------------------
-- budgets: monthly limit per category (filled in by issue #9)
-- ---------------------------------------------------------------------------

create table public.budgets (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null default auth.uid() references auth.users (id) on delete cascade,
  category_id    uuid not null,
  month          date not null check (month = date_trunc('month', month)::date),
  limit_millimes bigint not null check (limit_millimes > 0 and limit_millimes <= 1000000000000),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  constraint budgets_user_category_month_key unique (user_id, category_id, month),
  constraint budgets_category_fk foreign key (category_id, user_id)
    references public.categories (id, user_id) on delete cascade
);

comment on column public.budgets.month is 'First day of the month, e.g. 2026-12-01.';

-- ---------------------------------------------------------------------------
-- Indexes
-- ---------------------------------------------------------------------------

create index categories_user_idx      on public.categories (user_id, sort_order);
create index transactions_user_date   on public.transactions (user_id, occurred_on desc);
create index transactions_category    on public.transactions (category_id);
create index transactions_recurring   on public.transactions (recurring_id) where recurring_id is not null;
create index recurring_user_due       on public.recurring (user_id, next_due_on) where active;
create index recurring_category       on public.recurring (category_id);
create index budgets_user_month       on public.budgets (user_id, month);
create index budgets_category         on public.budgets (category_id);

-- ---------------------------------------------------------------------------
-- updated_at triggers
-- ---------------------------------------------------------------------------

create trigger profiles_updated_at     before update on public.profiles     for each row execute function public.set_updated_at();
create trigger categories_updated_at   before update on public.categories   for each row execute function public.set_updated_at();
create trigger recurring_updated_at    before update on public.recurring    for each row execute function public.set_updated_at();
create trigger transactions_updated_at before update on public.transactions for each row execute function public.set_updated_at();
create trigger budgets_updated_at      before update on public.budgets      for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Row level security
-- ---------------------------------------------------------------------------

alter table public.profiles           enable row level security;
alter table public.default_categories enable row level security;
alter table public.categories         enable row level security;
alter table public.recurring          enable row level security;
alter table public.transactions       enable row level security;
alter table public.budgets            enable row level security;

-- Nothing in this app is public: take the anon role's default grants away.
revoke all on table
  public.profiles, public.default_categories, public.categories,
  public.recurring, public.transactions, public.budgets
from anon;

-- profiles: read and update your own row. Rows are created by the sign-up
-- trigger and removed with the auth user, so no insert/delete policy.
revoke insert, delete, truncate on public.profiles from authenticated;

create policy "profiles: read own" on public.profiles
  for select to authenticated using ((select auth.uid()) = id);

create policy "profiles: update own" on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

-- default_categories: read-only for signed-in users.
revoke insert, update, delete, truncate on public.default_categories from authenticated;

create policy "default_categories: read" on public.default_categories
  for select to authenticated using (true);

-- User-owned tables: full access to your own rows only.
do $$
declare
  t text;
begin
  foreach t in array array['categories', 'recurring', 'transactions', 'budgets'] loop
    execute format(
      'create policy "%1$s: read own" on public.%1$I for select to authenticated using ((select auth.uid()) = user_id)', t);
    execute format(
      'create policy "%1$s: insert own" on public.%1$I for insert to authenticated with check ((select auth.uid()) = user_id)', t);
    execute format(
      'create policy "%1$s: update own" on public.%1$I for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id)', t);
    execute format(
      'create policy "%1$s: delete own" on public.%1$I for delete to authenticated using ((select auth.uid()) = user_id)', t);
    execute format('revoke truncate on public.%I from authenticated', t);
  end loop;
end;
$$;

-- ---------------------------------------------------------------------------
-- Default categories for Tunisia (names: Darija in Arabic script, French, English;
-- icons are Material Symbols names)
-- ---------------------------------------------------------------------------

insert into public.default_categories (key, kind, name_ar, name_fr, name_en, icon, color, sort_order) values
  ('food',           'expense', 'ماكلة',              'Alimentation',          'Food',              'shopping_basket',     '#E4572E', 10),
  ('coffee',         'expense', 'قهوة',               'Café',                  'Coffee',            'local_cafe',          '#8D6E63', 20),
  ('transport',      'expense', 'نقل',                'Transport',             'Transport',         'directions_bus',      '#2E86AB', 30),
  ('louage_taxi',    'expense', 'لواج وتاكسي',        'Louage et taxi',        'Louage and taxi',   'local_taxi',          '#F6AE2D', 40),
  ('fuel',           'expense', 'بنزين',              'Carburant',             'Fuel',              'local_gas_station',   '#5D6D7E', 50),
  ('rent',           'expense', 'كراء',               'Loyer',                 'Rent',              'home',                '#6A4C93', 60),
  ('bills',          'expense', 'فواتير الستاغ والصوناد', 'Factures STEG et SONEDE', 'Bills (STEG, SONEDE)', 'receipt_long', '#1B998B', 70),
  ('phone_recharge', 'expense', 'شحن التليفون',       'Recharge téléphone',    'Phone top-up',      'phone_android',       '#3D5A80', 80),
  ('internet',       'expense', 'أنترنات',            'Internet',              'Internet',          'wifi',                '#118AB2', 90),
  ('family',         'expense', 'العايلة',            'Famille',               'Family',            'family_restroom',     '#EF476F', 100),
  ('going_out',      'expense', 'خرجات',              'Sorties',               'Going out',         'celebration',         '#FF8C42', 110),
  ('health',         'expense', 'صحة ودواء',          'Santé et pharmacie',    'Health',            'local_hospital',      '#D62828', 120),
  ('education',      'expense', 'قراية',              'Études',                'Education',         'school',              '#4361EE', 130),
  ('clothes',        'expense', 'حوايج',              'Vêtements',             'Clothes',           'checkroom',           '#B5179E', 140),
  ('occasions',      'expense', 'مناسبات وأعياد',     'Fêtes et occasions',    'Occasions and Eid', 'redeem',              '#7B2CBF', 150),
  ('other_expense',  'expense', 'مصاريف أخرى',        'Autres dépenses',       'Other expenses',    'more_horiz',          '#6B7280', 990),
  ('salary',         'income',  'شهرية',              'Salaire',               'Salary',            'payments',            '#2A9D8F', 10),
  ('freelance',      'income',  'خدمة حرة',           'Freelance',             'Freelance',         'work',                '#40916C', 20),
  ('family_support', 'income',  'مصروف من العايلة',   'Aide familiale',        'Family support',    'volunteer_activism',  '#52B788', 30),
  ('other_income',   'income',  'مداخيل أخرى',        'Autres revenus',        'Other income',      'savings',             '#74C69D', 990);
