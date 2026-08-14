# Visual Guide

Every Alarmo screen, captured from the running app. For the prose version see
[`KULLANIM.md`](../KULLANIM.md) (Turkish); this page answers "where is that
button".

Screens were captured on an iPhone 17 Pro Max simulator with sample content.

## Contents

- [First launch](#first-launch)
- [The four tabs](#the-four-tabs)
- [Creating and editing an alarm](#creating-and-editing-an-alarm)
- [Snooze](#snooze)
- [Sound and volume](#sound-and-volume)
- [Repeat days](#repeat-days)
- [Weekly sleep schedule](#weekly-sleep-schedule)
- [Alarm groups](#alarm-groups)
- [When an alarm rings](#when-an-alarm-rings)
- [Widgets](#widgets)
- [Dark appearance](#dark-appearance)
- [Apple Watch](#apple-watch)
- [Settings and permissions](#settings-and-permissions)

---

## First launch

Three onboarding pages, plus the system notification prompt: full-screen
ringing on the lock screen and breaking through Focus modes both depend on it.

| Your alarms, grouped | Dismiss with one tap | Skip the days you don't need |
|---|---|---|
| ![Onboarding 1](screenshots/iphone/21-onboarding-1.png) | ![Onboarding 2](screenshots/iphone/22-onboarding-2.png) | ![Onboarding 3](screenshots/iphone/23-onboarding-3.png) |

**Skip** is in the top right. To see it again later:
**Settings → About → Show intro again**.

## The four tabs

The tab bar holds **Calendar**, **Alarms**, **Alarm Groups**, **Settings**.

| Calendar | Alarms |
|---|---|
| ![Calendar](screenshots/iphone/01-takvim.png) | ![Alarms](screenshots/iphone/02-alarmlar.png) |

**Calendar** — A dot marks a day with alarms. Tapping a day lists that day's
alarms and their state (*pending*, *skipped*, *dismissed*). Future days can be
skipped from here.

**Alarms** — The **Weekly Sleep Schedule** shortcut sits on top, with every
alarm below it in time order: time, name, repeat days, group name, and a
toggle. **+** in the top right creates a new alarm.

## Creating and editing an alarm

| New alarm | Alarm detail |
|---|---|
| ![New alarm](screenshots/iphone/13-yeni-alarm.png) | ![Alarm detail](screenshots/iphone/03-alarm-detay.png) |

Pick the time on the wheel, give it a name. Each row below opens its own
screen: **Repeat**, **Snooze**, **Sleep / wake alarm**, **Group**, **Sound**.
**Cancel** and **Save** sit at the top.

Tapping an existing alarm opens the detail screen, which adds **End date** and
**Volume**. With **Sleep / wake alarm** on, the alarm also appears on the
Weekly Sleep Schedule card.

The **Group** row lists existing groups and offers **New group…**, so a group
can be created without leaving the alarm.

![Group picker](screenshots/iphone/24-grup-secici.png)

## Snooze

Snooze is reachable from two places; both write the same value.

| Snooze screen in the create flow | Duration list on the detail screen |
|---|---|
| ![Snooze screen](screenshots/iphone/14-ertele-secim.png) | ![Snooze duration](screenshots/iphone/04-erteleme.png) |

- With **Snooze** off, the ringing screen shows no Snooze button.
- **Snooze duration** is picked from a list of minutes; the default is
  **9 minutes**.
- A snoozed alarm rings again after that interval, and the day's group dismiss
  covers the new time too.

## Sound and volume

| Sound screen | Sound list |
|---|---|
| ![Sound](screenshots/iphone/05-ses.png) | ![Sound picker](screenshots/iphone/05b-ses-secimi.png) |

Bundled tones are chosen from the list (Gentle Wake, Classic Urgent Alarm,
Chime Bells, Rising Tone…). The slider holds that alarm's volume. The note on
screen says the level may stay tied to system volume without Critical Alert
entitlement — so a silenced phone doesn't surprise anyone.

## Repeat days

![Repeat](screenshots/iphone/06-tekrar.png)

With **Repeat** off, the alarm fires once. With it on, the selected days are
highlighted and the alarm fires only on those days.

## Weekly sleep schedule

![Weekly sleep schedule](screenshots/iphone/07-uyku-programi.png)

Separate **Sleep** and **Wake** times for each of the seven days. Each row has
its own toggle: when off, that day gets a silent informational notification
instead of a ringing alarm. This table is independent of the alarm list.

## Alarm groups

| Group list | Group detail |
|---|---|
| ![Groups](screenshots/iphone/08-gruplar.png) | ![Group detail](screenshots/iphone/09-grup-detay.png) |

A group lets you manage one morning's alarms as a single thing. The detail
screen offers:

- **Status** and **Alarm count** — the summary.
- **Add existing alarm / Create new alarm** — two ways to fill the group.
- **Skip days** — pick a start and end date, tap **Skip this group**, and no
  alarm in the group fires in that range. This is how a holiday is planned.
- **Alarms** — the members; tap one to open its detail.

## When an alarm rings

| Ringing | More |
|---|---|
| ![Ringing](screenshots/iphone/15-calma.png) | ![Group dismiss](screenshots/iphone/16-grup-sustur.png) |

Three choices:

- **Stop alarm** — stops only the alarm that is ringing.
- **Snooze** — rings again after the alarm's snooze interval.
- **More** — the bulk dismiss options:
  - **Dismiss this group's alarms for today** — the rest of the group is
    cancelled for today only; tomorrow is untouched.
  - **Dismiss alarms in the next 3 hours** — group-independent, clears what is
    close.
  - **Dismiss all of today's alarms** — clears the rest of the day.

Every dismissal is **for today only**. The alarms themselves are neither
deleted nor turned off.

## Widgets

Long-press the home screen → **+** → **Alarmo** to add one of three widgets.

| Next alarm (small) | Group strip (medium) | Alarm list (large) |
|---|---|---|
| ![Next alarm](screenshots/iphone/17-widget-galeri.png) | ![Group strip](screenshots/iphone/18-widget-2.png) | ![Alarm list](screenshots/iphone/19-widget-3.png) |

- **Next alarm** — the next alarm's time, its group, and how many are left
  today.
- **Group strip** — the group's next alarm plus the remaining times and a
  "silent after that" line.
- **Alarm list** — everything still ahead today, with group names.

On the home screen, with real data:

![Widgets on the home screen](screenshots/iphone/20-widget-home.png)

Widget data comes from a daily summary shared through an App Group; the widget
extension never touches the SwiftData store. Tapping a widget opens the
matching screen in the app.

Once an alarm has fired, the small widget swaps its face for an **I'm awake**
button: tapping it opens the app and silences the rest of that group — the same
result as dismissing the ringing alarm from your wrist.

## Dark appearance

Every screen supports dark mode. **Settings → Appearance** follows the system
or takes a manual choice.

| Appearance setting | Alarms | Calendar | Group detail |
|---|---|---|---|
| ![Appearance](screenshots/iphone/26-gorunum.png) | ![Dark alarms](screenshots/iphone/27-koyu-alarmlar.png) | ![Dark calendar](screenshots/iphone/28-koyu-takvim.png) | ![Dark group](screenshots/iphone/29-koyu-grup-detay.png) |

## Apple Watch

| Ringing | Group dismiss | On the wrist |
|---|---|---|
| ![Watch ringing](screenshots/watch/01-calma.png) | ![Watch group dismiss](screenshots/watch/02-grup-sustur.png) | ![Watch wrist](screenshots/watch/03-bilek.png) |

The Watch app runs independently of the phone. Dismiss, snooze, or silence the
whole group from the wrist. With HealthKit permission and **Automatic wake
prompt** enabled, the Watch asks "are you awake?" inside the wake window — no
alarm is dismissed until you confirm.

## Settings and permissions

| Settings | Permissions | User guide |
|---|---|---|
| ![Settings](screenshots/iphone/10-ayarlar.png) | ![Permissions](screenshots/iphone/11-izinler.png) | ![Guide](screenshots/iphone/12-kilavuz.png) |

- **Language / Appearance** — follow the system or choose.
- **Automatic wake prompt** — HealthKit-based wake estimation; off means the
  Watch never asks.
- **Calendar suggestions** — offers to skip days your system calendar marks as
  time off. **Off** by default.
- **Permissions** — notification, Health and Calendar state read from the
  system; tapping a row goes to system Settings.
- **User Guide** — opens [`KULLANIM.md`](../KULLANIM.md) inside the app.
- **About** — version, release notes, and **Show intro again**.

Tapping the version number opens the release notes, written for end users.

![Release notes](screenshots/iphone/25-surum-notlari.png)
