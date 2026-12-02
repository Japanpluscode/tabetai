# Tabetai

Flutter app (Android + iOS) with a Firebase backend. "Eat more, pay less."
Product rules: see the blueprint. Open items for you: `TODO_FOR_YOU.md`. Mac steps: `docs/MAC_CHECKLIST.md`. Costs and live settings: `docs/COST_AND_SETTINGS.md`.

## What is here
- `lib/` the app (customer screens, restaurant dashboard, EN/JA text in `lib/l10n`)
- `functions/` Cloud Functions in TypeScript (all server rules, Gemini bill reading, scheduled jobs)
- `firestore.rules`, `storage.rules`, `firestore.indexes.json`, `firebase.json`
- `tools/rules-tests/` tests for the security rules
- `test/` app tests, `functions/test/` server tests
- `.github/workflows/flutter.yml` runs all tests on every push

## Status
- Android build has NOT been run (no Android SDK where this was written). iOS not run either.
- App: `flutter analyze` clean, 151 tests. Rules: 24 tests. Functions: 176 tests (Firebase emulator).
- Nothing has talked to a real Firebase project yet.

## Run the tests
```bash
flutter pub get && flutter gen-l10n
flutter analyze && flutter test
(cd functions && npm install && npm test)          # needs Java 21
(cd tools/rules-tests && npm install && npm test)  # needs Java 21
```

## First run on Android (Android Studio)
1. Install Flutter 3.50+, Android Studio with the Flutter and Dart plugins.
2. Open this folder, run `flutter pub get` and `flutter gen-l10n`.
3. Create the Firebase project (see `TODO_FOR_YOU.md`), then `dart pub global activate flutterfire_cli` and `flutterfire configure` (replaces `lib/firebase_options.dart`, adds `google-services.json`).
4. Deploy: `firebase deploy --only functions,firestore:rules,firestore:indexes,storage`.
5. Run on a real phone (camera and GPS are needed): `flutter run`.

Package ID (temporary): `com.tabetaiapp.app`.
