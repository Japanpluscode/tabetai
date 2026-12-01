# Tabetai Flutter project (starter, NOT yet compiled)

This code was written without a Flutter SDK, so it has never been compiled or run.
Expect to fix some analyzer messages on first build. The full rules are in the blueprint document;
this project implements the customer app and a basic restaurant dashboard against the backend described there.

## First run in Android Studio
1. Install Flutter 3.24 or newer plus the Flutter and Dart plugins.
2. Open this folder. If `android/` and `ios/` are missing or incomplete, run once in a terminal:
   `flutter create --project-name tabetai --org com.yourcompany .`
   (it keeps the existing `lib/`, `pubspec.yaml` and `test/`).
3. `flutter pub get`
4. `flutter gen-l10n` (creates `lib/l10n/app_localizations.dart` from the ARB files).
5. `dart pub global activate flutterfire_cli` then `flutterfire configure` (replaces `lib/firebase_options.dart`).
6. Apply `platform_setup/AndroidManifest_additions.xml` and `platform_setup/Info_plist_additions.xml`.
7. Deploy `firestore.rules` and `storage.rules` with the Firebase CLI.
8. `flutter analyze`, fix messages, then `flutter run`.

## What is included
- Theme, English and Japanese ARB files (phone language Japanese -> ja, anything else -> en)
- Router with sign-in guard, onboarding, phone SMS sign-in and registration
- Home, Restaurants (search, filters), Nearby, Restaurant detail (counts one paywall view)
- Scan flow: pre-checks, QR, live bill camera, amount check, "Show to the cashier" screen with hold-to-close
- Minimum purchase (500 or 1000 yen) shown on cards and restaurant page; "bill is below the minimum" screen after the server reads the bill
- Stamps, Receipts (+ rating), Coupons, Badges, Notifications, Profile, Settings, Support, Report
- Paywall overlay (5 views, every open afterwards, "Not now" for the session)
- Restaurant dashboard (overview, menu, discount, transactions, reviews) - basic
- Firestore and Storage security rules

## Not included (must be built or finished)
- Cloud Functions (checkScanEligibility, startVisit, submitBill, verifyPurchase, ...). Their contracts are in blueprint section 10.
  The app calls them and shows their error codes; the rules are NOT enforced by the app.
- Account deletion SMS re-verification step (stub in settings_page.dart).
- Restaurant side forms: add/edit dish, schedule discount change, edit/cancel transaction dialogs, rotating QR display (needs `qr_flutter`).
- Map view on Nearby (list only; add `google_maps_flutter` and a Maps key if wanted).
- Avatar picker, edit profile form, FAQ content, Terms and Privacy pages, local notification display for foreground pushes.
- Real store product ids and prices (placeholders `tabetai_monthly`, `tabetai_yearly`).
