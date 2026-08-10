import Foundation
import AlarmAppCore
@testable import AlarmApp_iOS

/// Records every scheduling call instead of touching UserNotifications / AlarmKit.
@MainActor
final class SpyScheduler: NotificationScheduling, @unchecked Sendable {
    struct Scheduled: Equatable {
        var instanceId: UUID
        var alarmId: UUID
        var fireDate: Date
        var title: String
        var body: String
        var isQuiet: Bool
    }

    private(set) var scheduled: [Scheduled] = []
    private(set) var cancelledInstanceIds: [UUID] = []
    private(set) var didPrepareCategories = false
    /// When set, the next `schedule` throws it — used to prove callers fail safe.
    var scheduleError: Error?

    func prepareCategories() async {
        didPrepareCategories = true
    }

    func requestAuthorization() async throws -> Bool { true }

    func schedule(
        instanceId: UUID,
        alarmId: UUID,
        fireDate: Date,
        title: String,
        body: String,
        soundId: String,
        soundVolume: Double
    ) async throws {
        if let scheduleError {
            self.scheduleError = nil
            throw scheduleError
        }
        scheduled.append(
            Scheduled(
                instanceId: instanceId,
                alarmId: alarmId,
                fireDate: fireDate,
                title: title,
                body: body,
                isQuiet: false
            )
        )
    }

    func scheduleQuietReminder(
        instanceId: UUID,
        alarmId: UUID,
        fireDate: Date,
        title: String,
        body: String
    ) async throws {
        scheduled.append(
            Scheduled(
                instanceId: instanceId,
                alarmId: alarmId,
                fireDate: fireDate,
                title: title,
                body: body,
                isQuiet: true
            )
        )
    }

    func cancelPending(instanceIds: [UUID]) async {
        cancelledInstanceIds.append(contentsOf: instanceIds)
    }
}

/// Captures what would have gone to the watch.
@MainActor
final class SpyPeerSync: AlarmPeerSync {
    private(set) var sent: [WatchMessage] = []
    private(set) var pushCount = 0

    func send(_ message: WatchMessage) {
        sent.append(message)
    }

    func pushTodayContext() async {
        pushCount += 1
    }
}
