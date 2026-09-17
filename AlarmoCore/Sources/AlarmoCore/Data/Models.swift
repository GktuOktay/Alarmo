import Foundation
import SwiftData

@Model
public final class AlarmGroup {
    public var id: UUID = UUID()
    public var name: String = ""
    public var isActive: Bool = true
    public var createdAt: Date = Date()
    public var updatedAt: Date = Date()

    // swiftlint:disable implicit_optional_initialization
    @Relationship(deleteRule: .nullify, inverse: \Alarm.group)
    public var alarms: [Alarm]? = nil

    @Relationship(deleteRule: .cascade, inverse: \AlarmException.group)
    public var exceptions: [AlarmException]? = nil
    // swiftlint:enable implicit_optional_initialization

    public init(
        id: UUID = UUID(),
        name: String,
        isActive: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

/// Distinguishes the two rows of a per-weekday sleep/wake schedule entry.
/// Stored as a raw string on `Alarm.weeklyScheduleKindRaw`; nil on that field
/// means the `Alarm` is a normal (non-schedule) alarm.
public enum WeeklyScheduleKind: String, Codable, Sendable, Equatable {
    case sleep
    case wake
}

@Model
public final class Alarm {
    public var id: UUID = UUID()
    public var title: String = ""
    /// Minutes from midnight — stored as Int so SwiftData can query/sort (Codable `ClockTime` is not a keypath).
    public var timeMinutes: Int = 0
    /// Stored as raw `Weekday` ints for SwiftData compatibility.
    public var daysOfWeekRaw: [Int] = []
    public var soundId: String = "default"
    public var soundVolume: Double = 1.0
    public var isActive: Bool = true
    public var snoozeEnabled: Bool = true
    public var snoozeMinutes: Int = SnoozePolicy.defaultMinutes
    public var isWakeSchedule: Bool = false
    /// Optional inclusive end date; nil = açık uçlu (horizon ile üretilir).
    public var endsOn: Date?
    public var createdAt: Date = Date()
    public var updatedAt: Date = Date()
    public var group: AlarmGroup?

    /// `Weekday.rawValue` when this `Alarm` is one row (sleep or wake) of the
    /// per-weekday sleep/wake schedule; nil for a normal, user-created alarm.
    public var weeklyScheduleDayRaw: Int?
    /// `WeeklyScheduleKind.rawValue`; paired with `weeklyScheduleDayRaw`.
    public var weeklyScheduleKindRaw: String?
    /// The schedule row's switch: true = full alarm (sound + full-screen),
    /// false = quiet/informational reminder only. Defaults true so normal
    /// alarms (which never touch this) keep today's behavior.
    public var isReminderEnabled: Bool = true

    // swiftlint:disable implicit_optional_initialization
    @Relationship(deleteRule: .cascade, inverse: \AlarmInstance.alarm)
    public var instances: [AlarmInstance]? = nil
    // swiftlint:enable implicit_optional_initialization

    public var time: ClockTime {
        get { ClockTime.from(minutesFromMidnight: timeMinutes) }
        set { timeMinutes = newValue.minutesFromMidnight }
    }

    public var daysOfWeek: [Weekday] {
        get { daysOfWeekRaw.compactMap(Weekday.init(rawValue:)) }
        set { daysOfWeekRaw = newValue.map(\.rawValue) }
    }

    public var weeklyScheduleDay: Weekday? {
        get { weeklyScheduleDayRaw.flatMap(Weekday.init(rawValue:)) }
        set { weeklyScheduleDayRaw = newValue?.rawValue }
    }

    public var weeklyScheduleKind: WeeklyScheduleKind? {
        get { weeklyScheduleKindRaw.flatMap(WeeklyScheduleKind.init(rawValue:)) }
        set { weeklyScheduleKindRaw = newValue?.rawValue }
    }

    public init(
        id: UUID = UUID(),
        title: String,
        time: ClockTime,
        daysOfWeek: [Weekday],
        soundId: String = "default",
        soundVolume: Double = 1.0,
        isActive: Bool = true,
        snoozeEnabled: Bool = true,
        snoozeMinutes: Int = SnoozePolicy.defaultMinutes,
        isWakeSchedule: Bool = false,
        endsOn: Date? = nil,
        group: AlarmGroup? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        weeklyScheduleDay: Weekday? = nil,
        weeklyScheduleKind: WeeklyScheduleKind? = nil,
        isReminderEnabled: Bool = true
    ) {
        self.id = id
        self.title = title
        self.timeMinutes = time.minutesFromMidnight
        self.daysOfWeekRaw = daysOfWeek.map(\.rawValue)
        self.soundId = soundId
        self.soundVolume = soundVolume
        self.isActive = isActive
        self.snoozeEnabled = snoozeEnabled
        self.snoozeMinutes = SnoozePolicy.clampMinutes(snoozeMinutes)
        self.isWakeSchedule = isWakeSchedule
        self.endsOn = endsOn
        self.group = group
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.weeklyScheduleDayRaw = weeklyScheduleDay?.rawValue
        self.weeklyScheduleKindRaw = weeklyScheduleKind?.rawValue
        self.isReminderEnabled = isReminderEnabled
    }
}

@Model
public final class AlarmInstance {
    public var id: UUID = UUID()
    public var alarm: Alarm?
    public var scheduledDate: Date = Date()
    public var scheduledTimeMinutes: Int = 0
    public var statusRaw: String = AlarmStatus.pending.rawValue
    public var cancelledReasonRaw: String?
    public var updatedAt: Date = Date()

    public var scheduledTime: ClockTime {
        get { ClockTime.from(minutesFromMidnight: scheduledTimeMinutes) }
        set { scheduledTimeMinutes = newValue.minutesFromMidnight }
    }

    public var status: AlarmStatus {
        get { AlarmStatus(rawValue: statusRaw) ?? .pending }
        set { statusRaw = newValue.rawValue }
    }

    public var cancelledReason: CancelReason? {
        get {
            guard let cancelledReasonRaw else { return nil }
            return CancelReason(rawValue: cancelledReasonRaw)
        }
        set { cancelledReasonRaw = newValue?.rawValue }
    }

    public init(
        id: UUID = UUID(),
        alarm: Alarm? = nil,
        scheduledDate: Date,
        scheduledTime: ClockTime,
        status: AlarmStatus = .pending,
        cancelledReason: CancelReason? = nil,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.alarm = alarm
        self.scheduledDate = scheduledDate
        self.scheduledTimeMinutes = scheduledTime.minutesFromMidnight
        self.statusRaw = status.rawValue
        self.cancelledReasonRaw = cancelledReason?.rawValue
        self.updatedAt = updatedAt
    }
}

@Model
public final class AlarmException {
    public var id: UUID = UUID()
    public var group: AlarmGroup?
    /// Optional alarm-level target (mutually exclusive with group for skip bypass).
    public var alarmId: UUID?
    public var typeRaw: String = ExceptionType.singleDay.rawValue
    public var startDate: Date = Date()
    public var endDate: Date?
    public var actionRaw: String = ExceptionAction.skip.rawValue
    public var replacementGroupId: UUID?
    public var createdAt: Date = Date()

    public var type: ExceptionType {
        get { ExceptionType(rawValue: typeRaw) ?? .singleDay }
        set { typeRaw = newValue.rawValue }
    }

    public var action: ExceptionAction {
        get { ExceptionAction(rawValue: actionRaw) ?? .skip }
        set { actionRaw = newValue.rawValue }
    }

    public init(
        id: UUID = UUID(),
        group: AlarmGroup? = nil,
        alarmId: UUID? = nil,
        type: ExceptionType,
        startDate: Date,
        endDate: Date? = nil,
        action: ExceptionAction,
        replacementGroupId: UUID? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.group = group
        self.alarmId = alarmId
        self.typeRaw = type.rawValue
        self.startDate = startDate
        self.endDate = endDate
        self.actionRaw = action.rawValue
        self.replacementGroupId = replacementGroupId
        self.createdAt = createdAt
    }
}

@Model
public final class WakeEventLog {
    public var id: UUID = UUID()
    public var groupId: UUID = UUID()
    public var detectedAt: Date = Date()
    public var sourceRaw: String = WakeSource.phoneManual.rawValue
    public var confirmed: Bool = false
    public var createdAt: Date = Date()

    public var source: WakeSource {
        get { WakeSource(rawValue: sourceRaw) ?? .phoneManual }
        set { sourceRaw = newValue.rawValue }
    }

    public init(
        id: UUID = UUID(),
        groupId: UUID,
        detectedAt: Date,
        source: WakeSource,
        confirmed: Bool,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.groupId = groupId
        self.detectedAt = detectedAt
        self.sourceRaw = source.rawValue
        self.confirmed = confirmed
        self.createdAt = createdAt
    }
}
