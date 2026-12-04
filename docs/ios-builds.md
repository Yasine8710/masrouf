# iOS builds without a Mac

`.github/workflows/ios.yml` builds the iOS app on a GitHub macOS runner:

- on every push to `main`
- on pull requests that change `ios/`, `pubspec.*` or the workflow
- by hand: Actions → iOS build → Run workflow

The build is unsigned (`--no-codesign`). It proves the app compiles for iOS; it can't be installed on a phone.

## Installing on a real iPhone (TestFlight)

Needs a paid Apple Developer account ($99/year). Once it exists:

1. In App Store Connect, create the app with bundle id `tn.masrouf.masrouf`.
2. Create an App Store Connect API key with Admin access (Users and Access → Integrations); automatic signing needs it to create the certificate and profile. Note the issuer id, key id and the `.p8` file.
3. Add them as repo secrets: `ASC_ISSUER_ID`, `ASC_KEY_ID`, `ASC_PRIVATE_KEY` (the whole `.p8` file text), plus `APPLE_TEAM_ID`. Until all four exist, the `testflight` job is skipped, not failed.
4. Run the `testflight` job: Actions → iOS build → Run workflow on `main`.
5. Add testers in TestFlight. They install through the TestFlight app.

## Cost

The repo is private, so macOS minutes count 10x against the free 2,000 minutes a month. One build takes about 10 to 15 minutes, which is roughly 150 billed minutes, so the free tier covers about a dozen builds a month. That's why pull requests only build when iOS files change.
