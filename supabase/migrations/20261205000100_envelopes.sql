-- Envelopes: cash set aside for one kind of spending (app: lib/features/envelopes).
-- Same conventions as the init schema: user-owned, RLS, money in millimes.

create table public.envelopes (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name            text not null check (char_length(btrim(name)) between 1 and 40),
  -- 0 allowed: the app lets an envelope start empty
  amount_millimes bigint not null default 0 check (amount_millimes >= 0 and amount_millimes <= 1000000000000),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  constraint envelopes_id_user_key unique (id, user_id)
);

comment on column public.envelopes.amount_millimes is
  'All cash ever put in. What is left = this minus the expenses that point at the envelope.';

-- Deleting an envelope keeps its expenses, paid from no envelope.
alter table public.transactions
  add column envelope_id uuid,
  add constraint transactions_envelope_fk foreign key (envelope_id, user_id)
    references public.envelopes (id, user_id) on delete set null (envelope_id);

create index envelopes_user_idx    on public.envelopes (user_id);
create index transactions_envelope on public.transactions (envelope_id) where envelope_id is not null;

create trigger envelopes_updated_at before update on public.envelopes for each row execute function public.set_updated_at();

alter table public.envelopes enable row level security;

revoke all on table public.envelopes from anon;
revoke truncate on public.envelopes from authenticated;

create policy "envelopes: read own" on public.envelopes
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "envelopes: insert own" on public.envelopes
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "envelopes: update own" on public.envelopes
  for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "envelopes: delete own" on public.envelopes
  for delete to authenticated using ((select auth.uid()) = user_id);
