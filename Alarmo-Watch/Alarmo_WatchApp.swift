import SwiftUI
import SwiftData
import AlarmoCore

@main
struct Alarmo_WatchApp: App {
    private let container: ModelContainer
    @StateObject private var ringing = WatchRingingPresenter.shared
    @StateObject private var wakeDetection = WakeDetectionCoordinator.shared

    init() {
        do {
            container = try ModelContainerFactory.makeOnDisk()
        } catch {
            fatalError("SwiftData container oluşturulamadı: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                WatchRootContent(
                    ringingSession: ringing.session,
                    wakePrompt: wakeDetection.promptContext,
                    onDismissRinging: { ringing.dismiss() },
                    onClearWakePrompt: { wakeDetection.clearPrompt() }
                )
            }
            .modelContainer(container)
            .environmentObject(ringing)
            .environmentObject(wakeDetection)
            .task {
                #if DEBUG
                // App Store ekran görüntüsü çekimi için: Watch tek başına
                // çalışırken telefondan senkron gelmediğinden çalar ekranı hiç
                // görünmez. Yalnızca şununla açıldığında devreye girer ve
                // Release derlemesinde hiç derlenmez:
                //
                //   xcrun simctl launch <udid> \
                //       com.gktuoktay.AlarmApp.watchkitapp -AlarmoDemoRinging YES
                if UserDefaults.standard.bool(forKey: "AlarmoDemoRinging") {
                    ringing.present(
                        WatchRingingSession(
                            alarmId: UUID(),
                            instanceId: UUID(),
                            groupId: UUID(),
                            title: "Kalk",
                            // watchOS'ta durum çubuğu saati sabitlenemiyor
                            // (simctl status_bar override desteklenmiyor), o yüzden
                            // demo alarmı çekim saatine eşitlenir: ekranda çalan
                            // alarmın saati ile saatin saati aynı görünsün.
                            timeText: "08:42",
                            snoozeEnabled: true
                        )
                    )
                }

                // Uyanma sorusu normalde HealthKit uyku analizine ve gerçek harekete
                // bağlı; simülatörde tetiklenemez. Ekran görüntüsü çekimi için:
                //
                //   xcrun simctl launch <udid> \
                //       com.gktuoktay.AlarmApp.watchkitapp -AlarmoDemoWakePrompt YES
                if UserDefaults.standard.bool(forKey: "AlarmoDemoWakePrompt") {
                    wakeDetection.presentForPreview(
                        WakeDetectionCoordinator.WakePromptContext(
                            wakeAlarmId: UUID(),
                            groupId: UUID(),
                            title: "Kalk",
                            offeredAt: Date()
                        )
                    )
                }
                #endif

                WatchSyncBootstrap.shared.start(container: container)
                let enabled = UserDefaults.standard.object(forKey: "app.autoWakePromptEnabled") as? Bool ?? true
                wakeDetection.start(container: container, isEnabled: enabled)
            }
        }
    }
}

/// Separates observation from view switching so property-wrapper type-check stays clear.
private struct WatchRootContent: View {
    let ringingSession: WatchRingingSession?
    let wakePrompt: WakeDetectionCoordinator.WakePromptContext?
    let onDismissRinging: () -> Void
    let onClearWakePrompt: () -> Void

    var body: some View {
        Group {
            if let session = ringingSession {
                AlarmRingingView(session: session, onFinished: onDismissRinging)
            } else if let prompt = wakePrompt {
                WakePromptView(context: prompt, onFinished: onClearWakePrompt)
            } else {
                WatchHomeView()
            }
        }
    }
}

@MainActor
final class WatchRingingPresenter: ObservableObject {
    static let shared = WatchRingingPresenter()

    @Published var session: WatchRingingSession?

    func present(_ session: WatchRingingSession) {
        self.session = session
    }

    func dismiss() {
        session = nil
    }
}

struct WatchHomeView: View {
    var body: some View {
        VStack(spacing: 10) {
            Text("Alarmo")
                .font(.headline)
            Text("watch.groups_hint")
                .font(.caption2)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding()
        .navigationTitle("Alarm")
    }
}

#Preview {
    WatchHomeView()
}
