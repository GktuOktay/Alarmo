import SwiftUI
import SwiftData
import AlarmAppCore

/// 7-day (Monday…Sunday) sleep/wake schedule table. Each day has an independent
/// sleep time and wake time, each with its own switch: on = a real full alarm
/// (sound + full-screen), off = a quiet, informational-only reminder.
struct WeeklySleepScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var entries: [WeeklyScheduleEntry] = Weekday.allCases
        .sorted { $0.rawValue < $1.rawValue }
        .map { WeeklyScheduleEntry(day: $0) }
    @State private var isLoaded = false
    @State private var errorMessage: String?

    private static let defaultSleepTime = ClockTime(hour: 23, minute: 0)
    private static let defaultWakeTime = ClockTime(hour: 7, minute: 0)

    var body: some View {
        List {
            ForEach($entries) { $entry in
                Section {
                    scheduleRow(
                        titleKey: "schedule.sleep",
                        systemImage: "moon.fill",
                        tint: AlarmColors.warn,
                        time: $entry.sleepTime,
                        defaultTime: Self.defaultSleepTime,
                        isEnabled: $entry.sleepReminderEnabled
                    )
                    .onChange(of: entry.sleepTime) { _, _ in save(entry: entry, kind: .sleep) }
                    .onChange(of: entry.sleepReminderEnabled) { _, _ in save(entry: entry, kind: .sleep) }

                    scheduleRow(
                        titleKey: "schedule.wake",
                        systemImage: "sun.max.fill",
                        tint: AlarmColors.success,
                        time: $entry.wakeTime,
                        defaultTime: Self.defaultWakeTime,
                        isEnabled: $entry.wakeReminderEnabled
                    )
                    .onChange(of: entry.wakeTime) { _, _ in save(entry: entry, kind: .wake) }
                    .onChange(of: entry.wakeReminderEnabled) { _, _ in save(entry: entry, kind: .wake) }
                } header: {
                    Text(entry.day.fullLabel)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(nil)
                }
            }

            Section {
            } footer: {
                Text("schedule.footer")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("schedule.title")
        .task { await load() }
        .alert("error.generic_title", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("action.done", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    @ViewBuilder
    private func scheduleRow(
        titleKey: LocalizedStringKey,
        systemImage: String,
        tint: Color,
        time: Binding<ClockTime?>,
        defaultTime: ClockTime,
        isEnabled: Binding<Bool>
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label {
                    Text(titleKey)
                } icon: {
                    Image(systemName: systemImage)
                        .foregroundStyle(tint)
                }
                Spacer()
                Toggle("", isOn: isEnabled)
                    .labelsHidden()
                    .tint(tint)
                    .sensoryFeedback(.selection, trigger: isEnabled.wrappedValue)
            }
            if isEnabled.wrappedValue {
                DatePicker(
                    "",
                    selection: dateBinding(time, default: defaultTime),
                    displayedComponents: .hourAndMinute
                )
                .labelsHidden()
                .fixedSize()
            } else {
                Text(timeText(from: time.wrappedValue ?? defaultTime))
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 1), value: isEnabled.wrappedValue)
    }

    private func timeText(from time: ClockTime) -> String {
        String(format: "%02d:%02d", time.hour, time.minute)
    }

    private func dateBinding(_ time: Binding<ClockTime?>, default fallback: ClockTime) -> Binding<Date> {
        Binding(
            get: { date(from: time.wrappedValue ?? fallback) },
            set: { time.wrappedValue = clockTime(from: $0) }
        )
    }

    private func date(from time: ClockTime) -> Date {
        Calendar.autoupdatingCurrent.date(
            bySettingHour: time.hour, minute: time.minute, second: 0, of: Date()
        ) ?? Date()
    }

    private func clockTime(from date: Date) -> ClockTime {
        let comps = Calendar.autoupdatingCurrent.dateComponents([.hour, .minute], from: date)
        return ClockTime(hour: comps.hour ?? 0, minute: comps.minute ?? 0)
    }

    private func load() async {
        guard !isLoaded else { return }
        do {
            let repo = SwiftDataAlarmRepository(modelContainer: modelContext.container)
            let loaded = try await repo.fetchWeeklySchedule()
            await MainActor.run {
                entries = loaded
                isLoaded = true
            }
        } catch {
            await MainActor.run { errorMessage = String(localized: "error.generic_title") }
        }
    }

    private func save(entry: WeeklyScheduleEntry, kind: WeeklyScheduleKind) {
        guard isLoaded else { return }
        let time = kind == .sleep
            ? (entry.sleepTime ?? Self.defaultSleepTime)
            : (entry.wakeTime ?? Self.defaultWakeTime)
        let isReminderEnabled = kind == .sleep ? entry.sleepReminderEnabled : entry.wakeReminderEnabled
        let title = kind == .sleep
            ? String(localized: "schedule.sleep_alarm_title")
            : String(localized: "schedule.wake_alarm_title")

        Task {
            do {
                let repo = SwiftDataAlarmRepository(modelContainer: modelContext.container)
                let schedules = try await repo.upsertWeeklyScheduleEntry(
                    day: entry.day,
                    kind: kind,
                    time: time,
                    isReminderEnabled: isReminderEnabled,
                    title: title
                )

                let scheduler = HybridAlarmScheduler()
                let authorized = try await scheduler.requestAuthorization()
                guard authorized else { return }

                let now = Date()
                for schedule in schedules where schedule.fireDate > now {
                    let timeText = String(
                        format: "%02d:%02d",
                        Calendar.autoupdatingCurrent.component(.hour, from: schedule.fireDate),
                        Calendar.autoupdatingCurrent.component(.minute, from: schedule.fireDate)
                    )
                    let body = String(format: String(localized: "notif.alarm_body"), timeText)
                    if schedule.isReminderEnabled {
                        try await scheduler.schedule(
                            instanceId: schedule.instanceId,
                            alarmId: schedule.alarmId,
                            fireDate: schedule.fireDate,
                            title: title,
                            body: body,
                            soundId: schedule.soundId,
                            soundVolume: schedule.soundVolume
                        )
                    } else {
                        try await scheduler.scheduleQuietReminder(
                            instanceId: schedule.instanceId,
                            alarmId: schedule.alarmId,
                            fireDate: schedule.fireDate,
                            title: title,
                            body: body
                        )
                    }
                }
            } catch {
                AppLog.error(.swiftdata, "weekly schedule save failed", error: error)
                await MainActor.run { errorMessage = String(localized: "error.generic_title") }
            }
        }
    }
}

#Preview {
    NavigationStack {
        WeeklySleepScheduleView()
    }
    .modelContainer(ModelContainerFactory.makePreview())
}
