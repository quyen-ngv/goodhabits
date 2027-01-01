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
  --dart-define=TERMS_URL=https://<pages-host>/terms.html \
  --dart-define=PRIVACY_URL=https://<pages-host>/privacy.html
```

For iOS use `REVENUECAT_IOS_KEY=appl_…`. `ASSISTANT_ACCESS_CODE` is the
server's `COMPANION_APP_TOKEN`. In a release build the server address
cannot be typed in the app, so `ASSISTANT_BASE_URL` must be given. A
link that is not given is hidden in the app; both stores require the terms
and the privacy policy to be reachable from the plans screen, so give both.

The RevenueCat **secret** key (`sk_…`) belongs only in the server's `.env`.

## 4. Terms and Privacy pages **(owner)**

`docs/terms.html` and `docs/privacy.html` are ready to be served by GitHub
Pages (repository Settings → Pages → Deploy from branch → `/docs`).
Before publishing, replace the two `<!-- CONTACT_EMAIL -->` placeholders
with a contact address, and have the texts checked against the law of the
countries you sell in.

## 5. RevenueCat and the stores **(owner)**

- One entitlement named `pro`.
- One offering marked current, with an annual and a monthly package.
- The free trial is configured on the store products themselves (an
  introductory offer on App Store Connect; a free-trial offer on the base
  plan in Play Console). The app shows "Start N free days" only when the
  store says this account can still have them.

## 6. Google Play declarations

| Permission / feature | Where it is declared | What to say |
|---|---|---|
| `USE_EXACT_ALARM` | App content → Exact alarms | Alarm clock is a core function: the user sets alarms that must ring at the exact minute. If Play refuses, switch to `SCHEDULE_EXACT_ALARM` (the code asks for the permission at run time). |
| `USE_FULL_SCREEN_INTENT` | App content → Full-screen intent | Used only for a ringing alarm the user set. |
| `PACKAGE_USAGE_STATS` (usage access) | Permissions declaration form | To notice when one of the apps the user chose is opened, so the pause screen can be shown. Read on the device only, never sent. |
| `BIND_NOTIFICATION_LISTENER_SERVICE` (notification access) | Data safety form and listing | Optional switch. Hides notifications of the apps the user chose while they are blocked. Goes by app and type only; the text is never read, kept or sent. |
| `SYSTEM_ALERT_WINDOW` | Permissions declaration form | To draw the pause screen over an app the user chose to pause. |
| Foreground service, `specialUse` | App content → Foreground service types | "Watches for the apps the user asked to pause, to show a pause screen." Needs a short screen recording of: choosing an app, opening it, the pause screen appearing. |
| Foreground service, `systemExempted` | same | Ringing alarm. |
| `RECORD_AUDIO` | Data safety | Voice is sent to the system speech recognition only while dictating. |
| Data safety form | App content → Data safety | Collected: none tied to identity. Shared with a processor: chat messages and bill photos (for the answer only, not stored), purchase history (RevenueCat). No ads, no analytics. Data is encrypted in transit. |

Target audience: 13+. Category: Productivity.

## 7. Apple

- **Family Controls (distribution) entitlement (owner):** request it at
  https://developer.apple.com/contact/request/family-controls-distribution
  once for each of the four bundle IDs that use it: the app,
  `.ShieldConfig`, `.ShieldAction` and `.ActivityMonitor`. Development
  builds work without it; TestFlight and the App Store do not.
- App group `group.com.luxofons.socius` must exist in the developer account
  and be enabled for the app and all four extensions.
- App Privacy answers: the same as the Play data-safety row above.
- Review notes: explain that the app has no account by design, how to reach
  the plans screen, and that the pause screen uses Screen Time.

## 8. Before each upload

`flutter analyze`, `flutter test`, the server tests, and one run on a real
phone of: an alarm ringing with the screen locked, a paused app being
opened, a purchase in the store's sandbox, and "Restore purchases".
