# Production audit (Android) - screens, paths, notifications, scans

Checked: code review of every screen and the server, 254 app tests, 24 rules tests, 225 server tests, layout on a 360x640 phone, and Android project files. Not possible here: building the APK (no Android SDK on this machine) and testing on a phone.

## Verdict
The app logic is complete and tested. It is **not yet publishable**. The blockers are listed first in section 1; everything else is polish or store paperwork.

## 1. Blockers (must be done before Google Play)
1. Release signing: the release build is signed with the debug key. Needs an upload keystore (docs/ANDROID_RELEASE.md).
2. App icon: done (white "t" on the pink gradient), also notification icon and splash.
3. Subscriptions: the Google Play receipt check, renewal/cancel handling and nightly re-check are now built and tested, but need your Play products, the Play API access for the server and the notification topic (docs/ANDROID_RELEASE.md section 3). Until then nobody can subscribe.
4. Legal and store pages: Terms, Privacy Policy, Partner agreement are drafts. Play needs a public Privacy Policy URL and a public account-deletion page.
5. Firebase files only on your PC: `google-services.json`, `firebase_options.dart`, `firebase.json`, `.firebaserc`, Gradle plugin lines. A clean checkout cannot build until they are committed.
6. After the first upload, add Play App Signing SHA-1 and SHA-256 to Firebase, or Google and phone sign-in fail for Play users.
7. Deploy functions, rules and indexes, and set `QR_SECRET`, `GEMINI_API_KEY` (done: QR_SECRET).

## 2. Fixed during this audit
- Subscription handling: a paid plan never expired (no renewal/cancel/expiry handling at all). Now: Google Play check, Play notifications, nightly re-check.
- Purchases were acknowledged even if the server check failed, so a user could pay and get nothing. Now a purchase is completed only after the server accepts it, it is retried at the next start, and the paywall shows a message when confirmation fails or the purchase cannot start.
- Rules: a restaurant without an `hours` field could not save its profile.
- Android manifest: added coarse location (required together with fine location on Android 12+), predictive back, app name, and the default push channel, icon and colour so pushes received while the app is closed look right.
- Nearby screen overflowed on a small phone with a long city or category name.
- Paywall opened only once per session after "Not now"; unpaid Scan showed an error page instead of the paywall.
- Screens that had no tests (coupon detail, favourites, nearby, support, welcome, subscription) now have, in English and Japanese; 18 main screens are checked on a 360x640 phone.

## 3. Known issues (not blockers)
- Large system font: fixed. All 18 main screens now fit a 360x640 phone at 130% and 150% text (tested in English). 
- Japanese text widths were not measured (no Japanese font in the test environment). Check on a Japanese phone.
- The old `kHomeDemo` switch was removed from the home page.
- `flutter_map`, `latlong2` and `firebase_app_check` are in pubspec but unused; remove them to shrink the app (touches `pubspec.lock`, which you changed locally).
- Errors are swallowed silently in a few non-critical places (saving language, cancelling a started visit, draft saving). Not user-facing risks.
- The 6-dish free limit is checked in the app only (accepted).
- App Check is off (accepted). Anyone signed in can call the functions; limits are enforced on the server.
- Emails are not verified by a link.
- Free-text reviews and menu text are shown as written (no profanity filter); owners can report reviews.
- Apple sign-in and iOS are not built.
- Nearby is a drawn map, not a real map.

## 4. Screen-by-screen status
Customer: Welcome, onboarding, sign-up (password rules, email/Google), sign-in, setup (tastes, location, alerts, about you, how it works), phone verification after payment, new-phone check, Home, Restaurants (filters, categories), Nearby (map tap shows card), Restaurant detail (both discounts, opening hours, menu item sheet, English translation), Scan (QR, location, bill photo, no-bill path, below-minimum, cashier screen), Receipts and receipt detail (rate, report), Stamps, Coupons and coupon detail, Badges, Monthly report (PDF), Favourites, Profile and edit (photo), Settings (language, password only for email accounts, delete account), Support, FAQ, Terms, Privacy, Notifications, Paywall, Subscription page: all open and are tested.
Restaurant: Register (7 steps), status, Overview (days with visits, All time, audience), Transactions (to check), Menu (optional price), Discount, QR (save/print), Reviews, Monthly report (PDF and year picker), Settings, Help, Contact, Legal, Plan: all open and are tested.
Server: scan, bill reading, discount rules, stamps, coupons, ratings, notifications, jobs, account deletion, translation, Play billing: 225 tests.

## 5. Notifications
17 message types go out through FCM in English or Japanese, to the user's devices, with channels (visits, coupons, reminders, account), the user's alert switches and quiet hours for reminders. Tapping opens the right screen. Needs a real-phone test, which cannot be done here.

## 6. Scans
QR, 50 m location check, GPS accuracy, mock-location block, one discount per restaurant per day, minimum purchase, bill read by Gemini with duplicate and mismatch checks, no-bill path capped at 10,000 yen, retakes, impossible-travel hold: covered by server tests. Needs a real-phone test of camera, GPS and the cashier screen.
