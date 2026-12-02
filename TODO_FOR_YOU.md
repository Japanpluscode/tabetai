# TODO for you (things only you can provide)

Status: [ ] open  [x] done

## Needed soon
- [ ] Confirm package ID `com.tabetaiapp.app` (currently temporary, same for Android and iOS). Change it BEFORE creating the Firebase project if you want another.
- [ ] Buy tabetaiapp.com (only if you keep that ID).
- [ ] Create Firebase project (Blaze plan needed for Cloud Functions), region asia-northeast1.
      Enable: Auth (Phone), Firestore, Storage, Functions, Messaging, App Check, Remote Config, Crashlytics, Analytics.
- [ ] Add Android app (ID above) -> give me `google-services.json` (or place in `android/app/`).
- [ ] Add iOS app (ID above) -> `GoogleService-Info.plist` (place in `ios/Runner/` on the Mac).
- [ ] Run `dart pub global activate flutterfire_cli` then `flutterfire configure` (replaces `lib/firebase_options.dart`).
- [ ] Gemini API key (store as a Firebase secret, never in the app).

## Cloud Functions (after the Firebase project exists)
- [ ] `firebase login`, then `firebase use <your-project-id>`.
- [ ] Set secrets: `firebase functions:secrets:set QR_SECRET` (any long random text) and `firebase functions:secrets:set GEMINI_API_KEY`.
- [ ] Confirm the Gemini model name (default `gemini-2.5-flash`; change with the `GEMINI_MODEL` param).
- [ ] `firebase deploy --only functions,firestore:rules,firestore:indexes,storage`.
- [ ] Create `config/app` in Firestore: `{ freeViewLimit: 5 }` (optional, 5 is the default).
- [ ] Create a test restaurant document by hand (or wait for owner onboarding): fields in blueprint section 9; `hours` format: `{"0":[{"open":"11:00","close":"22:00"}], ...}` keyed by weekday (0 = Sunday); empty `hours` = always open.

## Later
- [ ] iOS App Store URL for the update screen (`K.iosStoreUrl` in `lib/core/constants.dart`).
- [ ] In Firebase Remote Config add the string `minVersion` (e.g. `1.0.0`). Raise it to force an update.
- [ ] Logo (app icon + splash), images for pages.
- [ ] Final subscription prices; store accounts (Google Play, Apple) and product IDs.
- [ ] Restaurant Premium price and billing method.
- [ ] Terms, Privacy, FAQ text (JA + EN); legal entity name and address (特定商取引法 page).
- [ ] Support email.
- [ ] Google Maps key (only if you want the Nearby map).
- [ ] Decide: geofence default (100 m), Gemini monthly cost cap.

## Mac / iOS (after Android works)
- [ ] `flutter pub get` then `cd ios && pod install`.
- [ ] Xcode: add `en.lproj` and `ja.lproj` `InfoPlist.strings` to the Runner target.
- [ ] Xcode capabilities: Push Notifications, In-App Purchase, App Attest.
- [ ] Set your Apple Team for signing.

## Notes
- Server rules I assumed (scan): unpaid users may scan until their free views run out (more than 5 views and no subscription = SUBSCRIPTION_REQUIRED). EXIF capture time is read as Japan time. Bill photos are deleted from Storage after a retake result so the customer can upload again (storage rules allow create only). Over-¥200,000 and impossible-travel visits are `held`: no stamp, no coupon use, until an admin tool exists (not built).
- Not built yet in functions (next part): editVisitAmount, cancelVisit, scheduleDiscountChange, submitRating, submitReport, verifyPurchase + store webhook, deleteAccount, exportMyData, scheduled jobs, bill photo retention. IP rate limit (F15) needs the IP and is skipped.
- Android build was NOT run here (no Android SDK in this environment): first `flutter run` on your machine may need small Gradle fixes. Tell me the error and I will fix it.
- Server rules I assumed (tell me if you disagree): `deleteAccount` requires a recent sign-in (the app re-checks the SMS code first); `scheduleDiscountChange` also takes `minPurchase` and returns `effectiveOn` as `YYYY-MM-DD`, and refuses with code `CHANGE_TOO_SOON` + `nextAllowed`; `rotateQrSlot` is a callable function (not a GET).
- Gap in the blueprint: the 6-dish free limit can't be enforced by Firestore rules (dish writes are direct). Decide: keep as is, or move dish writes behind a Cloud Function.
- Blueprint lists owner reply/report on reviews but defines no function for it, so it is not built yet.
- Flutter 3.50 is used. `material.dart` deprecation notices are silenced in `analysis_options.yaml`.
