import SwiftUI
import SwiftData
import UserNotifications
import AppIntents
import FirebaseCore
import FirebaseCrashlytics
import AlarmoCore
import AlarmoIntents

/// The app's single `ModelContainer`, reachable from `AppDelegate` where SwiftUI's
/// environment isn't available. Optional rather than implicitly unwrapped: notification
/// callbacks can in principle arrive before `App.init` has finished, and an alarm must
/// never crash the process on the way to ringing.
actor AppModelStore {
    static let shared = AppModelStore()
    private(set) var container: ModelContainer?

    private init() {}

    func register(_ container: ModelContainer) {
        self.container = container
    }
}

@main
struct Alarmo_iOSApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    @State private var preferences = AppPreferences()
    @State private var ringing = RingingPresenter.shared
    private let container: ModelContainer

    init() {
        do {
            // CloudKit simulator'da iCloud hesabı yoksa SIGTRAP ile crash olur
            // (Swift error fırlatmaz). Simulator ve macCatalyst'te direkt local store kullan.
            #if targetEnvironment(simulator) || targetEnvironment(macCatalyst)
            container = try ModelContainerFactory.makeOnDisk()
            #else
            do {
                container = try ModelContainerFactory.makeCloudKit()
            } catch {
                AppLog.error(.swiftdata, "CloudKit container başlatılamadı, local'e düşülüyor", error: error)
                container = try ModelContainerFactory.makeOnDisk()
            }
            #endif
            let c = container
            Task {
                await AppModelStore.shared.register(c)
                await AlarmIntentContext.shared.register(c)
            }
        } catch {
            fatalError("SwiftData container oluşturulamadı: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView(preferences: preferences)
                .tint(AlarmColors.warn)
                .environment(ringing)
                .fullScreenCover(item: Bindable(ringing).session) { session in
                    AlarmRingingView(session: session) {
                        ringing.dismiss()
                    }
                    .modelContainer(container)
                }
                .task {

                    Task { AlarmoShortcuts.updateAppShortcutParameters() }
                    WatchSyncBootstrap.shared.start(container: container)

                    // HealthKit izni kullanıcı onayına bağlı, bloke etmemeli
                    if preferences.autoWakePromptEnabled {
                        Task { await preferences.requestHealthKitSleepAccessIfNeeded() }
                    }

                    // DB + bildirim işlemleri main actor'u bloke etmesin;
                    // userInitiated önceliğiyle arka planda çalışır.
                    let c = container
                    Task(priority: .userInitiated) {
                        let scheduler = HybridAlarmScheduler()
                        let repo = SwiftDataAlarmRepository(modelContainer: c)

                        async let _ = scheduler.prepareCategories()
                        async let authResult: Void = {
                            do { _ = try await scheduler.requestAuthorization() } catch {
                                AppLog.error(.notifications, "requestAuthorization failed", error: error)
                                Crashlytics.crashlytics().record(error: error)
                            }
                        }()
                        async let purgeResult: Void = {
                            do { _ = try await repo.purgeExpiredExceptions(asOf: Date()) } catch {
                                AppLog.error(.swiftdata, "purgeExpiredExceptions failed", error: error)
                                Crashlytics.crashlytics().record(error: error)
                            }
                        }()
                        _ = await (authResult, purgeResult)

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
                        // Tek pushTodayContext — tüm durum finalize olduktan sonra
                        await WatchSyncBootstrap.shared.pushTodayContext()
                    }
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
        FirebaseBootstrap.configure()
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        guard let container = await AppModelStore.shared.container else {
            return [.banner, .sound, .list]
        }

        let info = notification.request.content.userInfo
        let title = notification.request.content.title

        // Local-notification path: instanceId + alarmId are stored in userInfo.
        if let instanceString = info["instanceId"] as? String,
           let instanceId = UUID(uuidString: instanceString),
           let alarmIdString = info["alarmId"] as? String,
           let alarmId = UUID(uuidString: alarmIdString) {
            let session = await MainActor.run {
                RingingPresenter.makeSession(
                    container: container,
                    alarmId: alarmId,
                    instanceId: instanceId,
                    fallbackTitle: title
                )
            }
            await MainActor.run { RingingPresenter.shared.present(session) }
            return []
        }

        // AlarmKit path (iOS 26): the alarm is identified by the notification request
        // identifier, which equals the instanceId UUID we passed to AlarmManager.schedule.
        // If the identifier is a UUID it is always an AlarmKit alarm — return [] even when
        // the SwiftData lookup fails so we never accidentally fall back to a banner.
        // AlarmKit's own native full-screen UI handles the display in that case.
        if let instanceId = UUID(uuidString: notification.request.identifier) {
            let session = await MainActor.run {
                RingingPresenter.makeSessionFromInstanceId(
                    container: container,
                    instanceId: instanceId,
                    fallbackTitle: title
                )
            }
            if let session {
                await MainActor.run { RingingPresenter.shared.present(session) }
            }
            return []
        }

        return [.banner, .sound, .list]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        guard let container = await AppModelStore.shared.container else { return }

        let info = response.notification.request.content.userInfo
        let title = response.notification.request.content.title

        // Resolve instanceId: local notifications embed it in userInfo;
        // AlarmKit uses the notification request identifier (= instanceId UUID).
        let instanceId: UUID?
        let alarmId: UUID?

        if let s = info["instanceId"] as? String, let id = UUID(uuidString: s) {
            instanceId = id
            alarmId = info["alarmId"].flatMap { ($0 as? String).flatMap(UUID.init(uuidString:)) }
        } else if let id = UUID(uuidString: response.notification.request.identifier) {
            // AlarmKit alarm — look up alarmId from the instance in SwiftData.
            instanceId = id
            let context = ModelContext(container)
            let fetched = try? context.fetch(FetchDescriptor<AlarmInstance>())
            alarmId = fetched?.first(where: { $0.id == id })?.alarm?.id
        } else {
            return
        }

        guard let instanceId else { return }
        let actions = AlarmActions(container: container)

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
            await MainActor.run { RingingPresenter.shared.present(session) }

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
            // AlarmKit secondary (custom) button: foreground the app and show the
            // ringing view so the user can pick an action from the in-app UI.
            // The exact identifier AlarmKit sends for a .custom button depends on
            // the OS; showing the ringing view is the safe fallback.
            guard let alarmId else { return }
            let session = await MainActor.run {
                RingingPresenter.makeSession(
                    container: container,
                    alarmId: alarmId,
                    instanceId: instanceId,
                    fallbackTitle: title
                )
            }
            await MainActor.run { RingingPresenter.shared.present(session) }
        }
    }
}
