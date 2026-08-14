<div align="center">

# Alarmo

### Group your alarms. Tap your wrist once when you wake, and the rest of the morning goes quiet.

An alarm app for iPhone and Apple Watch that keeps your data on your device

[![CI](https://github.com/GktuOktay/Alarmo/actions/workflows/ci.yml/badge.svg)](https://github.com/GktuOktay/Alarmo/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Platform](https://img.shields.io/badge/platform-iOS%2017%2B%20%7C%20watchOS%2010%2B-lightgrey)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![Version](https://img.shields.io/badge/version-1.0.2-blue)

[Türkçe](README.md) · **English**

</div>

---

## Sound familiar?

Hardly anyone sets a single alarm. Most of us set five: 06:40, 06:55, 07:10… so that if one doesn't do the job, the next one will.

Then you actually wake up. And half asleep, you start switching them off one by one. Miss one and it goes off fifteen minutes later — in the shower, or on your way out.

Alarmo collects those alarms into a group. When you wake, you confirm once from your wrist and the rest of that morning goes quiet. You never have to pick up your phone.

> **A note on language:** the app ships in 7 languages, but the product docs under `docs/` and the changelog are written in Turkish. Issues and pull requests are welcome in **Turkish or English**.

## Screenshots

**Everyday use**

| Calendar | Alarms | Group list | Group detail |
|---|---|---|---|
| ![Calendar](docs/screenshots/iphone/01-takvim.png) | ![Alarms](docs/screenshots/iphone/02-alarmlar.png) | ![Groups](docs/screenshots/iphone/08-gruplar.png) | ![Group detail](docs/screenshots/iphone/09-grup-detay.png) |

**When an alarm rings**

| Ringing | Bulk dismiss | Snooze duration | Alarm detail |
|---|---|---|---|
| ![Ringing](docs/screenshots/iphone/15-calma.png) | ![Group dismiss](docs/screenshots/iphone/16-grup-sustur.png) | ![Snooze](docs/screenshots/iphone/04-erteleme.png) | ![Alarm detail](docs/screenshots/iphone/03-alarm-detay.png) |

**Setting an alarm**

| New alarm | Repeat days | Sound picker | Weekly sleep schedule |
|---|---|---|---|
| ![New alarm](docs/screenshots/iphone/13-yeni-alarm.png) | ![Repeat](docs/screenshots/iphone/06-tekrar.png) | ![Sound](docs/screenshots/iphone/05b-ses-secimi.png) | ![Sleep schedule](docs/screenshots/iphone/07-uyku-programi.png) |

**Widgets**

| Next alarm | Group strip | Alarm list | On the home screen |
|---|---|---|---|
| ![Next alarm](docs/screenshots/iphone/17-widget-galeri.png) | ![Group strip](docs/screenshots/iphone/18-widget-2.png) | ![Alarm list](docs/screenshots/iphone/19-widget-3.png) | ![Home screen](docs/screenshots/iphone/20-widget-home.png) |

**Dark appearance**

| Alarms | Calendar | Group detail | Appearance setting |
|---|---|---|---|
| ![Dark alarms](docs/screenshots/iphone/27-koyu-alarmlar.png) | ![Dark calendar](docs/screenshots/iphone/28-koyu-takvim.png) | ![Dark group](docs/screenshots/iphone/29-koyu-grup-detay.png) | ![Appearance](docs/screenshots/iphone/26-gorunum.png) |

**Settings, permissions, first launch**

| Settings | Permissions | Release notes | Onboarding |
|---|---|---|---|
| ![Settings](docs/screenshots/iphone/10-ayarlar.png) | ![Permissions](docs/screenshots/iphone/11-izinler.png) | ![Release notes](docs/screenshots/iphone/25-surum-notlari.png) | ![Onboarding](docs/screenshots/iphone/22-onboarding-2.png) |

**Apple Watch**

| Ringing | Group dismiss | On the wrist |
|---|---|---|
| ![Watch ringing](docs/screenshots/watch/01-calma.png) | ![Watch group dismiss](docs/screenshots/watch/02-grup-sustur.png) | ![Watch wrist](docs/screenshots/watch/03-bilek.png) |

**Every screen, explained: [`docs/visual-guide.en.md`](docs/visual-guide.en.md)**

## What it does

**One tap, the whole morning.** Group your alarms. When one rings, choose "Group — today" and the rest of that group is cancelled. Just for today — tomorrow everything is back where it was.

**No fiddling with alarms on holiday.** Leaving on Monday? Mark those days in the calendar ahead of time instead of switching alarms off every morning.

**Your calendar already knows.** If you let it, the app reads time-off and holiday entries from your system calendar and offers to skip those days. It's off by default, and nothing it reads leaves the device.

**Even when your phone is in another room.** The Watch app runs on its own. Dismiss an alarm, snooze it, or silence the whole group from your wrist.

**Sensors don't decide — you do.** Grant HealthKit access and, inside the wake window, the watch asks whether you're up. No alarm is cancelled until you say so.

**A real alarm on the lock screen.** On iOS 26, AlarmKit gives you a full-screen alert that cuts through Focus modes. Older versions fall back to local notifications.

**Readable for everyone.** Dynamic Type, VoiceOver and Reduce Motion are supported from the start. The interface is localized into seven languages: Turkish, English, French, Spanish, Russian, Chinese and Arabic.

## Three rules

These are what we fall back on whenever a decision is contested.

| Rule | What it means |
|---|---|
| **Device first** | Your data stays with you. No cloud sync, no account, no analytics SDK. |
| **Never silently quiet** | An alarm is never cancelled without you knowing. If an operation fails, the alarm still rings. |
| **Explicit consent** | Wake detection alone never dismisses an alarm. The user has the last word. |

---

## Development

**Requirements**

- **Xcode 26 or newer** — AlarmKit ships with the iOS 26 SDK
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`) — the project file is generated from `project.yml`
- **iPhone 11 or newer** (iOS 17+) / watchOS 10+
- An Apple Developer account to run on device and for TestFlight

> The iOS 17 floor comes from SwiftData. iPhone 11 runs it; earlier versions are not supported.

```bash
git clone https://github.com/GktuOktay/Alarmo.git
cd Alarmo
./scripts/generate-xcode.sh
open AlarmApp.xcodeproj
```

Pick the **AlarmApp-iOS** scheme — the watch app is built and embedded along with it.

### Tests

```bash
# Core package — 83 tests, no simulator needed
cd AlarmAppCore && swift test

# App layer — 9 tests, needs a simulator
xcodebuild test -project AlarmApp.xcodeproj -scheme AlarmApp-iOS \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'

# Lint
swiftlint lint --strict
```

CI runs all three on every push and pull request, and checks that `project.pbxproj` stays in sync with `project.yml`.

### Architecture

```
AlarmAppCore/        Swift Package — contains no SwiftUI
  Domain/            Pure business rules (snooze, bulk cancel, wake detection, recurrence)
  Data/              SwiftData repository, notification scheduling
  Connectivity/      WatchConnectivity contracts and the sync applier
AlarmApp-iOS/        iPhone UI (SwiftUI) + the AlarmActions use-case layer
AlarmApp-Watch/      Apple Watch UI (SwiftUI) + WatchAlarmActions
AlarmApp-iOSTests/   App-layer tests
```

Three things we hold to:

- `AlarmAppCore` never imports SwiftUI, which lets us test the business rules without opening a simulator.
- No `@Model` object crosses the repository boundary — only `Sendable` value types do. That's what keeps actor isolation safe.
- Dismiss, snooze and bulk-cancel all live in one layer (`AlarmActions`). Views hold no business logic.

Details (Turkish): [`docs/02-teknik-mimari.md`](docs/02-teknik-mimari.md)

## Contributing

We welcome contributions, in **Turkish or English**.

[`CONTRIBUTING.md`](CONTRIBUTING.md) covers where each kind of code goes, which commands have to pass, and the rules the project won't bend on. Use the issue templates for bug reports and feature requests. Planning something large? Open an issue and let's talk before you write code.

## Community and security

- Code of conduct: [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md)
- Found a vulnerability? Read [`SECURITY.md`](SECURITY.md) — **please don't open a public issue**
- Release notes (end-user, Turkish): [`CHANGELOG.md`](CHANGELOG.md)

## Status

First stable release: **1.0.0**. The current version always lives in [`VERSION`](VERSION).

## License

[MIT](LICENSE) © 2026 Göktuğ Oktay
