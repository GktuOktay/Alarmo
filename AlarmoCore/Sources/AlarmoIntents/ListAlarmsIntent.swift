import AppIntents
import AlarmoCore
import Foundation

public struct ListAlarmsIntent: AppIntent {
    public static let title: LocalizedStringResource = "intent.listAlarms.title"
    public static let description = IntentDescription("intent.listAlarms.description")

    public init() {}

    @MainActor
    public func perform() async throws -> some ReturnsValue<[String]> & ProvidesDialog {
        guard let container = await AlarmIntentContext.shared.current else {
            throw SetAlarmError.containerUnavailable
        }

        let repo = SwiftDataAlarmRepository(modelContainer: container)
        let alarms = try await repo.fetchActiveAlarms()

        guard !alarms.isEmpty else {
            return .result(
                value: [],
                dialog: IntentDialog("intent.listAlarms.dialog.empty")
            )
        }

        let summaries = alarms.prefix(5).map { alarm -> String in
            let time = String(format: "%02d:%02d", alarm.time.hour, alarm.time.minute)
            return alarm.title.isEmpty ? time : "\(alarm.title) – \(time)"
        }

        let joined = summaries.joined(separator: ", ")
        return .result(
            value: Array(summaries),
            dialog: IntentDialog(
                full: LocalizedStringResource("intent.listAlarms.dialog.found"),
                supporting: LocalizedStringResource(stringLiteral: joined)
            )
        )
    }
}
