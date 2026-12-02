# iOS on the Mac (do this after Android works)

Prepared already (no Mac needed): bundle ID, `Info.plist` texts (EN/JA), camera and location messages, `tabetai://` link,
push background mode, export-compliance flag, `Runner.entitlements` (push + App Attest), iOS 15 minimum.

## Steps
1. Install Xcode, CocoaPods (`sudo gem install cocoapods` or brew) and Flutter. Open Terminal in the project folder.
2. `flutter pub get` then `cd ios && pod install && cd ..`.
3. In Firebase add an iOS app with the same ID as Android's (`com.tabetaiapp.app`, or your final one). Download `GoogleService-Info.plist`.
4. Open `ios/Runner.xcworkspace` in Xcode. Drag `GoogleService-Info.plist` into the Runner folder (tick "Copy items" and the Runner target).
5. Runner > Signing & Capabilities: choose your Apple Team. Confirm these exist: Push Notifications, App Attest, In-App Purchase (add with "+ Capability" if missing). Background Modes > Remote notifications.
6. Add the language texts: drag `ios/Runner/en.lproj/InfoPlist.strings` and `ja.lproj/InfoPlist.strings` into the Runner target if Xcode shows them greyed out.
7. Firebase console > Project settings > Cloud Messaging: upload your APNs key (Apple Developer > Keys).
8. App Check: register the iOS app with App Attest. For the simulator use the debug provider (token shown in the Xcode log, add it in the console).
9. `flutter run` on a real iPhone (camera, GPS and push do not work in the simulator).
10. Check: sign-in SMS, location prompt (while using), camera, a scan on a discount day, push after the first visit.

## Sign in with Apple and Google (iOS)
- Xcode > Signing & Capabilities: add **Sign in with Apple** (the entitlement is already in `Runner.entitlements`).
- Firebase Authentication > Apple: Services ID, Team ID, key ID and the private key from your Apple Developer account.
- Open `GoogleService-Info.plist`, copy the value of `REVERSED_CLIENT_ID`, and add it in Xcode: Runner > Info > URL Types > + > URL Schemes. Phone, Google and Apple sign-in need it.

## Known risks
- Push, App Attest and purchases need a paid Apple Developer account.
- The `ios/` folder was generated without Xcode. If Xcode reports a signing or entitlement error, send me the message.
