import Foundation
import SwiftData
import WidgetKit
import AlarmoCore

/// Boots WatchConnectivity, applies incoming sync, and pushes today context (iPhone).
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
            let scheduler = HybridAlarmScheduler()
            for await message in connectivity.incomingMessages {
                await Self.applyIncoming(
                    message,
                    repository: repo,
                    scheduler: scheduler
                )
            }
        }
    }

    func pushTodayContext() async {
        guard let container else { return }
        let repo = SwiftDataAlarmRepository(modelContainer: container)
        guard var context = try? await repo.todayContext() else {
            AppLog.error(.wcsession, "pushTodayContext: todayContext failed")
            return
        }
        context.autoWakeDetectionEnabled = Self.autoWakeDetectionEnabledFromDefaults()
        // Snapshot first, reload second — the widget reads the App Group the
        // moment it is asked to refresh, so a reload before the write would
        // render the previous day's state.
        let changed = SharedTodayContextStore.writeIfChanged(context, appGroupId: AppGroup.identifier)
        if changed {
            WidgetCenter.shared.reloadAllTimelines()
        }
        do {
            try await WCSessionWatchConnectivityService.shared.send(.todayContextUpdate(context))
        } catch WatchConnectivityError.unsupported {
            // Host without WCSession.
        } catch {
            AppLog.error(.wcsession, "pushTodayContext send failed", error: error)
        }
    }

    private static func autoWakeDetectionEnabledFromDefaults() -> Bool {
        let key = AppPreferences.autoWakePromptEnabledKey
        if UserDefaults.standard.object(forKey: key) == nil {
            return true
        }
        return UserDefaults.standard.bool(forKey: key)
    }

    func send(_ message: WatchMessage) {
        Task {
            do {
                try await WCSessionWatchConnectivityService.shared.send(message)
            } catch WatchConnectivityError.unsupported {
                // Host without WCSession.
            } catch {
                AppLog.error(.wcsession, "iOS WatchSyncBootstrap send failed", error: error)
            }
        }
    }

    private static func applyIncoming(
        _ message: WatchMessage,
        repository: SwiftDataAlarmRepository,
        scheduler: some NotificationScheduling
    ) async {
        do {
            let effects = try await WatchMessageSyncApplier.apply(
                message,
                repository: repository
            )
            await scheduler.cancelPending(instanceIds: effects.cancelledInstanceIds)

            await scheduler.scheduleAll(effects.newSchedules)

            await MainActor.run {
                if let session = RingingPresenter.shared.session,
                   effects.cancelledInstanceIds.contains(session.instanceId) {
                    RingingPresenter.shared.dismiss()
                }
            }
        } catch {
            AppLog.error(.wcsession, "iOS applyIncoming failed", error: error)
        }
    }
}
