# Releasing Socius

What has to be done outside the code before the app can go to the stores.
Things only the owner can do are marked **(owner)**.

## 1. App identity

| | Value |
|---|---|
| Android application ID | `com.luxofons.socius` |
| iOS bundle ID | `com.luxofons.socius` |
| iOS extensions | `com.luxofons.socius.ShieldConfig`, `.ShieldAction`, `.ActivityMonitor`, `.Widgets` |
| iOS app group | `group.com.luxofons.socius` |

The ID cannot be changed after the first upload to a store. To use another
one, replace `com.luxofons.socius` everywhere under `android/` and `ios/`
(and in `lib/config/links.dart`) before uploading.

## 2. Android signing **(owner)**

1. Make an upload keystore once and keep it and its passwords somewhere safe
   outside the repository:
   `keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Create `android/key.properties` (ignored by git):
   ```
   storeFile=../upload-keystore.jks
   storePassword=…
   keyAlias=upload
   keyPassword=…
   ```
   `storeFile` is read relative to the `android/` folder.
3. Without this file a release build is signed with the debug key: it runs
   on a phone but Play will refuse it.

## 3. Build-time settings

```
flutter build appbundle --release \
  --dart-define=REVENUECAT_ANDROID_KEY=goog_… \
  --dart-define=ASSISTANT_BASE_URL=https://… \
  --dart-define=ASSISTANT_ACCESS_CODE=… \
  --dart-define=SUPPORT_EMAIL=…
```

For iOS use `REVENUECAT_IOS_KEY=appl_…`. `ASSISTANT_ACCESS_CODE` is the
server's `COMPANION_APP_TOKEN`. In a release build the server address
cannot be typed in the app, so `ASSISTANT_BASE_URL` must be given. The
Terms and Privacy links lead to `<ASSISTANT_BASE_URL>/terms` and
`/privacy`; give `TERMS_URL` and `PRIVACY_URL` only to use other pages.

The RevenueCat **secret** key (`sk_…`) belongs only in the server's `.env`.

## 4. Terms, Privacy and Support pages **(owner)**

The companion server serves them itself (`server/app/pages_html/`):
`/terms`, `/privacy` and `/support`. Set `COMPANION_CONTACT_EMAIL` in the
server's `.env` to the address users may write to; until then the pages say
that it is still missing, and a store reviewer would see that. Have the
texts checked against the law of the countries you sell in.

## 5. RevenueCat and the stores **(owner)**

- One entitlement named `pro`.
- One offering marked current, with an annual and a monthly package.
- The first 3 days are free inside the app itself, without a card. A trial
  on the store products (an introductory offer on App Store Connect, a
  free-trial offer on the base plan in Play Console) is not needed; if there
  is one, the app shows it only when the store says this account can have it.

## 6. Google Play declarations

| Permission / feature | Where it is declared | What to say |
|---|---|---|
| `USE_EXACT_ALARM` | App content → Exact alarms | Alarm clock is a core function: the user sets alarms that must ring at the exact minute. If Play refuses, switch to `SCHEDULE_EXACT_ALARM` (the code asks for the permission at run time). |
| `USE_FULL_SCREEN_INTENT` | App content → Full-screen intent | Used only for a ringing alarm the user set. |
| `PACKAGE_USAGE_STATS` (usage access) | Permissions declaration form | To notice when one of the apps the user chose is opened, so the pause screen can be shown. Read on the device only, never sent. |
| `SYSTEM_ALERT_WINDOW` | Permissions declaration form | To draw the pause screen over an app the user chose to pause. |
| Foreground service, `specialUse` | App content → Foreground service types | "Watches for the apps the user asked to pause, to show a pause screen." Needs a short screen recording of: choosing an app, opening it, the pause screen appearing. |
| Foreground service, `systemExempted` | same | Ringing alarm. |
| `RECORD_AUDIO` | Data safety | Voice is sent to the system speech recognition only while dictating. |
| Data safety form | App content → Data safety | Collected: none tied to identity. Shared with a processor: chat messages and bill photos (for the answer only, not stored), purchase history (RevenueCat). No ads, no analytics. Data is encrypted in transit. |

Target audience: 13+. Category: Productivity.

## 7. Apple

In this order; the first step can take weeks.

1. **Family Controls (distribution) entitlement (owner):** request it at
   https://developer.apple.com/contact/request/family-controls-distribution
   once for each of the four bundle IDs that use it: the app,
   `.ShieldConfig`, `.ShieldAction` and `.ActivityMonitor`. Development
   builds work without it; TestFlight and the App Store do not.
2. App group `group.com.luxofons.socius` must exist in the developer account
   and be enabled for the app and all four extensions.
3. In App Store Connect: sign the Paid Apps agreement, create the monthly
   and the annual subscription in one group, and put them in RevenueCat.
   The first subscriptions must be submitted **together with** the first
   version of the app.
4. Build on a Mac with Xcode 26 or later:
   ```
   flutter build ipa --release \
     --dart-define=REVENUECAT_IOS_KEY=appl_… \
     --dart-define=ASSISTANT_BASE_URL=https://… \
     --dart-define=ASSISTANT_ACCESS_CODE=… \
     --dart-define=SUPPORT_EMAIL=…
   ```
5. Try on a real iPhone through TestFlight: the pause screen, the widgets,
   the live activity, and an alarm with the phone locked and silent on
   iOS 26 and on an older iOS (there it is a notification with a sound,
   shown three times).
6. Fill in App Store Connect:
   - **Privacy policy URL** `<ASSISTANT_BASE_URL>/privacy`, **support URL**
     `<ASSISTANT_BASE_URL>/support`; link the terms in the description.
   - **App Privacy**, all "not linked to you", no tracking, purpose App
     Functionality: User Content (other content, photos), Financial Info
     (other), Purchases, Identifiers (user ID). The same is declared in
     `ios/Runner/PrivacyInfo.xcprivacy`; keep the two alike.
   - **Encryption:** only what the system offers (`Info.plist` says so, so
     it is not asked at each upload).
   - **Review notes:** there is no account by design; the plans screen is in
     Settings; the pause screen uses Screen Time; the
     step where the companion is named says what is sent to Anthropic's
     Claude, and going on from it is the permission; Settings turns it off.

## 8. Before each upload

`flutter analyze`, `flutter test`, the server tests, and one run on a real
phone of: an alarm ringing with the screen locked, a paused app being
opened, a purchase in the store's sandbox, and "Restore purchases".
