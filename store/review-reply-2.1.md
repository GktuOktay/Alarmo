# Reply to Guideline 2.1 — Information Needed (Alarmo 1.0.2, build 3)

Paste the section below as the reply in App Store Connect, and also into the
Notes field of App Review Information. Item 1 (screen recording) must be
attached separately — see "Recording script" at the end.

---

Thank you for the review. Below is the requested information, in the order asked.

## 1. Screen recording

A screen recording captured on a physical iPhone running the latest iOS is
attached. It starts with a cold launch of the app and walks through the core
flow: onboarding, granting the notification permission, creating alarms,
grouping them, an alarm ringing, and cancelling the rest of the group with one
confirmation — first on iPhone, then from Apple Watch.

The app has no account registration, login or account deletion flow, no paid
content, no in-app purchases or subscriptions, and no user-generated content or
sharing, so those segments do not exist. Every system permission prompt the app
can show (notifications, Health/sleep analysis, Calendar, Motion on the watch)
is shown being requested in the recording. The app does not use App Tracking
Transparency because it performs no tracking.

## 2. Devices and operating systems tested

- iPhone (physical device) — latest public iOS
- Apple Watch (physical device) — latest public watchOS
- Additional coverage in the iOS/watchOS Simulator across the supported range

Minimum supported versions: iOS 17.0 and watchOS 10.0.

## 3. What the app does, and for whom

Alarmo is an alarm clock for iPhone and Apple Watch.

Problem it solves: most people do not set one morning alarm — they set several
back-to-back ones (06:40, 06:55, 07:10) as insurance. When they actually wake
up, they have to dismiss each one by hand, and a missed one rings later in the
shower or on the road.

Alarmo lets the user put those alarms in a single group. When the user wakes and
confirms once — from the phone or with one tap on the wrist — the remaining
alarms in that group are cancelled for that day only. The next day's schedule is
untouched.

Target audience: general consumers who use multiple morning alarms; no age
gating and no sensitive audience. The app is free, has no in-app purchases, no
advertising, no accounts and no server component. It is open source under the
MIT license.

Other features: a calendar view for skipping alarms on specific dates, weekly
sleep schedules, snooze duration settings, Home Screen widgets, light/dark
appearance, and an independent Apple Watch app.

## 4. Setup and access instructions

No login credentials or sample files are required. The app has no accounts, no
login and no backend, and nothing is gated behind authentication. Install, open,
and every feature is immediately available.

To exercise the core feature:

1. Open the app and create two or three alarms a few minutes apart.
2. Open the "Alarm Groups" tab, create a group, and add those alarms to it.
3. When one alarm fires, choose "More" → "Group — today" and confirm. The
   remaining alarms of that group for today are cancelled; tomorrow's are
   untouched.
4. In the Calendar tab, tap a future date to mark an alarm or group as skipped
   for that day.

Testing with permissions denied is a fully supported path. The Health and
Calendar prompts may be declined and the calendar feature left off entirely; all
core functionality still works with only the notification permission granted. On
iOS 17–25 the notification permission is what allows alarms to ring; if that is
also denied, the app shows the permission status in Settings → Permissions and
links to system Settings rather than failing silently. The app never cancels an
alarm silently — if any operation fails, the alarm still rings.

## 5. External services, tools and platforms

None. Alarmo uses no external services of any kind: no data provider, no
authentication service, no payment processor, no AI service, no analytics or
crash-reporting SDK, no advertising SDK, and no third-party framework or SDK at
all. Every framework it links is an Apple system framework (SwiftUI, SwiftData,
UserNotifications, AlarmKit on iOS 26+, HealthKit, EventKit, WatchConnectivity,
WidgetKit, CoreMotion on watchOS).

The app performs no network communication whatsoever. Alarms, groups, skipped
days and settings are stored only in the app's own on-device container
(SwiftData and UserDefaults). The only data that leaves the iPhone goes directly
to the user's own paired Apple Watch over WatchConnectivity, device to device.
Health and calendar data are read on device, used for a single immediate
decision, and never persisted or transmitted. This matches the shipped
`PrivacyInfo.xcprivacy` and the "Data Not Collected" App Privacy declaration.

## 6. Regional differences

There are none. The app functions identically in all regions and on all
storefronts. There is no server, no remote configuration and no feature flagging,
so no region can receive different features or content. The app is localized into
Turkish, English, French, Spanish, Russian, Simplified Chinese and Arabic; the
localizations differ only in language, not in functionality. Times, dates and the
first day of the week follow the device's own locale settings.

## 7. Regulated industry / third-party material

Alarmo does not operate in a regulated industry and contains no protected
third-party material. It provides no medical, health, financial or other
regulated service. It reads HealthKit sleep-analysis data only as an optional
convenience signal and makes no health claim, no diagnosis and no
recommendation; sleep data alone never dismisses an alarm — only an explicit user
confirmation does. All alarm sounds, artwork, icons and text in the app are
original work owned by the developer or are Apple system assets used within the
system frameworks.

Contact: ggoktugoktay@gmail.com

---

## Permission purpose strings (for reference, Guideline 5.1.1)

- **Notifications** — required on iOS 17–25 for alarms to ring.
- **AlarmKit (iOS 26+)** — lets an alarm ring full screen on the Lock Screen and
  break through Focus modes.
- **HealthKit (read: sleep analysis only, optional)** — if the user wears the
  Apple Watch to sleep and enables the "automatic wake-up question", the watch
  uses sleep analysis to judge whether it is plausible the user has already woken
  inside the wake-up window, and if so asks "Are you awake?". The app requests no
  write authorization; `NSHealthUpdateUsageDescription` exists only because the
  system permission sheet requires it. If denied, everything works except that
  the prompt never appears.
- **Calendar (optional, off by default)** — on a fresh install the app never
  touches the calendar and never shows the prompt. Only when the user turns on
  Settings → "Calendar-based skip suggestions" is access requested, to detect
  holiday/time-off days and suggest skipping alarms so the user does not dismiss
  alarms by hand every morning of a vacation. Turning the setting off ends access.
- **Motion (watchOS)** — used inside the wake-up window only, to judge whether
  the user may already be awake in order to ask. Data does not leave the device.

## Recording script (what to capture on the physical device)

1. Cold launch from the Home Screen (show the icon being tapped).
2. Onboarding screens; grant the notification permission when prompted.
3. Create two alarms two or three minutes apart.
4. Alarm Groups tab: create a group, add both alarms.
5. Wait for the first alarm to ring; show the ringing screen; tap
   "More" → "Group — today" and confirm; show that the second alarm is now
   cancelled for today but still scheduled for tomorrow.
6. Settings → Permissions: turn on the calendar-based skip suggestion and show
   the Calendar permission prompt; then the Health prompt from the wake-up
   question setting.
7. Calendar tab: mark a future date as skipped.
8. Apple Watch on the wrist: an alarm ringing, and silencing the rest of the
   group with one tap.
9. Show a widget on the Home Screen.

Keep it a single unedited take if possible, under about 3 minutes, and upload
via App Store Connect (or a public, non-expiring link if the file is too large).
