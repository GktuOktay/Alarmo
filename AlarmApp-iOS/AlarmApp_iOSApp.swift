import SwiftUI
import SwiftData
import UserNotifications
import AlarmAppCore

/// The app's single `ModelContainer`, reachable from `AppDelegate` where SwiftUI's
/// environment isn't available. Optional rather than implicitly unwrapped: notification
/// callbacks can in principle arrive before `App.init` has finished, and an alarm must
/// never crash the process on the way to ringing.
enum AppModelStore {
    private(set) nonisolated(unsafe) static var container: ModelContainer?

    static func register(_ container: ModelContainer) {
        self.container = container
    }
}

@main
struct AlarmApp_iOSApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    @State private var preferences = AppPreferences()
    @StateObject private var ringing = RingingPresenter.shared
    private let container: ModelContainer

    init() {
        do {
            container = try ModelContainerFactory.makeOnDisk()
            AppModelStore.register(container)
        } catch {
            fatalError("SwiftData container oluşturulamadı: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView(preferences: preferences)
                .environmentObject(ringing)
                .fullScreenCover(item: $ringing.session) { session in
                    AlarmRingingView(session: session) {
                        ringing.dismiss()
                    }
                    .modelContainer(container)
                }
                .task {
                    WatchSyncBootstrap.shared.start(container: container)
                    // Before the permission prompts, not after. Everything below
                    // can block on a system alert the user may never answer, and
                    // the widget would then be left rendering yesterday.
                    await WatchSyncBootstrap.shared.pushTodayContext()

                    let scheduler = HybridAlarmScheduler()
                    await scheduler.prepareCategories()
                    do {
                        _ = try await scheduler.requestAuthorization()
                    } catch {
                        AppLog.error(.notifications, "requestAuthorization failed", error: error)
                    }

                    // `autoWakePromptEnabled` defaults to true without ever flipping through
                    // its didSet, so HealthKit was never actually prompted for on first
                    // launch — the app never appears under Settings ▸ Health as a result.
                    if preferences.autoWakePromptEnabled {
                        await preferences.requestHealthKitSleepAccessIfNeeded()
                    }

                    let repo = SwiftDataAlarmRepository(modelContainer: container)
                    do {
                        _ = try await repo.purgeExpiredExceptions(asOf: Date())
                    } catch {
                        AppLog.error(.swiftdata, "purgeExpiredExceptions failed", error: error)
                    }
                    let newSchedules: [AlarmSchedule]
                    do {
                        newSchedules = try await repo.extendOpenEndedSchedules(
                            horizonDays: AlarmHorizon.notificationDays,
                            calendar: .autoupdatingCurrent,
                            now: Date()
                        )
                    } catch {
                        AppLog.error(.swiftdata, "extendOpenEndedSchedules failed", error: error)
                        newSchedules = []
                    }
                    await scheduler.scheduleAll(newSchedules)
                    await WatchSyncBootstrap.shared.pushTodayContext()
                }
        }
        .modelContainer(container)
        .onChange(of: scenePhase) { _, phase in
            // Leaving the app is the moment its state is final for a while, and
            // the moment the user is most likely to look at the home screen.
            guard phase == .background else { return }
            Task { await WatchSyncBootstrap.shared.pushTodayContext() }
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        // App is already in the foreground: present the full-screen ringing UI immediately
        // instead of waiting for the user to tap the banner, so it feels like a real alarm.
        let info = notification.request.content.userInfo
        guard let instanceString = info["instanceId"] as? String,
              let instanceId = UUID(uuidString: instanceString),
              let alarmIdString = info["alarmId"] as? String,
              let alarmId = UUID(uuidString: alarmIdString),
              let container = AppModelStore.container
        else {
            return [.banner, .sound, .list]
        }

        let title = notification.request.content.title
        let session = await MainActor.run {
            RingingPresenter.makeSession(
                container: container,
                alarmId: alarmId,
                instanceId: instanceId,
                fallbackTitle: title
            )
        }
        await MainActor.run {
            RingingPresenter.shared.present(session)
        }
        return []
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let info = response.notification.request.content.userInfo
        guard let instanceString = info["instanceId"] as? String,
              let instanceId = UUID(uuidString: instanceString)
        else { return }

        let alarmId: UUID? = {
            if let s = info["alarmId"] as? String { return UUID(uuidString: s) }
            return nil
        }()

        guard let container = AppModelStore.container else { return }
        let actions = await AlarmActions(container: container)
        let title = response.notification.request.content.title

        switch response.actionIdentifier {
        case UNNotificationDefaultActionIdentifier:
            guard let alarmId else { return }
            let session = await MainActor.run {
                RingingPresenter.makeSession(
                    container: container,
                    alarmId: alarmId,
                    instanceId: instanceId,
                    fallbackTitle: title
                )
            }
            await MainActor.run {
                RingingPresenter.shared.present(session)
            }

        case AlarmNotificationAction.stopToday:
            guard let alarmId else { return }
            do {
                try await actions.dismiss(alarmId: alarmId, instanceId: instanceId)
            } catch {
                AppLog.error(.wake, "notification dismiss failed", error: error)
            }

        case AlarmNotificationAction.snooze:
            guard let alarmId else { return }
            do {
                try await actions.snooze(alarmId: alarmId, instanceId: instanceId, title: title)
            } catch {
                AppLog.error(.wake, "notification snooze failed", error: error)
            }

        default:
            break
        }
    }
}
