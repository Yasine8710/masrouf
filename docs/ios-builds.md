# iOS builds without a Mac

`.github/workflows/ios.yml` builds the iOS app on a GitHub macOS runner:

- on every push to `main`
- on pull requests that change `ios/`, `pubspec.*` or the workflow
- by hand: Actions → iOS build → Run workflow

The build is unsigned (`--no-codesign`). It proves the app compiles for iOS; it can't be installed on a phone.

## Free test install (Codemagic + Sideloadly)

No paid account, no GitHub Actions. Codemagic (cloud Mac) builds an unsigned `.ipa` from `codemagic.yaml`; Sideloadly on Windows signs it with a free Apple ID and installs it over USB. The app expires after 7 days: run Sideloadly again to renew. The build has no Supabase keys, so it skips login and keeps data on the phone.

One time:

1. **Codemagic**: sign in with GitHub, add `Yasine8710/masrouf`, choose "codemagic.yaml".
2. **PC**: install iTunes and iCloud from apple.com (not the Microsoft Store), then Sideloadly.
3. **iPhone**: after the first install, turn on Settings > Privacy & Security > Developer Mode, then trust your Apple ID under General > VPN & Device Management.

Each build:

1. Codemagic > Start new build > workflow `iphone-test`, branch `main`. Download `masrouf.ipa`.
2. Plug in the iPhone, open Sideloadly, drop the `.ipa`, enter your Apple ID, Start.

If Sideloadly can't reach Apple (some Tunisian ISPs block `gsa.apple.com`), turn on Cloudflare WARP on the PC.

## Installing on a real iPhone (TestFlight)

Needs a paid Apple Developer account ($99/year). Once it exists:

1. In App Store Connect, create the app with bundle id `tn.masrouf.masrouf`.
2. Create an App Store Connect API key with Admin access (Users and Access → Integrations); automatic signing needs it to create the certificate and profile. Note the issuer id, key id and the `.p8` file.
3. Add them as repo secrets: `ASC_ISSUER_ID`, `ASC_KEY_ID`, `ASC_PRIVATE_KEY` (the whole `.p8` file text), plus `APPLE_TEAM_ID`. Until all four exist, the `testflight` job is skipped, not failed.
4. Run the `testflight` job: Actions → iOS build → Run workflow on `main`.
5. Add testers in TestFlight. They install through the TestFlight app.

## Cost

The repo is private, so macOS minutes count 10x against the free 2,000 minutes a month. One build takes about 10 to 15 minutes, which is roughly 150 billed minutes, so the free tier covers about a dozen builds a month. That's why pull requests only build when iOS files change.
