import Foundation
import SwiftData

enum AlarmoSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            AlarmGroup.self,
            Alarm.self,
            AlarmInstance.self,
            AlarmException.self,
            WakeEventLog.self
        ]
    }
}

enum AlarmoMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [AlarmoSchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []
    }
}
