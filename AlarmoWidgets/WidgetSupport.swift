import SwiftUI
import WidgetKit
import AlarmAppCore

/// Shared plumbing for every Alarmo widget family.
enum WidgetSupport {
    /// Same 24h `%02d:%02d` rendering the alarm list and Watch surfaces use.
    /// Deliberately not `Date.FormatStyle`: a `ClockTime` has no date, and
    /// running it through a formatter would drag in a timezone that isn't part
    /// of the value.
    static func timeText(_ time: ClockTime) -> String {
        String(format: "%02d:%02d", time.hour, time.minute)
    }

    /// "4 alarm". Built with `String(format:)` rather than `LocalizedStringKey`
    /// interpolation so it reuses the existing `groups.alarm_count` catalog
    /// entry instead of extracting a second, near-identical key.
    static func remainingText(_ count: Int) -> String {
        String(format: String(localized: "groups.alarm_count"), count)
    }

    /// Deep link the confirm affordance opens. The cancel itself must run in the
    /// app process — the extension can neither reach the SwiftData store nor
    /// cancel the app's pending `UNNotificationRequest`s — so the widget hands
    /// the intent over rather than pretending to do the work.
    static func wakeConfirmURL(groupId: UUID) -> URL? {
        URL(string: "alarmo://wake-confirm/\(groupId.uuidString)")
    }

    static var openAppURL: URL? {
        URL(string: "alarmo://alarms")
    }

    /// Accent used for the one moment the widget asks for a tap.
    static let accent = Color(.sRGB, red: 0.961, green: 0.702, blue: 0.004, opacity: 1)
}

/// One rendered moment on the widget timeline.
struct AlarmoEntry: TimelineEntry {
    var date: Date
    var summary: TodayWidgetSummary
}

/// Reads the App Group snapshot and projects it forward.
///
/// The provider never polls: it builds one entry for now and one for each
/// remaining alarm time today, so the widget flips exactly when an alarm fires
/// instead of whenever WidgetKit happens to refresh. `pushTodayContext()` calls
/// `WidgetCenter.reloadAllTimelines()` for everything else.
struct AlarmoProvider: TimelineProvider {
    private let calendar = Calendar.autoupdatingCurrent

    func placeholder(in context: Context) -> AlarmoEntry {
        AlarmoEntry(date: Date(), summary: .preview)
    }

    func getSnapshot(in context: Context, completion: @escaping (AlarmoEntry) -> Void) {
        let now = Date()
        // The gallery preview has no App Group data to show, so it gets the
        // sample rather than an "Alarm yok" card that misrepresents the widget.
        let summary = context.isPreview
            ? .preview
            : TodayWidgetSummary.make(from: readContext(), now: now, calendar: calendar)
        completion(AlarmoEntry(date: now, summary: summary))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AlarmoEntry>) -> Void) {
        let now = Date()
        let todayContext = readContext()
        var entries = [
            AlarmoEntry(
                date: now,
                summary: TodayWidgetSummary.make(from: todayContext, now: now, calendar: calendar)
            )
        ]

        for time in upcomingDates(from: todayContext, now: now) {
            // One second past the fire time: at exactly 07:00 the 07:00 alarm is
            // still "remaining" by the `>=` rule in the summary.
            let moment = time.addingTimeInterval(1)
            entries.append(
                AlarmoEntry(
                    date: moment,
                    summary: TodayWidgetSummary.make(
                        from: todayContext,
                        now: moment,
                        calendar: calendar
                    )
                )
            )
        }

        // `.atEnd` rather than a fixed interval: after the last alarm of the day
        // nothing changes until the app pushes a new snapshot, and it will.
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func readContext() -> TodayContext? {
        SharedTodayContextStore.read(appGroupId: AppGroup.identifier)
    }

    /// Today's remaining fire moments as absolute dates, capped so a busy day
    /// can't blow past WidgetKit's entry budget.
    private func upcomingDates(from context: TodayContext?, now: Date) -> [Date] {
        let summary = TodayWidgetSummary.make(from: context, now: now, calendar: calendar)
        return summary.allRemaining.prefix(12).compactMap { item in
            calendar.date(
                bySettingHour: item.time.hour,
                minute: item.time.minute,
                second: 0,
                of: now
            )
        }
    }
}

extension TodayWidgetSummary {
    /// Sample shown in the widget gallery and in `#Preview`.
    static let preview = TodayWidgetSummary(
        state: .idle,
        groupId: UUID(),
        groupName: "Sabah",
        nextTime: ClockTime(hour: 7, minute: 0),
        groupRemaining: [
            ClockTime(hour: 7, minute: 0),
            ClockTime(hour: 7, minute: 10),
            ClockTime(hour: 7, minute: 20),
            ClockTime(hour: 7, minute: 35)
        ],
        allRemaining: [
            .init(id: UUID(), time: ClockTime(hour: 7, minute: 0), groupName: "Sabah", isNext: true),
            .init(id: UUID(), time: ClockTime(hour: 7, minute: 10), groupName: "Sabah", isNext: false),
            .init(id: UUID(), time: ClockTime(hour: 7, minute: 20), groupName: "Sabah", isNext: false),
            .init(id: UUID(), time: ClockTime(hour: 7, minute: 35), groupName: "Sabah", isNext: false),
            .init(id: UUID(), time: ClockTime(hour: 12, minute: 30), groupName: "İlaç", isNext: false),
            .init(id: UUID(), time: ClockTime(hour: 18, minute: 0), groupName: "Spor", isNext: false)
        ]
    )
}
