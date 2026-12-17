# Syncognix Mobile

Flutter client for the Syncognix catalog and client portal. Android supports API 29 and above. The Android build uses Android Gradle Plugin 9 with built-in Kotlin and a Java 17 bytecode target. Use a current Flutter SDK with built-in Kotlin support (tested with Flutter 3.50.2), Android Studio and the Android SDK.

## Run locally

```sh
flutter doctor -v
flutter pub get
flutter run
```

The default API is `https://syncognix.com/api/mobile`. To use a test server, set `--dart-define=SITE_BASE_URL=https://your-test-host.example` on the run or build command. Use `--dart-define=API_BASE_URL=...` for a separate mobile API. SyncPulse uses the site host. Never put database credentials or signing keys in the app.

The catalog and rendered artwork are bundled for offline browsing. Each paid package in `assets/data/services_catalog.json` has an explicit `playProductId`. Keep these IDs stable when updating the catalog. Quote-only packages have no ID. Checkout requires an authenticated account and a matching product returned by Google Play.

Email and password sign in to the app. Email links open the web portal. Local session data migrates to secure storage on startup. Users can enable device authentication in Account to protect a restored or backgrounded session.

## Verify Android changes

```sh
flutter analyze
flutter test
flutter build apk --debug --split-per-abi --target-platform android-arm64,android-x64
```

Debug APKs land in `build/app/outputs/flutter-apk/`. Use arm64-v8a for a modern ARM phone or x86_64 for an Intel emulator. The debug and store builds have different signing certificates.

For device QA, check light and dark mode, system font scaling, reduced motion, rotation with the keyboard open, back navigation, filters and package selection. Use a test account to verify sign-in, device lock, document transfer, and support requests.

## Before a Play release

- Reconcile the catalog IDs with Play Console, especially tiers that previously shared a truncated ID. Exercise store availability, purchase, cancellation, pending state and restore with a Play license tester.
- The mobile orders endpoint records order metadata. Implement and verify server-side receipt validation before using these records to grant access.
- Use the existing upload-key configuration outside version control and choose a new store build number. Build with `flutter build appbundle --release`.
