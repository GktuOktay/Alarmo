# App Review Notes — Alarmo

Written in English for the review team. Copy the section below into the
"Notes" field of App Review Information in App Store Connect.

---

## What the app does

Alarmo is an alarm clock for iPhone and Apple Watch. Its distinguishing feature is
alarm groups: a user who sets several back-to-back alarms (06:40, 06:55, 07:10) can put
them in one group, and confirming once — from the phone or the watch — cancels the
remaining alarms of that group for that day only. The next day's schedule is unaffected.

The app is free, has no in-app purchases, no ads, no account system and no server
component. It is open source under the MIT license.

## Sign-in / demo account

No demo account is provided because the app has no accounts, no login and no backend.
Nothing in the app is gated behind authentication. Install and open it, and every feature
is immediately available.

## Health (HealthKit) permission — optional, read-only

- **What is requested:** read access to sleep analysis data only. No other health type.
- **Why:** if the user wears the Apple Watch to sleep and enables the "automatic wake-up
  question" setting, the watch uses sleep analysis to decide whether it is plausible that
  the user has already woken up inside the wake-up window. If so, the watch asks
  "Are you awake?".
- **What it never does:** the app writes no data to HealthKit, does not store health data,
  does not transmit it anywhere (the app makes no network requests at all), and does not
  use it for advertising or marketing. The value is evaluated in memory for that single
  decision.
- **The user always decides:** health data alone never dismisses an alarm. A remaining
  alarm is cancelled only after the user explicitly taps confirmation. This is an explicit
  product rule, not an implementation detail.
- **If the permission is denied:** the app continues to work fully. Alarms ring, groups
  work, group cancellation works, the watch app works. The only difference is that the
  "Are you awake?" prompt never appears. There is no degraded mode and no repeated prompting.
- The `NSHealthUpdateUsageDescription` string exists only because the system permission
  sheet requires it. The app requests no write authorization.

## Calendar permission — optional, off by default

- **Default state:** off. On a fresh install the app never touches the calendar and never
  shows the calendar permission prompt.
- **How it is enabled:** Settings → "Calendar-based skip suggestions". Only when the user
  turns this on does the app request calendar access.
- **Why:** to detect holiday or time-off style days in the user's system calendar and
  suggest skipping alarms on those days, so the user does not have to dismiss alarms
  manually every morning of a vacation.
- Event data is read on device, evaluated for the suggestion and not stored or transmitted.
  Turning the setting off ends the access.

## AlarmKit on iOS 26

On iOS 26 and later the app uses Apple's AlarmKit so an alarm rings full screen on the
Lock Screen and breaks through Focus modes — the behaviour users expect from an alarm
clock. `NSAlarmKitUsageDescription` is declared in Info.plist for this. On iOS 17-25
AlarmKit is unavailable and alarms fall back to locally scheduled UNNotifications. No
push notifications are used anywhere, so no device tokens exist.

## Apple Watch app

The watchOS app is marked `WKRunsIndependentlyOfCompanionApp` and works without the iPhone
nearby. From the wrist the user can dismiss an alarm, snooze it, or silence the rest of the
group for the day. When both devices are present, alarm and group data is synced directly
between them over WatchConnectivity — device to device, never through a server.

## How to test

1. Open the app and create two or three alarms a few minutes apart.
2. Create a group in the "Alarm Groups" tab and add those alarms to it.
3. When one alarm fires, choose "More" → "Group — today" and confirm. The remaining alarms
   of that group for today are cancelled; tomorrow's are untouched.
4. In the Calendar tab, tap a future date to mark an alarm or group as skipped for that day.

**Testing with permissions denied:** please feel free to decline the Health and Calendar
prompts, or never enable the calendar feature at all. This is a fully supported path — all
core functionality (creating alarms, grouping, ringing, snoozing, group cancellation,
calendar-based skipping that the user sets by hand, the watch app) works with only the
notification permission granted. On iOS 17-25 the notification permission is what allows
alarms to ring; if it is also denied, the app shows the permission status in
Settings → Permissions and links to system Settings rather than failing silently.

The app never cancels an alarm silently: if any operation fails, the alarm still rings.

## Why "Data Not Collected" is the correct App Privacy answer

Alarmo performs no network communication at all — there is no server, no account, no
analytics SDK, no crash reporting SDK, no advertising SDK and no third-party framework of
any kind; every framework it links is an Apple system framework. Alarms, groups, skipped
days and settings are stored only in the app's own on-device container (SwiftData and
UserDefaults), and the only data that leaves the iPhone goes directly to the user's own
paired Apple Watch over WatchConnectivity. Health and calendar data are read on device,
used for a single immediate decision, and never persisted or sent anywhere. Since no data
is ever collected by or transmitted to the developer or any third party, and no data is
linked to a user identity or used for tracking, "Data Not Collected" is the accurate
declaration. This matches the shipped `PrivacyInfo.xcprivacy`, which declares
`NSPrivacyTracking = false`, an empty `NSPrivacyCollectedDataTypes` array, an empty
tracking-domains array, and a single accessed-API declaration for UserDefaults (reason
CA92.1 — app-own settings only).

## Contact

`ggoktugoktay@gmail.com`
