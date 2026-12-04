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

## Auth

Supabase Auth with email + password and Google. Set up in issue #4.

**What happens on sign-up:** the `on_auth_user_created` trigger
(`migrations/*_auth_new_user.sql`) creates the user's `profiles` row and copies
every default category into their `categories`, in the same transaction. The
display name comes from the sign-up metadata (`display_name` from our form,
`full_name`/`name` from Google) and the language from `locale` (`ar` if missing).

**Settings** (`config.toml`, mirror them on the hosted project under Authentication):

- Passwords: at least 8 characters, letters and digits.
- Email confirmation: off locally (no SMTP), **turn it on in the hosted project**.
- Redirect URL for the app: `masrouf://login-callback`. Must match the URL scheme the app registers.
- Sessions: refresh-token rotation on (default). `supabase_flutter` stores the session on the device and refreshes it, so users stay logged in across restarts.

### Google sign-in

1. In Google Cloud Console > APIs & Services > Credentials, create OAuth client IDs: one **Web** (its secret goes to Supabase), one **iOS** (bundle ID), one **Android** (package name + SHA-1 of the signing key, debug and release).
2. Hosted project: Dashboard > Authentication > Providers > Google: enable, paste the web client ID and secret, add the iOS and Android client IDs to "Authorized Client IDs". Leave "Skip nonce check" off; turn it on only if iOS native sign-in fails with a nonce error.
3. Local: put the IDs in `supabase/.env` (see `.env.example`) and set `enabled = true` under `[auth.external.google]`.

### App side (after the Flutter scaffold, #1)

- `Supabase.initialize(url, anonKey)` at startup. Only the URL and the **anon key** go in the app; never the service-role key.
- Email: `auth.signUp(email:, password:, data: {'display_name': name, 'locale': locale}, emailRedirectTo: 'masrouf://login-callback')`, `auth.signInWithPassword(...)`, `auth.signOut()`.
- Google: get an ID token with the `google_sign_in` package, then `auth.signInWithIdToken(provider: OAuthProvider.google, idToken:, accessToken:)`.
- Route on `auth.onAuthStateChange`: signed out → login screen, signed in → home.

### App Store: Sign in with Apple

App Review guideline 4.8 (Login Services) says an app that uses a third-party login such as Google must also offer an equivalent login option with privacy protections (Sign in with Apple meets it). Email + password alone may not count, since the exception is only for apps that use their own account system *exclusively*. **Before the first iOS release, read the current text of [guideline 4.8](https://developer.apple.com/app-store/review/guidelines/#login-services)**. If it still applies, add Sign in with Apple on iOS: `sign_in_with_apple` package + `auth.signInWithIdToken(provider: OAuthProvider.apple, ...)`, and enable the Apple provider (`[auth.external.apple]`). The sign-up trigger already handles it.

## Categories

Every user starts with their own copy of the Tunisian defaults (food, coffee,
transport, louage and taxi, fuel, rent, STEG/SONEDE bills, phone top-up,
internet, family, going out, health, education, clothes, occasions and Eid,
other; income: salary, freelance, family support, other). Issue #8.

| In the app | Call |
|---|---|
| List with names to show | `select * from category_labels where not hidden order by kind, sort_order` (`label` is the custom name, or the default name in the user's language) |
| Add a custom category | `insert into categories (name, kind, icon, color)` (`icon` is a Material Symbols name, `color` is `#RRGGBB`) |
| Rename / back to default name | `update categories set name = 'Kahwa'` / `set name = null` |
| Hide / show | `update categories set hidden = true` |
| Change icon or color | `update categories set icon = ..., color = ...` |
| Reorder | `rpc('reorder_categories', {ordered_ids: [...]})` |
| Bring back deleted defaults | `rpc('restore_default_categories')` returns how many came back |

Rules the database enforces: custom names are unique per user (ignoring case and
spaces); a category with transactions can't be deleted (hide it) or switch
between income and expense; an expense must use an expense category and income
an income category; at most 200 categories per user.
