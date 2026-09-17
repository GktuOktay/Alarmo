import Foundation
import SwiftData
import SwiftUI
import AlarmoCore

enum RingingPrimaryAction {
    case dismiss
    case snooze
    case more
}

enum RingingBulkAction {
    case groupToday
    case nextThreeHours
    case allToday
}

struct RingingSession: Identifiable, Equatable, Sendable {
    var id: UUID { instanceId }
    let alarmId: UUID
    let instanceId: UUID
    let groupId: UUID?
    let title: String
    let timeText: String
    let snoozeEnabled: Bool
    let soundId: String
    let soundVolume: Double
}

@Observable @MainActor
final class RingingPresenter {
    static let shared = RingingPresenter()

    var session: RingingSession?

    func present(_ session: RingingSession) {
        self.session = session
    }

    func dismiss() {
        session = nil
    }

    /// AlarmKit path: `instanceId` is the AlarmKit alarm id (= `AlarmInstance.id`).
    /// Returns nil when the instance or its parent alarm can't be found in the store.
    static func makeSessionFromInstanceId(
        container: ModelContainer,
        instanceId: UUID,
        fallbackTitle: String
    ) -> RingingSession? {
        let context = ModelContext(container)
        let targetId = instanceId
        let descriptor = FetchDescriptor<AlarmInstance>(
            predicate: #Predicate { $0.id == targetId }
        )
        guard let instance = try? context.fetch(descriptor).first,
              let alarm = instance.alarm else {
            return nil
        }
        let time = alarm.time
        let timeText = String(format: "%02d:%02d", time.hour, time.minute)
        return RingingSession(
            alarmId: alarm.id,
            instanceId: instanceId,
            groupId: alarm.group?.id,
            title: alarm.title.isEmpty ? fallbackTitle : alarm.title,
            timeText: timeText,
            snoozeEnabled: alarm.snoozeEnabled,
            soundId: alarm.soundId,
            soundVolume: alarm.soundVolume
        )
    }

    static func makeSession(
        container: ModelContainer,
        alarmId: UUID,
        instanceId: UUID,
        fallbackTitle: String
    ) -> RingingSession {
        let context = ModelContext(container)
        let targetAlarmId = alarmId
        let descriptor = FetchDescriptor<Alarm>(
            predicate: #Predicate { $0.id == targetAlarmId }
        )
        let alarm = try? context.fetch(descriptor).first
        let time = alarm?.time ?? ClockTime(hour: 0, minute: 0)
        let timeText = String(format: "%02d:%02d", time.hour, time.minute)
        return RingingSession(
            alarmId: alarmId,
            instanceId: instanceId,
            groupId: alarm?.group?.id,
            title: alarm?.title ?? fallbackTitle,
            timeText: timeText,
            snoozeEnabled: alarm?.snoozeEnabled ?? true,
            soundId: alarm?.soundId ?? "default",
            soundVolume: alarm?.soundVolume ?? 1.0
        )
    }
}
