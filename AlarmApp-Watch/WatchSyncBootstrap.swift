import Foundation
import SwiftData
import AlarmAppCore

/// Boots WatchConnectivity and applies incoming sync on watchOS.
@MainActor
final class WatchSyncBootstrap {
    static let shared = WatchSyncBootstrap()

    private var listenTask: Task<Void, Never>?
    private var container: ModelContainer?

    func start(container: ModelContainer) {
        self.container = container
        let connectivity = WCSessionWatchConnectivityService.shared
        connectivity.activate()

        listenTask?.cancel()
        listenTask = Task {
            let repo = SwiftDataAlarmRepository(modelContainer: container)
            let scheduler = LocalNotificationScheduler()
            for await message in connectivity.incomingMessages {
                await Self.applyIncoming(
                    message,
                    repository: repo,
                    scheduler: scheduler
                )
            }
        }
    }

    func send(_ message: WatchMessage) {
        Task {
            // Local cancel already applied; queue-until-activated avoids dropping peer sync.
            do {
                try await WCSessionWatchConnectivityService.shared.send(message)
            } catch WatchConnectivityError.unsupported {
                // Simulator / host without WCSession — nothing to deliver.
            } catch {
                AppLog.error(.wcsession, "Watch WatchSyncBootstrap send failed", error: error)
            }
        }
    }

    private static let autoWakePromptEnabledKey = "app.autoWakePromptEnabled"

    private static func applyIncoming(
        _ message: WatchMessage,
        repository: SwiftDataAlarmRepository,
        scheduler: LocalNotificationScheduler
    ) async {
        if case .todayContextUpdate(let context) = message {
            UserDefaults.standard.set(
                context.autoWakeDetectionEnabled,
                forKey: autoWakePromptEnabledKey
            )
            await MainActor.run {
                WakeDetectionCoordinator.shared.updateTodayContext(context)
            }
        }

        do {
            let effects = try await WatchMessageSyncApplier.apply(
                message,
                repository: repository
            )
            await scheduler.cancelPending(instanceIds: effects.cancelledInstanceIds)

            await scheduler.scheduleAll(effects.newSchedules)

            await MainActor.run {
                if let session = WatchRingingPresenter.shared.session,
                   effects.cancelledInstanceIds.contains(session.instanceId) {
                    WatchRingingPresenter.shared.dismiss()
                }
                if let candidate = effects.ringingCandidate,
                   WatchRingingPresenter.shared.session == nil {
                    WatchRingingPresenter.shared.present(
                        WatchRingingSession(
                            alarmId: candidate.alarmId,
                            instanceId: candidate.instanceId,
                            groupId: candidate.groupId,
                            title: candidate.title,
                            timeText: candidate.timeText,
                            snoozeEnabled: candidate.snoozeEnabled
                        )
                    )
                }
            }
        } catch {
            AppLog.error(.wcsession, "Watch applyIncoming failed", error: error)
        }
    }
}
