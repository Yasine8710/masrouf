# Masrouf
Masrouf: voice-first budgeting app. Log income and spending by voice (Darija/Arabic/French) or by hand, get analysis and AI help.

## Stack
- Flutter (Android + iOS), org id `tn.masrouf`
- State: [Riverpod](https://riverpod.dev) (`flutter_riverpod`)
- Routing: [go_router](https://pub.dev/packages/go_router), routes in `lib/app.dart`

## Layout
- `lib/app.dart`: app shell and router
- `lib/core/`: shared code (theme, widgets, utils)
- `lib/features/<feature>/`: one folder per feature (auth, transactions, budgets, dashboard, voice, chat)

## Design system (`lib/core`)
- Black and white: ink on white, colour only for meaning (income green, over budget red, near limit amber). Light + dark follow the phone.
- Tokens: `theme/app_colors.dart`, `theme/app_spacing.dart`, `theme/app_typography.dart`; theme in `theme/app_theme.dart`.
- Components: use the themed Material widgets (`FilledButton` for the main action, `OutlinedButton`, `TextField`, `Card`, `SegmentedButton`) and `widgets/amount_text.dart` for money. Income/expense colours: `MoneyColors.of(context)`.
- Font: the phone's font for Latin, Tajawal for Arabic.
- Languages: `lib/l10n/app_{fr,ar,en}.arb` (French is the template). Add a key to all three, then `flutter pub get` regenerates `AppLocalizations`. The app follows the phone's language, French if unsupported. Use `EdgeInsetsDirectional` so Arabic mirrors.
- Money: `formatAmount()` in `core/money.dart`, TND by default, up to 3 decimals (millimes), Western digits in every language.

## Run
```
flutter pub get
flutter run
flutter analyze
flutter test
```

## Backend
The Supabase backend (schema, row level security, Edge Functions) lives in [`supabase/`](supabase/README.md). See that README to run it locally.

## License
All rights reserved, see [LICENSE](LICENSE). The code is public to read, not to reuse.
