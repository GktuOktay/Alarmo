import Foundation
import SwiftData
import AlarmoCore

/// Notification copy for alarm schedules on watchOS. Mirrors the iPhone helper so both
/// sides of a synced alarm read the same.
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

    /// Schedules every future schedule, logging rather than throwing so one bad row can
    /// never abort the rest.
    func scheduleAll(_ schedules: [AlarmSchedule], now: Date = Date()) async {
        for schedule in schedules where schedule.fireDate > now {
            do {
                try await self.schedule(schedule)
            } catch {
                AppLog.error(.notifications, "watch schedule failed", error: error)
            }
        }
    }
}

/// Use-case layer for watch-side alarm actions: persist, reconcile local notifications,
/// then tell the iPhone. The phone owns `todayContext`, so nothing is pushed from here.
/// Watch-side peer channel, behind a protocol so the actions can be tested without WCSession.
@MainActor
protocol WatchPeerSync {
    func send(_ message: WatchMessage)
}

extension WatchSyncBootstrap: WatchPeerSync {}

@MainActor
struct WatchAlarmActions {
    let repository: SwiftDataAlarmRepository
    private let scheduler: any NotificationScheduling
    private let sync: any WatchPeerSync

    /// `sync` defaults to `nil` rather than to `WatchSyncBootstrap.shared` directly:
    /// a default argument expression is evaluated in the caller's context, which does
    /// not inherit this initialiser's main-actor isolation. Resolving it in the body
    /// keeps the main-actor access inside the actor.
    init(
        repository: SwiftDataAlarmRepository,
        scheduler: any NotificationScheduling = LocalNotificationScheduler(),
        sync: (any WatchPeerSync)? = nil
    ) {
        self.repository = repository
        self.scheduler = scheduler
        self.sync = sync ?? WatchSyncBootstrap.shared
    }

    init(container: ModelContainer) {
        self.init(repository: SwiftDataAlarmRepository(modelContainer: container))
    }

    func dismiss(alarmId: UUID, instanceId: UUID, now: Date = Date()) async throws {
        let cancelled = try await repository.dismissAlarm(
            alarmId: alarmId,
            instanceId: instanceId,
            now: now
        )
        await scheduler.cancelPending(instanceIds: cancelled)
        sync.send(.dismissApplied(alarmId: alarmId, instanceId: instanceId))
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
            .snoozeApplied(alarmId: alarmId, instanceId: instanceId, fireDate: schedule.fireDate)
        )
        return schedule
    }

    func cancel(scope: BulkCancelScope, reason: CancelReason, now: Date = Date()) async throws {
        let cancelled = try await repository.cancel(scope: scope, reason: reason, now: now)
        await scheduler.cancelPending(instanceIds: cancelled)
        sync.send(.bulkCancelApplied(scope: scope, timestamp: now))
    }
}
