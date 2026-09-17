import SwiftUI
import UserNotifications
import HealthKit
import EventKit
import AlarmoCore

/// Onboarding son adımı: zorunlu ve opsiyonel izinleri tek formatta ister.
struct OnboardingPermissionsPage: View {
    @State private var notificationGranted = false
    @State private var healthRequested = false
    @State private var calendarGranted = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 64, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(height: 84)
                .padding(.bottom, 20)

            Text("onboarding.permissions.title")
                .font(.title2.bold())
                .multilineTextAlignment(.center)

            Text("onboarding.permissions.body")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.top, 8)

            Spacer()

            VStack(spacing: 12) {
                permissionRow(
                    systemImage: "bell.badge.fill",
                    titleKey: "permissions.notifications",
                    descKey: "permissions.notifications.desc",
                    granted: notificationGranted,
                    mandatory: true
                ) {
                    await requestNotification()
                }

                permissionRow(
                    systemImage: "heart.fill",
                    titleKey: "permissions.health",
                    descKey: "permissions.health.desc",
                    granted: healthRequested,
                    mandatory: false
                ) {
                    await requestHealth()
                }

                permissionRow(
                    systemImage: "calendar",
                    titleKey: "permissions.calendar",
                    descKey: "permissions.calendar.desc",
                    granted: calendarGranted,
                    mandatory: false
                ) {
                    await requestCalendar()
                }
            }
            .padding(.horizontal, 24)

            Spacer()
            Spacer()
        }
        .task { await refreshAll() }
    }

    // MARK: – Row

    @ViewBuilder
    private func permissionRow(
        systemImage: String,
        titleKey: LocalizedStringKey,
        descKey: LocalizedStringKey,
        granted: Bool,
        mandatory: Bool,
        onTap: @escaping () async -> Void
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(granted ? AlarmColors.success : .secondary)
                .frame(width: 36)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(titleKey)
                        .font(.subheadline.weight(.semibold))
                    if mandatory {
                        Text("permissions.mandatory")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(AlarmColors.warn, in: Capsule())
                    }
                }
                Text(descKey)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                Task { await onTap() }
            } label: {
                if granted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(AlarmColors.success)
                } else {
                    Text("permissions.allow")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(Color.accentColor, in: Capsule())
                }
            }
            .disabled(granted)
        }
        .padding(14)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: – Requests

    private func requestNotification() async {
        let granted = (try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        notificationGranted = granted
    }

    private func requestHealth() async {
        guard HKHealthStore.isHealthDataAvailable(),
              let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)
        else { return }
        let store = HKHealthStore()
        try? await store.requestAuthorization(toShare: [], read: [sleepType])
        healthRequested = await healthAuthorizationRequested(store: store, sleepType: sleepType)
    }

    private func requestCalendar() async {
        let granted = (try? await EKEventStore().requestFullAccessToEvents()) ?? false
        calendarGranted = granted
    }

    // MARK: – Refresh

    private func refreshAll() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationGranted = settings.authorizationStatus == .authorized
            || settings.authorizationStatus == .provisional

        if HKHealthStore.isHealthDataAvailable(),
           let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) {
            let store = HKHealthStore()
            healthRequested = await healthAuthorizationRequested(store: store, sleepType: sleepType)
        }

        calendarGranted = EKEventStore.authorizationStatus(for: .event) == .fullAccess
    }

    /// HealthKit read izninin zaten istenip istenmediğini döner.
    /// HealthKit, gizlilik nedeniyle read izninin verilip verilmediğini açıklamaz;
    /// `.unnecessary` dönmesi iznin daha önce sorulduğu anlamına gelir.
    private func healthAuthorizationRequested(store: HKHealthStore, sleepType: HKObjectType) async -> Bool {
        await withCheckedContinuation { continuation in
            store.getRequestStatusForAuthorization(toShare: [], read: [sleepType]) { status, _ in
                continuation.resume(returning: status == .unnecessary)
            }
        }
    }
}

#Preview {
    OnboardingPermissionsPage()
}
