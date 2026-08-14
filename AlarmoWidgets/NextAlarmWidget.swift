import SwiftUI
import WidgetKit
import AlarmAppCore

/// Small widget — the one most people will actually keep on a home screen.
///
/// It spends almost the whole day in `.idle`, so `.idle` is deliberately quiet:
/// secondary-coloured label, no accent, nothing that competes for attention.
/// Colour appears only in `.wakeWindow`, which is the single moment a tap does
/// something useful.
struct NextAlarmWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AlarmoNextAlarm", provider: AlarmoProvider()) { entry in
            NextAlarmView(summary: entry.summary)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("widget.next.title")
        .description("widget.next.description")
        .supportedFamilies([.systemSmall])
    }
}

struct NextAlarmView: View {
    let summary: TodayWidgetSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Spacer(minLength: 4)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .widgetURL(link)
    }

    private var header: some View {
        HStack(spacing: 4) {
            Image(systemName: summary.state == .wakeWindow ? "alarm.waves.left.and.right" : "alarm")
                .font(.caption2)
            Text(headerText)
                .font(.caption2)
                .lineLimit(1)
        }
        .foregroundStyle(summary.state == .wakeWindow ? AnyShapeStyle(WidgetSupport.accent) : AnyShapeStyle(.secondary))
    }

    @ViewBuilder
    private var content: some View {
        switch summary.state {
        case .wakeWindow:
            VStack(alignment: .leading, spacing: 6) {
                Text("widget.woke_up")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(WidgetSupport.accent, in: RoundedRectangle(cornerRadius: 12))
                Text(WidgetSupport.remainingText(summary.groupRemaining.count))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

        case .idle:
            VStack(alignment: .leading, spacing: 1) {
                Text(summary.nextTime.map(WidgetSupport.timeText) ?? "--:--")
                    .font(.system(size: 34, weight: .light))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(WidgetSupport.remainingText(summary.groupRemaining.count))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

        case .done:
            VStack(alignment: .leading, spacing: 1) {
                Text("widget.done")
                    .font(.headline)
                Text("widget.done_subtitle")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

        case .empty:
            Text("widget.empty")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var headerText: LocalizedStringKey {
        switch summary.state {
        case .wakeWindow: "widget.rang"
        case .empty: "widget.next.title"
        default: LocalizedStringKey(summary.groupName ?? String(localized: "create.group_none"))
        }
    }

    private var link: URL? {
        if summary.state == .wakeWindow, let groupId = summary.groupId {
            return WidgetSupport.wakeConfirmURL(groupId: groupId)
        }
        return WidgetSupport.openAppURL
    }
}

#Preview(as: .systemSmall) {
    NextAlarmWidget()
} timeline: {
    AlarmoEntry(date: .now, summary: .preview)
    AlarmoEntry(date: .now, summary: {
        var s = TodayWidgetSummary.preview
        s.state = .wakeWindow
        return s
    }())
    AlarmoEntry(date: .now, summary: TodayWidgetSummary(state: .done))
}
