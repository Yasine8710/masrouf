-- Categories: defaults plus custom (issue #8)
--
-- Each user already has their own copy of every default category (sign-up
-- trigger, #4). From the app a user can:
--   * add a custom category      insert into categories (name, kind, icon, color)
--   * rename                     update categories set name = ...   (null = back to the default name)
--   * hide / show                update categories set hidden = ...
--   * pick icon and color        update categories set icon = ..., color = ...
--   * reorder                    select reorder_categories(array[id1, id2, ...])
--   * get deleted defaults back  select restore_default_categories()
-- and reads display names from the category_labels view.

-- ---------------------------------------------------------------------------
-- Integrity
-- ---------------------------------------------------------------------------

-- A category never moves to another user, and a default stays that default
-- (renaming only changes `name`). Its kind (income/expense) is fixed too, so
-- existing transactions keep making sense.
create function public.categories_guard()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.user_id is distinct from old.user_id then
    raise exception 'a category cannot change owner' using errcode = '42501';
  end if;
  if new.default_key is distinct from old.default_key then
    raise exception 'default_key cannot be changed' using errcode = '23514';
  end if;
  if new.kind is distinct from old.kind
     and exists (select 1 from public.transactions t where t.category_id = old.id) then
    raise exception 'cannot change income/expense of a category that has transactions' using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger categories_guard
  before update on public.categories
  for each row execute function public.categories_guard();

-- An expense must use an expense category and income an income category.
create function public.check_category_kind()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- A missing or someone else's category is left to the (category_id, user_id) foreign key.
  if new.category_id is not null and exists (
    select 1 from public.categories c where c.id = new.category_id and c.kind <> new.type
  ) then
    raise exception 'category kind does not match transaction type %', new.type using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger transactions_category_kind
  before insert or update of category_id, type on public.transactions
  for each row execute function public.check_category_kind();

create trigger recurring_category_kind
  before insert or update of category_id, type on public.recurring
  for each row execute function public.check_category_kind();

-- Keep the list reasonable (and the database safe from runaway clients).
create function public.limit_categories()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if (select count(*) from public.categories where user_id = new.user_id) >= 200 then
    raise exception 'too many categories (max 200)' using errcode = '54000';
  end if;
  return new;
end;
$$;

create trigger categories_limit
  before insert on public.categories
  for each row execute function public.limit_categories();

-- ---------------------------------------------------------------------------
-- Display names in the user's language
-- ---------------------------------------------------------------------------

create view public.category_labels
with (security_invoker = true)  -- runs with the caller's RLS: you only see your own rows
as
select
  c.id,
  c.user_id,
  c.default_key,
  c.kind,
  coalesce(
    c.name,
    case p.locale when 'fr' then d.name_fr when 'en' then d.name_en else d.name_ar end
  ) as label,
  c.name is not null as renamed,
  c.icon,
  c.color,
  c.hidden,
  c.sort_order,
  d.name_ar as default_name_ar,
  d.name_fr as default_name_fr,
  d.name_en as default_name_en
from public.categories c
left join public.default_categories d on d.key = c.default_key
left join public.profiles p on p.id = c.user_id;

comment on view public.category_labels is
  'Categories with the name to show: the custom name, or the default name in the user''s language.';

revoke all on public.category_labels from anon;
grant select on public.category_labels to authenticated;

-- ---------------------------------------------------------------------------
-- RPCs (security invoker: they run under the caller's RLS)
-- ---------------------------------------------------------------------------

-- Sets sort_order from the position in the array. Ids the caller doesn't own are ignored.
create function public.reorder_categories(ordered_ids uuid[])
returns void
language sql
set search_path = ''
as $$
  update public.categories c
  set sort_order = o.pos * 10
  from unnest(ordered_ids) with ordinality as o (id, pos)
  where c.id = o.id and c.user_id = (select auth.uid());
$$;

-- Re-adds default categories the user deleted, and returns how many came back.
create function public.restore_default_categories()
returns integer
language plpgsql
set search_path = ''
as $$
declare
  added integer;
begin
  insert into public.categories (user_id, default_key, kind, icon, color, sort_order)
  select (select auth.uid()), d.key, d.kind, d.icon, d.color, d.sort_order
  from public.default_categories d
  on conflict (user_id, default_key) do nothing;
  get diagnostics added = row_count;
  return added;
end;
$$;

revoke execute on function public.reorder_categories(uuid[]), public.restore_default_categories() from public, anon;
grant execute on function public.reorder_categories(uuid[]), public.restore_default_categories() to authenticated;

-- Trigger-only functions
revoke execute on function public.categories_guard(), public.check_category_kind(), public.limit_categories()
  from public, anon, authenticated;
