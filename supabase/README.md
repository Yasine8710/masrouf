# Masrouf backend (Supabase)

Everything server-side lives here: the database schema (as migrations), row level
security, seed data, database tests and Edge Functions.

```
supabase/
  config.toml          local stack config (`supabase start`)
  migrations/          schema changes, applied in filename order. Never edit an applied one; add a new file.
  seed.sql             local test data (runs on `supabase db reset`, never in production)
  tests/database/      pgTAP tests (`supabase test db`)
  functions/           Edge Functions (Deno)
```

## Run Supabase locally

You need [Docker Desktop](https://docs.docker.com/desktop/) (running) and the
[Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started).
`npx supabase <command>` works too if you don't want to install the CLI globally.

```bash
supabase start        # first run downloads the images, takes a few minutes
supabase db reset     # re-applies all migrations + seed.sql from scratch
supabase test db      # runs supabase/tests/database/*.test.sql
supabase stop
```

`supabase start` prints the local URLs and keys. Studio (the web dashboard) is at
http://127.0.0.1:54323. Point the app at the local API with the printed
`API URL` and `anon key`.

Seed accounts (local only, defined in `seed.sql`):

| Email | Password | Data |
|---|---|---|
| amine@masrouf.test | masrouf-dev-1 | student, a month of spending, budgets |
| leila@masrouf.test | masrouf-dev-2 | salaried, used to check users can't see each other |

## Change the schema

```bash
supabase migration new add_something   # creates supabase/migrations/<timestamp>_add_something.sql
# write the SQL, then:
supabase db reset && supabase test db
```

Schema changes only go through new migration files, and Salma reviews them (see the work plan, issue #28).

## Deploy to the hosted project

```bash
supabase login
supabase link --project-ref <project-ref>   # from the dashboard URL
supabase db push                             # applies new migrations
```

## Data model

| Table | What it holds |
|---|---|
| `profiles` | One row per user: display name, language (`ar`/`fr`/`en`), currency |
| `default_categories` | Read-only template of the Tunisian default categories, with names in Darija, French and English |
| `categories` | Each user's own categories: a copy of every default plus their custom ones. `name` is null for an untouched default (show `default_categories.name_<locale>`), `hidden` hides it from pickers |
| `transactions` | Income and expenses: `type`, `amount_millimes`, `currency`, `category_id`, `occurred_on`, `note`, `source` (manual/voice/receipt/sms/recurring) |
| `budgets` | Monthly limit per category (`month` is the first day of the month) |
| `recurring` | Rules for repeating income and bills |

Rules that every table follows:

- **Money is an integer number of millimes** (1 TND = 1000 millimes): `12.500 TND` is stored as `12500`. Never use floats. Amounts are always positive; `type` says income or expense.
- **Row level security on every table.** A signed-in user only reads and writes their own rows. `user_id` defaults to the signed-in user, so the app doesn't need to send it. The `anon` role has no access.
- **Composite foreign keys** (`category_id, user_id`) stop a row from pointing at another user's category.
- **Deleting the auth user deletes all their data** (`on delete cascade`).
- A category that has transactions can't be deleted: hide it instead.
