import SwiftUI
import WidgetKit
import AlarmAppCore

/// Large widget — the day's remaining alarms as a list, across every group.
///
/// The other two widgets speak for one group. This one is the full picture: it
/// is for people who run several groups a day (morning, medication, workout)
/// and want the whole schedule without opening anything.
struct AlarmListWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AlarmoAlarmList", provider: AlarmoProvider()) { entry in
            AlarmListWidgetView(summary: entry.summary)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("widget.list.title")
        .description("widget.list.description")
        .supportedFamilies([.systemLarge])
    }
}

struct AlarmListWidgetView: View {
    /// A large widget fits eight rows comfortably at default text size; past
    /// that the list would either clip or shrink below the readable floor, so
    /// the overflow is summarised instead.
    private static let rowLimit = 8

    let summary: TodayWidgetSummary

    var body: some View {
        if summary.allRemaining.isEmpty {
            // "Alarm yok" and "the morning is over" are different facts and the
            // list has room to say which one it is.
            EmptyStateView(isDone: summary.state == .done)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                header
                Divider().padding(.vertical, 8)
                rows
                Spacer(minLength: 0)
                footer
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .widgetURL(link)
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 1) {
                Text("widget.list.header")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(WidgetSupport.remainingText(summary.allRemaining.count))
                    .font(.title3)
            }
            Spacer()
            if summary.state == .wakeWindow, let groupId = summary.groupId {
                Link(destination: WidgetSupport.wakeConfirmURL(groupId: groupId) ?? URL(string: "alarmo://alarms")!) {
                    Text("widget.woke_up")
                        .font(.subheadline)
                        .foregroundStyle(.black)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(WidgetSupport.accent, in: Capsule())
                }
            }
        }
    }

    private var rows: some View {
        VStack(spacing: 0) {
            ForEach(Array(summary.allRemaining.prefix(Self.rowLimit))) { item in
                row(item)
                if item.id != summary.allRemaining.prefix(Self.rowLimit).last?.id {
                    Divider().opacity(0.35)
                }
            }
        }
    }

    private func row(_ item: TodayWidgetSummary.Item) -> some View {
        HStack(spacing: 10) {
            // The next alarm is the only one that gets the accent dot; every row
            // reading as important would make none of them read as important.
            Circle()
                .fill(item.isNext ? AnyShapeStyle(WidgetSupport.accent) : AnyShapeStyle(.tertiary))
                .frame(width: 6, height: 6)
            Text(WidgetSupport.timeText(item.time))
                .font(.system(.body, design: .default))
                .monospacedDigit()
                .fontWeight(item.isNext ? .medium : .regular)
            Text(item.groupName)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 5)
    }

    @ViewBuilder
    private var footer: some View {
        let hidden = summary.allRemaining.count - Self.rowLimit
        if hidden > 0 {
            Text(String(format: String(localized: "widget.list.more"), hidden))
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .padding(.top, 6)
        }
    }

    private var link: URL? {
        summary.state == .wakeWindow ? nil : WidgetSupport.openAppURL
    }
}

#Preview(as: .systemLarge) {
    AlarmListWidget()
} timeline: {
    AlarmoEntry(date: .now, summary: .preview)
    AlarmoEntry(date: .now, summary: {
        var s = TodayWidgetSummary.preview
        s.state = .wakeWindow
        return s
    }())
}
