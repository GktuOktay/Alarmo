import Foundation
import SwiftData
import AlarmoCore
import FirebaseCrashlytics

/// Notification copy for alarm schedules. Kept in one place so every entry point
/// (launch backfill, notification actions, ringing screen, watch sync) produces
/// identical text.
enum AlarmNotificationText {
    static func timeText(for date: Date, calendar: Calendar = .autoupdatingCurrent) -> String {
        String(
            format: "%02d:%02d",
            calendar.component(.hour, from: date),
            calendar.component(.minute, from: date)
        )
    }

    static var fallbackTitle: String {
        String(localized: "calendar.alarm_fallback")
    }

    static func body(for date: Date, calendar: Calendar = .autoupdatingCurrent) -> String {
        String(format: String(localized: "notif.alarm_body"), timeText(for: date, calendar: calendar))
    }
}

extension NotificationScheduling {
    /// Schedules `schedule` with the standard copy, honouring its quiet-reminder flag.
    /// `title` overrides the generic fallback when the caller knows the alarm's name.
    func schedule(_ schedule: AlarmSchedule, title: String? = nil) async throws {
        let resolvedTitle = title ?? AlarmNotificationText.fallbackTitle
        let body = AlarmNotificationText.body(for: schedule.fireDate)
        if schedule.isReminderEnabled {
            try await self.schedule(
                instanceId: schedule.instanceId,
                alarmId: schedule.alarmId,
                fireDate: schedule.fireDate,
                title: resolvedTitle,
                body: body,
                soundId: schedule.soundId,
                soundVolume: schedule.soundVolume
            )
        } else {
            try await scheduleQuietReminder(
                instanceId: schedule.instanceId,
                alarmId: schedule.alarmId,
                fireDate: schedule.fireDate,
                title: resolvedTitle,
                body: body
            )
        }
    }

    /// Schedules every future schedule in `schedules`, logging rather than throwing so a
    /// single bad row can never abort the rest — alarms must fail safe.
    func scheduleAll(_ schedules: [AlarmSchedule], title: String? = nil, now: Date = Date()) async {
        for schedule in schedules where schedule.fireDate > now {
            do {
                try await self.schedule(schedule, title: title)
            } catch {
                AppLog.error(.notifications, "schedule failed", error: error)
            }
        }
    }
}

/// The watch-facing side of an alarm action. A protocol so `AlarmActions` can be tested
/// without a live `WCSession`.
@MainActor
protocol AlarmPeerSync {
    func send(_ message: WatchMessage)
    func pushTodayContext() async
}

extension WatchSyncBootstrap: AlarmPeerSync {}

/// Use-case layer for the three alarm actions the UI can trigger. Every path performs
/// the same three steps — persist, reconcile pending notifications, tell the watch —
/// so views never have to remember the ordering.
@MainActor
struct AlarmActions {
    private let repository: any AlarmRepository
    private let scheduler: any NotificationScheduling
    private let sync: any AlarmPeerSync

    /// `sync` defaults to `nil` rather than to `WatchSyncBootstrap.shared` directly:
    /// a default argument expression is evaluated in the caller's context, which does
    /// not inherit this initialiser's main-actor isolation. Resolving it in the body
    /// keeps the main-actor access inside the actor.
    init(
        repository: any AlarmRepository,
        scheduler: any NotificationScheduling = HybridAlarmScheduler(),
        sync: (any AlarmPeerSync)? = nil
    ) {
        self.repository = repository
        self.scheduler = scheduler
        self.sync = sync ?? WatchSyncBootstrap.shared
    }

    init(container: ModelContainer) {
        self.init(repository: SwiftDataAlarmRepository(modelContainer: container))
    }

    func dismiss(alarmId: UUID, instanceId: UUID, groupId: UUID? = nil, now: Date = Date()) async throws {
        let cancelled = try await repository.dismissAlarm(
            alarmId: alarmId,
            instanceId: instanceId,
            now: now
        )
        await scheduler.cancelPending(instanceIds: cancelled)
        sync.send(.dismissApplied(alarmId: alarmId, instanceId: instanceId))
        await sync.pushTodayContext()
        AnalyticsService.logAlarmDismissed(groupId: groupId?.uuidString)
    }

    @discardableResult
    func snooze(
        alarmId: UUID,
        instanceId: UUID,
        title: String? = nil,
        now: Date = Date()
    ) async throws -> AlarmSchedule {
        let schedule = try await repository.snoozeAlarm(
            alarmId: alarmId,
            instanceId: instanceId,
            now: now
        )
        await scheduler.cancelPending(instanceIds: [instanceId])
        try await scheduler.schedule(schedule, title: title)
        sync.send(
            .snoozeApplied(
                alarmId: alarmId,
                instanceId: instanceId,
                fireDate: schedule.fireDate
            )
        )
        await sync.pushTodayContext()
        AnalyticsService.logAlarmSnoozed()
        return schedule
    }

    func cancel(scope: BulkCancelScope, reason: CancelReason, now: Date = Date()) async throws {
        let cancelled = try await repository.cancel(scope: scope, reason: reason, now: now)
        await scheduler.cancelPending(instanceIds: cancelled)
        sync.send(.bulkCancelApplied(scope: scope, timestamp: now))
        await sync.pushTodayContext()
    }

    func cancelToday(alarmId: UUID) async throws {
        let cancelled = try await repository.cancelToday(alarmId: alarmId)
        await scheduler.cancelPending(instanceIds: cancelled)
        await sync.pushTodayContext()
        AnalyticsService.logAlarmStoppedToday()
    }

    func cancelToday(groupId: UUID) async throws {
        let cancelled = try await repository.cancelToday(groupId: groupId)
        await scheduler.cancelPending(instanceIds: cancelled)
        await sync.pushTodayContext()
    }

    func createGroup(name: String) async throws -> UUID {
        try await repository.createGroup(name: name)
    }

    func updateAlarm(
        alarmId: UUID,
        title: String,
        time: ClockTime,
        daysOfWeek: [Weekday],
        endsOn: Date?,
        soundId: String,
        soundVolume: Double,
        groupId: UUID?
    ) async throws {
        let result = try await repository.updateAlarmPattern(
            alarmId: alarmId,
            title: title,
            time: time,
            daysOfWeek: daysOfWeek,
            endsOn: endsOn,
            soundId: soundId,
            soundVolume: soundVolume,
            groupId: groupId
        )
        await scheduler.cancelPending(instanceIds: result.cancelledInstanceIds)
        let authorized = (try? await scheduler.requestAuthorization()) ?? false
        if authorized {
            await scheduler.scheduleAll(result.schedules, title: result.title)
        }
        await sync.pushTodayContext()
    }

    func bypassDays(alarmId: UUID, from startDay: Date, to endDay: Date) async throws {
        let cancelled = try await repository.bypassDays(alarmId: alarmId, from: startDay, to: endDay)
        await scheduler.cancelPending(instanceIds: cancelled)
        await sync.pushTodayContext()
    }

    func bypassDays(groupId: UUID, from startDay: Date, to endDay: Date) async throws {
        let cancelled = try await repository.bypassDays(groupId: groupId, from: startDay, to: endDay)
        await scheduler.cancelPending(instanceIds: cancelled)
        await sync.pushTodayContext()
    }

    func silenceNextHours(_ hours: Int, alarmId: UUID?, groupId: UUID?, now: Date = Date()) async throws {
        try await cancel(scope: .allNextHours(hours), reason: .nextHoursWindow, now: now)
    }

    func skipWeek(groupId: UUID, weekStart: Date) async throws {
        try await repository.skipWeek(groupId: groupId, weekStart: weekStart)
        await sync.pushTodayContext()
    }

    func deleteAlarm(id: UUID) async throws {
        let pendingIds = try await repository.deleteAlarm(id: id)
        await scheduler.cancelPending(instanceIds: pendingIds)
        await sync.pushTodayContext()
    }

    func setWakeScheduleAlarm(alarmId: UUID?) async throws {
        try await repository.setWakeScheduleAlarm(alarmId: alarmId)
    }
}
