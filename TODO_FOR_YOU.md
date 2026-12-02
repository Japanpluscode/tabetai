# TODO for you (things only you can provide or decide)

## 1. Do first (nothing else works without these)
- [ ] **Package ID**: confirm `com.tabetaiapp.app` (temporary, same for Android and iOS). Change it BEFORE step 2 if you want another. Buy tabetaiapp.com if you keep it.
- [ ] **Firebase project** (Blaze plan, needed for Cloud Functions). Firestore in region `asia-northeast1` (Native mode). Enable: Authentication (Phone), Firestore, Storage, Functions, Cloud Messaging, App Check, Remote Config, Crashlytics, Analytics.
- [ ] **Authentication > Sign-in method: enable BOTH "Phone" and "Anonymous".** Sign-up now uses a hidden anonymous account; the phone is attached after payment.
- [ ] Add the Android app (ID above). Then add its **SHA-1 and SHA-256 fingerprints** (Project settings > your Android app > Add fingerprint). Get them in the Android Studio terminal: `cd android` then `.\gradlew signingReport` (use the `debug` values). Phone sign-in and Google sign-in need them. Run `dart pub global activate flutterfire_cli`, then `flutterfire configure` in the project folder. It replaces `lib/firebase_options.dart` and adds `google-services.json`.
- [ ] **Gemini API key**.
- [ ] Install the Firebase CLI, then: `firebase login`, `firebase use <project-id>`, `firebase functions:secrets:set QR_SECRET` (any long random text), `firebase functions:secrets:set GEMINI_API_KEY`.
- [ ] Deploy: `firebase deploy --only functions,firestore:rules,firestore:indexes,storage`.
- [ ] App Check: for debug runs on Android, register the debug token shown in the log (Firebase console > App Check).
- [ ] Run on a real Android phone from Android Studio. **Send me any build error.**

- [ ] Console savings (5 minutes): budget alert, SMS region policy = Japan only, see `docs/COST_AND_SETTINGS.md`.
- [ ] Storage bucket location: Tokyo `asia-northeast1` (as you chose).

- [ ] Google sign-in works once the fingerprints above are added. **Apple sign-in** needs an Apple Developer account: create a Services ID and a key, then fill them in Firebase > Authentication > Sign-in method > Apple (do this later with the iOS work).

## 2. Needed before launch
- [ ] Logo (app icon + splash) and your images.
- [ ] Final subscription prices and store accounts (Google Play, Apple). Create the two subscription products and tell me their IDs (now placeholders `tabetai_monthly`, `tabetai_yearly`).
- [ ] Store credentials so I can finish receipt checking: Apple (App Store Server API key + issuer + key ID) and Google (service account with Play access). Until then `verifyPurchase` refuses everything (`NOT_CONFIGURED`), so nobody can subscribe.
- [ ] Terms, Privacy and FAQ final text (JA + EN); legal entity name and address (特定商取引法 page). Pages show a placeholder now.
- [ ] Support email.
- [ ] iOS App Store URL for the update screen (`K.iosStoreUrl` in `lib/core/constants.dart`).
- [ ] Firebase Remote Config: add string `minVersion` (e.g. `1.0.0`). Raise it to force an update.
- [ ] Premium price for restaurants and how it is billed (store or web). Plan screen shows "coming soon".
- [ ] Google Maps key, only if you want the Nearby map (not built; list only).

## 3. Admin work (you, in the Firebase console)
- [ ] Make yourself admin: `GOOGLE_CLOUD_PROJECT=<project-id> node tools/set-admin.mjs <your-uid>` (sign out and in after).
- [ ] There is no admin screen. Admin actions exist as functions: `adminApproveRestaurant`, `adminRejectRestaurant`, `adminSetRestaurantSuspended`, `adminHideRating`, `adminResolveReport`, `adminReviewHeldVisit`. Tell me if you want an admin screen in the app or a small web page.
- [ ] New restaurants stay hidden until approved. The business license photo is at Storage `restaurant-private/<restaurantId>/license.jpg` (readable only in the console).
- [ ] Create `config/app` in Firestore (optional; defaults apply without it). See `docs/COST_AND_SETTINGS.md` for every setting, including `geminiModel`.

## 4. Decisions I need from you
- [ ] When a restaurant edits or cancels a visit where a **coupon** was used: should the customer get the coupon back? (now: no, it stays used)
- [ ] The 6-dish free limit is checked in the app only. Keep, or move dish writes behind a Cloud Function so it cannot be bypassed?
- [ ] Held visits (over ¥200,000, or impossible travel) wait for `adminReviewHeldVisit`. OK?
- [ ] Restaurant categories are a fixed list (Sushi, Ramen, Izakaya, Cafe, Yakiniku, Udon / Soba, Other). Want others?

## 5. Mac / iOS (after Android works)
See `docs/MAC_CHECKLIST.md`.

## Assumptions I made (tell me if you disagree)
- **Sign-up and phone (new flow):** intro once, then sign-up with name/email/avatar/terms and NO phone (hidden anonymous account). After payment the app forces a "Verify your phone" step that attaches the phone to the same account. If the number already has an account, the user is signed into that one and the subscription moves over (only from an account that never verified a phone). Scanning, and registering a restaurant, need a verified phone (`PHONE_REQUIRED`).
- **Scanning is for paying users only.** An unpaid user who taps Scan sees the paywall (again, even after "Not now"). The server enforces it. So an SMS is only ever sent to people who paid. To allow the free views to scan again, set `scanNeedsSubscription: false` in `config/app`.
- Login page offers Google, Apple, email + password and phone. Sign-up offers Google, Apple and the form. Whoever signs in with Google/Apple/email still verifies a phone after paying.
- Accounts that never verify a phone cannot sign out (it would lock them out) and are deleted with one confirmation.
- Anonymous accounts of people who never come back stay in Firebase Authentication (free); they can be cleaned up later.
- Unpaid users may scan until their free views run out (more than 5 views and no subscription = `SUBSCRIPTION_REQUIRED`).
- Photo capture time (EXIF) is read as Japan time. Bill photos are deleted from Storage after a retake result so the customer can upload again.
- `deleteAccount` needs a sign-in from the last 5 minutes (the app asks for a fresh SMS code first).
- `scheduleDiscountChange` also takes `minPurchase`; the next change is allowed 2 months after the start date; refusal code `CHANGE_TOO_SOON` with `nextAllowed`.
- `rotateQrSlot` is a callable function (not an HTTP GET).
- Opening hours format: `{"0":[{"open":"11:00","close":"22:00"}], ...}` (0 = Sunday); empty = always open. The editor keeps one range per day.
- Restaurant location is pinned with "use my current location" (be at the restaurant); the admin checks it. No map picker.
- One restaurant per owner account for now.
- Skipped: IP rate limit (needs the IP), audit-log cleanup after 3 years, restaurant photos by managers (owner only).

## Notes
- The Android build was NOT run (no Android SDK where this was written). Flutter 3.50 deprecation notices are silenced in `analysis_options.yaml`.
