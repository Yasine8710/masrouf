<p align="center">
  <img src="ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png" width="112" alt="Masrouf logo">
</p>

<h1 align="center">Masrouf <sub>مصروف</sub></h1>

<p align="center">
  <strong>Say what you spent. Masrouf keeps the budget.</strong><br>
  A budgeting app for Tunisia: Darija, Arabic and French, dinars and millimes, offline first.
</p>

<p align="center">
  <a href="https://github.com/Yasine8710/masrouf/actions/workflows/ci.yml"><img src="https://github.com/Yasine8710/masrouf/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/Flutter-Android%20%7C%20iOS-02569B?logo=flutter" alt="Flutter: Android and iOS">
  <img src="https://img.shields.io/badge/backend-Supabase-3ECF8E?logo=supabase&logoColor=white" alt="Backend: Supabase">
</p>

<!-- Screenshots and GIFs go here. -->

## Why Masrouf

*Masrouf* means pocket money, or what you spend. Most budgeting apps are built around
cards and bank feeds. Many people in Tunisia pay in cash, get paid by SMS, and talk in
three languages at once. Masrouf is built for that: log a payment in a few seconds, by
hand, from a bank SMS or from a receipt photo, and always know what is safe to spend today.

## Features

**Every day**
- **Safe to spend today**: income this month, minus what you spent, upcoming bills and
  savings goals, divided by the days left.
- **Can I afford it?**: type a price and get a yes or no, with the reason on each line.
- **Transactions** with default and custom categories.
- **Budgets** per category, with near-limit and over-budget warnings.

**Less typing**
- **Bank SMS**: share a bank or wallet SMS to Masrouf and it opens a prefilled transaction.
- **Receipt scan**: take or pick a photo. It is read on the phone (ML Kit), nothing is uploaded.
- **Recurring incomes and bills**: one tap confirms each one, and the phone reminds you the day before a bill.

**Planning**
- **Cash envelopes**: put cash aside for food, going out, and so on, and see what is left in each.
- **Seasons**: plan ahead for spending peaks that come back every year: Ramadan, Eid, summer.
- **Student mode**: builds a month around a scholarship or allowance paid on a fixed day.
- **Shared budgets**: split expenses and see who owes whom.

**Staying motivated**
- **Pet**: a companion that is happy on budget, worried when spending runs ahead of the
  month, and sick when you go over.
- **Wrapped**: a swipeable recap of the month, shareable as an image.

**Under the hood**
- **Offline first**: everything is saved on the phone (SQLite) and syncs to Supabase when online.
- **Three languages**: French, Arabic (right to left) and English, following the phone's language.
- **Light and dark** themes, following the phone.

### In progress
- **Voice logging** in Darija, Arabic or French. The `voice-parse` Edge Function exists; the app screen is coming.
- **AI chat** about your spending. The `ai-chat` Edge Function exists; the app screen is coming.

## Getting started

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.14 or
later) and an Android emulator, an iOS simulator or a phone.

```bash
git clone https://github.com/Yasine8710/masrouf.git
cd masrouf
flutter pub get
flutter run
```

Without backend keys the app keeps all data on the phone and skips the login screen.
To sign in and sync, run the Supabase backend locally ([`supabase/README.md`](supabase/README.md)),
copy `config/dev.example.json` to `config/dev.json`, fill in its URL and key, and pass it at build time:

```bash
flutter run --dart-define-from-file=config/dev.json
```

The file needs `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`.

### Checks

CI runs these on every pull request. Run them before you push:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

## Project layout

```
lib/
  app.dart            app shell and router (go_router)
  core/               theme, shared widgets, money formatting
  features/<name>/    one folder per feature: screen, store, logic
  l10n/               app_fr.arb (template), app_ar.arb, app_en.arb
supabase/             schema migrations, row level security, pgTAP tests, Edge Functions
assets/               fonts (Archivo, Tajawal) and brand files
tool/brand_icons.py   regenerates the launcher icons from the logo
docs/                 iOS builds, SMS capture, privacy policy, security checklist
```

**Stack:** Flutter, [Riverpod](https://riverpod.dev) for state,
[go_router](https://pub.dev/packages/go_router) for routing, `sqflite` on the phone,
[Supabase](https://supabase.com) (Postgres, row level security, Deno Edge Functions) on the server.
Android and iOS, org id `tn.masrouf`.

## Conventions

- **Design system** (`lib/core/theme`): every screen is a deep plum header with a white sheet
  over it. Magenta marks the active element, and colour on money always means something:
  green for income, amber near a limit, red when over. Tokens are in `app_colors.dart`,
  `app_spacing.dart` and `app_typography.dart`.
- **Components**: use the themed Material widgets, and `widgets/amount_text.dart` for money.
  Income and expense colours come from `MoneyColors.of(context)`.
- **Money**: `formatAmount()` in `core/money.dart`. Amounts are stored as integer millimes,
  TND by default, with Western digits in every language.
- **Languages**: add each new string to all three `.arb` files, then run `flutter pub get`
  to regenerate `AppLocalizations`. Use `EdgeInsetsDirectional` so Arabic mirrors.
- **Fonts**: Archivo for Latin text and for big amounts in every language, Tajawal for Arabic.
- **Logo**: the master is `assets/brand/masrouf-mark.svg`. After changing it, run
  `python tool/brand_icons.py` (needs Pillow).

## Docs

- [Backend (Supabase)](supabase/README.md)
- [iOS builds](docs/ios-builds.md)
- [SMS capture](docs/sms-capture.md)
- [Privacy policy](docs/privacy-policy.md)
- [Security checklist](docs/security-checklist.md)

## License

All rights reserved, see [LICENSE](LICENSE). The code is public to read, not to reuse.
Archivo and Tajawal are under the SIL Open Font License, see the license files in `assets/fonts/`.
