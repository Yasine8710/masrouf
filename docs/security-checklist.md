# Security and privacy checklist (issue #16)

Run through this before the first store release, and again before any release
that adds a table, an Edge Function, a storage bucket or a new third-party service.

## Status

| Item from #16 | Status | How it's checked |
|---|---|---|
| User A can't read user B's data | Done | `supabase/tests/database/005_security.test.sql`: A tries to read, create, change, take over and delete B's rows in every table, the labels view and every RPC; anon tries too. Runs in CI on every PR that touches `supabase/`. |
| No secrets in the app or repo | Done for the repo; app rules below | Secret scan (gitleaks) on every PR. Repo and all branches scanned on 2026-12-04: nothing found. API keys live in Supabase secrets; the app only gets the project URL and the anon key. |
| Privacy policy page | Draft | [`docs/privacy-policy.md`](privacy-policy.md): fill in the placeholders, get it reviewed, translate (ar, fr), publish at a public URL. |
| Delete account deletes all data | Done (backend) | `delete-account` Edge Function. The security test checks that deleting the auth user leaves no rows in any table, and fails if a new table's `user_id` doesn't cascade. App: Settings > Delete account (after #1). |

## Database (automated: `supabase test db`)

- Row level security on every table; policies limit every row to `auth.uid()`.
- The `anon` role has no access to any table, view or function, including ones added by future migrations (`*_security_hardening.sql` changes the default privileges).
- `SECURITY DEFINER` functions pin `search_path`; views use `security_invoker`.
- Every `user_id` references `auth.users` with `ON DELETE CASCADE`.

When you add a table: enable RLS, add the four `own` policies, cascade `user_id`, and add it to `005_security.test.sql`. The structural checks in that file catch most mistakes anyway.

## Hosted project (manual, Supabase dashboard)

- [ ] Authentication > Providers > Email: **Confirm email** on; leaked-password protection on.
- [ ] Authentication > URL configuration: only `masrouf://login-callback` (and the site URL) as redirect URLs.
- [ ] Authentication > Rate limits: defaults or stricter.
- [ ] Advisors > Security Advisor: no errors.
- [ ] Edge Function secrets set (`supabase secrets list`): `ANTHROPIC_API_KEY`, the STT provider's key. Nothing else holds them.
- [ ] Google / speech-to-text API keys restricted to their API (and to the Supabase egress where the provider allows it).
- [ ] Database backups: know the retention period and put it in the privacy policy.
- [ ] Spending limits / budget alerts set on Anthropic and the speech-to-text provider.

## App rules (after the scaffold, #1)

- [ ] Only `SUPABASE_URL` and the **anon key** in the app (e.g. `--dart-define`). Never the service-role key or any provider key.
- [ ] The app's `.gitignore` covers `.env*`, `android/key.properties`, `*.jks`, `*.keystore`, `ios/**/GoogleService-Info.plist` if it holds secrets.
- [ ] No transaction data, transcripts or tokens in logs or crash reports.
- [ ] Settings > Delete account calls `delete-account` with `{ "confirm": "DELETE" }` after a clear confirmation dialog, then signs out.
- [ ] Privacy policy linked from sign-up and from Settings; URL entered in App Store Connect and Google Play (Data safety form filled in to match the policy).
- [ ] iOS: Sign in with Apple if guideline 4.8 still requires it (see `supabase/README.md#auth`).

## Future features

- **Receipt scan (#17):** a Storage bucket doesn't cascade on account deletion. Use per-user folders (`<user_id>/...`), storage RLS policies, and delete the folder in `delete-account`.
- **Shared budgets (#23):** the first feature where users see each other's rows. Write the cross-user tests first.
