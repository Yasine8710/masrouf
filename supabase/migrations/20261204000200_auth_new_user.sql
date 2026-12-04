-- Sign-up (issue #4): every new auth user gets a profile row and their own copy
-- of the default categories, in the same transaction as the sign-up itself.

create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  meta jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  name text;
  lang text;
begin
  -- display_name from our own sign-up form; full_name / name from Google.
  -- A blank value doesn't count, so "  " can't hide Google's full_name.
  name := coalesce(nullif(btrim(meta ->> 'display_name'), ''),
                   nullif(btrim(meta ->> 'full_name'), ''),
                   nullif(btrim(meta ->> 'name'), ''));
  lang := lower(left(coalesce(meta ->> 'locale', ''), 2));
  if lang not in ('ar', 'fr', 'en') then
    lang := 'ar';
  end if;

  insert into public.profiles (id, display_name, locale)
  values (new.id, left(name, 80), lang)
  on conflict (id) do nothing;

  insert into public.categories (user_id, default_key, kind, icon, color, sort_order)
  select new.id, d.key, d.kind, d.icon, d.color, d.sort_order
  from public.default_categories d
  on conflict (user_id, default_key) do nothing;

  return new;
end;
$$;

comment on function public.handle_new_user() is
  'After insert on auth.users: creates the profile and copies the default categories.';

-- Only the trigger calls this.
revoke execute on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
