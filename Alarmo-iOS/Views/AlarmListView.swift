import SwiftUI
import SwiftData
import AlarmoCore

struct AlarmListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Alarm.timeMinutes) private var alarms: [Alarm]
    @State private var path = NavigationPath()
    @State private var isCreating = false

    @State private var errorMessage: String?
    @State private var toastMessage: String?
    @State private var stopTodayPulse = false

    /// Regular, user-created alarms — excludes the 14 internal rows that back
    /// the weekly sleep/wake schedule table (`weeklyScheduleDay != nil`).
    private var otherAlarms: [Alarm] {
        let today = Calendar.current.startOfDay(for: Date())
        return alarms.filter {
            $0.weeklyScheduleDay == nil &&
            ($0.endsOn == nil || $0.endsOn! >= today)
        }
    }

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    NavigationLink(value: AlarmDestination.schedule) {
                        Label("schedule.title", systemImage: "bed.double.fill")
                    }
                }

                Section {
                    if otherAlarms.isEmpty {
                        ContentUnavailableView(
                            String(localized: "alarms.empty.title"),
                            systemImage: "alarm",
                            description: Text("alarms.empty.subtitle")
                        )
                    } else {
                        ForEach(otherAlarms, id: \.id) { alarm in
                            otherAlarmRow(alarm)
                        }
                    }
                } header: {
                    Text("alarms.other_section")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(nil)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("alarms.title")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: AlarmDestination.self) { dest in
                switch dest {
                case .history:
                    AlarmHistoryView()
                case .schedule:
                    WeeklySleepScheduleView()
                case .detail(let alarm):
                    AlarmDetailView(alarm: alarm)
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isCreating = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel(Text("alarms.create"))
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        path.append(AlarmDestination.history)
                    } label: {
                        Image(systemName: "clock.arrow.trianglehead.counterclockwise.rotate.90")
                    }
                    .accessibilityLabel(Text("history.title"))
                }
            }
            .sheet(isPresented: $isCreating) {
                NavigationStack {
                    CreateAlarmView {
                        isCreating = false
                    }
                }
            }
            .alert("error.generic_title", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("action.done", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
            .toast($toastMessage, duration: 8)
            .sensoryFeedback(.success, trigger: stopTodayPulse)
        }
    }

    @ViewBuilder
    private func otherAlarmRow(_ alarm: Alarm) -> some View {
        HStack(spacing: 12) {
            NavigationLink(value: AlarmDestination.detail(alarm)) {
                VStack(alignment: .leading, spacing: 4) {
                    AlarmTimeText(formatTime(alarm.time), style: .listRowSecondary)
                        .foregroundStyle(alarm.isActive ? .primary : .secondary)
                    Text(alarmMeta(alarm))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Toggle(
                "",
                isOn: Binding(
                    get: { alarm.isActive },
                    set: { newValue in
                        withAnimation(.spring(response: 0.3, dampingFraction: 1)) {
                            alarm.isActive = newValue
                        }
                        alarm.updatedAt = Date()
                        do {
                            try modelContext.save()
                        } catch {
                            AppLog.error(.swiftdata, "toggle active save failed", error: error)
                        }
                    }
                )
            )
            .labelsHidden()
            .tint(AlarmColors.success)
            .accessibilityLabel(Text("\(alarm.title) \(formatTime(alarm.time))"))
            .sensoryFeedback(.selection, trigger: alarm.isActive)
        }
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button {
                Task { await cancelToday(alarm: alarm) }
            } label: {
                Label("action.stop_today", systemImage: "hand.raised.fill")
            }
            .tint(AlarmColors.warn)
            Button {
                Task { await skipToday(alarm: alarm) }
            } label: {
                Label("bypass.skip_alarm", systemImage: "forward.fill")
            }
            .tint(.blue)
        }
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
            Button(role: .destructive) {
                Task { await deleteAlarm(alarm) }
            } label: {
                Label("action.delete", systemImage: "trash.fill")
            }
        }
    }

    private func alarmMeta(_ alarm: Alarm) -> String {
        var parts: [String] = []
        if !alarm.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            parts.append(alarm.title)
        }
        let days = alarm.daysOfWeek
            .sorted { $0.rawValue < $1.rawValue }
            .map(\.shortLabel)
            .joined(separator: " ")
        if !days.isEmpty {
            parts.append(days)
        }
        if let groupName = alarm.group?.name {
            parts.append(groupName)
        }
        return parts.joined(separator: ", ")
    }

    private func formatTime(_ time: ClockTime) -> String {
        String(format: "%02d:%02d", time.hour, time.minute)
    }

    private func cancelToday(alarm: Alarm) async {
        let actions = AlarmActions(container: modelContext.container)
        let name = alarm.title
        do {
            if let groupId = alarm.group?.id {
                try await actions.cancelToday(groupId: groupId)
            } else {
                try await actions.cancelToday(alarmId: alarm.id)
            }
            toastMessage = String(format: String(localized: "toast.stopped_today"), name)
            stopTodayPulse.toggle()
        } catch {
            errorMessage = String(localized: "error.stop_today")
        }
    }

    private func skipToday(alarm: Alarm) async {
        let actions = AlarmActions(container: modelContext.container)
        do {
            try await actions.bypassDays(alarmId: alarm.id, from: Date(), to: Date())
            toastMessage = String(localized: "bypass.done")
            stopTodayPulse.toggle()
        } catch {
            errorMessage = String(localized: "bypass.failed")
        }
    }

    private func deleteAlarm(_ alarm: Alarm) async {
        let actions = AlarmActions(container: modelContext.container)
        do {
            try await actions.deleteAlarm(id: alarm.id)
            stopTodayPulse.toggle()
        } catch {
            errorMessage = String(localized: "error.delete_alarm")
        }
    }
}

enum AlarmDestination: Hashable {
    case history
    case schedule
    case detail(Alarm)
}

#Preview {
    AlarmListView()
        .modelContainer(ModelContainerFactory.makePreview())
}
