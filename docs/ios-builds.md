# iOS builds without a Mac

`.github/workflows/ios.yml` builds the iOS app on a GitHub macOS runner:

- on every push to `main`
- on pull requests that change `ios/`, `pubspec.*` or the workflow
- by hand: Actions → iOS build → Run workflow

The build is unsigned (`--no-codesign`). It proves the app compiles for iOS; it can't be installed on a phone.

## Installing on a real iPhone (TestFlight)

Needs a paid Apple Developer account ($99/year). Once it exists:

1. In App Store Connect, create the app with bundle id `tn.masrouf.masrouf`.
2. Create an App Store Connect API key (Users and Access → Integrations). Note the issuer id, key id and the `.p8` file.
3. Add them as repo secrets: `ASC_ISSUER_ID`, `ASC_KEY_ID`, `ASC_PRIVATE_KEY`.
4. Add a signed job to the workflow: `flutter build ipa` with automatic signing through the API key, then upload the `.ipa` to TestFlight with `xcrun altool --upload-app` (or fastlane `pilot`).
5. Add testers in TestFlight. They install through the TestFlight app.

## Cost

The repo is private, so macOS minutes count 10x against the free 2,000 minutes a month. One build takes about 10 to 15 minutes, which is roughly 150 billed minutes, so the free tier covers about a dozen builds a month. That's why pull requests only build when iOS files change.
