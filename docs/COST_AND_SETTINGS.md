# Keeping Tabetai cheap, and changing things without a store release

Prices change. Check the pages linked below before launch. Figures marked (check) I could not confirm.

## What is free, what is not
| Part | Cost | Notes |
|---|---|---|
| Firestore | Free daily allowance (check that it applies to your Tokyo database) | Reads are the main cost. The app limits lists to 200 documents. |
| Cloud Functions | Free monthly allowance (check current numbers) | Functions scale to zero when idle. Max 20 parallel copies is set, so a bug or attack cannot run up a bill. |
| Cloud Scheduler | First 3 jobs free per account (check) | All scheduled work now runs as **one** job (every 5 minutes), so it stays free. |
| Secret Manager | Small free allowance (check) | Only 2 secrets (`QR_SECRET`, `GEMINI_API_KEY`). Read once per cold start. |
| Phone sign-in (SMS) | **Not free**: first 10 SMS per day free on Blaze, then per SMS (Japan price: check) | Biggest variable cost. See "Reduce SMS cost" below. |
| Cloud Storage (bill photos) | Bucket is in US-WEST1, inside the free allowance (first 5 GB stored) | Photos are deleted after 13 months. Stored in the US: mention it in the Privacy Policy. |
| Gemini | Free tier exists, but Google may use free-tier data; paid tier is very cheap per bill | Used for bill reading and for "See in English" (menu and reviews). Translations are cached in Firestore `translations/` until the text changes, so each change is translated once. |
| App Check | Free (Play Integrity / App Attest have daily limits, check) | Stops fake apps from calling the server. |
| Remote Config, Crashlytics, Analytics, Messaging | Free | |

Sources: [Firebase pricing](https://firebase.google.com/pricing.md.txt), [Storage regions FAQ](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024), [Identity Platform pricing](https://cloud.google.com/identity-platform/pricing), [Gemini pricing](https://ai.google.dev/gemini-api/docs/pricing).

## Do this in the console (5 minutes, saves money)
1. **Budget alert**: Google Cloud console > Billing > Budgets & alerts > create a budget (for example 1,000 yen) with email alerts at 50%, 90%, 100%.
2. **SMS region policy**: Firebase console > Authentication > Settings > SMS region policy > **Allow only Japan (+81)**. This blocks SMS pumping fraud from other countries, the most common surprise bill.
3. **App Check**: Build > App Check > enforce for Firestore, Storage and Functions once the app runs (Play Integrity for Android).
4. Do not turn on Firestore scheduled backups until you have real users.

## Reduce SMS cost (decisions are yours)
- **SMS is only sent after payment** (the phone is verified once the user subscribes). Scanning is for paying users only, so nobody else ever needs an SMS.
- Users sign in with SMS once; the session stays on the phone (no new SMS on every launch).
- Already in the app: resend only after 30 seconds, limited tries. Add the region policy above.
- Not changed: one account per phone number (blueprint B8) needs SMS. Cheaper options would change that rule, so ask me before going that way.

## Change things live (no store release, no deploy)
In Firestore, open `config/app` and edit. Takes effect within about 1 minute.
```json
{
  "geminiModel": "gemini-2.5-flash",
  "freeViewLimit": 5,
  "scanNeedsSubscription": true,
  "limits": {
    "startsPerHour": 10,
    "maxAccuracyM": 50,
    "visitMinutes": 15,
    "strikesToSuspend": 3,
    "suspendDays": 7,
    "travelKm": 2,
    "travelMinutes": 20,
    "ocrMismatch": 0.05,
    "maxRetakes": 2,
    "maxTrustedDevices": 1,
    "minBill": 300,
    "maxBill": 200000
  }
}
```
- `scanNeedsSubscription` (default true) = only paying users can scan. Set `false` to let the free views scan too.
- Only the keys above are accepted, and each has a safe range. Out-of-range or misspelled values are ignored.
- Remove a key to go back to the default.
- Not changeable here on purpose: stamps needed (4) and coupon percent (25), because the app texts say so. The scan radius is fixed at 50 m and there is no daily visit limit (one discount per restaurant per day).

## Gemini prompts (Firestore `serverConfig/prompts`, server-only)
Fields `billExtract` and `translate` (strings, 40 to 8,000 characters). A missing or invalid field uses the built-in text. Takes effect within about a minute. Keep the JSON answer format in the text. Clients cannot read this document.
- Never put secrets here: signed-in users can read this document.
- **Gemini model**: change `geminiModel` to switch (for example to a cheaper Flash-Lite, or when Google retires a model). The API key stays in Secret Manager. If `geminiModel` is missing, the app uses the built-in default `gemini-2.5-flash`.
- **Force an app update**: Remote Config string `minVersion`.
- **Texts and prices shown in the app** come from the stores or the app files (a release is needed for text changes).
