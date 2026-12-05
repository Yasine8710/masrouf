-- Cash envelopes (#46) and confirming a recurring item. Follow-ups from the
-- #36 review, for the app's Supabase sync (#45).

-- ---------------------------------------------------------------------------
-- Envelopes: cash set aside for one kind of spending ("food", "going out").
-- millimes is all the cash ever put in; the app subtracts the expenses paid
-- from the envelope to show what is left.
-- ---------------------------------------------------------------------------

create table public.envelopes (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name       text not null check (char_length(btrim(name)) between 1 and 40),
  millimes   bigint not null check (millimes >= 0 and millimes <= 1000000000000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint envelopes_id_user_key unique (id, user_id)
);

comment on table public.envelopes is
  'Cash envelopes. millimes = all cash put in; cash left = millimes minus the expenses with this envelope_id.';

create index envelopes_user_idx on public.envelopes (user_id);

create trigger envelopes_updated_at before update on public.envelopes
  for each row execute function public.set_updated_at();

alter table public.envelopes enable row level security;

create policy "envelopes: read own" on public.envelopes
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "envelopes: insert own" on public.envelopes
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "envelopes: update own" on public.envelopes
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "envelopes: delete own" on public.envelopes
  for delete to authenticated using ((select auth.uid()) = user_id);

revoke all on public.envelopes from anon;
grant select, insert, update, delete on public.envelopes to authenticated;

-- An expense can be paid from one of the user's own envelopes. Deleting the
-- envelope keeps the expense, paid from no envelope.
alter table public.transactions
  add column envelope_id uuid,
  add constraint transactions_envelope_fk foreign key (envelope_id, user_id)
    references public.envelopes (id, user_id) on delete set null (envelope_id),
  add constraint transactions_envelope_expense check (envelope_id is null or type = 'expense');

create index transactions_envelope on public.transactions (envelope_id) where envelope_id is not null;

-- ---------------------------------------------------------------------------
-- confirm_recurring: the income or bill due on next_due_on happened. Adds its
-- transaction and moves next_due_on one period ahead.
-- ---------------------------------------------------------------------------

create extension if not exists "uuid-ossp" with schema extensions;

create function public.confirm_recurring(p_recurring_id uuid)
returns uuid
language plpgsql
security invoker  -- runs under the caller's RLS: only your own items
set search_path = ''
as $$
declare
  r          public.recurring;
  due        date;
  next_due   date;
  next_month date;
  occurrence text;
  tx_id      uuid;
begin
  select * into r from public.recurring where id = p_recurring_id for update;
  if not found then
    raise exception 'recurring item not found' using errcode = 'P0002';
  end if;
  if not r.active then
    raise exception 'recurring item is not active' using errcode = '22023';
  end if;

  due := r.next_due_on;

  -- Same id as the app's idFor('recurring/<id>/<YYYYMM>') (UUID v5, URL
  -- namespace), so confirming on the phone and here makes one row, not two.
  occurrence := case r.frequency when 'monthly' then to_char(due, 'YYYYMM')
                                 else to_char(due, 'YYYY-MM-DD') end;
  tx_id := extensions.uuid_generate_v5(extensions.uuid_ns_url(),
                                       'masrouf:recurring/' || r.id || '/' || occurrence);

  insert into public.transactions
    (id, user_id, type, amount_millimes, currency, category_id, occurred_on, note, source, recurring_id)
  values
    (tx_id, r.user_id, r.type, r.amount_millimes, r.currency, r.category_id, due, r.note, 'recurring', r.id)
  on conflict (id) do nothing;  -- already confirmed (e.g. synced from the phone)

  -- Monthly and yearly keep start_on's day: the 31st falls on the 28th in
  -- February and is back on the 31st in March.
  if r.frequency = 'weekly' then
    next_due := due + 7;
  elsif r.frequency = 'yearly' then
    next_due := (r.start_on + make_interval(
      years => extract(year from due)::int + 1 - extract(year from r.start_on)::int))::date;
  else
    next_month := (date_trunc('month', due) + interval '1 month')::date;
    next_due := least(next_month + (extract(day from r.start_on)::int - 1),
                      (next_month + interval '1 month')::date - 1);
  end if;

  update public.recurring
     set next_due_on = next_due,
         active = (r.end_on is null or next_due <= r.end_on)
   where id = r.id;

  return tx_id;
end;
$$;

comment on function public.confirm_recurring(uuid) is
  'Adds the transaction due on next_due_on (idempotent id) and moves next_due_on one period ahead. Returns the transaction id.';

revoke execute on function public.confirm_recurring(uuid) from public, anon;
grant execute on function public.confirm_recurring(uuid) to authenticated;
