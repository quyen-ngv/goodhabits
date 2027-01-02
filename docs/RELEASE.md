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

### What is ready in the repository

| Item | Where |
|---|---|
| Name, subtitle, description, keywords, promotional text, release notes in English, Vietnamese, Japanese, Korean | `ios/fastlane/metadata/` |
| Notes for the reviewer | `ios/fastlane/metadata/review_information/notes.txt` |
| Screenshots, English and Vietnamese: iPhone 6.9" (1320×2868), iPad 13" (2064×2752) | `ios/fastlane/screenshots/`, made by `tool/store_shots/` |
| Build script, which also checks the SDK and the public pages | `tool/ios_release.sh` |
| Icons without transparency, privacy manifests, permission texts in 13 languages, encryption answer | `ios/` |

The iOS code has never been compiled: it was written on Windows. Expect to
fix things at the first build. Japanese and Korean have no screenshots of
their own; App Store Connect shows those of the main language.

### What the owner does, in this order **(owner)**

Start 1 to 4 on the same day; each can take days or weeks at Apple.

1. **Apple Developer Program** membership, and the **Paid Apps agreement**
   with bank and tax details (App Store Connect > Business).
2. **Family Controls (distribution)**, without which neither TestFlight nor
   the App Store takes the app: ask at
   https://developer.apple.com/contact/request/family-controls-distribution
   for the app, `.ShieldConfig`, `.ShieldAction` and `.ActivityMonitor`.
   Approval has taken from days to over a month.
3. **Trader status** for the EU Digital Services Act (App Store Connect >
   Business). It is asked even when the app is not sold in the EU. A trader's
   address, phone and email are shown on the EU store page.
4. **Identifiers** (Certificates, Identifiers & Profiles): the five IDs of
   section 1 and the group `group.com.luxofons.socius`, switched on for all
   five. Family Controls on the four IDs of step 2. In-App Purchase on the app.
5. **Server:** deploy `luxofons/companion-server:0.2.15` with
   `COMPANION_CONTACT_EMAIL` set. Open `/terms`, `/privacy` and `/support`
   and see that the address is there.
6. **App Store Connect:** create the app (bundle ID `com.luxofons.socius`,
   main language English), then one subscription group "Socius Pro" with a
   monthly and an annual product. Each needs a price, a name, a description
   and a screenshot of the plans page.
   - Monthly: "Socius Pro Monthly" / "Everything in Socius, every month"
   - Annual: "Socius Pro Yearly" / "Everything in Socius, for a year"
7. **RevenueCat:** both products in the entitlement `pro` and in the current
   offering (section 5), and the in-app purchase key from App Store Connect.
8. **Build** on a Mac. The shield uses what is new in iOS 26.5, so Xcode must
   have that SDK or a later one. From April 2027 Apple asks for the iOS 27 SDK.
   ```
   export TEAM_ID=… REVENUECAT_IOS_KEY=appl_… SUPPORT_EMAIL=…
   tool/ios_release.sh
   ```
   Send the package with Transporter. For a second upload raise the number
   after `+` in `pubspec.yaml`.
9. **TestFlight, on a real iPhone:** the pause screen, the widgets, the live
   activity, a purchase and Restore in the sandbox, and an alarm with the
   phone locked and silent on iOS 26 and on an older iOS (there it is a
   notification with a sound, shown three times). Also once on an iPad.
10. **Fill in the version** from `ios/fastlane/metadata`, add the screenshots,
    answer the questions below, and add **both subscriptions to the version**:
    the first ones are reviewed together with the app.

### Answers for App Store Connect

- **Category:** Productivity, second Lifestyle.
- **App Privacy:** no tracking. Collected, not linked to the user, for App
  Functionality: *Purchases > Purchase History* and *Identifiers > User ID*
  (RevenueCat). `ios/Runner/PrivacyInfo.xcprivacy` says the same. If the
  assistant returns (`Features.assistant`), add Other User Content, Photos or
  Videos and Other Financial Info in both places.
- **Age rating:** answer "none" or "no" to violence, sexual content,
  gambling, substances, user-generated content, messaging, advertising and
  unrestricted web access. Under in-app controls: no parental controls and no
  age assurance; the limits are for the user's own phone.
- **Encryption:** already answered in `Info.plist`.
- **Content rights:** no content of others. **Sign-in:** none needed.
- **Privacy policy URL** `https://onestudy.id.vn/companion/privacy`,
  **support URL** `https://onestudy.id.vn/companion/support`.

### Where the review may stop

- **The free days.** They run inside the app, without the store. Apple
  describes free trials as an introductory offer on the subscription, which
  asks for a payment method. If the reviewer objects, set up a 3-day free
  introductory offer on both products; the plans page already shows one when
  the store reports it.
- **Screen Time.** The reviewer must see why it is needed. A short screen
  recording from a real iPhone (choose an app, open it, the pause) attached to
  the review notes helps.
- **Health claims.** Do not write that the app treats addiction.

## 8. Before each upload

`flutter analyze`, `flutter test`, the server tests, and one run on a real
phone of: an alarm ringing with the screen locked, a paused app being
opened, a purchase in the store's sandbox, and "Restore purchases".
