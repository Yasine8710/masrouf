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

## Run
```
flutter pub get
flutter run
flutter analyze
flutter test
```
