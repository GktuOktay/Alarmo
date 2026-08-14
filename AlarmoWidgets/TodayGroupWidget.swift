import SwiftUI
import WidgetKit
import AlarmAppCore

/// Medium widget — the group strip. Left half answers "when", right half
/// answers "how many more", which is the question the system Clock widget
/// cannot answer and the reason this widget exists at all.
struct TodayGroupWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AlarmoTodayGroup", provider: AlarmoProvider()) { entry in
            TodayGroupView(summary: entry.summary)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("widget.group.title")
        .description("widget.group.description")
        .supportedFamilies([.systemMedium])
    }
}

struct TodayGroupView: View {
    let summary: TodayWidgetSummary

    var body: some View {
        if summary.state == .empty {
            EmptyStateView()
        } else {
            HStack(alignment: .center, spacing: 14) {
                left
                Divider()
                right
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .widgetURL(link)
        }
    }

    private var left: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: summary.state == .wakeWindow ? "alarm.waves.left.and.right" : "alarm")
                    .font(.caption2)
                Text(summary.groupName ?? String(localized: "create.group_none"))
                    .font(.caption2)
                    .lineLimit(1)
            }
            .foregroundStyle(summary.state == .wakeWindow ? AnyShapeStyle(WidgetSupport.accent) : AnyShapeStyle(.secondary))

            if summary.state == .done {
                Text("widget.done")
                    .font(.headline)
                Text("widget.done_subtitle")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                Text(summary.nextTime.map(WidgetSupport.timeText) ?? "--:--")
                    .font(.system(size: 38, weight: .light))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(WidgetSupport.remainingText(summary.groupRemaining.count))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var right: some View {
        if summary.state == .wakeWindow, let groupId = summary.groupId {
            // The confirm affordance replaces the schedule list, not crowds it:
            // once an alarm has fired, "what's left" matters less than "make it
            // stop", and two competing focal points would slow both down.
            Link(destination: WidgetSupport.wakeConfirmURL(groupId: groupId) ?? URL(string: "alarmo://alarms")!) {
                VStack(spacing: 4) {
                    Text("widget.woke_up")
                        .font(.headline)
                    Text("widget.woke_up_hint")
                        .font(.caption2)
                        .opacity(0.7)
                }
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(WidgetSupport.accent, in: RoundedRectangle(cornerRadius: 14))
            }
            .frame(maxWidth: .infinity)
        } else {
            VStack(alignment: .leading, spacing: 3) {
                ForEach(summary.groupRemaining.prefix(4), id: \.minutesFromMidnight) { time in
                    Text(WidgetSupport.timeText(time))
                        .font(.footnote)
                        .monospacedDigit()
                }
                if summary.groupRemaining.count > 4 {
                    Text(WidgetSupport.remainingText(summary.groupRemaining.count - 4))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                } else if !summary.groupRemaining.isEmpty {
                    Text("widget.rest_silent")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var link: URL? {
        if summary.state == .wakeWindow { return nil }
        return WidgetSupport.openAppURL
    }
}

struct EmptyStateView: View {
    var isDone: Bool = false

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: isDone ? "checkmark.circle" : "alarm")
                .font(.title3)
                .foregroundStyle(.tertiary)
            Text(isDone ? "widget.done" : "widget.empty")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if isDone {
                Text("widget.done_subtitle")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .widgetURL(WidgetSupport.openAppURL)
    }
}

#Preview(as: .systemMedium) {
    TodayGroupWidget()
} timeline: {
    AlarmoEntry(date: .now, summary: .preview)
    AlarmoEntry(date: .now, summary: {
        var s = TodayWidgetSummary.preview
        s.state = .wakeWindow
        return s
    }())
}
