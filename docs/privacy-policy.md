# Masrouf Privacy Policy

> **DRAFT for the team to review (issue #16). Not published yet.** Fill in everything in
> [brackets], check that every statement still matches the app, and have it reviewed
> before release. Both app stores need this page at a public URL (e.g. GitHub Pages
> from `docs/`). Arabic and French versions are still to be written.

_Last updated: [date]_

Masrouf ("we") is a budgeting app that helps you track your income and spending, by voice or by hand. This policy explains what data the app collects, why, who processes it, and how you can delete it.

**In short:** we only collect what the app needs to work. We don't sell your data, we don't show ads, and you can delete your account and all of your data from the app at any time.

## Who we are

[Legal name of the person or company publishing the app], [address], Tunisia.
Contact: [privacy contact email].

## What we collect and why

| Data | Why | Kept |
|---|---|---|
| **Account**: email address, password (stored only as a secure hash by our authentication provider), display name, app language. If you sign in with Google: your name and email from your Google account. | To create your account and log you in. | Until you delete your account. |
| **Your money records**: transactions (amount, type, category, date, note), categories, budgets, recurring income and bills. | This is the app: to show your spending, budgets and analysis. | Until you delete them or your account. |
| **Voice recordings**, when you use voice entry. | To turn what you said into a transaction. The recording is sent to our speech-to-text provider, and the text to our AI provider. | Not stored by us. Processed and discarded. You always confirm before anything is saved. |
| **AI assistant questions**, when you use the chat. | To answer your question. Your question and a summary of your own records (totals per category, budgets, recent transactions: no name or email) are sent to our AI provider. | Not stored by us; the conversation stays on your phone. |
| **AI usage counts**: how many AI requests you made and their size. | To limit usage fairly and control costs. | [90 days] |

We don't use advertising or tracking SDKs, and we don't build advertising profiles.

## Who processes your data

We use these service providers. They process data only to provide their service to us:

- **Supabase** (database, authentication, server functions). Data is stored in [region, e.g. the EU (Frankfurt)].
- **Anthropic** (Claude): AI assistant and understanding voice entries. [Check and state Anthropic's data retention and training policy for API data at the time of publishing.]
- **[Speech-to-text provider chosen by the Darija spike: Google Cloud / Microsoft Azure / OpenAI]**: transcribing voice entries. [State its retention policy for audio sent through the API.]
- **Google**, only if you choose Google sign-in.

Some of these providers process data outside Tunisia. [Describe the safeguards, e.g. the providers' data processing terms.]

## Your rights

You can, at any time:

- **See and change** your data in the app.
- **Delete your account**: Settings > Delete account. This permanently deletes your account and all of your data (transactions, categories, budgets, recurring rules, usage counts) immediately. [Backups: say how long deleted data may remain in backups, e.g. "up to 7 days", or that there are none.]
- **Ask us** for a copy of your data, or anything else about your data: [privacy contact email].

These rights come from Tunisia's personal data protection law (Organic Law No. 2004-63) [and the GDPR for users in the EU, if applicable]. You can also contact the Instance Nationale de Protection des Données Personnelles (INPDP). [Check whether the app needs to be declared to the INPDP.]

## Security

Your data is sent over encrypted connections. In our database, each account can only read its own data (row level security), and our API keys stay on our servers, never in the app.

## Children

Masrouf is not meant for children under [13/16]. [Decide the minimum age, especially with student mode (#27).]

## Changes

If we change this policy, we'll update the date above and tell you in the app if the change is important.
