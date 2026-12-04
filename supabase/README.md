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
| `transactions` | Income and expenses: `type`, `amount_millimes`, `currency`, `category_id`, `occurred_on`, `note`, `source` (manual/voice/receipt/sms/recurring), `envelope_id` (expenses only) |
| `budgets` | Monthly limit per category (`month` is the first day of the month) |
| `recurring` | Rules for repeating income and bills |
| `envelopes` | Cash envelopes: `name`, `millimes` = all cash put in. Cash left = `millimes` minus the expenses with that `envelope_id` |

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

## Envelopes and recurring

| In the app | Call |
|---|---|
| Add / edit an envelope | upsert into `envelopes` (`id`, `name`, `millimes`); the app's own UUID is kept |
| Pay an expense from an envelope | set `transactions.envelope_id` (expenses only; must be your own envelope) |
| Delete an envelope | delete from `envelopes`; its expenses stay, with `envelope_id` set to null |
| Confirm a recurring income or bill | `rpc('confirm_recurring', {p_recurring_id: id})` returns the new transaction's id |

`confirm_recurring` adds the transaction due on `next_due_on` (source `recurring`) and
moves `next_due_on` one period ahead. Monthly and yearly items keep `start_on`'s day:
an item on the 31st is due Feb 28, then Mar 31. Past `end_on` the item becomes
inactive. The transaction id is the same UUID v5 the app makes
(`masrouf:recurring/<id>/<YYYYMM>`, URL namespace), so confirming a month the phone
already synced adds no copy. Errors: `P0002` not found (or not yours), `22023`
inactive.

## Edge Functions

Deno functions in `functions/`, one folder each, with shared code in `functions/_shared/`.
They always talk to the database **as the calling user** (the app's access token),
so row level security applies. API keys (Claude, speech-to-text) are Supabase
secrets and never reach the app.

```bash
cp supabase/.env.example supabase/.env      # fill in ANTHROPIC_API_KEY
supabase functions serve --env-file supabase/.env
deno test supabase/functions                 # unit tests (run from the repo root)
supabase secrets set --env-file supabase/.env && supabase functions deploy   # hosted project
```

### `ai-chat`: assistant grounded on the user's data (#13)

```
POST /functions/v1/ai-chat
Authorization: Bearer <user access token>
{ "messages": [{ "role": "user", "content": "9adech sraft 3al 9ahwa had echhar?" }], "today": "2026-12-04" }

200 { "reply": "..." }
400 bad_request | 401 unauthorized | 429 rate_limited | 502 ai_unavailable | 503 ai_busy   ->  { "error", "message" }
```

The app keeps the conversation and sends it each time (the last 20 messages
are used). `message` in an error is safe to show to the user.

- **What the LLM sees:** only the result of `ai_financial_summary()`: this and last month's totals (overall and per category), this month's budgets, recurring rules and the 30 most recent transactions. No names, emails or ids.
- **Rules in the prompt:** answer only from that data and say so when the answer isn't there; no investment advice; reply in the user's language; short answers.
- **Rate limit:** `ai_limits` table (chat: 20 per hour, 60 per day per user). Change the numbers there, no deploy needed. Each request is logged in `ai_usage` with its token counts.
- **Model:** `claude-opus-5-5` (override with the `ANTHROPIC_MODEL` secret), low effort, server-side fallback if a safety classifier declines, prompt caching for follow-up questions.

### `voice-parse`: speak a transaction (#12)

```
POST /functions/v1/voice-parse          multipart/form-data
Authorization: Bearer <user access token>
audio = <16 kHz mono 16-bit WAV, 0.3 to 30 s>     or     text = "khlast 12 dinar 9ahwa"
today = 2026-12-04                                  (the phone's local date)

200 { "transcript": "...", "drafts": [Draft...], "notices": [...] }
Draft = { type, amount_millimes | null, category_id | null, category_label, occurred_on, note, needs_amount }
400 bad_audio | audio_too_short | text_too_long | bad_request, 401, 413 audio_too_long,
429 rate_limited, 502 stt_unavailable | ai_unavailable, 503 ai_busy
```

Pipeline: audio → speech-to-text (provider from the `STT_PROVIDER` secret) →
Claude with the extraction prompt from the Darija spike (`functions/_shared/extract.ts`,
same file as `spikes/darija-voice/src/extract.ts`) → drafts. All API keys stay on the server.

**This function never saves.** The app shows the drafts on a confirm card and
inserts a transaction (`source = 'voice'`) only when the user taps Save.

What the app does with the answer:

| Case | Response | App |
|---|---|---|
| Normal | one draft | confirm card, user edits or saves |
| Several items in one sentence | several drafts, notice `several_items` | one card per draft, or a list with Save all |
| No amount heard | `amount_millimes: null`, `needs_amount: true`, notice `missing_amount` | card opens with the amount field focused; Save disabled until filled |
| Nothing heard / not about money | `drafts: []`, notice `nothing_heard` / `not_understood` | "Didn't catch that", offer to retry or type |
| User fixes the transcript | send `text` instead of `audio` | re-parse without recording again |
| No internet | (request fails) | keep the recording, offer manual entry; never block the user |

Record with the `record` package as WAV, 16 kHz, mono (`RecordConfig(encoder: AudioEncoder.wav, sampleRate: 16000, numChannels: 1)`).
Rate limit: `voice` in `ai_limits` (60 per hour, 200 per day per user).

### `delete-account`: delete the account and all data (#16)

```
POST /functions/v1/delete-account
Authorization: Bearer <user access token>
{ "confirm": "DELETE" }

200 { "deleted": true }      then sign out in the app
400 confirmation_required | 401 unauthorized | 500 delete_failed
```

Deletes the auth user with the admin API (the only use of the service-role key);
every table cascades from `auth.users`, so all of the user's rows go with it.

## Security

Release checklist and status: [`docs/security-checklist.md`](../docs/security-checklist.md).
Privacy policy draft: [`docs/privacy-policy.md`](../docs/privacy-policy.md).
CI runs `supabase test db` (including the cross-user RLS tests), the Edge
Function checks and a secret scan on every pull request.
