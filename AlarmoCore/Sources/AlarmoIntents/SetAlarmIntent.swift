import AppIntents
import AlarmoCore
import Foundation

public struct SetAlarmIntent: AppIntent {
    public static let title: LocalizedStringResource = "intent.setAlarm.title"
    public static let description = IntentDescription("intent.setAlarm.description")

    @Parameter(title: "intent.setAlarm.param.hour", inclusiveRange: (0, 23))
    public var hour: Int

    @Parameter(title: "intent.setAlarm.param.minute", inclusiveRange: (0, 59))
    public var minute: Int

    @Parameter(title: "intent.setAlarm.param.label", default: "")
    public var label: String

    @Parameter(title: "intent.setAlarm.param.repeats", default: false)
    public var repeats: Bool

    public init() {}

    public init(hour: Int, minute: Int, label: String = "", repeats: Bool = false) {
        self.hour = hour
        self.minute = minute
        self.label = label
        self.repeats = repeats
    }

    public static var parameterSummary: some ParameterSummary {
        When(\.$repeats, .equalTo, true) {
            Summary("intent.setAlarm.summary.repeating") {
                \.$hour
                \.$minute
                \.$label
                \.$repeats
            }
        } otherwise: {
            Summary("intent.setAlarm.summary.oneshot") {
                \.$hour
                \.$minute
                \.$label
            }
        }
    }

    @MainActor
    public func perform() async throws -> some ReturnsValue<String> & ProvidesDialog {
        guard let container = await AlarmIntentContext.shared.current else {
            throw SetAlarmError.containerUnavailable
        }

        let time = ClockTime(hour: hour, minute: minute)
        let title = label.trimmingCharacters(in: .whitespacesAndNewlines)

        let request = CreateAlarmRequest(
            title: title,
            time: time,
            daysOfWeek: repeats ? Weekday.allCases : [],
            repeats: repeats,
            fromDate: Date(),
            now: Date()
        )

        let prepared = try CreateAlarm().prepare(request)
        let repo = SwiftDataAlarmRepository(modelContainer: container)
        let result = try await repo.createAlarm(from: prepared)

        let timeString = String(format: "%02d:%02d", hour, minute)
        let alarmTitle = result.title.isEmpty ? timeString : result.title
        let dialogKey: LocalizedStringResource = repeats
            ? "intent.setAlarm.dialog.created.repeating"
            : "intent.setAlarm.dialog.created.oneshot"

        return .result(
            value: result.alarmId.uuidString,
            dialog: IntentDialog(
                full: dialogKey,
                supporting: LocalizedStringResource(stringLiteral: "\(alarmTitle) – \(timeString)")
            )
        )
    }
}

public enum SetAlarmError: Error, CustomLocalizedStringResourceConvertible {
    case containerUnavailable

    public var localizedStringResource: LocalizedStringResource {
        switch self {
        case .containerUnavailable:
            return "intent.error.containerUnavailable"
        }
    }
}
