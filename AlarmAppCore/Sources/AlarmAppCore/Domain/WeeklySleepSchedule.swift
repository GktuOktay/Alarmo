import Foundation

/// One weekday's row in the per-day sleep/wake schedule table. `sleepTime`/`wakeTime`
/// are nil until the user sets that day's entry for the first time.
public struct WeeklyScheduleEntry: Identifiable, Sendable, Equatable {
    public var id: Weekday { day }
    public let day: Weekday
    public var sleepTime: ClockTime?
    public var sleepReminderEnabled: Bool
    public var wakeTime: ClockTime?
    public var wakeReminderEnabled: Bool

    public init(
        day: Weekday,
        sleepTime: ClockTime? = nil,
        sleepReminderEnabled: Bool = false,
        wakeTime: ClockTime? = nil,
        wakeReminderEnabled: Bool = false
    ) {
        self.day = day
        self.sleepTime = sleepTime
        self.sleepReminderEnabled = sleepReminderEnabled
        self.wakeTime = wakeTime
        self.wakeReminderEnabled = wakeReminderEnabled
    }
}

/// Builds the 7-row (Monday…Sunday) schedule table from the flat set of
/// weekly-schedule `Alarm` rows (`weeklyScheduleDay != nil`) stored by the repository.
public enum WeeklySleepSchedule {
    public static func build(from alarms: [WeeklyScheduleAlarmSnapshot]) -> [WeeklyScheduleEntry] {
        Weekday.allCases.sorted { $0.rawValue < $1.rawValue }.map { day in
            var entry = WeeklyScheduleEntry(day: day)
            for alarm in alarms where alarm.day == day {
                switch alarm.kind {
                case .sleep:
                    entry.sleepTime = alarm.time
                    entry.sleepReminderEnabled = alarm.isReminderEnabled
                case .wake:
                    entry.wakeTime = alarm.time
                    entry.wakeReminderEnabled = alarm.isReminderEnabled
                }
            }
            return entry
        }
    }
}

/// A SwiftData-free snapshot of one weekly-schedule `Alarm` row, so this module
/// stays free of SwiftData imports/model access.
public struct WeeklyScheduleAlarmSnapshot: Sendable {
    public let day: Weekday
    public let kind: WeeklyScheduleKind
    public let time: ClockTime
    public let isReminderEnabled: Bool

    public init(day: Weekday, kind: WeeklyScheduleKind, time: ClockTime, isReminderEnabled: Bool) {
        self.day = day
        self.kind = kind
        self.time = time
        self.isReminderEnabled = isReminderEnabled
    }
}
