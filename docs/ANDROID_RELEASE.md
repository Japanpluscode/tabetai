# Android release: from this code to Google Play

Do the steps in order. Items marked **(you)** need your accounts or files.

## 1. Signing (blocker: the release build is currently signed with the debug key)
1. **(you)** Create the upload key once and keep the file and passwords safe (lose them and you need Google's help):
   `keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. **(you)** Create `android/key.properties` (never commit it, never share it):
   ```
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=C:\\path\\to\\upload-keystore.jks
   ```
3. **(you)** In `android/app/build.gradle.kts` add (this file has your local Firebase edits, so merge by hand):
   ```kotlin
   import java.util.Properties
   val keyProps = Properties().apply { val f = rootProject.file("key.properties"); if (f.exists()) load(f.inputStream()) }
   android {
     signingConfigs { create("release") {
       keyAlias = keyProps["keyAlias"] as String?
       keyPassword = keyProps["keyPassword"] as String?
       storeFile = keyProps["storeFile"]?.let { file(it as String) }
       storePassword = keyProps["storePassword"] as String?
     } }
     buildTypes { release {
       signingConfig = signingConfigs.getByName("release")
       isMinifyEnabled = true
       isShrinkResources = true
     } }
   }
   ```
4. Add `android/key.properties` and `*.jks` to `.gitignore`.
5. Version: `pubspec.yaml` `version: 1.0.0+1`. The number after `+` must go up on every upload (2, 3, ...).
6. Build: `flutter build appbundle --release` -> `build/app/outputs/bundle/release/app-release.aab`.
7. Test the release build on a phone first (`flutter build apk --release`, install it): release behaves differently from debug (no demo data, minified code).

## 2. Firebase for the release build
- Commit your local Firebase files that are only on your PC: `android/app/google-services.json`, `lib/firebase_options.dart`, `firebase.json`, `.firebaserc`, and the Gradle plugin lines for Google services and Crashlytics. Without them a fresh checkout cannot build.
- After the first upload, Play App Signing re-signs the app. In Play Console > Test and release > App integrity copy the **SHA-1 and SHA-256 of the App signing key** and add them in Firebase > Project settings > your Android app. Without this, Google sign-in and phone sign-in fail in the version installed from Google Play.
- Firebase Auth > Settings > Password policy: 8+, uppercase, symbol, **Enforce**.
- Auth > SMS region policy: Japan only. Set a budget alert.
- Remote Config: add `minVersion` (e.g. `1.0.0`).
- Create Firestore `serverConfig/prompts` only if you want to change a Gemini prompt.
- Deploy: `firebase deploy --only functions,firestore:rules,firestore:indexes,storage --project tabetai-61cd5` (add `--force` the first time, old functions were removed).

## 3. Subscriptions and receipt checking (blocker)
The server now checks Google Play receipts itself (`functions/src/lib/play.ts`), applies renewals, cancellations and expiry from Play notifications, and re-checks lapsed plans every night. What you must set up:
1. **(you)** Play Console > Monetize > Products > Subscriptions: create `tabetai_monthly` and `tabetai_yearly` (customers) and `tabetai_restaurant_monthly`, `tabetai_restaurant_yearly` (restaurants). Add a base plan and price to each and activate it. IDs must match `lib/core/constants.dart`.
2. **(you)** Let the server read subscriptions: Play Console > Users and permissions > Invite new users > add the email of the Cloud Functions service account (`tabetai-61cd5@appspot.gserviceaccount.com`, or the "compute" default service account shown in Google Cloud > IAM) with permission **View financial data** and **Manage orders and subscriptions**. In Google Cloud also enable the **Google Play Android Developer API** for the project.
3. **(you)** Real-time notifications: deploy once (this creates the Pub/Sub topic `play-rtdn`), then Play Console > Monetize > Monetization setup > Real-time developer notifications > topic `projects/tabetai-61cd5/topics/play-rtdn` > send a test notification. Give the Play service account `google-play-developer-notifications@system.gserviceaccount.com` the **Pub/Sub Publisher** role on that topic.
4. **(you)** Add license testers (Play Console > Settings > License testing) so you can buy without paying, and test: buy, cancel, resubscribe, restore.
Apple (iOS): not built yet (needs the Mac and App Store Server API key).

## 4. Play Console listing
- Create the app (name Tabetai, default language Japanese, free app with subscriptions).
- **Privacy policy URL**: needs a public web page. Host the final text (Firebase Hosting is free) and paste the link.
- **Account deletion**: Play requires a public web page that explains how to delete an account and data (in-app deletion exists in Settings). Create the page and enter the URL in the Data safety form.
- **Data safety form**: declare what the app collects: name, email, phone number (after payment), precise location (while scanning, not stored on the server beyond the visit's rounded position), photos (bill photos, profile photo), purchase history, gender and age range (optional), device ID (used for the trusted-phone check), crash logs and analytics. Data is encrypted in transit; users can delete their data.
- **Permissions**: camera (scan and bill photo), location while in use (scan), notifications. No background location.
- Content rating questionnaire, target audience (13+), no ads, store listing text and screenshots (phone, 2 to 8), 512x512 icon, 1024x500 feature graphic.
- Developer account: if it is a **personal** account created after Nov 2023, Google requires a closed test with **12 testers for 14 days** before production. Organisation accounts do not.
- Upload the `.aab` to Internal testing first, then Closed testing, then Production.
- Legal: final Terms, Privacy Policy and 特定商取引法 page, support email, company name and address.

## 5. Assets still missing
- App icon: a placeholder (pink bowl with a heart) is in place, with the 512x512 store version at `docs/store/icon-512.png`. Replace with your final logo (Android Studio > Image Asset) before launch. Splash screen is still plain.
- Notification small icon: `res/drawable/ic_notification.xml` is a placeholder bowl, replace with the logo mark.
- Store screenshots and feature graphic.
