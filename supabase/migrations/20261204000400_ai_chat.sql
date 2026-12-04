-- AI features: per-user rate limits and the data summary the chat sends to the
-- LLM (issue #13). Voice entry (#12) uses the same quota table.

-- ---------------------------------------------------------------------------
-- Rate limits
-- ---------------------------------------------------------------------------

create table public.ai_limits (
  feature  text primary key,
  per_hour integer not null check (per_hour > 0),
  per_day  integer not null check (per_day > 0)
);

comment on table public.ai_limits is 'Requests allowed per user, per AI feature. Change the numbers here, no deploy needed.';

insert into public.ai_limits (feature, per_hour, per_day) values
  ('chat', 20, 60),
  ('voice', 60, 200);

create table public.ai_usage (
  id            bigint generated always as identity primary key,
  user_id       uuid not null references auth.users (id) on delete cascade,
  feature       text not null references public.ai_limits (feature),
  created_at    timestamptz not null default now(),
  model         text,
  input_tokens  integer,
  output_tokens integer
);

create index ai_usage_user_feature_time on public.ai_usage (user_id, feature, created_at desc);

comment on table public.ai_usage is 'One row per AI request, for rate limiting and cost tracking.';

alter table public.ai_limits enable row level security;
alter table public.ai_usage enable row level security;

-- Limits are read only by the quota function. Usage rows are written only by it.
revoke all on public.ai_limits from anon, authenticated;
revoke all on public.ai_usage from anon;
revoke insert, update, delete, truncate on public.ai_usage from authenticated;

create policy "ai_usage: read own" on public.ai_usage
  for select to authenticated using ((select auth.uid()) = user_id);

-- Takes one request from the caller's quota. Returns the usage row id, or null
-- when the caller is over the hourly or daily limit.
create function public.consume_ai_quota(p_feature text)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  lim public.ai_limits;
  used_hour integer;
  used_day integer;
  new_id bigint;
begin
  if uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  select * into lim from public.ai_limits where feature = p_feature;
  if not found then
    raise exception 'unknown AI feature %', p_feature using errcode = '22023';
  end if;

  -- One request at a time per user and feature, so parallel calls can't overshoot the limit.
  perform pg_advisory_xact_lock(hashtextextended(uid::text || ':' || p_feature, 0));

  select count(*) filter (where created_at > now() - interval '1 hour'), count(*)
  into used_hour, used_day
  from public.ai_usage
  where user_id = uid and feature = p_feature and created_at > now() - interval '1 day';

  if used_hour >= lim.per_hour or used_day >= lim.per_day then
    return null;
  end if;

  insert into public.ai_usage (user_id, feature) values (uid, p_feature) returning id into new_id;
  return new_id;
end;
$$;

-- Stores the token counts of a request taken with consume_ai_quota.
create function public.record_ai_usage(p_id bigint, p_model text, p_input_tokens integer, p_output_tokens integer)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.ai_usage
  set model = left(p_model, 100), input_tokens = greatest(p_input_tokens, 0), output_tokens = greatest(p_output_tokens, 0)
  where id = p_id and user_id = (select auth.uid()) and input_tokens is null;
$$;

revoke execute on function public.consume_ai_quota(text), public.record_ai_usage(bigint, text, integer, integer)
  from public, anon;
grant execute on function public.consume_ai_quota(text), public.record_ai_usage(bigint, text, integer, integer)
  to authenticated;

-- ---------------------------------------------------------------------------
-- Data summary for the chat
-- ---------------------------------------------------------------------------

-- Everything the assistant may know about the caller, as one JSON document:
-- totals for this and last month (overall and per category), this month's
-- budgets, recurring rules and the most recent transactions. Security invoker:
-- row level security limits it to the caller's own rows. No names or emails.
create function public.ai_financial_summary(p_today date default current_date)
returns jsonb
language sql
stable
set search_path = ''
as $$
with
  me as (
    select coalesce(p.currency, 'TND') as currency, coalesce(p.locale, 'ar') as locale
    from (select 1) one
    left join public.profiles p on p.id = (select auth.uid())
  ),
  b as (
    select date_trunc('month', p_today)::date as m0,
           (date_trunc('month', p_today) - interval '1 month')::date as m1
  ),
  tx as (
    select t.*, coalesce(l.label, 'Uncategorized') as category
    from public.transactions t
    left join public.category_labels l on l.id = t.category_id
    where t.currency = (select currency from me) and t.occurred_on <= p_today
  ),
  months as (
    select case when tx.occurred_on >= b.m0 then 'this_month' else 'last_month' end as period,
           tx.type, tx.category, sum(tx.amount_millimes) as total, count(*) as n
    from tx, b
    where tx.occurred_on >= b.m1
    group by 1, 2, 3
  )
select jsonb_build_object(
  'today', p_today,
  'currency', (select currency from me),
  'app_language', (select locale from me),
  'this_month', jsonb_build_object(
    'from', (select m0 from b),
    'income_millimes', coalesce((select sum(total) from months where period = 'this_month' and type = 'income'), 0),
    'expense_millimes', coalesce((select sum(total) from months where period = 'this_month' and type = 'expense'), 0),
    'by_category', coalesce((select jsonb_agg(jsonb_build_object(
        'category', category, 'type', type, 'total_millimes', total, 'transactions', n) order by total desc)
      from months where period = 'this_month'), '[]'::jsonb)
  ),
  'last_month', jsonb_build_object(
    'from', (select m1 from b),
    'income_millimes', coalesce((select sum(total) from months where period = 'last_month' and type = 'income'), 0),
    'expense_millimes', coalesce((select sum(total) from months where period = 'last_month' and type = 'expense'), 0),
    'by_category', coalesce((select jsonb_agg(jsonb_build_object(
        'category', category, 'type', type, 'total_millimes', total, 'transactions', n) order by total desc)
      from months where period = 'last_month'), '[]'::jsonb)
  ),
  'budgets_this_month', coalesce((
    select jsonb_agg(jsonb_build_object(
      'category', l.label, 'limit_millimes', bu.limit_millimes, 'spent_millimes', coalesce(s.spent, 0)) order by l.label)
    from public.budgets bu
    join public.category_labels l on l.id = bu.category_id
    cross join b
    left join lateral (
      select sum(tx.amount_millimes) as spent from tx
      where tx.category_id = bu.category_id and tx.type = 'expense' and tx.occurred_on >= b.m0
    ) s on true
    where bu.month = b.m0
  ), '[]'::jsonb),
  'recurring', coalesce((
    select jsonb_agg(jsonb_build_object(
      'type', r.type, 'amount_millimes', r.amount_millimes, 'category', coalesce(l.label, 'Uncategorized'),
      'frequency', r.frequency, 'next_due_on', r.next_due_on, 'note', r.note) order by r.next_due_on)
    from public.recurring r
    left join public.category_labels l on l.id = r.category_id
    where r.active
  ), '[]'::jsonb),
  'recent_transactions', coalesce((
    select jsonb_agg(x.j order by x.occurred_on desc, x.created_at desc)
    from (
      select tx.occurred_on, tx.created_at, jsonb_build_object(
        'date', tx.occurred_on, 'type', tx.type, 'amount_millimes', tx.amount_millimes,
        'category', tx.category, 'note', tx.note) as j
      from tx order by tx.occurred_on desc, tx.created_at desc limit 30
    ) x
  ), '[]'::jsonb),
  'history', jsonb_build_object(
    'first_transaction', (select min(occurred_on) from tx),
    'transaction_count', (select count(*) from tx)
  )
);
$$;

revoke execute on function public.ai_financial_summary(date) from public, anon;
grant execute on function public.ai_financial_summary(date) to authenticated;
