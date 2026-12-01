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

## Later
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
- Flutter 3.50 is used. `material.dart` deprecation notices are silenced in `analysis_options.yaml`.
