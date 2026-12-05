-- Shared budgets and bill splitting (issue #23).
--
--   * A shared budget has an owner and members. Members are invited by email:
--     whoever signs in with that email sees the budget, no accept step.
--   * An expense is paid by one member and split into shares between members.
--     The shares always add up to the amount (checked at commit).
--   * Only members see or change anything in a shared budget.

create table public.shared_budgets (
  id         uuid primary key default gen_random_uuid(),
  owner_id   uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name       text not null check (char_length(btrim(name)) between 1 and 60),
  currency   char(3) not null default 'TND' check (currency ~ '^[A-Z]{3}$'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.shared_members (
  id           uuid primary key default gen_random_uuid(),
  budget_id    uuid not null references public.shared_budgets (id) on delete cascade,
  email        text not null check (email = lower(btrim(email)) and email ~ '^[^@\s]+@[^@\s]+$'),
  display_name text check (char_length(display_name) <= 80),
  created_at   timestamptz not null default now(),
  constraint shared_members_budget_email_key unique (budget_id, email),
  constraint shared_members_id_budget_key unique (id, budget_id)
);

-- A member who paid or owes something can't be removed (no cascade): settle first.
create table public.shared_expenses (
  id              uuid primary key default gen_random_uuid(),
  budget_id       uuid not null references public.shared_budgets (id) on delete cascade,
  paid_by         uuid not null,
  amount_millimes bigint not null check (amount_millimes > 0 and amount_millimes <= 1000000000000),
  note            text check (char_length(note) <= 500),
  occurred_on     date not null default current_date,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  constraint shared_expenses_id_budget_key unique (id, budget_id),
  constraint shared_expenses_payer_fk foreign key (paid_by, budget_id)
    references public.shared_members (id, budget_id)
);

create table public.shared_expense_splits (
  expense_id     uuid not null,
  budget_id      uuid not null,
  member_id      uuid not null,
  share_millimes bigint not null check (share_millimes >= 0),
  primary key (expense_id, member_id),
  constraint shared_splits_expense_fk foreign key (expense_id, budget_id)
    references public.shared_expenses (id, budget_id) on delete cascade,
  constraint shared_splits_member_fk foreign key (member_id, budget_id)
    references public.shared_members (id, budget_id)
);

create index shared_members_email_idx on public.shared_members (email);
create index shared_expenses_budget_idx on public.shared_expenses (budget_id, occurred_on desc);

create trigger shared_budgets_updated_at before update on public.shared_budgets
  for each row execute function public.set_updated_at();
create trigger shared_expenses_updated_at before update on public.shared_expenses
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Membership
-- ---------------------------------------------------------------------------

-- Security definer: reads auth.users and skips RLS on shared_members, which
-- would otherwise call itself through its own policy.
create function public.is_shared_member(budget uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.shared_budgets b
                 where b.id = budget and b.owner_id = auth.uid())
      or exists (select 1 from public.shared_members m
                 join auth.users u on u.id = auth.uid()
                 where m.budget_id = budget and m.email = lower(u.email));
$$;

revoke execute on function public.is_shared_member(uuid) from public, anon;

-- The owner is the first member, so they can pay and owe like everyone else.
create function public.add_shared_owner()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.shared_members (budget_id, email)
  select new.id, lower(u.email)
  from auth.users u
  where u.id = new.owner_id and u.email is not null
  on conflict do nothing;
  return new;
end;
$$;

revoke execute on function public.add_shared_owner() from public, anon, authenticated;

create trigger shared_budgets_add_owner after insert on public.shared_budgets
  for each row execute function public.add_shared_owner();

-- Shares must add up to the expense. Deferred, so the app can write the
-- expense and its splits in any order inside one transaction.
create function public.check_shared_split()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  e uuid;
  total bigint;
  shares bigint;
begin
  if tg_table_name = 'shared_expenses' then
    e := new.id;
  elsif tg_op = 'DELETE' then
    e := old.expense_id;
  else
    e := new.expense_id;
  end if;
  select amount_millimes into total from public.shared_expenses where id = e;
  if total is null then
    return null; -- expense deleted: its splits went with it
  end if;
  select coalesce(sum(share_millimes), 0) into shares
  from public.shared_expense_splits where expense_id = e;
  if shares <> total then
    raise exception 'shares (%) must add up to the expense (%)', shares, total
      using errcode = '23514';
  end if;
  return null;
end;
$$;

revoke execute on function public.check_shared_split() from public, anon, authenticated;

create constraint trigger shared_splits_add_up
  after insert or update or delete on public.shared_expense_splits
  deferrable initially deferred
  for each row execute function public.check_shared_split();

create constraint trigger shared_expenses_add_up
  after insert or update of amount_millimes on public.shared_expenses
  deferrable initially deferred
  for each row execute function public.check_shared_split();

-- ---------------------------------------------------------------------------
-- Row level security: members only
-- ---------------------------------------------------------------------------

alter table public.shared_budgets        enable row level security;
alter table public.shared_members        enable row level security;
alter table public.shared_expenses       enable row level security;
alter table public.shared_expense_splits enable row level security;

revoke all on table
  public.shared_budgets, public.shared_members,
  public.shared_expenses, public.shared_expense_splits
from anon;

revoke truncate on table
  public.shared_budgets, public.shared_members,
  public.shared_expenses, public.shared_expense_splits
from authenticated;

-- Budgets: members read; only the owner renames or deletes.
create policy "shared_budgets: members read" on public.shared_budgets
  for select to authenticated using ((select public.is_shared_member(id)));
create policy "shared_budgets: create own" on public.shared_budgets
  for insert to authenticated with check ((select auth.uid()) = owner_id);
create policy "shared_budgets: owner updates" on public.shared_budgets
  for update to authenticated
  using ((select auth.uid()) = owner_id) with check ((select auth.uid()) = owner_id);
create policy "shared_budgets: owner deletes" on public.shared_budgets
  for delete to authenticated using ((select auth.uid()) = owner_id);

-- Members: any member can invite (insert) or remove; nobody edits an email.
revoke update on public.shared_members from authenticated;

create policy "shared_members: members read" on public.shared_members
  for select to authenticated using (public.is_shared_member(budget_id));
create policy "shared_members: members invite" on public.shared_members
  for insert to authenticated with check (public.is_shared_member(budget_id));
create policy "shared_members: members remove" on public.shared_members
  for delete to authenticated using (public.is_shared_member(budget_id));

-- Expenses and splits: full access for members of the budget.
do $$
declare
  t text;
begin
  foreach t in array array['shared_expenses', 'shared_expense_splits'] loop
    execute format(
      'create policy "%1$s: members" on public.%1$I for all to authenticated '
      'using (public.is_shared_member(budget_id)) with check (public.is_shared_member(budget_id))', t);
  end loop;
end;
$$;
