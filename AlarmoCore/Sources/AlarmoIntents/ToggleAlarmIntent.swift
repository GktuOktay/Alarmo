import AppIntents
import AlarmoCore
import Foundation

public struct AlarmEntity: AppEntity {
    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "intent.entity.alarm")
    public static let defaultQuery = AlarmEntityQuery()

    public var id: UUID
    public var title: String
    public var timeString: String
    public var isActive: Bool

    public var displayRepresentation: DisplayRepresentation {
        let label = title.isEmpty ? timeString : "\(title) – \(timeString)"
        return DisplayRepresentation(title: LocalizedStringResource(stringLiteral: label))
    }

    public init(id: UUID, title: String, timeString: String, isActive: Bool) {
        self.id = id
        self.title = title
        self.timeString = timeString
        self.isActive = isActive
    }
}

public struct AlarmEntityQuery: EntityQuery {
    public init() {}

    public func entities(for identifiers: [UUID]) async throws -> [AlarmEntity] {
        guard let container = await AlarmIntentContext.shared.current else { return [] }
        let repo = SwiftDataAlarmRepository(modelContainer: container)
        let all = try await repo.fetchActiveAlarms()
        return all
            .filter { identifiers.contains($0.id) }
            .map { AlarmEntity(from: $0) }
    }

    public func suggestedEntities() async throws -> [AlarmEntity] {
        guard let container = await AlarmIntentContext.shared.current else { return [] }
        let repo = SwiftDataAlarmRepository(modelContainer: container)
        let all = try await repo.fetchActiveAlarms()
        return all.map { AlarmEntity(from: $0) }
    }
}

private extension AlarmEntity {
    init(from summary: AlarmSummary) {
        let timeString = String(format: "%02d:%02d", summary.time.hour, summary.time.minute)
        self.init(
            id: summary.id,
            title: summary.title,
            timeString: timeString,
            isActive: summary.isActive
        )
    }
}

public struct ToggleAlarmIntent: AppIntent {
    public static let title: LocalizedStringResource = "intent.toggleAlarm.title"
    public static let description = IntentDescription("intent.toggleAlarm.description")

    @Parameter(title: "intent.toggleAlarm.param.alarm")
    public var alarm: AlarmEntity

    @Parameter(title: "intent.toggleAlarm.param.enable")
    public var enable: Bool

    public init() {}

    public static var parameterSummary: some ParameterSummary {
        When(\.$enable, .equalTo, true) {
            Summary("intent.toggleAlarm.summary.enable") {
                \.$alarm
            }
        } otherwise: {
            Summary("intent.toggleAlarm.summary.disable") {
                \.$alarm
            }
        }
    }

    @MainActor
    public func perform() async throws -> some ProvidesDialog {
        guard let container = await AlarmIntentContext.shared.current else {
            throw SetAlarmError.containerUnavailable
        }

        let repo = SwiftDataAlarmRepository(modelContainer: container)
        try await repo.setAlarmActive(alarmId: alarm.id, isActive: enable)

        let label = alarm.title.isEmpty ? alarm.timeString : alarm.title
        let dialogKey: LocalizedStringResource = enable
            ? "intent.toggleAlarm.dialog.enabled"
            : "intent.toggleAlarm.dialog.disabled"

        return .result(
            dialog: IntentDialog(
                full: dialogKey,
                supporting: LocalizedStringResource(stringLiteral: label)
            )
        )
    }
}
