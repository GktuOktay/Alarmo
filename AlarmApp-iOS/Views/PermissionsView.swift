import SwiftUI
import HealthKit
import EventKit
import UserNotifications
import AlarmAppCore

/// Read-only overview of every system permission the app depends on. Each row
/// shows a non-interactive switch reflecting the current OS-level status and
/// opens the app's Settings page on tap — permissions can only be changed
/// there, never directly from within the app.
struct PermissionsView: View {
    @State private var notificationsGranted = false
    @State private var healthGranted = false
    @State private var calendarGranted = false

    var body: some View {
        List {
            Section {
                permissionRow(
                    titleKey: "permissions.notifications",
                    systemImage: "bell.badge.fill",
                    granted: notificationsGranted
                )
                permissionRow(
                    titleKey: "permissions.health",
                    systemImage: "heart.fill",
                    granted: healthGranted
                )
                permissionRow(
                    titleKey: "permissions.calendar",
                    systemImage: "calendar",
                    granted: calendarGranted
                )
            } footer: {
                Text("permissions.footer")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("permissions.title")
        .task { await refreshAll() }
    }

    @ViewBuilder
    private func permissionRow(titleKey: LocalizedStringKey, systemImage: String, granted: Bool) -> some View {
        Button {
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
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

    private func refreshAll() async {
        notificationsGranted = await notificationsStatus()
        healthGranted = healthStatus()
        calendarGranted = EKEventStore.authorizationStatus(for: .event) == .fullAccess
    }

    private func notificationsStatus() async -> Bool {
        let status = await LocalNotificationScheduler().currentAuthorizationStatus()
        switch status {
        case .authorized, .provisional, .ephemeral:
            return true
        default:
            return false
        }
    }

    private func healthStatus() -> Bool {
        guard HKHealthStore.isHealthDataAvailable(),
              let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)
        else { return false }
        return HKHealthStore().authorizationStatus(for: sleepType) == .sharingAuthorized
    }
}

#Preview {
    NavigationStack {
        PermissionsView()
    }
}
