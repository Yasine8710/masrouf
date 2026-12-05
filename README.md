<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/brand/masrouf-logo-dark.svg">
    <img src="assets/brand/masrouf-logo-light.svg" width="440" alt="Masrouf مصروف">
  </picture>
</p>

<p align="center">
  <strong>Say what you spent. Masrouf keeps the budget.</strong><br>
  A budgeting app for Tunisia: Darija, Arabic and French, dinars and millimes, offline first.
</p>

<p align="center">
  <a href="https://github.com/Yasine8710/masrouf/actions/workflows/ci.yml"><img src="https://github.com/Yasine8710/masrouf/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/Flutter-Android%20%7C%20iOS-02569B?logo=flutter" alt="Flutter: Android and iOS">
  <img src="https://img.shields.io/badge/backend-Supabase-3ECF8E?logo=supabase&logoColor=white" alt="Backend: Supabase">
  <img src="https://img.shields.io/badge/languages-FR%20%7C%20AR%20%7C%20EN-6D6573" alt="Languages: French, Arabic, English">
</p>

<p align="center">
  <a href="#about">About</a> ·
  <a href="#features">Features</a> ·
  <a href="#screenshots">Screenshots</a> ·
  <a href="#getting-started">Getting started</a> ·
  <a href="#project-structure">Project structure</a> ·
  <a href="#development">Development</a> ·
  <a href="#roadmap">Roadmap</a> ·
  <a href="#license">License</a>
</p>

---

## About

*Masrouf* (مصروف) means pocket money, or what you spend. Most budgeting apps are built
around cards and bank feeds. Many people in Tunisia pay in cash, get paid by SMS, and
talk in three languages at once. Masrouf is built for that: log a payment in a few
seconds, by hand, from a bank SMS or from a receipt photo, and always know what is safe
to spend today.

## Features

### Every day

| | |
|---|---|
| **Safe to spend today** | Income this month, minus what you spent, upcoming bills and savings goals, divided by the days left. |
| **Can I afford it?** | Type a price and get a yes or no, with the reason on each line. |
| **Transactions** | Income and spending with default and custom categories. |
| **Budgets** | A limit per category, with near-limit and over-budget warnings. |

### Less typing

| | |
|---|---|
| **Bank SMS** | Share a bank or wallet SMS to Masrouf and it opens a prefilled transaction. |
| **Receipt scan** | Take or pick a photo. It is read on the phone with ML Kit; nothing is uploaded. |
| **Recurring incomes and bills** | One tap confirms each one, and the phone reminds you the day before a bill is due. |

### Planning

| | |
|---|---|
| **Cash envelopes** | Put cash aside for food, going out, and so on, and see what is left in each. |
| **Seasons** | Plan ahead for spending peaks that come back every year: Ramadan, Eid, summer. |
| **Student mode** | Builds the month around a scholarship or allowance paid on a fixed day. |
| **Shared budgets** | Split expenses with others and see who owes whom. |

### Staying motivated

| | |
|---|---|
| **Pet** | A companion that is happy on budget, worried when spending runs ahead of the month, and sick when you go over. |
| **Wrapped** | A swipeable recap of the month, shareable as an image. |

### Under the hood

- **Offline first**: everything is saved on the phone (SQLite) and syncs to Supabase when online.
- **Three languages**: French, Arabic (right to left) and English, following the phone's language.
- **Light and dark** themes, following the phone.

## Screenshots

<!-- Screenshots and GIFs go here. -->

*Coming soon.*

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart 3.14 or later
- An Android emulator, an iOS simulator (macOS only) or a phone
- For the backend only: [Docker Desktop](https://docs.docker.com/desktop/) and the
  [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started)

### Run the app

```bash
git clone https://github.com/Yasine8710/masrouf.git
cd masrouf
flutter pub get
flutter run
```

Without backend keys, the app keeps all data on the phone and skips the login screen.

### Connect the backend (optional)

To sign in and sync, start the Supabase backend locally (see
[`supabase/README.md`](supabase/README.md)), then:

1. Copy `config/dev.example.json` to `config/dev.json` (it is git-ignored).
2. Fill in `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` with the values `supabase start` prints.
3. Run the app with the config:

```bash
flutter run --dart-define-from-file=config/dev.json
```

## Project structure

```
lib/
  app.dart            app shell and router (go_router)
  core/               theme, shared widgets, money formatting, Supabase setup
  features/<name>/    one folder per feature: screen, store, logic
  l10n/               app_fr.arb (template), app_ar.arb, app_en.arb
supabase/             schema migrations, row level security, pgTAP tests, Edge Functions
assets/
  fonts/              Archivo (Latin), Tajawal (Arabic)
  brand/              logo files
tool/brand_icons.py   regenerates the launcher icons from the logo
docs/                 iOS builds, SMS capture, privacy policy, security checklist
```

### Tech stack

| Layer | Choice |
|---|---|
| App | Flutter (Android and iOS), org id `tn.masrouf` |
| State | [Riverpod](https://riverpod.dev) |
| Routing | [go_router](https://pub.dev/packages/go_router) |
| On the phone | SQLite (`sqflite`), local notifications, ML Kit text recognition |
| Server | [Supabase](https://supabase.com): Postgres, row level security, Deno Edge Functions |

## Development

### Checks

CI runs these on every pull request. Run them before you push:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Backend tests: `supabase test db` (see [`supabase/README.md`](supabase/README.md)).

### Conventions

- **Design system** (`lib/core/theme`): every screen is a deep plum header with a white
  sheet over it. Magenta marks the active element, and colour on money always means
  something: green for income, amber near a limit, red when over. Tokens live in
  `app_colors.dart`, `app_spacing.dart` and `app_typography.dart`.
- **Components**: use the themed Material widgets, and `widgets/amount_text.dart` for money.
  Income and expense colours come from `MoneyColors.of(context)`.
- **Money**: format with `formatAmount()` in `core/money.dart`. Amounts are stored as
  integer millimes, TND by default, with Western digits in every language.
- **Languages**: add each new string to all three `.arb` files, then run `flutter pub get`
  to regenerate `AppLocalizations`. Use `EdgeInsetsDirectional` so Arabic mirrors.
- **Fonts**: Archivo for Latin text and for big amounts in every language, Tajawal for Arabic.

### Brand

The logo is **Kalima**: one shape that reads as the Arabic letter م (the first letter of
مصروف), a speech bubble, and a coin slot.

| File | Use |
|---|---|
| `assets/brand/masrouf-mark.svg` | The mark alone, the master shape |
| `assets/brand/masrouf-logo-light.svg` | Mark with the English and Arabic names, for light backgrounds |
| `assets/brand/masrouf-logo-dark.svg` | Mark with the English and Arabic names, for dark backgrounds |

The launcher icons are the mark in white on plum. After changing the mark, regenerate
them with `python tool/brand_icons.py` (needs Pillow).

### Docs

- [Backend (Supabase)](supabase/README.md)
- [iOS builds](docs/ios-builds.md)
- [SMS capture](docs/sms-capture.md)
- [Privacy policy](docs/privacy-policy.md)
- [Security checklist](docs/security-checklist.md)

## Roadmap

- [ ] **Voice logging** in Darija, Arabic or French. The `voice-parse` Edge Function exists; the app screen is next.
- [ ] **AI chat** about your spending. The `ai-chat` Edge Function exists; the app screen is next.
- [ ] Screenshots and GIFs in this README.

## License

All rights reserved, see [LICENSE](LICENSE). The code is public to read, not to reuse.
Archivo and Tajawal are under the SIL Open Font License; see the license files in
`assets/fonts/`.
