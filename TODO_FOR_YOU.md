# TODO for you (things only you can provide or decide)

## 0. Where we are
Full audit: `docs/PRODUCTION_AUDIT.md`. Step-by-step to Google Play: `docs/ANDROID_RELEASE.md`.

**Built and tested:** customer app (home, restaurants, nearby, detail with opening hours, scan, receipts, stamps, coupons, badges, monthly report with PDF and year picker, favourites, profile with photo, settings, FAQ/support, subscription page), restaurant app (overview with audience card, transactions, menu, discount, QR, reviews, monthly report PDF, settings, help, plan), onboarding with optional gender and age, sign-in (email, Google, phone), paywall, EN/JA text, "See in English" for menu and reviews (Gemini), push notifications, account deletion that removes all data.
**Not done, needs you:** store products and receipt checking (nobody can subscribe until then), final legal texts, logo, support email, Apple sign-in and iOS, admin web portal.
**Needs a test on a real phone:** push notifications, phone-SMS new-phone check, the English translation button (deploy first), avatar photo on the home page.

### New since the last list
- [ ] **Password rule on the server (do this):** the app already requires 8+ characters, a capital letter and a symbol, but an app check can be bypassed. In the Firebase console go to Authentication > Settings > Password policy, set minimum length 8, require uppercase and require a non-alphanumeric character, and choose **Enforce**. Then the rule holds no matter what client is used.
- [ ] Deploy again (server and rules changed): `firebase deploy --only functions,firestore:rules,storage --project tabetai-61cd5`
- [ ] Privacy Policy and Terms must now mention: optional gender and age range (shown to restaurants only as anonymous totals), and that deleting an account deletes the person's visits, ratings, stamps and coupons (a restaurant account also deletes the restaurant).
- [ ] Have a Japanese speaker read the Japanese texts once (wording pass is done, not native-reviewed).
- [ ] Optional: create Firestore `serverConfig/prompts` (see the Gemini section below) only when you want to change a prompt.
- [ ] PDF reports download the Noto Sans JP font on first export (needs internet). Bundle it if you want offline export.
- [ ] Re-enable App Check before launch if you change your mind (it is off by your decision).

## 1. Do first (nothing else works without these)
- [ ] **Package ID**: confirm `com.tabetaiapp.app` (temporary, same for Android and iOS). Change it BEFORE step 2 if you want another. Buy tabetaiapp.com if you keep it.
- [ ] **Firebase project** (Blaze plan, needed for Cloud Functions). Firestore in region `asia-northeast1` (Native mode). Enable: Authentication (Phone), Firestore, Storage, Functions, Cloud Messaging, App Check, Remote Config, Crashlytics, Analytics.
- [ ] **Authentication > Sign-in method: enable Phone, Email/Password and Google** (Apple later, with iOS). Anonymous is no longer used. The phone is attached after payment.
- [ ] Add the Android app (ID above). Then add its **SHA-1 and SHA-256 fingerprints** (Project settings > your Android app > Add fingerprint). Get them in the Android Studio terminal: `cd android` then `.\gradlew signingReport` (use the `debug` values). Phone sign-in and Google sign-in need them. Run `dart pub global activate flutterfire_cli`, then `flutterfire configure` in the project folder. It replaces `lib/firebase_options.dart` and adds `google-services.json`.
- [ ] **Gemini API key**.
- [ ] Install the Firebase CLI, then: `firebase login`, `firebase use <project-id>`, `firebase functions:secrets:set QR_SECRET` (any long random text), `firebase functions:secrets:set GEMINI_API_KEY`.
- [ ] Deploy: `firebase deploy --only functions,firestore:rules,firestore:indexes,storage`.
- [x] App Check is switched off (your decision). Functions use `enforceAppCheck: false` and the app does not start App Check. Sign-in is still required for every function.
- [ ] Run on a real Android phone from Android Studio. **Send me any build error.**

- [ ] Console savings (5 minutes): budget alert, SMS region policy = Japan only, see `docs/COST_AND_SETTINGS.md`.
- [x] Storage bucket location: **US-WEST1 (no-cost location)**, your choice. Because bill photos of customers in Japan are stored in the US, the Privacy Policy must say so (transfer of personal data abroad, APPI) and a Japanese lawyer should review it. Cannot be changed later.

- [ ] Google sign-in works once the fingerprints above are added. **Apple sign-in** needs an Apple Developer account: create a Services ID and a key, then fill them in Firebase > Authentication > Sign-in method > Apple (do this later with the iOS work).

## 2. Needed before launch
- [ ] Logo (app icon + splash) and your images.
- [ ] Final subscription prices and store accounts (Google Play, Apple). Create the two subscription products and tell me their IDs (now placeholders `tabetai_monthly`, `tabetai_yearly`).
- [ ] Store credentials so I can finish receipt checking: Apple (App Store Server API key + issuer + key ID) and Google (service account with Play access). Until then `verifyPurchase` refuses everything (`NOT_CONFIGURED`), so nobody can subscribe.
- [ ] Terms, Privacy and FAQ final text (JA + EN); the Privacy Policy must mention that bill photos are stored on Google servers in the US; legal entity name and address (特定商取引法 page). Pages show short draft text now (dated November 1, 2026): replace it with the final text.
- [ ] Support email.
- [ ] iOS App Store URL for the update screen (`K.iosStoreUrl` in `lib/core/constants.dart`).
- [ ] Firebase Remote Config: add string `minVersion` (e.g. `1.0.0`). Raise it to force an update.
- [ ] Premium price for restaurants and how it is billed (store or web). Plan screen shows "coming soon".
- [ ] Google Maps key, only if you want the Nearby map (not built; list only).

## 3. Admin work (you, in the Firebase console)
- [ ] Make yourself admin: `GOOGLE_CLOUD_PROJECT=<project-id> node tools/set-admin.mjs <your-uid>` (sign out and in after).
- [ ] Admin screen: sign in with your admin account, open Settings > Applications. It lists pending applications with role, business name, corporate number and licence photo, with Approve and Reject. Other admin actions (`adminHideRating`, `adminResolveReport`, `adminReviewHeldVisit`, `adminSetRestaurantSuspended`) are still functions only. Deploy functions for the new `adminListPendingRestaurants`.
- [ ] New restaurants stay hidden until approved. The business license photo is at Storage `restaurant-private/<restaurantId>/license.jpg` (readable only in the console).
- [ ] **Admin portal (later).** These admin features have a function but no screen. Build them in the portal:
  - Suspend or restore a restaurant (`adminSetRestaurantSuspended`)
  - Hide a rating (`adminHideRating`)
  - Customer reports: list and reply (`adminResolveReport`; needs a list function)
  - Held visits: approve or void (`adminReviewHeldVisit`; needs a list function)
  - Past applications: approved and rejected list
  - Search a customer; extend or cancel a subscription; app-wide numbers
  - Receive and approve restaurant applications (the in-app Settings > Applications screen can be removed then)
- [ ] Create `config/app` in Firestore (optional; defaults apply without it). See `docs/COST_AND_SETTINGS.md` for every setting, including `geminiModel`.

## 3b. Legal text and plans
- [ ] The Partner agreement (`partnerBody` in `lib/l10n/app_en.arb` and `app_ja.arb`) is a plain draft. Have a lawyer replace it before launch.
- [ ] Restaurant Premium is bought in Google Play and the App Store. In both stores create two subscriptions with these exact IDs: `tabetai_restaurant_monthly` and `tabetai_restaurant_yearly` (separate from the customer ones). Set your prices there. The in-app page shows the store price.
- [ ] Store receipt checking (same credentials as the customer plan, section 2) also activates restaurant Premium. Until it is set up, a purchase is refused and the restaurant stays on Free.
- [ ] Deploy: `firebase deploy --only functions,firestore:rules --project tabetai-61cd5` (needed again: ratings now store tags and the customer's first name)

## 4. Decisions I need from you
- [x] Coupon on a cancelled visit: the customer does not get it back (your answer: no).
- [x] The 6-dish free limit stays checked in the app only (your answer: fine if safe). It can be bypassed only by someone who modifies the app, and the cost is a few extra dishes, so it is low risk.
- [x] Held visits: you answered "impossible". I understood it as: these cases should not happen in normal use, so no extra screen now. Tell me if you meant something else.
- [x] Categories stay as they are (your answer). One shared list of 17 (Ramen, Sushi, Yakiniku, Tempura, Izakaya, Soba & Udon, Tonkatsu, Okonomiyaki, Curry, Seafood, Italian, Chinese, Korean, Cafe, Dessert, Bar, Other) used everywhere. Tell me if you want to add or remove any.

## 5. Mac / iOS (after Android works)
See `docs/MAC_CHECKLIST.md`.

## Assumptions I made (tell me if you disagree)
- **Account sharing protection:** an account with a verified phone number can only scan on a "trusted" phone. A new phone (new install = new phone) must confirm itself with an SMS code sent to the account's own number, even if the email password or Google/Apple login is right. Only the newest trusted phone stays trusted (change with `limits.maxTrustedDevices`, 1 to 5, in `config/app`), so passing the login around needs a new code every time. SMS sign-in on a new phone counts as the proof (no second code). Someone who lost their number must contact support: you can fix it by deleting `trustedDeviceIds` or changing `phone` on their `users/<uid>` document in the console.
- **To check on a real phone:** the server accepts the proof only if the sign-in token says `sign_in_provider = phone` after the SMS re-sign-in. I believe Firebase issues it that way but could not test against real Firebase. If the "Confirm this phone" step keeps failing with a wrong-sign-in message after a correct code, tell me.
- **Sign-up and phone (flow):** intro once, then sign-up: Google, Apple, or the form (name, email, password, terms) with NO phone. After payment the app forces a "Verify your phone" step that attaches the phone to the same account. If the number already has an account, the user is signed into that one and the subscription moves over (only from an account that never verified a phone). Scanning and registering a restaurant need a verified phone (`PHONE_REQUIRED`).
- **Scanning is for paying users only.** An unpaid user who taps Scan sees the paywall (again, even after "Not now"). The server enforces it. So an SMS is only ever sent to people who paid. To allow the free views to scan again, set `scanNeedsSubscription: false` in `config/app`.
- Login page offers Google, Apple, email + password and phone. Sign-up offers Google, Apple and the form. Whoever signs in with Google/Apple/email still verifies a phone after paying.
- Accounts without a verified phone are deleted with one confirmation (no SMS to repeat).
- Emails are not verified by a link yet (anyone can sign up with an email they don't own). Tell me if you want email verification.
- Unpaid users may scan until their free views run out (more than 5 views and no subscription = `SUBSCRIPTION_REQUIRED`).
- Photo capture time (EXIF) is read as Japan time. Bill photos are deleted from Storage after a retake result so the customer can upload again.
- `deleteAccount` needs a sign-in from the last 5 minutes (the app asks for a fresh SMS code first).
- `scheduleDiscountChange` also takes `minPurchase`; the next change is allowed 2 months after the start date; refusal code `CHANGE_TOO_SOON` with `nextAllowed`.
- **The restaurant QR is permanent and printable** (your decision, replacing the blueprint's rotating QR). The owner prints a bilingual A4 poster from the app (Overview > QR code & poster). A photographed QR is useless away from the restaurant because the server checks the phone's location (within the restaurant's radius, fixed at 50 m for every restaurant, GPS accuracy 30 m or better), plus a fresh bill photo and the daily limits. If a code leaks, the owner can replace it and the old printout stops working (shown as "out of date").
- The poster still has no app-download QR (needs your store links).
- Opening hours format: `{"0":[{"open":"11:00","close":"22:00"}], ...}` (0 = Sunday); empty = always open. The editor keeps one range per day.
- Restaurant location is pinned with "use my current location" (be at the restaurant); the admin checks it. No map picker.
- One restaurant per owner account for now.
- Skipped: IP rate limit (needs the IP), audit-log cleanup after 3 years, restaurant photos by managers (owner only).

## Notes
- The Android build was NOT run (no Android SDK where this was written). Flutter 3.50 deprecation notices are silenced in `analysis_options.yaml`.

- **Map on the application's Pin step.** The mockup shows a map with a pin. A real map needs a map key (for example Google Maps for Android), which only you can create. Until then the step shows the coordinates after "Use my location". Tell me when you have the key and I will add the map.
- **Deploy note.** The staff invitation and pause functions were removed. Deploy with `--force` so Firebase deletes `inviteStaff`, `removeStaff` and `setRestaurantPaused`.
- **Demo data.** In debug builds every page shows demo restaurants, photos, receipts, stamps, coupons and reviews (`lib/core/demo.dart`). Release builds never show it. To test with your real data run `flutter run --dart-define=DEMO=false`. Profile > "Demo: restaurant app" opens the restaurant app filled with demo data.

## Gemini prompts (change without a new app version)
The two texts Gemini receives live in Firestore, document `serverConfig/prompts` (only the server can read it):
- `billExtract`: reads the bill photo. It must still answer JSON with `total`, `date`, `restaurantName`.
- `translate`: translates menu items and reviews to English. It must still answer JSON with the same keys it was given.
Create the document in the Firebase console (Firestore > Start collection `serverConfig`, document id `prompts`, string fields above).
A missing, empty or invalid field falls back to the built-in text. Changes apply within about a minute.
The model name is `geminiModel` in `config/app` (same as before). Cached translations are in `translations/` and refresh by themselves when a menu or review changes.
