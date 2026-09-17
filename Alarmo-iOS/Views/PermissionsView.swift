import SwiftUI
import HealthKit
import EventKit
import UserNotifications
import AlarmoCore

/// Read-only overview of every system permission the app depends on. Each row
/// shows a non-interactive switch reflecting the current OS-level status.
/// - If the permission is `.notDetermined` the row taps request it in-place.
/// - If the permission is `.denied` the row opens the app's Settings page
///   (where the row is guaranteed to appear because the system already recorded
///   the user's previous decision).
struct PermissionsView: View {
    @State private var notificationStatus: UNAuthorizationStatus = .notDetermined
    @State private var healthGranted = false
    @State private var calendarStatus: EKAuthorizationStatus = .notDetermined

    var body: some View {
        List {
            Section {
                permissionRow(
                    titleKey: "permissions.notifications",
                    systemImage: "bell.badge.fill",
                    granted: notificationStatus == .authorized
                        || notificationStatus == .provisional
                        || notificationStatus == .ephemeral
                ) {
                    await handleNotificationTap()
                }

                permissionRow(
                    titleKey: "permissions.health",
                    systemImage: "heart.fill",
                    granted: healthGranted
                ) {
                    await handleHealthTap()
                }

                permissionRow(
                    titleKey: "permissions.calendar",
                    systemImage: "calendar",
                    granted: calendarStatus == .fullAccess
                ) {
                    await handleCalendarTap()
                }
            } footer: {
                Text("permissions.footer")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("permissions.title")
        .task { await refreshAll() }
    }

    @ViewBuilder
    private func permissionRow(
        titleKey: LocalizedStringKey,
        systemImage: String,
        granted: Bool,
        onTap: @escaping () async -> Void
    ) -> some View {
        Button {
            Task { await onTap() }
        } label: {
            HStack {
                Label {
                    Text(titleKey)
                        .foregroundStyle(.primary)
                } icon: {
                    Image(systemName: systemImage)
                        .foregroundStyle(granted ? AlarmColors.success : AlarmColors.danger)
                }
                Spacer()
                Text(granted ? "permissions.granted" : "permissions.denied")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Toggle("", isOn: .constant(granted))
                    .labelsHidden()
                    .disabled(true)
                    .tint(AlarmColors.success)
            }
        }
    }

    // MARK: – Tap handlers

    private func handleNotificationTap() async {
        switch notificationStatus {
        case .notDetermined:
            let granted = (try? await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])) ?? false
            notificationStatus = granted ? .authorized : .denied
        default:
            openSettings()
        }
    }

    private func handleHealthTap() async {
        guard HKHealthStore.isHealthDataAvailable(),
              let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)
        else { return }

        let store = HKHealthStore()
        let alreadyRequested = await healthAuthorizationRequested(store: store, sleepType: sleepType)
        if alreadyRequested {
            openSettings()
        } else {
            try? await store.requestAuthorization(toShare: [], read: [sleepType])
            healthGranted = await healthAuthorizationRequested(store: store, sleepType: sleepType)
        }
    }

    /// HealthKit read izninin daha önce sorulup sorulmadığını döner.
    /// `.unnecessary` = izin zaten verilmiş ya da daha önce sorulmuş.
    private func healthAuthorizationRequested(store: HKHealthStore, sleepType: HKObjectType) async -> Bool {
        await withCheckedContinuation { continuation in
            store.getRequestStatusForAuthorization(toShare: [], read: [sleepType]) { status, _ in
                continuation.resume(returning: status == .unnecessary)
            }
        }
    }

    private func handleCalendarTap() async {
        switch calendarStatus {
        case .notDetermined:
            let granted = (try? await EKEventStore().requestFullAccessToEvents()) ?? false
            calendarStatus = granted ? .fullAccess : .denied
        default:
            openSettings()
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    // MARK: – Status refresh

    private func refreshAll() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationStatus = settings.authorizationStatus

        if HKHealthStore.isHealthDataAvailable(),
           let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) {
            let store = HKHealthStore()
            healthGranted = await healthAuthorizationRequested(store: store, sleepType: sleepType)
        }

        calendarStatus = EKEventStore.authorizationStatus(for: .event)
    }
}

#Preview {
    NavigationStack {
        PermissionsView()
    }
}
