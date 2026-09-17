import SwiftUI
import SwiftData
import AlarmoCore

struct AlarmHistoryView: View {
    @Query(
        filter: #Predicate<AlarmInstance> { instance in
            instance.statusRaw != "pending"
        },
        sort: \AlarmInstance.scheduledDate,
        order: .reverse
    ) private var instances: [AlarmInstance]

    private var cutoff: Date {
        Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
    }

    private var recentInstances: [AlarmInstance] {
        instances.filter { $0.scheduledDate >= cutoff }
    }

    private var groupedByDay: [(Date, [AlarmInstance])] {
        let cal = Calendar.autoupdatingCurrent
        let grouped = Dictionary(grouping: recentInstances) { instance in
            cal.startOfDay(for: instance.scheduledDate)
        }
        return grouped.keys
            .sorted(by: >)
            .map { day in (day, grouped[day]!.sorted { $0.scheduledDate > $1.scheduledDate }) }
    }

    var body: some View {
        Group {
            if recentInstances.isEmpty {
                ContentUnavailableView(
                    String(localized: "history.empty.title"),
                    systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90",
                    description: Text("history.empty.subtitle")
                )
            } else {
                List {
                    ForEach(groupedByDay, id: \.0) { day, items in
                        Section(header: Text(dayHeader(day))) {
                            ForEach(items, id: \.id) { instance in
                                HistoryRow(instance: instance)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("history.title")
        .navigationBarTitleDisplayMode(.large)
    }

    private func dayHeader(_ date: Date) -> String {
        let cal = Calendar.autoupdatingCurrent
        if cal.isDateInToday(date) { return String(localized: "history.today") }
        if cal.isDateInYesterday(date) { return String(localized: "history.yesterday") }
        return date.formatted(.dateTime.weekday(.wide).day().month(.abbreviated))
    }
}

private struct HistoryRow: View {
    let instance: AlarmInstance

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(timeText)
                    .font(.body.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.primary)
                if let name = instance.alarm?.title, !name.isEmpty {
                    Text(name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            StatusBadge(status: instance.status, reason: instance.cancelledReason)
        }
        .padding(.vertical, 2)
    }

    private var timeText: String {
        let t = instance.scheduledTime
        return String(format: "%02d:%02d", t.hour, t.minute)
    }
}

private struct StatusBadge: View {
    let status: AlarmStatus
    let reason: CancelReason?

    var body: some View {
        Text(label)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15), in: Capsule())
            .foregroundStyle(color)
    }

    private var label: String {
        switch status {
        case .fired:     return String(localized: "history.status.fired")
        case .snoozed:   return String(localized: "history.status.snoozed")
        case .cancelled: return cancelledLabel
        case .pending:   return String(localized: "history.status.pending")
        }
    }

    private var cancelledLabel: String {
        switch reason {
        case .userDismiss:      return String(localized: "history.status.dismissed")
        case .wakeWatch:        return String(localized: "history.status.wake_watch")
        case .wakeWidget:       return String(localized: "history.status.wake_widget")
        case .wakePrompt:       return String(localized: "history.status.wake_prompt")
        case .manualToday:      return String(localized: "history.status.stopped_today")
        case .manualWeek:       return String(localized: "history.status.week_skipped")
        case .exception:        return String(localized: "history.status.exception")
        case .nextHoursWindow:  return String(localized: "history.status.silenced")
        case .snoozed:          return String(localized: "history.status.snoozed")
        case nil:               return String(localized: "history.status.cancelled")
        }
    }

    private var color: Color {
        switch status {
        case .fired:     return .orange
        case .snoozed:   return .blue
        case .pending:   return .secondary
        case .cancelled:
            switch reason {
            case .userDismiss, .wakeWatch, .wakeWidget, .wakePrompt:
                return .green
            default:
                return .secondary
            }
        }
    }
}

#Preview {
    NavigationStack {
        AlarmHistoryView()
    }
    .modelContainer(ModelContainerFactory.makePreview())
}
