# Deep Linking

## Domain

All deep links use `web.remem.me` (all paths). Flutter code in `app.dart` only processes URIs where `uri.authority == 'web.remem.me'`.

Legacy `app://remem.me/` scheme URLs are converted to `https://web.remem.me/` in `MainActivity.kt`.

## Android

Intent filter in `AndroidManifest.xml` (line 112): `https://web.remem.me` with `autoVerify="true"`.

### Flavor matrix

| Flavor | Package Name | In assetlinks.json | Deep links work |
|--------|-------------|-------------------|----------------|
| prod | `org.bible.remember_me` | Yes | Yes |
| beta | `me.remem.app` | Yes | Yes |
| alpha | `me.remem.app.test` | No | No (opens browser) |

### Signing

Two SHA-256 fingerprints in `assetlinks.json`:
- `EC:9E:40...` — Google Play signing key (used to re-sign apps distributed via Play)
- `B0:EB:BB...` — Upload key (used by Bitrise CI and local builds)

Both prod and beta share the same keys. The APK hosted at `web.remem.me/assets/download/` (built by `bitrise-cd.sh`) is signed with the upload key, so deep links work for sideloaded APKs too.

### Common issues

- **Automatic link verification can fail silently.** Users may need to manually enable: Settings > Apps > Remember Me > Open by default > "Open supported links".
- **In-app browsers** (Gmail, Facebook, etc.) bypass deep link handling. The user needs to open the link in their regular browser or long-press to "Open in app".

## iOS

- Associated domains (in both `Runner.entitlements` and `RunnerRelease.entitlements`):
  - `applinks:remem.me`
  - `applinks:web.remem.me`
  - `webcredentials:remem.me`
  - `webcredentials:web.remem.me`
- AASA app ID: `GF98B4K284.me.remem.app` (single bundle ID, no flavor variants)
- Universal links work for App Store and TestFlight installs.

## Key files

```
web/.well-known/assetlinks.json              # Android verification
web/.well-known/apple-app-site-association   # iOS verification
android/app/src/main/AndroidManifest.xml     # Intent filter (line 112)
android/app/build.gradle                     # Flavor package names
android/.../MainActivity.kt                  # Native deep link handler + legacy conversion
ios/Runner/Runner.entitlements               # Debug associated domains
ios/Runner/RunnerRelease.entitlements        # Release associated domains
ios/Runner/AppDelegate.swift                 # Native deep link handler
lib/routers/deep_link_handler.dart           # Flutter platform channel bridge
lib/app.dart                                 # URI authority check (line 222)
```
